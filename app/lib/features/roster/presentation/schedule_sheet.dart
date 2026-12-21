import 'package:api_client/api_client.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart' show kMinFlingVelocity;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart' show uiFontFamily;
import '../../../core/ui/confirm_discard.dart';
import '../../../core/ui/format_date.dart';
import '../../../core/ui/format_slot.dart';
import '../../../core/ui/submit_button.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_scaffold.dart' show FormErrorText;
import '../data/roster_errors.dart';
import '../data/schedule_repository.dart';
import '../domain/schedule_draft.dart';

Future<void> showScheduleSheet(BuildContext context, {required String iid, required ClassResponse group}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // The built-in drag closes the sheet without asking the PopScope, so the
    // sheet handles the swipe itself.
    enableDrag: false,
    builder: (_) => ScheduleSheet(iid: iid, group: group),
  );
}

/// Edits the weekly slots of a class; one «حفظ» stores the whole list.
class ScheduleSheet extends ConsumerStatefulWidget {
  const ScheduleSheet({super.key, required this.iid, required this.group});

  final String iid;
  final ClassResponse group;

  @override
  ConsumerState<ScheduleSheet> createState() => _ScheduleSheetState();
}

/// A slot being edited; the key keeps its fields its own when others go.
typedef _Draft = ({GlobalKey key, SlotDto slot});

class _ScheduleSheetState extends ConsumerState<ScheduleSheet> {
  late final List<SlotDto> _initial = [
    for (final s in fromSunday(widget.group.schedule)) makeSlot(s.weekday, s.start, s.end),
  ];
  late final List<_Draft> _drafts = [for (final s in _initial) (key: GlobalKey(), slot: s)];
  bool _busy = false;
  String? _error;

  List<SlotDto> get _slots => [for (final d in _drafts) d.slot];
  bool get _dirty => !listEquals(_slots, _initial);

  void _show(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = key.currentContext;
      if (target != null && target.mounted) {
        Scrollable.ensureVisible(target, duration: kThemeAnimationDuration);
      }
    });
  }

  void _add() {
    final draft = (key: GlobalKey(), slot: newSlot(_slots));
    setState(() => _drafts.add(draft));
    _show(draft.key);
  }

  void _change(int i, SlotDto slot) => setState(() => _drafts[i] = (key: _drafts[i].key, slot: slot));

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final wrong = slotProblems(_slots).indexWhere((p) => p != null);
    if (wrong >= 0) {
      _show(_drafts[wrong].key); // its message is already on the slot
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(scheduleRepositoryProvider).setClassSchedule(widget.iid, widget.group.id, _slots);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = mapRosterProblem(e, l).general);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _askThenClose() async {
    if (_busy) return; // the answer of the server decides
    final l = AppLocalizations.of(context);
    final leave = await confirmDiscard(context, body: l.scheduleUnsavedBody, stay: l.scheduleUnsavedStay);
    if (leave && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final problems = slotProblems(_slots);
    final full = _drafts.length >= maxSlots;
    return PopScope(
      canPop: !_dirty && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askThenClose();
      },
      child: GestureDetector(
        excludeFromSemantics: true,
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) > kMinFlingVelocity) Navigator.of(context).maybePop();
        },
        child: SafeArea(
          key: const Key('scheduleSheet'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Handle(),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: AppSpace.lg, end: AppSpace.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l.scheduleTitle,
                          style: AppType.titleLarge.copyWith(color: AppColors.textPrimary),
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('scheduleClose'),
                      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                      icon: const Icon(Icons.close),
                      onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: AbsorbPointer(
                  absorbing: _busy,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.sm, AppSpace.lg, AppSpace.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_drafts.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
                            child: Text(
                              l.scheduleNone,
                              style: AppType.bodyMedium.copyWith(color: AppColors.textMuted),
                            ),
                          ),
                        for (final (i, d) in _drafts.indexed)
                          Padding(
                            key: d.key,
                            padding: const EdgeInsets.only(bottom: AppSpace.md),
                            child: _SlotEditor(
                              index: i,
                              slot: d.slot,
                              problem: problems[i],
                              onChanged: (s) => _change(i, s),
                              onRemove: () => setState(() => _drafts.removeAt(i)),
                            ),
                          ),
                        OutlinedButton.icon(
                          key: const Key('scheduleAddSlot'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
                          ),
                          onPressed: full ? null : _add,
                          icon: const Icon(Icons.add),
                          label: Text(l.scheduleAddSlot),
                        ),
                        if (full)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpace.xs),
                            child: Text(
                              l.scheduleMax,
                              textAlign: TextAlign.center,
                              style: AppType.bodySmall.copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.sm, AppSpace.lg, AppSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormErrorText(_error),
                    SubmitButton(key: const Key('scheduleSave'), label: l.save, loading: _busy, onPressed: _save),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Looks like the drag handle of the other sheets.
class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: AppSpace.md),
    child: Center(
      child: SizedBox(
        width: AppSpace.xxl,
        height: AppSpace.xs,
        child: DecoratedBox(
          decoration: BoxDecoration(color: AppColors.textSecondary, borderRadius: AppRadius.pillAll),
        ),
      ),
    ),
  );
}

