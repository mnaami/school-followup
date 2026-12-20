import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/outbox/outbox_badge.dart';
import '../../../core/ui/problem_mapper.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../../roster/data/roster_repository.dart' show isoDate;
import 'record_session_controller.dart';
import 'student_row.dart';
import '../../../core/ui/app_back_button.dart';

/// Records one session of class [cid]: attendance, NEW and REVISION ranges
/// with a one-tap rating, notes. "حفظ" queues the session in the outbox and
/// stays here; leaving with unsaved changes asks first.
class RecordSessionPage extends ConsumerWidget {
  const RecordSessionPage({super.key, required this.iid, required this.cid});

  final String iid;
  final String cid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = recordSessionProvider(iid, cid);
    final (ready, error) = ref.watch(provider.select((a) => (a.hasValue, a.hasValue ? null : a.error)));
    if (!ready) {
      final l = AppLocalizations.of(context);
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton(), title: Text(l.recordTitle)),
        body: error == null
            ? const Center(child: CircularProgressIndicator())
            : LoadError(error: error, onRetry: () => ref.invalidate(provider)),
      );
    }
    return _UnsavedGuard(
      iid: iid,
      cid: cid,
      child: Scaffold(
        key: const Key('recordPage'),
        appBar: _RecordAppBar(iid: iid, cid: cid),
        body: _RecordBody(iid: iid, cid: cid),
      ),
    );
  }
}

/// Asks before throwing away unsaved changes. True to go ahead.
Future<bool> _confirmDiscard(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.recordUnsavedTitle),
      content: Text(l.recordUnsavedBody),
      actions: [
        TextButton(
          key: const Key('unsavedStay'),
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.recordUnsavedStay),
        ),
        TextButton(
          key: const Key('unsavedDiscard'),
          style: TextButton.styleFrom(foregroundColor: Theme.of(ctx).colorScheme.error),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.recordUnsavedDiscard),
        ),
      ],
    ),
  );
  return ok ?? false;
}

bool _dirty(WidgetRef ref, String iid, String cid) => ref.read(recordSessionProvider(iid, cid)).value?.dirty ?? false;

class _UnsavedGuard extends ConsumerWidget {
  const _UnsavedGuard({required this.iid, required this.cid, required this.child});

  final String iid;
  final String cid;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dirty = ref.watch(recordSessionProvider(iid, cid).select((a) => a.value?.dirty ?? false));
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard(context) && context.mounted) popOrGoHome(context);
      },
      child: child,
    );
  }
}

