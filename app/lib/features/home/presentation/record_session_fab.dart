import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/section_header.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';

/// «تسجيل حصة»: straight to the record page with one class, a class picker
/// with several, hidden with none.
class RecordSessionFab extends StatelessWidget {
  const RecordSessionFab({super.key, required this.iid, required this.classes});

  final String iid;
  final List<HomeClassDto> classes;

  void _open(BuildContext context, String classId) => context.push('/i/$iid/classes/$classId/record');

  Future<void> _pick(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.lg),
          children: [
            SectionHeader(title: l.recordPickClass),
            for (final c in classes)
              ListTile(
                key: Key('recordPick-${c.classId}'),
                minTileHeight: AppSize.minTouch,
                title: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.of(sheet).pop(c.classId),
              ),
          ],
        ),
      ),
    );
    if (picked != null && context.mounted) _open(context, picked);
  }

  @override
  Widget build(BuildContext context) {
    if (classes.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return FloatingActionButton.extended(
      key: const Key('recordFab'),
      icon: const Icon(Icons.add),
      label: Text(l.recordSessionFab),
      onPressed: () => classes.length == 1 ? _open(context, classes.single.classId) : _pick(context),
    );
  }
}
