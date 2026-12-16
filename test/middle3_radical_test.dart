import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

import 'mid3_unit_checks.dart';

// 중3 근호를 포함한 식의 계산: 화면 글의 수식만 읽어 값을 다시 계산해 정답을 대조한다.
void main() {
  mid3UnitChecks(
    unitId: 'm3-radical',
    title: '근호를 포함한 식의 계산',
    treeIds: const ['중3-근호계산-01', '중3-근호계산-02', '중3-근호계산-03', '중3-근호계산-04'],
    appliedId: '중3-근호계산-응용',
    codes: const ['9수01-10'],
    legacy: const {'M-IRR-05', 'M-IRR-03', 'M-IRR-07', 'M-IRR-04', 'M-IRR-06', 'M-GEO-67'},
    prereqLabels: const ['중3 제곱근과 실수', '중2 식의 계산'],
    internalCode: 'M3-RAD',
  );

  test('√ 답 입력: 2√3 · 2√{3} · 2 √ 3 은 같은 답, 계수 1 은 생략 가능, 근호는 한 번만', () {
    final p = ElemProblem(prompt: 'q', answer: '2√{3}', explanation: '');
    expect(p.extraKeys, ['√']);
    expect(p.isCorrect('2√3'), isTrue);
    expect(p.isCorrect('2 √ 3'), isTrue);
    expect(p.isCorrect('2√{3}'), isTrue);
    expect(p.isCorrect('√12'), isFalse); // 가장 간단한 꼴로 답해야
    expect(p.isCorrect('3√2'), isFalse);
    expect(p.isCorrect('2√'), isFalse);
    final q = ElemProblem(prompt: 'q', answer: '−√{5}', explanation: '');
    expect(q.extraKeys, containsAll(['-', '√']));
    expect(q.isCorrect('-√5'), isTrue);
    expect(q.isCorrect('-1√5'), isTrue);
    expect(q.isCorrect('√5'), isFalse);
    expect(elemTypeKey('2√', '√'), '2√');
    expect(elemTypeKey('2', '√'), '2√');
    expect(elemRadicalInput('2√3'), '2√{3}');
    expect(elemRadicalInput('-√15'), '-√{15}');
    expect(elemRadicalInput('2√'), '2√');
    expect(elemRadicalInput('12'), '12');
    // 고르기 문항과 근호 없는 답에는 √ 키가 생기지 않는다(초등 · 중1 · 중2 숫자판 그대로).
    expect(ElemProblem(prompt: 'q', answer: '12', explanation: '').extraKeys, isEmpty);
    expect(ElemProblem(prompt: 'q', answer: '2√{3}', explanation: '', choices: const ['2√{3}', '3√{2}']).extraKeys, isEmpty);
  });

  test('근호 계산 읽기: 분배 괄호 · 유리화 · 근호 안 식', () {
    expect(elemSpeechText('√{2}(√{5} + √{2})를 계산하면?'), '루트 2 괄호 열고 루트 5 더하기 루트 2를 계산하면?');
    expect(elemSpeechText('{6/√{3}}의 분모를 유리화하면?'), '루트 3분의 6의 분모를 유리화하면?');
    expect(elemSpeechText('{3/2√{3}}'), '2 루트 3분의 3');
    expect(elemSpeechText('3√{14} = √{□}일 때'), '3 루트 14가 루트 네모일 때');
  });
}
