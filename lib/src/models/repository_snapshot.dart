import 'medication.dart';
import 'medication_log.dart';
import 'medication_schedule_revision.dart';

class RepositorySnapshot {
  const RepositorySnapshot({
    required this.schemaVersion,
    required this.createdAt,
    required this.medications,
    required this.scheduleRevisions,
    required this.logs,
  });

  final int schemaVersion;
  final DateTime createdAt;
  final List<Medication> medications;
  final List<MedicationScheduleRevision> scheduleRevisions;
  final List<MedicationLog> logs;

  Map<String, Object?> toJson() => <String, Object?>{
        'schemaVersion': schemaVersion,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'medications': medications.map((item) => item.toMap()).toList(),
        'scheduleRevisions':
            scheduleRevisions.map((item) => item.toMap()).toList(),
        'logs': logs.map((item) => item.toMap()).toList(),
      };

  factory RepositorySnapshot.fromJson(Map<String, Object?> json) {
    return RepositorySnapshot(
      schemaVersion: _asInt(json['schemaVersion'], fallback: 1),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now().toUtc(),
      medications: _maps(json['medications'])
          .map(Medication.fromMap)
          .toList(growable: false),
      scheduleRevisions: _maps(json['scheduleRevisions'])
          .map(MedicationScheduleRevision.fromMap)
          .toList(growable: false),
      logs: _maps(json['logs'])
          .map(MedicationLog.fromMap)
          .toList(growable: false),
    );
  }

  static Iterable<Map<String, Object?>> _maps(Object? value) sync* {
    if (value is! List) return;
    for (final item in value) {
      if (item is Map) {
        yield item.map(
          (key, value) => MapEntry<String, Object?>(key.toString(), value),
        );
      }
    }
  }

  static int _asInt(Object? value, {required int fallback}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('$value') ?? fallback;
  }
}
