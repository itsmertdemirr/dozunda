import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_metadata.dart';
import '../../l10n/app_localizations.dart';

import '../../logic/medication_controller.dart';
import '../../models/medication.dart';
import '../../services/notification_service.dart';
import '../personalization/app_personalization.dart';
import '../widgets/add_medication_sheet.dart';
import '../widgets/adherence_chart.dart';
import '../widgets/gamification_panel.dart';
import '../widgets/medication_calendar.dart';
import '../widgets/medication_card.dart';
import '../widgets/personalization_sheet.dart';
import '../widgets/recommendation_panel.dart';

part 'home_today_tab.dart';
part 'home_calendar_tab.dart';
part 'home_insights_tab.dart';
part 'home_settings_tab.dart';
part 'home_components.dart';
part 'home_progress_components.dart';
part 'home_plan_components.dart';
part 'home_insight_settings_components.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.personalizationController,
    required this.onAppLockChanged,
  });

  final MedicationController controller;
  final AppPersonalizationController personalizationController;
  final Future<bool> Function(bool enabled) onAppLockChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var _tab = 0;
  var _filter = _MedicationFilter.all;
  String? _lastShownMessage;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        widget.controller,
        widget.personalizationController,
      ]),
      builder: (context, _) {
        _showControllerMessage();
        final controller = widget.controller;
        final personalization = widget.personalizationController;
        final page = controller.isLoading
            ? const _LoadingState()
            : controller.error != null
                ? _ErrorState(
                    message: controller.error!,
                    onRetry: controller.initialize,
                  )
                : IndexedStack(
                    index: _tab,
                    children: <Widget>[
                      _TodayTab(
                        controller: controller,
                        personalization: personalization,
                        filter: _filter,
                        onFilterChanged: (value) =>
                            setState(() => _filter = value),
                      ),
                      _CalendarTab(
                        controller: controller,
                        personalization: personalization,
                      ),
                      _InsightsTab(
                        controller: controller,
                        personalization: personalization,
                      ),
                      _SettingsTab(
                        controller: controller,
                        personalization: personalization,
                        onAppLockChanged: _changeAppLock,
                      ),
                    ],
                  );

        return LayoutBuilder(
          builder: (context, constraints) {
            final useRail = constraints.maxWidth >= 900;
            final extendRail = constraints.maxWidth >= 1180;
            return Scaffold(
              // Keep the page viewport above the mobile navigation bar.
              // Extending the body caused settings rows and other content to
              // remain hidden underneath the bar on phones.
              extendBody: false,
              floatingActionButton: _tab == 0 &&
                      !controller.isLoading &&
                      controller.medications.isNotEmpty
                  ? FloatingActionButton.extended(
                      onPressed: controller.isOperating
                          ? null
                          : () => showAddMedicationSheet(context, controller),
                      tooltip: context.l10n.text('addNewMedication'),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(context.l10n.text('addMedication')),
                    )
                  : null,
              bottomNavigationBar: useRail
                  ? null
                  : NavigationBar(
                      selectedIndex: _tab,
                      onDestinationSelected: _selectTab,
                      destinations: <NavigationDestination>[
                        NavigationDestination(
                          icon: const Icon(Icons.today_outlined),
                          selectedIcon: const Icon(Icons.today_rounded),
                          label: context.l10n.text('today'),
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.calendar_month_outlined),
                          selectedIcon: const Icon(Icons.calendar_month_rounded),
                          label: context.l10n.text('calendar'),
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.insights_outlined),
                          selectedIcon: const Icon(Icons.insights_rounded),
                          label: context.l10n.text('insights'),
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.tune_outlined),
                          selectedIcon: const Icon(Icons.tune_rounded),
                          label: context.l10n.text('settings'),
                        ),
                      ],
                    ),
              body: SafeArea(
                bottom: useRail,
                child: useRail
                    ? Row(
                        children: <Widget>[
                          NavigationRail(
                            selectedIndex: _tab,
                            onDestinationSelected: _selectTab,
                            extended: extendRail,
                            groupAlignment: -0.72,
                            minExtendedWidth: 220,
                            leading: Padding(
                              padding: const EdgeInsets.only(bottom: 24),
                              child: _RailBrand(extended: extendRail),
                            ),
                            destinations: <NavigationRailDestination>[
                              NavigationRailDestination(
                                icon: const Icon(Icons.today_outlined),
                                selectedIcon: const Icon(Icons.today_rounded),
                                label: Text(context.l10n.text('today')),
                              ),
                              NavigationRailDestination(
                                icon: const Icon(Icons.calendar_month_outlined),
                                selectedIcon: const Icon(Icons.calendar_month_rounded),
                                label: Text(context.l10n.text('calendar')),
                              ),
                              NavigationRailDestination(
                                icon: const Icon(Icons.insights_outlined),
                                selectedIcon: const Icon(Icons.insights_rounded),
                                label: Text(context.l10n.text('insights')),
                              ),
                              NavigationRailDestination(
                                icon: const Icon(Icons.tune_outlined),
                                selectedIcon: const Icon(Icons.tune_rounded),
                                label: Text(context.l10n.text('settings')),
                              ),
                            ],
                          ),
                          VerticalDivider(
                            width: 1,
                            color: Theme.of(context)
                                .colorScheme
                                .outlineVariant
                                .withValues(alpha: 0.65),
                          ),
                          Expanded(child: page),
                        ],
                      )
                    : page,
              ),
            );
          },
        );
      },
    );
  }

  void _selectTab(int value) {
    if (_tab == value) return;
    setState(() => _tab = value);
  }

  Future<void> _changeAppLock(bool enabled) async {
    final changed = await widget.onAppLockChanged(enabled);
    if (!mounted || changed) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.text('appLockEnableFailed'),
          ),
        ),
      );
  }

  void _showControllerMessage() {
    final message = widget.controller.message;
    if (message == null || message == _lastShownMessage) return;
    _lastShownMessage = message;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final current = widget.controller.consumeMessage();
      if (current == null) return;
      final visibleMessage = context.l10n.locale.languageCode == 'tr'
          ? current
          : context.l10n.text(
              widget.controller.lastOperationSucceeded
                  ? 'operationCompleted'
                  : 'operationFailed',
            );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(visibleMessage),
            action: SnackBarAction(
              label: context.l10n.text('ok'),
              onPressed: () {},
            ),
          ),
        );
    });
  }
}

class _RailBrand extends StatelessWidget {
  const _RailBrand({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final mark = Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[colors.primary, colors.tertiary],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.medication_rounded,
        color: Colors.white,
        size: 24,
      ),
    );
    if (!extended) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        mark,
        const SizedBox(width: 12),
        Text(
          'Dozunda',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
        ),
      ],
    );
  }
}
