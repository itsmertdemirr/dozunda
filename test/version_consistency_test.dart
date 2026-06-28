import 'dart:io';

import 'package:dozunda/src/core/app_metadata.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pubspec version matches runtime app metadata', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec);

    expect(match, isNotNull);
    expect(match!.group(1), AppMetadata.version);
    expect(int.parse(match.group(2)!), AppMetadata.buildNumber);
  });
}
