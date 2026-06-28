part of 'medication_calendar.dart';

class _CalendarHeader extends StatelessWidget {
  const _CalendarHeader({
    required this.monthLabel,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  final String monthLabel;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.l10n.text('calendar'),
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          monthLabel,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
    final controls = Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        TextButton.icon(
          onPressed: onToday,
          icon: const Icon(Icons.today_rounded, size: 18),
          label: Text(context.l10n.text('today')),
        ),
        IconButton.filledTonal(
          onPressed: onPrevious,
          tooltip: context.l10n.text('previousMonth'),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        IconButton.filledTonal(
          onPressed: onNext,
          tooltip: context.l10n.text('nextMonth'),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560 || textScale > 1.25;
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              title,
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerRight, child: controls),
            ],
          );
        }
        return Row(
          children: <Widget>[
            Expanded(child: title),
            const SizedBox(width: 12),
            controls,
          ],
        );
      },
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.visibleMonth,
    required this.selectedDate,
    required this.controller,
    required this.accentColor,
    required this.onSelected,
  });

  final DateTime visibleMonth;
  final DateTime selectedDate;
  final MedicationController controller;
  final Color accentColor;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final days = _calendarDaysFor(visibleMonth);
    final scheme = Theme.of(context).colorScheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final cellExtent = textScale >= 1.75
        ? 64.0
        : textScale >= 1.35
            ? 58.0
            : 52.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: <Widget>[
            Row(
              children: List<String>.generate(
                7,
                (index) => DateFormat.E(
                  Localizations.localeOf(context).toLanguageTag(),
                ).format(DateTime(2026, 6, 29 + index)),
              ).map((label) {
                return Expanded(
                  child: SizedBox(
                    height: 24,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                  ),
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              itemCount: days.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 7,
                crossAxisSpacing: 7,
                mainAxisExtent: cellExtent,
              ),
              itemBuilder: (context, index) {
                final day = days[index];
                final doses = controller.scheduledDosesForDate(day);
                return _CalendarDayCell(
                  date: day,
                  progress: controller.progressForDate(day),
                  doseCount: doses.length,
                  isCurrentMonth: day.month == visibleMonth.month,
                  isSelected: _isSameDay(day, selectedDate),
                  isToday: _isSameDay(day, DateTime.now()),
                  accentColor: accentColor,
                  onTap: () => onSelected(day),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  List<DateTime> _calendarDaysFor(DateTime month) {
    final firstDay = DateTime(month.year, month.month);
    final firstVisibleDay = firstDay.subtract(
      Duration(days: firstDay.weekday - DateTime.monday),
    );
    return List<DateTime>.generate(
      42,
      (index) => firstVisibleDay.add(Duration(days: index)),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.date,
    required this.progress,
    required this.doseCount,
    required this.isCurrentMonth,
    required this.isSelected,
    required this.isToday,
    required this.accentColor,
    required this.onTap,
  });

  final DateTime date;
  final double progress;
  final int doseCount;
  final bool isCurrentMonth;
  final bool isSelected;
  final bool isToday;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = isSelected
        ? scheme.onPrimary
        : isCurrentMonth
            ? scheme.onSurface
            : scheme.outline;
    final progressColor = progress >= 1
        ? const Color(0xFF2E7D57)
        : progress > 0
            ? accentColor
            : scheme.outlineVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      label: context.l10n.format(
        'calendarDaySemantics',
        <String, Object?>{
          'date': DateFormat.yMMMMd(
            Localizations.localeOf(context).toLanguageTag(),
          ).format(date),
          'count': doseCount,
          'percent': (progress * 100).round(),
        },
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? accentColor : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? accentColor
                  : isToday
                      ? accentColor.withValues(alpha: 0.55)
                      : Colors.transparent,
              width: isToday && !isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      date.day.toString(),
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 4,
                child: doseCount > 0
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          minHeight: 4,
                          value: progress.clamp(0, 1),
                          backgroundColor: isSelected
                              ? scheme.onPrimary.withValues(alpha: 0.28)
                              : scheme.surfaceContainerHighest,
                          color: isSelected ? scheme.onPrimary : progressColor,
                        ),
                      )
                    : Center(
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? scheme.onPrimary.withValues(alpha: 0.5)
                                : scheme.outlineVariant,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
