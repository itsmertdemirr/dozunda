import 'package:flutter_test/flutter_test.dart';
import 'package:dozunda/src/models/medication.dart';
import 'package:dozunda/src/models/medication_schedule_revision.dart';

void main() {
  Medication medication({
    bool isActive = true,
    bool isArchived = false,
    int reminderMinutes = 8 * 60,
  }) {
    return Medication(
      id: 7,
      name: 'Planlı ilaç',
      dose: '1 tablet',
      kind: MedicationKind.pill,
      reminderMinutes: reminderMinutes,
      additionalReminderMinutes: const <int>[20 * 60],
      accentValue: 0xFF167D7F,
      isActive: isActive,
      isArchived: isArchived,
      startDate: DateTime(2026, 6, 1),
      weekdays: const <int>{1, 3, 5},
      instructions: 'Tok karnına',
      withFood: true,
      isCritical: true,
      createdAt: DateTime(2026, 6, 1, 7),
      updatedAt: DateTime(2026, 6, 1, 7),
    );
  }

  group('MedicationScheduleRevision', () {
    test('uses an inclusive start and exclusive end boundary', () {
      final revision = MedicationScheduleRevision(
        medication: medication(),
        effectiveFrom: DateTime(2026, 6, 10, 9),
        effectiveUntil: DateTime(2026, 6, 12, 9),
      );

      expect(revision.contains(DateTime(2026, 6, 10, 8, 59)), isFalse);
      expect(revision.contains(DateTime(2026, 6, 10, 9)), isTrue);
      expect(revision.contains(DateTime(2026, 6, 12, 8, 59)), isTrue);
      expect(revision.contains(DateTime(2026, 6, 12, 9)), isFalse);
    });

    test('round-trips the immutable plan snapshot', () {
      final original = MedicationScheduleRevision(
        id: 3,
        medication: medication(isActive: false, isArchived: true),
        effectiveFrom: DateTime(2026, 6, 10, 9),
        effectiveUntil: DateTime(2026, 6, 20, 13, 30),
      );

      final restored = MedicationScheduleRevision.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.medicationId, 7);
      expect(restored.effectiveFrom, original.effectiveFrom);
      expect(restored.effectiveUntil, original.effectiveUntil);
      expect(restored.medication.allReminderMinutes, <int>[480, 1200]);
      expect(restored.medication.weekdays, <int>{1, 3, 5});
      expect(restored.medication.isActive, isFalse);
      expect(restored.medication.isArchived, isTrue);
      expect(restored.medication.withFood, isTrue);
      expect(restored.medication.isCritical, isTrue);
    });

    test('open-ended revisions remain valid after their start', () {
      final revision = MedicationScheduleRevision(
        medication: medication(),
        effectiveFrom: DateTime(2026, 6, 1),
      );

      expect(revision.contains(DateTime(2030, 1, 1)), isTrue);
    });
  });
}
