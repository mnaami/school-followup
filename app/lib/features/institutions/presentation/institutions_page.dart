import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/confirm_logout.dart';
import '../../../l10n/app_localizations.dart';
import '../data/institutions_repository.dart';
import 'admin_gate.dart';

String roleLabel(AppLocalizations l, Role role) => role == Role.ADMIN ? l.roleAdmin : l.roleTeacher;

/// The app's home after sign-in: the user's institutions.
class InstitutionsPage extends ConsumerWidget {
  const InstitutionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final list = ref.watch(institutionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.institutionsTitle),
        actions: [
          PopupMenuButton<String>(
            key: const Key('menu'),
            tooltip: l.menuTooltip,
            onSelected: (v) {
              if (v == 'logout') confirmLogout(context, ref);
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'logout', key: const Key('logout'), child: Text(l.logout)),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('create'),
        onPressed: () => context.push('/institutions/new'),
        icon: const Icon(Icons.add),
        label: Text(l.createInstitution),
      ),
      body: list.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => LoadError(error: e, onRetry: () => ref.invalidate(institutionsProvider)),
        data: (items) => items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l.institutionsEmpty, key: const Key('institutionsEmpty'), textAlign: TextAlign.center),
                ),
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [for (final i in items) _InstitutionTile(institution: i)],
              ),
      ),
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

    return ListTile(
      key: Key('institution-$id'),
      minVerticalPadding: 12,
      title: Text(institution.name),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Wrap(
          spacing: 8,
          children: [for (final r in institution.roles) Chip(label: Text(roleLabel(l, r)))],
        ),
      ),
      trailing: isAdmin
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: Key('members-$id'),
                  tooltip: l.institutionMembers,
                  icon: const Icon(Icons.group_outlined),
                  onPressed: () => context.push('/i/$id/members'),
                ),
                IconButton(
                  key: Key('settings-$id'),
                  tooltip: l.institutionSettings,
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => context.push('/i/$id/settings'),
                ),
              ],
            )
          : null,
      onTap: () async {
        await ref.read(currentInstitutionProvider.notifier).select(id);
        if (context.mounted) context.go('/i/$id/classes');
      },
    );
  }
}
