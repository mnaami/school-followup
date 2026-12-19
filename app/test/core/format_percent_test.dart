import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/l10n/app_localizations.dart';
import 'package:school_followup/core/ui/format_percent.dart';

final l = lookupAppLocalizations(const Locale('ar'));

void main() {
  test('formatPercent shows one decimal and the Arabic percent sign', () {
    expect(formatPercent(0.0188, l), '1.9٪');
    expect(formatPercent(0, l), '0.0٪');
    expect(formatPercent(1, l), '100.0٪');
    expect(formatPercent(0.5, l), '50.0٪');
    expect(formatPercent(0.3333, l), '33.3٪');
  });

  test('formatPercent guards NaN, infinite, negative and rounding up', () {
    expect(formatPercent(double.nan, l), '0.0٪');
    expect(formatPercent(double.infinity, l), '100.0٪');
    expect(formatPercent(double.negativeInfinity, l), '0.0٪');
    expect(formatPercent(-0.2, l), '0.0٪');
    expect(formatPercent(-0.0, l), '0.0٪');
    expect(formatPercent(0.99995, l), '100.0٪');
    expect(formatPercent(1.5, l), '100.0٪');
  });
}
