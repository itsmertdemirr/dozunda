part of 'medication_detail_screen.dart';

class _InstructionsCard extends StatelessWidget {
  const _InstructionsCard({required this.medication, required this.color});
  final Medication medication;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              foregroundColor: color,
              child: const Icon(Icons.info_outline_rounded),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.l10n.text('usageNote'),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 5),
                  if (medication.withFood)
                    Text('• ${context.l10n.text('takeWithFoodInstruction')}'),
                  if (medication.instructions.isNotEmpty)
                    Text('• ${medication.instructions}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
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
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodayDoseTile extends StatelessWidget {
  const _TodayDoseTile({
    required this.dose,
    required this.color,
    required this.onTaken,
    required this.onSkipped,
    required this.onUndo,
  });

  final ScheduledDose dose;
  final Color color;
  final Future<void> Function() onTaken;
  final Future<void> Function() onSkipped;
  final Future<void> Function() onUndo;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final statusColor = dose.isCompleted
        ? const Color(0xFF2E7D57)
        : dose.isSkipped
            ? colors.error
            : dose.isOverdue
                ? const Color(0xFFB86B14)
                : color;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: statusColor.withValues(alpha: 0.12),
              foregroundColor: statusColor,
              child: Icon(
                dose.isCompleted
                    ? Icons.check_rounded
                    : dose.isSkipped
                        ? Icons.fast_forward_rounded
                        : Icons.schedule_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    timeLabel(dose.scheduledAt),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    dose.isCompleted
                        ? context.l10n.format('recordedAt', <String, Object?>{'time': timeLabel(dose.log!.takenAt)})
                        : dose.isSkipped
                            ? context.l10n.text('skippedRecorded')
                            : dose.isOverdue
                                ? context.l10n.text('doseOverdue')
                                : context.l10n.text('plannedDose'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            if (dose.isCompleted || dose.isSkipped)
              IconButton(
                onPressed: onUndo,
                tooltip: context.l10n.text('undoRecord'),
                icon: const Icon(Icons.undo_rounded),
              )
            else
              PopupMenuButton<_DoseAction>(
                tooltip: context.l10n.text('doseActions'),
                onSelected: (action) {
                  switch (action) {
                    case _DoseAction.taken:
                      onTaken();
                      break;
                    case _DoseAction.skipped:
                      onSkipped();
                      break;
                  }
                },
                itemBuilder: (context) => <PopupMenuEntry<_DoseAction>>[
                  PopupMenuItem<_DoseAction>(
                    value: _DoseAction.taken,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.check_rounded),
                      title: Text(context.l10n.text('taken')),
                    ),
                  ),
                  PopupMenuItem<_DoseAction>(
                    value: _DoseAction.skipped,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.fast_forward_rounded),
                      title: Text(context.l10n.text('skipped')),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

enum _DoseAction { taken, skipped }

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.log});
  final MedicationLog log;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = log.isSkipped
        ? colors.error
        : log.isOnTime
            ? const Color(0xFF2E7D57)
            : const Color(0xFFB86B14);
    final status = log.isSkipped
        ? context.l10n.text('skipped')
        : log.isOnTime
            ? context.l10n.text('onTime')
            : log.delayMinutes > 0
                ? context.l10n.format('minutesLate', <String, Object?>{'minutes': log.delayMinutes})
                : context.l10n.format('minutesEarly', <String, Object?>{'minutes': log.delayMinutes.abs()});

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        foregroundColor: color,
        child: Icon(
          log.isSkipped
              ? Icons.fast_forward_rounded
              : log.isOnTime
                  ? Icons.check_rounded
                  : Icons.schedule_rounded,
        ),
      ),
      title: Text(
        '${_dateLabel(log.scheduledAt)} • ${timeLabel(log.scheduledAt)}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      subtitle: Text(
        log.isSkipped
            ? context.l10n.text('doseNotUsed')
            : context.l10n.format('recordedAt', <String, Object?>{'time': timeLabel(log.takenAt)}),
      ),
      trailing: Text(
        status,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w900,
            ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: <Widget>[
            Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}

String _dateLabel(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}.${value.month.toString().padLeft(2, '0')}.${value.year}';
