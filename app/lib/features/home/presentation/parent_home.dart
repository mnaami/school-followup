import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../../../core/time/institution_today.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/format_date.dart';
import '../../../core/ui/format_number.dart';
import '../../../core/ui/format_percent.dart';
import '../../../core/ui/format_slot.dart';
import '../../../core/ui/initial_avatar.dart';
import '../../../core/ui/progress_bars.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../data/home_repository.dart';
import 'home_layout.dart';

/// The parent home: one card per linked child and, when [showNotifications],
/// the header and the latest notifications. `/children` shows it without
/// them, under its own app bar.
class ParentHomeView extends ConsumerWidget {
  const ParentHomeView({super.key, required this.data, this.showNotifications = true});

  final ParentHomeResponse data;
  final bool showNotifications;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(parentHomeProvider);
    try {
      await ref.read(parentHomeProvider.future);
    } catch (_) {
      // the page shows the error state itself
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)().toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final notifications = data.latestNotifications.take(3).toList();
    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          if (showNotifications) ...[
            HomeHeader(overline: l.parentRoleLine, title: l.parentHomeTitle),
            const SizedBox(height: AppSpace.lg),
          ],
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
          for (final c in data.children) ...[_ChildCard(child: c, today: today), const SizedBox(height: AppSpace.md)],
          if (showNotifications && notifications.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            SectionHeader(
              title: l.parentLatestNotifications,
              actionLabel: l.seeAll,
              actionKey: const Key('notificationsSeeAll'),
              onAction: () => context.go('/notifications'),
            ),
            for (final n in notifications) ...[
              homeRowGap,
              AppListRow(
                key: Key('homeNotification-${n.id}'),
                title: n.title,
                subtitle: n.body,
                trailing: StatusPill(label: _when(n.createdAt, today, l), tone: PillTone.muted),
                onTap: () => context.go('/notifications'),
              ),
            ],
          ],
        ],
      ),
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
    final name = '${child.firstName} ${child.lastName}';
    final riwaya = child.riwaya == ChildCardDtoRiwayaEnum.HAFS ? l.riwayaHafs : l.riwayaWarsh;
    final className = child.className;
    final place = className == null || className.isEmpty
        ? l.childCardPlaceNoClass(child.institutionName, riwaya)
        : l.childCardPlace(child.institutionName, className, riwaya);
    final last = child.lastSessionDate;
    final rate = child.attendanceRate30d;
    final nextClass = child.nextClass;
    return Card(
      key: Key('childCard-${child.studentId}'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('child-${child.studentId}'),
        onTap: () => context.push('/children/${child.studentId}'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  InitialAvatar(name),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.titleMedium.copyWith(color: AppColors.textPrimary),
                        ),
                        Text(
                          place,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (nextClass != null) ...[
                const SizedBox(height: AppSpace.sm),
                Row(
                  key: Key('nextClass-${child.studentId}'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.schedule, size: AppSize.iconSm, color: AppColors.textSecondary),
                    ),
                    const SizedBox(width: AppSpace.xs),
                    Expanded(
                      child: Text(
                        l.parentNextClass(occurrenceSummary(nextClass, today, l)),
                        style: AppType.bodySmall.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpace.md),
              Row(
                children: [
                  Expanded(
                    child: Text(l.parentMemorized, style: AppType.bodySmall.copyWith(color: AppColors.textSecondary)),
                  ),
                  Flexible(
                    child: Text(
                      l.hizbOfTotal(formatHizb(child.hizbMemorized), child.hizbTotal),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.labelLarge.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.sm),
              AppProgressBar(value: child.percent.toDouble()),
              const SizedBox(height: AppSpace.md),
              // The last new memorization on its own line: a Quranic range is
              // too long for a third of the card.
              _Mini(
                key: Key('lastNew-${child.studentId}'),
                label: l.parentLastNew,
                child: child.lastNew == null
                    ? _value(l.noValue)
                    : Text(
                        child.lastNew!.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: quranTextStyle(context).merge(AppType.quranLabel),
                      ),
              ),
              const SizedBox(height: AppSpace.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Mini(
                      label: l.parentLastSession,
                      child: _value(last == null ? l.noValue : formatRelativeDate(dayOf(last), today, l)),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: _Mini(
                      label: l.parentAttendance,
                      child: _value(rate == null ? l.noValue : formatPercent(rate.toDouble(), l, decimals: 0)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _value(String text) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppType.labelLarge.copyWith(color: AppColors.textPrimary),
  );
}

class _Mini extends StatelessWidget {
  const _Mini({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.sm),
      decoration: const BoxDecoration(color: AppColors.surfaceMuted, borderRadius: AppRadius.inputAll),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.labelMedium.copyWith(color: AppColors.textSecondary),
          ),
          child,
        ],
      ),
    );
  }
}
