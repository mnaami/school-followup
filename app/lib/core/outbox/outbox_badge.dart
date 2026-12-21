import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../ui/tokens.dart';
import 'outbox_item.dart';
import 'outbox_providers.dart';
import 'outbox_store.dart';

/// Whether [OutboxBadge] shows: something waits, was refused or cannot be
/// read.
bool outboxBadgeShown(WidgetRef ref) {
  final snapshot = ref.watch(outboxProvider).value;
  final unreadable = (snapshot?.unreadable ?? 0) > 0 || (snapshot?.readFailed ?? false);
  return ref.watch(pendingCountProvider) > 0 || ref.watch(failedItemsProvider).isNotEmpty || unreadable;
}

/// App-bar action showing how many saves are still waiting to reach the
/// server. Hidden when nothing is pending or failed; turns to the error
/// colour when a save was refused. Tapping it opens the outbox sheet.
///
/// [onHeader]: on the home header's gradient, where the accent and the bad
/// red do not read by day. Waiting saves then show a light disc with digits of
/// the header's color; a refused save its bad red inside a light ring.
class OutboxBadge extends ConsumerWidget {
  const OutboxBadge({super.key, this.onHeader = false});

  final bool onHeader;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingCountProvider);
    final failed = ref.watch(failedItemsProvider).length;
    final snapshot = ref.watch(outboxProvider).value;
    final unreadable =
        (snapshot?.unreadable ?? 0) > 0 || (snapshot?.readFailed ?? false);
    if (!outboxBadgeShown(ref)) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    // The theme's scheme maps to the tokens (error = bad, primary = primary).
    final scheme = Theme.of(context).colorScheme;
    final warn = failed > 0 || unreadable;
    final label = Text(pending > 0 ? '$pending' : '!');
    final p = context.colors;
    final Widget badge;
    if (!onHeader) {
      badge = Badge(
        backgroundColor: warn ? scheme.error : scheme.primary,
        textColor: warn ? scheme.onError : scheme.onPrimary,
        label: label,
        child: _icon(warn),
      );
    } else if (!warn) {
      badge = Badge(backgroundColor: p.onHeader, textColor: p.headerFrom, label: label, child: _icon(warn));
    } else {
      // The ring is the badge's own pill; the red fill sits inside it.
      badge = Badge(
        backgroundColor: p.onHeader,
        textColor: scheme.onError,
        padding: const EdgeInsets.all(AppSize.badgeRing),
        largeSize: AppSize.badge + 2 * AppSize.badgeRing,
        label: Container(
          constraints: const BoxConstraints(minWidth: AppSize.badge, minHeight: AppSize.badge),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
          alignment: Alignment.center,
          decoration: ShapeDecoration(shape: const StadiumBorder(), color: scheme.error),
          child: label,
        ),
        child: _icon(warn),
      );
    }
    return IconButton(
      key: const Key('outboxBadge'),
      tooltip: warn ? l.outboxBadgeFailedTooltip : l.outboxBadgeTooltip,
      onPressed: () => showOutboxSheet(context),
      icon: badge,
    );
  }
}

Widget _icon(bool warn) => Icon(warn ? Icons.cloud_off_outlined : Icons.cloud_upload_outlined);

Future<void> showOutboxSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _OutboxSheet(),
    );

/// Arabic explanation of why the server refused a save (the server's own
/// English detail is kept in [OutboxItem.lastError] but never shown).
String outboxFailureMessage(OutboxItem item, AppLocalizations l) =>
    switch (item.lastStatus) {
      410 => l.outboxErrorGone,
      400 || 422 => l.outboxErrorInvalid,
      403 => l.outboxErrorForbidden,
      404 => l.outboxErrorNotFound,
      409 => l.outboxErrorConflict,
      _ => l.genericError,
    };

