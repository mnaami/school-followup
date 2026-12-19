import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/problem_mapper.dart';
import 'package:school_followup/core/ui/submit_button.dart';
import 'package:school_followup/l10n/app_localizations.dart';
import 'package:school_followup/l10n/app_localizations_ar.dart';

DioException _bad(Map<String, Object> errors) {
  final o = RequestOptions(path: '/x');
  return DioException(
    requestOptions: o,
    response: Response(
      requestOptions: o,
      statusCode: 400,
      data: {'errors': errors},
    ),
  );
}

void main() {
  final AppLocalizations l = AppLocalizationsAr();

  test('a lone token error goes to the general message', () {
    final e = mapProblem(_bad({'token': 'invalid'}), l);
    expect(e.fields, isEmpty);
    expect(e.general, l.invalidValue);
  });

  testWidgets('a loading SubmitButton keeps its accessible label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SubmitButton(label: 'حفظ', loading: true, onPressed: () {}),
        ),
      ),
    );
    expect(find.bySemanticsLabel('حفظ'), findsOneWidget);
    handle.dispose();
  });
}
