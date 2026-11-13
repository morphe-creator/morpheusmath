import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_cast.dart';

void main() {
  test('학습 결과 대사는 깨진 한글이 없다', () {
    for (final cast in SchoolCast.values) {
      for (final grade in ['S', 'A', 'B', 'C']) {
        for (final line in mathResultLines(cast, grade)) {
          expect(line.contains('?�'), isFalse, reason: '$cast $grade $line');
          expect(RegExp(r'[가-힣]').hasMatch(line), isTrue);
        }
      }
    }
  });

  test('은설 S 대사는 다정하다', () {
    final lines = mathResultLines(SchoolCast.eunseol, 'S');
    expect(lines.first, contains('잘했어'));
  });
}
