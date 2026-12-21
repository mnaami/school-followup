import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'home_fixtures.dart';

void main() {
  testWidgets('followUpPageListsEveryFlaggedStudent', (tester) async {
    final flagged = [
      for (var i = 0; i < 7; i++)
        followUpJson('s$i', 'طالب$i', 'العائلة', reason: i.isEven ? 'ABSENT_TWICE' : 'WEAK_REVISION'),
    ];
    final h = await startHome(
      tester,
      staffBackend(
        home: homeJson(teacher: teacherSectionJson(followUp: flagged)),
      ),
    );
    h.router.push('/i/i1/follow-up');
    await settleHome(tester);

    expect(find.text('يحتاجون متابعة'), findsOneWidget);
    for (var i = 0; i < 7; i++) {
      await tester.scrollUntilVisible(find.byKey(Key('followUp-s$i')), 200);
      expect(
        find.descendant(
          of: find.byKey(Key('followUp-s$i')),
          matching: find.text(i.isEven ? 'غائب آخر حصتين' : 'مراجعة ضعيفة تحتاج إعادة'),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('followUpPageEmpty', (tester) async {
    final h = await startHome(
      tester,
      staffBackend(
        home: homeJson(teacher: teacherSectionJson(followUp: [])),
      ),
    );
    h.router.push('/i/i1/follow-up');
    await settleHome(tester);
    expect(find.text('لا أحد يحتاج متابعة الآن'), findsOneWidget);
  });

  testWidgets('followUpPageErrorRetries', (tester) async {
    final backend = staffBackend()..failingPaths.add('/api/v1/institutions/i1/home');
    final h = await startHome(tester, backend);
    h.router.push('/i/i1/follow-up');
    await settleHome(tester);
    // Let the retry policy give up.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 10));
      await settleHome(tester);
    }
    expect(find.byKey(const Key('loadError')), findsWidgets);

    backend.failingPaths.clear();
    await tester.tap(find.byKey(const Key('retry')).last);
    await settleHome(tester);
    expect(find.byKey(const Key('followUp-s1')), findsOneWidget);
  });
}
