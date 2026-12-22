import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/outbox/outbox_store.dart';
import 'package:school_followup/core/ui/app_theme_mode.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/features/progress/presentation/hizb_map.dart';
import 'package:school_followup/features/recording/presentation/rating_chips.dart';

import 'package:sembast/sembast_memory.dart' show Database, databaseFactoryMemory;

import '../l10n/main_screens.dart';
import 'fake_backend.dart';
import 'palette_roles.dart';

/// The color a widget paints behind its child, or null.
Color? _groundOf(BuildContext context) {
  Color? fill(Decoration? d) => switch (d) {
    BoxDecoration(:final color) => color,
    ShapeDecoration(:final color) => color,
    _ => null,
  };
  final color = switch (context.widget) {
    Material(type: MaterialType.transparency) => null,
    Material(:final color, :final type) =>
      color ?? (type == MaterialType.canvas ? Theme.of(context).canvasColor : null),
    ColoredBox(:final color) => color,
    DecoratedBox(:final decoration) => fill(decoration),
    Ink(:final decoration) => fill(decoration),
    _ => null,
  };
  return color == null || color.a == 0 ? null : color;
}

/// The colors of a gradient a widget paints behind its child, or null.
List<Color>? _gradientOf(BuildContext context) => switch (context.widget) {
  DecoratedBox(decoration: BoxDecoration(color: null, :final Gradient gradient)) => gradient.colors,
  Container(decoration: BoxDecoration(color: null, :final Gradient gradient)) => gradient.colors,
  Ink(decoration: BoxDecoration(color: null, :final Gradient gradient)) => gradient.colors,
  _ => null,
};

/// The opaque colors seen behind [e]: one, or each color of a gradient under
/// it; empty when something translucent hides it.
List<Color> _seenBehind(Element e) {
  final layers = <Color>[];
  List<Color>? gradient;
  e.visitAncestorElements((a) {
    final g = _gradientOf(a);
    if (g != null && g.every((c) => c.a == 1)) {
      gradient = g;
      return false;
    }
    final c = _groundOf(a);
    if (c != null) layers.add(c);
    return c == null || c.a < 1;
  });
  final bottoms = gradient ?? (layers.isEmpty || layers.last.a < 1 ? null : [layers.removeLast()]);
  if (bottoms == null) return const [];
  return [for (final b in bottoms) layers.reversed.fold(b, (below, above) => Color.alphaBlend(above, below))];
}

/// Text below 4.5:1 and icons below 3:1 on what is seen behind them; at
/// night also anything painted in a day-only color. Returns the problems and
/// how many texts were checked.
(List<String>, int) _problems(bool night) {
  final dayGrounds = {
    for (final MapEntry(:key, :value) in rolesOf(AppPalette.day).entries)
      if (!rolesOf(AppPalette.night).containsValue(value)) value: key,
  };
  final wrong = <String>[];
  var checked = 0;
  for (final e in find.byType(RichText).evaluate()) {
    final paragraph = e.renderObject! as RenderParagraph;
    final grounds = _seenBehind(e);
    paragraph.text.visitChildren((span) {
      if (span is! TextSpan || (span.text ?? '').trim().isEmpty) return true;
      final style = span.style ?? paragraph.text.style;
      final color = style?.color;
      // A faded color marks a disabled control.
      if (color == null || color.a < 1 || grounds.isEmpty) return true;
      checked++;
      final icon = style?.fontFamily == 'MaterialIcons';
      final ground = grounds.reduce((a, b) => contrastRatio(color, a) <= contrastRatio(color, b) ? a : b);
      final ratio = contrastRatio(color, ground);
      if (ratio < (icon ? 3 : 4.5)) {
        wrong.add('${icon ? 'icon' : span.text} $color on $ground: ${ratio.toStringAsFixed(2)}');
      }
      // The day ink is also the night text on the accent, and only there.
      if (night && color == AppPalette.day.ink && grounds.any((g) => g.computeLuminance() < 0.2)) {
        wrong.add('${icon ? 'icon' : span.text} in the day ink');
      }
      return true;
    });
  }
  if (night) {
    for (final e in find.byWidgetPredicate((_) => true).evaluate()) {
      final role = dayGrounds[_groundOf(e)];
      if (role != null) wrong.add('${e.widget.runtimeType} painted in the day $role');
    }
  }
  return (wrong, checked);
}

