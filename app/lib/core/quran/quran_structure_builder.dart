import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import 'quran_repository.dart';
import 'quran_structure.dart';

/// Builds [builder] once the structure for [riwaya] is available; shows a
/// spinner while loading and a localized message with a retry button when
/// nothing is cached and the network is unreachable.
class QuranStructureBuilder extends ConsumerWidget {
  const QuranStructureBuilder({super.key, required this.riwaya, required this.builder});

  final Riwaya riwaya;
  final Widget Function(BuildContext context, QuranStructure q) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref
        .watch(quranStructureProvider(riwaya))
        .when(
          data: (q) => builder(context, q),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.quranLoadFailed, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => ref.invalidate(quranStructureProvider(riwaya)),
                  child: Text(l.retry),
                ),
              ],
            ),
          ),
        );
  }
}
