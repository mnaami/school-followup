import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/large_title_page.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../data/institutions_repository.dart';
import '../../../core/ui/states.dart';
import 'admin_gate.dart';
import 'institution_form.dart';
import 'prayer_settings_card.dart';
import '../../roster/data/schedule_repository.dart' show prayerSettingsProvider;

/// The institution's form and its prayer times: two cards on one page.
/// [prayer] opens it at the prayer times («المزيد» → «أوقات الصلاة»).
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key, required this.iid, this.prayer = false});

  final String iid;
  final bool prayer;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _prayerCard = GlobalKey();
  late bool _toPrayer = widget.prayer;

  /// Once, when the card is first shown whole: bring it to the top.
  void _showPrayer() {
    if (!_toPrayer) return;
    _toPrayer = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final card = _prayerCard.currentContext;
      if (card != null && card.mounted) Scrollable.ensureVisible(card);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final iid = widget.iid;
    return AdminGate(
      iid: iid,
      title: l.settingsTitle,
      detail: true,
      builder: (context) {
        final detail = ref.watch(institutionDetailProvider(iid));
        return LargeTitlePage(
          title: l.settingsTitle,
          back: true,
          slivers: detail.when(
            loading: () => const [SliverToBoxAdapter(child: SkeletonList(shrinkWrap: true))],
            error: (e, _) => [
              SliverFillRemaining(
                hasScrollBody: false,
                child: LoadError(error: e, onRetry: () => ref.invalidate(institutionDetailProvider(iid))),
              ),
            ],
            data: (inst) {
              // Once the card has its rows, so that the page is long enough.
              if (!ref.watch(prayerSettingsProvider(iid)).isLoading) _showPrayer();
              return [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.lg),
                  sliver: SliverToBoxAdapter(
                    child: Center(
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
                            const SizedBox(height: AppSpace.lg),
                            KeyedSubtree(key: _prayerCard, child: PrayerSettingsCard(iid: iid)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ];
            },
          ),
        );
      },
    );
  }
}
