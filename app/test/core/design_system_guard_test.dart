import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The "inconsistent" anti-goal: feature screens take colors, radii and list
/// loading states from the design system, never from literals.
void main() {
  // `\b` so that `AppColors.` (a token) is not taken for `Colors.`.
  final hardCodedColor = RegExp(
    r'Color\(0x|Color\.from(ARGB|RGBO)\(|\bColors\.(?!transparent\b)',
  );
  final rawRadius = RegExp(r'BorderRadius\.circular\(\d|Radius\.circular\(\d');
  // Whole-file match: line breaks or `const` cannot hide a bare spinner.
  final bareListSpinner = RegExp(
    r'Center\(\s*child:\s*(const\s+)?CircularProgressIndicator',
  );

  Iterable<File> featureFiles() => Directory('lib/features')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));

  /// `path:line: code` of every match of [pattern] in the feature sources.
  List<String> offenders(RegExp pattern) {
    final hits = <String>[];
    for (final file in featureFiles()) {
      final text = file.readAsStringSync();
      for (final m in pattern.allMatches(text)) {
        final line = '\n'.allMatches(text.substring(0, m.start)).length + 1;
        final code = text
            .substring(m.start, m.end)
            .replaceAll(RegExp(r'\s+'), ' ');
        hits.add('${file.path}:$line: $code');
      }
    }
    return hits;
  }

  test('noHardCodedColorsInFeatures', () {
    expect(offenders(hardCodedColor), isEmpty);
  });

  test('noRawRadiiInFeatures', () {
    expect(offenders(rawRadius), isEmpty);
  });

  test('noBareSpinnerForLists', () {
    expect(offenders(bareListSpinner), isEmpty);
  });

  test('the guard sees a hard-coded color but not a token', () {
    expect(hardCodedColor.hasMatch('color: Colors.red'), isTrue);
    expect(hardCodedColor.hasMatch('Color(0xFF00FF00)'), isTrue);
    expect(hardCodedColor.hasMatch('Color.fromARGB(255, 1, 2, 3)'), isTrue);
    expect(hardCodedColor.hasMatch('Color.fromRGBO(1, 2, 3, 1)'), isTrue);
    expect(hardCodedColor.hasMatch('color: AppColors.primary'), isFalse);
    expect(hardCodedColor.hasMatch('color: Colors.transparent'), isFalse);
  });

  test('the guard sees a raw radius but not a token', () {
    expect(rawRadius.hasMatch('BorderRadius.circular(12)'), isTrue);
    expect(rawRadius.hasMatch('Radius.circular(8)'), isTrue);
    expect(rawRadius.hasMatch('Radius.circular(AppRadius.card)'), isFalse);
    expect(rawRadius.hasMatch('borderRadius: AppRadius.cardAll'), isFalse);
  });

  test('the guard sees a bare spinner however it is formatted', () {
    expect(
      bareListSpinner.hasMatch('Center(child: CircularProgressIndicator())'),
      isTrue,
    );
    expect(
      bareListSpinner.hasMatch(
        'Center(\n  child: const CircularProgressIndicator(),\n)',
      ),
      isTrue,
    );
    expect(
      bareListSpinner.hasMatch(
        'child: CircularProgressIndicator(strokeWidth: 2)',
      ),
      isFalse,
    );
  });
}
