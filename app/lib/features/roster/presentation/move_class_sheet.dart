import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/institution_today.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/submit_button.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_scaffold.dart' show FormErrorText;
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../data/roster_errors.dart';
import '../data/roster_repository.dart';

Future<void> showMoveClassSheet(
  BuildContext context, {
  required String iid,
  required StudentResponse student,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => MoveClassSheet(iid: iid, student: student),
  );
}

class MoveClassSheet extends ConsumerStatefulWidget {
  const MoveClassSheet({super.key, required this.iid, required this.student});

  final String iid;
  final StudentResponse student;

  @override
  ConsumerState<MoveClassSheet> createState() => _MoveClassSheetState();
}

class _MoveClassSheetState extends ConsumerState<MoveClassSheet> {
  String? _target;
  DateTime? _picked;

  /// The chosen date, defaulting to today in the institution's time zone.
  DateTime? get _date =>
      _picked ?? ref.read(institutionTodayProvider(widget.iid)).value;
  bool _busy = false;
  String? _error;

  Future<void> _pickDate() async {
    final today = await ref.read(institutionTodayProvider(widget.iid).future);
    if (!mounted) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date == null || _date!.isAfter(today) ? today : _date!,
      firstDate: DateTime(2000),
      lastDate: today, // a move can never be dated in the future
    );
    if (picked != null) setState(() => _picked = picked);
  }

  Future<void> _move() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(rosterRepositoryProvider)
          .moveStudent(
            widget.iid,
            widget.student.id,
            _target!,
            isoDate(_date!),
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = mapRosterProblem(e, l).general);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final classes = ref.watch(classesProvider(widget.iid));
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
              l.moveTitle,
              style: AppType.titleLarge.copyWith(color: context.colors.ink),
            ),
            Text(
              '${widget.student.firstName} ${widget.student.lastName}',
              style: AppType.bodyMedium.copyWith(
                color: context.colors.inkSoft,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Text(
              l.moveClassLabel,
              style: AppType.labelLarge.copyWith(
                color: context.colors.inkSoft,
              ),
            ),
            classes.when(
              loading: () => const SkeletonList(
                itemCount: 3,
                itemHeight: AppSize.minTouch,
                shrinkWrap: true,
              ),
              // At least the block's height; taller when its text needs it.
              error: (e, _) => ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSize.errorBlock),
                child: LoadError(
                  error: e,
                  onRetry: () => ref.invalidate(classesProvider(widget.iid)),
                ),
              ),
              data: (all) {
                final others = all
                    .where((c) => c.id != widget.student.classId)
                    .toList();
                if (others.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(AppSpace.md),
                    child: Text(
                      l.moveNoClasses,
                      style: AppType.bodyMedium.copyWith(
                        color: context.colors.inkMuted,
                      ),
                    ),
                  );
                }
                return RadioGroup<String>(
                  groupValue: _target,
                  onChanged: (v) => setState(() => _target = v),
                  child: Column(
                    children: [
                      for (final c in others)
                        RadioListTile<String>(
                          key: Key('moveClass-${c.id}'),
                          value: c.id,
                          title: Text(c.name),
                        ),
                    ],
                  ),
                );
              },
            ),
            ListTile(
              key: const Key('moveDate'),
              leading: Icon(Icons.event, color: context.colors.inkSoft),
              title: Text(l.moveDateLabel),
              subtitle: _date == null ? null : Text(isoDate(_date!)),
              onTap: _pickDate,
            ),
            const SizedBox(height: AppSpace.sm),
            FormErrorText(_error),
            SubmitButton(
              key: const Key('moveConfirm'),
              label: l.moveConfirm,
              loading: _busy,
              onPressed: _target == null || _date == null ? null : _move,
            ),
          ],
        ),
      ),
    );
  }
}
