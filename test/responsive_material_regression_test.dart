import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('medication sheet owns a Material surface', () {
    final source = File(
      'lib/src/presentation/widgets/add_medication_sheet.dart',
    ).readAsStringSync();

    expect(source, contains('child: Material('));
    expect(source, contains('clipBehavior: Clip.antiAlias'));
  });

  test('section titles and adherence ring remain responsive', () {
    final components = File(
      'lib/src/presentation/widgets/add_medication_components.dart',
    ).readAsStringSync();
    final progress = File(
      'lib/src/presentation/home/home_progress_components.dart',
    ).readAsStringSync();

    expect(components, contains('Flexible('));
    expect(components, contains('softWrap: true'));
    expect(progress, contains('FittedBox('));
    expect(progress, contains('fit: BoxFit.scaleDown'));
  });
}
