import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/app_services.dart';
import 'src/core/app_logger.dart';
import 'src/core/global_error_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GlobalErrorHandler.install();

  await GlobalErrorHandler.run(() async {
    final services = AppServices.production();
    await services.notifications.initialize();
    runApp(MedicationApp(services: services));
  });

  if (kDebugMode) {
    AppLogger.info('Dozunda bootstrap completed.');
  }
}