class _RecordAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const _RecordAppBar({required this.iid, required this.cid});

  final String iid;
  final String cid;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 56);

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final provider = recordSessionProvider(iid, cid);
    final s = ref.read(provider).value;
    if (s == null) return;
    final label = l.recordHeader(s.className ?? l.recordTitle, s.subject?.nameAr ?? '', isoDate(s.date));
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await ref.read(provider.notifier).save(label: label);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        key: Key(outcome == SaveOutcome.saved ? 'recordSaved' : 'recordSaveError'),
        content: Text(switch (outcome) {
          SaveOutcome.saved => l.recordSaved,
          SaveOutcome.signedOut => l.recordSaveSignedOut,
          SaveOutcome.failed => l.recordSaveFailed,
        }),
      ));
  }

  Future<void> _select(BuildContext context, WidgetRef ref, {String? subjectId, DateTime? date}) async {
    if (_dirty(ref, iid, cid) && !await _confirmDiscard(context)) return;
    await ref.read(recordSessionProvider(iid, cid).notifier).select(subjectId: subjectId, date: date);
  }

  Future<void> _pickDate(BuildContext context, WidgetRef ref, DateTime current, DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today, // the server refuses future dates
    );
    if (picked == null || picked == current || !context.mounted) return;
    await _select(context, ref, date: picked);
  }

  Future<void> _editSessionNote(BuildContext context, WidgetRef ref) async {
    final provider = recordSessionProvider(iid, cid);
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _SessionNoteDialog(initial: ref.read(provider).value?.draft?.note),
    );
    if (note != null) ref.read(provider.notifier).setSessionNote(note);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final (className, subjects, subjectId, date, today, saving, canSave) = ref.watch(
      recordSessionProvider(iid, cid).select((a) {
        final s = a.value!;
        return (s.className, s.subjects, s.subjectId, s.date, s.today, s.saving, s.draft != null && !s.loading);
      }),
    );
    return AppBar(
      leading: const AppBackButton(),
      title: Text(className ?? l.recordTitle),
      actions: [
        const OutboxBadge(),
        PopupMenuButton<void>(
          key: const Key('recordMenu'),
          enabled: canSave,
          itemBuilder: (_) => [
            PopupMenuItem(
              key: const Key('menuSessionNote'),
              onTap: () => unawaited(_editSessionNote(context, ref)),
              child: Text(l.recordSessionNote),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: FilledButton(
            key: const Key('recordSave'),
            style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: canSave && !saving ? () => unawaited(_save(context, ref)) : null,
            child: Text(l.save),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const Key('recordSubject'),
                    isExpanded: true,
                    value: subjects.any((s) => s.id == subjectId) ? subjectId : null,
                    hint: Text(l.recordSubject),
                    items: [
                      for (final s in subjects) DropdownMenuItem(value: s.id, child: Text(s.nameAr)),
                    ],
                    // Not while saving: the save must finish for the draft it started with.
                    onChanged: saving
                        ? null
                        : (id) {
                            if (id != null && id != subjectId) unawaited(_select(context, ref, subjectId: id));
                          },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                key: const Key('recordDate'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: saving ? null : () => unawaited(_pickDate(context, ref, date, today)),
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(isoDate(date), semanticsLabel: '${l.recordDate} ${isoDate(date)}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Owns its controller, so it outlives the dialog's closing animation.
class _SessionNoteDialog extends StatefulWidget {
  const _SessionNoteDialog({this.initial});

  final String? initial;

  @override
  State<_SessionNoteDialog> createState() => _SessionNoteDialogState();
}

class _SessionNoteDialogState extends State<_SessionNoteDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.recordSessionNote),
      content: TextField(
        key: const Key('sessionNote'),
        controller: _controller,
        autofocus: true,
        maxLines: 4,
        minLines: 2,
        maxLength: maxNoteLength,
        decoration: InputDecoration(hintText: l.recordSessionNoteHint, border: const OutlineInputBorder()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          key: const Key('sessionNoteSave'),
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l.save),
        ),
      ],
    );
  }
}

class _RecordBody extends ConsumerWidget {
  const _RecordBody({required this.iid, required this.cid});

  final String iid;
  final String cid;

  String _templateError(Object e, AppLocalizations l) {
    if (e is DioException) {
      switch (e.response?.statusCode) {
        case 403:
          return l.recordForbidden;
        case 400:
          final detail = e.response?.data is Map ? '${(e.response!.data as Map)['detail']}' : '';
          if (detail.toLowerCase().contains('future')) return l.errFutureDate;
      }
    }
    return mapProblem(e, l).general ?? l.genericError;
  }

  Future<void> _openExisting(BuildContext context, WidgetRef ref) async {
    if (_dirty(ref, iid, cid) && !await _confirmDiscard(context)) return;
    final ok = await ref.read(recordSessionProvider(iid, cid).notifier).openExisting();
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).recordOpenFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final provider = recordSessionProvider(iid, cid);
    final (loading, error, order, quran, levels, hasExisting, dropped) = ref.watch(provider.select((a) {
      final s = a.value!;
      final d = s.draft;
      return (s.loading, s.error, d?.order, d?.quran ?? true, s.levels, s.existing.isNotEmpty, d?.droppedLines.length ?? 0);
    }));
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) {
      return Center(
        key: const Key('templateError'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_templateError(error, l), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('retry'),
                onPressed: () => unawaited(ref.read(provider.notifier).retryTemplate()),
                child: Text(l.retry),
              ),
            ],
          ),
        ),
      );
    }
    final ids = order ?? const <String>[];
    return Column(
      children: [
        if (hasExisting)
          Material(
            key: const Key('existingBanner'),
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 4),
              child: Row(
                children: [
                  const Icon(Icons.history),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l.recordExistingBanner)),
                  TextButton(
                    key: const Key('openExisting'),
                    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                    onPressed: () => unawaited(_openExisting(context, ref)),
                    child: Text(l.recordOpenExisting),
                  ),
                ],
              ),
            ),
          ),
        if (dropped > 0)
          Padding(
            key: const Key('droppedStudents'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(l.recordDroppedStudents(dropped))),
              ],
            ),
          ),
        Expanded(
          child: ids.isEmpty
              ? Center(child: Text(l.recordNoStudents, key: const Key('recordNoStudents')))
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 24),
                  itemCount: ids.length,
                  itemBuilder: (_, i) => StudentRow(
                    key: ValueKey(ids[i]),
                    iid: iid,
                    cid: cid,
                    sid: ids[i],
                    quran: quran,
                    levels: levels,
                  ),
                ),
        ),
      ],
    );
  }
}
