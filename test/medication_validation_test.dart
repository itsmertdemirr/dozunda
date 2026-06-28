import 'package:dozunda/src/core/app_failure.dart';
import 'package:dozunda/src/models/medication.dart';
import 'package:flutter_test/flutter_test.dart';

Medication validMedication({
  String name = 'İlaç',
  String dose = '1 tablet',
  int reminderMinutes = 480,
  Iterable<int> weekdays = const <int>{1, 2, 3, 4, 5, 6, 7},
  DateTime? startDate,
  DateTime? endDate,
}) => Medication(
      name: name,
      dose: dose,
      kind: MedicationKind.pill,
      reminderMinutes: reminderMinutes,
      accentValue: 0xFF167D7F,
      weekdays: weekdays,
      startDate: startDate ?? DateTime(2026, 6, 1),
      endDate: endDate,
    );

void main() {
  test('empty medication name and dose are rejected', () {
    expect(() => validMedication(name: ' '), throwsA(isA<AppFailure>()));
    expect(() => validMedication(dose: ''), throwsA(isA<AppFailure>()));
  });

  test('reminder minute must be inside one day', () {
    expect(
      () => validMedication(reminderMinutes: -1),
      throwsA(isA<AppFailure>()),
    );
    expect(
      () => validMedication(reminderMinutes: 1440),
      throwsA(isA<AppFailure>()),
    );
  });

  test('weekdays must be 1 through 7', () {
    expect(
      () => validMedication(weekdays: const <int>{0, 1}),
      throwsA(isA<AppFailure>()),
    );
  });

  test('end date cannot precede start date', () {
    expect(
      () => validMedication(
        startDate: DateTime(2026, 6, 10),
        endDate: DateTime(2026, 6, 9),
      ),
      throwsA(isA<AppFailure>()),
    );
  });

  test('copyWith returns a new immutable model', () {
    final original = validMedication(name: 'A');
    final changed = original.copyWith(name: 'B');
    expect(original.name, 'A');
    expect(changed.name, 'B');
    expect(identical(original, changed), isFalse);
  });
}
