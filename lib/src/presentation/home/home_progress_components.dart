part of 'home_screen.dart';

class _ProgressHero extends StatelessWidget {
  const _ProgressHero({
    required this.progress,
    required this.completed,
    required this.total,
    required this.nextMedication,
    required this.timeUntilNext,
    required this.accent,
  });

  final double progress;
  final int completed;
  final int total;
  final Medication? nextMedication;
  final Duration? timeUntilNext;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final percentage = (progress.clamp(0.0, 1.0) * 100).round();
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            accent,
            Color.lerp(accent, colors.tertiary, 0.42)!,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: accent.withValues(alpha: 0.22),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 520;
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  total == 0
                      ? 'Yeni bir rutin oluştur'
                      : progress >= 1
                          ? 'Bugünün planı tamamlandı'
                          : 'Bugünkü ilerlemen',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  nextMedication == null
                      ? 'Bir sonraki doz planlandığında burada görünecek.'
                      : 'Sıradaki: ${nextMedication!.name}${_durationText(timeUntilNext)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.86),
                        height: 1.4,
                      ),
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    minHeight: 9,
                    value: progress.clamp(0, 1),
                    color: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.24),
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  total == 0 ? 'Plan boş' : '$completed / $total doz',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ],
            );
            final ringSize = compact ? 104.0 : 124.0;
            final ring = Semantics(
              label: '${context.l10n.text('adherenceShort')} $percentage%',
              child: Container(
                width: ringSize,
                height: ringSize,
                padding: EdgeInsets.all(compact ? 9 : 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.24),
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress.clamp(0, 1),
                        strokeWidth: compact ? 8 : 10,
                        strokeCap: StrokeCap.round,
                        color: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.20),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              '$percentage%',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -1,
                                  ),
                            ),
                            Text(
                              context.l10n.text('adherenceShort'),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.78),
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Align(alignment: Alignment.centerRight, child: ring),
                  const SizedBox(height: 4),
                  details,
                ],
              );
            }
            return Row(
              children: <Widget>[
                Expanded(child: details),
                const SizedBox(width: 24),
                ring,
              ],
            );
          },
        ),
      ),
    );
  }

  String _durationText(Duration? duration) {
    if (duration == null) return '';
    if (duration.inMinutes <= 0) return ' • şimdi';
    if (duration.inHours >= 24) return ' • ${duration.inDays} gün sonra';
    if (duration.inHours > 0) {
      return ' • ${duration.inHours} sa ${duration.inMinutes.remainder(60)} dk';
    }
    return ' • ${duration.inMinutes} dk';
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.controller});
  final MedicationController controller;

  @override
  Widget build(BuildContext context) {
    final metrics = <_MetricData>[
      _MetricData(
        label: 'Tamamlanan',
        value: controller.completedTodayCount.toString(),
        icon: Icons.task_alt_rounded,
        color: const Color(0xFF2E7D57),
      ),
      _MetricData(
        label: 'Bekleyen',
        value: controller.pendingTodayCount.toString(),
        icon: Icons.hourglass_top_rounded,
        color: const Color(0xFFB86B14),
      ),
      _MetricData(
        label: 'Seri',
        value: '${controller.streakDays} gün',
        icon: Icons.local_fire_department_rounded,
        color: const Color(0xFFD94B4B),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 24) / 3;
        if (constraints.maxWidth < 520) {
          return Row(
            children: metrics.map((metric) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: metric == metrics.last ? 0 : 8,
                  ),
                  child: _MetricCard(data: metric, compact: true),
                ),
              );
            }).toList(),
          );
        }
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: metrics
              .map((metric) => SizedBox(width: width, child: _MetricCard(data: metric)))
              .toList(),
        );
      },
    );
  }
}

class _MetricData {
  const _MetricData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.data, this.compact = false});
  final _MetricData data;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(compact ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(data.icon, color: data.color, size: compact ? 22 : 26),
            SizedBox(height: compact ? 9 : 12),
            Text(
              data.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              data.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
