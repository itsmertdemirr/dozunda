import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_logger.dart';

abstract final class GlobalErrorHandler {
  static void install() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      AppLogger.fatal(
        'Flutter framework error',
        details.exception,
        details.stack ?? StackTrace.current,
      );
    };

    PlatformDispatcher.instance.onError = (error, stackTrace) {
      AppLogger.fatal('Uncaught platform/isolate error', error, stackTrace);
      return true;
    };
  }

  static Future<void> run(FutureOr<void> Function() body) async {
    await runZonedGuarded<Future<void>>(
      () async => body(),
      (error, stackTrace) {
        AppLogger.fatal('Uncaught zone error', error, stackTrace);
        if (kDebugMode) {
          debugPrint('Dozunda reached the global error boundary.');
        }
      },
    );
  }
}
