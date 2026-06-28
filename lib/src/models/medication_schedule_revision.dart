import 'medication.dart';

/// Bir ilaç planının belirli zaman aralığında geçerli olan değiştirilemez sürümü.
class MedicationScheduleRevision {
  const MedicationScheduleRevision({
    this.id,
    required this.medication,
    required this.effectiveFrom,
    this.effectiveUntil,
  });

  final int? id;
  final Medication medication;
  final DateTime effectiveFrom;
  final DateTime? effectiveUntil;

  int get medicationId => medication.id!;

  bool contains(DateTime moment) {
    if (moment.isBefore(effectiveFrom)) return false;
    final until = effectiveUntil;
    return until == null || moment.isBefore(until);
  }

  Map<String, Object?> toMap() {
    final medicationMap = Map<String, Object?>.from(medication.toMap())
      ..remove('id')
      ..remove('createdAt')
      ..remove('updatedAt');
    return <String, Object?>{
      'id': id,
      'medicationId': medicationId,
      'effectiveFrom': effectiveFrom.toIso8601String(),
      'effectiveUntil': effectiveUntil?.toIso8601String(),
      ...medicationMap,
    };
  }

  factory MedicationScheduleRevision.fromMap(Map<String, Object?> map) {
    final medicationMap = Map<String, Object?>.from(map)
      ..['id'] = map['medicationId']
      ..['createdAt'] = map['effectiveFrom']
      ..['updatedAt'] = map['effectiveFrom'];
    return MedicationScheduleRevision(
      id: _asNullableInt(map['id']),
      medication: Medication.fromMap(medicationMap),
      effectiveFrom: DateTime.parse(map['effectiveFrom']! as String),
      effectiveUntil: map['effectiveUntil'] is String
          ? DateTime.tryParse(map['effectiveUntil']! as String)
          : null,
    );
  }

  static int _asInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.parse(raw.toString());
  }

  static int? _asNullableInt(Object? raw) => raw == null ? null : _asInt(raw);
}
