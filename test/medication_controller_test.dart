import 'package:dozunda/src/logic/medication_controller.dart';
import 'package:dozunda/src/models/medication.dart';
import 'package:dozunda/src/models/medication_log.dart';
import 'package:dozunda/src/models/medication_schedule_revision.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  final now = DateTime(2026, 6, 29, 10);

  Medication medicine({int id = 1, int minute = 480}) => Medication(
        id: id,
        name: 'İlaç $id',
        dose: '1 tablet',
        kind: MedicationKind.pill,
        reminderMinutes: minute,
        accentValue: 0xFF167D7F,
        startDate: DateTime(2026, 6, 1),
        createdAt: DateTime(2026, 6, 1),
      );

  test('initialization loads schedules and plans notifications', () async {
    final medication = medicine();
    final repository = FakeMedicationRepository(
      medications: <Medication>[medication],
      revisions: <MedicationScheduleRevision>[
        MedicationScheduleRevision(
          medication: medication,
          effectiveFrom: DateTime(2026, 6, 1),
        ),
      ],
    );
    final notifications = FakeNotificationService();
    final controller = MedicationController(
      repository: repository,
      notificationService: notifications,
      clock: () => now,
    );
    await controller.initialize();
    expect(repository.prepared, isTrue);
    expect(controller.isLoading, isFalse);
    expect(controller.activeMedicationCount, 1);
    expect(notifications.scheduleCalls, 1);
  });

  test('today doses are ordered and progress uses taken records', () async {
    final first = medicine(id: 1, minute: 480);
    final second = medicine(id: 2, minute: 720);
    final repository = FakeMedicationRepository(
      medications: <Medication>[second, first],
      revisions: <MedicationScheduleRevision>[
        MedicationScheduleRevision(medication: first, effectiveFrom: DateTime(2026, 6, 1)),
        MedicationScheduleRevision(medication: second, effectiveFrom: DateTime(2026, 6, 1)),
      ],
      logs: <MedicationLog>[
        MedicationLog(
          medicationId: 1,
          scheduledAt: DateTime(2026, 6, 29, 8),
          takenAt: DateTime(2026, 6, 29, 8, 4),
        ),
      ],
    );
    final controller = MedicationController(
      repository: repository,
      notificationService: FakeNotificationService(),
      clock: () => now,
    );
    await controller.initialize();
    final doses = controller.scheduledDosesForDate(now);
    expect(doses.map((item) => item.scheduledAt.hour), <int>[8, 12]);
    expect(controller.todayProgress, 0.5);
  });

  test('skipping and undoing a dose updates repository state', () async {
    final medication = medicine();
    final repository = FakeMedicationRepository(
      medications: <Medication>[medication],
      revisions: <MedicationScheduleRevision>[
        MedicationScheduleRevision(medication: medication, effectiveFrom: DateTime(2026, 6, 1)),
      ],
    );
    final controller = MedicationController(
      repository: repository,
      notificationService: FakeNotificationService(),
      clock: () => now,
    );
    await controller.initialize();
    final scheduled = DateTime(2026, 6, 29, 8);
    await controller.skipDose(medication, scheduled);
    expect(repository.logs.single.status, MedicationLogStatus.skipped);
    await controller.undoDose(medication, scheduled);
    expect(repository.logs, isEmpty);
  });
}
