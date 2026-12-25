/// D 교재 대조 2026-12-23: 공통수학1 인수분해 보강 (FAC-6).
/// 문제 원문 복제 없음. 고유 ID 및 활성화 스위치로 독립 제거 가능.
library;

import 'dart:math';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

const high1MultivarEnabled = true;
const high1MultivarDisabledIds = <String>{};

final high1MultivarGuide = ElemTwoPass(
  kind: '여러 문자가 있는 식의 인수분해',
  asked: '인수분해하여 곱의 꼴로 나타내요.',
  data: 'x의 차수는 2이고 y의 차수는 1이에요. y항의 계수와 y가 없는 부분을 각각 살펴봐요.',
  firstMove: '공통부분 치환과 달리 반복 괄호가 안 보이면, 차수가 더 낮은 문자 y를 기준으로 정리해요.',
  entryPrompt: '호롱이와 예제를 같이 풀어 볼까요, 바로 문제를 풀까요?',
  workedExample: (id: 'FAC-6-DEMO', prompt: '2x² − 2xy + 11x − 6y + 15를 인수분해해요.', summary: 'y를 기준으로 −2(x + 3)y + (x + 3)(2x + 5). 공통인수 x + 3을 묶으면 (x + 3)(2x − 2y + 5).'),
  steps: [
    ElemTwoPassStep(ask: '두 문자 중 차수가 더 낮아 일차식으로 정리할 수 있는 문자는 무엇일까요?', choices: ['x', 'y', '둘 다 3차'], answer: 1, ifRight: 'y는 1차라 계수와 상수부분으로 나누기 쉬워요.', ifWrong: 'x²와 y항의 최고차수를 비교해 봐요.', board: 'y의 차수 1, x의 차수 2'),
    ElemTwoPassStep(ask: 'y의 계수 −2x − 6을 인수분해하면?', choices: ['−2(x − 3)', '2(x + 3)', '−2(x + 3)'], answer: 2, ifRight: '−2를 묶으면 x + 3이 남아요.', ifWrong: '−2로 각 항을 나누면 부호가 어떻게 될까요?', board: '−2xy − 6y = −2(x + 3)y'),
    ElemTwoPassStep(ask: 'y가 없는 2x² + 11x + 15의 인수는?', choices: ['(x + 3)(2x + 5)', '(x − 3)(2x + 5)', '(x + 5)(2x + 3)'], answer: 0, ifRight: '전개하면 가운데 항이 11x예요. 앞에서 찾은 x + 3도 보이지요?', ifWrong: '가운데 항과 상수항을 전개해서 비교해요.', board: '2x² + 11x + 15 = (x + 3)(2x + 5)'),
  ],
  alternatives: [ElemTwoPassAlt(name: '분배법칙으로 보기 검산', how: '각 보기를 전개해 xy항, y항, 상수항부터 비교할 수도 있어요.')],
  comparison: '보기 검산은 빠를 때도 있지만, 직접 인수분해해야 하면 낮은 차수 문자로 정리하는 편이 체계적이에요.',
  whyNot: '차수가 낮은 문자를 골라도 두 부분의 공통인수가 없으면 이 방법만으로 곱으로 묶을 수 없어요. 다른 인수분해 전략을 검토해요.',
  handoff: '이제 새로운 문제에서도 어떤 문자의 차수가 낮은지 확인하고 두 부분의 공통인수를 찾아요.',
);

