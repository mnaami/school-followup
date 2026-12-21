import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:school_followup/core/outbox/outbox_providers.dart';
import 'package:school_followup/core/ui/app_theme_mode.dart';
import 'package:school_followup/core/ui/palette.dart';
import 'package:school_followup/features/home/data/home_repository.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';
import 'schedule_fixtures.dart';

Finder _k(String key) => find.byKey(Key(key));
final _save = _k('scheduleSave');

Future<Harness> _open(
  WidgetTester tester,
  FakeBackend b, {
  Size size = const Size(400, 1000),
  double textScale = 1,
  String language = 'ar',
}) async {
  final h = await openAt(tester, '/i/i1/classes/c1', b, size: size, textScale: textScale, language: language);
  await tester.tap(_k('scheduleEdit'));
  await tester.pumpAndSettle();
  return h;
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String field, String choice) async {
  await _tap(tester, _k(field));
  await _tap(tester, _k('choice-$choice'));
}

/// Types [hour] in the open time picker and confirms it.
Future<void> _pickTime(WidgetTester tester, String hour, String minute) async {
  await tester.tap(find.byIcon(Icons.keyboard_outlined));
  await tester.pumpAndSettle();
  final fields = find.descendant(of: find.byType(TimePickerDialog), matching: find.byType(TextField));
  await tester.enterText(fields.at(0), hour);
  await tester.enterText(fields.at(1), minute);
  await _confirmTime(tester);
}

