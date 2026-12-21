import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/theme.dart';
import 'package:school_followup/core/ui/tokens.dart' show AppPalette;

/// Without the bundled font a label waits for a font downloaded by the browser,
/// and its Arabic shows as boxes until then. Component styles replace the
/// inherited style instead of merging with it, so each one must name the font.
void main() {
  for (final (name, palette, brightness) in [
    ('day', AppPalette.day, Brightness.light),
    ('night', AppPalette.night, Brightness.dark),
  ]) {
    test('every text style of the $name theme names the UI font', () {
      final styles = _stylesOf(buildTheme(palette, brightness));

      // The walk reaches the component themes, not only the text theme.
      for (final part in ['textTheme', 'appBarTheme', 'filledButtonTheme', 'chipTheme', 'navigationBarTheme']) {
        expect(styles.keys.where((k) => k.startsWith(part)), isNotEmpty, reason: part);
      }
      expect({
        for (final MapEntry(:key, :value) in styles.entries)
          if (value.fontFamily != uiFontFamily) key: value.fontFamily,
      }, isEmpty);
    });
  }

  testWidgets('Material widgets draw their text in the UI font', (tester) async {
    await _pump(
      tester,
      Scaffold(
        appBar: AppBar(title: const Text('title')),
        floatingActionButton: FloatingActionButton.extended(onPressed: () {}, label: const Text('fab')),
        bottomNavigationBar: NavigationBar(
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'nav a'),
            NavigationDestination(icon: Icon(Icons.list), label: 'nav b'),
          ],
        ),
        body: ListView(
          children: [
            FilledButton(onPressed: () {}, child: const Text('filled')),
            const FilledButton(onPressed: null, child: Text('disabled')),
            FilledButton.tonal(onPressed: () {}, child: const Text('tonal')),
            ElevatedButton(onPressed: () {}, child: const Text('elevated')),
            OutlinedButton(onPressed: () {}, child: const Text('outlined')),
            TextButton(onPressed: () {}, child: const Text('text')),
            const Chip(label: Text('chip')),
            ChoiceChip(label: const Text('choice'), selected: true, onSelected: (_) {}),
            SegmentedButton(
              segments: const [ButtonSegment(value: 1, label: Text('segment'))],
              selected: const {1},
              onSelectionChanged: (_) {},
            ),
            const TextField(
              decoration: InputDecoration(labelText: 'label', helperText: 'helper'),
            ),
            const TextField(
              decoration: InputDecoration(hintText: 'hint', errorText: 'error'),
            ),
            DropdownButtonFormField(
              initialValue: 1,
              items: const [DropdownMenuItem(value: 1, child: Text('dropdown'))],
              onChanged: (_) {},
            ),
            const ListTile(title: Text('tile'), subtitle: Text('subtitle'), trailing: Text('trailing')),
          ],
        ),
      ),
    );
    _expectUiFont(tester, [
      'title', 'fab', 'nav a', 'nav b', 'filled', 'disabled', 'tonal', 'elevated', 'outlined', 'text', //
      'chip', 'choice', 'segment', 'label', 'helper', 'hint', 'error', 'dropdown', 'tile', 'subtitle', 'trailing',
    ]);
  });

  final overlays = <String, (void Function(BuildContext), List<String>)>{
    'dialog': (
      (c) => showDialog<void>(
        context: c,
        builder: (_) => AlertDialog(
          title: const Text('heading'),
          content: const Text('content'),
          actions: [TextButton(onPressed: () {}, child: const Text('action'))],
        ),
      ),
      ['heading', 'content', 'action'],
    ),
    'snack bar': (
      (c) => ScaffoldMessenger.of(c).showSnackBar(
        SnackBar(
          content: const Text('snack'),
          action: SnackBarAction(label: 'undo', onPressed: () {}),
        ),
      ),
      ['snack', 'undo'],
    ),
    'bottom sheet': (
      (c) => showModalBottomSheet<void>(context: c, builder: (_) => const Text('sheet')),
      ['sheet'],
    ),
    'menu': (
      (c) => showMenu<int>(
        context: c,
        position: RelativeRect.fill,
        items: const [PopupMenuItem(value: 1, child: Text('item'))],
      ),
      ['item'],
    ),
    'date picker': (
      (c) => showDatePicker(context: c, firstDate: DateTime(2026), lastDate: DateTime(2027)),
      const [],
    ),
    'time picker': (
      (c) => showTimePicker(context: c, initialTime: const TimeOfDay(hour: 17, minute: 30)),
      const [],
    ),
    'time picker typing': (
      (c) => showTimePicker(
        context: c,
        initialTime: const TimeOfDay(hour: 17, minute: 30),
        initialEntryMode: TimePickerEntryMode.input,
      ),
      const [],
    ),
  };

  for (final MapEntry(key: name, value: (open, texts)) in overlays.entries) {
    testWidgets('$name draws its text in the UI font', (tester) async {
      await _pump(
        tester,
        Scaffold(
          body: Builder(
            builder: (c) => IconButton(onPressed: () => open(c), icon: const Icon(Icons.add)),
          ),
        ),
      );
      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();
      _expectUiFont(tester, texts);
    });
  }
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1000, 2000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(AppPalette.day, Brightness.light),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

/// Every text on screen, icons aside, is in the UI font; [texts] are there.
void _expectUiFont(WidgetTester tester, List<String> texts) {
  final families = <String, String?>{};
  void visit(InlineSpan span, String? inherited) {
    if (span is! TextSpan) return;
    final family = span.style?.fontFamily ?? inherited;
    if ((span.text ?? '').isNotEmpty) families[span.text!] = family;
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child, family);
    }
  }

  for (final p in tester.allRenderObjects.whereType<RenderParagraph>()) {
    visit(p.text, null);
  }
  for (final e in tester.allRenderObjects.whereType<RenderEditable>()) {
    if (e.text case final span?) visit(span, null);
  }
  families.removeWhere((_, family) => family == 'MaterialIcons');

  expect(families, isNotEmpty);
  expect(families.keys, containsAll(texts));
  expect({...families}..removeWhere((_, family) => family == uiFontFamily), isEmpty);
}

/// The text styles held anywhere in [theme], by path. A new component theme is
/// covered without a change here.
Map<String, TextStyle> _stylesOf(ThemeData theme) {
  final found = <String, TextStyle>{};
  final open = Set<Object>.identity(); // on the current path: no endless loop
  void visit(String path, Object? value) {
    switch (value) {
      case TextStyle():
        found[path] = value;
      case WidgetStateProperty<Object?>():
        for (final states in [
          const <WidgetState>{},
          for (final s in WidgetState.values) {s},
        ]) {
          final resolved = value.resolve(states);
          if (resolved is TextStyle) found['$path$states'] = resolved;
        }
      // Material's own raw tables: what is used of them is in textTheme.
      case Typography():
        return;
      case Diagnosticable() when open.add(value):
        for (final p in value.toDiagnosticsNode().getProperties().whereType<DiagnosticsProperty<Object?>>()) {
          visit(path.isEmpty ? p.name! : '$path.${p.name}', p.value);
        }
        open.remove(value);
    }
  }

  visit('', theme);
  return found;
}
