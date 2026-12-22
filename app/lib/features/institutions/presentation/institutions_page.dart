import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/confirm_logout.dart';
import '../../../core/l10n/language_picker.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/grouped_card.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/tokens.dart';
import '../../../core/ui/topic_disc.dart';
import '../../../l10n/app_localizations.dart';
import '../data/institutions_repository.dart';
import 'admin_gate.dart';

String roleLabel(AppLocalizations l, Role role) => role == Role.ADMIN ? l.roleAdmin : l.roleTeacher;

String _kindLabel(AppLocalizations l, InstitutionSummaryKindEnum k) => switch (k) {
  InstitutionSummaryKindEnum.MOSQUE => l.kindMosque,
  InstitutionSummaryKindEnum.SCHOOL => l.kindSchool,
  _ => l.kindOther,
};

/// The pill of a role: admins stand out.
class RolePill extends StatelessWidget {
  const RolePill(this.role, {super.key});

  final Role role;

  @override
  Widget build(BuildContext context) => StatusPill(
    label: roleLabel(AppLocalizations.of(context), role),
    tone: role == Role.ADMIN ? PillTone.ok : PillTone.muted,
  );
}

/// The app's home after sign-in: the user's institutions.
class InstitutionsPage extends ConsumerWidget {
  const InstitutionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final list = ref.watch(institutionsProvider);
    final auth = ref.watch(authControllerProvider).value;
    final hasChildren = auth is SignedIn && auth.me.childrenCount > 0;

    final menu = PopupMenuButton<String>(
      key: const Key('menu'),
      tooltip: l.menuTooltip,
      onSelected: (v) {
        if (v == 'language') showLanguageSheet(context);
        if (v == 'logout') confirmLogout(context, ref);
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'language', key: const Key('language'), child: Text(l.languageLabel)),
        PopupMenuItem(value: 'logout', key: const Key('logout'), child: Text(l.logout)),
      ],
    );
    return LargeTitlePage(
      title: l.institutionsTitle,
      // Pushed from «المزيد»: a way back; the home after sign-in: none.
      back: GoRouter.of(context).canPop(),
      actions: [menu],
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('create'),
        onPressed: () => context.push('/institutions/new'),
        icon: const Icon(Icons.add),
        label: Text(l.createInstitution),
      ),
      bottomPadding: AppSize.fabClearance,
      slivers: list.when(
        loading: () => const [SliverToBoxAdapter(child: SkeletonList(shrinkWrap: true))],
        error: (e, _) => [
          SliverFillRemaining(
            hasScrollBody: false,
            child: LoadError(error: e, onRetry: () => ref.invalidate(institutionsProvider)),
          ),
        ],
        data: (items) => items.isEmpty
            ? [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KeyedSubtree(
                          key: const Key('institutionsEmpty'),
                          child: EmptyState(
                            icon: Icons.account_balance_outlined,
                            title: l.institutionsEmpty,
                            actionLabel: l.createInstitution,
                            actionKey: const Key('emptyCreate'),
                            onAction: () => context.push('/institutions/new'),
                          ),
                        ),
                        if (hasChildren)
                          OutlinedButton.icon(
                            key: const Key('emptyMyChildren'),
                            onPressed: () => context.go('/children'),
                            icon: const Icon(Icons.family_restroom),
                            label: Text(l.childrenTitle),
                          ),
                        // Clear of the floating button.
                        const SizedBox(height: AppSize.fabClearance),
                      ],
                    ),
                  ),
                ),
              ]
            : [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSize.fabClearance),
                  sliver: SliverList.list(
                    children: [
                      if (hasChildren) ...[
                        const GroupedCard(children: [_ChildrenCard()]),
                        const SizedBox(height: AppSpace.lg),
                      ],
                      GroupedCard(children: [for (final i in items) _InstitutionTile(institution: i)]),
                    ],
                  ),
                ),
              ],
      ),
    );
  }
}

/// The way to the user's children, for staff who are also parents.
class _ChildrenCard extends StatelessWidget {
  const _ChildrenCard();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppListRow(
      key: const Key('myChildren'),
      leading: const TopicDisc(Topic.parents, Icons.group_outlined),
      title: l.childrenTitle,
      chevron: true,
      onTap: () => context.go('/children'),
    );
  }
}

class _InstitutionTile extends ConsumerWidget {
  const _InstitutionTile({required this.institution});

  final InstitutionSummary institution;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final isAdmin = institution.roles.contains(Role.ADMIN);
    final id = institution.id;

    return AppListRow(
      key: Key('institution-$id'),
      avatarText: institution.name,
      title: institution.name,
      subtitleWidget: Padding(
        padding: const EdgeInsets.only(top: AppSpace.xs),
        child: Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.xs,
          children: [
            StatusPill(label: _kindLabel(l, institution.kind), tone: PillTone.muted),
            for (final r in institution.roles) RolePill(r),
          ],
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isAdmin) ...[
            IconButton(
              key: Key('members-$id'),
              tooltip: l.institutionMembers,
              icon: const Icon(Icons.group_outlined),
              // Members is a tab: select the institution, then `go` into the
              // shell. A `push` would build a second shell over this page.
              onPressed: () async {
                await ref.read(currentInstitutionProvider.notifier).select(id);
                if (context.mounted) context.go('/i/$id/members');
              },
            ),
            IconButton(
              key: Key('settings-$id'),
              tooltip: l.institutionSettings,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/i/$id/settings'),
            ),
          ],
        ],
      ),
      chevron: true,
      onTap: () async {
        await ref.read(currentInstitutionProvider.notifier).select(id);
        if (context.mounted) context.go('/');
      },
    );
  }
}
