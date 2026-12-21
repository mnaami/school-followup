import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/theme.dart';
import '../../../core/time/institution_today.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/format_date.dart';
import '../../../core/ui/format_number.dart';
import '../../../core/ui/format_percent.dart';
import '../../../core/ui/format_slot.dart';
import '../../../core/ui/grouped_card.dart';
import '../../../core/ui/home_header.dart';
import '../../../core/ui/initial_avatar.dart';
import '../../../core/ui/progress_bars.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../data/home_repository.dart';
import 'home_layout.dart';

/// Loads the parent home again; its page shows an error itself.
Future<void> refreshParentHome(WidgetRef ref) async {
  ref.invalidate(parentHomeProvider);
  try {
    await ref.read(parentHomeProvider.future);
  } catch (_) {
    // the page shows the error state itself
  }
}

/// One card per child of [data], or the empty state: the parent home and
/// «أبنائي» show the same.
List<Widget> childCards(AppLocalizations l, ParentHomeResponse data, DateTime today) => [
  if (data.children.isEmpty)
    KeyedSubtree(
      key: const Key('childrenEmpty'),
      child: EmptyState(
        key: const Key('noChildren'),
        icon: Icons.family_restroom_outlined,
        title: l.noChildrenTitle,
        message: l.noChildrenHint,
      ),
    ),
  for (final (i, c) in data.children.indexed) ...[
    if (i > 0) const SizedBox(height: AppSpace.md),
    _ChildCard(child: c, today: today),
  ],
];

/// The parent home: a small header with the person and the notifications,
/// one card per linked child and, when [showNotifications], the latest
/// notifications. `/children` shows the cards alone ([childCards]), under its
/// own large title.
class ParentHomeView extends ConsumerWidget {
  const ParentHomeView({super.key, required this.data, this.showNotifications = true});

  final ParentHomeResponse data;
  final bool showNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)().toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final auth = ref.watch(authControllerProvider).value;
    final notifications = data.latestNotifications.take(3).toList();
    return HomeScroll(
      onRefresh: () => refreshParentHome(ref),
      header: showNotifications
          ? HomeHeader(
              name: auth is SignedIn ? auth.me.displayName : '',
              subtitle: l.parentRoleLine,
              end: HomeBellButton(unread: data.unreadNotifications),
            )
          : null,
      children: [
        if (showNotifications) ...[homeHeaderGap, SectionHeader(title: l.parentHomeTitle)],
        ...childCards(l, data, today),
        if (showNotifications && notifications.isNotEmpty) ...[
          homeSectionGap,
          SectionHeader(
            title: l.parentLatestNotifications,
            actionLabel: l.seeAll,
            actionKey: const Key('notificationsSeeAll'),
            onAction: () => context.go('/notifications'),
          ),
          GroupedCard(
            discs: false,
            children: [
              for (final n in notifications)
                AppListRow(
                  key: Key('homeNotification-${n.id}'),
                  title: n.title,
                  subtitle: n.body,
                  trailing: StatusPill(label: _when(n.createdAt, today, l), tone: PillTone.muted),
                  onTap: () => context.go('/notifications'),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// «10:20» today, else the relative day.
  static String _when(DateTime at, DateTime today, AppLocalizations l) {
    final local = at.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    if (day == today) {
      String two(int n) => n.toString().padLeft(2, '0');
      return '${two(local.hour)}:${two(local.minute)}';
    }
    return formatRelativeDate(day, today, l);
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.child, required this.today});

  final ChildCardDto child;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.colors;
    final name = '${child.firstName} ${child.lastName}';
    final riwaya = child.riwaya == ChildCardDtoRiwayaEnum.HAFS ? l.riwayaHafs : l.riwayaWarsh;
    final className = child.className;
    final place = className == null || className.isEmpty
        ? l.childCardPlaceNoClass(child.institutionName, riwaya)
        : l.childCardPlace(child.institutionName, className, riwaya);
    final last = child.lastSessionDate;
    final rate = child.attendanceRate30d;
    final nextClass = child.nextClass;
    const hairline = Divider(height: 0);
    return Material(
      key: Key('childCard-${child.studentId}'),
      color: p.card,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardAll, side: p.cardSide),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('child-${child.studentId}'),
        onTap: () => context.push('/children/${child.studentId}'),
        overlayColor: WidgetStatePropertyAll(p.cardSoft),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, 0),
              child: Row(
                children: [
                  InitialAvatar(name),
                  const SizedBox(width: AppSpace.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.rowTitle.copyWith(color: p.ink),
                        ),
                        Text(
                          place,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.small.copyWith(color: p.inkSoft),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (nextClass != null)
              Padding(
                key: Key('nextClass-${child.studentId}'),
                padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.md, AppSpace.lg, 0),
                child: Row(
                  children: [
                    Icon(Icons.schedule, size: AppSize.iconSm, color: p.inkSoft),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        l.parentNextClass(occurrenceSummary(nextClass, today, l)),
                        style: AppType.rowText.copyWith(color: p.inkSoft),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(l.parentMemorized, style: AppType.rowTitle.copyWith(color: p.ink)),
                      ),
                      Expanded(
                        child: Text(
                          l.hizbOfTotal(formatHizb(child.hizbMemorized), child.hizbTotal),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: AppType.rowText.copyWith(color: p.inkSoft),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.sm),
                  AppProgressBar(value: child.percent.toDouble()),
                ],
              ),
            ),
            hairline,
            // The last new memorization on its own line: a Quranic range is
            // too long for half of the card.
            Padding(
              key: Key('lastNew-${child.studentId}'),
              padding: const EdgeInsets.all(AppSpace.lg),
              child: _Fact(
                label: l.parentLastNew,
                child: child.lastNew == null
                    ? _value(context, l.noValue)
                    : Text(
                        child.lastNew!.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: quranTextStyle(context, color: p.ink).merge(AppType.range),
                      ),
              ),
            ),
            hairline,
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Fact(
                      label: l.parentLastSession,
                      child: _value(context, last == null ? l.noValue : formatRelativeDate(dayOf(last), today, l)),
                    ),
                  ),
                  const SizedBox(width: AppSpace.lg),
                  Expanded(
                    child: _Fact(
                      label: l.parentAttendance,
                      child: _value(context, rate == null ? l.noValue : formatPercent(rate.toDouble(), l, decimals: 0)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _value(BuildContext context, String text) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppType.rowTitle.copyWith(color: context.colors.ink),
  );
}

/// A fact of the child card: its label over its value.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppType.rowText.copyWith(color: context.colors.inkSoft),
      ),
      child,
    ],
  );
}
