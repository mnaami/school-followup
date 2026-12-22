import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/confirm_logout.dart';
import '../../../core/outbox/outbox_badge.dart';
import '../../../core/ui/app_list_row.dart';
import '../../../core/ui/grouped_card.dart';
import '../../../core/ui/initial_avatar.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/submit_button.dart';
import '../../../core/ui/tokens.dart';
import '../../../core/ui/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_scaffold.dart' show FormErrorText;
import '../../institutions/data/institutions_repository.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../data/roster_errors.dart';
import '../data/roster_repository.dart';

/// «حلقة جديدة»: the dialog that names a new class of [iid]. It closes
/// once the class is created.
Future<void> showNewClassDialog(BuildContext context, String iid) =>
    showDialog<void>(context: context, builder: (_) => _ClassNameDialog(iid: iid));

class ClassesPage extends ConsumerWidget {
  const ClassesPage({super.key, required this.iid});

  final String iid;

  void _newClass(BuildContext context) => showNewClassDialog(context, iid);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final isAdmin =
        ref.watch(rolesForProvider(iid)).value?.contains(Role.ADMIN) ?? false;
    final list = ref.watch(classesProvider(iid));
    return LargeTitlePage(
      title: l.classesTitle,
      actions: [
        const OutboxBadge(),
        PopupMenuButton<String>(
          key: const Key('menu'),
          tooltip: l.menuTooltip,
          onSelected: (v) async {
            switch (v) {
              case 'switch':
                await ref.read(currentInstitutionProvider.notifier).clear();
                if (context.mounted) context.go('/institutions');
              case 'members':
                // A tab of the shell: `go`, never `push`.
                context.go('/i/$iid/members');
              case 'settings':
                context.push('/i/$iid/settings');
              case 'logout':
                await confirmLogout(context, ref);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'switch',
              key: const Key('switchInstitution'),
              child: Text(l.switchInstitution),
            ),
            if (isAdmin)
              PopupMenuItem(
                value: 'members',
                key: const Key('menuMembers'),
                child: Text(l.institutionMembers),
              ),
            if (isAdmin)
              PopupMenuItem(
                value: 'settings',
                key: const Key('menuSettings'),
                child: Text(l.institutionSettings),
              ),
            PopupMenuItem(
              value: 'logout',
              key: const Key('logout'),
              child: Text(l.logout),
            ),
          ],
        ),
      ],
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              key: const Key('newClass'),
              onPressed: () => _newClass(context),
              icon: const Icon(Icons.add),
              label: Text(l.newClass),
            )
          : null,
      slivers: list.when(
        loading: () => const [SliverToBoxAdapter(child: SkeletonList(itemHeight: 120, shrinkWrap: true))],
        error: (e, _) => [
          SliverFillRemaining(
            hasScrollBody: false,
            child: LoadError(
              error: e,
              onRetry: () => ref.invalidate(classesProvider(iid)),
            ),
          ),
        ],
        data: (items) => items.isEmpty
            ? [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: KeyedSubtree(
                    key: const Key('classesEmpty'),
                    child: EmptyState(
                      icon: Icons.groups_outlined,
                      title: l.classesEmpty,
                      actionLabel: isAdmin ? l.classesEmptyCreate : null,
                      actionKey: const Key('emptyNewClass'),
                      onAction: isAdmin ? () => _newClass(context) : null,
                    ),
                  ),
                ),
              ]
            : [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.lg,
                    0,
                    AppSpace.lg,
                    AppSize.fabClearance,
                  ),
                  sliver: SliverList.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
                    itemBuilder: (_, i) => _ClassCard(iid: iid, cls: items[i], isAdmin: isAdmin),
                  ),
                ),
              ],
      ),
    );
  }
}

/// The two buttons of a class card share a 360 dp screen: Material's 16 + 24
/// around an icon and its label leave «Record session» no room for one line
/// (its label is about 98 dp of a 148 dp button); 8 on each side leave room.
const _cardButtonPadding = EdgeInsets.symmetric(horizontal: AppSpace.sm);

class _ClassCard extends ConsumerWidget {
  const _ClassCard({
    required this.iid,
    required this.cls,
    required this.isAdmin,
  });

