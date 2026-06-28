import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

import '../../logic/medication_controller.dart';
import '../../models/scheduled_dose.dart';
import '../medication_visuals.dart';

part 'medication_calendar_components.dart';
part 'medication_calendar_timeline.dart';

class MedicationCalendarView extends StatefulWidget {
  const MedicationCalendarView({
    super.key,
    required this.controller,
    required this.accentColor,
    required this.enableMotion,
  });

  final MedicationController controller;
  final Color accentColor;
  final bool enableMotion;

  @override
  State<MedicationCalendarView> createState() => _MedicationCalendarViewState();
}

class _MedicationCalendarViewState extends State<MedicationCalendarView> {
  late DateTime _selectedDate;
  late DateTime _visibleMonth;


  @override
  void initState() {
    super.initState();
    _selectedDate = _dateOnly(DateTime.now());
    _visibleMonth = DateTime(_selectedDate.year, _selectedDate.month);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _CalendarHeader(
          monthLabel: DateFormat.yMMMM(
            Localizations.localeOf(context).toLanguageTag(),
          ).format(_visibleMonth),
          onPrevious: () => _changeMonth(-1),
          onNext: () => _changeMonth(1),
          onToday: _goToToday,
        ),
        const SizedBox(height: 14),
        _MonthCalendar(
          visibleMonth: _visibleMonth,
          selectedDate: _selectedDate,
          controller: widget.controller,
          accentColor: widget.accentColor,
          onSelected: (date) => setState(() => _selectedDate = date),
        ),
        const SizedBox(height: 22),
        _SelectedDayPlan(
          date: _selectedDate,
          controller: widget.controller,
          accentColor: widget.accentColor,
          enableMotion: widget.enableMotion,
        ),
      ],
    );
  }

  void _changeMonth(int amount) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + amount,
      );
    });
  }

  void _goToToday() {
    final today = _dateOnly(DateTime.now());
    setState(() {
      _selectedDate = today;
      _visibleMonth = DateTime(today.year, today.month);
    });
  }
}
