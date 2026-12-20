import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../data/roster_errors.dart';
import '../data/roster_repository.dart';
import 'baseline_sheet.dart';
import 'move_class_sheet.dart';
import '../../../core/ui/app_back_button.dart';

class ClassPage extends ConsumerWidget {
  const ClassPage({super.key, required this.iid, required this.cid});

  final String iid;
  final String cid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final name = ref
        .watch(classesProvider(iid))
        .value
        ?.where((c) => c.id == cid)
        .firstOrNull
        ?.name;
    final students = ref.watch(classStudentsProvider(iid, cid));
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: Text(name ?? l.classTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('newStudent'),
        onPressed: () => context.push('/i/$iid/classes/$cid/students/new'),
        icon: const Icon(Icons.person_add),
        label: Text(l.newStudent),
      ),
      body: students.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => LoadError(
          error: e,
          onRetry: () => ref.invalidate(classStudentsProvider(iid, cid)),
        ),
        data: (all) {
          final items = all.where((s) => s.active).toList();
          if (items.isEmpty) {
            return Center(
              child: Text(l.studentsEmpty, key: const Key('studentsEmpty')),
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              for (final s in items)
                _StudentTile(iid: iid, cid: cid, student: s),
            ],
          );
        },
      ),
    );
  }
}

class _StudentTile extends ConsumerWidget {
  const _StudentTile({
    required this.iid,
    required this.cid,
    required this.student,
  });

  final String iid;
  final String cid;
  final StudentResponse student;

  Future<void> _deactivate(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final fullName = '${student.firstName} ${student.lastName}';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deactivateTitle),
        content: Text(l.deactivateBody(fullName)),
        actions: [
          TextButton(
            key: const Key('deactivateNo'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('deactivateYes'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.deactivateYes),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref
          .read(rosterRepositoryProvider)
          .deactivateStudent(iid, student.id);
    } catch (e) {
      if (!context.mounted) return;
      final msg = mapRosterProblem(e, l).general ?? l.genericError;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ListTile(
      key: Key('student-${student.id}'),
      minVerticalPadding: 12,
      title: Text('${student.firstName} ${student.lastName}'),
      onTap: () => context.push('/i/$iid/students/${student.id}'),
      trailing: PopupMenuButton<String>(
        key: Key('studentMenu-${student.id}'),
        onSelected: (v) {
          switch (v) {
            case 'edit':
              context.push('/i/$iid/students/${student.id}/edit');
            case 'move':
              showMoveClassSheet(context, iid: iid, student: student);
            case 'deactivate':
              _deactivate(context, ref);
            case 'baseline':
              showBaselineSheet(context, iid: iid, student: student);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            value: 'edit',
            key: Key('edit-${student.id}'),
            child: Text(l.editStudent),
          ),
          PopupMenuItem(
            value: 'move',
            key: Key('move-${student.id}'),
            child: Text(l.moveStudent),
          ),
          PopupMenuItem(
            value: 'baseline',
            key: Key('baseline-${student.id}'),
            child: Text(l.setBaseline),
          ),
          PopupMenuItem(
            value: 'deactivate',
            key: Key('deactivate-${student.id}'),
            child: Text(l.deactivateStudent),
          ),
        ],
      ),
    );
  }
}
