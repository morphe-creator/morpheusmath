import 'elementary_upper_kit.dart';

void main() {
  upperCourseTests(4, units: const [
    ('g4-bignum', 1, '큰 수'),
    ('g4-angle', 1, '각도'),
    ('g4-muldiv', 1, '곱셈과 나눗셈'),
    ('g4-move', 1, '평면도형의 이동'),
    ('g4-bar', 1, '막대그래프'),
    ('g4-rule', 1, '규칙과 관계'),
    ('g4-fracadd', 2, '분수의 덧셈과 뺄셈'),
    ('g4-tri', 2, '삼각형'),
    ('g4-decadd', 2, '소수의 덧셈과 뺄셈'),
    ('g4-quad', 2, '사각형'),
    ('g4-linegraph', 2, '꺾은선그래프'),
    ('g4-poly', 2, '다각형'),
  ]);
}