Future<void> _confirmTime(WidgetTester tester) async {
  final context = tester.element(find.byType(TimePickerDialog));
  await tester.tap(find.text(MaterialLocalizations.of(context).okButtonLabel));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadUiFont);

  final sunday = slot(7, prayer('MAGHRIB'), prayer('ISHA'));

  testWidgets('the first slot is Sunday after Maghrib to Isha, the next one Monday', (tester) async {
    final h = await _open(tester, scheduleBackend([]));
    // The staff home is alive behind the class page: saving must reload it.
    h.container.listen(staffHomeProvider('i1'), (_, _) {});
    await waitForLoad(tester);
    int homeGets() => h.backend.callsTo('/api/v1/institutions/i1/home').where((c) => c.method == 'GET').length;
    final before = homeGets();
    await _tap(tester, _k('scheduleAddSlot'));
    await _tap(tester, _k('scheduleAddSlot'));
    await tapAndWait(tester, _save);
    await waitForLoad(tester);
    expect(homeGets(), before + 1, reason: 'saving refreshes the staff home');

    expect(putsTo(h.backend, schedulePath), [
      {
        'slots': [
          {'weekday': 7, 'start': prayer('MAGHRIB'), 'end': prayer('ISHA')},
          {'weekday': 1, 'start': prayer('MAGHRIB'), 'end': prayer('ISHA')},
        ],
      },
    ]);
    expect(_save, findsNothing, reason: 'the sheet closed');
    expect(_k('scheduleSlot-1'), findsOneWidget, reason: 'the card was refreshed');
  });

  testWidgets('day, a clock start and a clock end are picked in 24 hours', (tester) async {
    final h = await _open(tester, scheduleBackend([sunday]));
    await _tap(tester, _k('slotDay-0'));
    await tester.tap(find.text('الثلاثاء').last);
    await tester.pumpAndSettle();
    await _choose(tester, 'slotStart-0', 'clock');
    expect(
      MediaQuery.of(tester.element(find.byType(TimePickerDialog))).alwaysUse24HourFormat,
      isTrue,
    );
    await _pickTime(tester, '18', '05');
    await _choose(tester, 'slotEnd-0', 'clock');
    await _pickTime(tester, '19', '30');
    expect(textIn(tester, _k('slotStart-0')), contains('18:05'));
    await tapAndWait(tester, _save);
    expect(putsTo(h.backend, schedulePath).single['slots'], [
      {'weekday': 2, 'start': clock('18:05'), 'end': clock('19:30')},
    ]);
  });

  testWidgets('a prayer is chosen and the end is cleared', (tester) async {
    final h = await _open(tester, scheduleBackend([sunday]));
    await _choose(tester, 'slotStart-0', 'FAJR');
    await _tap(tester, _k('slotEndClear-0'));
    expect(textIn(tester, _k('slotEnd-0')), contains('بدون نهاية'));
    expect(_k('slotEndClear-0'), findsNothing);
    await tapAndWait(tester, _save);
    expect(putsTo(h.backend, schedulePath).single['slots'], [
      {'weekday': 7, 'start': prayer('FAJR')},
    ]);
  });

  testWidgets('leaving the time picker keeps what was there', (tester) async {
    await _open(tester, scheduleBackend([sunday]));
    await _choose(tester, 'slotEnd-0', 'clock');
    final context = tester.element(find.byType(TimePickerDialog));
    await tester.tap(find.text(MaterialLocalizations.of(context).cancelButtonLabel));
    await tester.pumpAndSettle();
    expect(textIn(tester, _k('slotEnd-0')), contains('العشاء'));
  });

  testWidgets('removing every slot clears the schedule', (tester) async {
    final h = await _open(tester, scheduleBackend([sunday, slot(1, clock('18:00'))]));
    await _tap(tester, _k('slotRemove-0'));
    expect(textIn(tester, _k('slotStart-0')), contains('18:00'));
    await _tap(tester, _k('slotRemove-0'));
    await tapAndWait(tester, _save);
    expect(putsTo(h.backend, schedulePath).single, {'slots': <Object?>[]});
    expect(find.text('لم تُحدَّد المواعيد'), findsOneWidget);
  });

  testWidgets('an end before the start is refused on its slot, without a request', (tester) async {
    final h = await _open(tester, scheduleBackend([sunday, slot(1, prayer('FAJR'))]));
    await _choose(tester, 'slotEnd-0', 'ASR');
    expect(find.descendant(of: _k('slot-0'), matching: find.text('يجب أن تكون النهاية بعد البداية')), findsOneWidget);
    await tapAndWait(tester, _save);
    expect(putsTo(h.backend, schedulePath), isEmpty);
    await _choose(tester, 'slotEnd-0', 'ISHA');
    expect(find.text('يجب أن تكون النهاية بعد البداية'), findsNothing);
  });

  testWidgets('a duplicate is refused on the second slot', (tester) async {
    final h = await _open(tester, scheduleBackend([slot(7, prayer('FAJR')), slot(7, prayer('ASR'))]));
    await _choose(tester, 'slotStart-1', 'FAJR');
    expect(find.descendant(of: _k('slot-1'), matching: find.text('هذا الموعد مكرَّر')), findsOneWidget);
    await tapAndWait(tester, _save);
    expect(putsTo(h.backend, schedulePath), isEmpty);
  });

  testWidgets('a 400 of the server is shown and the sheet stays', (tester) async {
    final b = scheduleBackend([sunday])
      ..forcedProblems['PUT $schedulePath'] = (status: 400, detail: 'The same slot is listed twice');
    await _open(tester, b);
    await tapAndWait(tester, _save);
    expect(textIn(tester, _k('scheduleSheet')), contains('هذا الموعد مكرَّر'));
    expect(find.textContaining('listed twice'), findsNothing);

    b.forcedProblems['PUT $schedulePath'] = (status: 400, detail: 'Something new');
    await tapAndWait(tester, _save);
    expect(find.byKey(const Key('formError')), findsOneWidget);
    expect(find.textContaining('Something new'), findsNothing);
    expect(tester.widget<FilledButton>(find.descendant(of: _save, matching: find.byType(FilledButton))).enabled, isTrue);
  });

  testWidgets('offline, the message is shown and nothing is queued', (tester) async {
    final b = scheduleBackend([sunday]);
    final h = await _open(tester, b);
    b.failingPaths.add(schedulePath);
    await tapAndWait(tester, _save);
    expect(find.byKey(const Key('formError')), findsOneWidget);
    expect(_save, findsOneWidget);
    expect(await tester.runAsync(() => h.container.read(outboxStoreProvider).all()), isEmpty);
  });

  testWidgets('at 14 slots nothing more can be added', (tester) async {
    await _open(tester, scheduleBackend(fourteenSlots));
    OutlinedButton add() => tester.widget<OutlinedButton>(_k('scheduleAddSlot'));
    expect(add().enabled, isFalse);
    expect(find.text('الحد الأقصى 14 موعدًا'), findsOneWidget);
    await _tap(tester, _k('slotRemove-13'));
    expect(add().enabled, isTrue);
  });

  testWidgets('switching the theme with unsaved changes keeps them and changes the colors', (tester) async {
    final h = await _open(tester, scheduleBackend([sunday]));
    await _tap(tester, _k('scheduleAddSlot'));
    final before = textIn(tester, _k('scheduleSheet'));
    Color page() => tester.element(_k('scheduleSheet')).colors.page;
    expect(page(), AppPalette.day.page);

    await h.container.read(appThemeModeProvider.notifier).choose(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(page(), AppPalette.night.page);
    expect(_k('scheduleSheet'), findsOneWidget, reason: 'the sheet stays open');
    expect(textIn(tester, _k('scheduleSheet')), before, reason: 'the two slots stay as they were');
    expect(find.byKey(const Key('slotDay-1')), findsOneWidget);

    await tapAndWait(tester, _save);
    await waitForLoad(tester);
    expect(putsTo(h.backend, schedulePath).single['slots'], hasLength(2), reason: 'and still saves');
  });

  testWidgets('unsaved changes: closing asks first, in every way', (tester) async {
    final h = await _open(tester, scheduleBackend([sunday]));
    await _tap(tester, _k('slotEndClear-0'));

    final ways = <String, Future<void> Function()>{
      'the close button': () => tester.tap(_k('scheduleClose')),
      'a swipe down': () => tester.fling(find.text('مواعيد الحلقة').last, const Offset(0, 300), 1500),
      'a tap outside': () => tester.tapAt(const Offset(200, 5)),
      'the back button': () async => unawaited(tester.binding.handlePopRoute()),
    };
    for (final MapEntry(key: way, value: act) in ways.entries) {
      await act();
      await tester.pumpAndSettle();
      expect(_k('unsavedStay'), findsOneWidget, reason: way);
      await tester.tap(_k('unsavedStay'));
      await tester.pumpAndSettle();
      expect(_save, findsOneWidget, reason: way);
    }
    await tester.tap(_k('scheduleClose'));
    await tester.pumpAndSettle();
    await tester.tap(_k('unsavedDiscard'));
    await tester.pumpAndSettle();
    expect(_save, findsNothing);
    expect(putsTo(h.backend, schedulePath), isEmpty);
  });

  testWidgets('without changes a swipe closes at once', (tester) async {
    await _open(tester, scheduleBackend([sunday]));
    await tester.fling(find.text('مواعيد الحلقة').last, const Offset(0, 300), 1500);
    await tester.pumpAndSettle();
    expect(_k('unsavedStay'), findsNothing);
    expect(_save, findsNothing);
  });

  testWidgets('while saving: a spinner, no second request, no closing', (tester) async {
    final gate = Completer<void>();
    final b = scheduleBackend([sunday])..scheduleGate = gate;
    await _open(tester, b);
    await _tap(tester, _k('slotEndClear-0'));
    await tester.tap(_save);
    await tester.pump();
    expect(find.descendant(of: _save, matching: find.byType(CircularProgressIndicator)), findsOneWidget);
    await tester.tap(_save, warnIfMissed: false);
    await tester.tap(_k('scheduleClose'), warnIfMissed: false);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    expect(_k('unsavedStay'), findsNothing);
    expect(_save, findsOneWidget);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    gate.complete();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    expect(putsTo(b, schedulePath), hasLength(1));
    expect(_save, findsNothing);
  });

  testWidgets('targets are at least 48 dp and named for a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, scheduleBackend([sunday, slot(1, prayer('FAJR'))]));
    for (final key in [
      'slotDay-0', 'slotStart-0', 'slotEnd-0', 'slotEndClear-0', 'slotRemove-0', //
      'scheduleAddSlot', 'scheduleClose', 'scheduleSave',
    ]) {
      final size = tester.getSize(_k(key));
      expect(size.height, greaterThanOrEqualTo(48), reason: key);
      expect(size.width, greaterThanOrEqualTo(48), reason: key);
    }
    expect(find.byTooltip('حذف الموعد 2'), findsOneWidget);
    expect(find.byTooltip('مسح النهاية'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await _tap(tester, _k('slotStart-0'));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });

  for (final language in ['ar', 'en']) {
    testWidgets('14 slots fit at 360 dp and 1.3 text scale ($language)', (tester) async {
      await _open(
        tester,
        scheduleBackend(fourteenSlots, locale: language),
        size: const Size(360, 640),
        textScale: 1.3,
        language: language,
      );
      await tester.ensureVisible(_k('slot-13'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getBottomLeft(_save).dy, lessThanOrEqualTo(640), reason: 'saving stays on screen');
      await _tap(tester, _k('slotEnd-13'));
      expect(tester.takeException(), isNull);
    });
  }
}
