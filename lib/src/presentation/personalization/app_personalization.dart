import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences/util/legacy_to_async_migration_util.dart';

import '../../core/app_logger.dart';

enum AppPalette { care, coral, amber, indigo, sage }
enum MedicationCardDensity { relaxed, balanced, compact }
enum AppThemePreference { system, light, dark }
enum AppLanguage { turkish, english }

class AppPaletteOption {
  const AppPaletteOption({
    required this.palette,
    required this.label,
    required this.seedColor,
    required this.softColor,
  });

  final AppPalette palette;
  final String label;
  final Color seedColor;
  final Color softColor;
}

const appPaletteOptions = <AppPaletteOption>[
  AppPaletteOption(
    palette: AppPalette.care,
    label: 'Okyanus',
    seedColor: Color(0xFF087E8B),
    softColor: Color(0xFFE3F4F5),
  ),
  AppPaletteOption(
    palette: AppPalette.coral,
    label: 'Mercan',
    seedColor: Color(0xFFD94B73),
    softColor: Color(0xFFFFE8EF),
  ),
  AppPaletteOption(
    palette: AppPalette.amber,
    label: 'Güneş',
    seedColor: Color(0xFFB86B14),
    softColor: Color(0xFFFFF1DE),
  ),
  AppPaletteOption(
    palette: AppPalette.indigo,
    label: 'İndigo',
    seedColor: Color(0xFF4D5FC7),
    softColor: Color(0xFFE9ECFF),
  ),
  AppPaletteOption(
    palette: AppPalette.sage,
    label: 'Adaçayı',
    seedColor: Color(0xFF2E7D5B),
    softColor: Color(0xFFE5F3EB),
  ),
];

extension AppPaletteX on AppPalette {
  AppPaletteOption get option =>
      appPaletteOptions.firstWhere((option) => option.palette == this);
}

extension MedicationCardDensityX on MedicationCardDensity {
  String get label => switch (this) {
        MedicationCardDensity.relaxed => 'Rahat',
        MedicationCardDensity.balanced => 'Dengeli',
        MedicationCardDensity.compact => 'Sıkı',
      };

  EdgeInsets get cardPadding => switch (this) {
        MedicationCardDensity.relaxed => const EdgeInsets.all(20),
        MedicationCardDensity.balanced => const EdgeInsets.all(16),
        MedicationCardDensity.compact => const EdgeInsets.all(13),
      };

  double get cardSpacing => switch (this) {
        MedicationCardDensity.relaxed => 16,
        MedicationCardDensity.balanced => 12,
        MedicationCardDensity.compact => 9,
      };
}

extension AppThemePreferenceX on AppThemePreference {
  String get label => switch (this) {
        AppThemePreference.system => 'Sistem',
        AppThemePreference.light => 'Açık',
        AppThemePreference.dark => 'Koyu',
      };

  IconData get icon => switch (this) {
        AppThemePreference.system => Icons.brightness_auto_rounded,
        AppThemePreference.light => Icons.light_mode_rounded,
        AppThemePreference.dark => Icons.dark_mode_rounded,
      };

  ThemeMode get themeMode => switch (this) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };
}

extension AppLanguageX on AppLanguage {
  Locale get locale => switch (this) {
        AppLanguage.turkish => const Locale('tr'),
        AppLanguage.english => const Locale('en'),
      };

  String get nativeLabel => switch (this) {
        AppLanguage.turkish => 'Türkçe',
        AppLanguage.english => 'English',
      };
}

abstract interface class PersonalizationPreferences {
  Future<String?> getString(String key);

  Future<bool?> getBool(String key);

  Future<void> setString(String key, String value);

  Future<void> setBool(String key, bool value);

  Future<void> clear({Set<String>? allowList});
}

final class SharedPreferencesPersonalizationPreferences
    implements PersonalizationPreferences {
  SharedPreferencesAsync? _instance;

  SharedPreferencesAsync get _preferences =>
      _instance ??= SharedPreferencesAsync();

  @override
  Future<String?> getString(String key) => _preferences.getString(key);

  @override
  Future<bool?> getBool(String key) => _preferences.getBool(key);

  @override
  Future<void> setString(String key, String value) =>
      _preferences.setString(key, value);

  @override
  Future<void> setBool(String key, bool value) =>
      _preferences.setBool(key, value);

  @override
  Future<void> clear({Set<String>? allowList}) =>
      _preferences.clear(allowList: allowList);
}

class AppPersonalizationController extends ChangeNotifier {
  AppPersonalizationController({
    PersonalizationPreferences? preferences,
    bool migrateLegacyPreferences = true,
  })  : _preferences =
            preferences ?? SharedPreferencesPersonalizationPreferences(),
        _migrateLegacyPreferencesEnabled = migrateLegacyPreferences;

  static const _displayNameKey = 'display_name';
  static const _paletteKey = 'palette';
  static const _densityKey = 'card_density';
  static const _livelyMotionKey = 'lively_motion';
  static const _themeKey = 'theme_preference';
  static const _appLockKey = 'app_lock_enabled';
  static const _languageKey = 'app_language';
  static const _highContrastKey = 'high_contrast';
  static const _reduceMotionKey = 'reduce_motion';
  static const _migrationKey = 'dozunda_preferences_async_migration_v1';

  final PersonalizationPreferences _preferences;
  final bool _migrateLegacyPreferencesEnabled;

