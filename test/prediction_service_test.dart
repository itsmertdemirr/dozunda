import 'package:flutter_test/flutter_test.dart';
import 'package:dozunda/src/models/medication.dart';
import 'package:dozunda/src/models/medication_log.dart';
import 'package:dozunda/src/services/prediction_service.dart';

void main() {
  Medication medication({int reminderMinutes = 8 * 60}) => Medication(
        id: 1,
        name: 'Tansiyon ilacı',
        dose: '1 tablet',
        kind: MedicationKind.pill,
        reminderMinutes: reminderMinutes,
        additionalReminderMinutes: const <int>[20 * 60],
        accentValue: 0xFF167D7F,
        startDate: DateTime(2026, 1, 1),
      );

  test('recommends a later primary reminder when recent logs drift later', () {
    final subject = medication();
    final base = DateTime(2026, 6, 20, 8);
    final logs = List<MedicationLog>.generate(6, (index) {
      final planned = base.add(Duration(days: index));
      return MedicationLog(
        medicationId: 1,
        scheduledAt: planned,
        takenAt: planned.add(const Duration(minutes: 20)),
      );
    });

    final recommendation = const PredictionService().recommendationFor(
      subject,
      logs,
    );

    expect(recommendation, isNotNull);
    expect(recommendation!.suggestedTimeLabel, '08:20');
  });

  test('ignores skipped and secondary-dose records', () {
    final subject = medication();
    final logs = <MedicationLog>[
      for (var day = 20; day < 24; day++)
        MedicationLog(
          medicationId: 1,
          scheduledAt: DateTime(2026, 6, day, 20),
          takenAt: DateTime(2026, 6, day, 21),
        ),
      MedicationLog(
        medicationId: 1,
        scheduledAt: DateTime(2026, 6, 24, 8),
        takenAt: DateTime(2026, 6, 24, 10),
        status: MedicationLogStatus.skipped,
      ),
    ];

    expect(
      const PredictionService().recommendationFor(subject, logs),
      isNull,
    );
  });

  test('does not recommend changes for small timing differences', () {
    final subject = medication(reminderMinutes: 12 * 60);
    final base = DateTime(2026, 6, 20, 12);
    final logs = List<MedicationLog>.generate(6, (index) {
      final planned = base.add(Duration(days: index));
      return MedicationLog(
        medicationId: 1,
        scheduledAt: planned,
        takenAt: planned.add(Duration(minutes: index.isEven ? 4 : -3)),
      );
    });

    expect(
      const PredictionService().recommendationFor(subject, logs),
      isNull,
    );
  });

  test('limits a single suggestion to one hour', () {
    final subject = medication();
    final base = DateTime(2026, 6, 20, 8);
    final logs = List<MedicationLog>.generate(8, (index) {
      final planned = base.add(Duration(days: index));
      return MedicationLog(
        medicationId: 1,
        scheduledAt: planned,
        takenAt: planned.add(const Duration(hours: 3)),
      );
    });

    final recommendation = const PredictionService().recommendationFor(
      subject,
      logs,
    );

    expect(recommendation, isNotNull);
    expect(recommendation!.suggestedTimeLabel, '09:00');
  });
}