/// A failed (refused) save in the outbox, so that the badge offers its sheet.
Future<Database> _refusedSave(WidgetTester tester) async {
  final db = await tester.runAsync(() async {
    final db = await databaseFactoryMemory.openDatabase('night-outbox-${DateTime.now().microsecondsSinceEpoch}');
    final now = DateTime.utc(2026, 12, 21, 8);
    await OutboxStore(Future.value(db)).put(
      OutboxItem(
        sessionId: 'sess-refused',
        institutionId: 'i1',
        userId: 'u1',
        status: OutboxStatus.failed,
        lastStatus: 422,
        attempts: 1,
        nextAttemptAt: now.add(const Duration(hours: 1)),
        updatedAt: now,
        revision: 1,
        body: {
          'classId': 'c1',
          'subjectId': FakeBackend.quranSubjectId,
          'date': '2026-12-21',
          'note': null,
          'students': <Object?>[],
        },
      ),
    );
    return db;
  });
  return db!;
}

/// Screens with their states and sheets: name, path, backend, keys to tap,
/// whether a refused save waits in the outbox, and what shows the state.
final _states = <(String, String, FakeBackend? Function(), List<String>, bool, List<Finder>)>[
  (
    'recording: rated, absent, late, excused',
    '/i/i1/classes/c1/record',
    recordingBackend,
    [
      'rate-new-s1-L1',
      'attendance-s2',
      'attendance-s3',
      'attendance-s3',
      'attendance-s4',
      'attendance-s4',
      'attendance-s4',
    ],
    false,
    [
      find.text('Absent'),
      find.text('Late'),
      find.text('Excused'),
      find.byWidgetPredicate((w) => w is RatingChip && w.selected),
    ],
  ),
  for (final level in ['L2', 'L3', 'L4', 'L5'])
    (
      'recording: rating $level chosen',
      '/i/i1/classes/c1/record',
      recordingBackend,
      ['rate-new-s1-$level'],
      false,
      [find.byWidgetPredicate((w) => w is RatingChip && w.selected)],
    ),
  (
    'recording: range picker',
    '/i/i1/classes/c1/record',
    recordingBackend,
    ['newRange-s1'],
    false,
    [find.byKey(const Key('range-confirm'))],
  ),
  (
    'recording: notes',
    '/i/i1/classes/c1/record',
    recordingBackend,
    ['note-s1'],
    false,
    [find.byKey(const Key('teacherNote'))],
  ),
  (
    'recording: outbox sheet',
    '/i/i1/classes/c1/record',
    recordingBackend,
    ['outboxBadge'],
    true,
    [find.byKey(const Key('outboxItem-sess-refused'))],
  ),
  (
    'class: baseline sheet',
    '/i/i1/classes/c1',
    () => staffScreensBackend(['ADMIN']),
    ['studentMenu-s1', 'baseline-s1'],
    false,
    [find.byKey(const Key('baselineSave'))],
  ),
  (
    'class: move class sheet',
    '/i/i1/classes/c1',
    () => staffScreensBackend(['ADMIN']),
    ['studentMenu-s1', 'move-s1'],
    false,
    [find.byKey(const Key('moveClass-c2'))],
  ),
  (
    'parents: add parent sheet',
    '/i/i1/students/s1/parents',
    () => staffScreensBackend(['ADMIN']),
    ['addParent'],
    false,
    [find.byKey(const Key('parentEmail'))],
  ),
  (
    'more: sign-out with unsent sessions',
    '/more',
    () => staffScreensBackend(['ADMIN']),
    ['moreLogout'],
    true,
    [find.byKey(const Key('logoutStay'))],
  ),
  (
    'members: cancel invitation dialog',
    '/i/i1/members',
    () => staffScreensBackend(['ADMIN']),
    ['revoke-inv1'],
    false,
    [find.byKey(const Key('revokeYes'))],
  ),
  (
    'classes: teachers dialog',
    '/i/i1/classes',
    () => staffScreensBackend(['ADMIN']),
    ['classMenu-c1', 'teachers-c1'],
    false,
    [find.byKey(const Key('teachersSave'))],
  ),
  (
    'parents: remove dialog',
    '/i/i1/students/s1/parents',
    () => staffScreensBackend(['ADMIN']),
    ['removeParent-u7'],
    false,
    [find.byKey(const Key('parentRemoveYes'))],
  ),
];

