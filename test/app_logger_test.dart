import 'package:dozunda/src/core/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    AppLogger.clear();
    AppLogger.setConsoleOutputEnabled(false);
  });
  tearDown(() => AppLogger.setConsoleOutputEnabled(true));

  test('sanitizes email, identifiers and secrets', () {
    final sanitized = AppLogger.sanitize(
      'mail=user@example.com token:abc123 tc=12345678901 card=1234567812345678',
    );
    expect(sanitized, isNot(contains('user@example.com')));
    expect(sanitized, isNot(contains('abc123')));
    expect(sanitized, isNot(contains('12345678901')));
    expect(sanitized, isNot(contains('1234567812345678')));
  });

  test('keeps a bounded recent log buffer', () {
    AppLogger.setMinimumLevel(AppLogLevel.debug);
    for (var index = 0; index < 520; index++) {
      AppLogger.info('entry-$index');
    }
    expect(AppLogger.recent(limit: 1000), hasLength(500));
    expect(AppLogger.exportText(), contains('entry-519'));
    expect(AppLogger.exportText(), isNot(contains('entry-0')));
  });
}
