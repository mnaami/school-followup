import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/initial_avatar.dart';

void main() {
  test('a class shows the letter of its own name, not of «حلقة» or «ال»', () {
    expect(classInitial('حلقة عمر بن الخطاب'), 'ع');
    expect(classInitial('حلقة البراعم'), 'ب');
    expect(classInitial('حلقة خالد'), 'خ');
    expect(classInitial('البراعم'), 'ب');
    expect(classInitial('حلقة'), 'ح');
    expect(classInitial('Morning group'), 'M');
  });

  test('edge cases fall back to the first letter', () {
    expect(classInitial('  حلقة   النور '), 'ن');
    expect(classInitial('ال'), 'ا', reason: 'nothing would stay after the article');
    expect(classInitial('حلقة ال'), 'ا');
    expect(classInitial('الب'), 'ا', reason: 'one letter would stay');
    expect(classInitial(''), '');
  });
}
