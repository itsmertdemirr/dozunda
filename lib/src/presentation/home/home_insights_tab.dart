part of 'home_screen.dart';

class _InsightsTab extends StatelessWidget {
  const _InsightsTab({
    required this.controller,
    required this.personalization,
  });

  final MedicationController controller;
  final AppPersonalizationController personalization;

  @override
  Widget build(BuildContext context) {
    final weekly = controller.weeklyAdherence();
    final double weeklyAverage = weekly.isEmpty
        ? 0.0
        : weekly.reduce((a, b) => a + b) / weekly.length;
    return _ResponsiveScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _PageHeader(
            eyebrow: context.l10n.text('healthRhythm'),
            title: context.l10n.text('analysisStability'),
            subtitle: context.l10n.format(
              'sevenDayAverage',
              <String, Object?>{
                'percent': (weeklyAverage * 100).round(),
              },
            ),
          ),
          const SizedBox(height: 20),
          GamificationPanel(
            streakDays: controller.streakDays,
            levelLabel: context.l10n.levelLabel(controller.streakDays),
            hasGoldenBadge: controller.hasGoldenBadge,
          ),
          const SizedBox(height: 16),
          AdherenceChart(values: weekly),
          const SizedBox(height: 16),
          _InsightCards(
            controller: controller,
            weeklyAverage: weeklyAverage,
            accent: personalization.seedColor,
          ),
        ],
      ),
    );
  }
}
