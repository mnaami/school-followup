import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

import '../../../core/ui/problem_mapper.dart';
import '../../../core/ui/submit_button.dart';
import '../../../core/ui/tokens.dart';
import '../../../core/ui/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_scaffold.dart' show FormErrorText;
import '../data/institution_errors.dart';

/// Fields shared by "create institution" and "institution settings".
class InstitutionForm extends StatefulWidget {
  const InstitutionForm({
    super.key,
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
  });

  final String submitLabel;
  final InstitutionResponse? initial;

  /// Sends the request; throw to show the mapped error under the form.
  final Future<void> Function(InstitutionRequest request) onSubmit;

  @override
  State<InstitutionForm> createState() => _InstitutionFormState();
}

class _InstitutionFormState extends State<InstitutionForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _city = TextEditingController(text: widget.initial?.city);
  late final _interval = TextEditingController(
    text: '${widget.initial?.revisionIntervalDays ?? 14}',
  );
  late var _kind = InstitutionRequestKindEnum.valueOf(
    widget.initial?.kind.name ?? 'MOSQUE',
  );
  late var _riwaya = InstitutionRequestDefaultRiwayaEnum.valueOf(
    widget.initial?.defaultRiwaya.name ?? 'WARSH',
  );
  bool _busy = false;
  FormErrors _errors = const FormErrors();

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _interval.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    final city = _city.text.trim();
    final request = InstitutionRequest(
      (b) => b
        ..name = _name.text.trim()
        ..kind = _kind
        ..city = city.isEmpty ? null : city
        ..defaultRiwaya = _riwaya
        ..revisionIntervalDays = int.parse(_interval.text.trim()),
    );
    setState(() {
      _busy = true;
      _errors = const FormErrors();
    });
    try {
      await widget.onSubmit(request);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errors = mapInstitutionProblem(e, l));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _kindLabel(AppLocalizations l, InstitutionRequestKindEnum k) =>
      switch (k) {
        InstitutionRequestKindEnum.MOSQUE => l.kindMosque,
        InstitutionRequestKindEnum.SCHOOL => l.kindSchool,
        _ => l.kindOther,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FormCard(
            children: [
              TextFormField(
                key: const Key('name'),
                controller: _name,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l.institutionNameLabel,
                  errorText: _errors.fields['name'],
                ),
                validator: (v) {
                  final required = validateRequired(l, v);
                  if (required != null) return required;
                  return v!.trim().length > 200 ? l.nameTooLong : null;
                },
              ),
              const SizedBox(height: AppSpace.lg),
              DropdownButtonFormField<InstitutionRequestKindEnum>(
                key: const Key('kind'),
                initialValue: _kind,
                decoration: InputDecoration(labelText: l.institutionKindLabel),
                items: [
                  for (final k in InstitutionRequestKindEnum.values)
                    DropdownMenuItem(value: k, child: Text(_kindLabel(l, k))),
                ],
                onChanged: (v) => setState(() => _kind = v ?? _kind),
              ),
              const SizedBox(height: AppSpace.lg),
              TextFormField(
                key: const Key('city'),
                controller: _city,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l.cityLabel,
                  errorText: _errors.fields['city'],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          _FormCard(
            children: [
              DropdownButtonFormField<InstitutionRequestDefaultRiwayaEnum>(
                key: const Key('riwaya'),
                initialValue: _riwaya,
                decoration: InputDecoration(labelText: l.defaultRiwayaLabel),
                items: [
                  DropdownMenuItem(
                    value: InstitutionRequestDefaultRiwayaEnum.WARSH,
                    child: Text(l.riwayaWarsh),
                  ),
                  DropdownMenuItem(
                    value: InstitutionRequestDefaultRiwayaEnum.HAFS,
                    child: Text(l.riwayaHafs),
                  ),
                ],
                onChanged: (v) => setState(() => _riwaya = v ?? _riwaya),
              ),
              const SizedBox(height: AppSpace.lg),
              TextFormField(
                key: const Key('interval'),
                controller: _interval,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l.revisionIntervalLabel,
                  errorText: _errors.fields['revisionIntervalDays'],
                ),
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  return n == null || n < 1 || n > 365
                      ? l.revisionIntervalInvalid
                      : null;
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          FormErrorText(_errors.general),
          SubmitButton(
            key: const Key('submit'),
            label: widget.submitLabel,
            loading: _busy,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

/// A bordered group of related fields.
class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
