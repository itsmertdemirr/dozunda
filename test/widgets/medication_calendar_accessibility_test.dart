import 'package:dozunda/src/logic/medication_controller.dart';
import 'package:dozunda/src/presentation/widgets/medication_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  testWidgets(
    'calendar does not overflow at narrow width and 200% text scale',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = MedicationController(
        repository: FakeMedicationRepository(),
        notificationService: FakeNotificationService(),
        clock: () => DateTime(2026, 6, 29, 10),
      );
      addTearDown(controller.dispose);
      await controller.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 720),
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: MedicationCalendarView(
                  controller: controller,
                  accentColor: const Color(0xFF167D7F),
                  enableMotion: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(GridView), findsOneWidget);
    },
  );
}
