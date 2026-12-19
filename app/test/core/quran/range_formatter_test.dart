import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/quran/quran_structure.dart';
import 'package:school_followup/core/quran/range_formatter.dart';

import 'structure_fixtures.dart';

void main() {
  final rows = (jsonDecode(File('../fixtures/range-format.json').readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();
  final structures = {for (final r in Riwaya.values) r: loadStructure(r)};

  test('the shared fixture has rows', () => expect(rows, isNotEmpty));

  for (final row in rows) {
    final riwaya = Riwaya.parse(row['riwaya'] as String);
    final unit = TrackingUnit.parse(row['unit'] as String);
    final from = row['fromIdx'] as int;
    final to = row['toIdx'] as int;
    test('${row['riwaya']} ${row['unit']} $from..$to — ${row['note']}', () {
      expect(RangeFormatter.format(structures[riwaya]!, unit, from, to), row['expected']);
    });
  }

  test('rejects a range outside 1..ayahCount', () {
    final q = structures[Riwaya.warsh]!;
    expect(() => RangeFormatter.format(q, TrackingUnit.small, 0, 5), throwsArgumentError);
    expect(() => RangeFormatter.format(q, TrackingUnit.small, 1, q.ayahCount + 1), throwsArgumentError);
  });
}
