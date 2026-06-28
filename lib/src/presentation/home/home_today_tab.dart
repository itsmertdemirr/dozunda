part of 'home_screen.dart';

class _TodayTab extends StatelessWidget {
  const _TodayTab({
    required this.controller,
    required this.personalization,
    required this.filter,
    required this.onFilterChanged,
  });

  final MedicationController controller;
  final AppPersonalizationController personalization;
  final _MedicationFilter filter;
  final ValueChanged<_MedicationFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final medications = _filteredMedications();
    final nextDose = controller.nextDose;
    return _ResponsiveScrollView(
      bottomPadding: controller.medications.isEmpty ? 32 : 104,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _PageHeader(
            eyebrow: _greeting(context),
            title: personalization.displayName.trim().isEmpty
                ? l10n.text('planTitle')
                : l10n.format(
                    'namedPlanTitle',
                    <String, Object?>{'name': personalization.displayName.trim().isEmpty ? 'Mert Demir' : personalization.displayName.trim()},
                  ),
            subtitle: controller.totalTodayDoseCount == 0
                ? l10n.text('noDosesToday')
                : l10n.format(
                    'doseProgress',
                    <String, Object?>{
                      'completed': controller.completedTodayCount,
                      'total': controller.totalTodayDoseCount,
                    },
                  ),
            trailing: IconButton.filledTonal(
              tooltip: l10n.text('customizeView'),
              onPressed: () => showPersonalizationSheet(context, personalization),
              icon: const Icon(Icons.auto_awesome_rounded),
            ),
          ),
          const SizedBox(height: 18),
          if (controller.notificationHealth != NotificationHealth.ready)
            _NotificationBanner(controller: controller),
          if (controller.notificationHealth != NotificationHealth.ready)
            const SizedBox(height: 14),
          _ProgressHero(
            progress: controller.todayProgress,
            completed: controller.completedTodayCount,
            total: controller.totalTodayDoseCount,
            nextMedication: nextDose?.medication,
            timeUntilNext: nextDose?.scheduledAt.difference(DateTime.now()),
            accent: personalization.seedColor,
          ),
          const SizedBox(height: 16),
          _MetricGrid(controller: controller),
          if (controller.recommendations.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            RecommendationPanel(
              recommendation: controller.recommendations.first,
              onAccept: () => controller.acceptRecommendation(
                controller.recommendations.first,
              ),
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.text('yourMedications'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                ),
              ),
              Text(
                l10n.format(
                  'recordCount',
                  <String, Object?>{'count': medications.length},
                ),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _FilterBar(selected: filter, onSelected: onFilterChanged),
          const SizedBox(height: 14),
          if (controller.medications.isEmpty)
            _EmptyPlan(
              accent: personalization.seedColor,
              onAdd: () => showAddMedicationSheet(context, controller),
            )
          else if (medications.isEmpty)
            _NoFilterResult(filter: filter)
          else
            for (final medication in medications) ...<Widget>[
              MedicationCard(
                key: ValueKey<int?>(medication.id),
                medication: medication,
                isTaken: controller.isTakenToday(medication),
                log: controller.todayLogFor(medication),
                controller: controller,
                density: personalization.cardDensity,
                enableMotion: personalization.livelyMotion,
              ),
              SizedBox(height: personalization.cardDensity.cardSpacing),
            ],
        ],
      ),
    );
  }

  List<Medication> _filteredMedications() {
    return switch (filter) {
      _MedicationFilter.all => controller.medications,
      _MedicationFilter.pending => controller.medications.where((medication) {
          if (!medication.isScheduledOn(DateTime.now())) return false;
          return controller
              .scheduledDosesForMedicationOn(medication, DateTime.now())
              .any((dose) => dose.isPending);
        }).toList(),
      _MedicationFilter.completed => controller.medications
          .where((medication) => controller.isTakenToday(medication))
          .toList(),
      _MedicationFilter.paused => controller.medications
          .where((medication) => !medication.isActive)
          .toList(),
    };
  }

  String _greeting(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour < 6) return context.l10n.text('goodNight');
    if (hour < 12) return context.l10n.text('goodMorning');
    if (hour < 18) return context.l10n.text('goodDay');
    return context.l10n.text('goodEvening');
  }
}
