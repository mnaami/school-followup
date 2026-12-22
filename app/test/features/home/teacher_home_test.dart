import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/ui/home_header.dart';
import 'package:school_followup/features/home/presentation/admin_home.dart';
import 'package:school_followup/features/home/presentation/my_children_card.dart';
import 'package:school_followup/features/home/presentation/teacher_home.dart';

import '../children/children_fixtures.dart';
import 'home_fixtures.dart';

void main() {
  testWidgets('kpisShowSpecValues', (tester) async {
    await startHome(
      tester,
      staffBackend(
        home: homeJson(
          teacher: teacherSectionJson(
            followUp: [
              followUpJson('s1', 'أنس', 'بن مالك'),
              followUpJson('s2', 'بلال', 'رباح', reason: 'WEAK_REVISION'),
              followUpJson('s3', 'زيد', 'ثابت', reason: 'NO_NEW_MEMORIZATION'),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(TeacherHomeView), findsOneWidget);
    // The date line «weekday day month · institution» is now in two places:
    // the date under the classes' heading, the institution on the pill. The
    // greeting word went (approved picture); the name is on the pill.
    final classesHeader = find.byKey(const Key('homeClassesHeader'));
    expect(find.descendant(of: classesHeader, matching: find.text('حلقاتي')), findsOneWidget);
    expect(find.descendant(of: classesHeader, matching: find.text('الثلاثاء 22 ديسمبر')), findsOneWidget);
    final pill = find.byKey(HomeHeader.pillKey);
    expect(find.descendant(of: pill, matching: find.text('مسجد الإمام مالك')), findsOneWidget);
    expect(find.descendant(of: pill, matching: find.text('معلم')), findsOneWidget);
    expect(find.text('حصص مسجّلة اليوم'), findsOneWidget);
    expect(find.text('1 من 3'), findsOneWidget);
    expect(find.text('91٪'), findsOneWidget);
    // «▲ 4٪»: the arrow is an icon now (no glyph in the font).
    final figures = find.byKey(const Key('homeFigures'));
    expect(find.descendant(of: figures, matching: find.text('4٪')), findsOneWidget);
    expect(find.descendant(of: figures, matching: find.byIcon(Icons.arrow_drop_up)), findsOneWidget);
    expect(find.descendant(of: figures, matching: find.byIcon(Icons.arrow_drop_down)), findsNothing);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('nullRatesShowDash', (tester) async {
    await startHome(tester, staffBackend(home: homeJson(teacher: teacherSectionJson(rate: null, previous: 0.87))));
    expect(find.text('—'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_drop_up), findsNothing);
    expect(find.byIcon(Icons.arrow_drop_down), findsNothing);

    // A missing previous week hides the delta too.
    await tester.pumpWidget(const SizedBox());
    await startHome(tester, staffBackend(home: homeJson(teacher: teacherSectionJson(rate: 0.5, previous: null))));
    expect(find.text('50٪'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_drop_up), findsNothing);
    expect(find.byIcon(Icons.arrow_drop_down), findsNothing);
  });

  testWidgets('classRowStates', (tester) async {
    final h = await startHome(tester, staffBackend());

    Finder inRow(String id, String text) =>
        find.descendant(of: find.byKey(Key('homeClass-$id')), matching: find.text(text));

    await tester.scrollUntilVisible(find.byKey(const Key('homeClass-c3')), 200);
    expect(inRow('c1', 'لم تُسجَّل اليوم'), findsOneWidget);
    expect(inRow('c1', '14 طالبًا · آخر حصة أمس'), findsOneWidget);
    expect(inRow('c2', 'تمّ اليوم'), findsOneWidget);
    expect(inRow('c3', 'لا حصص بعد'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('homeClass-c1')), -200);

    await tester.tap(find.byKey(const Key('homeClass-c1')));
    await tester.pumpAndSettle();
    expect(h.topLocation, '/i/i1/classes/c1');
  });

  testWidgets('followUpShowsFiveAndSeeAll', (tester) async {
    final flagged = [for (var i = 0; i < 7; i++) followUpJson('s$i', 'طالب$i', 'العائلة')];
    final h = await startHome(
      tester,
      staffBackend(
        home: homeJson(teacher: teacherSectionJson(followUp: flagged)),
      ),
    );

    for (var i = 0; i < 5; i++) {
      await tester.scrollUntilVisible(find.byKey(Key('followUp-s$i')), 200);
      expect(find.byKey(Key('followUp-s$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('followUp-s5')), findsNothing);
    expect(find.byKey(const Key('followUp-s6')), findsNothing);

    await tester.scrollUntilVisible(find.byKey(const Key('followUpSeeAll')), -200);
    await tester.tap(find.byKey(const Key('followUpSeeAll')));
    await settleHome(tester);
    expect(h.topLocation, '/i/i1/follow-up');
    for (var i = 0; i < 7; i++) {
      await tester.scrollUntilVisible(find.byKey(Key('followUp-s$i')), 200);
      expect(find.byKey(Key('followUp-s$i')), findsOneWidget);
    }

    await tester.ensureVisible(find.byKey(const Key('followUp-s6')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('followUp-s6')));
    await tester.pumpAndSettle();
    expect(h.topLocation, '/i/i1/students/s6');
  });

  testWidgets('followUp hides see-all at five or fewer', (tester) async {
    await startHome(tester, staffBackend());
    expect(find.byKey(const Key('followUpSeeAll')), findsNothing);
  });

  testWidgets('followUpReasonSentences', (tester) async {
    await startHome(
      tester,
      staffBackend(
        home: homeJson(
          teacher: teacherSectionJson(
            followUp: [
              followUpJson('s1', 'أنس', 'بن مالك'),
              followUpJson('s2', 'بلال', 'رباح', reason: 'WEAK_REVISION'),
              followUpJson('s3', 'زيد', 'ثابت', reason: 'NO_NEW_MEMORIZATION'),
            ],
          ),
        ),
      ),
    );

    Finder inRow(String id, String text) =>
        find.descendant(of: find.byKey(Key('followUp-$id')), matching: find.text(text));

    await tester.scrollUntilVisible(find.byKey(const Key('followUp-s3')), 200);
    expect(inRow('s1', 'أنس بن مالك'), findsOneWidget);
    expect(inRow('s1', 'غائب آخر حصتين'), findsOneWidget);
    expect(inRow('s1', 'غياب'), findsOneWidget);
    expect(inRow('s2', 'مراجعة ضعيفة تحتاج إعادة'), findsOneWidget);
    expect(inRow('s2', 'مراجعة'), findsOneWidget);
    expect(inRow('s3', 'لا حفظ جديد منذ 14 يومًا'), findsOneWidget);
    expect(inRow('s3', 'حفظ'), findsOneWidget);
  });

  testWidgets('fabOnlyWithClasses', (tester) async {
    await startHome(
      tester,
      staffBackend(
        home: homeJson(teacher: teacherSectionJson(classes: [], recordedTodayCount: 0)),
      ),
    );
    expect(find.byKey(const Key('recordFab')), findsNothing);

    await tester.pumpWidget(const SizedBox());
    var h = await startHome(
      tester,
      staffBackend(
        home: homeJson(teacher: teacherSectionJson(classes: [homeClassJson('c1', 'حلقة البراعم')])),
      ),
    );
    expect(find.text('تسجيل حصة'), findsOneWidget);
    await tester.tap(find.byKey(const Key('recordFab')));
    await tester.pumpAndSettle();
    expect(h.topLocation, '/i/i1/classes/c1/record');

    await tester.pumpWidget(const SizedBox());
    h = await startHome(
      tester,
      staffBackend(
        home: homeJson(
          teacher: teacherSectionJson(
            classes: [homeClassJson('c1', 'حلقة البراعم'), homeClassJson('c2', 'حلقة النور')],
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('recordFab')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('recordPick-c1')), findsOneWidget);
    expect(find.byKey(const Key('recordPick-c2')), findsOneWidget);
    await tester.tap(find.byKey(const Key('recordPick-c2')));
    await tester.pumpAndSettle();
    expect(h.topLocation, '/i/i1/classes/c2/record');
  });

  testWidgets('teacherWithoutClassesSeesEmptyState', (tester) async {
    await startHome(
      tester,
      staffBackend(
        home: homeJson(
          teacher: teacherSectionJson(classes: [], followUp: [], recordedTodayCount: 0),
        ),
      ),
    );
    expect(find.byKey(const Key('teacherNoClasses')), findsOneWidget);
    expect(find.text('لا حلقات مسندة إليك بعد'), findsOneWidget);
    expect(find.text('حلقاتي'), findsNothing);
    expect(find.byKey(const Key('recordFab')), findsNothing);
  });

  testWidgets('adminTeacherSeesAdminCard', (tester) async {
    await startHome(
      tester,
      staffBackend(
        roles: ['ADMIN', 'TEACHER'],
        home: homeJson(teacher: teacherSectionJson(), admin: adminSectionJson()),
      ),
    );
    expect(find.byType(TeacherHomeView), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(AdminHomeView), 200);
    expect(find.byType(AdminHomeView), findsOneWidget);
    expect(find.text('ملخص المؤسسة'), findsOneWidget);
    expect(find.text('128'), findsOneWidget);
  });

  testWidgets('the admin summary shows the stale row only when some classes are stale', (tester) async {
    await startHome(
      tester,
      staffBackend(
        roles: ['ADMIN', 'TEACHER'],
        home: homeJson(teacher: teacherSectionJson(), admin: adminSectionJson()),
      ),
    );
    await tester.scrollUntilVisible(find.byKey(const Key('adminSummaryStale')), 200);
    expect(find.text('حلقات بلا حصص حديثة: 1'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await startHome(
      tester,
      staffBackend(
        roles: ['ADMIN', 'TEACHER'],
        home: homeJson(teacher: teacherSectionJson(), admin: adminSectionJson(staleClasses: [])),
      ),
    );
    await tester.scrollUntilVisible(find.byType(AdminHomeView), 200);
    expect(find.byKey(const Key('adminSummaryStale')), findsNothing);
    expect(find.textContaining('حلقات بلا حصص حديثة'), findsNothing);
  });

  testWidgets('teacherParentSeesChildrenCard', (tester) async {
    final backend = staffBackend()
      ..me = {...staffBackend().me, 'childrenCount': 1}
      ..children = [childJson('s7', 'سلمى', 'بوزيد', percent: 0.5)];
    final h = await startHome(tester, backend);

    await tester.scrollUntilVisible(find.byType(MyChildrenCard), 200);
    expect(find.descendant(of: find.byType(MyChildrenCard), matching: find.text('سلمى بوزيد')), findsOneWidget);
    expect(find.text('30 من 60 حزبًا'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('myChild-s7')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('myChild-s7')));
    await tester.pumpAndSettle();
    expect(h.topLocation, '/children/s7');
  });

  testWidgets('a teacher without children gets no children card', (tester) async {
    await startHome(tester, staffBackend());
    expect(find.byType(MyChildrenCard), findsNothing);
  });

  testWidgets('teacherHomeFitsAt360WithLongNames', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const long = 'عبدالرحمنبنعبداللهالمصطفىالأمي'; // 30 letters, no break
    expect(long.length, 30);
    final backend =
        staffBackend(
            roles: ['ADMIN', 'TEACHER'],
            home: homeJson(
              institutionName: long,
              unread: 120,
              teacher: teacherSectionJson(
                recordedTodayCount: 12,
                classCount: 13,
                newHizbThisMonth: 128.5,
                followUpCount: 128,
                classes: [homeClassJson('c1', long, studentCount: 128)],
                followUp: [
                  for (var i = 0; i < 5; i++)
                    followUpJson('s$i', long, long, reason: i.isEven ? 'NO_NEW_MEMORIZATION' : 'WEAK_REVISION'),
                ],
              ),
              admin: adminSectionJson(
                studentCount: 128,
                pendingInvitations: 128,
                staleClasses: [
                  {'classId': 'c9', 'name': long, 'lastSessionDate': '2026-10-01'},
                ],
              ),
            ),
          )
          ..me = {...staffBackend().me, 'displayName': long, 'childrenCount': 1}
          ..children = [childJson('s7', long, long)];
    await startHome(tester, backend);

    expect(find.byType(TeacherHomeView), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Scroll through the whole page: no overflow anywhere.
    for (var i = 0; i < 12; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('switchingInstitutionReloadsHome', (tester) async {
    final backend = staffBackend(
      home: homeJson(institutionName: 'مسجد الأول', teacher: teacherSectionJson()),
    );
    backend.institutions.add({
      'id': 'i2',
      'name': 'مسجد الثاني',
      'kind': 'MOSQUE',
      'roles': ['TEACHER'],
    });
    backend.homeJson['i2'] = homeJson(
      iid: 'i2',
      institutionName: 'مسجد الثاني',
      teacher: teacherSectionJson(
        recordedTodayCount: 2,
        classes: [
          homeClassJson('c21', 'حلقة أ'),
          homeClassJson('c22', 'حلقة ب'),
          homeClassJson('c23', 'حلقة ج'),
          homeClassJson('c24', 'حلقة د'),
        ],
      ),
    );
    final h = await startHome(tester, backend);
    expect(find.textContaining('مسجد الأول'), findsOneWidget);
    expect(find.text('1 من 3'), findsOneWidget);

    unawaited(h.container.read(currentInstitutionProvider.notifier).select('i2'));
    for (var i = 0; i < 40 && find.text('2 من 4').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump();
      expect(find.textContaining('مسجد الأول'), findsNothing, reason: 'frame $i shows i1\'s home');
      expect(find.text('1 من 3'), findsNothing, reason: 'frame $i shows i1\'s numbers');
    }
    await settleHome(tester);
    expect(find.textContaining('مسجد الثاني'), findsOneWidget);
    expect(find.text('2 من 4'), findsOneWidget);
    expect(backend.callsTo('/api/v1/institutions/i2/home'), isNotEmpty);
  });

  testWidgets('the teacher home shows the outbox badge for pending and failed saves', (tester) async {
    await startHome(tester, staffBackend(), overrides: [await outboxWith(tester, OutboxStatus.pending)]);
    expect(find.byKey(const Key('outboxBadge')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await startHome(tester, staffBackend(), overrides: [await outboxWith(tester, OutboxStatus.failed)]);
    expect(find.byKey(const Key('outboxBadge')), findsOneWidget);
  });

  testWidgets('no outbox badge on the teacher home when nothing waits', (tester) async {
    await startHome(tester, staffBackend());
    expect(find.byKey(const Key('outboxBadge')), findsNothing);
  });
}
