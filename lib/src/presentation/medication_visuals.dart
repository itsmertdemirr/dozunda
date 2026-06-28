import 'package:flutter/material.dart';

import '../models/medication.dart';

IconData iconForKind(MedicationKind kind) {
  return switch (kind) {
    MedicationKind.pill => Icons.medication_rounded,
    MedicationKind.syrup => Icons.local_drink_rounded,
    MedicationKind.injection => Icons.vaccines_rounded,
  };
}

String labelForKind(MedicationKind kind) {
  return switch (kind) {
    MedicationKind.pill => 'Hap',
    MedicationKind.syrup => 'Şurup',
    MedicationKind.injection => 'Enjeksiyon',
  };
}

String shortDateLabel(DateTime date) {
  const weekdays = <String>['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  return weekdays[date.weekday - 1];
}

String timeLabel(DateTime date) {
  return '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}

String durationLabel(Duration duration) {
  if (duration.inDays > 0) {
    return '${duration.inDays}g ${duration.inHours.remainder(24)}s';
  }
  if (duration.inHours > 0) {
    return '${duration.inHours}s ${duration.inMinutes.remainder(60)}dk';
  }
  return '${duration.inMinutes.clamp(0, 59)}dk';
}
