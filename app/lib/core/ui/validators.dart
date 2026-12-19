import 'dart:convert';

import '../../l10n/app_localizations.dart';

final _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(AppLocalizations l, String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return l.requiredField;
  return _emailShape.hasMatch(v) ? null : l.invalidEmail;
}

/// Mirrors the server: at least 8 characters and at most 72 UTF-8 bytes.
String? validateNewPassword(AppLocalizations l, String? value) {
  final v = value ?? '';
  if (v.isEmpty) return l.requiredField;
  if (v.runes.length < 8) return l.passwordTooShort;
  if (utf8.encode(v).length > 72) return l.passwordTooLong;
  return null;
}

String? validateRequired(AppLocalizations l, String? value) =>
    (value?.trim().isEmpty ?? true) ? l.requiredField : null;
