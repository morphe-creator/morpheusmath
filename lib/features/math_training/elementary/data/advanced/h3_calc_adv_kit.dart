/// 고3 「미적분Ⅱ」 심화 사다리(수열의 극한 · 여러 가지 미분법 · 여러 가지 적분법) 공용 틀.
///
/// - 합답형: 〈보기〉 ㄱ · ㄴ · ㄷ([hapQ]) + 발상 트리거.
/// - 풀이 비교: 두 풀이를 나란히 보여 주고, 어느 풀이가 왜 옳은지 · 왜 더 나은지 논의하듯 설명한다.
///   풀이 줄은 늘 「풀이 N: … 값은 V이다.」 꼴로 끝나고, 틀린 풀이는 늘 참값과 다른 값을 낸다.
/// - 고난도 문항 풀이: 「풀이 → 왜 이렇게 풀까요? → 다른 풀이와 비교 → 앞 개념 연결 → 발상 트리거」 순서로 쓴다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high3_calc_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

ElemAdvancedItem calcItem(ElemProblem p) => ElemAdvancedItem(p);

/// 목표 참 · 거짓 조합.
List<bool> calcTarget(Random r) => pick(r, kHapTargets);

const List<String> kCalcCmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
  '두 풀이의 답은 같지만 풀이 2는 성립하지 않는 성질을 썼다.',
];

/// 문항 풀이 끝에 발상 트리거를 붙인다.
ElemAdvancedItem calcTrig(ElemProblem p, String trigger) => calcItem(ElemProblem(
    prompt: p.prompt, answer: p.answer, choices: p.choices, figure: p.figure, solutionFigure: p.solutionFigure, explanation: '${p.explanation}\n발상 트리거: $trigger'));

/// 〈보기〉 ㄱ · ㄴ · ㄷ 합답형 + 발상 트리거.
ElemAdvancedItem calcHap(String lead, List<HapStmt> stmts, String trigger, {ElemFigure? figure}) => calcTrig(hapQ(lead, stmts, figure: figure), trigger);

/// 고난도 문항 풀이 글: 풀이 · 왜 · 다른 풀이와 비교 · 앞 개념 연결.
String deepWhy(String solve, String why, String compare, String link) =>
    '$solve\n왜 이렇게 풀까요? $why\n다른 풀이와 비교: $compare\n앞 개념 연결: $link';

/// 풀이 비교 문항: variant 0 둘 다 옳음, 1 풀이 1만, 2 풀이 2만, 3 둘 다 틀림.
/// [good]은 옳은 두 풀이, [bad]는 틀린 두 풀이(각각 「풀이 1: …」 · 「풀이 2: …」 줄).
/// [ans]는 참값 글, [better]는 두 옳은 풀이를 견줘 어느 쪽이 왜 더 나은지, [bad1] · [bad2]는 틀린 풀이가 어디서 틀렸는지.
ElemAdvancedItem calcCompare(Random r, String lead, (String, String) good, (String, String) bad,
    {required String ans, required String better, required String bad1, required String bad2, required String trigger}) {
  final variant = r.nextInt(4);
  final (g1, g2) = good;
  final (b1, b2) = bad;
  final (s1, s2) = switch (variant) { 0 => (g1, g2), 1 => (g1, b2), 2 => (b1, g2), _ => (b1, b2) };
  final answer = switch (variant) { 0 => kCalcCmpChoices[2], 1 => kCalcCmpChoices[0], 2 => kCalcCmpChoices[1], _ => kCalcCmpChoices[3] };
  final head = switch (variant) {
    0 => '두 풀이 모두 옳아요. 답은 ${fyo(ans)}.',
    1 => '풀이 1만 옳아요. 답은 ${fyo(ans)}. 풀이 2는 $bad2',
    2 => '풀이 2만 옳아요. 답은 ${fyo(ans)}. 풀이 1은 $bad1',
    _ => '두 풀이 모두 옳지 않아요. 답은 ${fyo(ans)}. 풀이 1은 $bad1 풀이 2는 $bad2',
  };
  return calcItem(h1Fixed('$lead 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, kCalcCmpChoices,
      '$head\n두 풀이 비교: $better\n발상 트리거: $trigger'));
}

/// 심화 생성기 출력에 [tidyProblem](기약분수 정리)을 씌운다.
ElemAdvancedGen tidyAdv(ElemAdvancedGen g) => (r, i) {
      final it = g(r, i);
      return ElemAdvancedItem(tidyProblem(it.problem), facts: it.facts, bound: it.bound, boundMax: it.boundMax);
    };
