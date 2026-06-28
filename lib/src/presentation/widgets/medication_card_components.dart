part of 'medication_card.dart';

enum _CardAction { edit, toggle, delete }

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _DoseChip extends StatelessWidget {
  const _DoseChip({
    required this.dose,
    required this.color,
    required this.onTap,
  });

  final ScheduledDose dose;
  final Color color;
  final VoidCallback onTap;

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
    final icon = dose.isCompleted
        ? Icons.check_rounded
        : dose.isSkipped
            ? Icons.fast_forward_rounded
            : dose.isOverdue
                ? Icons.warning_amber_rounded
                : Icons.schedule_rounded;

    return ActionChip(
      avatar: Icon(icon, size: 17, color: statusColor),
      label: Text(timeLabel(dose.scheduledAt)),
      side: BorderSide(color: statusColor.withValues(alpha: 0.28)),
      backgroundColor: statusColor.withValues(alpha: 0.08),
      onPressed: onTap,
    );
  }
}
