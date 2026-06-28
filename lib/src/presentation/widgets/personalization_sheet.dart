import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../personalization/app_personalization.dart';

Future<void> showPersonalizationSheet(
  BuildContext context,
  AppPersonalizationController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    builder: (_) => _PersonalizationSheet(controller: controller),
  );
}

class _PersonalizationSheet extends StatefulWidget {
  const _PersonalizationSheet({required this.controller});

  final AppPersonalizationController controller;

  @override
  State<_PersonalizationSheet> createState() => _PersonalizationSheetState();
}

class _PersonalizationSheetState extends State<_PersonalizationSheet> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.controller.displayName.trim().isEmpty ? 'Mert Demir' : widget.controller.displayName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final scheme = Theme.of(context).colorScheme;
        return Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: media.size.height * 0.92),
            child: Material(
              color: scheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Center(
                          child: Container(
                            width: 44,
                            height: 5,
                            decoration: BoxDecoration(
                              color: scheme.outlineVariant,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: <Widget>[
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: <Color>[
                                    controller.seedColor,
                                    scheme.tertiary,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.auto_awesome_rounded,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    context.l10n.text('personalizeExperience'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    context.l10n.text('personalizeSubtitle'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: scheme.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              tooltip: context.l10n.text('close'),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: context.l10n.text('displayName'),
                            hintText: context.l10n.text('nameHint'),
                            prefixIcon: Icon(Icons.person_rounded),
                          ),
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          maxLength: 32,
                          onChanged: controller.setDisplayName,
                        ),
                        const SizedBox(height: 12),
                        _SectionTitle(
                          icon: Icons.color_lens_rounded,
                          title: context.l10n.text('accentColor'),
                          subtitle: context.l10n.text('accentColorHelp'),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: appPaletteOptions.map((option) {
                            return _PaletteChoice(
                              option: option,
                              isSelected: controller.palette == option.palette,
                              onSelected: () => controller.setPalette(option.palette),
                            );
                          }).toList(growable: false),
                        ),
                        const SizedBox(height: 24),
                        _SectionTitle(
                          icon: Icons.brightness_6_rounded,
                          title: context.l10n.text('appearance'),
                          subtitle: context.l10n.text('appearanceHelp'),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<AppThemePreference>(
                            segments: AppThemePreference.values.map((theme) {
                              return ButtonSegment<AppThemePreference>(
                                value: theme,
                                icon: Icon(theme.icon, size: 18),
                                label: Text(context.l10n.themeLabel(theme.name)),
                              );
                            }).toList(growable: false),
                            selected: <AppThemePreference>{
                              controller.themePreference,
                            },
                            onSelectionChanged: (selection) {
                              controller.setThemePreference(selection.first);
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        _SectionTitle(
                          icon: Icons.view_agenda_rounded,
                          title: context.l10n.text('cardDensity'),
                          subtitle: context.l10n.text('cardDensityHelp'),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<MedicationCardDensity>(
                            segments: MedicationCardDensity.values.map((density) {
                              return ButtonSegment<MedicationCardDensity>(
                                value: density,
                                label: Text(context.l10n.densityLabel(density.name)),
                              );
                            }).toList(growable: false),
                            selected: <MedicationCardDensity>{
                              controller.cardDensity,
                            },
                            onSelectionChanged: (selection) {
                              controller.setCardDensity(selection.first);
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        _PreferenceSwitch(
                          icon: Icons.animation_rounded,
                          title: context.l10n.text('livelyAnimations'),
                          subtitle: context.l10n.text('livelyAnimationsHelp'),
                          value: controller.livelyMotion,
                          onChanged: controller.setLivelyMotion,
                        ),
                        const SizedBox(height: 22),
                        _PreferencePreview(
                          name: controller.displayName,
                          color: controller.seedColor,
                          density: controller.cardDensity,
                          livelyMotion: controller.livelyMotion,
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.check_rounded),
                            label: Text(context.l10n.text('ok')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 21, color: scheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaletteChoice extends StatelessWidget {
  const _PaletteChoice({
    required this.option,
    required this.isSelected,
    required this.onSelected,
  });

  final AppPaletteOption option;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: context.l10n.paletteLabel(option.palette.name),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: '${context.l10n.paletteLabel(option.palette.name)} ${context.l10n.text('accentColor')}',
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onSelected,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 104,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isSelected
                  ? Color.alphaBlend(
                      option.seedColor.withValues(alpha: 0.12),
                      scheme.surface,
                    )
                  : scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected ? option.seedColor : scheme.outlineVariant,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: option.seedColor,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: option.seedColor.withValues(alpha: 0.24),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: isSelected
                      ? const Icon(Icons.check_rounded, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.paletteLabel(option.palette.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PreferenceSwitch extends StatelessWidget {
  const _PreferenceSwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: SwitchListTile.adaptive(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        secondary: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: Icon(icon, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

class _PreferencePreview extends StatelessWidget {
  const _PreferencePreview({
    required this.name,
    required this.color,
    required this.density,
    required this.livelyMotion,
  });

  final String name;
  final Color color;
  final MedicationCardDensity density;
  final bool livelyMotion;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final displayName = name.isEmpty
        ? context.l10n.text('planTitle')
        : context.l10n.format(
            'namedPlanTitle',
            <String, Object?>{'name': name},
          );
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      padding: density.cardPadding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            Color.alphaBlend(color.withValues(alpha: 0.14), scheme.surface),
            scheme.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: <Widget>[
          AnimatedScale(
            duration: const Duration(milliseconds: 260),
            scale: livelyMotion ? 1 : 0.96,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Icon(Icons.medication_rounded, color: Colors.white),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${context.l10n.densityLabel(density.name)} • ${livelyMotion ? context.l10n.text('liveTransition') : context.l10n.text('calmTransition')}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
