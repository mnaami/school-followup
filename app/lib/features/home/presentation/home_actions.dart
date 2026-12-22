import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/section_header.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Keys of the home's quick actions. «تسجيل حصة» keeps the key of the
/// floating button it replaces.
abstract final class HomeActionKeys {
  static const record = Key('recordFab');
  static const newStudent = Key('homeNewStudent');
  static const followUp = Key('homeFollowUp');
  static const more = Key('homeMore');
  static const newClass = Key('homeNewClass');
  static const members = Key('homeMembers');
  static const settings = Key('homeSettingsAction');
}

/// One of [classes]: the only one at once, else the one chosen in a sheet
/// (rows keyed `$keyPrefix-<classId>`); null when the sheet is closed.
Future<String?> pickHomeClass(BuildContext context, List<HomeClassDto> classes, {required String keyPrefix}) async {
  if (classes.length == 1) return classes.single.classId;
  final l = AppLocalizations.of(context);
  return showModalBottomSheet<String>(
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
              key: Key('$keyPrefix-${c.classId}'),
              minTileHeight: AppSize.minTouch,
              title: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => Navigator.of(sheet).pop(c.classId),
            ),
        ],
      ),
    ),
  );
}

/// «تسجيل حصة»: straight to the record page with one class, a class picker
/// with several.
Future<void> recordFromHome(BuildContext context, String iid, List<HomeClassDto> classes) async {
  final cid = await pickHomeClass(context, classes, keyPrefix: 'recordPick');
  if (cid != null && context.mounted) await context.push('/i/$iid/classes/$cid/record');
}

/// «طالب جديد»: the new-student page of the one class, or of the class
/// chosen among several.
Future<void> newStudentFromHome(BuildContext context, String iid, List<HomeClassDto> classes) async {
  final cid = await pickHomeClass(context, classes, keyPrefix: 'studentPick');
  if (cid != null && context.mounted) await context.push('/i/$iid/classes/$cid/students/new');
}
