import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/quran/quran_repository.dart';
import '../../../core/quran/quran_structure.dart';
import '../../../core/quran/range_formatter.dart';
import '../../../core/quran/range_picker.dart';
import '../../../core/time/institution_today.dart';
import '../../../core/ui/submit_button.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_scaffold.dart' show FormErrorText;
import '../data/roster_errors.dart';
import '../data/roster_repository.dart';

Future<void> showBaselineSheet(
  BuildContext context, {
  required String iid,
  required StudentResponse student,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => BaselineSheet(iid: iid, student: student),
  );
}

/// The unit range the picker opens on: the first surah / division.
(int, int) firstUnitRange(QuranStructure q, TrackingUnit unit) {
  switch (unit) {
    case TrackingUnit.surah:
      return (q.surahs.first.firstIdx, q.surahs.first.lastIdx);
    case TrackingUnit.juz:
      final d = q.divisions(DivisionKind.juz).first;
      return (d.startIdx, d.endIdx);
    case TrackingUnit.hizb:
      final d = q.divisions(DivisionKind.hizb).first;
      return (d.startIdx, d.endIdx);
    case TrackingUnit.small:
    case TrackingUnit.custom:
      final d = q.divisions(q.riwaya.smallDivision).first;
      return (d.startIdx, d.endIdx);
  }
}

class BaselineSheet extends ConsumerStatefulWidget {
  const BaselineSheet({super.key, required this.iid, required this.student});

  final String iid;
  final StudentResponse student;

  @override
  ConsumerState<BaselineSheet> createState() => _BaselineSheetState();
}

class _BaselineSheetState extends ConsumerState<BaselineSheet> {
  final List<(int, int)> _ranges = [];
  QuranStructure? _q;
  DateTime? _picked;

  /// The chosen date, defaulting to today in the institution's time zone.
  DateTime? get _date =>
      _picked ?? ref.read(institutionTodayProvider(widget.iid)).value;
  bool _busy = false;
  String? _error;

  late final TrackingUnit _unit = TrackingUnit.parse(
    widget.student.trackingUnit.name,
  );
  late final Riwaya _riwaya = Riwaya.parse(widget.student.effectiveRiwaya.name);

  Future<void> _add() async {
    final l = AppLocalizations.of(context);
    try {
      final QuranStructure q = await ref.read(
        quranStructureProvider(_riwaya).future,
      );
      _q = q;
      if (!mounted) return;
      final (from, to) = firstUnitRange(q, _unit);
      final picked = await showRangePicker(
        context,
        q: q,
        unit: _unit,
        from: from,
        to: to,
      );
      if (picked != null && mounted) setState(() => _ranges.add(picked));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.quranLoadFailed)));
    }
  }

  Future<void> _pickDate() async {
    final today = await ref.read(institutionTodayProvider(widget.iid).future);
    if (!mounted) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date == null || _date!.isAfter(today) ? today : _date!,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked != null) setState(() => _picked = picked);
  }

  Future<void> _save() => _submit(_ranges);

  Future<void> _clear() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.clearBaselineTitle),
        content: Text(l.clearBaselineBody),
        actions: [
          TextButton(
            key: const Key('clearNo'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('clearYes'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.clearBaselineYes),
          ),
        ],
      ),
    );
    if (ok == true) await _submit(const []);
  }

  Future<void> _submit(List<(int, int)> ranges) async {
    final l = AppLocalizations.of(context);
    final date = _date;
    if (date == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(rosterRepositoryProvider)
          .replaceBaseline(
            widget.iid,
            widget.student.id,
            ranges,
            isoDate(date),
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error = mapRosterProblem(
          e,
          l,
          forbidden: l.errBaselineForbidden,
        ).general,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.watch(
      institutionTodayProvider(widget.iid),
    ); // rebuild once today is known
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.lg,
          0,
          AppSpace.lg,
          AppSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.baselineTitle,
              style: AppType.titleLarge.copyWith(color: AppColors.textPrimary),
            ),
            Text(
              '${widget.student.firstName} ${widget.student.lastName}',
              style: AppType.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              l.baselineReplaceNote,
              style: AppType.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.sm),
            if (_ranges.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
                child: Text(
                  l.baselineEmpty,
                  style: AppType.bodyMedium.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            for (var i = 0; i < _ranges.length; i++)
              ListTile(
                key: Key('baselineRange-$i'),
                title: Text(
                  RangeFormatter.format(
                    _q!,
                    _unit,
                    _ranges[i].$1,
                    _ranges[i].$2,
                    l,
                  ),
                ),
                trailing: IconButton(
                  key: Key('baselineRemove-$i'),
                  tooltip: l.removeRange,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => setState(() => _ranges.removeAt(i)),
                ),
              ),
            OutlinedButton.icon(
              key: const Key('baselineAdd'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
              ),
              onPressed: _add,
              icon: const Icon(Icons.add),
              label: Text(l.baselineAddRange),
            ),
            ListTile(
              key: const Key('baselineDate'),
              leading: const Icon(Icons.event, color: AppColors.textSecondary),
              title: Text(l.baselineDateLabel),
              subtitle: _date == null ? null : Text(isoDate(_date!)),
              onTap: _pickDate,
            ),
            const SizedBox(height: AppSpace.sm),
            FormErrorText(_error),
            SubmitButton(
              key: const Key('baselineSave'),
              label: l.save,
              loading: _busy,
              onPressed: _ranges.isEmpty || _date == null ? null : _save,
            ),
            TextButton(
              key: const Key('baselineClear'),
              style: TextButton.styleFrom(
                minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
                foregroundColor: AppColors.bad,
              ),
              onPressed: _busy || _date == null ? null : _clear,
              child: Text(l.clearBaseline),
            ),
          ],
        ),
      ),
    );
  }
}
