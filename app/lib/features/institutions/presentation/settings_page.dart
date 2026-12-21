import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../data/institutions_repository.dart';
import '../../../core/ui/states.dart';
import 'admin_gate.dart';
import 'institution_form.dart';
import 'prayer_settings_card.dart';
import '../../../core/ui/app_back_button.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, required this.iid});

  final String iid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return AdminGate(
      iid: iid,
      title: l.settingsTitle,
      detail: true,
      builder: (context) {
        final detail = ref.watch(institutionDetailProvider(iid));
        return Scaffold(
          appBar: AppBar(leading: const AppBackButton(), title: Text(l.settingsTitle)),
          body: detail.when(
            loading: () => const SkeletonList(),
            error: (e, _) => LoadError(error: e, onRetry: () => ref.invalidate(institutionDetailProvider(iid))),
            data: (inst) => SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InstitutionForm(
                          initial: inst,
                          submitLabel: l.save,
                          onSubmit: (request) async {
                            // Sending the loaded timezone back keeps the PUT a full replacement.
                            final full = request.rebuild((b) => b.timezone = inst.timezone);
                            await ref.read(institutionsRepositoryProvider).update(iid, full);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.settingsSaved)));
                            }
                          },
                        ),
                        const SizedBox(height: AppSpace.xl),
                        PrayerSettingsCard(iid: iid),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
