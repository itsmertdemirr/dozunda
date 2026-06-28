import 'dart:collection';

import '../core/app_failure.dart';

enum MedicationKind { pill, syrup, injection }

class Medication {
  Medication({
    this.id,
    required String name,
    required String dose,
    required this.kind,
    required int reminderMinutes,
    Iterable<int> additionalReminderMinutes = const <int>[],
    required this.accentValue,
    this.isActive = true,
    this.isArchived = false,
    DateTime? startDate,
    this.endDate,
    Iterable<int> weekdays = const <int>{1, 2, 3, 4, 5, 6, 7},
    String instructions = '',
    this.withFood = false,
    this.isCritical = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : name = _validatedText(name, 'İlaç adı'),
        dose = _validatedText(dose, 'Doz'),
        reminderMinutes = _validatedMinute(reminderMinutes),
        additionalReminderMinutes = UnmodifiableListView<int>(
          _normalizeAdditional(additionalReminderMinutes, reminderMinutes),
        ),
        startDate = _dateOnly(startDate ?? DateTime.now()),
        weekdays = UnmodifiableSetView<int>(_normalizeWeekdays(weekdays)),
        instructions = instructions.trim(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now() {
    final finish = endDate == null ? null : _dateOnly(endDate!);
    if (finish != null && finish.isBefore(this.startDate)) {
      throw const AppFailure(
        'Bitiş tarihi başlangıç tarihinden önce olamaz.',
      );
    }
  }

  final int? id;
  final String name;
  final String dose;
  final MedicationKind kind;
  final int reminderMinutes;
  final UnmodifiableListView<int> additionalReminderMinutes;
  final int accentValue;
  final bool isActive;
  final bool isArchived;
  final DateTime startDate;
  final DateTime? endDate;
  final UnmodifiableSetView<int> weekdays;
  final String instructions;
  final bool withFood;
  final bool isCritical;
  final DateTime createdAt;
  final DateTime updatedAt;

  List<int> get allReminderMinutes {
    final values = <int>{reminderMinutes, ...additionalReminderMinutes}.toList()
      ..sort();
    return List<int>.unmodifiable(values);
  }

  int get hour => reminderMinutes ~/ 60;
  int get minute => reminderMinutes % 60;

  String get reminderLabel => allReminderMinutes.map(formatMinute).join(' • ');

  String get daysLabel {
    if (weekdays.length == 7) return 'Her gün';
    const labels = <int, String>{
      1: 'Pzt', 2: 'Sal', 3: 'Çar', 4: 'Per', 5: 'Cum', 6: 'Cmt', 7: 'Paz',
    };
    final sorted = weekdays.toList()..sort();
    return sorted.map((day) => labels[day]).join(', ');
  }

  bool isPlannedOn(DateTime date) {
    if (isArchived) return false;
    final day = _dateOnly(date);
    if (day.isBefore(startDate)) return false;
    final finish = endDate == null ? null : _dateOnly(endDate!);
    if (finish != null && day.isAfter(finish)) return false;
    return weekdays.contains(day.weekday);
  }

  bool isScheduledOn(DateTime date) => isActive && isPlannedOn(date);

  List<DateTime> scheduledMomentsOn(
    DateTime date, {
    bool respectActiveState = true,
  }) {
    final isPlanned = respectActiveState ? isScheduledOn(date) : isPlannedOn(date);
    if (!isPlanned) return const <DateTime>[];
    final day = _dateOnly(date);
    return allReminderMinutes
        .map((minutes) => day.add(Duration(minutes: minutes)))
        .toList(growable: false);
  }

  DateTime scheduledAt(DateTime date) =>
      _dateOnly(date).add(Duration(minutes: reminderMinutes));

  Medication copyWith({
    int? id,
    String? name,
    String? dose,
    MedicationKind? kind,
    int? reminderMinutes,
    Iterable<int>? additionalReminderMinutes,
    int? accentValue,
    bool? isActive,
    bool? isArchived,
    DateTime? startDate,
    Object? endDate = _unset,
    Iterable<int>? weekdays,
    String? instructions,
    bool? withFood,
    bool? isCritical,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      kind: kind ?? this.kind,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      additionalReminderMinutes:
          additionalReminderMinutes ?? this.additionalReminderMinutes,
      accentValue: accentValue ?? this.accentValue,
      isActive: isActive ?? this.isActive,
      isArchived: isArchived ?? this.isArchived,
      startDate: startDate ?? this.startDate,
      endDate: identical(endDate, _unset) ? this.endDate : endDate as DateTime?,
      weekdays: weekdays ?? this.weekdays,
      instructions: instructions ?? this.instructions,
      withFood: withFood ?? this.withFood,
      isCritical: isCritical ?? this.isCritical,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'name': name,
        'dose': dose,
        'kind': kind.name,
        'reminderMinutes': reminderMinutes,
        'additionalReminderMinutes': additionalReminderMinutes.join(','),
        'accentValue': accentValue,
        'isActive': isActive ? 1 : 0,
        'isArchived': isArchived ? 1 : 0,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'weekdaysMask': _weekdaysMask(weekdays),
        'instructions': instructions,
        'withFood': withFood ? 1 : 0,
        'isCritical': isCritical ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Medication.fromMap(Map<String, Object?> map) {
    final primary = _asInt(map['reminderMinutes'], fallback: 9 * 60);
    return Medication(
      id: _asNullableInt(map['id']),
      name: (map['name'] as String?)?.trim().isNotEmpty == true
          ? map['name']! as String
          : 'İlaç',
      dose: (map['dose'] as String?)?.trim().isNotEmpty == true
          ? map['dose']! as String
          : 'Doz belirtilmedi',
      kind: MedicationKind.values.firstWhere(
        (value) => value.name == map['kind'],
        orElse: () => MedicationKind.pill,
      ),
      reminderMinutes: primary,
      additionalReminderMinutes:
          _parseMinutes(map['additionalReminderMinutes'], primary),
      accentValue: _asInt(map['accentValue'], fallback: 0xFF167D7F),
      isActive: _asBool(map['isActive'], fallback: true),
      isArchived: _asBool(map['isArchived']),
      startDate: _asDate(map['startDate']) ?? DateTime.now(),
      endDate: _asDate(map['endDate']),
      weekdays: _weekdaysFromMask(_asInt(map['weekdaysMask'], fallback: 127)),
      instructions: map['instructions'] as String? ?? '',
      withFood: _asBool(map['withFood']),
      isCritical: _asBool(map['isCritical']),
      createdAt: _asDate(map['createdAt']),
      updatedAt: _asDate(map['updatedAt']),
    );
  }

  static String formatMinute(int minutes) {
    final normalized = _normalizeMinute(minutes);
    return '${(normalized ~/ 60).toString().padLeft(2, '0')}:'
        '${(normalized % 60).toString().padLeft(2, '0')}';
  }

  static String _validatedText(String value, String fieldName) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      throw AppFailure('$fieldName boş bırakılamaz.');
    }
    return normalized;
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static int _validatedMinute(int value) {
    if (value < 0 || value >= 1440) {
      throw const AppFailure('Hatırlatma saati 00:00–23:59 aralığında olmalıdır.');
    }
    return value;
  }

  static int _normalizeMinute(int value) => ((value % 1440) + 1440) % 1440;

  static List<int> _normalizeAdditional(Iterable<int> values, int primary) {
    final result = values
        .map(_validatedMinute)
        .where((value) => value != primary)
        .toSet()
        .toList()
      ..sort();
    return result;
  }

  static Set<int> _normalizeWeekdays(Iterable<int> values) {
    final input = values.toSet();
    if (input.any((value) => value < 1 || value > 7)) {
      throw const AppFailure('Haftanın günleri 1–7 aralığında olmalıdır.');
    }
    return input.isEmpty ? <int>{1, 2, 3, 4, 5, 6, 7} : input;
  }

  static int _weekdaysMask(Iterable<int> weekdays) {
    var mask = 0;
    for (final day in weekdays) {
      mask |= 1 << (day - 1);
    }
    return mask;
  }

  static Set<int> _weekdaysFromMask(int mask) {
    final days = <int>{};
    for (var day = 1; day <= 7; day++) {
      if ((mask & (1 << (day - 1))) != 0) days.add(day);
    }
    return _normalizeWeekdays(days);
  }

  static List<int> _parseMinutes(Object? raw, int primary) {
    if (raw is! String || raw.trim().isEmpty) return const <int>[];
    return raw
        .split(',')
        .map(int.tryParse)
        .whereType<int>()
        .where((value) => _normalizeMinute(value) != _normalizeMinute(primary))
        .toList();
  }

  static DateTime? _asDate(Object? raw) {
    if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw);
    return null;
  }

  static int _asInt(Object? raw, {int fallback = 0}) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '') ?? fallback;
  }

  static int? _asNullableInt(Object? raw) {
    if (raw == null) return null;
    return _asInt(raw);
  }

  static bool _asBool(Object? raw, {bool fallback = false}) {
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    if (raw is String) return raw == '1' || raw.toLowerCase() == 'true';
    return fallback;
  }
}

const Object _unset = Object();
