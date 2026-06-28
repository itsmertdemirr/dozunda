part of 'medication_calendar.dart';

class _SelectedDayPlan extends StatelessWidget {
  const _SelectedDayPlan({
    required this.date,
    required this.controller,
    required this.accentColor,
    required this.enableMotion,
  });

  final DateTime date;
  final MedicationController controller;
  final Color accentColor;
  final bool enableMotion;

  @override
  Widget build(BuildContext context) {
    final doses = controller.scheduledDosesForDate(date);
    final completed = doses.where((dose) => dose.isCompleted).length;
    final skipped = doses.where((dose) => dose.isSkipped).length;
    final pending = doses.where((dose) => dose.isPending).length;
    final isToday = _isSameDay(date, DateTime.now());
    final localizedDate = DateFormat.MMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date);
    final title = isToday
        ? context.l10n.text('todayPlan')
        : context.l10n.format(
            'datePlan',
            <String, Object?>{'date': localizedDate},
          );
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.alphaBlend(accentColor.withValues(alpha: 0.12), scheme.surface),
            scheme.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accentColor.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        doses.isEmpty
                            ? context.l10n.text('noMedicationThisDate')
                            : context.l10n.format(
                                'doseDaySummary',
                                <String, Object?>{
                                  'completed': completed,
                                  'pending': pending,
                                },
                              ) +
                              (skipped > 0
                                  ? context.l10n.format(
                                      'doseDaySummarySkipped',
                                      <String, Object?>{'skipped': skipped},
                                    )
                                  : ''),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
                _DayBadge(
                  label: '$completed/${doses.length}',
                  color: doses.isNotEmpty && completed == doses.length
                      ? const Color(0xFF2E7D57)
                      : accentColor,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (doses.isEmpty)
              _NoDayMedication()
            else
              for (var index = 0; index < doses.length; index++) ...<Widget>[
                _DoseTimelineTile(
                  dose: doses[index],
                  controller: controller,
                  isToday: isToday,
                  enableMotion: enableMotion,
                ),
                if (index < doses.length - 1) const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

class _DoseTimelineTile extends StatelessWidget {
  const _DoseTimelineTile({
    required this.dose,
    required this.controller,
    required this.isToday,
    required this.enableMotion,
  });

  final ScheduledDose dose;
  final MedicationController controller;
  final bool isToday;
  final bool enableMotion;

  @override
  Widget build(BuildContext context) {
    final medication = dose.medication;
    final accent = Color(medication.accentValue);
    final scheme = Theme.of(context).colorScheme;
    final statusColor = dose.isCompleted
        ? const Color(0xFF2E7D57)
        : dose.isSkipped
            ? scheme.outline
            : dose.isOverdue
                ? scheme.error
                : accent;
    final statusLabel = dose.isCompleted
        ? context.l10n.format('takenAt', <String, Object?>{'time': timeLabel(dose.log!.takenAt)})
        : dose.isSkipped
            ? context.l10n.text('skipped')
            : dose.isOverdue
                ? context.l10n.text('late')
                : context.l10n.text('scheduled');

    return AnimatedContainer(
      duration: enableMotion ? const Duration(milliseconds: 220) : Duration.zero,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(iconForKind(medication.kind), color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        medication.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      timeLabel(dose.scheduledAt),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${medication.dose} • $statusLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (isToday && dose.isPending)
            PopupMenuButton<_DoseAction>(
              tooltip: context.l10n.text('doseActions'),
              onSelected: (action) => _handleAction(action),
              itemBuilder: (context) => <PopupMenuEntry<_DoseAction>>[
                PopupMenuItem(
                  value: _DoseAction.take,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.check_circle_outline_rounded),
                    title: Text(context.l10n.text('markTaken')),
                  ),
                ),
                PopupMenuItem(
                  value: _DoseAction.skip,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.fast_forward_rounded),
                    title: Text(context.l10n.text('skip')),
                  ),
                ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  context.l10n.text('action'),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
            )
          else if (isToday && !dose.isPending)
            IconButton.filledTonal(
              onPressed: () => controller.undoDose(
                medication,
                dose.scheduledAt,
              ),
              tooltip: context.l10n.text('undoRecord'),
              icon: const Icon(Icons.undo_rounded),
            )
          else
            _DayBadge(label: statusLabel, color: statusColor),
        ],
      ),
    );
  }

  Future<void> _handleAction(_DoseAction action) async {
    switch (action) {
      case _DoseAction.take:
        await controller.markMedicationTaken(
          dose.medication,
          scheduledAt: dose.scheduledAt,
        );
        break;
      case _DoseAction.skip:
        await controller.skipDose(dose.medication, dose.scheduledAt);
        break;
    }
  }
}

enum _DoseAction { take, skip }

class _DayBadge extends StatelessWidget {
  const _DayBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w900,
            ),
      ),
    );
  }
}

class _NoDayMedication extends StatelessWidget {
  const _NoDayMedication();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.event_available_rounded, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.l10n.text('restDay'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

bool _isSameDay(DateTime first, DateTime second) {
  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

DateTime _dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);
