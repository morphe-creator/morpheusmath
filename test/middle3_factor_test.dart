import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

import 'mid3_alg_verify.dart';
import 'mid3_unit_checks.dart';

// 중3 다항식의 곱셈과 인수분해: 화면 글의 식을 x, y 여러 값에서 직접 계산해 정답 · 보기를 대조한다.
void main() {
  mid3UnitChecks(
    unitId: 'm3-factor',
    title: '다항식의 곱셈과 인수분해',
    treeIds: const ['중3-인수분해-01', '중3-인수분해-02', '중3-인수분해-03', '중3-인수분해-04'],
    appliedId: '중3-인수분해-응용',
    codes: const ['9수02-19'],
    legacy: const {'M-POLY-12', 'M-POLY-18', 'M-POLY-13', 'M-POLY-19', 'M-POLY-23', 'M-POLY-14', 'M-POLY-16', 'M-POLY-15', 'M-POLY-17', 'M-POLY-21', 'M-POLY-22'},
    prereqLabels: const ['중2 식의 계산', '중3 근호를 포함한 식의 계산'],
    internalCode: 'M3-FAC',
    verify: verifyAlg,
  );

  test('검산기: 끝까지 인수분해했는지 · 곱 꼴인지', () {
    expect(fullyFactored('3(x + 3)(x − 3)'), isTrue);
    expect(fullyFactored('(3x + 9)(x − 3)'), isFalse);
    expect(fullyFactored('3(x^{2} − 9)'), isFalse);
    expect(fullyFactored('x^{2} − 9'), isFalse);
    expect(fullyFactored('6x(3x − 4)'), isTrue);
    expect(fullyFactored('(2x − 1)^{2}'), isTrue);
    expect(algOk('x^{2} − 9를 인수분해하면?', '(x + 3)(x − 3)'), isTrue);
    expect(algOk('x^{2} − 9를 인수분해하면?', '(x − 3)^{2}'), isFalse);
  });

  test('M-POLY-20(두 근의 제곱의 합 — 근과 계수의 관계)은 어느 중3 단원에도 잇지 않는다', () {
    final linked = {for (final u in ElemCourses.forGrade(9)!.units) for (final t in u.allTrees) ...t.legacyLevelIds};
    expect(linked.contains('M-POLY-20'), isFalse);
  });

  test('다항식 읽기: 괄호 · 제곱 · 빈칸', () {
    expect(elemSpeechText('(x + 4)^{2} = x^{2} + □x + 16일 때'), '괄호 열고 엑스 더하기 4 괄호 닫은 식의 제곱이 엑스의 제곱 더하기 네모 엑스 더하기 16일 때');
    expect(elemSpeechText('{1/√{3} + √{2}}의 분모를 유리화하면?'), '루트 3 더하기 루트 2분의 1의 분모를 유리화하면?');
    expect(ElemProblem(prompt: 'q', answer: '4√{5}', explanation: '').extraKeys, contains('√'));
  });
}
