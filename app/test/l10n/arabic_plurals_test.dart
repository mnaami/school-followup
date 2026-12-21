import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/format_number.dart';
import 'package:school_followup/l10n/app_localizations.dart';

/// Arabic counted nouns: one, two, 3–10 (plural), 11–99 (singular
/// accusative) and 100 (singular genitive) each take their own form.
void main() {
  final l = lookupAppLocalizations(const Locale('ar'));

  test('students in a class', () {
    expect(l.homeClassStudents(1), 'طالب واحد');
    expect(l.homeClassStudents(2), 'طالبان');
    expect(l.homeClassStudents(3), '3 طلاب');
    expect(l.homeClassStudents(11), '11 طالبًا');
    expect(l.homeClassStudents(100), '100 طالب');
    expect(l.homeClassStudents(0), 'لا طلاب');
  });

  test('students with the last session', () {
    expect(l.homeClassLine(1, 'أمس'), 'طالب واحد · آخر حصة أمس');
    expect(l.homeClassLine(2, 'أمس'), 'طالبان · آخر حصة أمس');
    expect(l.homeClassLine(3, 'أمس'), '3 طلاب · آخر حصة أمس');
    expect(l.homeClassLine(11, 'أمس'), '11 طالبًا · آخر حصة أمس');
    expect(l.homeClassLine(100, 'أمس'), '100 طالب · آخر حصة أمس');
  });

  test('days without a session', () {
    expect(l.adminStaleDays(1), 'لا حصص منذ يوم');
    expect(l.adminStaleDays(2), 'لا حصص منذ يومين');
    expect(l.adminStaleDays(3), 'لا حصص منذ 3 أيام');
    expect(l.adminStaleDays(11), 'لا حصص منذ 11 يومًا');
    expect(l.adminStaleDays(100), 'لا حصص منذ 100 يوم');
  });

  test('pending invitations', () {
    expect(l.adminPendingRow(1), 'دعوة واحدة لم تُقبل بعد');
    expect(l.adminPendingRow(2), 'دعوتان لم تُقبلا بعد');
    expect(l.adminPendingRow(3), '3 دعوات لم تُقبل بعد');
    expect(l.adminPendingRow(11), '11 دعوة لم تُقبل بعد');
    expect(l.adminPendingRow(100), '100 دعوة لم تُقبل بعد');
  });

  test('students present at a session', () {
    expect(l.classSessionPresent(1), 'حاضر واحد');
    expect(l.classSessionPresent(2), 'حاضران');
    expect(l.classSessionPresent(3), '3 حاضرين');
    expect(l.classSessionPresent(11), '11 حاضرًا');
    expect(l.classSessionPresent(100), '100 حاضر');
  });

  test('hizb counts, with decimals read as the plain singular', () {
    expect(formatHizbCount(0.6, l), '0.6 حزب');
    expect(formatHizbCount(1, l), 'حزب واحد');
    expect(formatHizbCount(2, l), 'حزبان');
    expect(formatHizbCount(3, l), '3 أحزاب');
    expect(formatHizbCount(11, l), '11 حزبًا');
    expect(formatHizbCount(100, l), '100 حزب');
    expect(formatHizbCount(3.5, l), '3.5 حزب');
    expect(formatHizbCount(2.04, l), 'حزبان'); // rounds to the shown tenth first
    expect(formatHizbCount(0, l), '0 حزب');
  });
}