class _OutboxSheet extends ConsumerWidget {
  const _OutboxSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final snapshot = ref.watch(outboxProvider).value ?? const OutboxSnapshot();
    final items = snapshot.items;
    final pending = [
      for (final i in items)
        if (i.status != OutboxStatus.failed) i,
    ];
    final failed = [
      for (final i in items)
        if (i.status == OutboxStatus.failed) i,
    ];
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            0,
            AppSpace.lg,
            AppSpace.lg,
          ),
          children: [
            Text(
              l.outboxSheetTitle,
              style: AppType.barTitle.copyWith(color: context.colors.ink),
            ),
            const SizedBox(height: AppSpace.sm),
            if (snapshot.readFailed)
              _Warning(
                key: const Key('outboxReadFailed'),
                text: l.outboxReadFailed,
              ),
            if (snapshot.unreadable > 0)
              _Warning(
                key: const Key('outboxUnreadable'),
                text: l.outboxUnreadable(snapshot.unreadable),
              ),
            if (items.isEmpty &&
                snapshot.unreadable == 0 &&
                !snapshot.readFailed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.xl),
                child: Text(
                  l.outboxEmpty,
                  style: AppType.rowText.copyWith(
                    color: context.colors.inkMuted,
                  ),
                ),
              ),
            if (pending.isNotEmpty) ...[
              _Header(l.outboxPendingSection),
              for (final i in pending)
                ListTile(
                  key: Key('outboxItem-${i.sessionId}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    i.status == OutboxStatus.sending
                        ? Icons.sync
                        : Icons.schedule,
                    color: context.colors.inkSoft,
                  ),
                  title: Text(
                    _title(i, l),
                    style: AppType.rowTitleStrong.copyWith(
                      color: context.colors.ink,
                    ),
                  ),
                  subtitle: Text(
                    i.status == OutboxStatus.sending
                        ? l.outboxSending
                        : l.outboxWaiting,
                    style: AppType.small.copyWith(
                      color: context.colors.inkSoft,
                    ),
                  ),
                ),
            ],
            if (failed.isNotEmpty) ...[
              _Header(l.outboxFailedSection, color: context.colors.bad),
              for (final i in failed) _FailedTile(item: i),
            ],
          ],
        ),
      ),
    );
  }
}

String _title(OutboxItem i, AppLocalizations l) {
  if (i.label != null && i.label!.isNotEmpty) return i.label!;
  final t = i.updatedAt.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return l.outboxUntitled(
    '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}',
  );
}

class _Warning extends StatelessWidget {
  const _Warning({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: context.colors.badSoft,
        borderRadius: AppRadius.cardAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_outlined, color: context.colors.bad),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              text,
              style: AppType.rowText.copyWith(color: context.colors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text, {this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.md, bottom: AppSpace.xs),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: AppType.label.copyWith(color: color ?? context.colors.inkSoft),
      ),
    ),
  );
}

class _FailedTile extends ConsumerWidget {
  const _FailedTile({required this.item});

  final OutboxItem item;

  Future<void> _discard(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.outboxDiscardTitle),
        content: Text(l.outboxDiscardBody),
        actions: [
          TextButton(
            key: const Key('outboxDiscardNo'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            key: const Key('outboxDiscardYes'),
            style: TextButton.styleFrom(foregroundColor: ctx.colors.bad),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.outboxDiscardYes),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref
          .read(syncEngineProvider)
          .discard(item.sessionId, revision: item.revision);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Padding(
      key: Key('outboxItem-${item.sessionId}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: context.colors.bad),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  _title(item, l),
                  style: AppType.rowTitleStrong.copyWith(
                    color: context.colors.ink,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpace.xxl + AppSpace.xs,
              top: AppSpace.xs,
            ),
            child: Text(
              outboxFailureMessage(item, l),
              style: AppType.rowText.copyWith(color: context.colors.inkSoft),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                key: Key('outboxDiscard-${item.sessionId}'),
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.bad,
                  minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
                ),
                onPressed: () => unawaited(_discard(context, ref)),
                icon: const Icon(Icons.delete_outline),
                label: Text(l.outboxDiscard),
              ),
              const SizedBox(width: AppSpace.sm),
              FilledButton.tonalIcon(
                key: Key('outboxRetry-${item.sessionId}'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
                ),
                onPressed: () => unawaited(
                  ref.read(syncEngineProvider).retry(item.sessionId),
                ),
                icon: const Icon(Icons.refresh),
                label: Text(l.retry),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
