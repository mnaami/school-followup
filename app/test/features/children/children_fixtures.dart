import '../../core/fake_backend.dart';

/// A row of `GET /me/children`.
Map<String, Object?> childJson(
  String sid,
  String first,
  String last, {
  String institutionName = 'مسجد النور',
  String? className = 'القسم الأول',
  double percent = 0.25,
  String? reached = 'سورة الملك',
}) => {
  'studentId': sid,
  'firstName': first,
  'lastName': last,
  'institutionId': 'i1',
  'institutionName': institutionName,
  'className': className,
  'riwaya': 'WARSH',
  'relation': 'FATHER',
  'percent': percent,
  'reached': reached == null ? null : {'fromIdx': 1, 'toIdx': 20, 'label': reached},
};

/// A `GET /me/children/{sid}/progress` body (without the student id).
Map<String, Object?> childProgressJson() => {
  'riwaya': 'WARSH',
  'direction': 'BACKWARD',
  'trackingUnit': 'SURAH',
  'percent': 0.25,
  'targetPercent': null,
  'reached': {'fromIdx': 1, 'toIdx': 20, 'label': 'سورة الملك'},
  'nextNew': {'fromIdx': 21, 'toIdx': 30, 'label': 'سورة التحريم'},
  'needsRevision': [
    {'fromIdx': 1, 'toIdx': 5, 'label': 'سورة الإخلاص', 'since': '2026-11-01', 'weak': true},
  ],
  'hizbs': [
    for (var n = 1; n <= 60; n++)
      {'number': n, 'memorizedFraction': n == 1 ? 1.0 : 0.0, 'needsRevision': false},
  ],
  'memorized': <Object?>[],
};

/// Signs the fake in as a parent of [children] (and of nothing else when
/// [withInstitutions] is false).
FakeBackend parentBackend(
  List<Map<String, Object?>> children, {
  bool withInstitutions = false,
  String userId = 'u1',
  String displayName = 'ولي',
}) {
  final backend = FakeBackend()
    ..me = {...FakeBackend.meJson, 'id': userId, 'displayName': displayName, 'childrenCount': children.length}
    ..children = children;
  if (!withInstitutions) backend.institutions.clear();
  for (final c in children) {
    backend.childProgress[c['studentId']! as String] = childProgressJson();
  }
  return backend;
}
