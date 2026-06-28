import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings use the file_picker 11 static API', () {
    final source = File(
      'lib/src/presentation/home/home_settings_tab.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('FilePicker.platform')));
    expect(source, contains('FilePicker.saveFile('));
    expect(source, contains('FilePicker.pickFiles('));
  });
}
