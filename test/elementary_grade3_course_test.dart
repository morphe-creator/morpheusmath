import 'package:flutter_test/flutter_test.dart';

import 'elementary_upper_kit.dart';

void main() {
  upperCourseTests(3, units: const [
    ('g3-addsub', 1, '덧셈과 뺄셈'),
    ('g3-plane', 1, '평면도형'),
    ('g3-div1', 1, '나눗셈'),
    ('g3-mul1', 1, '곱셈'),
    ('g3-lentime', 1, '길이와 시간'),
    ('g3-fracdec', 1, '분수와 소수'),
    ('g3-mul2', 2, '곱셈'),
    ('g3-div2', 2, '나눗셈'),
    ('g3-circle', 2, '원'),
    ('g3-frac2', 2, '분수'),
    ('g3-volwt', 2, '들이와 무게'),
    ('g3-picgraph', 2, '그림그래프'),
  ]);
  test('kit loaded', () => expect(kLegacyIds, contains('E-GEO-12')));
}
