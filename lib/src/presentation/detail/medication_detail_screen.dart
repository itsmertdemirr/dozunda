import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../logic/medication_controller.dart';
import '../../models/medication.dart';
import '../../models/medication_log.dart';
import '../../models/scheduled_dose.dart';
import '../medication_visuals.dart';
import '../widgets/add_medication_sheet.dart';

part 'medication_detail_components.dart';
part 'medication_detail_history.dart';

class MedicationDetailScreen extends StatelessWidget {
  const MedicationDetailScreen({
    super.key,
    required this.medication,
    required this.controller,
    required this.enableMotion,
  });

  final Medication medication;
  final MedicationController controller;
  final bool enableMotion;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final current = _currentMedication();
        if (current == null) {
          return Scaffold(
            appBar: AppBar(title: Text(context.l10n.text('medicationDetail'))),
            body: Center(child: Text(context.l10n.text('medicationMissing'))),
          );
        }
        final color = Color(current.accentValue);
        final todayDoses = controller.scheduledDosesForMedicationOn(
          current,
          DateTime.now(),
        );
        final logs = controller.logsFor(current);

        return Scaffold(
          appBar: AppBar(
            title: Text(current.name),
            actions: <Widget>[
              IconButton(
                onPressed: () =>
                    showEditMedicationSheet(context, controller, current),
                tooltip: context.l10n.text('edit'),
                icon: const Icon(Icons.edit_rounded),
              ),
              IconButton(
                onPressed: () => _confirmDelete(context, current),
                tooltip: context.l10n.text('archive'),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = constraints.maxWidth >= 760 ? 32.0 : 18.0;
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 40),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _HeroCard(medication: current, color: color),
                          const SizedBox(height: 16),
                          _StatusCard(
                            medication: current,
                            color: color,
                            onChanged: (value) => controller.setMedicationActive(
                              current,
                              isActive: value,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _ScheduleOverview(medication: current, color: color),
                          if (current.instructions.isNotEmpty ||
                              current.withFood) ...<Widget>[
                            const SizedBox(height: 16),
                            _InstructionsCard(
                              medication: current,
                              color: color,
                            ),
                          ],
                          const SizedBox(height: 24),
                          _SectionHeader(
                            title: context.l10n.text('todayDoses'),
                            subtitle: todayDoses.isEmpty
                                ? context.l10n.text('noDosesForToday')
                                : '${todayDoses.where((dose) => dose.isCompleted).length}/${todayDoses.length} tamamlandı',
                          ),
                          const SizedBox(height: 12),
                          if (todayDoses.isEmpty)
                            _EmptyState(
                              icon: Icons.event_busy_rounded,
                              text: context.l10n.text('todayNotScheduled'),
                            )
                          else
                            for (final dose in todayDoses) ...<Widget>[
                              _TodayDoseTile(
                                dose: dose,
                                color: color,
                                onTaken: () => controller.markMedicationTaken(
                                  current,
                                  scheduledAt: dose.scheduledAt,
                                ),
                                onSkipped: () => controller.skipDose(
                                  current,
                                  dose.scheduledAt,
                                ),
                                onUndo: () => controller.undoDose(
                                  current,
                                  dose.scheduledAt,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                          const SizedBox(height: 20),
                          _SectionHeader(
                            title: context.l10n.text('history'),
                            subtitle: logs.isEmpty
                                ? context.l10n.text('noDoseHistory')
                                : context.l10n.format('recentRecords', <String, Object?>{
                                    'count': logs.length > 30 ? 30 : logs.length,
                                  }),
                          ),
                          const SizedBox(height: 12),
                          if (logs.isEmpty)
                            _EmptyState(
                              icon: Icons.history_rounded,
                              text: context.l10n.text('firstDoseHistoryHint'),
                            )
                          else
                            Card(
                              child: Column(
                                children: <Widget>[
                                  for (var index = 0;
                                      index < logs.take(30).length;
                                      index++) ...<Widget>[
                                    _HistoryTile(log: logs[index]),
                                    if (index != logs.take(30).length - 1)
                                      const Divider(
                                        height: 1,
                                        indent: 70,
                                        endIndent: 18,
                                      ),
                                  ],
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Medication? _currentMedication() {
    final id = medication.id;
    if (id == null) return medication;
    for (final item in controller.medications) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> _confirmDelete(
    BuildContext context,
    Medication current,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.text('archiveMedicationQuestion')),
        content: Text(
          context.l10n.format('archiveMedicationBody', <String, Object?>{'name': current.name}),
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
    if (confirmed != true) return;
    await controller.deleteMedication(current);
    if (context.mounted && controller.lastOperationSucceeded) {
      Navigator.of(context).pop();
    }
  }
}
