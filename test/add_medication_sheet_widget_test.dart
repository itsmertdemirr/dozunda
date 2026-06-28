import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/widget_harness.dart';

void main() {
  testWidgets(
    'medication editor stays responsive on a 320px viewport',
    (tester) async {
      await pumpHomeScreen(tester, size: const Size(320, 720));
      await openAddMedicationSheet(tester);

      expect(find.text('Yeni ilaç planı'), findsOneWidget);
      expect(find.text('Hap'), findsOneWidget);
      expect(find.text('Şurup'), findsOneWidget);
      expect(find.text('Enjeksiyon'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'medication editor supports 200 percent text scaling',
    (tester) async {
      await pumpHomeScreen(
        tester,
        size: const Size(390, 844),
        textScaleFactor: 2,
      );
      await openAddMedicationSheet(tester);

      expect(find.text('Yeni ilaç planı'), findsOneWidget);
      expect(find.text('İlaç bilgileri'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'changing medication kind refreshes dose presets',
    (tester) async {
      await pumpHomeScreen(tester);
      await openAddMedicationSheet(tester);

      await tester.tap(find.text('Şurup'));
      await tester.pumpAndSettle();

      expect(find.text('5 ml'), findsOneWidget);
      expect(find.text('10 ml'), findsOneWidget);
      expect(find.text('1 ölçek'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('valid form creates a medication plan', (tester) async {
    final harness = await pumpHomeScreen(tester);
    await openAddMedicationSheet(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Vitamin D');
    await tester.enterText(fields.at(1), '1 tablet');
    await tester.scrollUntilVisible(
      find.text('Planı oluştur'),
      320,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Planı oluştur'));
    await tester.pumpAndSettle();

    expect(harness.controller.medications, hasLength(1));
    expect(harness.controller.medications.single.name, 'Vitamin D');
    expect(find.text('Yeni ilaç planı'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'dose and time choices keep readable foreground colors',
    (tester) async {
      await pumpHomeScreen(tester);
      await openAddMedicationSheet(tester);

      final doseChip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, '1 tablet'),
      );
      final timeChip = tester.widget<InputChip>(find.byType(InputChip).first);
      final addTimeChip = tester.widget<ActionChip>(find.byType(ActionChip));

      expect(doseChip.labelStyle?.color, isNotNull);
      expect(timeChip.labelStyle?.color, isNotNull);
      expect(addTimeChip.labelStyle?.color, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );

}
