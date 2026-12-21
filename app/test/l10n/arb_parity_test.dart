import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/format_number.dart';
import 'package:school_followup/core/ui/format_percent.dart';
import 'package:school_followup/l10n/app_localizations.dart';

final _arabic = RegExp('[\u0600-\u06FF]');

Map<String, String> _texts(File arb) => {
  for (final MapEntry(:key, :value) in (jsonDecode(arb.readAsStringSync()) as Map<String, dynamic>).entries)
    if (!key.startsWith('@')) key: value as String,
};

Set<String> _placeholders(String s) => {for (final m in RegExp(r'\{(\w+)[},]').allMatches(s)) m[1]!};

void main() {
  final files = {
    for (final f in Directory('lib/l10n').listSync().whereType<File>())
      if (f.path.endsWith('.arb')) RegExp(r'app_(\w+)\.arb').firstMatch(f.path)![1]!: f,
  };
  final ar = _texts(files['ar']!);

  test('Arabic and English are the languages', () {
    expect(files.keys, unorderedEquals(['ar', 'en']));
    expect([for (final l in AppLocalizations.supportedLocales) l.languageCode], unorderedEquals(files.keys));
  });

  for (final MapEntry(key: code, value: file) in files.entries) {
    test('$code has the same keys and placeholders as ar', () {
      final texts = _texts(file);
      expect(texts.keys.toSet(), ar.keys.toSet());
      for (final key in ar.keys) {
        expect(_placeholders(texts[key]!), _placeholders(ar[key]!), reason: '$code $key');
        expect(texts[key]!.trim(), isNotEmpty, reason: '$code $key');
      }
    });
  }

  test('no Arabic is left in English', () {
    expect({for (final e in _texts(files['en']!).entries) if (_arabic.hasMatch(e.value)) e.key: e.value}, isEmpty);
  });

  test('interface text lives in the ARBs only', () {
    final offenders = <String>[
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && !f.path.startsWith('lib/l10n/'))
          for (final (i, line) in f.readAsLinesSync().indexed)
            if (_arabic.hasMatch(line.split('//').first)) '${f.path}:${i + 1}',
    ];
    expect(offenders, isEmpty);
  });

  test('English counts', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(l.homeClassStudents(0), 'No students');
    expect(l.homeClassStudents(1), '1 student');
    expect(l.homeClassStudents(2), '2 students');
    expect(l.adminStaleDays(1), 'No sessions for 1 day');
    expect(l.adminStaleDays(3), 'No sessions for 3 days');
    expect(l.adminPendingRow(1), '1 invitation not accepted yet');
    expect(l.classSessionPresent(1), '1 present');
    expect(formatHizbCount(1, l), '1 hizb');
    expect(formatHizbCount(2.5, l), '2.5 hizb');
    expect(formatPercent(0.425, l), '42.5%');
  });
}