void main() {
  setUpAll(loadUiFont);

  for (final (i, (path, backend, _)) in mainScreens.indexed) {
    testWidgets('$i $path reads by day and follows a change to night at once', (tester) async {
      final harness = await openScreen(tester, path, backend);
      final (dayWrong, dayChecked) = _problems(false);
      expect(dayChecked, greaterThan(2));
      expect(dayWrong, isEmpty, reason: 'day');

      await harness.container.read(appThemeModeProvider.notifier).choose(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final (wrong, checked) = _problems(true);
      expect(checked, greaterThan(2));
      expect(wrong, isEmpty);
    });
  }

  for (final (name, path, backend, taps, outbox, shown) in _states) {
    testWidgets('$name reads by day and at night', (tester) async {
      final db = outbox ? await _refusedSave(tester) : null;
      final harness = await openScreen(tester, path, backend, taps: taps, db: db == null ? null : Future.value(db));
      expect(tester.takeException(), isNull);
      for (final f in shown) {
        expect(f, findsWidgets, reason: name);
      }
      final (dayWrong, dayChecked) = _problems(false);
      expect(dayChecked, greaterThan(2));
      expect(dayWrong, isEmpty, reason: 'day');

      await harness.container.read(appThemeModeProvider.notifier).choose(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final f in shown) {
        expect(f, findsWidgets, reason: '$name at night');
      }
      final (wrong, checked) = _problems(true);
      expect(checked, greaterThan(2));
      expect(wrong, isEmpty);
    });
  }

  test('a hizb number reads on every fill, and partial is not full', () {
    const p = AppPalette.night;
    for (var eighth = 0; eighth <= 8; eighth++) {
      final seen = Color.alphaBlend(hizbFill(p, eighth / 8), p.page);
      expect(contrastRatio(p.onFill(seen), seen), greaterThanOrEqualTo(4.5), reason: '$eighth/8');
    }
    final almost = Color.alphaBlend(hizbFill(p, 0.99), p.page);
    expect(contrastRatio(almost, p.accent), greaterThan(2));
  });

  test('day: partial is not full', () {
    const p = AppPalette.day;
    final full = Color.alphaBlend(hizbFill(p, 1), p.card);
    for (final fraction in [7 / 8, 0.99]) {
      final partial = Color.alphaBlend(hizbFill(p, fraction), p.card);
      expect(contrastRatio(partial, full), greaterThanOrEqualTo(2), reason: '$fraction against full');
    }
  });

  for (final (theme, p) in [('night', AppPalette.night), ('day', AppPalette.day)]) {
    test('$theme: a hizb number reads on every fill of the card', () {
      for (var eighth = 0; eighth <= 8; eighth++) {
        final seen = Color.alphaBlend(hizbFill(p, eighth / 8), p.card);
        expect(contrastRatio(p.onFill(seen), seen), greaterThanOrEqualTo(4.5), reason: '$eighth/8');
      }
    });

    test('$theme: a slightly memorized hizb is told apart from an empty one', () {
      final none = Color.alphaBlend(hizbFill(p, 0), p.card);
      for (var eighth = 1; eighth < 8; eighth++) {
        final partial = Color.alphaBlend(hizbFill(p, eighth / 8), p.card);
        expect(contrastRatio(partial, none), greaterThanOrEqualTo(1.5), reason: '$eighth/8 against none');
      }
    });
  }
}
