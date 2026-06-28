import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('yayınlama scripti analizde bilgi seviyesini engelleyici yapmaz', () {
    final script = File('tools/publish-github.ps1').readAsStringSync();
    expect(script, contains('flutter analyze --no-fatal-infos'));
    expect(script, isNot(contains('flutter analyze --no-fatal-warnings')));
  });

  test('arayüz uygulamalarında override işaretleri korunur', () {
    final repository =
        File('lib/src/data/medication_repository.dart').readAsStringSync();
    final notifications =
        File('lib/src/services/notification_service.dart').readAsStringSync();
    expect(
      RegExp(r'@override\s+Future<void> prepareUserDatabase')
          .hasMatch(repository),
      isTrue,
    );
    expect(
      RegExp(r'@override\s+NotificationHealth get health')
          .hasMatch(notifications),
      isTrue,
    );
  });
}