final high1MultivarItems = <({String id, ElemProblem problem})>[
  (id: 'H1-POLY-05-F-01', problem: ElemProblem(prompt: '다음 식을 인수분해하면? x² + 3xy + 6x + 6y + 8', answer: '(x + 2)(x + 3y + 4)', choices: ['(x − 2)(x + 3y + 4)', '(x + 2)(x − 3y + 4)', '(x + 2)(x + 3y + 4)', '(x + 2)(x + 3y − 4)', '(x + 3)(x + 3y + 4)'], explanation: 'y의 차수는 1이라 y항을 먼저 모으면 3xy + 6y = 3y(x + 2)이에요. 나머지는 x² + 6x + 8 = (x + 2)(x + 4)예요. 공통인수 x + 2를 묶으면 (x + 2)(x + 3y + 4)이 돼요.', twoPass: high1MultivarGuide)),
  (id: 'H1-POLY-05-F-02', problem: ElemProblem(prompt: '다음 식을 인수분해하면? 2x² + xy + 5x + 4y − 12', answer: '(x + 4)(2x + y − 3)', choices: ['(x + 4)(2x + y − 3)', '(x − 4)(2x + y − 3)', '(x + 4)(2x − y − 3)', '(x + 4)(2x + y + 3)', '(x + 5)(2x + y − 3)'], explanation: 'y의 차수는 1이라 y항을 먼저 모으면 xy + 4y = y(x + 4)이에요. 나머지는 2x² + 5x − 12 = (x + 4)(2x − 3)예요. 공통인수 x + 4를 묶으면 (x + 4)(2x + y − 3)이 돼요.', twoPass: high1MultivarGuide)),
  (id: 'H1-POLY-05-F-03', problem: ElemProblem(prompt: '다음 식을 인수분해하면? 3x² − 2xy + 8x − 2y + 5', answer: '(x + 1)(3x − 2y + 5)', choices: ['(x − 1)(3x − 2y + 5)', '(x + 1)(3x + 2y + 5)', '(x + 1)(3x − 2y − 5)', '(x + 2)(3x − 2y + 5)', '(x + 1)(3x − 2y + 5)'], explanation: 'y의 차수는 1이라 y항을 먼저 모으면 −2xy − 2y = −2y(x + 1)이에요. 나머지는 3x² + 8x + 5 = (x + 1)(3x + 5)예요. 공통인수 x + 1을 묶으면 (x + 1)(3x − 2y + 5)이 돼요.', twoPass: high1MultivarGuide)),
  (id: 'H1-POLY-05-F-04', problem: ElemProblem(prompt: '다음 식을 인수분해하면? 2x² + 4xy + 7x + 12y + 3', answer: '(x + 3)(2x + 4y + 1)', choices: ['(x − 3)(2x + 4y + 1)', '(x + 3)(2x + 4y + 1)', '(x + 3)(2x − 4y + 1)', '(x + 3)(2x + 4y − 1)', '(x + 4)(2x + 4y + 1)'], explanation: 'y의 차수는 1이라 y항을 먼저 모으면 4xy + 12y = 4y(x + 3)이에요. 나머지는 2x² + 7x + 3 = (x + 3)(2x + 1)예요. 공통인수 x + 3을 묶으면 (x + 3)(2x + 4y + 1)이 돼요.', twoPass: high1MultivarGuide)),
  (id: 'H1-POLY-05-F-05', problem: ElemProblem(prompt: '다음 식을 인수분해하면? x² − 3xy + 7x − 15y + 10', answer: '(x + 5)(x − 3y + 2)', choices: ['(x − 5)(x − 3y + 2)', '(x + 5)(x + 3y + 2)', '(x + 5)(x − 3y − 2)', '(x + 5)(x − 3y + 2)', '(x + 6)(x − 3y + 2)'], explanation: 'y의 차수는 1이라 y항을 먼저 모으면 −3xy − 15y = −3y(x + 5)이에요. 나머지는 x² + 7x + 10 = (x + 5)(x + 2)예요. 공통인수 x + 5를 묶으면 (x + 5)(x − 3y + 2)이 돼요.', twoPass: high1MultivarGuide)),
  (id: 'H1-POLY-05-F-06', problem: ElemProblem(prompt: '다음 식을 인수분해하면? 3x² + 2xy + x + 4y − 10', answer: '(x + 2)(3x + 2y − 5)', choices: ['(x − 2)(3x + 2y − 5)', '(x + 2)(3x + 2y − 5)', '(x + 2)(3x − 2y − 5)', '(x + 2)(3x + 2y + 5)', '(x + 3)(3x + 2y − 5)'], explanation: 'y의 차수는 1이라 y항을 먼저 모으면 2xy + 4y = 2y(x + 2)이에요. 나머지는 3x² + x − 10 = (x + 2)(3x − 5)예요. 공통인수 x + 2를 묶으면 (x + 2)(3x + 2y − 5)이 돼요.', twoPass: high1MultivarGuide)),
  (id: 'H1-POLY-05-F-07', problem: ElemProblem(prompt: '다음 식을 인수분해하면? 2x² + 3xy + 3x − 6y − 14', answer: '(x − 2)(2x + 3y + 7)', choices: ['(x + 2)(2x + 3y + 7)', '(x − 2)(2x − 3y + 7)', '(x − 2)(2x + 3y − 7)', '(x − 1)(2x + 3y + 7)', '(x − 2)(2x + 3y + 7)'], explanation: 'y의 차수는 1이라 y항을 먼저 모으면 3xy − 6y = 3y(x − 2)이에요. 나머지는 2x² + 3x − 14 = (x − 2)(2x + 7)예요. 공통인수 x − 2를 묶으면 (x − 2)(2x + 3y + 7)이 돼요.', twoPass: high1MultivarGuide)),
  (id: 'H1-POLY-05-F-08', problem: ElemProblem(prompt: '다음 식을 인수분해하면? x² − 2xy − 7x + 6y + 12', answer: '(x − 3)(x − 2y − 4)', choices: ['(x + 3)(x − 2y − 4)', '(x − 3)(x + 2y − 4)', '(x − 3)(x − 2y − 4)', '(x − 3)(x − 2y + 4)', '(x − 2)(x − 2y − 4)'], explanation: 'y의 차수는 1이라 y항을 먼저 모으면 −2xy + 6y = −2y(x − 3)이에요. 나머지는 x² − 7x + 12 = (x − 3)(x − 4)예요. 공통인수 x − 3을 묶으면 (x − 3)(x − 2y − 4)이 돼요.', twoPass: high1MultivarGuide)),
  (id: 'H1-POLY-05-F-09', problem: ElemProblem(prompt: '다음 식을 인수분해하면? 3x² − xy + 10x − 4y − 8', answer: '(x + 4)(3x − y − 2)', choices: ['(x − 4)(3x − y − 2)', '(x + 4)(3x + y − 2)', '(x + 4)(3x − y + 2)', '(x + 4)(3x − y − 2)', '(x + 5)(3x − y − 2)'], explanation: 'y의 차수는 1이라 y항을 먼저 모으면 −xy − 4y = −y(x + 4)이에요. 나머지는 3x² + 10x − 8 = (x + 4)(3x − 2)예요. 공통인수 x + 4를 묶으면 (x + 4)(3x − y − 2)이 돼요.', twoPass: high1MultivarGuide)),
  (id: 'H1-POLY-05-F-10', problem: ElemProblem(prompt: '다음 식을 인수분해하면? 2x² + 5xy − 5x − 20y − 12', answer: '(x − 4)(2x + 5y + 3)', choices: ['(x − 4)(2x + 5y + 3)', '(x + 4)(2x + 5y + 3)', '(x − 4)(2x − 5y + 3)', '(x − 4)(2x + 5y − 3)', '(x − 3)(2x + 5y + 3)'], explanation: 'y의 차수는 1이라 y항을 먼저 모으면 5xy − 20y = 5y(x − 4)이에요. 나머지는 2x² − 5x − 12 = (x − 4)(2x + 3)예요. 공통인수 x − 4를 묶으면 (x − 4)(2x + 5y + 3)이 돼요.', twoPass: high1MultivarGuide)),
];

List<({String id, ElemProblem problem})> high1MultivarActiveItems({Set<String> disabledIds = high1MultivarDisabledIds}) =>
    high1MultivarItems.where((i) => !disabledIds.contains(i.id)).toList(growable: false);

ElemProblem high1MultivarProblem(Random random, int index) {
  final active = high1MultivarActiveItems();
  return active[index % active.length].problem;
}

/// 유한 문항 은행의 실제 활성 개수로 한 회를 제한하며 진도 키는 보존한다.
ElemStage? high1MultivarStage({Set<String> disabledIds = high1MultivarDisabledIds}) {
  if (!high1MultivarEnabled) return null;
  final active = high1MultivarActiveItems(disabledIds: disabledIds);
  if (active.isEmpty) return null;
  return ElemStage(
    id: '고1-다항식-05/compute6',
    kind: ElemStageKind.compute,
    title: '여러 문자의 인수분해',
    seconds: 65,
    typeId: 'H1-POLY-05-F',
    questionCount: active.length,
    passCorrect: (active.length * 0.9).ceil(),
    maxUniqueQuestions: active.length,
    gen: (_, index) => active[index % active.length].problem,
  );
}
