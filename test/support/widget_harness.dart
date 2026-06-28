import 'package:dozunda/src/l10n/app_localizations.dart';
import 'package:dozunda/src/logic/medication_controller.dart';
import 'package:dozunda/src/presentation/home/home_screen.dart';
import 'package:dozunda/src/presentation/personalization/app_personalization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class HomeWidgetHarness {
  const HomeWidgetHarness({
    required this.controller,
    required this.personalization,
  });

  final MedicationController controller;
  final AppPersonalizationController personalization;
}

Future<HomeWidgetHarness> pumpHomeScreen(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScaleFactor = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(() {
    tester.view
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });

  final controller = MedicationController(
    repository: FakeMedicationRepository(),
    notificationService: FakeNotificationService(),
    clock: () => DateTime(2026, 6, 29, 10),
  );
  await controller.initialize();
  final personalization = AppPersonalizationController(
    preferences: MemoryPersonalizationPreferences(),
    migrateLegacyPreferences: false,
  );
  await personalization.load();
  addTearDown(() {
    controller.dispose();
    personalization.dispose();
  });

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('tr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF087E8B),
      ),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(textScaleFactor),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeScreen(
        controller: controller,
        personalizationController: personalization,
        onAppLockChanged: (_) async => true,
      ),
    ),
  );
  await tester.pumpAndSettle();

  return HomeWidgetHarness(
    controller: controller,
    personalization: personalization,
  );
}

Future<void> openAddMedicationSheet(WidgetTester tester) async {
  final addButton = find.text('İlk ilacı ekle');
  await tester.scrollUntilVisible(
    addButton,
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(addButton);
  await tester.pumpAndSettle();
}
