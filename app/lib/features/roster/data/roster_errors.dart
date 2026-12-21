import 'package:dio/dio.dart';

import '../../../core/ui/problem_mapper.dart';
import '../../../l10n/app_localizations.dart';

const _studentFields = {
  'firstName',
  'lastName',
  'gender',
  'birthDate',
  'riwaya',
  'direction',
  'trackingUnit',
  'classId',
};

/// The backend's stable English `detail` fragments, mapped to Arabic. The
/// server text itself is never shown.
String? _knownDetail(String detail, AppLocalizations l) {
  final d = detail.toLowerCase();
  if (d.contains('class still has students')) {
    return l.errClassHasStudents;
  }
  if (d.contains('class is archived')) {
    return l.errClassArchived;
  }
  if (d.contains('a class with this name already exists')) {
    return l.errClassNameTaken;
  }
  if (d.contains('student is already in this class')) {
    return l.errAlreadyInClass;
  }
  if (d.contains('must not be in the future')) {
    return l.errFutureDate;
  }
  if (d.contains('before the current enrollment start')) {
    return l.errBeforeEnrollment;
  }
  if (d.contains('student is inactive')) {
    return l.errStudentInactive;
  }
  if (d.contains('riwaya cannot change after quran entries')) {
    return l.errRiwayaLockedEntries;
  }
  if (d.contains('invalid target range')) {
    return l.errInvalidTarget;
  }
  if (d.contains('not a teacher of this institution')) {
    return l.errNotTeacher;
  }
  if (d.contains('end must be after start')) {
    return l.slotErrOrder;
  }
  if (d.contains('same slot is listed twice')) {
    return l.slotErrDuplicate;
  }
  if (d.contains('at most 14 slots')) {
    return l.scheduleMax;
  }
  return null;
}

/// Maps a failed class / student request to Arabic form errors. [forbidden]
/// overrides the generic 403 message (e.g. for the baseline).
FormErrors mapRosterProblem(
  Object error,
  AppLocalizations l, {
  String? forbidden,
}) {
  if (error is DioException) {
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
    byStatus: {403: forbidden ?? l.forbiddenError, 409: l.errClassNameTaken},
    knownFields: {'name', ..._studentFields},
  );
}
