import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../quran/quran_structure.dart';
import 'tokens.dart';

/// Small pill naming a riwaya (ورش / حفص).
class RiwayaBadge extends StatelessWidget {
  const RiwayaBadge({super.key, required this.riwaya});

  /// Builds the badge from the API's `WARSH` / `HAFS` name.
  factory RiwayaBadge.fromApi(String apiName, {Key? key}) => RiwayaBadge(
    key: key,
    riwaya: Riwaya.values.firstWhere(
      (r) => r.apiName == apiName,
      orElse: () => Riwaya.warsh,
    ),
  );

  final Riwaya riwaya;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: AppRadius.tagAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          riwaya == Riwaya.warsh ? l.riwayaWarsh : l.riwayaHafs,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: scheme.onSecondaryContainer),
        ),
      ),
    );
  }
}
