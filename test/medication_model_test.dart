import 'package:flutter_test/flutter_test.dart';
import 'package:dozunda/src/models/medication.dart';

void main() {
  group('Medication schedule', () {
    test('normalizes, de-duplicates and sorts reminder times', () {
      final medication = Medication(
        name: 'Vitamin',
        dose: '1 kapsül',
        kind: MedicationKind.pill,
        reminderMinutes: 20 * 60,
        additionalReminderMinutes: const <int>[8 * 60, 20 * 60, 8 * 60],
        accentValue: 0xFF087E8B,
        startDate: DateTime(2026, 6, 1),
      );

      expect(medication.allReminderMinutes, <int>[8 * 60, 20 * 60]);
      expect(medication.reminderLabel, '08:00 • 20:00');
    });

    test('respects weekdays and inclusive treatment date range', () {
      final medication = Medication(
        name: 'İlaç',
        dose: '1 tablet',
        kind: MedicationKind.pill,
        reminderMinutes: 9 * 60,
        accentValue: 0xFF087E8B,
        startDate: DateTime(2026, 6, 1),
        endDate: DateTime(2026, 6, 30),
        weekdays: const <int>{DateTime.monday, DateTime.wednesday},
      );

      expect(medication.isScheduledOn(DateTime(2026, 6, 1)), isTrue);
      expect(medication.isScheduledOn(DateTime(2026, 6, 3)), isTrue);
      expect(medication.isScheduledOn(DateTime(2026, 6, 2)), isFalse);
      expect(medication.isScheduledOn(DateTime(2026, 7, 1)), isFalse);
    });

    test('round-trips through database map without losing fields', () {
      final original = Medication(
        id: 42,
        name: 'Antibiyotik',
        dose: '500 mg',
        kind: MedicationKind.pill,
        reminderMinutes: 8 * 60,
        additionalReminderMinutes: const <int>[16 * 60, 23 * 60],
        accentValue: 0xFFD94B73,
        isActive: true,
        startDate: DateTime(2026, 6, 10),
        endDate: DateTime(2026, 6, 17),
        weekdays: const <int>{1, 2, 3, 4, 5, 6, 7},
        instructions: 'Bol su ile',
        withFood: true,
        isCritical: true,
        createdAt: DateTime(2026, 6, 9, 12),
        updatedAt: DateTime(2026, 6, 9, 13),
      );

      final restored = Medication.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.allReminderMinutes, original.allReminderMinutes);
      expect(restored.endDate, original.endDate);
      expect(restored.weekdays, original.weekdays);
      expect(restored.instructions, original.instructions);
      expect(restored.withFood, isTrue);
      expect(restored.isCritical, isTrue);
    });
  });
}
