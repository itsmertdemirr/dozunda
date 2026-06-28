import 'dart:convert';

import 'package:dozunda/src/logic/medication_controller.dart';
import 'package:dozunda/src/models/medication.dart';
import 'package:dozunda/src/models/medication_log.dart';
import 'package:dozunda/src/models/medication_schedule_revision.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  final medication = Medication(
    id: 7,
    name: 'Vitamin D',
    dose: '1 tablet',
    kind: MedicationKind.pill,
    reminderMinutes: 540,
    accentValue: 0xFF087E8B,
    startDate: DateTime(2026, 6, 1),
    createdAt: DateTime(2026, 6, 1),
  );

  MedicationController buildController() {
    return MedicationController(
      repository: FakeMedicationRepository(
        medications: <Medication>[medication],
        revisions: <MedicationScheduleRevision>[
          MedicationScheduleRevision(
            medication: medication,
            effectiveFrom: DateTime(2026, 6, 1),
          ),
        ],
        logs: <MedicationLog>[
          MedicationLog(
            medicationId: 7,
            scheduledAt: DateTime.utc(2026, 6, 29, 9),
            takenAt: DateTime.utc(2026, 6, 29, 9, 4),
            note: 'Kahvaltıdan sonra, "su ile"',
          ),
        ],
      ),
      notificationService: FakeNotificationService(),
      clock: () => DateTime(2026, 6, 29, 10),
    );
  }

  test('JSON export contains the complete repository snapshot', () async {
    final controller = buildController();
    addTearDown(controller.dispose);
    await controller.initialize();

    final decoded = jsonDecode(await controller.exportBackupJson())
        as Map<String, dynamic>;

    expect(decoded['schemaVersion'], 4);
    expect(decoded['medications'], hasLength(1));
    expect(decoded['logs'], hasLength(1));
  });

  test('CSV export is spreadsheet compatible and escapes user text', () async {
    final controller = buildController();
    addTearDown(controller.dispose);
    await controller.initialize();

    final csv = await controller.exportDoseHistoryCsv();

    expect(csv, startsWith('medication_id,medication_name,dose'));
    expect(csv, contains('"Vitamin D"'));
    expect(csv, contains('"Kahvaltıdan sonra, ""su ile"""'));
  });

  test('JSON backup can be imported and replaces local data', () async {
    final sourceController = buildController();
    addTearDown(sourceController.dispose);
    await sourceController.initialize();
    final backup = await sourceController.exportBackupJson();

    final targetRepository = FakeMedicationRepository();
    final targetController = MedicationController(
      repository: targetRepository,
      notificationService: FakeNotificationService(),
      clock: () => DateTime(2026, 6, 29, 10),
    );
    addTearDown(targetController.dispose);
    await targetController.initialize();

    await targetController.importBackupJson(backup);

    expect(targetController.lastOperationSucceeded, isTrue);
    expect(targetRepository.medications, hasLength(1));
    expect(targetRepository.medications.single.name, 'Vitamin D');
    expect(targetRepository.logs, hasLength(1));
  });

  test('invalid JSON backup does not replace local data', () async {
    final repository = FakeMedicationRepository(
      medications: <Medication>[medication],
    );
    final controller = MedicationController(
      repository: repository,
      notificationService: FakeNotificationService(),
    );
    addTearDown(controller.dispose);
    await controller.initialize();

    await controller.importBackupJson('{invalid-json');

    expect(controller.lastOperationSucceeded, isFalse);
    expect(repository.medications, hasLength(1));
  });

}
