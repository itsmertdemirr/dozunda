enum MedicationLogStatus { taken, skipped }

class MedicationLog {
  const MedicationLog({
    this.id,
    required this.medicationId,
    required this.scheduledAt,
    required this.takenAt,
    this.status = MedicationLogStatus.taken,
    this.note = '',
  });

  final int? id;
  final int medicationId;
  final DateTime scheduledAt;
  final DateTime takenAt;
  final MedicationLogStatus status;
  final String note;

  bool get isTaken => status == MedicationLogStatus.taken;
  bool get isSkipped => status == MedicationLogStatus.skipped;
  bool get isOnTime => isTaken && delayMinutes.abs() <= 30;
  int get delayMinutes => takenAt.difference(scheduledAt).inMinutes;

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'medicationId': medicationId,
        'scheduledAt': scheduledAt.toIso8601String(),
        'takenAt': takenAt.toIso8601String(),
        'status': status.name,
        'note': note.trim(),
      };

  factory MedicationLog.fromMap(Map<String, Object?> map) {
    return MedicationLog(
      id: map['id'] as int?,
      medicationId: map['medicationId'] as int,
      scheduledAt: DateTime.parse(map['scheduledAt'] as String),
      takenAt: DateTime.parse(map['takenAt'] as String),
      status: MedicationLogStatus.values.firstWhere(
        (value) => value.name == map['status'],
        orElse: () => MedicationLogStatus.taken,
      ),
      note: map['note'] as String? ?? '',
    );
  }
}