/// One slot: its day, its start and its optional end.
class _SlotEditor extends StatelessWidget {
  const _SlotEditor({
    required this.index,
    required this.slot,
    required this.problem,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final SlotDto slot;
  final SlotProblem? problem;
  final ValueChanged<SlotDto> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final SlotDto(:weekday, :start, :end) = slot;
    return Container(
      key: Key('slot-$index'),
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.rowAll,
        border: Border.fromBorderSide(
          BorderSide(color: problem == null ? AppColors.border : AppColors.bad),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: Key('slotDay-$index'),
                  initialValue: weekday,
                  isExpanded: true,
                  style: AppType.bodyLarge.copyWith(fontFamily: uiFontFamily, color: AppColors.textPrimary),
                  decoration: InputDecoration(labelText: l.slotDay),
                  items: [
                    for (final day in weekdaysFromSunday)
                      DropdownMenuItem(value: day, child: Text(weekdayLabel(day, l))),
                  ],
                  onChanged: (day) => onChanged(makeSlot(day ?? weekday, start, end)),
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              IconButton(
                key: Key('slotRemove-$index'),
                tooltip: l.scheduleRemoveSlot(index + 1),
                icon: const Icon(Icons.delete_outline),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          _PointField(
            fieldKey: Key('slotStart-$index'),
            label: l.slotStart,
            value: slotLine(start, null, l),
            onTap: () async {
              final picked = await _pickPoint(context, title: l.slotStart, current: start, fallback: '18:00');
              if (picked != null) onChanged(makeSlot(weekday, picked.point!, end));
            },
          ),
          const SizedBox(height: AppSpace.md),
          _PointField(
            fieldKey: Key('slotEnd-$index'),
            label: l.slotEnd,
            value: end == null ? l.slotNoEnd : pointName(end, l),
            clearKey: Key('slotEndClear-$index'),
            onClear: end == null ? null : () => onChanged(makeSlot(weekday, start, null)),
            onTap: () async {
              final picked = await _pickPoint(
                context,
                title: l.slotEnd,
                current: end,
                fallback: '19:00',
                optional: true,
              );
              if (picked != null) onChanged(makeSlot(weekday, start, picked.point));
            },
          ),
          if (problem != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.sm),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  switch (problem!) {
                    SlotProblem.order => l.slotErrOrder,
                    SlotProblem.duplicate => l.slotErrDuplicate,
                  },
                  key: Key('slotError-$index'),
                  style: AppType.bodySmall.copyWith(color: AppColors.bad),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A start or an end, drawn as a form field that opens the choices.
class _PointField extends StatelessWidget {
  const _PointField({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.onTap,
    this.clearKey,
    this.onClear,
  });

  final Key fieldKey;
  final String label;
  final String value;
  final VoidCallback onTap;
  final Key? clearKey;

  /// Offers to empty the field.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        key: fieldKey,
        borderRadius: AppRadius.inputAll,
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: onClear == null
                ? const Icon(Icons.arrow_drop_down)
                : IconButton(
                    key: clearKey,
                    tooltip: AppLocalizations.of(context).slotClearEnd,
                    icon: const Icon(Icons.clear),
                    onPressed: onClear,
                  ),
          ),
          child: Text(value, style: AppType.bodyLarge.copyWith(color: AppColors.textPrimary)),
        ),
      ),
    );
  }
}

enum _Other { clock, none }

/// Lets the user choose a prayer, a clock time or, when [optional], nothing.
/// Null when they leave without choosing; a null point is «بدون نهاية».
Future<({PointDto? point})?> _pickPoint(
  BuildContext context, {
  required String title,
  required PointDto? current,
  required String fallback,
  bool optional = false,
}) async {
  final l = AppLocalizations.of(context);
  final Object selected = current == null ? _Other.none : current.prayer ?? _Other.clock;
  final choice = await showDialog<Object>(
    context: context,
    builder: (ctx) {
      Widget option(String key, Object value, String text) => ListTile(
        key: Key('choice-$key'),
        title: Text(text),
        selected: value == selected,
        trailing: value == selected ? const Icon(Icons.check) : null,
        onTap: () => Navigator.pop(ctx, value),
      );
      return SimpleDialog(
        title: Text(title),
        children: [
          for (final p in prayersInOrder) option(p.name, p, optional ? prayerName(p, l) : l.slotPrayer(prayerName(p, l))),
          option('clock', _Other.clock, l.slotClockChoice),
          if (optional) option('none', _Other.none, l.slotNoEnd),
        ],
      );
    },
  );
  if (choice is PointDtoPrayerEnum) return (point: PointDto((b) => b.prayer = choice));
  if (choice == _Other.none) return (point: null);
  if (choice == null || !context.mounted) return null;

  final [hour, minute] = (current?.time ?? fallback).split(':');
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: int.parse(hour), minute: int.parse(minute)),
    builder: (ctx, child) => MediaQuery(
      data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
      child: child!,
    ),
  );
  if (time == null) return null;
  String two(int n) => n.toString().padLeft(2, '0');
  return (point: PointDto((b) => b.time = '${two(time.hour)}:${two(time.minute)}'));
}
