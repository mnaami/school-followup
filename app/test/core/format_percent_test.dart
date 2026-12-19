import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/format_percent.dart';

void main() {
  test('formatPercent shows one decimal and the Arabic percent sign', () {
    expect(formatPercent(0.0188), '1.9٪');
    expect(formatPercent(0), '0.0٪');
    expect(formatPercent(1), '100.0٪');
    expect(formatPercent(0.5), '50.0٪');
    expect(formatPercent(0.3333), '33.3٪');
  });

  test('formatPercent guards NaN, infinite, negative and rounding up', () {
    expect(formatPercent(double.nan), '0.0٪');
    expect(formatPercent(double.infinity), '100.0٪');
    expect(formatPercent(double.negativeInfinity), '0.0٪');
    expect(formatPercent(-0.2), '0.0٪');
    expect(formatPercent(-0.0), '0.0٪');
    expect(formatPercent(0.99995), '100.0٪');
    expect(formatPercent(1.5), '100.0٪');
  });
}
