import 'package:dozunda/src/models/medication.dart';
import 'package:dozunda/src/services/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as timezone;
import 'package:timezone/timezone.dart' as tz;

Medication medication({
  required int id,
  int minute = 480,
  List<int> additional = const <int>[],
  DateTime? endDate,
}) => Medication(
      id: id,
      name: 'İlaç $id',
      dose: '1 tablet',
      kind: MedicationKind.pill,
      reminderMinutes: minute,
      additionalReminderMinutes: additional,
      accentValue: 0xFF167D7F,
      startDate: DateTime(2026, 6, 1),
      endDate: endDate,
    );

void main() {
  setUpAll(() {
    timezone.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
  });

  test('open-ended daily medication creates a recurring occurrence per dose', () {
    final preview = NotificationService().previewPlan(
      <Medication>[
        medication(id: 1, additional: const <int>[1200]),
      ],
      now: DateTime.utc(2026, 6, 28, 7),
    );
    expect(preview.scheduledTimes, hasLength(2));
    expect(preview.wasTruncated, isFalse);
  });

  test('finite treatment creates one-off occurrences in its date range', () {
    final preview = NotificationService().previewPlan(
      <Medication>[
        medication(
          id: 1,
          additional: const <int>[1200],
          endDate: DateTime(2026, 6, 30),
        ),
      ],
      now: DateTime.utc(2026, 6, 28, 7),
    );
    expect(preview.scheduledTimes, hasLength(6));
  });

  test('pending notification plan is capped at sixty entries', () {
    final preview = NotificationService().previewPlan(
      List<Medication>.generate(
        65,
        (index) => medication(id: index + 1, minute: 60 + index),
      ),
      now: DateTime.utc(2026, 6, 28),
    );
    expect(preview.scheduledTimes, hasLength(60));
    expect(preview.wasTruncated, isTrue);
  });
}
