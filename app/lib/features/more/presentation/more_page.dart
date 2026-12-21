import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/confirm_logout.dart';
import '../../../core/l10n/language_picker.dart';
import '../../../core/ui/app_theme_mode.dart';
import '../../../core/ui/page_width.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/theme_picker.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../institutions/data/institutions_repository.dart';

/// «المزيد»: the institution switcher, the children (for staff who are also
/// parents), the settings (admins), the language, the theme and sign-out.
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

    // [action]: a row that does something (sign-out) rather than open a
    // screen, so it has no forward chevron.
    Widget row(Key key, IconData icon, String title, VoidCallback onTap, {String? subtitle, bool action = false}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.sm),
          child: AppListRow(
            key: key,
            leading: Icon(icon, color: context.colors.inkSoft),
            title: title,
            subtitle: subtitle,
            trailing: action ? null : Icon(Icons.chevron_right, color: context.colors.inkSoft),
            onTap: onTap,
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.moreTitle)),
      body: PageWidth(child: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          row(
            const Key('moreInstitutions'),
            Icons.apartment_outlined,
            institutionName ?? l.myInstitutions,
            () => context.push('/institutions'),
            subtitle: institutionName == null ? null : l.switchInstitution,
          ),
          if (iid != null && childrenCount > 0)
            row(const Key('moreChildren'), Icons.family_restroom, l.childrenTitle, () => context.push('/children')),
          if (iid != null && isAdmin)
            row(
              const Key('moreSettings'),
              Icons.settings_outlined,
              l.settingsTitle,
              () => context.push('/i/$iid/settings'),
            ),
          row(
            const Key('moreLanguage'),
            Icons.language,
            l.languageLabel,
            () => showLanguageSheet(context),
            subtitle: l.languageName,
            action: true,
          ),
          row(
            const Key('moreTheme'),
            Icons.brightness_6_outlined,
            l.themeLabel,
            () => showThemeSheet(context),
            subtitle: themeModeLabel(l, ref.watch(appThemeModeProvider)),
            action: true,
          ),
          row(const Key('moreLogout'), Icons.logout, l.logout, () => confirmLogout(context, ref), action: true),
        ],
      )),
    );
  }
}
