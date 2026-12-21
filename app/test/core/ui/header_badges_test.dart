import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/outbox/outbox_providers.dart';
import 'package:school_followup/core/outbox/outbox_store.dart';
import 'package:school_followup/core/ui/home_header.dart';
import 'package:school_followup/core/ui/palette.dart';
import 'package:school_followup/features/home/presentation/home_layout.dart';

import 'ui_matrix.dart';

OutboxItem _item(String id, OutboxStatus status) => OutboxItem(
  sessionId: id,
  institutionId: 'i1',
  userId: 'u1',
  body: const {'classId': 'c1', 'entries': <Object?>[]},
  status: status,
  attempts: 0,
  nextAttemptAt: DateTime.utc(2026, 12, 22, 9),
  updatedAt: DateTime.utc(2026, 12, 22, 8),
  revision: 1,
);

/// The badge drawn on the corner of an icon: its outer color (what meets the
/// header), the fill under its digits and the digits' color.
typedef _Seen = ({Color outer, Color fill, Color digits});

_Seen _seen(WidgetTester tester, Finder within) {
  final badge = find.descendant(of: within, matching: find.byType(Badge));
  expect(badge, findsOneWidget);
  final text = find.descendant(
    of: find.descendant(of: badge, matching: find.byType(Text)),
    matching: find.byType(RichText),
  );
  final digits = tester.widget<RichText>(text).text.style!.color!;
  Color? colorOf(Decoration? d) => switch (d) {
    ShapeDecoration(:final color) => color,
    BoxDecoration(:final color) => color,
    _ => null,
  };
  // Every painted ground between the digits and the badge, nearest first.
  final grounds = [
    for (final c in tester.widgetList<Container>(find.ancestor(of: text, matching: find.byType(Container))))
      if (colorOf(c.decoration) case final color?) color,
  ];
  // The badge's own pill is the outermost container inside the Badge.
  final inBadge = tester
      .widgetList<Container>(find.descendant(of: badge, matching: find.byType(Container)))
      .map((c) => colorOf(c.decoration))
      .nonNulls
      .toList();
  return (outer: inBadge.first, fill: grounds.first, digits: digits);
}

void main() {
  for (final look in looks.where((l) => l.rtl)) {
    final p = look.palette;
    final night = p.isNight ? 'night' : 'day';

    Future<void> pump(WidgetTester tester, List<OutboxItem> items) async {
      // A new scope for each outbox: overrides are read when a scope starts.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [outboxProvider.overrideWith((ref) => Stream.value(OutboxSnapshot(items: items)))],
          child: lookHost(
            look,
            Scaffold(
              body: HomeHeader(
                name: 'أحمد',
                end: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [const HeaderOutboxBadge(), HomeBellButton(unread: 3)],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    void readsOnHeader(_Seen s, String what) {
      for (final (name, ground) in [('headerFrom', p.headerFrom), ('headerTo', p.headerTo)]) {
        expect(contrastRatio(s.outer, ground), greaterThanOrEqualTo(3), reason: '$night $what badge on $name');
      }
      expect(contrastRatio(s.digits, s.fill), greaterThanOrEqualTo(4.5), reason: '$night $what digits on the badge');
    }

    testWidgets('$night: pending saves and unread notifications read on the header', (tester) async {
      await pump(tester, [_item('s1', OutboxStatus.pending)]);
      readsOnHeader(_seen(tester, find.byKey(const Key('outboxBadge'))), 'pending');
      readsOnHeader(_seen(tester, find.byKey(StaffHomeHeader.bellKey)), 'unread');
    });

    testWidgets('$night: a refused save reads on the header and differs from pending not by color alone', (
      tester,
    ) async {
      await pump(tester, [_item('s1', OutboxStatus.pending)]);
      final pending = _seen(tester, find.byKey(const Key('outboxBadge')));
      expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);

      await pump(tester, [_item('s1', OutboxStatus.failed)]);
      final refused = _seen(tester, find.byKey(const Key('outboxBadge')));
      readsOnHeader(refused, 'refused');
      // A ring around a fill of its own, where pending is one solid disc.
      expect(pending.outer, pending.fill, reason: 'pending: no ring');
      expect(refused.outer, isNot(refused.fill), reason: 'refused: a ring');
      expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
      expect(find.byIcon(Icons.cloud_upload_outlined), findsNothing);
    });
  }
}
