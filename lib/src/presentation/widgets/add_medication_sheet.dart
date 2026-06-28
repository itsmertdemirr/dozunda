import 'package:flutter/material.dart';

import '../../core/app_failure.dart';
import '../../l10n/app_localizations.dart';
import '../../logic/medication_controller.dart';
import '../../models/medication.dart';
import '../medication_visuals.dart';

part 'add_medication_components.dart';

Future<void> showAddMedicationSheet(
  BuildContext context,
  MedicationController controller,
) {
  return _showMedicationSheet(context, controller, null);
}

Future<void> showEditMedicationSheet(
  BuildContext context,
  MedicationController controller,
  Medication medication,
) {
  return _showMedicationSheet(context, controller, medication);
}

Future<void> _showMedicationSheet(
  BuildContext context,
  MedicationController controller,
  Medication? medication,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _MedicationEditorSheet(
      controller: controller,
      medication: medication,
    ),
  );
}

class _MedicationEditorSheet extends StatefulWidget {
  const _MedicationEditorSheet({
    required this.controller,
    this.medication,
  });

  final MedicationController controller;
  final Medication? medication;

  @override
  State<_MedicationEditorSheet> createState() => _MedicationEditorSheetState();
}

class _MedicationEditorSheetState extends State<_MedicationEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  final _instructionsController = TextEditingController();

  var _kind = MedicationKind.pill;
  var _times = <TimeOfDay>[const TimeOfDay(hour: 9, minute: 0)];
  var _weekdays = <int>{1, 2, 3, 4, 5, 6, 7};
  var _startDate = _dateOnly(DateTime.now());
  DateTime? _endDate;
  var _accentValue = 0xFF087E8B;
  var _isActive = true;
  var _withFood = false;
  var _isCritical = false;
  var _isSaving = false;

  static const _colors = <int>[
    0xFF087E8B,
    0xFF2E7D5B,
    0xFFB86B14,
    0xFFD94B4B,
    0xFFD94B73,
    0xFF7A4FB7,
    0xFF4D5FC7,
    0xFF3478B8,
  ];

  static const _weekdayLabels = <int, String>{
    1: 'P',
    2: 'S',
    3: 'Ç',
    4: 'P',
    5: 'C',
    6: 'C',
    7: 'P',
  };

  @override
  void initState() {
    super.initState();
    final medication = widget.medication;
    if (medication != null) {
      _nameController.text = medication.name;
      _doseController.text = medication.dose;
      _instructionsController.text = medication.instructions;
      _kind = medication.kind;
      _times = medication.allReminderMinutes
          .map((minutes) => TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60))
          .toList();
      _weekdays = medication.weekdays.toSet();
      _startDate = medication.startDate;
      _endDate = medication.endDate;
      _accentValue = medication.accentValue;
      _isActive = medication.isActive;
      _withFood = medication.withFood;
      _isCritical = medication.isCritical;
    }
    _nameController.addListener(_refresh);
    _doseController.addListener(_refresh);
  }

  @override
  void dispose() {
    _nameController
      ..removeListener(_refresh)
      ..dispose();
    _doseController
      ..removeListener(_refresh)
      ..dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  List<String> get _dosePresets => switch (_kind) {
        MedicationKind.pill => const <String>[
            '1 tablet',
            '1/2 tablet',
            '2 tablet',
          ],
        MedicationKind.syrup => const <String>[
            '5 ml',
            '10 ml',
            '1 ölçek',
          ],
        MedicationKind.injection => const <String>[
            '1 doz',
            '0.5 ml',
            '1 ampul',
          ],
      };

  Future<void> _addTime() async {
    final last = _times.isEmpty ? const TimeOfDay(hour: 9, minute: 0) : _times.last;
    final picked = await showTimePicker(context: context, initialTime: last);
    if (picked == null || !mounted) return;
    final minute = picked.hour * 60 + picked.minute;
    if (_times.any((time) => time.hour * 60 + time.minute == minute)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.text('duplicateDoseTime'))),
      );
      return;
    }
    setState(() {
      _times.add(picked);
      _sortTimes();
    });
  }

  Future<void> _editTime(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _times[index],
    );
    if (picked == null || !mounted) return;
    final minute = picked.hour * 60 + picked.minute;
    final duplicate = _times.asMap().entries.any(
          (entry) =>
              entry.key != index &&
              entry.value.hour * 60 + entry.value.minute == minute,
        );
    if (duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.text('duplicateDoseTime'))),
      );
      return;
    }
    setState(() {
      _times[index] = picked;
      _sortTimes();
    });
  }

  void _sortTimes() {
    _times.sort((a, b) =>
        (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _startDate = _dateOnly(picked);
      if (_endDate != null && _endDate!.isBefore(_startDate)) {
        _endDate = null;
      }
    });
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate.add(const Duration(days: 30)),
      firstDate: _startDate,
      lastDate: _startDate.add(const Duration(days: 3650)),
    );
    if (picked != null && mounted) setState(() => _endDate = _dateOnly(picked));
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.text('requireDoseTime'))),
      );
      return;
    }
    if (_weekdays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.text('requireWeekday'))),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final existing = widget.medication;
      final minuteValues = _times
          .map((time) => time.hour * 60 + time.minute)
          .toList()
        ..sort();
      final medication = Medication(
        id: existing?.id,
        name: _nameController.text,
        dose: _doseController.text,
        kind: _kind,
        reminderMinutes: minuteValues.first,
        additionalReminderMinutes: minuteValues.skip(1),
        accentValue: _accentValue,
        isActive: _isActive,
        startDate: _startDate,
        endDate: _endDate,
        weekdays: _weekdays,
        instructions: _instructionsController.text,
        withFood: _withFood,
        isCritical: _isCritical,
        createdAt: existing?.createdAt,
      );
      if (existing == null) {
        await widget.controller.addMedication(medication);
      } else {
        await widget.controller.updateMedication(medication);
      }
      if (mounted && widget.controller.lastOperationSucceeded) {
        Navigator.of(context).pop();
      }
    } on AppFailure catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.userMessage)),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final colors = Theme.of(context).colorScheme;
    final accent = Color(_accentValue);
    final editing = widget.medication != null;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.94),
      child: Material(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 12, 8),
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: colors.outlineVariant,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
                  tooltip: context.l10n.text('close'),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                28 + media.viewInsets.bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Form(
                    key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      editing
                          ? context.l10n.text('editMedication')
                          : context.l10n.text('newMedicationPlan'),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.text('medicationFormSubtitle'),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 18),
                    _MedicationPreview(
                      name: _nameController.text,
                      dose: _doseController.text,
                      kind: _kind,
                      times: _times,
                      accent: accent,
                      isActive: _isActive,
                      isCritical: _isCritical,
                    ),
                    const SizedBox(height: 22),
                    _SectionTitle(
                      icon: Icons.medication_rounded,
                      title: context.l10n.text('medicationInfo'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: context.l10n.text('medicationName'),
                        hintText: 'Örn. Vitamin D',
                        prefixIcon: Icon(Icons.medication_rounded),
                      ),
                      validator: (value) => value == null || value.trim().isEmpty
                          ? 'İlaç adı gerekli'
                          : value.trim().length > 80
                              ? 'İlaç adı çok uzun'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _doseController,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: context.l10n.text('dose'),
                        hintText: 'Örn. 1 tablet',
                        prefixIcon: Icon(Icons.straighten_rounded),
                      ),
                      validator: (value) => value == null || value.trim().isEmpty
                          ? 'Doz bilgisi gerekli'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _dosePresets.map((dose) {
                        final selected = _doseController.text.trim() == dose;
                        return ChoiceChip(
                          showCheckmark: true,
                          checkmarkColor: accent,
                          backgroundColor: colors.surfaceContainerLowest,
                          selectedColor: accent.withValues(alpha: 0.16),
                          side: BorderSide(
                            color: selected ? accent : colors.outlineVariant,
                            width: selected ? 1.5 : 1,
                          ),
                          labelStyle: TextStyle(
                            color: colors.onSurface,
                            fontWeight: selected
                                ? FontWeight.w900
                                : FontWeight.w700,
                          ),
                          label: Text(dose),
                          selected: selected,
                          onSelected: (_) {
                            _doseController.text = dose;
                            _doseController.selection = TextSelection.collapsed(
                              offset: dose.length,
                            );
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final compact = constraints.maxWidth < 420;
                        final itemWidth = compact
                            ? constraints.maxWidth
                            : (constraints.maxWidth - 12) / 2;
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: MedicationKind.values.map((kind) {
                            final selected = _kind == kind;
                            return SizedBox(
                              width: itemWidth,
                              child: _MedicationKindCard(
                                label: context.l10n.kindLabel(kind.name),
                                icon: iconForKind(kind),
                                isSelected: selected,
                                accent: accent,
                                onTap: () {
                                  setState(() {
                                    _kind = kind;
                                    _doseController.clear();
                                  });
                                },
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    _SectionTitle(
                      icon: Icons.schedule_rounded,
                      title: context.l10n.text('doseTimes'),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.text('multipleDosesHelp'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: <Widget>[
                        for (var index = 0; index < _times.length; index++)
                          InputChip(
                            backgroundColor: accent.withValues(alpha: 0.10),
                            side: BorderSide(
                              color: accent.withValues(alpha: 0.42),
                            ),
                            avatar: Icon(
                              Icons.schedule_rounded,
                              size: 18,
                              color: accent,
                            ),
                            deleteIconColor: colors.onSurfaceVariant,
                            labelStyle: TextStyle(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w800,
                            ),
                            label: Text(_times[index].format(context)),
                            onPressed: () => _editTime(index),
                            onDeleted: _times.length == 1
                                ? null
                                : () => setState(() => _times.removeAt(index)),
                          ),
                        ActionChip(
                          backgroundColor: colors.surfaceContainerLowest,
                          side: BorderSide(color: colors.outlineVariant),
                          avatar: Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: accent,
                          ),
                          labelStyle: TextStyle(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                          label: Text(context.l10n.text('addDoseTime')),
                          onPressed: _addTime,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _SectionTitle(
                      icon: Icons.calendar_view_week_rounded,
                      title: context.l10n.text('repeatingDays'),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List<Widget>.generate(7, (index) {
                        final day = index + 1;
                        final selected = _weekdays.contains(day);
                        return SizedBox(
                          width: 52,
                          height: 52,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              setState(() {
                                selected
                                    ? _weekdays.remove(day)
                                    : _weekdays.add(day);
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selected
                                    ? accent
                                    : colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                _weekdayLabels[day]!,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: selected
                                          ? Colors.white
                                          : colors.onSurfaceVariant,
                                      fontWeight: FontWeight.w900,
                                    ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                    _SectionTitle(
                      icon: Icons.date_range_rounded,
                      title: context.l10n.text('treatmentPeriod'),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final vertical = constraints.maxWidth < 520;
                        final start = _DateButton(
                          label: context.l10n.text('startDate'),
                          value: _dateLabel(_startDate),
                          onPressed: _pickStartDate,
                        );
                        final end = _DateButton(
                          label: context.l10n.text('endDate'),
                          value: _endDate == null
                              ? 'Süresiz'
                              : _dateLabel(_endDate!),
                          onPressed: _pickEndDate,
                          onClear: _endDate == null
                              ? null
                              : () => setState(() => _endDate = null),
                        );
                        if (vertical) {
                          return Column(
                            children: <Widget>[
                              start,
                              const SizedBox(height: 10),
                              end,
                            ],
                          );
                        }
                        return Row(
                          children: <Widget>[
                            Expanded(child: start),
                            const SizedBox(width: 10),
                            Expanded(child: end),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    _SectionTitle(
                      icon: Icons.notes_rounded,
                      title: context.l10n.text('usageNotes'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _instructionsController,
                      minLines: 2,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: context.l10n.text('optionalInstructions'),
                        hintText: 'Örn. Bol suyla al',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.l10n.text('withFood')),
                      subtitle: Text(context.l10n.text('withFoodHelp')),
                      secondary: const Icon(Icons.restaurant_rounded),
                      value: _withFood,
                      onChanged: (value) => setState(() => _withFood = value),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.l10n.text('criticalMedication')),
                      subtitle: Text(context.l10n.text('criticalMedicationHelp')),
                      secondary: const Icon(Icons.priority_high_rounded),
                      value: _isCritical,
                      onChanged: (value) => setState(() => _isCritical = value),
                    ),
                    if (editing)
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(context.l10n.text('planActive')),
                        subtitle: Text(
                          _isActive
                              ? context.l10n.text('medicationIncluded')
                              : context.l10n.text('medicationPaused'),
                        ),
                        secondary: const Icon(Icons.notifications_active_rounded),
                        value: _isActive,
                        onChanged: (value) => setState(() => _isActive = value),
                      ),
                    const SizedBox(height: 20),
                    _SectionTitle(
                      icon: Icons.palette_rounded,
                      title: context.l10n.text('cardColor'),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _colors.map((value) {
                        return _ColorChoice(
                          colorValue: value,
                          isSelected: _accentValue == value,
                          onSelected: () => setState(() => _accentValue = value),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 26),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          disabledBackgroundColor:
                              colors.surfaceContainerHighest,
                          disabledForegroundColor: colors.onSurfaceVariant,
                        ),
                        onPressed: _isSaving ? null : _save,
                        icon: _isSaving
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.check_rounded),
                        label: Text(
                          _isSaving
                              ? context.l10n.text('saving')
                              : editing
                                  ? context.l10n.text('saveChanges')
                                  : context.l10n.text('createPlan'),
                        ),
                      ),
                    ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}
