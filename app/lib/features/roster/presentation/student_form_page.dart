import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/quran/quran_repository.dart';
import '../../../core/quran/quran_structure.dart';
import '../../../core/quran/range_formatter.dart';
import '../../../core/quran/range_picker.dart';
import '../../../core/time/institution_today.dart';
import '../../../core/ui/form_card.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/submit_button.dart';
import '../../../core/ui/tokens.dart';
import '../../../core/ui/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_scaffold.dart' show FormErrorText;
import '../../institutions/data/institutions_repository.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../data/roster_errors.dart';
import '../data/roster_repository.dart';
import 'baseline_sheet.dart' show firstUnitRange;

/// Creates a student in class [cid] (when [sid] is null) or edits [sid].
class StudentFormPage extends ConsumerWidget {
  const StudentFormPage({super.key, required this.iid, this.sid, this.cid});

  final String iid;
  final String? sid;
  final String? cid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final title = sid == null ? l.studentNewTitle : l.studentEditTitle;
    final institution = ref.watch(institutionDetailProvider(iid));
    final AsyncValue<StudentResponse?> existing = sid == null
        ? const AsyncData<StudentResponse?>(null)
        : ref.watch(studentProvider(iid, sid!));

    List<Widget> body;
    if (institution.hasError) {
      body = [
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadError(
            error: institution.error!,
            onRetry: () => ref.invalidate(institutionDetailProvider(iid)),
          ),
        ),
      ];
    } else if (existing.hasError) {
      body = [
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadError(
            error: existing.error!,
            onRetry: () => ref.invalidate(studentProvider(iid, sid!)),
          ),
        ),
      ];
    } else if (!institution.hasValue || !existing.hasValue) {
      body = const [SliverToBoxAdapter(child: SkeletonList(shrinkWrap: true))];
    } else {
      body = [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.lg),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSize.contentMaxWidth,
                ),
                child: _StudentForm(
                  iid: iid,
                  classId: cid ?? existing.value?.classId,
                  initial: existing.value,
                  institutionRiwaya: Riwaya.parse(
                    institution.value!.defaultRiwaya.name,
                  ),
                ),
              ),
            ),
          ),
        ),
      ];
    }
    return LargeTitlePage(title: title, back: true, slivers: body);
  }
}

class _StudentForm extends ConsumerStatefulWidget {
  const _StudentForm({
    required this.iid,
    required this.classId,
    required this.initial,
    required this.institutionRiwaya,
  });

  final String iid;
  final String? classId;
  final StudentResponse? initial;
  final Riwaya institutionRiwaya;

  @override
  ConsumerState<_StudentForm> createState() => _StudentFormState();
}

class _StudentFormState extends ConsumerState<_StudentForm> {
  final _form = GlobalKey<FormState>();
  late final _first = TextEditingController(
    text: widget.initial?.firstName ?? '',
  );
  late final _last = TextEditingController(
    text: widget.initial?.lastName ?? '',
  );
  late StudentRequestGenderEnum _gender = switch (widget.initial?.gender) {
    StudentResponseGenderEnum.FEMALE => StudentRequestGenderEnum.FEMALE,
    _ => StudentRequestGenderEnum.MALE,
  };
  late DateTime? _birth = widget.initial?.birthDate?.toDateTime();
  late StudentRequestRiwayaEnum? _riwaya = switch (widget.initial?.riwaya) {
    StudentResponseRiwayaEnum.WARSH => StudentRequestRiwayaEnum.WARSH,
    StudentResponseRiwayaEnum.HAFS => StudentRequestRiwayaEnum.HAFS,
    _ => null,
  };
  late StudentRequestDirectionEnum _direction =
      widget.initial?.direction == StudentResponseDirectionEnum.FORWARD
      ? StudentRequestDirectionEnum.FORWARD
      : StudentRequestDirectionEnum.BACKWARD;
  late StudentRequestTrackingUnitEnum _unit = StudentRequestTrackingUnitEnum
      .values
      .firstWhere(
        (u) => u.name == (widget.initial?.trackingUnit.name ?? 'SURAH'),
      );
  late int? _targetFrom = widget.initial?.targetFromIdx;
  late int? _targetTo = widget.initial?.targetToIdx;
  bool _busy = false;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  Riwaya get _effectiveRiwaya =>
      _riwaya == null ? widget.institutionRiwaya : Riwaya.parse(_riwaya!.name);
  TrackingUnit get _trackingUnit => TrackingUnit.parse(_unit.name);

