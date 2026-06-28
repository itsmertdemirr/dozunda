import 'package:dozunda/src/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Turkish and English core labels exist', () {
    const tr = AppLocalizations(Locale('tr'));
    const en = AppLocalizations(Locale('en'));
    expect(tr.text('today'), 'Bugün');
    expect(en.text('today'), 'Today');
    expect(tr.text('calendar'), 'Takvim');
    expect(en.text('settings'), 'Settings');
    expect(tr.text('appAndDeveloper'), 'Uygulama ve geliştirici');
    expect(en.text('importJsonBackup'), 'Import from backup');
  });

  test('unknown keys fall back to key name', () {
    const l10n = AppLocalizations(Locale('en'));
    expect(l10n.text('missing.key'), 'missing.key');
  });
}