  var _displayName = 'Mert Demir';
  var _palette = AppPalette.care;
  var _cardDensity = MedicationCardDensity.balanced;
  var _livelyMotion = true;
  var _themePreference = AppThemePreference.system;
  var _appLockEnabled = false;
  var _language = AppLanguage.turkish;
  var _highContrast = false;
  var _reduceMotion = false;
  var _hasLoaded = false;

  String get displayName => _displayName;
  AppPalette get palette => _palette;
  MedicationCardDensity get cardDensity => _cardDensity;
  bool get livelyMotion => _livelyMotion && !_reduceMotion;
  AppThemePreference get themePreference => _themePreference;
  ThemeMode get themeMode => _themePreference.themeMode;
  bool get appLockEnabled => _appLockEnabled;
  AppLanguage get language => _language;
  Locale get locale => _language.locale;
  bool get highContrast => _highContrast;
  bool get reduceMotion => _reduceMotion;
  bool get hasLoaded => _hasLoaded;
  Color get seedColor => _palette.option.seedColor;
  Color get softColor => _palette.option.softColor;

  Future<void> load() async {
    try {
      if (_migrateLegacyPreferencesEnabled) {
        await _migrateLegacyPreferences();
      }
      _displayName = await _preferences.getString(_displayNameKey) ?? 'Mert Demir';
      _palette = _enumByName(
        AppPalette.values,
        await _preferences.getString(_paletteKey),
        AppPalette.care,
      );
      _cardDensity = _enumByName(
        MedicationCardDensity.values,
        await _preferences.getString(_densityKey),
        MedicationCardDensity.balanced,
      );
      _livelyMotion = await _preferences.getBool(_livelyMotionKey) ?? true;
      _themePreference = _enumByName(
        AppThemePreference.values,
        await _preferences.getString(_themeKey),
        AppThemePreference.system,
      );
      _appLockEnabled = await _preferences.getBool(_appLockKey) ?? false;
      _language = _enumByName(
        AppLanguage.values,
        await _preferences.getString(_languageKey),
        AppLanguage.turkish,
      );
      _highContrast = await _preferences.getBool(_highContrastKey) ?? false;
      _reduceMotion = await _preferences.getBool(_reduceMotionKey) ?? false;
    } catch (error, stackTrace) {
      AppLogger.warning(
        'Kişiselleştirme ayarları yüklenemedi',
        error,
        stackTrace,
      );
    } finally {
      _hasLoaded = true;
      notifyListeners();
    }
  }

  Future<void> setDisplayName(String value) =>
      _saveString(_displayNameKey, value.trim(), (next) => _displayName = next);

  Future<void> setPalette(AppPalette value) =>
      _saveString(_paletteKey, value.name, (_) => _palette = value);

  Future<void> setCardDensity(MedicationCardDensity value) =>
      _saveString(_densityKey, value.name, (_) => _cardDensity = value);

  Future<void> setLivelyMotion(bool value) =>
      _saveBool(_livelyMotionKey, value, (next) => _livelyMotion = next);

  Future<void> setThemePreference(AppThemePreference value) =>
      _saveString(_themeKey, value.name, (_) => _themePreference = value);

  Future<void> setAppLockEnabled(bool value) =>
      _saveBool(_appLockKey, value, (next) => _appLockEnabled = next);

  Future<void> setLanguage(AppLanguage value) =>
      _saveString(_languageKey, value.name, (_) => _language = value);

  Future<void> setHighContrast(bool value) =>
      _saveBool(_highContrastKey, value, (next) => _highContrast = next);

  Future<void> setReduceMotion(bool value) =>
      _saveBool(_reduceMotionKey, value, (next) => _reduceMotion = next);

  Future<void> clearPersonalization() async {
    const keys = <String>{
      _displayNameKey,
      _paletteKey,
      _densityKey,
      _livelyMotionKey,
      _themeKey,
      _appLockKey,
      _languageKey,
      _highContrastKey,
      _reduceMotionKey,
    };
    await _preferences.clear(allowList: keys);
    _displayName = 'Mert Demir';
    _palette = AppPalette.care;
    _cardDensity = MedicationCardDensity.balanced;
    _livelyMotion = true;
    _themePreference = AppThemePreference.system;
    _appLockEnabled = false;
    _language = AppLanguage.turkish;
    _highContrast = false;
    _reduceMotion = false;
    notifyListeners();
  }

  Future<void> _migrateLegacyPreferences() async {
    final legacy = await SharedPreferences.getInstance();
    await migrateLegacySharedPreferencesToSharedPreferencesAsyncIfNecessary(
      legacySharedPreferencesInstance: legacy,
      sharedPreferencesAsyncOptions: const SharedPreferencesOptions(),
      migrationCompletedKey: _migrationKey,
    );
  }

  Future<void> _saveString(
    String key,
    String value,
    ValueChanged<String> update,
  ) async {
    try {
      await _preferences.setString(key, value);
      update(value);
      notifyListeners();
    } catch (error, stackTrace) {
      AppLogger.warning('Ayar kaydedilemedi: $key', error, stackTrace);
      rethrow;
    }
  }

  Future<void> _saveBool(
    String key,
    bool value,
    ValueChanged<bool> update,
  ) async {
    try {
      await _preferences.setBool(key, value);
      update(value);
      notifyListeners();
    } catch (error, stackTrace) {
      AppLogger.warning('Ayar kaydedilemedi: $key', error, stackTrace);
      rethrow;
    }
  }

  T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
    if (name == null) return fallback;
    return values.firstWhere(
      (value) => value.name == name,
      orElse: () => fallback,
    );
  }
}
