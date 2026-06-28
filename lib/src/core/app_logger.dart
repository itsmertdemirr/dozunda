import 'dart:math';

import 'package:flutter/foundation.dart';

/// In-memory, privacy-aware application logger.
///
/// No health payload is persisted automatically. Release builds redact common
/// identifiers and keep only a bounded diagnostic buffer that the user can
/// explicitly export from Settings.
enum AppLogLevel { debug, info, warning, error, fatal }

abstract final class AppLogger {
  static AppLogLevel _minimumLevel =
      kDebugMode ? AppLogLevel.debug : AppLogLevel.warning;
  static const int _maxEntries = 500;
  static final List<String> _entries = <String>[];
  static bool _consoleOutputEnabled = true;

  static void setMinimumLevel(AppLogLevel value) => _minimumLevel = value;

  @visibleForTesting
  static void setConsoleOutputEnabled(bool value) =>
      _consoleOutputEnabled = value;

  static void debug(String message, [Object? error, StackTrace? stackTrace]) =>
      _write(AppLogLevel.debug, message, error, stackTrace);

  static void info(String message, [Object? error, StackTrace? stackTrace]) =>
      _write(AppLogLevel.info, message, error, stackTrace);

  static void warning(
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) =>
      _write(AppLogLevel.warning, message, error, stackTrace);

  static void error(String message, Object error, StackTrace stackTrace) =>
      _write(AppLogLevel.error, message, error, stackTrace);

  static void fatal(String message, Object error, StackTrace stackTrace) =>
      _write(AppLogLevel.fatal, message, error, stackTrace);

  static List<String> recent({int limit = 100}) {
    final safeLimit = limit < 0
        ? 0
        : limit > _maxEntries
            ? _maxEntries
            : limit;
    final start = max<int>(0, _entries.length - safeLimit);
    return List<String>.unmodifiable(_entries.sublist(start));
  }

  static String exportText({int limit = _maxEntries}) =>
      recent(limit: limit).join('\n');

  static void clear() => _entries.clear();

  @visibleForTesting
  static String sanitize(String input) {
    return input
        .replaceAll(
          RegExp(r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b'),
          '***@***.***',
        )
        .replaceAll(RegExp(r'\b\d{11}\b'), '***********')
        .replaceAll(RegExp(r'\b\d{16}\b'), '****************')
        .replaceAll(
          RegExp(
            r'(token|password|secret|key)\s*[:=]\s*[^\s,;]+',
            caseSensitive: false,
          ),
          r'$1=***',
        );
  }

  static void _write(
    AppLogLevel level,
    String message,
    Object? error,
    StackTrace? stackTrace,
  ) {
    if (level.index < _minimumLevel.index) return;

    final safeMessage = sanitize(message);
    final timestamp = DateTime.now().toUtc().toIso8601String();
    final levelName = level.name.toUpperCase();
    final safeError = error == null ? '' : ' | ${sanitize(error.toString())}';
    final entry = '[$timestamp] [$levelName] $safeMessage$safeError';

    _entries.add(entry);
    if (_entries.length > _maxEntries) {
      _entries.removeRange(0, _entries.length - _maxEntries);
    }

    if (kDebugMode && _consoleOutputEnabled) {
      debugPrint(entry);
      if (stackTrace != null && level.index >= AppLogLevel.error.index) {
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }
}
