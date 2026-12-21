import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/problem_mapper.dart';
import '../../../core/ui/select_chip.dart';
import '../../../core/ui/submit_button.dart';
import '../../../core/ui/tokens.dart';
import '../../../core/ui/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_scaffold.dart' show FormErrorText;
import '../data/parent_links_repository.dart';

String relationLabel(AppLocalizations l, String relationName) =>
    switch (relationName) {
      'FATHER' => l.relationFather,
      'MOTHER' => l.relationMother,
      _ => l.relationGuardian,
    };

/// Bottom sheet: email + relation. Pops with the result status on success.
class AddParentSheet extends ConsumerStatefulWidget {
  const AddParentSheet({super.key, required this.iid, required this.sid});

  final String iid;
  final String sid;

  @override
  ConsumerState<AddParentSheet> createState() => _AddParentSheetState();
}

class _AddParentSheetState extends ConsumerState<AddParentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  AddParentRequestRelationEnum? _relation;
  bool _relationMissing = false;
  bool _busy = false;
  FormErrors _errors = const FormErrors();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final valid = _formKey.currentState!.validate();
    setState(() => _relationMissing = _relation == null);
    if (!valid || _relation == null) return;
    setState(() {
      _busy = true;
      _errors = const FormErrors();
    });
    try {
      final status = await ref
          .read(parentLinksRepositoryProvider)
          .add(
            widget.iid,
            widget.sid,
            AddParentRequest(
              (b) => b
                ..email = _email.text.trim()
                ..relation = _relation,
            ),
          );
      if (mounted) {
        Navigator.of(context).pop((status: status, email: _email.text.trim()));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _errors = mapProblem(e, l, knownFields: const {'email'}));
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
          AppSpace.lg,
          0,
          AppSpace.lg,
          AppSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.parentAddTitle,
                style: AppType.titleLarge.copyWith(
                  color: context.colors.ink,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              TextFormField(
                key: const Key('parentEmail'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: l.emailLabel,
                  errorText: _errors.fields['email'],
                ),
                validator: (v) => validateEmail(l, v),
              ),
              const SizedBox(height: AppSpace.lg),
              Text(
                l.relationLabel,
                style: AppType.labelLarge.copyWith(
                  color: context.colors.inkSoft,
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              Wrap(
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: [
                  for (final r in AddParentRequestRelationEnum.values)
                    SelectChip(
                      key: Key('relation-${r.name}'),
                      label: relationLabel(l, r.name),
                      selected: _relation == r,
                      onSelected: () => setState(() {
                        _relation = r;
                        _relationMissing = false;
                      }),
                    ),
                ],
              ),
              if (_relationMissing)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.sm),
                  child: Text(
                    l.relationRequired,
                    style: AppType.bodySmall.copyWith(color: context.colors.bad),
                  ),
                ),
              const SizedBox(height: AppSpace.lg),
              FormErrorText(_errors.general),
              SubmitButton(
                key: const Key('parentSave'),
                label: l.parentAddSubmit,
                loading: _busy,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
