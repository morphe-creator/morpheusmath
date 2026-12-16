/// 고3 「인공지능 수학」 심화 사다리 공용 틀(미적분Ⅱ 사다리와 같은 모양).
///
/// - 합답형: 〈보기〉 ㄱ · ㄴ · ㄷ([hapQ]) + 발상 트리거.
/// - 풀이 비교: 「풀이 N: … 값은 V이다.」 두 줄을 견주고, 어느 풀이가 왜 옳은지 · 왜 더 나은지 논의하듯 설명한다.
/// - 고난도 문항 풀이: 「풀이 → 왜 이렇게 풀까요? → 다른 풀이와 비교 → 앞 개념 연결 → 발상 트리거」.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const List<String> kAiCmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
  '두 풀이의 답은 같지만 풀이 2는 성립하지 않는 성질을 썼다.',
];

/// 풀이 끝에 발상 트리거.
ElemAdvancedItem aiTrig(ElemProblem p, String trigger) => ElemAdvancedItem(ElemProblem(
    prompt: p.prompt, answer: p.answer, choices: p.choices, figure: p.figure, solutionFigure: p.solutionFigure, signed: p.signed, choiceFigures: p.choiceFigures, figurePlacement: p.figurePlacement, ox: p.ox, explanation: '${p.explanation}\n발상 트리거: $trigger'));

/// 합답형 한 문장 쌍: (참 문장, 참 이유, 거짓 문장, 거짓 이유). 문장은 `~다.`로 끝낸다.
typedef AiHapPair = (String, String, String, String);

/// 〈보기〉 ㄱ · ㄴ · ㄷ: [pairs] 가운데 셋을 골라 목표 참 · 거짓 조합대로 쓴다.
ElemAdvancedItem aiHap(Random r, String lead, List<AiHapPair> pairs, String trigger, {ElemFigure? figure}) {
  final want = pick(r, kHapTargets);
  final idx = ([for (var k = 0; k < pairs.length; k++) k]..shuffle(r)).take(3).toList();
  final stmts = <HapStmt>[
    for (var j = 0; j < 3; j++)
      want[j]
          ? (text: pairs[idx[j]].$1, truth: true, why: pairs[idx[j]].$2)
          : (text: pairs[idx[j]].$3, truth: false, why: pairs[idx[j]].$4),
  ];
  return aiTrig(hapQ(lead, stmts, figure: figure), trigger);
}

/// 고난도 문항 풀이 글.
String aiDeep(String solve, String why, String compare, String link) => '$solve\n왜 이렇게 풀까요? $why\n다른 풀이와 비교: $compare\n앞 개념 연결: $link';

/// 풀이 비교 문항. [good] · [bad]는 「풀이 1: … 값은 V이다.」 · 「풀이 2: …」 줄 쌍.
ElemAdvancedItem aiCompare(Random r, String lead, (String, String) good, (String, String) bad,
    {required String ans, required String better, required String bad1, required String bad2, required String trigger}) {
  final variant = r.nextInt(4);
  final (g1, g2) = good;
  final (b1, b2) = bad;
  final (s1, s2) = switch (variant) { 0 => (g1, g2), 1 => (g1, b2), 2 => (b1, g2), _ => (b1, b2) };
  final answer = switch (variant) { 0 => kAiCmpChoices[2], 1 => kAiCmpChoices[0], 2 => kAiCmpChoices[1], _ => kAiCmpChoices[3] };
  final head = switch (variant) {
    0 => '두 풀이 모두 옳아요. 답은 ${fyo(ans)}.',
    1 => '풀이 1만 옳아요. 답은 ${fyo(ans)}. 풀이 2는 $bad2',
    2 => '풀이 2만 옳아요. 답은 ${fyo(ans)}. 풀이 1은 $bad1',
    _ => '두 풀이 모두 옳지 않아요. 답은 ${fyo(ans)}. 풀이 1은 $bad1 풀이 2는 $bad2',
  };
  return ElemAdvancedItem(h1Fixed('$lead 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, kAiCmpChoices,
      '$head\n두 풀이 비교: $better\n발상 트리거: $trigger'));
}

/// 검수 기록을 남기고 그대로 돌려준다.
ElemAdvancedItem aiRec(ElemAdvancedItem it, String kind, List<Object> data) {
  H3AiAudit.rec(it.problem, kind, data);
  return it;
}
