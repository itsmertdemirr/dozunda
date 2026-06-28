# Validation

The portfolio package was checked for:

- valid YAML, JSON, XML, plist, and privacy-manifest syntax
- valid local Dart import/export/part paths
- balanced Dart delimiters
- complete localization keys used by the active UI
- removal of cloud, health-platform, wearable, and background-worker dependencies
- Android AGP 8.11.1 / Gradle 8.13 configuration
- BOM-free `android/settings.gradle`
- removal of the invalid Android 12 `postSplashScreenTheme` attribute
- SQLCipher PRAGMA calls using `rawQuery`

A Flutter SDK was not available in the packaging environment, so `flutter analyze`, `flutter test`, and APK compilation must run through the included GitHub Actions workflow or on a local Flutter installation.
