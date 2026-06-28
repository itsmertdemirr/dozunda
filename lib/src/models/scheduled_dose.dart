import 'medication.dart';
import 'medication_log.dart';

class ScheduledDose {
  const ScheduledDose({
    required this.medication,
    required this.scheduledAt,
    this.log,
  });

  final Medication medication;
  final DateTime scheduledAt;
  final MedicationLog? log;

  bool get isCompleted => log?.isTaken ?? false;
  bool get isSkipped => log?.isSkipped ?? false;
  bool get isPending => log == null;
  bool get isOverdue => isPending && scheduledAt.isBefore(DateTime.now());
  String get key => '${medication.id}-${scheduledAt.toIso8601String()}';
}
