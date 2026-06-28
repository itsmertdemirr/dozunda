import '../models/medication.dart';
import '../models/medication_log.dart';
import '../models/schedule_recommendation.dart';

/// Produces a conservative reminder-time suggestion from recent primary-dose
/// behaviour. Secondary dose logs are intentionally ignored so different daily
/// time slots do not distort one another.
class PredictionService {
  const PredictionService();

  ScheduleRecommendation? recommendationFor(
    Medication medication,
    List<MedicationLog> logs,
  ) {
    final id = medication.id;
    if (id == null) return null;

    final recent = logs.where((log) {
      if (log.medicationId != id || !log.isTaken) return false;
      final scheduledMinute = log.scheduledAt.hour * 60 + log.scheduledAt.minute;
      return scheduledMinute == medication.reminderMinutes;
    }).toList()
      ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));

    final sample = recent.take(8).toList(growable: false);
    if (sample.length < 4) return null;

    var weightedDelay = 0;
    var totalWeight = 0;
    for (var index = 0; index < sample.length; index++) {
      final weight = sample.length - index;
      final safeDelay = sample[index].delayMinutes.clamp(-120, 120);
      weightedDelay += safeDelay * weight;
      totalWeight += weight;
    }

    final averageDelay = (weightedDelay / totalWeight).round();
    if (averageDelay.abs() < 12) return null;

    // Avoid aggressive jumps. The user can still accept or ignore the proposal.
    final boundedShift = averageDelay.clamp(-60, 60);
    final suggested = _normalizeMinutes(
      medication.reminderMinutes + boundedShift,
    );
    if (suggested == medication.reminderMinutes) return null;

    return ScheduleRecommendation(
      medication: medication,
      suggestedMinutes: suggested,
      averageDelayMinutes: averageDelay,
    );
  }

  int _normalizeMinutes(int minutes) {
    const day = 24 * 60;
    return ((minutes % day) + day) % day;
  }
}
