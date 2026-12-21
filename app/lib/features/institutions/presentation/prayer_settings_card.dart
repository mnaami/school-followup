import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/form_card.dart';
import '../../../core/ui/format_slot.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/submit_button.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_scaffold.dart' show FormErrorText;
import '../../roster/data/schedule_repository.dart';
import '../data/institution_errors.dart';
import 'admin_gate.dart' show LoadError;
import 'wilaya_picker.dart';

/// The furthest a prayer can be moved, in minutes, as on the server.
const maxCorrection = 15;

/// «أوقات الصلاة»: the institution's wilaya and the correction of each
/// prayer. It loads and saves on its own, apart from the institution form.
class PrayerSettingsCard extends ConsumerWidget {
  const PrayerSettingsCard({super.key, required this.iid});

  final String iid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final provider = prayerSettingsProvider(iid);
    return FormCard(
      key: const Key('prayerSettings'),
      children: [
        SectionHeader(title: l.prayerSettingsTitle),
        const SizedBox(height: AppSpace.xs),
        Text(
          l.prayerSettingsHint,
          style: AppType.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpace.lg),
        ref
            .watch(provider)
            .when(
              skipLoadingOnReload: true,
              loading: () => const SkeletonList(itemCount: 3, itemHeight: AppSize.minTouch, shrinkWrap: true),
              error: (e, _) => LoadError(error: e, onRetry: () => ref.invalidate(provider)),
              data: (loaded) => _PrayerSettingsForm(iid: iid, loaded: loaded),
            ),
      ],
    );
  }
}

class _PrayerSettingsForm extends ConsumerStatefulWidget {
  const _PrayerSettingsForm({required this.iid, required this.loaded});

  final String iid;
  final PrayerSettings loaded;

  @override
  ConsumerState<_PrayerSettingsForm> createState() => _PrayerSettingsFormState();
}

class _PrayerSettingsFormState extends ConsumerState<_PrayerSettingsForm> {
  late String? _wilaya = widget.loaded.settings.wilaya;
  late final Map<PointDtoPrayerEnum, int> _corrections = {
    for (final p in prayersInOrder) p: widget.loaded.settings.corrections[p.name] ?? 0,
  };
  bool _busy = false;
  String? _error;

  Future<void> _pickWilaya() async {
    final picked = await showWilayaPicker(context, wilayas: widget.loaded.wilayas, selected: _wilaya);
    if (picked != null && mounted) setState(() => _wilaya = picked);
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(scheduleRepositoryProvider)
          .updatePrayerSettings(widget.iid, wilaya: _wilaya, corrections: _corrections);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.prayerSettingsSaved)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = mapInstitutionProblem(e, l).general);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final wilaya = widget.loaded.wilayas.where((w) => w.code == _wilaya).firstOrNull;
    return AbsorbPointer(
      absorbing: _busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            child: InkWell(
              key: const Key('wilaya'),
              borderRadius: AppRadius.inputAll,
              onTap: _pickWilaya,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l.wilayaLabel,
                  suffixIcon: _wilaya == null
                      ? const Icon(Icons.arrow_drop_down)
                      : IconButton(
                          key: const Key('wilayaClear'),
                          tooltip: l.wilayaClear,
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() => _wilaya = null),
                        ),
                ),
                child: Text(
                  wilaya == null ? _wilaya ?? l.wilayaNone : wilayaName(context, wilaya),
                  style: AppType.bodyLarge.copyWith(color: AppColors.textPrimary),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(l.wilayaCredit, style: AppType.bodySmall.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: AppSpace.lg),
          Text(l.correctionsTitle, style: AppType.labelLarge.copyWith(color: AppColors.textPrimary)),
          Text(l.correctionsHint, style: AppType.bodySmall.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpace.sm),
          for (final p in prayersInOrder)
            _CorrectionRow(
              prayer: p,
              minutes: _corrections[p]!,
              onChanged: (m) => setState(() => _corrections[p] = m),
            ),
          const SizedBox(height: AppSpace.lg),
          FormErrorText(_error),
          SubmitButton(key: const Key('prayerSave'), label: l.prayerSettingsSave, loading: _busy, onPressed: _save),
        ],
      ),
    );
  }
}

/// «المغرب  −  +5 د  +».
class _CorrectionRow extends StatelessWidget {
  const _CorrectionRow({required this.prayer, required this.minutes, required this.onChanged});

  final PointDtoPrayerEnum prayer;
  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = prayerName(prayer, l);
    final signed = minutes > 0
        ? '+$minutes'
        : minutes < 0
        ? '\u2212${-minutes}'
        : '0';
    const size = Size(AppSize.minTouch, AppSize.minTouch);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(name, style: AppType.bodyLarge.copyWith(color: AppColors.textPrimary)),
          ),
          IconButton.filledTonal(
            key: Key('earlier-${prayer.name}'),
            tooltip: l.correctionEarlier(name),
            style: IconButton.styleFrom(minimumSize: size),
            onPressed: minutes <= -maxCorrection ? null : () => onChanged(minutes - 1),
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            key: Key('correction-${prayer.name}'),
            width: MediaQuery.textScalerOf(context).scale(AppSize.stepperLabel),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l.correctionMinutes(isolateLtr(signed)),
                textAlign: TextAlign.center,
                style: AppType.bodyLarge.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
          IconButton.filledTonal(
            key: Key('later-${prayer.name}'),
            tooltip: l.correctionLater(name),
            style: IconButton.styleFrom(minimumSize: size),
            onPressed: minutes >= maxCorrection ? null : () => onChanged(minutes + 1),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
