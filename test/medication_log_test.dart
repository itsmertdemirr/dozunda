import 'package:flutter_test/flutter_test.dart';
import 'package:dozunda/src/models/medication_log.dart';

void main() {
  group('MedicationLog', () {
    test('treats a dose within 30 minutes as on time', () {
      final scheduled = DateTime(2026, 6, 28, 9);
      final log = MedicationLog(
        medicationId: 1,
        scheduledAt: scheduled,
        takenAt: scheduled.add(const Duration(minutes: 30)),
      );

      expect(log.isTaken, isTrue);
      expect(log.isOnTime, isTrue);
      expect(log.delayMinutes, 30);
    });

    test('marks skipped doses without counting them as taken', () {
      final scheduled = DateTime(2026, 6, 28, 9);
      final log = MedicationLog(
        medicationId: 1,
        scheduledAt: scheduled,
        takenAt: scheduled.add(const Duration(minutes: 5)),
        status: MedicationLogStatus.skipped,
        note: 'Doktor talimatı',
      );

      expect(log.isSkipped, isTrue);
      expect(log.isTaken, isFalse);
      expect(log.isOnTime, isFalse);
    });

    test('round-trips status and note through a database map', () {
      final original = MedicationLog(
        id: 12,
        medicationId: 4,
        scheduledAt: DateTime(2026, 6, 28, 20),
        takenAt: DateTime(2026, 6, 28, 20, 45),
        status: MedicationLogStatus.taken,
        note: '  Yemekten sonra  ',
      );

      final restored = MedicationLog.fromMap(original.toMap());

      expect(restored.id, 12);
      expect(restored.medicationId, 4);
      expect(restored.scheduledAt, original.scheduledAt);
      expect(restored.takenAt, original.takenAt);
      expect(restored.status, MedicationLogStatus.taken);
      expect(restored.note, 'Yemekten sonra');
      expect(restored.isOnTime, isFalse);
    });
  });
}
