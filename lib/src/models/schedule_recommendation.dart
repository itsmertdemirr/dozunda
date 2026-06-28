import 'medication.dart';

class ScheduleRecommendation {
  const ScheduleRecommendation({
    required this.medication,
    required this.suggestedMinutes,
    required this.averageDelayMinutes,
  });

  final Medication medication;
  final int suggestedMinutes;
  final int averageDelayMinutes;

  String get suggestedTimeLabel {
    final hour = suggestedMinutes ~/ 60;
    final minute = suggestedMinutes % 60;
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }

  String get message {
    return '${medication.name} için son kayıtlar $suggestedTimeLabel saatini '
        'daha uygun gösteriyor.';
  }
}
