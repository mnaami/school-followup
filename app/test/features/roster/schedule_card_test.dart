import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';
import 'schedule_fixtures.dart';

final _card = find.byKey(const Key('scheduleCard'));
Finder _row(int i) => find.byKey(Key('scheduleSlot-$i'));

Future<Harness> _open(
  WidgetTester tester,
  FakeBackend b, {
  Size size = const Size(400, 1000),
  double textScale = 1,
  String language = 'ar',
}) => openAt(tester, '/i/i1/classes/c1', b, size: size, textScale: textScale, language: language);

void main() {
  setUpAll(loadUiFont);

  testWidgets('slots run from Sunday to Saturday with their hours', (tester) async {
    await _open(
      tester,
      scheduleBackend([
        slot(5, prayer('FAJR')),
        slot(2, clock('18:00'), clock('19:00')),
        slot(6, prayer('ASR'), clock('17:00')),
        slot(7, prayer('MAGHRIB'), prayer('ISHA')),
        slot(7, clock('21:00')),
      ]),
    );
    expect(textIn(tester, _row(0)), 'الأحد | من بعد المغرب إلى العشاء | 17:39 – 19:03');
    expect(textIn(tester, _row(1)), 'الأحد | 21:00', reason: "the server's order inside a day");
    expect(textIn(tester, _row(2)), 'الثلاثاء | من 18:00 إلى 19:00');
    expect(textIn(tester, _row(3)), 'الجمعة | بعد الفجر | 06:23');
    expect(textIn(tester, _row(4)), 'السبت | من بعد العصر إلى 17:00 | 15:21 – 17:00');
    for (var i = 1; i < 5; i++) {
      expect(tester.getTopLeft(_row(i)).dy, greaterThan(tester.getTopLeft(_row(i - 1)).dy));
    }
    expect(find.text('مواعيد الحلقة'), findsOneWidget);
    expect(find.text('تعديل'), findsOneWidget);
    expect(find.byKey(const Key('scheduleNeedsWilaya')), findsNothing);
  });

  testWidgets('the card sits between the averages and the tabs, the day on the leading side', (tester) async {
    await _open(tester, scheduleBackend([slot(7, prayer('MAGHRIB'), prayer('ISHA'))]));
    expect(tester.getTopLeft(_card).dy, greaterThan(tester.getBottomLeft(find.byKey(const Key('classAverage'))).dy));
    expect(tester.getBottomLeft(_card).dy, lessThan(tester.getTopLeft(find.byKey(const Key('classTab-students'))).dy));
    expect(
      tester.getTopLeft(find.text('الأحد')).dx,
      greaterThan(tester.getTopRight(find.text('من بعد المغرب إلى العشاء')).dx),
      reason: 'RTL: the day is on the right',
    );
  });

  testWidgets('without a schedule an admin is offered to add one', (tester) async {
    await _open(tester, scheduleBackend([]));
    expect(find.text('لم تُحدَّد المواعيد'), findsOneWidget);
    await tester.tap(find.text('إضافة'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('scheduleSave')), findsOneWidget);
  });

  testWidgets('without a schedule a teacher sees no card', (tester) async {
    await _open(tester, scheduleBackend([], roles: ['TEACHER']));
    expect(find.byKey(const Key('classAverage')), findsOneWidget);
    expect(_card, findsNothing);
    expect(find.text('مواعيد الحلقة'), findsNothing);
  });

  testWidgets('a teacher sees the schedule but cannot edit it', (tester) async {
    await _open(tester, scheduleBackend([slot(7, prayer('MAGHRIB'))], roles: ['TEACHER'], wilaya: null));
    expect(textIn(tester, _row(0)), 'الأحد | بعد المغرب');
    expect(find.text('تعديل'), findsNothing);
    expect(find.byKey(const Key('scheduleNeedsWilaya')), findsNothing);
  });

  testWidgets('without a wilaya an admin is sent to the settings', (tester) async {
    final h = await _open(tester, scheduleBackend([slot(7, prayer('MAGHRIB'), prayer('ISHA'))], wilaya: null));
    expect(textIn(tester, _row(0)), 'الأحد | من بعد المغرب إلى العشاء');
    expect(
      h.backend.calls.where((c) => c.path.endsWith('/prayer-settings')),
      isEmpty,
      reason: 'the missing hour already says it',
    );
    await tapAndWait(tester, find.text('حدِّد الولاية لعرض أوقات الصلاة'));
    expect(h.topLocation, '/i/i1/settings');
  });

  testWidgets('clock times alone need no wilaya', (tester) async {
    await _open(tester, scheduleBackend([slot(7, clock('18:00'))], wilaya: null));
    expect(_row(0), findsOneWidget);
    expect(find.byKey(const Key('scheduleNeedsWilaya')), findsNothing);
  });

  for (final language in ['ar', 'en']) {
    for (final wilaya in ['16', null]) {
      testWidgets('14 slots fit at 360 dp and 1.3 text scale ($language, wilaya $wilaya)', (tester) async {
        await _open(
          tester,
          scheduleBackend(fourteenSlots, locale: language, wilaya: wilaya),
          size: const Size(360, 2200),
          textScale: 1.3,
          language: language,
        );
        expect(_row(13), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (wilaya == null) {
          expect(
            tester.getSize(find.byKey(const Key('scheduleNeedsWilaya'))).height,
            greaterThanOrEqualTo(48),
          );
        }
      });
    }
  }
}
