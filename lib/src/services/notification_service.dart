import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as timezone;
import 'package:timezone/timezone.dart' as tz;

import '../core/app_logger.dart';
import '../models/medication.dart';

enum NotificationHealth { ready, permissionDenied, degraded, unavailable }

class NotificationPlanPreview {
  const NotificationPlanPreview({
    required this.scheduledTimes,
    required this.wasTruncated,
  });

  final List<DateTime> scheduledTimes;
  final bool wasTruncated;
}


abstract interface class NotificationServiceBase {
  NotificationHealth get health;
  String? get statusMessage;
  String get timezoneName;
  bool get isReady;
  Future<void> initialize({bool requestPermissions = true});
  Future<void> scheduleReminders(List<Medication> medications);
  Future<void> showTakenFeedback(Medication medication);
}

class NotificationService implements NotificationServiceBase {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _maxPendingNotifications = 60;

  final FlutterLocalNotificationsPlugin _plugin;
  NotificationHealth _health = NotificationHealth.unavailable;
  String? _statusMessage;
  bool _isReady = false;
  bool _usedTimezoneFallback = false;
  bool _exactAlarmPermissionRequested = false;
  bool _canRequestPermissions = true;
  String _timezoneName = 'UTC';

  @override
  NotificationHealth get health => _health;
  @override
  String? get statusMessage => _statusMessage;
  @override
  String get timezoneName => _timezoneName;
  @override
  bool get isReady => _isReady;

  @override
  Future<void> initialize({bool requestPermissions = true}) async {
    _canRequestPermissions = requestPermissions;
    if (_isReady || kIsWeb) {
      if (kIsWeb) {
        _health = NotificationHealth.unavailable;
        _statusMessage = 'Web sürümünde yerel bildirim desteği sınırlıdır.';
      }
      return;
    }

    try {
      timezone.initializeTimeZones();
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      _timezoneName = localTimezone.identifier;
      try {
        tz.setLocalLocation(tz.getLocation(_timezoneName));
      } catch (_) {
        _usedTimezoneFallback = true;
        _timezoneName = 'UTC';
        tz.setLocalLocation(tz.UTC);
      }

      const android = AndroidInitializationSettings('@drawable/ic_notification');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      final initialized = await _plugin.initialize(
        settings: const InitializationSettings(android: android, iOS: ios),
      );
      if (initialized != true) {
        _health = NotificationHealth.unavailable;
        _statusMessage = 'Bildirim sistemi başlatılamadı.';
        return;
      }

      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final androidGranted = requestPermissions
          ? await androidPlugin?.requestNotificationsPermission()
          : null;
      final iosGranted = requestPermissions
          ? await _plugin
              .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin>()
              ?.requestPermissions(alert: true, badge: true, sound: true)
          : null;

      final explicitlyDenied = androidGranted == false || iosGranted == false;
      _isReady = !explicitlyDenied;
      if (explicitlyDenied) {
        _health = NotificationHealth.permissionDenied;
        _statusMessage = 'Bildirim izni kapalı. Hatırlatmalar gösterilemez.';
      } else if (_usedTimezoneFallback) {
        _health = NotificationHealth.degraded;
        _statusMessage =
            'Cihaz saat dilimi tanınamadı; bildirim saatlerini kontrol edin.';
      } else {
        _health = NotificationHealth.ready;
        _statusMessage = null;
      }
    } catch (error, stackTrace) {
      _isReady = false;
      _health = NotificationHealth.unavailable;
      _statusMessage = 'Bildirim sistemi kullanılamıyor.';
      AppLogger.warning('Bildirim sistemi başlatılamadı', error, stackTrace);
    }
  }

