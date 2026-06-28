part of 'home_screen.dart';

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onSelected});
  final _MedicationFilter selected;
  final ValueChanged<_MedicationFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    Widget buildChip(_MedicationFilter filter) {
      final isSelected = filter == selected;
      final foreground =
          isSelected ? colors.onPrimaryContainer : colors.onSurfaceVariant;

      return FilterChip(
        selected: isSelected,
        showCheckmark: false,
        backgroundColor: colors.surfaceContainerLowest,
        selectedColor: colors.primaryContainer,
        side: BorderSide(
          color: isSelected
              ? colors.primary.withValues(alpha: 0.40)
              : colors.outlineVariant,
        ),
        avatar: Icon(
          filter.icon,
          size: 18,
          color: isSelected ? colors.primary : foreground,
        ),
        label: Text(
          context.l10n.filterLabel(filter.name),
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w800,
          ),
        ),
        onSelected: (_) => onSelected(filter),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final chips = _MedicationFilter.values.map(buildChip).toList();
        if (constraints.maxWidth < 560) {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: chips,
          );
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (var index = 0; index < chips.length; index++) ...<Widget>[
                chips[index],
                if (index != chips.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _NotificationBanner extends StatelessWidget {
  const _NotificationBanner({required this.controller});
  final MedicationController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.error.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.notification_important_rounded, color: colors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              controller.notificationStatusMessage ??
                  'Bildirim ayarları kontrol edilmeli.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onErrorContainer,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPlan extends StatelessWidget {
  const _EmptyPlan({required this.accent, required this.onAdd});
  final Color accent;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            accent.withValues(alpha: 0.13),
            Theme.of(context).colorScheme.surfaceContainerLowest,
          ],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.add_alarm_rounded, color: accent, size: 34),
          ),
          const SizedBox(height: 18),
          Text(
            context.l10n.text('firstPlanTitle'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 7),
          Text(
            context.l10n.text('firstPlanBody'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: Text(context.l10n.text('addFirstMedication')),
          ),
        ],
      ),
    );
  }
}

class _NoFilterResult extends StatelessWidget {
  const _NoFilterResult({required this.filter});
  final _MedicationFilter filter;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: <Widget>[
            Icon(filter.icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.format(
                  'noMedicationInFilter',
                  <String, Object?>{
                    'filter': context.l10n.filterLabel(filter.name),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
