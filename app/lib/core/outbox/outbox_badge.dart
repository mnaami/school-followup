import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import 'outbox_item.dart';
import 'outbox_providers.dart';
import 'outbox_store.dart';

/// App-bar action showing how many saves are still waiting to reach the
/// server. Hidden when nothing is pending or failed; turns to the error
/// colour when a save was refused. Tapping it opens the outbox sheet.
class OutboxBadge extends ConsumerWidget {
  const OutboxBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingCountProvider);
    final failed = ref.watch(failedItemsProvider).length;
    final snapshot = ref.watch(outboxProvider).value;
    final unreadable = (snapshot?.unreadable ?? 0) > 0 || (snapshot?.readFailed ?? false);
    if (pending == 0 && failed == 0 && !unreadable) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final warn = failed > 0 || unreadable;
    return IconButton(
      key: const Key('outboxBadge'),
      tooltip: warn ? l.outboxBadgeFailedTooltip : l.outboxBadgeTooltip,
      onPressed: () => showOutboxSheet(context),
      icon: Badge(
        backgroundColor: warn ? scheme.error : scheme.primary,
        textColor: warn ? scheme.onError : scheme.onPrimary,
        label: Text(pending > 0 ? '$pending' : '!'),
        child: Icon(warn ? Icons.cloud_off_outlined : Icons.cloud_upload_outlined),
      ),
    );
  }
}

Future<void> showOutboxSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _OutboxSheet(),
    );

/// Arabic explanation of why the server refused a save (the server's own
/// English detail is kept in [OutboxItem.lastError] but never shown).
String outboxFailureMessage(OutboxItem item, AppLocalizations l) => switch (item.lastStatus) {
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
    final pending = [for (final i in items) if (i.status != OutboxStatus.failed) i];
    final failed = [for (final i in items) if (i.status == OutboxStatus.failed) i];
    final theme = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(l.outboxSheetTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            if (snapshot.readFailed)
              _Warning(key: const Key('outboxReadFailed'), text: l.outboxReadFailed),
            if (snapshot.unreadable > 0)
              _Warning(key: const Key('outboxUnreadable'), text: l.outboxUnreadable(snapshot.unreadable)),
            if (items.isEmpty && snapshot.unreadable == 0 && !snapshot.readFailed) Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Text(l.outboxEmpty)),
            if (pending.isNotEmpty) ...[
              _Header(l.outboxPendingSection),
              for (final i in pending)
                ListTile(
                  key: Key('outboxItem-${i.sessionId}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(i.status == OutboxStatus.sending ? Icons.sync : Icons.schedule),
                  title: Text(_title(i, l)),
                  subtitle: Text(i.status == OutboxStatus.sending ? l.outboxSending : l.outboxWaiting),
                ),
            ],
            if (failed.isNotEmpty) ...[
              _Header(l.outboxFailedSection, color: theme.colorScheme.error),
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
  return l.outboxUntitled('${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}');
}

class _Warning extends StatelessWidget {
  const _Warning({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_outlined, color: scheme.error),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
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
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color)),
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
            style: TextButton.styleFrom(foregroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.outboxDiscardYes),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(syncEngineProvider).discard(item.sessionId, revision: item.revision);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      key: Key('outboxItem-${item.sessionId}'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: scheme.error),
              const SizedBox(width: 12),
              Expanded(child: Text(_title(item, l), style: Theme.of(context).textTheme.titleMedium)),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 36, top: 4),
            child: Text(outboxFailureMessage(item, l)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                key: Key('outboxDiscard-${item.sessionId}'),
                style: TextButton.styleFrom(foregroundColor: scheme.error, minimumSize: const Size(48, 48)),
                onPressed: () => unawaited(_discard(context, ref)),
                icon: const Icon(Icons.delete_outline),
                label: Text(l.outboxDiscard),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                key: Key('outboxRetry-${item.sessionId}'),
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => unawaited(ref.read(syncEngineProvider).retry(item.sessionId)),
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
