import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class GamificationPanel extends StatelessWidget {
  const GamificationPanel({
    super.key,
    required this.streakDays,
    required this.levelLabel,
    required this.hasGoldenBadge,
  });

  final int streakDays;
  final String levelLabel;
  final bool hasGoldenBadge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final badgeColor = hasGoldenBadge
        ? const Color(0xFF9B6A00)
        : scheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 430;
            final badge = Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: hasGoldenBadge
                      ? const <Color>[Color(0xFFFFE29A), Color(0xFFF5B63C)]
                      : <Color>[scheme.primaryContainer, scheme.tertiaryContainer],
                ),
                borderRadius: BorderRadius.circular(21),
              ),
              child: Icon(
                hasGoldenBadge
                    ? Icons.workspace_premium_rounded
                    : Icons.favorite_rounded,
                color: badgeColor,
                size: 32,
              ),
            );
            final content = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.l10n.format('dayStreak', <String, Object?>{'count': streakDays}),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasGoldenBadge
                      ? context.l10n.text('goldenBadgeMessage')
                      : context.l10n.text('streakMotivation'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                ),
              ],
            );
            final level = Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                levelLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
            );

            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(children: <Widget>[badge, const Spacer(), level]),
                  const SizedBox(height: 14),
                  content,
                ],
              );
            }
            return Row(
              children: <Widget>[
                badge,
                const SizedBox(width: 15),
                Expanded(child: content),
                const SizedBox(width: 12),
                level,
              ],
            );
          },
        ),
      ),
    );
  }
}
