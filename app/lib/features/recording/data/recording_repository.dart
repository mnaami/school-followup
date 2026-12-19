import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api.dart';
import '../../../core/quran/quran_structure.dart';
import '../../roster/data/roster_repository.dart' show isoDate;
import '../domain/recording_draft.dart';

/// Id of the built-in QURAN subject (`BuiltInSubjects.QURAN_ID` on the server);
/// used only if the subject list has no `QURAN` code.
const builtInQuranSubjectId = '00000000-0000-7000-8000-000000000001';

/// A session template, converted for the draft.
class SessionTemplate {
  const SessionTemplate({required this.rows, required this.existingSessionIds});

  final List<TemplateRow> rows;

  /// Sessions already recorded for this class, subject and date (oldest first).
  final List<String> existingSessionIds;
}

/// Reads for the recording screen. Writes go through the outbox.
class RecordingRepository {
  RecordingRepository(this._ref);

  final Ref _ref;

  ApiClient get _api => _ref.read(apiClientProvider);

  /// Active subjects (the Quran one first).
  Future<List<SubjectResponse>> subjects(String iid) async {
    final res = await _api.getSubjectsApi().listSubjects(iid: iid);
    final list = res.data!.where((s) => !s.archived).toList();
    list.sort((a, b) => (a.kind == SubjectResponseKindEnum.QURAN ? 0 : 1)
        .compareTo(b.kind == SubjectResponseKindEnum.QURAN ? 0 : 1));
    return list;
  }

  /// Active rating levels, best first.
  Future<List<RatingLevelResponse>> ratingScale(String iid) async {
    final res = await _api.getRatingScaleApi().listRatingLevels(iid: iid);
    return res.data!.where((l) => !l.archived).toList()..sort((a, b) => b.rank.compareTo(a.rank));
  }

  /// [units] gives each student's tracking unit (the template has none);
  /// a student missing from it falls back to the small division.
  Future<SessionTemplate> template(
    String iid,
    String cid,
    String subjectId,
    DateTime date,
    Map<String, TrackingUnit> units,
  ) async {
    final res = await _api
        .getClassesApi()
        .getSessionTemplate(iid: iid, cid: cid, subject: subjectId, date: isoDate(date));
    final t = res.data!;
    return SessionTemplate(
      existingSessionIds: t.existingSessionIds.toList(),
      rows: [
        for (final s in t.students)
          TemplateRow(
            studentId: s.studentId,
            name: '${s.firstName} ${s.lastName}',
            riwaya: Riwaya.parse(s.riwaya.name),
            unit: units[s.studentId] ?? TrackingUnit.small,
            suggestedNew: s.suggestedNew == null ? null : (s.suggestedNew!.fromIdx, s.suggestedNew!.toIdx),
            suggestedRevision:
                s.suggestedRevision == null ? null : (s.suggestedRevision!.fromIdx, s.suggestedRevision!.toIdx),
            suggestedNewLabel: s.suggestedNew?.label,
            suggestedRevisionLabel: s.suggestedRevision?.label,
          ),
      ],
    );
  }

  /// A saved session as a PUT-shaped body (what [SessionDraft.loadSaved] takes).
  Future<Map<String, Object?>> session(String iid, String id) async {
    final s = (await _api.getSessionsApi().getSession(iid: iid, id: id)).data!;
    return {
      'classId': s.classId,
      'subjectId': s.subjectId,
      'date': s.date.toString(),
      'note': s.note,
      'students': [
        for (final st in s.students)
          {
            'studentId': st.studentId,
            'attendance': st.attendance.name,
            'teacherNote': st.teacherNote,
            'privateNote': st.privateNote,
            'entries': [
              for (final e in st.entries)
                {
                  'id': e.id,
                  'kind': e.kind.name,
                  'fromIdx': e.fromIdx,
                  'toIdx': e.toIdx,
                  'ratingLevelId': e.ratingLevelId,
                  'mistakesNote': e.mistakesNote,
                  'privateNote': e.privateNote,
                },
            ],
          },
      ],
    };
  }
}

final recordingRepositoryProvider = Provider<RecordingRepository>((ref) => RecordingRepository(ref));