  @override
  Future<void> scheduleReminders(List<Medication> medications) async {
    if (!_isReady) return;

    try {
      await _plugin.cancelAll();
      final plan = _buildSchedulePlan(medications);
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      var exactGranted = await androidPlugin?.canScheduleExactNotifications();
      if (exactGranted == false &&
          _canRequestPermissions &&
          !_exactAlarmPermissionRequested) {
        _exactAlarmPermissionRequested = true;
        exactGranted = await androidPlugin?.requestExactAlarmsPermission();
      }
      var usedFallback = exactGranted == false;

      for (final occurrence in plan.occurrences) {
        final medication = occurrence.medication;
        final scheduleMode = usedFallback
            ? AndroidScheduleMode.inexactAllowWhileIdle
            : AndroidScheduleMode.exactAllowWhileIdle;
        try {
          await _plugin.zonedSchedule(
            id: _notificationId(occurrence.key),
            title: medication.isCritical
                ? 'Kritik ilaç zamanı'
                : 'İlaç zamanı',
            body: '${medication.name} • ${medication.dose}',
            scheduledDate: occurrence.at,
            notificationDetails: _detailsFor(medication),
            androidScheduleMode: scheduleMode,
            matchDateTimeComponents: occurrence.repeat,
            payload:
                'medication:${medication.id}:${occurrence.at.toIso8601String()}',
          );
        } catch (_) {
          if (usedFallback) rethrow;
          usedFallback = true;
          await _plugin.zonedSchedule(
            id: _notificationId(occurrence.key),
            title: medication.isCritical
                ? 'Kritik ilaç zamanı'
                : 'İlaç zamanı',
            body: '${medication.name} • ${medication.dose}',
            scheduledDate: occurrence.at,
            notificationDetails: _detailsFor(medication),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: occurrence.repeat,
            payload:
                'medication:${medication.id}:${occurrence.at.toIso8601String()}',
          );
        }
      }

      final warnings = <String>[];
      if (_usedTimezoneFallback) {
        warnings.add('Saat dilimi doğrulanamadı.');
      }
      if (usedFallback) {
        warnings.add('Tam zaman alarm izni kapalı; bildirimler gecikebilir.');
      }
      if (plan.wasTruncated) {
        warnings.add(
          'İşletim sistemi sınırı nedeniyle en yakın '
          '$_maxPendingNotifications hatırlatma planlandı.',
        );
      }
      _health = warnings.isEmpty
          ? NotificationHealth.ready
          : NotificationHealth.degraded;
      _statusMessage = warnings.isEmpty ? null : warnings.join(' ');
    } catch (error, stackTrace) {
      _health = NotificationHealth.degraded;
      _statusMessage = 'Bazı hatırlatmalar planlanamadı. İzinleri kontrol edin.';
      AppLogger.warning('Hatırlatmalar planlanamadı', error, stackTrace);
    }
  }

  @override
  Future<void> showTakenFeedback(Medication medication) async {
    if (!_isReady) return;
    try {
      await _plugin.show(
        id: 1900000000 + ((medication.id ?? 0) % 1000000),
        title: 'Doz kaydedildi',
        body: '${medication.name} içildi olarak işaretlendi.',
        notificationDetails: _detailsFor(medication),
      );
    } catch (error, stackTrace) {
      AppLogger.warning('Doz geri bildirimi gösterilemedi', error, stackTrace);
    }
  }

  @visibleForTesting
  NotificationPlanPreview previewPlan(
    List<Medication> medications, {
    DateTime? now,
  }) {
    timezone.initializeTimeZones();
    final effectiveNow = now == null
        ? tz.TZDateTime.now(tz.local)
        : tz.TZDateTime.from(now, tz.local);
    final plan = _buildSchedulePlan(medications, now: effectiveNow);
    return NotificationPlanPreview(
      scheduledTimes: plan.occurrences
          .map<DateTime>((item) => item.at)
          .toList(growable: false),
      wasTruncated: plan.wasTruncated,
    );
  }

  _SchedulePlan _buildSchedulePlan(
    List<Medication> medications, {
    tz.TZDateTime? now,
  }) {
    final effectiveNow = now ?? tz.TZDateTime.now(tz.local);
    final candidates = <_ReminderOccurrence>[];

    for (final medication in medications) {
      if (!medication.isActive || medication.isArchived) continue;
      if (medication.endDate == null) {
        candidates.addAll(_recurringOccurrences(medication, effectiveNow));
      } else {
        candidates.addAll(_fixedOccurrences(medication, effectiveNow));
      }
    }

    candidates.sort((a, b) => a.at.compareTo(b.at));
    final wasTruncated = candidates.length > _maxPendingNotifications;
    return _SchedulePlan(
      candidates.take(_maxPendingNotifications).toList(growable: false),
      wasTruncated: wasTruncated,
    );
  }

