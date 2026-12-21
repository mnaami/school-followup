import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The "inconsistent" anti-goal: feature screens take colors, radii and list
/// loading states from the design system, never from literals.
void main() {
  // `\b` so that `AppColors.` (a token) is not taken for `Colors.`.
  final hardCodedColor = RegExp(r'Color\(0x|\bColors\.(?!transparent\b)');
  final rawRadius = RegExp(r'BorderRadius\.circular\(\d');
  final bareListSpinner = RegExp(r'Center\(child: CircularProgressIndicator');

  List<String> offenders(RegExp pattern) {
    final hits = <String>[];
    final files = Directory('lib/features')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (pattern.hasMatch(lines[i])) {
          hits.add('${file.path}:${i + 1}: ${lines[i].trim()}');
        }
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
    expect(hardCodedColor.hasMatch('color: AppColors.primary'), isFalse);
    expect(hardCodedColor.hasMatch('color: Colors.transparent'), isFalse);
  });
}
