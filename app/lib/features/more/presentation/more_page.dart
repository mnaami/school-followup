import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/confirm_logout.dart';
import '../../../core/l10n/language_picker.dart';
import '../../../core/ui/app_theme_mode.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/grouped_card.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/ui/theme_picker.dart';
import '../../../core/ui/tokens.dart';
import '../../../core/ui/topic_disc.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/data/institutions_repository.dart';

/// «المزيد»: the institution switcher, the children (for staff who are also
/// parents), the prayer times and the settings (admins), the language, the
/// theme and sign-out.
class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final iid = ref.watch(currentInstitutionProvider);
    final auth = ref.watch(authControllerProvider).value;
    final childrenCount = auth is SignedIn ? auth.me.childrenCount : 0;
    final isAdmin = ref.watch(currentRolesProvider).value?.contains(Role.ADMIN) ?? false;
    String? institutionName;
    for (final i in ref.watch(institutionsProvider).value ?? const <InstitutionSummary>[]) {
      if (i.id == iid) institutionName = i.name;
    }

    // [action]: a row that does something (a sheet, sign-out) rather than
    // open a screen, so it has no forward chevron.
    Widget row(
      Key key,
      Topic topic,
      IconData icon,
      String title,
      VoidCallback onTap, {
      String? subtitle,
      bool action = false,
    }) => AppListRow(
      key: key,
      leading: TopicDisc(topic, icon),
      title: title,
      subtitle: subtitle,
      chevron: !action,
      onTap: onTap,
    );

    return LargeTitlePage(
      title: l.moreTitle,
      children: [
        GroupedCard(
          children: [
            row(
              const Key('moreInstitutions'),
              Topic.classes,
              Icons.menu_book_outlined,
              institutionName ?? l.myInstitutions,
              () => context.push('/institutions'),
              subtitle: institutionName == null ? null : l.switchInstitution,
            ),
          ],
        ),
        const SizedBox(height: AppSpace.lg),
        GroupedCard(
          children: [
            if (iid != null && childrenCount > 0)
              row(
                const Key('moreChildren'),
                Topic.parents,
                Icons.group_outlined,
                l.childrenTitle,
                () => context.push('/children'),
              ),
            if (iid != null && isAdmin)
              row(
                const Key('morePrayerTimes'),
                Topic.prayerTimes,
                Icons.schedule,
                l.prayerSettingsTitle,
                () => context.push('/i/$iid/settings?section=prayer'),
                subtitle: l.morePrayerTimesHint,
              ),
            if (iid != null && isAdmin)
              row(
                const Key('moreSettings'),
                Topic.neutral,
                Icons.settings_outlined,
                l.settingsTitle,
                () => context.push('/i/$iid/settings'),
              ),
            row(
              const Key('moreLanguage'),
              Topic.language,
              Icons.language,
              l.languageLabel,
              () => showLanguageSheet(context),
              subtitle: l.languageName,
              action: true,
            ),
            row(
              const Key('moreTheme'),
              Topic.neutral,
              Icons.brightness_6_outlined,
              l.themeLabel,
              () => showThemeSheet(context),
              subtitle: themeModeLabel(l, ref.watch(appThemeModeProvider)),
              action: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpace.lg),
        // Alone and last, in the bad color; it still asks first.
        GroupedCard(
          children: [
            AppListRow(
              key: const Key('moreLogout'),
              leading: const _LogoutDisc(),
              title: l.logout,
              titleColor: context.colors.bad,
              onTap: () => confirmLogout(context, ref),
            ),
          ],
        ),
      ],
    );
  }
}

/// The sign-out disc: the bad color on its soft ground.
class _LogoutDisc extends StatelessWidget {
  const _LogoutDisc();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: AppSize.avatar,
      height: AppSize.avatar,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: context.colors.badSoft, shape: BoxShape.circle),
      child: Icon(Icons.logout, size: AppSize.iconDisc, color: context.colors.bad),
    ),
  );
}