  Iterable<_ReminderOccurrence> _recurringOccurrences(
    Medication medication,
    tz.TZDateTime now,
  ) sync* {
    final id = medication.id ?? medication.name.hashCode;
    final everyDay = medication.weekdays.length == 7;
    for (final minutes in medication.allReminderMinutes) {
      if (everyDay) {
        final at = _nextDailyOccurrence(medication, minutes, now);
        yield _ReminderOccurrence(
          medication,
          at,
          key: '$id:daily:$minutes',
          repeat: DateTimeComponents.time,
        );
        continue;
      }
      final weekdays = medication.weekdays.toList()..sort();
      for (final weekday in weekdays) {
        final at = _nextWeeklyOccurrence(
          medication,
          weekday,
          minutes,
          now,
        );
        yield _ReminderOccurrence(
          medication,
          at,
          key: '$id:weekly:$weekday:$minutes',
          repeat: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    }
  }

  Iterable<_ReminderOccurrence> _fixedOccurrences(
    Medication medication,
    tz.TZDateTime now,
  ) sync* {
    final endDate = medication.endDate!;
    final start = _laterDate(_dateOnly(now), medication.startDate);
    final latest = _dateOnly(endDate);
    final maximum = _dateOnly(now.add(const Duration(days: 366)));
    final boundedEnd = latest.isBefore(maximum) ? latest : maximum;
    if (start.isAfter(boundedEnd)) return;

    final days = boundedEnd.difference(start).inDays;
    for (var offset = 0; offset <= days; offset++) {
      final date = start.add(Duration(days: offset));
      if (!medication.isScheduledOn(date)) continue;
      for (final minutes in medication.allReminderMinutes) {
        final at = _atLocalMinute(date, minutes);
        if (!at.isAfter(now)) continue;
        yield _ReminderOccurrence(
          medication,
          at,
          key: '${medication.id}:once:${at.toIso8601String()}',
        );
      }
    }
  }

  tz.TZDateTime _nextDailyOccurrence(
    Medication medication,
    int minutes,
    tz.TZDateTime now,
  ) {
    var date = _laterDate(_dateOnly(now), medication.startDate);
    for (var offset = 0; offset <= 8; offset++) {
      final candidateDate = date.add(Duration(days: offset));
      final candidate = _atLocalMinute(candidateDate, minutes);
      if (medication.isScheduledOn(candidateDate) && candidate.isAfter(now)) {
        return candidate;
      }
    }
    return _atLocalMinute(date.add(const Duration(days: 1)), minutes);
  }

  tz.TZDateTime _nextWeeklyOccurrence(
    Medication medication,
    int weekday,
    int minutes,
    tz.TZDateTime now,
  ) {
    final date = _laterDate(_dateOnly(now), medication.startDate);
    for (var offset = 0; offset <= 14; offset++) {
      final candidateDate = date.add(Duration(days: offset));
      final candidate = _atLocalMinute(candidateDate, minutes);
      if (candidateDate.weekday == weekday &&
          medication.isScheduledOn(candidateDate) &&
          candidate.isAfter(now)) {
        return candidate;
      }
    }
    return _atLocalMinute(date.add(const Duration(days: 7)), minutes);
  }

  tz.TZDateTime _atLocalMinute(DateTime date, int minutes) {
    return tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      minutes ~/ 60,
      minutes % 60,
    );
  }

  DateTime _laterDate(DateTime first, DateTime second) {
    final left = _dateOnly(first);
    final right = _dateOnly(second);
    return left.isAfter(right) ? left : right;
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  int _notificationId(String source) {
    var hash = 0x811C9DC5;
    for (final unit in source.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7FFFFFFF;
    }
    return hash;
  }

  NotificationDetails _detailsFor(Medication medication) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        medication.isCritical ? 'critical_medicine' : 'medicine_reminders',
        medication.isCritical ? 'Kritik ilaçlar' : 'İlaç hatırlatmaları',
        channelDescription: medication.isCritical
            ? 'Önemli ilaç dozları için yüksek öncelikli hatırlatmalar'
            : 'Planlanan ilaç dozları için günlük hatırlatmalar',
        color: Color(medication.accentValue),
        importance: medication.isCritical ? Importance.max : Importance.high,
        priority: medication.isCritical ? Priority.max : Priority.high,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.private,
      ),
      iOS: const DarwinNotificationDetails(
        threadIdentifier: 'medication-reminders',
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
  }
}

class _SchedulePlan {
  const _SchedulePlan(this.occurrences, {required this.wasTruncated});

  final List<_ReminderOccurrence> occurrences;
  final bool wasTruncated;
}

class _ReminderOccurrence {
  const _ReminderOccurrence(
    this.medication,
    this.at, {
    required this.key,
    this.repeat,
  });

  final Medication medication;
  final tz.TZDateTime at;
  final String key;
  final DateTimeComponents? repeat;
}
