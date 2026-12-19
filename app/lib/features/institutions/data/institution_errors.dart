import 'package:dio/dio.dart';

import '../../../core/ui/problem_mapper.dart';
import '../../../l10n/app_localizations.dart';

const _institutionFields = {'name', 'city', 'kind', 'defaultRiwaya', 'revisionIntervalDays', 'timezone'};

/// The backend's known English `detail` texts for business-rule 400s, in one
/// place, mapped to Arabic. The server text itself is never shown.
String? _knownDetail(String detail, AppLocalizations l) {
  final d = detail.toLowerCase();
  if (d.contains('at least one active admin')) return l.errLastAdmin;
  if (d.contains('default riwaya cannot change')) {
    return d.contains('target range') ? l.errRiwayaLockTarget : l.errRiwayaLockEntries;
  }
  return null;
}

/// Maps a failed institution / member / invitation request to Arabic form errors.
FormErrors mapInstitutionProblem(Object error, AppLocalizations l) {
  if (error is DioException && error.response?.statusCode == 400) {
    final data = error.response?.data;
    final detail = data is Map ? data['detail'] : null;
    if (detail is String) {
      final known = _knownDetail(detail, l);
      if (known != null) return FormErrors(general: known);
    }
  }
  return mapProblem(
    error,
    l,
    byStatus: {403: l.forbiddenError, 409: l.errAlreadyMember},
    knownFields: {'email', ..._institutionFields},
  );
}