  String _riwayaName(AppLocalizations l, Riwaya r) =>
      r == Riwaya.warsh ? l.riwayaWarsh : l.riwayaHafs;

  String _unitName(AppLocalizations l, StudentRequestTrackingUnitEnum u) {
    switch (TrackingUnit.parse(u.name)) {
      case TrackingUnit.surah:
        return l.unitSurah;
      case TrackingUnit.juz:
        return l.unitJuz;
      case TrackingUnit.hizb:
        return l.unitHizb;
      case TrackingUnit.small:
        return _effectiveRiwaya == Riwaya.warsh ? l.unitThumn : l.unitRub;
      case TrackingUnit.custom:
        return l.unitCustom;
    }
  }

  /// A range is only meaningful in the riwaya/unit it was picked with.
  void _clearTarget() {
    _targetFrom = null;
    _targetTo = null;
  }

  Future<void> _pickBirth() async {
    final today = await ref.read(institutionTodayProvider(widget.iid).future);
    if (!mounted) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(today.year - 10),
      firstDate: DateTime(1950),
      lastDate: today,
    );
    if (picked != null) setState(() => _birth = picked);
  }

  Future<void> _pickTarget() async {
    final l = AppLocalizations.of(context);
    try {
      final q = await ref.read(quranStructureProvider(_effectiveRiwaya).future);
      if (!mounted) return;
      final (defFrom, defTo) = firstUnitRange(q, _trackingUnit);
      final picked = await showRangePicker(
        context,
        q: q,
        unit: _trackingUnit,
        from: _targetFrom ?? defFrom,
        to: _targetTo ?? defTo,
      );
      if (picked != null && mounted) {
        setState(() {
          _targetFrom = picked.$1;
          _targetTo = picked.$2;
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.quranLoadFailed)));
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _fieldErrors = const {};
    });
    final request = StudentRequest(
      (b) => b
        ..firstName = _first.text.trim()
        ..lastName = _last.text.trim()
        ..gender = _gender
        ..birthDate = _birth == null ? null : isoDate(_birth!)
        ..classId = widget.classId
        ..riwaya = _riwaya
        ..direction = _direction
        ..trackingUnit = _unit
        ..targetFromIdx = _targetFrom
        ..targetToIdx = _targetTo,
    );
    try {
      final repo = ref.read(rosterRepositoryProvider);
      if (widget.initial == null) {
        await repo.createStudent(widget.iid, request);
      } else {
        await repo.updateStudent(widget.iid, widget.initial!.id, request);
      }
      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/i/${widget.iid}/classes/${widget.classId ?? ''}');
        }
      }
    } catch (e) {
      if (!mounted) return;
      final errs = mapRosterProblem(e, l);
      setState(() {
        _error = errs.general;
        _fieldErrors = errs.fields;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _nameValidator(AppLocalizations l, String? v) =>
      validateRequired(l, v) ?? (v!.trim().length > 200 ? l.nameTooLong : null);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasTarget = _targetFrom != null && _targetTo != null;
    final targetLabel = hasTarget
        ? ref
              .watch(quranStructureProvider(_effectiveRiwaya))
              .whenOrNull(
                data: (q) => RangeFormatter.format(
                  q,
                  _trackingUnit,
                  _targetFrom!,
                  _targetTo!,
                  l,
                ),
              )
        : null;

    final label = AppType.label.copyWith(color: context.colors.inkSoft);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormCard(
            children: [
              TextFormField(
                key: const Key('firstName'),
                controller: _first,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l.firstNameLabel,
                  errorText: _fieldErrors['firstName'],
                ),
                validator: (v) => _nameValidator(l, v),
              ),
              const SizedBox(height: AppSpace.lg),
              TextFormField(
                key: const Key('lastName'),
                controller: _last,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l.lastNameLabel,
                  errorText: _fieldErrors['lastName'],
                ),
                validator: (v) => _nameValidator(l, v),
              ),
              const SizedBox(height: AppSpace.lg),
              Text(l.genderLabel, style: label),
              const SizedBox(height: AppSpace.sm),
              SegmentedButton<StudentRequestGenderEnum>(
                key: const Key('gender'),
                showSelectedIcon: false,
                style: const ButtonStyle(
                  minimumSize: WidgetStatePropertyAll(
                    Size(AppSize.minTouch, AppSize.minTouch),
                  ),
                ),
                segments: [
                  ButtonSegment(
                    value: StudentRequestGenderEnum.MALE,
                    label: Text(l.genderMale),
                  ),
                  ButtonSegment(
                    value: StudentRequestGenderEnum.FEMALE,
                    label: Text(l.genderFemale),
                  ),
                ],
                selected: {_gender},
                onSelectionChanged: (s) => setState(() => _gender = s.single),
              ),
              const SizedBox(height: AppSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('birthDate'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          AppSize.minTouch,
                          AppSize.minTouch,
                        ),
                        alignment: AlignmentDirectional.centerStart,
                      ),
                      onPressed: _pickBirth,
                      icon: const Icon(Icons.cake_outlined),
                      label: Text(
                        _birth == null ? l.birthDateLabel : isoDate(_birth!),
                      ),
                    ),
                  ),
                  if (_birth != null)
                    IconButton(
                      key: const Key('birthDateClear'),
                      tooltip: l.clearField,
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _birth = null),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          FormCard(
            children: [
              DropdownButtonFormField<StudentRequestRiwayaEnum?>(
                key: const Key('riwaya'),
                isExpanded: true,
                initialValue: _riwaya,
                decoration: InputDecoration(
                  labelText: l.riwayaLabel,
                  errorText: _fieldErrors['riwaya'],
                ),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(
                      l.riwayaInstitutionDefault(
                        _riwayaName(l, widget.institutionRiwaya),
                      ),
                    ),
                  ),
                  DropdownMenuItem(
                    value: StudentRequestRiwayaEnum.WARSH,
                    child: Text(l.riwayaWarsh),
                  ),
                  DropdownMenuItem(
                    value: StudentRequestRiwayaEnum.HAFS,
                    child: Text(l.riwayaHafs),
                  ),
                ],
                onChanged: (v) => setState(() {
                  if (v != _riwaya) _clearTarget();
                  _riwaya = v;
                }),
              ),
              const SizedBox(height: AppSpace.lg),
              DropdownButtonFormField<StudentRequestDirectionEnum>(
                key: const Key('direction'),
                isExpanded: true,
                initialValue: _direction,
                decoration: InputDecoration(labelText: l.directionLabel),
                items: [
                  DropdownMenuItem(
                    value: StudentRequestDirectionEnum.BACKWARD,
                    child: Text(l.directionBackward),
                  ),
                  DropdownMenuItem(
                    value: StudentRequestDirectionEnum.FORWARD,
                    child: Text(l.directionForward),
                  ),
                ],
                onChanged: (v) => setState(() => _direction = v ?? _direction),
              ),
              const SizedBox(height: AppSpace.lg),
              DropdownButtonFormField<StudentRequestTrackingUnitEnum>(
                key: const Key('trackingUnit'),
                isExpanded: true,
                initialValue: _unit,
                decoration: InputDecoration(
                  labelText: l.trackingUnitLabel,
                  errorText: _fieldErrors['trackingUnit'],
                ),
                items: [
                  for (final u in StudentRequestTrackingUnitEnum.values)
                    DropdownMenuItem(value: u, child: Text(_unitName(l, u))),
                ],
                onChanged: (v) => setState(() {
                  if (v != _unit) _clearTarget();
                  _unit = v ?? _unit;
                }),
              ),
              const SizedBox(height: AppSpace.lg),
              Text(l.targetRangeLabel, style: label),
              const SizedBox(height: AppSpace.sm),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('targetPick'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          AppSize.minTouch,
                          AppSize.minTouch,
                        ),
                        alignment: AlignmentDirectional.centerStart,
                      ),
                      onPressed: _pickTarget,
                      icon: const Icon(Icons.flag_outlined),
                      label: Text(
                        hasTarget
                            ? (targetLabel ?? l.targetRangePick)
                            : l.targetRangeNone,
                      ),
                    ),
                  ),
                  if (hasTarget)
                    IconButton(
                      key: const Key('targetClear'),
                      tooltip: l.clearField,
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(_clearTarget),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          FormErrorText(_error),
          SubmitButton(
            key: const Key('studentSave'),
            label: l.save,
            loading: _busy,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
