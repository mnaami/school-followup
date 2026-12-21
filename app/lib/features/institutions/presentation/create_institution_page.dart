import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../data/institutions_repository.dart';
import 'institution_form.dart';
import '../../../core/ui/app_back_button.dart';

class CreateInstitutionPage extends ConsumerWidget {
  const CreateInstitutionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: Text(l.createInstitutionTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
              child: InstitutionForm(
                submitLabel: l.createInstitution,
                onSubmit: (request) async {
                  final created = await ref.read(institutionsRepositoryProvider).create(request);
                  // The router reads `me.membershipCount`: count the new one.
                  await ref.read(authControllerProvider.notifier).refreshMe();
                  await ref.read(currentInstitutionProvider.notifier).select(created.id);
                  if (context.mounted) context.go('/i/${created.id}/classes');
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
