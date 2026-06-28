import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/widget_harness.dart';

void main() {
  testWidgets(
    'mobile layout uses bottom navigation and renders empty plan',
    (tester) async {
      await pumpHomeScreen(tester);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.text('İlk ilaç planını oluştur'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('%0'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'bottom navigation opens calendar and insights tabs',
    (tester) async {
      await pumpHomeScreen(tester);

      await tester.tap(find.byIcon(Icons.calendar_month_outlined));
      await tester.pumpAndSettle();
      expect(find.text('İlaç takvimi'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();
      expect(find.textContaining('SAĞLIK'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'settings exposes export actions and the GitHub-only developer card',
    (tester) async {
      await pumpHomeScreen(tester);

      await tester.tap(find.byIcon(Icons.tune_outlined));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Mert Demir'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Mert Demir'), findsOneWidget);
      expect(find.text('@itsmertdemirr'), findsOneWidget);
      expect(find.text('Yedeği dışa aktar'), findsOneWidget);
      expect(find.text('Yedekten içe aktar'), findsOneWidget);
      expect(
        find.text('Doz geçmişini CSV olarak dışa aktar'),
        findsOneWidget,
      );
      expect(find.text('Dozunda v1.0.10'), findsOneWidget);
      expect(find.textContaining('iOS entegrasyonu'), findsNothing);
      expect(find.textContaining('gmail'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('tablet layout switches to NavigationRail', (tester) async {
    await pumpHomeScreen(tester, size: const Size(1024, 900));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
