part of 'medication_detail_screen.dart';

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.medication, required this.color});
  final Medication medication;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Hero(
      tag: 'medication-${medication.id}',
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                color,
                Color.lerp(color, colors.tertiary, 0.42)!,
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: color.withValues(alpha: 0.22),
                blurRadius: 28,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
                ),
                child: Icon(
                  iconForKind(medication.kind),
                  color: Colors.white,
                  size: 42,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            medication.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.5,
                                ),
                          ),
                        ),
                        if (medication.isCritical)
                          const Icon(
                            Icons.priority_high_rounded,
                            color: Colors.white,
                          ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${medication.dose} • ${context.l10n.kindLabel(medication.kind.name)}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      medication.reminderLabel,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.medication,
    required this.color,
    required this.onChanged,
  });

  final Medication medication;
  final Color color;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final active = medication.isActive;
    final statusColor = active ? color : Theme.of(context).colorScheme.error;
    return Card(
      child: SwitchListTile.adaptive(
        contentPadding: const EdgeInsets.fromLTRB(18, 10, 12, 10),
        secondary: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.13),
          foregroundColor: statusColor,
          child: Icon(
            active
                ? Icons.notifications_active_rounded
                : Icons.notifications_paused_rounded,
          ),
        ),
        title: Text(
          active
              ? context.l10n.text('planActive')
              : context.l10n.text('planPaused'),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: Text(
          active
              ? context.l10n.text('planActiveSubtitle')
              : context.l10n.text('planPausedSubtitle'),
        ),
        value: active,
        onChanged: onChanged,
      ),
    );
  }
}

class _ScheduleOverview extends StatelessWidget {
  const _ScheduleOverview({required this.medication, required this.color});
  final Medication medication;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final items = <Widget>[
          _OverviewItem(
            icon: Icons.schedule_rounded,
            label: context.l10n.text('times'),
            value: medication.reminderLabel,
            color: color,
          ),
          _OverviewItem(
            icon: Icons.calendar_view_week_rounded,
            label: context.l10n.text('days'),
            value: context.l10n.weekdaysLabel(medication.weekdays),
            color: color,
          ),
          _OverviewItem(
            icon: Icons.date_range_rounded,
            label: context.l10n.text('treatment'),
            value: medication.endDate == null
                ? '${_dateLabel(medication.startDate)} • ${context.l10n.text('indefinite')}'
                : '${_dateLabel(medication.startDate)} – ${_dateLabel(medication.endDate!)}',
            color: color,
          ),
        ];
        if (constraints.maxWidth < 620) {
          return Column(
            children: <Widget>[
              for (var index = 0; index < items.length; index++) ...<Widget>[
                items[index],
                if (index != items.length - 1) const SizedBox(height: 10),
              ],
            ],
          );
        }
        return Row(
          children: <Widget>[
            for (var index = 0; index < items.length; index++) ...<Widget>[
              Expanded(child: items[index]),
              if (index != items.length - 1) const SizedBox(width: 10),
            ],
          ],
        );
      },
    );
  }
}

class _OverviewItem extends StatelessWidget {
  const _OverviewItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              foregroundColor: color,
              child: Icon(icon, size: 20),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
