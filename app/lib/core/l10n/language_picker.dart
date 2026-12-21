import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../ui/select_chip.dart';
import '../ui/tokens.dart';
import 'app_language.dart';

/// Every language, each named in itself, so it is found whatever the current one.
class LanguagePicker extends ConsumerWidget {
  const LanguagePicker({super.key, this.onChosen, this.onSaved});

  /// Called at once on a tap.
  final VoidCallback? onChosen;

  /// Called when a change is kept on the device.
  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(appLanguageProvider);
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).languageLabel,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpace.sm,
        children: [
          for (final language in appLanguages)
            SelectChip(
              key: Key('language-${language.languageCode}'),
              label: lookupAppLocalizations(language).languageName,
              selected: language == current,
              onSelected: () async {
                final saved = ref.read(appLanguageProvider.notifier).choose(language);
                onChosen?.call();
                await saved;
                if (language != current) onSaved?.call();
              },
            ),
        ],
      ),
    );
  }
}

Future<void> showLanguageSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  builder: (context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppLocalizations.of(context).languageLabel, style: AppType.barTitle.copyWith(color: context.colors.ink)),
          const SizedBox(height: AppSpace.lg),
          LanguagePicker(onChosen: () => Navigator.of(context).pop()),
        ],
      ),
    ),
  ),
);
