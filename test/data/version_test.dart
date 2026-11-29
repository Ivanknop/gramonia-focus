import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gramonia_focus/data/version.dart';

void main() {
  test('la versión de la portada es la de pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*([^+\s]+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(appVersion, version);
  });
}
