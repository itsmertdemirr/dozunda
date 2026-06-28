part of 'home_screen.dart';

class _SettingsTab extends StatefulWidget {
  const _SettingsTab({
    required this.controller,
    required this.personalization,
    required this.onAppLockChanged,
  });

  final MedicationController controller;
  final AppPersonalizationController personalization;
  final ValueChanged<bool> onAppLockChanged;

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  bool _busy = false;

  MedicationController get controller => widget.controller;
  AppPersonalizationController get personalization => widget.personalization;

  String get _displayName {
    final value = personalization.displayName.trim();
    return value.isEmpty ? 'Mert Demir' : value;
  }

  String get _personalizationSummary {
    return '$_displayName • ${personalization.palette.option.label} • '
        '${personalization.cardDensity.label} kartlar';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return _ResponsiveScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _PageHeader(
            eyebrow: l10n.text('settingsEyebrow'),
            title: l10n.text('settingsTitle'),
            subtitle: l10n.text('settingsSubtitle'),
          ),
          const SizedBox(height: 20),
          _SettingsSection(
            title: l10n.text('personalization'),
            children: <Widget>[
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const Icon(Icons.palette_outlined),
                title: Text(l10n.text('personalizeExperience')),
                subtitle: Text(_personalizationSummary),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showPersonalizationSheet(
                  context,
                  personalization,
                ),
              ),
              SwitchListTile.adaptive(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 4,
                ),
                secondary: const Icon(Icons.fingerprint_rounded),
                title: Text(l10n.text('appLock')),
                subtitle: Text(l10n.text('appLockSubtitle')),
                value: personalization.appLockEnabled,
                onChanged: _busy ? null : widget.onAppLockChanged,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SettingsSection(
            title: l10n.text('notifications'),
            children: <Widget>[
              _StatusRow(
                icon: controller.notificationHealth == NotificationHealth.ready
                    ? Icons.notifications_active_rounded
                    : Icons.notification_important_rounded,
                title: _notificationTitle(controller.notificationHealth),
                subtitle: controller.notificationStatusMessage ??
                    l10n.text('notificationDefault'),
                color: controller.notificationHealth == NotificationHealth.ready
                    ? const Color(0xFF2E7D57)
                    : colors.error,
              ),
              _StatusRow(
                icon: Icons.public_rounded,
                title: l10n.text('timezone'),
                subtitle: controller.timezoneName,
                color: colors.primary,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SettingsSection(
            title: l10n.text('privacy'),
            children: <Widget>[
              _StatusRow(
                icon: Icons.enhanced_encryption_rounded,
                title: l10n.text('encryptedLocalData'),
                subtitle: l10n.text('encryptedLocalDataSubtitle'),
                color: const Color(0xFF2E7D57),
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(l10n.text('archivedMedications')),
                subtitle: Text(
                  l10n.format(
                    'archiveCount',
                    <String, Object?>{
                      'count': controller.archivedMedicationCount,
                    },
                  ),
                ),
                enabled: controller.archivedMedicationCount > 0,
                onTap: controller.archivedMedicationCount > 0
                    ? _showArchive
                    : null,
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: colors.error,
                ),
                title: Text(
                  l10n.text('deleteAllData'),
                  style: TextStyle(
                    color: colors.error,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(l10n.text('deleteAllDataSubtitle')),
                onTap: _busy ? null : _confirmDeleteAll,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SettingsSection(
            title: l10n.text('dataExport'),
            children: <Widget>[
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const Icon(Icons.file_download_outlined),
                title: Text(l10n.text('exportJsonBackup')),
                subtitle: Text(l10n.text('exportJsonBackupSubtitle')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _busy ? null : _exportJsonBackup,
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const Icon(Icons.file_upload_outlined),
                title: Text(l10n.text('importJsonBackup')),
                subtitle: Text(l10n.text('importJsonBackupSubtitle')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _busy ? null : _importJsonBackup,
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const Icon(Icons.table_view_rounded),
                title: Text(l10n.text('exportCsvHistory')),
                subtitle: Text(l10n.text('exportCsvHistorySubtitle')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _busy ? null : _exportCsvHistory,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SettingsSection(
            title: l10n.text('appAndDeveloper'),
            children: <Widget>[
              _StatusRow(
                icon: Icons.medication_liquid_rounded,
                title: AppMetadata.versionLabel,
                subtitle: l10n.text('applicationDescription'),
                color: colors.primary,
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const Icon(Icons.code_rounded),
                title: const Text(
                  'Mert Demir',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(l10n.text('developerRole')),
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const Icon(Icons.account_tree_outlined),
                title: Text(l10n.text('githubProfile')),
                subtitle: const Text('@itsmertdemirr'),
                trailing: const Icon(Icons.open_in_new_rounded, size: 20),
                onTap: () => _openDeveloperLink(
                  Uri.parse('https://github.com/itsmertdemirr'),
                  fallbackValue: 'https://github.com/itsmertdemirr',
                  label: l10n.text('githubProfile'),
                ),
                onLongPress: () => _copyDeveloperValue(
                  'https://github.com/itsmertdemirr',
                  l10n.text('githubProfile'),
                ),
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                leading: const Icon(Icons.medical_information_outlined),
                title: Text(l10n.text('medicalDisclaimer')),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Future<void> _openDeveloperLink(
    Uri uri, {
    required String fallbackValue,
    required String label,
  }) async {
    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (opened) return;
    } catch (_) {
      // Fall back to copying the address below.
    }
    await _copyDeveloperValue(fallbackValue, label);
  }

  Future<void> _copyDeveloperValue(String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    _showMessage(
      context.l10n.format(
        'copiedToClipboard',
        <String, Object?>{'label': label},
      ),
    );
  }

  Future<void> _exportJsonBackup() async {
    await _exportFile(
      extension: 'json',
      content: controller.exportBackupJson,
      successKey: 'jsonExportCopied',
    );
  }

  Future<void> _exportCsvHistory() async {
    await _exportFile(
      extension: 'csv',
      content: controller.exportDoseHistoryCsv,
      successKey: 'csvExportCopied',
    );
  }

  Future<void> _exportFile({
    required String extension,
    required Future<String> Function() content,
    required String successKey,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final dialogTitle = context.l10n.text('dataExport');
    final successMessage = context.l10n.text(successKey);
    final failureMessage = context.l10n.text('exportFailed');
    try {
      final value = await content();
      final output = await FilePicker.saveFile(
        dialogTitle: dialogTitle,
        fileName: _exportFileName(extension),
        type: FileType.custom,
        allowedExtensions: <String>[extension],
        bytes: Uint8List.fromList(utf8.encode(value)),
      );
      if (!mounted || output == null) return;
      _showMessage(successMessage);
    } catch (_) {
      if (mounted) _showMessage(failureMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importJsonBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await FilePicker.pickFiles(
        dialogTitle: context.l10n.text('importBackupTitle'),
        type: FileType.custom,
        allowedExtensions: const <String>['json'],
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty || !mounted) return;

      final selected = result.files.single;
      if (selected.size > 10 * 1024 * 1024) {
        _showMessage(context.l10n.text('importFailed'));
        return;
      }
      final bytes = selected.bytes;
      if (bytes == null) {
        _showMessage(context.l10n.text('importFailed'));
        return;
      }
      final source = utf8.decode(bytes);
      if (!mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(context.l10n.text('importBackupTitle')),
          content: Text(context.l10n.text('importBackupBody')),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(context.l10n.text('cancel')),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.file_upload_outlined),
              label: Text(context.l10n.text('importBackupConfirm')),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;

      await controller.importBackupJson(source);
      if (!mounted) return;
      _showMessage(
        controller.lastOperationSucceeded
            ? context.l10n.text('importBackupSuccess')
            : controller.message ?? context.l10n.text('importFailed'),
      );
    } catch (_) {
      if (mounted) _showMessage(context.l10n.text('importFailed'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _exportFileName(String extension) {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    final stamp = '${now.year}-${two(now.month)}-${two(now.day)}_'
        '${two(now.hour)}-${two(now.minute)}';
    final suffix = extension == 'json' ? 'yedek' : 'doz-gecmisi';
    return 'dozunda-$suffix-$stamp.$extension';
  }

  Future<void> _showArchive() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.68,
        minChildSize: 0.42,
        maxChildSize: 0.94,
        builder: (context, scrollController) => Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      context.l10n.text('archivedMedications'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: controller.archivedMedications.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final medication = controller.archivedMedications[index];
                  return Card(
                    child: ListTile(
                      title: Text(medication.name),
                      subtitle: Text(
                        '${medication.dose} • ${medication.reminderLabel}',
                      ),
                      trailing: FilledButton.tonal(
                        onPressed: controller.isOperating
                            ? null
                            : () => controller.restoreMedication(medication),
                        child: Text(context.l10n.text('restore')),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAll() async {
    final input = TextEditingController();
    var value = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(context.l10n.text('deleteAllData')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(context.l10n.text('deleteAllBody')),
              const SizedBox(height: 16),
              TextField(
                controller: input,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: context.l10n.text('dataDeletePrompt'),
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
              onPressed: _matchesDeleteConfirmation(value)
                  ? () => Navigator.pop(dialogContext, true)
                  : null,
              child: Text(context.l10n.text('permanentDelete')),
            ),
          ],
        ),
      ),
    );
    input.dispose();
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await controller.clearAllHealthData();
      await personalization.clearPersonalization();
      if (!mounted) return;
      _showMessage(
        controller.lastOperationSucceeded
            ? context.l10n.text('allDataDeleted')
            : controller.message ?? context.l10n.text('operationFailed'),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _notificationTitle(NotificationHealth health) => switch (health) {
        NotificationHealth.ready => context.l10n.text('notificationReady'),
        NotificationHealth.permissionDenied =>
          context.l10n.text('notificationPermissionOff'),
        NotificationHealth.degraded =>
          context.l10n.text('notificationLimited'),
        NotificationHealth.unavailable =>
          context.l10n.text('notificationUnavailable'),
      };

  bool _matchesDeleteConfirmation(String value) {
    final normalized = value.trim().toUpperCase();
    if (context.l10n.locale.languageCode == 'en') return normalized == 'DELETE';
    return normalized == 'SİL' || normalized == 'SIL';
  }
}
