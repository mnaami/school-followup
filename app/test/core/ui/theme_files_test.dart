import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/document_theme.dart';
import 'package:school_followup/core/ui/palette.dart';

/// The splash and the window behind Flutter live outside Dart: they must name
/// the same colors as the palette, or a theme flashes the wrong ground.
void main() {
  String hex(Color c) => cssColor(c);
  String res(String path) => File('android/app/src/main/res/$path').readAsStringSync();

  test('cssColor writes #RRGGBB', () {
    expect(cssColor(const Color(0xFF0F172A)), '#0F172A');
    expect(cssColor(const Color(0xFF00000F)), '#00000F');
  });

  test('the window behind Flutter is the page color of each theme', () {
    expect(res('values/page_color.xml'), contains(hex(AppPalette.day.page)));
    expect(res('values-night/page_color.xml'), contains(hex(AppPalette.night.page)));
    for (final dir in ['values', 'values-night', 'values-v31', 'values-night-v31']) {
      final styles = res('$dir/styles.xml');
      expect(styles, contains('<item name="android:windowBackground">@color/page_background</item>'), reason: dir);
      expect(styles, isNot(contains('?android:colorBackground')), reason: dir);
    }
  });

  test('the native splash: day teal, night deep teal, the same mark', () {
    expect(res('values-v31/styles.xml'), contains('>${hex(AppPalette.day.brand)}<'));
    expect(res('values-night-v31/styles.xml'), contains('>${hex(AppPalette.night.headerFrom)}<'));
    final yaml = File('flutter_native_splash.yaml').readAsStringSync();
    expect(yaml, contains('color_dark: "${hex(AppPalette.night.headerFrom)}"'));
    expect(File('android/app/src/main/res/drawable-night/launch_background.xml').existsSync(), isTrue);
  });

  test('the web splash is decided before Flutter, from the stored choice, and cannot throw', () {
    final html = File('web/index.html').readAsStringSync();
    expect(html, contains("flutter.app_theme"));
    expect(html, contains('prefers-color-scheme: dark'));
    expect(html, contains(hex(AppPalette.night.headerFrom)));
    expect(html, contains('--splash'));
    // Every storage and media read is inside a try.
    for (final read in ["localStorage.getItem('flutter.app_theme')", "matchMedia('(prefers-color-scheme: dark)')"]) {
      final at = html.indexOf(read);
      expect(html.lastIndexOf('try {', at), greaterThan(html.lastIndexOf('}', at - 1) - 400), reason: read);
      expect(html.substring(html.lastIndexOf('try {', at), at), isNot(contains('catch')), reason: read);
    }
  });
}
