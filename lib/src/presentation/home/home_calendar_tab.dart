part of 'home_screen.dart';

class _CalendarTab extends StatelessWidget {
  const _CalendarTab({
    required this.controller,
    required this.personalization,
  });

  final MedicationController controller;
  final AppPersonalizationController personalization;

  @override
  Widget build(BuildContext context) {
    return _ResponsiveScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _PageHeader(
            eyebrow: context.l10n.text('planView'),
            title: context.l10n.text('medicationCalendar'),
            subtitle: context.l10n.text('calendarSubtitle'),
          ),
          const SizedBox(height: 20),
          MedicationCalendarView(
            controller: controller,
            accentColor: personalization.seedColor,
            enableMotion: personalization.livelyMotion,
          ),
        ],
      ),
    );
  }
}
