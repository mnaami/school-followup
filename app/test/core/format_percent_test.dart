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
}
