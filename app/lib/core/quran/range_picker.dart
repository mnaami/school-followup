import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';
import '../ui/tokens.dart';
import 'quran_structure.dart';
import 'range_formatter.dart';

/// Bottom sheet to adjust an ayah range by one [unit] at a time (or surah +
/// ayah in the custom tab). Returns `(from, to)` on confirm, `null` on cancel.
Future<(int, int)?> showRangePicker(
  BuildContext context, {
  required QuranStructure q,
  required TrackingUnit unit,
  required int from,
  required int to,
}) {
  return showModalBottomSheet<(int, int)>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _RangePickerSheet(q: q, unit: unit, from: from, to: to),
  );
}

/// Sorted first indexes of every unit of [unit]; `custom` behaves like `small`.
List<int> _unitStarts(QuranStructure q, TrackingUnit unit) {
  switch (unit) {
    case TrackingUnit.surah:
      return [for (final s in q.surahs) s.firstIdx];
    case TrackingUnit.juz:
      return [for (final d in q.divisions(DivisionKind.juz)) d.startIdx];
    case TrackingUnit.hizb:
      return [for (final d in q.divisions(DivisionKind.hizb)) d.startIdx];
    case TrackingUnit.small:
    case TrackingUnit.custom:
      return [for (final d in q.divisions(q.riwaya.smallDivision)) d.startIdx];
  }
}

class _RangePickerSheet extends StatefulWidget {
  const _RangePickerSheet({
    required this.q,
    required this.unit,
    required this.from,
    required this.to,
  });

  final QuranStructure q;
  final TrackingUnit unit;
  final int from;
  final int to;

  @override
  State<_RangePickerSheet> createState() => _RangePickerSheetState();
}

