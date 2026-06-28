import 'package:dozunda/src/presentation/personalization/app_personalization.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  test('personalization loads and persists without a platform plugin', () async {
    final preferences = MemoryPersonalizationPreferences(
      <String, Object?>{
        'display_name': 'Test Kullanıcısı',
        'palette': AppPalette.coral.name,
        'card_density': MedicationCardDensity.compact.name,
      },
    );
    final controller = AppPersonalizationController(
      preferences: preferences,
      migrateLegacyPreferences: false,
    );
    addTearDown(controller.dispose);

    await controller.load();

    expect(controller.hasLoaded, isTrue);
    expect(controller.displayName, 'Test Kullanıcısı');
    expect(controller.palette, AppPalette.coral);
    expect(controller.cardDensity, MedicationCardDensity.compact);

    await controller.setDisplayName('Mert Demir');
    await controller.setReduceMotion(true);

    expect(await preferences.getString('display_name'), 'Mert Demir');
    expect(await preferences.getBool('reduce_motion'), isTrue);
  });
}
