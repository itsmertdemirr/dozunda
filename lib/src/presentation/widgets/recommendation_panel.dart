import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/schedule_recommendation.dart';

class RecommendationPanel extends StatelessWidget {
  const RecommendationPanel({
    super.key,
    required this.recommendation,
    required this.onAccept,
  });

  final ScheduleRecommendation recommendation;
  final Future<void> Function() onAccept;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.tertiary.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            backgroundColor: scheme.tertiary,
            foregroundColor: scheme.onTertiary,
            child: const Icon(Icons.auto_awesome_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.l10n.text('smartTimeSuggestion'),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: scheme.onTertiaryContainer,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  recommendation.message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onTertiaryContainer,
                        height: 1.35,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: onAccept,
            tooltip: context.l10n.text('applySuggestion'),
            icon: const Icon(Icons.done_rounded),
          ),
        ],
      ),
    );
  }
}
