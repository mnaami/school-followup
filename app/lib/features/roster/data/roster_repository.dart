import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api.dart';
import '../../../core/auth/auth_controller.dart';

part 'roster_repository.g.dart';

/// The institution's active (non-archived) classes with student counts.
@riverpod
Future<List<ClassResponse>> classes(Ref ref, String iid) async {
  ref.watch(authControllerProvider);
  final res = await ref
      .watch(apiClientProvider)
      .getClassesApi()
      .listClasses(iid: iid);
  return res.data!.where((c) => !c.archived).toList();
}

/// The students of one class.
@riverpod
Future<List<StudentResponse>> classStudents(
  Ref ref,
  String iid,
  String cid,
) async {
  ref.watch(authControllerProvider);
  final res = await ref
      .watch(apiClientProvider)
      .getStudentsApi()
      .listStudents(iid: iid, classId: cid);
  return res.data!.toList();
}

@riverpod
Future<StudentResponse> student(Ref ref, String iid, String sid) async {
  ref.watch(authControllerProvider);
  final res = await ref
      .watch(apiClientProvider)
      .getStudentsApi()
      .getStudent(iid: iid, sid: sid);
  return res.data!;
}

/// Writes to the classes and students endpoints; refreshes the reads they affect.
class RosterRepository {
  RosterRepository(this._ref);

  final Ref _ref;

  ClassesApi get _classes => _ref.read(apiClientProvider).getClassesApi();
  StudentsApi get _students => _ref.read(apiClientProvider).getStudentsApi();

  void _classesChanged(String iid) {
    _ref.invalidate(classesProvider(iid));
  }

  void _studentsChanged(String iid) {
    _ref.invalidate(classStudentsProvider);
    _ref.invalidate(studentProvider);
    _classesChanged(iid); // student counts
  }

  Future<void> createClass(String iid, ClassRequest request) async {
    await _classes.createClass(iid: iid, classRequest: request);
    _classesChanged(iid);
  }

  Future<void> updateClass(String iid, String cid, ClassRequest request) async {
    await _classes.updateClass(iid: iid, cid: cid, classRequest: request);
    _classesChanged(iid);
  }

  Future<void> archiveClass(String iid, String cid) async {
    await _classes.archiveClass(iid: iid, cid: cid);
    _classesChanged(iid);
  }

  Future<void> setTeachers(
    String iid,
    String cid,
    Iterable<String> userIds,
  ) async {
    await _classes.setClassTeachers(
      iid: iid,
      cid: cid,
      teachersRequest: TeachersRequest((b) => b.userIds.replace(userIds)),
    );
    _classesChanged(iid);
  }

  Future<void> createStudent(String iid, StudentRequest request) async {
    await _students.createStudent(iid: iid, studentRequest: request);
    _studentsChanged(iid);
  }

  Future<void> updateStudent(
    String iid,
    String sid,
    StudentRequest request,
  ) async {
    await _students.updateStudent(iid: iid, sid: sid, studentRequest: request);
    _studentsChanged(iid);
  }

  Future<void> deactivateStudent(String iid, String sid) async {
    await _students.deactivateStudent(iid: iid, sid: sid);
    _studentsChanged(iid);
  }

  Future<void> moveStudent(
    String iid,
    String sid,
    String classId,
    String date,
  ) async {
    await _students.moveStudentClass(
      iid: iid,
      sid: sid,
      moveRequest: MoveRequest(
        (b) => b
          ..classId = classId
          ..date = date,
      ),
    );
    _studentsChanged(iid);
  }

  Future<void> replaceBaseline(
    String iid,
    String sid,
    List<(int, int)> ranges,
    String date,
  ) async {
    await _students.replaceBaseline(
      iid: iid,
      sid: sid,
      baselineRequest: BaselineRequest(
        (b) => b
          ..date = date
          ..ranges.replace([
            for (final r in ranges)
              Range(
                (x) => x
                  ..fromIdx = r.$1
                  ..toIdx = r.$2,
              ),
          ]),
      ),
    );
  }
}

final rosterRepositoryProvider = Provider<RosterRepository>(
  (ref) => RosterRepository(ref),
);

/// `yyyy-MM-dd` for the API.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
