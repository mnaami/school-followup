import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/app_list_row.dart';
import 'package:school_followup/core/ui/grouped_card.dart';
import 'package:school_followup/core/ui/kpi_card.dart';
import 'package:school_followup/core/ui/progress_bars.dart';
import 'package:school_followup/core/ui/section_header.dart';
import 'package:school_followup/core/ui/select_chip.dart';
import 'package:school_followup/core/ui/states.dart';
import 'package:school_followup/core/ui/status_pill.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/core/ui/topic_disc.dart';

import '../../l10n/main_screens.dart' show loadUiFont;
import 'ui_matrix.dart';

void main() {
  setUpAll(loadUiFont);

  for (final look in looks) {
    final p = look.palette;
    final long = look.text('حلقة عبد الرحمن بن عبد العزيز لتحفيظ القرآن', 'Abdurrahman ibn Abdulaziz memorisation circle');

    testWidgets('${look.name}: everything fits 360 dp at 1.3', (tester) async {
      smallPhone(tester, size: const Size(360, 2400));
      await tester.pumpWidget(
        lookHost(
          look,
          Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(AppSpace.lg),
              children: [
                SectionHeader(title: long, actionLabel: look.text('عرض الكل', 'See all'), onAction: () {}),
                AppListRow(
                  avatarText: long,
                  title: long,
                  subtitle: long,
                  trailing: StatusPill(label: look.text('لم تُسجَّل', 'Not recorded'), tone: PillTone.warn),
                  chevron: true,
                  onTap: () {},
                ),
                GroupedCard(
                  children: [
                    for (final t in Topic.values)
                      AppListRow(
                        leading: TopicDisc(t, Icons.group_outlined),
                        title: long,
                        subtitle: long,
                        chevron: true,
                        onTap: () {},
                      ),
                  ],
                ),
                KpiCard(label: long, value: '128', delta: '+4', deltaTone: KpiTone.up),
                for (final n in [3, 4])
                  KpiRow(
                    figures: [
                      for (final (label, value) in [
                        (look.text('الطلاب', 'Students'), '1280'),
                        (look.text('الحضور (7 أيام)', 'Attendance (7 days)'), '91٪'),
                        (look.text('حصص هذا الأسبوع', 'Sessions this week'), '24'),
                        (look.text('يحتاجون متابعة', 'Need follow-up'), '3'),
                      ].take(n))
                        KpiFigure(label: label, value: value),
                    ],
                  ),
                const AppProgressBar(value: 0.2),
                Wrap(
                  children: [
                    SelectChip(label: long, selected: true, onSelected: () {}),
                    SelectChip(label: 'x', selected: false, onSelected: () {}),
                  ],
                ),
                EmptyState(icon: Icons.inbox_outlined, title: long, message: long, actionLabel: long, onAction: () {}),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      for (final e in find.byType(AppListRow).evaluate()) {
        expect(e.size!.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('${look.name}: hairlines start after the disc, on the side of the text', (tester) async {
      smallPhone(tester, textScale: 1);
      Widget page(bool discs) => lookHost(
        look,
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: GroupedCard(
              discs: discs,
              children: [
                AppListRow(leading: discs ? const TopicDisc(Topic.parents, Icons.group_outlined) : null, title: 'a'),
                const AppListRow(title: 'b'),
                const AppListRow(title: 'c'),
              ],
            ),
          ),
        ),
      );
      for (final (discs, indent) in [(true, 72.0), (false, 16.0)]) {
        await tester.pumpWidget(page(discs));
        final card = tester.getRect(find.byType(GroupedCard));
        final lines = find.byKey(GroupedCard.hairlineKey);
        expect(lines, findsNWidgets(2));
        final line = tester.getRect(lines.first);
        expect(line.height, 1);
        expect(look.rtl ? card.right - line.right : line.left - card.left, indent);
        expect(look.rtl ? line.left - card.left : card.right - line.right, 0);
        if (discs) {
          final text = tester.getRect(find.text('a'));
          expect(look.rtl ? text.right : text.left, look.rtl ? line.right : line.left);
        }
        expect(tester.widget<ColoredBox>(lines.first).color, p.line);
      }
    });

    testWidgets('${look.name}: a pressed row is card-soft, its chevron points onward', (tester) async {
      await tester.pumpWidget(
        lookHost(look, Scaffold(body: AppListRow(title: 'a', chevron: true, onTap: () {}))),
      );
      final ink = tester.widget<InkWell>(find.byType(InkWell));
      expect(ink.overlayColor!.resolve({WidgetState.pressed}), p.cardSoft);
      final chevron = tester.widget<Icon>(find.byIcon(Icons.chevron_right));
      expect(chevron.color, p.inkMuted);
      expect(chevron.icon!.matchTextDirection, isTrue);
      final row = tester.getRect(find.byType(AppListRow)).center.dx;
      expect(tester.getCenter(find.byIcon(Icons.chevron_right)).dx < row, look.rtl);
    });

    testWidgets('${look.name}: tag, chip and bar have the shapes of the pictures', (tester) async {
      await tester.pumpWidget(
        lookHost(
          look,
          Scaffold(
            body: Column(
              children: [
                const StatusPill(label: 'tag', tone: PillTone.ok),
                SelectChip(label: 'chip', selected: false, onSelected: () {}),
                const AppProgressBar(value: 0.5),
              ],
            ),
          ),
        ),
      );
      final tag = tester.widget<DecoratedBox>(
        find.descendant(of: find.byType(StatusPill), matching: find.byType(DecoratedBox)),
      );
      expect(
        (tag.decoration as ShapeDecoration).shape,
        const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
      );
      expect(tester.widget<ChoiceChip>(find.byType(ChoiceChip)).side!.color, p.controlLine);
      expect(tester.getSize(find.byType(SelectChip)).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(find.byType(AppProgressBar)).height, 6);
      final track = tester.widget<Container>(
        find.descendant(of: find.byType(AppProgressBar), matching: find.byType(Container)).first,
      );
      expect(track.color, p.line);
    });

    testWidgets('${look.name}: a disc has the color of its topic', (tester) async {
      final wanted = {
        Topic.revision: (p.catGold, p.onCat),
        Topic.attendance: (p.catGreen, p.onCat),
        Topic.classes: (p.catSky, p.onCat),
        Topic.parents: (p.catRose, p.onCat),
        Topic.reports: (p.catViolet, p.onCat),
        Topic.language: (p.catGreen, p.onCat),
        Topic.prayerTimes: (p.catGold, p.onCat),
        Topic.neutral: (p.accentSoft, p.onAccentSoft),
      };
      expect(wanted.keys, Topic.values);
      for (final MapEntry(key: topic, value: (ground, icon)) in wanted.entries) {
        await tester.pumpWidget(lookHost(look, Center(child: TopicDisc(topic, Icons.add))));
        final disc = tester.widget<Container>(find.byType(Container)).decoration! as BoxDecoration;
        expect(disc.color, ground);
        expect(tester.widget<Icon>(find.byType(Icon)).color, icon);
        expect(tester.getSize(find.byType(TopicDisc)), const Size(40, 40));
      }
    });
  }

  final look = looks.first;

  testWidgets('one row alone in a group looks like a plain card', (tester) async {
    Material cardOf(Finder f) => tester.widget<Material>(
      find.descendant(of: f, matching: find.byType(Material)).first,
    );
    await tester.pumpWidget(
      lookHost(look, const Scaffold(body: Column(children: [AppListRow(title: 'a'), GroupedCard(children: [AppListRow(title: 'b')])]))),
    );
    final plain = cardOf(find.byType(AppListRow).first);
    final group = cardOf(find.byType(GroupedCard));
    expect(group.color, plain.color);
    expect(group.shape, plain.shape);
    expect(group.clipBehavior, Clip.antiAlias);
    expect(find.byKey(GroupedCard.hairlineKey), findsNothing);
    expect(tester.getSize(find.byType(GroupedCard)), tester.getSize(find.byType(AppListRow).first));
  });

  testWidgets('a grouped row is read with both lines and can be tapped', (tester) async {
    final handle = tester.ensureSemantics();
    var n = 0;
    await tester.pumpWidget(
      lookHost(
        look,
        Scaffold(
          body: GroupedCard(
            children: [
              AppListRow(title: 'a', subtitle: 'b', leading: const TopicDisc(Topic.classes, Icons.add), onTap: () => n++),
              const AppListRow(title: 'c'),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('a'));
    expect(n, 1);
    expect(tester.getSemantics(find.text('a')), containsSemantics(label: 'a\nb', hasTapAction: true, isButton: true));
    handle.dispose();
  });

  testWidgets('figures stand side by side, and wrap when a word would not fit', (tester) async {
    smallPhone(tester, textScale: 1);
    Widget page(List<String> labels) => lookHost(
      looks.last,
      Scaffold(body: KpiRow(figures: [for (final l in labels) KpiFigure(label: l, value: '9', key: Key(l))])),
    );
    double top(String label) => tester.getRect(find.byKey(Key(label))).top;
    await tester.pumpWidget(page(['One', 'Two', 'Three', 'Four']));
    expect({top('One'), top('Two'), top('Three'), top('Four')}, hasLength(1));
    await tester.pumpWidget(page(['Memorisation', 'Attendance', 'Responsibility', 'Four']));
    expect(tester.takeException(), isNull);
    expect(top('Memorisation'), top('Attendance'));
    expect(top('Responsibility'), greaterThan(top('Attendance')));
  });

  testWidgets('a figure is read as one, and is a button when it can be tapped', (tester) async {
    final handle = tester.ensureSemantics();
    var n = 0;
    await tester.pumpWidget(
      lookHost(
        look,
        Scaffold(
          body: KpiRow(
            figures: [
              KpiFigure(label: 'الطلاب', value: '12'),
              KpiFigure(key: const Key('tap'), label: 'المتابعة', value: '3', onTap: () => n++),
            ],
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('12\nالطلاب'), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const Key('tap'))),
      containsSemantics(label: '3\nالمتابعة', isButton: true, hasTapAction: true),
    );
    expect(tester.getSize(find.byKey(const Key('tap'))).height, greaterThanOrEqualTo(48));
    await tester.tap(find.byKey(const Key('tap')));
    expect(n, 1);
    handle.dispose();
  });

  testWidgets('with large text a row gives each text one more line', (tester) async {
    final long = 'طويل ' * 40;
    for (final (scale, lines) in [(1.0, 1), (1.3, 2)]) {
      smallPhone(tester, textScale: scale);
      await tester.pumpWidget(lookHost(look, Scaffold(body: AppListRow(title: long, subtitle: '$long.'))));
      expect(tester.widget<Text>(find.text(long)).maxLines, lines);
      expect(tester.widget<Text>(find.text('$long.')).maxLines, lines);
    }
  });

  testWidgets('a long tag breaks its line and leaves the title half of the row', (tester) async {
    smallPhone(tester);
    await tester.pumpWidget(
      lookHost(
        look,
        Scaffold(
          body: AppListRow(title: 'أحمد', trailing: StatusPill(label: 'لم تُسجَّل اليوم ' * 4, tone: PillTone.warn)),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(StatusPill)).width, lessThanOrEqualTo(180));
  });

  testWidgets('a dense row is lower, and takes no extra line with large text', (tester) async {
    smallPhone(tester);
    await tester.pumpWidget(
      lookHost(
        look,
        Scaffold(
          body: AppListRow(dense: true, title: 'طويل ' * 40, trailing: const SizedBox.square(dimension: 48)),
        ),
      ),
    );
    expect(tester.getSize(find.byType(AppListRow)).height, 64);
    expect(tester.widget<Text>(find.byType(Text)).maxLines, 1);
  });

  testWidgets('controls at the end of a row keep their width', (tester) async {
    smallPhone(tester);
    await tester.pumpWidget(
      lookHost(
        look,
        const Scaffold(
          body: AppListRow(
            title: 'أحمد',
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [SizedBox(width: 170), SizedBox(width: 48)]),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
