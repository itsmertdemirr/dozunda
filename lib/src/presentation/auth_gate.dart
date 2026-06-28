import 'package:flutter/material.dart';

import '../logic/medication_controller.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import 'home/home_screen.dart';
import 'personalization/app_personalization.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.authService,
    required this.controller,
    required this.personalizationController,
  });

  final AuthService authService;
  final MedicationController controller;
  final AppPersonalizationController personalizationController;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> with WidgetsBindingObserver {
  var _isChecking = false;
  var _isUnlocked = false;
  AuthenticationResult? _lastResult;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.personalizationController.addListener(_onPreferencesChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _evaluateLock());
  }

  @override
  void dispose() {
    widget.personalizationController.removeListener(_onPreferencesChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      if (widget.personalizationController.appLockEnabled && mounted) {
        setState(() => _isUnlocked = false);
      }
    }
  }

  void _onPreferencesChanged() {
    if (!widget.personalizationController.hasLoaded) return;
    if (!widget.personalizationController.appLockEnabled && !_isUnlocked) {
      setState(() {
        _isUnlocked = true;
        _lastResult = null;
      });
      return;
    }
    if (widget.personalizationController.appLockEnabled &&
        !_isUnlocked &&
        !_isChecking &&
        _lastResult == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isChecking && !_isUnlocked) {
          _authenticate();
        }
      });
    }
  }

  Future<void> _evaluateLock() async {
    if (!widget.personalizationController.hasLoaded) return;
    if (!widget.personalizationController.appLockEnabled) {
      if (mounted) setState(() => _isUnlocked = true);
      return;
    }
    await _authenticate();
  }

  Future<bool> _changeAppLock(bool enabled) async {
    if (!enabled) {
      await widget.personalizationController.setAppLockEnabled(false);
      if (mounted) {
        setState(() {
          _isUnlocked = true;
          _lastResult = null;
        });
      }
      return true;
    }

    final result = await widget.authService.authenticate();
    if (!mounted) return false;
    setState(() => _lastResult = result);
    if (result != AuthenticationResult.authenticated) return false;

    await widget.personalizationController.setAppLockEnabled(true);
    if (mounted) setState(() => _isUnlocked = true);
    return true;
  }

  Future<void> _resetLockedData() async {
    if (widget.controller.isLoading || widget.controller.isOperating) return;
    final inputController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        var value = '';
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(context.l10n.text('resetLockedData')),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(context.l10n.text('resetLockedDataBody')),
                  const SizedBox(height: 16),
                  TextField(
                    controller: inputController,
                    autofocus: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: context.l10n.text('typeDeleteToConfirm'),
                    ),
                    onChanged: (next) => setDialogState(() => value = next),
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(context.l10n.text('cancel')),
                ),
                FilledButton(
                  onPressed: _matchesDeleteConfirmation(
                    value,
                    Localizations.localeOf(context),
                  )
                      ? () => Navigator.pop(dialogContext, true)
                      : null,
                  child: Text(context.l10n.text('deleteAndReset')),
                ),
              ],
            );
          },
        );
      },
    );
    inputController.dispose();
    if (confirmed != true || !mounted) return;

    await widget.controller.clearAllHealthData();
    if (!mounted) return;
    if (!widget.controller.lastOperationSucceeded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.message ?? context.l10n.text('dataCouldNotBeDeleted'),
          ),
        ),
      );
      return;
    }
    await widget.personalizationController.clearPersonalization();
    if (mounted) {
      setState(() {
        _isUnlocked = true;
        _lastResult = null;
      });
    }
  }

  Future<void> _authenticate() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);
    final result = await widget.authService.authenticate();
    if (!mounted) return;
    setState(() {
      _lastResult = result;
      _isUnlocked = result == AuthenticationResult.authenticated;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.personalizationController,
      builder: (context, _) {
        if (!widget.personalizationController.hasLoaded) {
          return const _SecureSplash();
        }
        if (!widget.personalizationController.appLockEnabled || _isUnlocked) {
          return HomeScreen(
            controller: widget.controller,
            personalizationController: widget.personalizationController,
            onAppLockChanged: _changeAppLock,
          );
        }
        return _LockScreen(
          isChecking: _isChecking,
          result: _lastResult,
          onUnlock: _authenticate,
          onResetData: _resetLockedData,
        );
      },
    );
  }
}

bool _matchesDeleteConfirmation(String value, Locale locale) {
  final normalized = value.trim().toUpperCase();
  return locale.languageCode == 'en'
      ? normalized == 'DELETE'
      : normalized == 'SİL' || normalized == 'SIL';
}

class _SecureSplash extends StatelessWidget {
  const _SecureSplash();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[colors.primary, colors.tertiary],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.medication_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Dozunda',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 18),
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({
    required this.isChecking,
    required this.result,
    required this.onUnlock,
    required this.onResetData,
  });

  final bool isChecking;
  final AuthenticationResult? result;
  final VoidCallback onUnlock;
  final Future<void> Function() onResetData;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final message = switch (result) {
      AuthenticationResult.unavailable => l10n.text('lockUnavailable'),
      AuthenticationResult.failed => l10n.text('lockFailed'),
      AuthenticationResult.cancelled => l10n.text('lockCancelled'),
      _ => l10n.text('lockPrompt'),
    };
    final canReset = result == AuthenticationResult.unavailable ||
        result == AuthenticationResult.failed;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              colors.primaryContainer,
                              colors.tertiaryContainer,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Icon(
                          Icons.fingerprint_rounded,
                          color: colors.onPrimaryContainer,
                          size: 50,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.text('lockTitle'),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.4,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        message,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.45,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 26),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: isChecking ? null : onUnlock,
                          icon: isChecking
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.lock_open_rounded),
                          label: Text(
                            isChecking
                                ? l10n.text('authenticating')
                                : l10n.text('unlock'),
                          ),
                        ),
                      ),
                      if (canReset) ...<Widget>[
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: isChecking ? null : onResetData,
                          child: Text(l10n.text('deleteResetAction')),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