class _RangePickerSheetState extends State<_RangePickerSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this)
    ..addListener(() => setState(() {}));
  late final List<int> _starts = _unitStarts(widget.q, widget.unit);
  late int _from = widget.from.clamp(1, widget.q.ayahCount);
  late int _to = widget.to.clamp(_from, widget.q.ayahCount);
  late final _startAyah = TextEditingController(
    text: '${widget.q.refOf(_from).ayah}',
  );
  late final _endAyah = TextEditingController(
    text: '${widget.q.refOf(_to).ayah}',
  );
  bool _startAyahBad = false;
  bool _endAyahBad = false;

  QuranStructure get q => widget.q;

  @override
  void dispose() {
    _tabs.dispose();
    _startAyah.dispose();
    _endAyah.dispose();
    super.dispose();
  }

  // Unit end of the unit starting at _starts[i].
  int _endOf(int i) =>
      i + 1 < _starts.length ? _starts[i + 1] - 1 : q.ayahCount;

  // The four stepper targets; null when the move is not allowed.
  int? get _startMinus {
    for (var i = _starts.length - 1; i >= 0; i--) {
      if (_starts[i] < _from) return _starts[i];
    }
    return null;
  }

  int? get _startPlus {
    for (final s in _starts) {
      if (s > _from) return s <= _to ? s : null;
    }
    return null;
  }

  int? get _endPlus {
    for (var i = 0; i < _starts.length; i++) {
      if (_endOf(i) > _to) return _endOf(i);
    }
    return null;
  }

  int? get _endMinus {
    for (var i = _starts.length - 1; i >= 0; i--) {
      if (_endOf(i) < _to) return _endOf(i) >= _from ? _endOf(i) : null;
    }
    return null;
  }

  void _set(int from, int to, {bool syncStart = true, bool syncEnd = true}) {
    setState(() {
      _from = from;
      _to = to;
      if (syncStart) _startAyah.text = '${q.refOf(from).ayah}';
      if (syncEnd) _endAyah.text = '${q.refOf(to).ayah}';
      if (syncStart) _startAyahBad = false;
      if (syncEnd) _endAyahBad = false;
    });
  }

  void _setStart(int idx, {bool syncStart = true}) =>
      _set(idx, idx > _to ? idx : _to, syncStart: syncStart);

  void _setEnd(int idx, {bool syncEnd = true}) =>
      _set(idx < _from ? idx : _from, idx, syncEnd: syncEnd);

  void _typedAyah(bool isStart, String text) {
    final surah = q.surah(q.refOf(isStart ? _from : _to).surah);
    final ayah = int.tryParse(text);
    if (ayah == null || ayah < 1 || ayah > surah.ayahCount) {
      setState(() => isStart ? _startAyahBad = true : _endAyahBad = true);
      return;
    }
    setState(() => isStart ? _startAyahBad = false : _endAyahBad = false);
    final idx = q.indexOf(surah.number, ayah);
    if (isStart) {
      _setStart(idx, syncStart: false);
    } else {
      _setEnd(idx, syncEnd: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = RangeFormatter.format(q, widget.unit, _from, _to, l);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.rangePickerTitle,
                style: AppType.rowTitle.copyWith(fontWeight: FontWeight.w600, 
                  color: context.colors.ink,
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.sm,
                ),
                decoration: BoxDecoration(
                  color: context.colors.accentSoft,
                  borderRadius: AppRadius.cardAll,
                ),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    label,
                    key: const Key('range-label'),
                    textAlign: TextAlign.center,
                    style: quranTextStyle(
                      context,
                      color: context.colors.onAccentSoft,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              TabBar(
                controller: _tabs,
                tabs: [
                  Tab(key: const Key('tab-units'), text: l.rangeTabUnits),
                  Tab(key: const Key('tab-custom'), text: l.rangeTabCustom),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              if (_tabs.index == 0) ..._unitsTab(l) else ..._customTab(l),
              const SizedBox(height: AppSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('range-cancel'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(AppSize.minTouch),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l.cancel),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: FilledButton(
                      key: const Key('range-confirm'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(AppSize.minTouch),
                      ),
                      onPressed: _startAyahBad || _endAyahBad
                          ? null
                          : () => Navigator.of(context).pop((_from, _to)),
                      child: Text(l.rangeConfirm),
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

  List<Widget> _unitsTab(AppLocalizations l) => [
    _stepperRow(
      title: l.rangeStartLabel,
      idx: _from,
      keyPrefix: 'start',
      minusTooltip: l.rangeExtendStart,
      onMinus: _startMinus == null ? null : () => _setStart(_startMinus!),
      plusTooltip: l.rangeShrinkStart,
      onPlus: _startPlus == null ? null : () => _setStart(_startPlus!),
    ),
    const SizedBox(height: AppSpace.sm),
    _stepperRow(
      title: l.rangeEndLabel,
      idx: _to,
      keyPrefix: 'end',
      minusTooltip: l.rangeShrinkEnd,
      onMinus: _endMinus == null ? null : () => _setEnd(_endMinus!),
      plusTooltip: l.rangeExtendEnd,
      onPlus: _endPlus == null ? null : () => _setEnd(_endPlus!),
    ),
  ];

  Widget _stepperRow({
    required String title,
    required int idx,
    required String keyPrefix,
    required String minusTooltip,
    required VoidCallback? onMinus,
    required String plusTooltip,
    required VoidCallback? onPlus,
  }) {
    final ref = q.refOf(idx);
    const size = Size(AppSize.minTouch, AppSize.minTouch);
    return Row(
      children: [
        SizedBox(
          width: AppSize.stepperLabel,
          child: Text(
            title,
            style: AppType.label.copyWith(color: context.colors.inkSoft),
          ),
        ),
        IconButton.filledTonal(
          key: Key('$keyPrefix-minus'),
          tooltip: minusTooltip,
          style: IconButton.styleFrom(minimumSize: size),
          onPressed: onMinus,
          icon: const Icon(Icons.remove),
        ),
        Expanded(
          child: Text(
            '${surahName(q.surah(ref.surah), AppLocalizations.of(context))} ${ref.ayah}',
            key: Key('$keyPrefix-value'),
            textAlign: TextAlign.center,
            style: AppType.rowTitle.copyWith(color: context.colors.ink),
          ),
        ),
        IconButton.filledTonal(
          key: Key('$keyPrefix-plus'),
          tooltip: plusTooltip,
          style: IconButton.styleFrom(minimumSize: size),
          onPressed: onPlus,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  List<Widget> _customTab(AppLocalizations l) => [
    _customRow(
      title: l.rangeStartLabel,
      keyPrefix: 'start',
      idx: _from,
      controller: _startAyah,
      bad: _startAyahBad,
      onSurah: (n) => _setStart(q.surah(n).firstIdx),
      onAyah: (t) => _typedAyah(true, t),
      l: l,
    ),
    const SizedBox(height: AppSpace.md),
    _customRow(
      title: l.rangeEndLabel,
      keyPrefix: 'end',
      idx: _to,
      controller: _endAyah,
      bad: _endAyahBad,
      onSurah: (n) => _setEnd(q.surah(n).lastIdx),
      onAyah: (t) => _typedAyah(false, t),
      l: l,
    ),
  ];

  Widget _customRow({
    required String title,
    required String keyPrefix,
    required int idx,
    required TextEditingController controller,
    required bool bad,
    required ValueChanged<int> onSurah,
    required ValueChanged<String> onAyah,
    required AppLocalizations l,
  }) {
    final surah = q.refOf(idx).surah;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<int>(
            key: Key('$keyPrefix-surah'),
            initialValue: surah,
            isExpanded: true,
            decoration: InputDecoration(labelText: '$title – ${l.surahLabel}'),
            items: [
              for (final s in q.surahs)
                DropdownMenuItem(
                  value: s.number,
                  child: Text(
                    '${s.number}. ${surahName(s, l)}',
                    style: TextStyle(fontFamily: labelFontFamily(context)),
                  ),
                ),
            ],
            onChanged: (n) {
              if (n != null) onSurah(n);
            },
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          flex: 2,
          child: TextField(
            key: Key('$keyPrefix-ayah'),
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l.ayahLabel,
              errorText: bad ? l.ayahInvalid : null,
            ),
            onChanged: onAyah,
          ),
        ),
      ],
    );
  }
}
