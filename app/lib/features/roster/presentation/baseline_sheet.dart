import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/quran/quran_repository.dart';
import '../../../core/quran/quran_structure.dart';
import '../../../core/quran/range_formatter.dart';
import '../../../core/quran/range_picker.dart';
import '../../../core/ui/submit_button.dart';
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
  DateTime _date = DateUtils.dateOnly(DateTime.now());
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
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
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
            _ranges,
            isoDate(_date),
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
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.baselineTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text('${widget.student.firstName} ${widget.student.lastName}'),
            const SizedBox(height: 8),
            Text(
              l.baselineReplaceNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            if (_ranges.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l.baselineEmpty),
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
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: _add,
              icon: const Icon(Icons.add),
              label: Text(l.baselineAddRange),
            ),
            ListTile(
              key: const Key('baselineDate'),
              leading: const Icon(Icons.event),
              title: Text(l.baselineDateLabel),
              subtitle: Text(isoDate(_date)),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            FormErrorText(_error),
            SubmitButton(
              key: const Key('baselineSave'),
              label: l.save,
              loading: _busy,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
