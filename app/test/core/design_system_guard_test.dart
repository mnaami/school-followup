import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The "inconsistent" anti-goal: feature screens take colors, radii, sizes
/// and list loading states from the design system, never from literals.
void main() {
  // The old constants had one theme; a color is now a role of `AppPalette`.
  final hardCodedColor = RegExp(
    r'\bApp' // split, so that a search for the old name finds nothing
    r'Colors\.|\bColor\(0x|Color\.from(ARGB|RGBO)\(|\bColors\.(?!transparent\b)',
  );
  final rawRadius = RegExp(r'BorderRadius\.circular\(\d|Radius\.circular\(\d');
  // Whole-file match: line breaks or `const` cannot hide a bare spinner.
  final bareListSpinner = RegExp(
    r'Center\(\s*child:\s*(const\s+)?CircularProgressIndicator',
  );

  // A non-zero number given as a size or a padding: `size: 18`,
  // `SizedBox(width: 4)`, `height: 12.5`. 0 is allowed.
  final sizeLiteral = RegExp(r'\b(?:size|width|height):\s*(?!0(?:\.0+)?(?![\d.]))\d');
  // A non-zero number given as a Wrap/Row gap: `spacing: 6`, `runSpacing: 6`.
  final spacingLiteral = RegExp(r'\b(?:spacing|runSpacing):\s*(?!0(?:\.0+)?(?![\d.]))\d');
  // A non-zero number placing a child: `top: 2`, `end: 4.5` (Positioned,
  // PositionedDirectional). Paddings are caught by the EdgeInsets rule.
  final positionLiteral = RegExp(r'\b(?:top|bottom|left|right|start|end):\s*(?!0(?:\.0+)?(?![\d.]))\d');
  final edgeInsetsCall = RegExp(r'EdgeInsets(?:Directional)?\.\w+\(');
  final nonZeroNumber = RegExp(r'(?<![\w.$])(?!0(?:\.0+)?(?![\w.]))\d+(?:\.\d+)?(?![\w.])');

  /// The argument list of the call whose `(` ends at [open], up to its `)`.
  String argsOf(String text, int open) {
    var depth = 1;
    var i = open;
    while (i < text.length && depth > 0) {
      final c = text[i++];
      if (c == '(') depth++;
      if (c == ')') depth--;
    }
    return text.substring(open, depth == 0 ? i - 1 : i);
  }

  /// Whether the `EdgeInsets.…(` call at [m] has a non-zero numeric literal.
  bool edgeInsetsHasLiteral(String text, Match m) => nonZeroNumber.hasMatch(argsOf(text, m.end));

  /// Whether [m] lies inside the arguments of an `EdgeInsets.…(` call.
  bool isInEdgeInsets(String text, Match m) => edgeInsetsCall.allMatches(text).any((call) {
    final args = argsOf(text, call.end);
    return m.start >= call.end && m.start < call.end + args.length;
  });

  Iterable<File> featureFiles() => Directory('lib/features')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));

  /// All of the app but the palette itself, the one home of color values.
  Iterable<File> allButPalette() => Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && f.path != 'lib/core/ui/palette.dart');

  /// `path:line: code` of every match of [pattern] in the feature sources
  /// (that [keep] accepts, when given).
  List<String> offenders(
    RegExp pattern, {
    bool Function(String text, Match m)? keep,
    Iterable<File>? files,
  }) {
    final hits = <String>[];
    for (final file in files ?? featureFiles()) {
      final text = file.readAsStringSync();
      for (final m in pattern.allMatches(text)) {
        if (keep != null && !keep(text, m)) continue;
        final line = '\n'.allMatches(text.substring(0, m.start)).length + 1;
        final code = text
            .substring(m.start, m.end)
            .replaceAll(RegExp(r'\s+'), ' ');
        hits.add('${file.path}:$line: $code');
      }
    }
    return hits;
  }

  test('noHardCodedColorsOutsideThePalette', () {
    expect(File('lib/core/ui/palette.dart').existsSync(), isTrue);
    expect(offenders(hardCodedColor, files: allButPalette()), isEmpty);
  });

  test('noWidgetPicksAThemeByName', () {
    // Only the palette defines the two palettes and only `app.dart` builds the
    // two themes from them; everything else reads `context.colors`.
    final byName = RegExp(r'\bAppPalette\.(day|night)\b');
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && f.path != 'lib/core/ui/palette.dart' && f.path != 'lib/app.dart');
    expect(offenders(byName, files: files), isEmpty);
  });

  test('noRawRadiiInFeatures', () {
    expect(offenders(rawRadius), isEmpty);
  });

  test('noRawSizesInFeatures', () {
    expect(offenders(sizeLiteral), isEmpty);
  });

  test('noRawSpacingInFeatures', () {
    expect(offenders(spacingLiteral), isEmpty);
  });

  test('noRawPositionsInFeatures', () {
    expect(offenders(positionLiteral, keep: (text, m) => !isInEdgeInsets(text, m)), isEmpty);
  });

  test('noRawPaddingInFeatures', () {
    expect(offenders(edgeInsetsCall, keep: edgeInsetsHasLiteral), isEmpty);
  });

  test('noBareSpinnerForLists', () {
    expect(offenders(bareListSpinner), isEmpty);
  });

  test('the guard sees a hard-coded color but not a token', () {
    expect(hardCodedColor.hasMatch('color: Colors.red'), isTrue);
    expect(hardCodedColor.hasMatch('Color(0xFF00FF00)'), isTrue);
    expect(hardCodedColor.hasMatch('Color.fromARGB(255, 1, 2, 3)'), isTrue);
    expect(hardCodedColor.hasMatch('Color.fromRGBO(1, 2, 3, 1)'), isTrue);
    expect(hardCodedColor.hasMatch('color: App' 'Colors.primary'), isTrue);
    expect(hardCodedColor.hasMatch('color: context.colors.accent'), isFalse);
    expect(hardCodedColor.hasMatch('color: AppPalette.day.accent'), isFalse);
    expect(hardCodedColor.hasMatch('color: Colors.transparent'), isFalse);
  });

  test('the palette guard sees either palette by name', () {
    final byName = RegExp(r'\bAppPalette\.(day|night)\b');
    expect(byName.hasMatch('buildTheme(AppPalette.day, b)'), isTrue);
    expect(byName.hasMatch('AppPalette.night.page'), isTrue);
    expect(byName.hasMatch('context.colors.page'), isFalse);
    expect(byName.hasMatch('AppPalette.dayX'), isFalse);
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

  test('the guard sees a raw size but not a token or 0', () {
    expect(sizeLiteral.hasMatch('Icon(Icons.check, size: 18)'), isTrue);
    expect(sizeLiteral.hasMatch('const SizedBox(width: 4)'), isTrue);
    expect(sizeLiteral.hasMatch('SizedBox(\n  height:\n    12.5,\n)'), isTrue);
    expect(sizeLiteral.hasMatch('BorderSide(color: c, width: 2)'), isTrue);
    expect(sizeLiteral.hasMatch('const SizedBox(width: AppSpace.xs)'), isFalse);
    expect(sizeLiteral.hasMatch('size: AppSize.iconSm'), isFalse);
    expect(sizeLiteral.hasMatch('SizedBox(height: 0)'), isFalse);
    expect(sizeLiteral.hasMatch('width: 0.0'), isFalse);
    expect(sizeLiteral.hasMatch('strokeWidth: 2'), isFalse, reason: 'not a size');
  });

  test('the guard sees a raw position but not a token or 0', () {
    bool flagged(String code) =>
        positionLiteral.allMatches(code).any((m) => !isInEdgeInsets(code, m));
    expect(flagged('PositionedDirectional(top: 2, end: 2, child: x)'), isTrue);
    expect(flagged('Positioned(\n  left:\n    4.5,\n)'), isTrue);
    expect(flagged('Positioned(bottom: 12, child: x)'), isTrue);
    expect(flagged('PositionedDirectional(top: _border, end: AppSpace.xs)'), isFalse);
    expect(flagged('Positioned(top: 0, left: 0.0)'), isFalse);
    expect(flagged('EdgeInsetsDirectional.only(start: 2)'), isFalse, reason: 'a padding, the other rule');
    expect(flagged('mainAxisAlignment: MainAxisAlignment.end'), isFalse);
  });

  bool paddingFlagged(String code) => edgeInsetsCall.allMatches(code).any((m) => edgeInsetsHasLiteral(code, m));

  test('the guard sees a raw padding but not a token or 0', () {
    expect(paddingFlagged('EdgeInsets.all(8)'), isTrue);
    expect(paddingFlagged('EdgeInsets.symmetric(horizontal: 14)'), isTrue);
    expect(paddingFlagged('EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, 96)'), isTrue);
    expect(paddingFlagged('EdgeInsetsDirectional.only(\n  start: 2.5,\n)'), isTrue);
    expect(paddingFlagged('EdgeInsets.only(top: AppSpace.xs)'), isFalse);
    expect(paddingFlagged('EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSize.fabClearance)'), isFalse);
    expect(paddingFlagged('EdgeInsets.all(AppSpace.x2)'), isFalse, reason: 'a digit inside a name');
    expect(paddingFlagged('EdgeInsets.symmetric(vertical: 0)'), isFalse);
  });

  test('the guard sees a raw spacing but not a token or 0', () {
    expect(spacingLiteral.hasMatch('Wrap(spacing: 6, children: [])'), isTrue);
    expect(spacingLiteral.hasMatch('runSpacing: 6'), isTrue);
    expect(spacingLiteral.hasMatch('Row(\n  spacing:\n    2.5,\n)'), isTrue);
    expect(spacingLiteral.hasMatch('spacing: AppSpace.sm'), isFalse);
    expect(spacingLiteral.hasMatch('runSpacing: AppSpace.xs'), isFalse);
    expect(spacingLiteral.hasMatch('spacing: 0'), isFalse);
    expect(spacingLiteral.hasMatch('crossAxisSpacing: AppSpace.sm'), isFalse);
  });
}