  final String iid;
  final ClassResponse cls;
  final bool isAdmin;

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.archiveClassTitle),
        content: Text(l.archiveClassBody(cls.name)),
        actions: [
          TextButton(
            key: const Key('archiveNo'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('archiveYes'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.archiveClassYes),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(rosterRepositoryProvider).archiveClass(iid, cls.id);
    } catch (e) {
      if (!context.mounted) return;
      final msg = mapRosterProblem(e, l).general ?? l.genericError;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // The class, then its two actions, in one card.
    return GroupedCard(
      children: [
        AppListRow(
          key: Key('class-${cls.id}'),
          // The letter of the class's own name, not «ح» of «حلقة» for all.
          avatarText: classInitial(cls.name),
          title: cls.name,
          subtitle: l.classStudentCount(cls.studentCount),
          onTap: () => context.push('/i/$iid/classes/${cls.id}'),
          trailing: isAdmin
              ? PopupMenuButton<String>(
                  key: Key('classMenu-${cls.id}'),
                  onSelected: (v) {
                    switch (v) {
                      case 'rename':
                        showDialog<void>(
                          context: context,
                          builder: (_) =>
                              _ClassNameDialog(iid: iid, existing: cls),
                        );
                      case 'teachers':
                        showDialog<void>(
                          context: context,
                          builder: (_) => _TeachersDialog(iid: iid, cls: cls),
                        );
                      case 'archive':
                        _archive(context, ref);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'rename',
                      key: Key('rename-${cls.id}'),
                      child: Text(l.renameClass),
                    ),
                    PopupMenuItem(
                      value: 'teachers',
                      key: Key('teachers-${cls.id}'),
                      child: Text(l.assignTeachers),
                    ),
                    PopupMenuItem(
                      value: 'archive',
                      key: Key('archive-${cls.id}'),
                      child: Text(l.archiveClass),
                    ),
                  ],
                )
              : null,
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  key: Key('record-${cls.id}'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(
                      AppSize.minTouch,
                      AppSize.minTouch,
                    ),
                    padding: _cardButtonPadding,
                  ),
                  onPressed: () =>
                      context.push('/i/$iid/classes/${cls.id}/record'),
                  icon: const Icon(Icons.edit_note),
                  label: Text(l.recordAction),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: OutlinedButton.icon(
                  key: Key('overview-${cls.id}'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(
                      AppSize.minTouch,
                      AppSize.minTouch,
                    ),
                    padding: _cardButtonPadding,
                  ),
                  onPressed: () =>
                      context.push('/i/$iid/classes/${cls.id}/overview'),
                  icon: const Icon(Icons.grid_view),
                  label: Text(l.overviewAction),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Create (no [existing]) or rename a class.
class _ClassNameDialog extends ConsumerStatefulWidget {
  const _ClassNameDialog({required this.iid, this.existing});

  final String iid;
  final ClassResponse? existing;

  @override
  ConsumerState<_ClassNameDialog> createState() => _ClassNameDialogState();
}

class _ClassNameDialogState extends ConsumerState<_ClassNameDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final request = ClassRequest(
      (b) => b
        ..name = _name.text.trim()
        ..subjectHint = widget.existing?.subjectHint,
    );
    try {
      final repo = ref.read(rosterRepositoryProvider);
      if (widget.existing == null) {
        await repo.createClass(widget.iid, request);
      } else {
        await repo.updateClass(widget.iid, widget.existing!.id, request);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      final errs = mapRosterProblem(e, l);
      setState(() => _error = errs.fields['name'] ?? errs.general);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.existing == null ? l.newClass : l.renameClass),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('className'),
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(labelText: l.classNameLabel),
              validator: (v) =>
                  validateRequired(l, v) ??
                  ((v!.trim().length > 200) ? l.nameTooLong : null),
            ),
            const SizedBox(height: AppSpace.md),
            FormErrorText(_error),
            SubmitButton(
              key: const Key('classSave'),
              label: l.save,
              loading: _busy,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Multi-select of the institution's active TEACHER members.
class _TeachersDialog extends ConsumerStatefulWidget {
  const _TeachersDialog({required this.iid, required this.cls});

  final String iid;
  final ClassResponse cls;

  @override
  ConsumerState<_TeachersDialog> createState() => _TeachersDialogState();
}

class _TeachersDialogState extends ConsumerState<_TeachersDialog> {
  late final Set<String> _selected = widget.cls.teacherIds.toSet();
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // Drop teachers that are no longer selectable (disabled / not a teacher).
      final selectable = ref
          .read(membersProvider(widget.iid))
          .value
          ?.where(
            (m) =>
                m.status == MemberResponseStatusEnum.ACTIVE &&
                m.roles.contains(Role.TEACHER),
          )
          .map((m) => m.userId)
          .toSet();
      final ids = selectable == null
          ? _selected
          : _selected.intersection(selectable);
      await ref
          .read(rosterRepositoryProvider)
          .setTeachers(widget.iid, widget.cls.id, ids);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = mapRosterProblem(e, l).general);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final members = ref.watch(membersProvider(widget.iid));
    return AlertDialog(
      title: Text(l.teachersTitle),
      content: SizedBox(
        width: AppSize.dialogMaxWidth,
        child: members.when(
          loading: () => const SkeletonList(itemCount: 3, shrinkWrap: true),
          error: (e, _) => LoadError(
            error: e,
            onRetry: () => ref.invalidate(membersProvider(widget.iid)),
          ),
          data: (all) {
            final teachers = all
                .where(
                  (m) =>
                      m.status == MemberResponseStatusEnum.ACTIVE &&
                      m.roles.contains(Role.TEACHER),
                )
                .toList();
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (teachers.isEmpty) Text(l.noTeachers),
                  for (final m in teachers)
                    CheckboxListTile(
                      key: Key('teacher-${m.userId}'),
                      value: _selected.contains(m.userId),
                      title: Text(m.displayName),
                      onChanged: (v) => setState(
                        () => v == true
                            ? _selected.add(m.userId)
                            : _selected.remove(m.userId),
                      ),
                    ),
                  const SizedBox(height: AppSpace.sm),
                  FormErrorText(_error),
                  SubmitButton(
                    key: const Key('teachersSave'),
                    label: l.save,
                    loading: _busy,
                    onPressed: _save,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
