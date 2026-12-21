import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/form_card.dart';
import '../../../core/ui/format_date.dart';
import '../../../core/ui/format_slot.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/schedule_draft.dart';
import 'schedule_sheet.dart';

/// «مواعيد الحلقة»: the weekly slots, Sunday first, with the hours of their
/// next occurrence. Without slots only those who [mayEdit] see the card.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({super.key, required this.iid, required this.group, required this.mayEdit});

  final String iid;
  final ClassResponse group;

  /// An admin of the institution: «تعديل», «إضافة» and the wilaya hint.
  final bool mayEdit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final slots = fromSunday(group.schedule);
    if (slots.isEmpty && !mayEdit) return const SizedBox.shrink();
    final secondary = AppType.bodyMedium.copyWith(color: AppColors.textSecondary);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.md, 0, AppSpace.md, AppSpace.md),
      child: FormCard(
        key: const Key('scheduleCard'),
        children: [
          SectionHeader(
            title: l.scheduleTitle,
            actionKey: const Key('scheduleEdit'),
            actionLabel: !mayEdit
                ? null
                : slots.isEmpty
                ? l.scheduleAdd
                : l.scheduleEdit,
            onAction: () => showScheduleSheet(context, iid: iid, group: group),
          ),
          if (slots.isEmpty) Text(l.scheduleNone, style: secondary),
          for (final (i, s) in slots.indexed) _SlotRow(key: Key('scheduleSlot-$i'), slot: s),
          // The slots already say it: a prayer has no hour without a wilaya.
          if (mayEdit && slots.any((s) => slotMissesHours(s.start, s.startsAt, s.end, s.endsAt)))
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('scheduleNeedsWilaya'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
                  padding: EdgeInsets.zero,
                ),
                onPressed: () => context.push('/i/$iid/settings'),
                icon: const Icon(Icons.place_outlined, size: AppSize.iconSm),
                label: Text(l.scheduleNeedsWilaya),
              ),
            ),
        ],
      ),
    );
  }
}

/// The day, then when, then the hours: on the next line when they do not fit.
class _SlotRow extends StatelessWidget {
  const _SlotRow({super.key, required this.slot});

  final ScheduledSlotDto slot;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hours = slotHours(slot.start, slot.startsAt, slot.end, slot.endsAt, l);
    // The day column grows with the text size.
    final dayWidth = MediaQuery.textScalerOf(context).scale(AppSize.weekdayLabel);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: dayWidth,
              child: Text(
                weekdayLabel(slot.weekday, l),
                style: AppType.labelLarge.copyWith(color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpace.sm,
                children: [
                  Text(
                    slotLine(slot.start, slot.end, l),
                    style: AppType.bodyMedium.copyWith(color: AppColors.textPrimary),
                  ),
                  if (hours != null)
                    Text(hours, style: AppType.bodyMedium.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
