import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Asks before throwing away unsaved changes: [body] says which, [stay] is the
/// button that keeps them. True to go ahead.
Future<bool> confirmDiscard(BuildContext context, {required String body, required String stay}) async {
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.recordUnsavedTitle),
      content: Text(body),
      actions: [
        TextButton(
          key: const Key('unsavedStay'),
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(stay),
        ),
        TextButton(
          key: const Key('unsavedDiscard'),
          style: TextButton.styleFrom(foregroundColor: Theme.of(ctx).colorScheme.error),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.recordUnsavedDiscard),
        ),
      ],
    ),
  );
  return ok ?? false;
}
