import 'package:dio/dio.dart';

import '../../l10n/app_localizations.dart';

/// What a failed request means for a form: messages under fields plus an
/// optional message for the form as a whole.
class FormErrors {
  const FormErrors({this.fields = const {}, this.general});

  final Map<String, String> fields;
  final String? general;
}

const _defaultFields = {'email', 'password', 'displayName', 'newPassword'};

/// Turns an API failure into Arabic form errors.
///
/// * 400 with an `errors` map → one message per known field (the server's
///   English text is never shown); unknown fields (and `token`) collapse into
///   [FormErrors.general].
/// * 429 (rate limited) → the too-many-requests message.
/// * a status listed in [byStatus] → that message (e.g. 401 on login).
/// * no response (offline, timeout) → the connectivity message.
/// * anything else → the generic message.
FormErrors mapProblem(
  Object error,
  AppLocalizations l, {
  Map<int, String> byStatus = const {},
  Set<String> knownFields = _defaultFields,
}) {
  if (error is! DioException) return FormErrors(general: l.genericError);
  final status = error.response?.statusCode;
  if (status == null) return FormErrors(general: l.networkError);

  if (status == 429) return FormErrors(general: l.tooManyRequests);

  final data = error.response?.data;
  if (status == 400 && data is Map && data['errors'] is Map) {
    final fields = <String, String>{};
    var unmatched = false;
    for (final name in (data['errors'] as Map).keys.map((k) => k.toString())) {
      // A `token` error has no field on screen: it belongs to the form as a whole.
      if (name != 'token' && knownFields.contains(name)) {
        fields[name] = name == 'email' ? l.invalidEmail : l.invalidValue;
      } else {
        unmatched = true;
      }
    }
    return FormErrors(fields: fields, general: unmatched || fields.isEmpty ? l.invalidValue : null);
  }

  return FormErrors(general: byStatus[status] ?? l.genericError);
}
