import 'dart:convert';
import 'dart:io';

import 'package:school_followup/core/quran/quran_structure.dart';

/// Captured API JSON (see `test/fixtures/`), as the map the endpoint returns.
Map<String, dynamic> structureJson(Riwaya riwaya) {
  final file = File('test/fixtures/${riwaya.name}-structure.json');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

QuranStructure loadStructure(Riwaya riwaya) => QuranStructure.fromJson(structureJson(riwaya));
