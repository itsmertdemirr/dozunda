import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../logic/medication_controller.dart';
import '../../models/medication.dart';
import '../../models/medication_log.dart';
import '../../models/scheduled_dose.dart';
import '../detail/medication_detail_screen.dart';
import '../medication_visuals.dart';
import '../personalization/app_personalization.dart';
import 'add_medication_sheet.dart';

part 'medication_card_components.dart';

class MedicationCard extends StatelessWidget {
  const MedicationCard({
    super.key,
    required this.medication,
    required this.isTaken,
    required this.log,
    required this.controller,
    required this.density,
    required this.enableMotion,
  });

  final Medication medication;
  final bool isTaken;
  final MedicationLog? log;
  final MedicationController controller;
  final MedicationCardDensity density;
  final bool enableMotion;

  @override
  Widget build(BuildContext context) {
    final color = Color(medication.accentValue);
    final colors = Theme.of(context).colorScheme;
    final doses = controller.scheduledDosesForMedicationOn(
      medication,
      DateTime.now(),
    );
    final completed = doses.where((dose) => dose.isCompleted).length;
    final nextPending = controller.nextPendingDoseForMedication(
      medication,
      DateTime.now(),
    );
    final progress = doses.isEmpty ? 0.0 : completed / doses.length;

    return Hero(
      tag: 'medication-${medication.id}',
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: isTaken
                  ? color.withValues(alpha: 0.42)
                  : colors.outlineVariant.withValues(alpha: 0.8),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: color.withValues(alpha: isTaken ? 0.14 : 0.07),
                blurRadius: 22,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Column(
              children: <Widget>[
                InkWell(
                  onTap: () => _openDetails(context),
                  child: Padding(
                    padding: density.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              width: density == MedicationCardDensity.compact
                                  ? 50
                                  : 58,
                              height: density == MedicationCardDensity.compact
                                  ? 50
                                  : 58,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: <Color>[
                                    color,
                                    Color.lerp(color, Colors.white, 0.18)!,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(19),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.22),
                                    blurRadius: 14,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Icon(
                                iconForKind(medication.kind),
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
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
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: -0.2,
                                              ),
                                        ),
                                      ),
                                      if (medication.isCritical)
                                        Tooltip(
                                          message: context.l10n.text('criticalMedication'),
                                          child: Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: BoxDecoration(
                                              color: colors.errorContainer,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.priority_high_rounded,
                                              size: 17,
                                              color: colors.error,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    medication.dose,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            PopupMenuButton<_CardAction>(
                              tooltip: context.l10n.text('medicationActions'),
                              onSelected: (action) =>
                                  _handleAction(context, action),
                              itemBuilder: (context) => <PopupMenuEntry<_CardAction>>[
                                PopupMenuItem<_CardAction>(
                                  value: _CardAction.edit,
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.edit_rounded),
                                    title: Text(context.l10n.text('edit')),
                                  ),
                                ),
                                PopupMenuItem<_CardAction>(
                                  value: _CardAction.toggle,
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(
                                      medication.isActive
                                          ? Icons.pause_circle_outline_rounded
                                          : Icons.play_circle_outline_rounded,
                                    ),
                                    title: Text(
                                      medication.isActive
                                          ? context.l10n.text('pause')
                                          : context.l10n.text('resume'),
                                    ),
                                  ),
                                ),
                                PopupMenuItem<_CardAction>(
                                  value: _CardAction.delete,
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.delete_outline_rounded),
                                    title: Text(context.l10n.text('archive')),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            _MetaChip(
                              icon: Icons.calendar_view_week_rounded,
                              label: context.l10n.weekdaysLabel(medication.weekdays),
                              color: color,
                            ),
                            if (medication.withFood)
                              _MetaChip(
                                icon: Icons.restaurant_rounded,
                                label: 'Öğünle',
                                color: color,
                              ),
                            if (!medication.isActive)
                              _MetaChip(
                                icon: Icons.pause_rounded,
                                label: 'Duraklatıldı',
                                color: colors.error,
                              ),
                          ],
                        ),
                        if (doses.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: doses
                                .map((dose) => _DoseChip(
                                      dose: dose,
                                      color: color,
                                      onTap: () => _handleDoseTap(context, dose),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    minHeight: 7,
                                    value: progress,
                                    color: color,
                                    backgroundColor:
                                        colors.surfaceContainerHighest,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '$completed/${doses.length}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                        ] else ...<Widget>[
                          const SizedBox(height: 14),
                          Text(
                            medication.isActive
                                ? context.l10n.text('notScheduledToday')
                                : context.l10n.text('planIsPaused'),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                        if (medication.instructions.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 13),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  medication.instructions,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                        height: 1.35,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  color: color.withValues(alpha: 0.055),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: isTaken ? const Color(0xFF2E7D57) : color,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: medication.isActive && nextPending != null
                          ? () => controller.markMedicationTaken(
                                medication,
                                scheduledAt: nextPending.scheduledAt,
                              )
                          : null,
                      icon: Icon(
                        isTaken
                            ? Icons.task_alt_rounded
                            : nextPending == null
                                ? Icons.event_busy_rounded
                                : Icons.medication_rounded,
                      ),
                      label: Text(
                        isTaken
                            ? context.l10n.text('todayDosesCompleted')
                            : nextPending == null
                                ? context.l10n.text('notScheduled')
                                : context.l10n.format('tookDoseAt', <String, Object?>{'time': timeLabel(nextPending.scheduledAt)}),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openDetails(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MedicationDetailScreen(
          medication: medication,
          controller: controller,
          enableMotion: enableMotion,
        ),
      ),
    );
  }

  Future<void> _handleDoseTap(BuildContext context, ScheduledDose dose) async {
    if (dose.isCompleted || dose.isSkipped) {
      final undo = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.text('undoDoseQuestion')),
          content: Text(context.l10n.format('undoDoseBody', <String, Object?>{'time': timeLabel(dose.scheduledAt)})),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.text('cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(context.l10n.text('undo')),
            ),
          ],
        ),
      );
      if (undo == true) {
        await controller.undoDose(medication, dose.scheduledAt);
      }
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                context.l10n.format('doseAt', <String, Object?>{'time': timeLabel(dose.scheduledAt)}),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await controller.markMedicationTaken(
                      medication,
                      scheduledAt: dose.scheduledAt,
                    );
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: Text(context.l10n.text('markAsTaken')),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await controller.skipDose(medication, dose.scheduledAt);
                  },
                  icon: const Icon(Icons.fast_forward_rounded),
                  label: Text(context.l10n.text('skipThisDose')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleAction(BuildContext context, _CardAction action) async {
    switch (action) {
      case _CardAction.edit:
        await showEditMedicationSheet(context, controller, medication);
        break;
      case _CardAction.toggle:
        await controller.setMedicationActive(
          medication,
          isActive: !medication.isActive,
        );
        break;
      case _CardAction.delete:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(context.l10n.text('archiveMedicationQuestion')),
            content: Text(
              context.l10n.format('archiveMedicationBody', <String, Object?>{'name': medication.name}),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(context.l10n.text('cancel')),
              ),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(true),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(context.l10n.text('archive')),
              ),
            ],
          ),
        );
        if (confirmed == true) await controller.deleteMedication(medication);
        break;
    }
  }
}
