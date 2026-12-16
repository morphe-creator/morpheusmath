/// 호롱이 「두 번 풀이」 안내: 난도가 올라간 문제에서, 호롱이가 먼저 문제 유형을 한 번 설명하고(1회차),
/// 같은 문제를 학생과 한 걸음씩 다시 풀어 가며(2회차) 작은 질문을 던지고 답에 반응한 뒤 다음 단계를 보여 준 다음,
/// 학생이 문제 전체를 직접 푼다(3회차, 기존 문제 화면).
///
/// 문제([ElemProblem.twoPass])에 붙이면 연습 화면이 문제 앞에 [ElemTwoPassView]를 끼워 넣는다.
/// 2회차는 마지막 계산 한 걸음을 일부러 학생에게 남겨 두어, 안내가 답을 대신 말해 주지 않게 한다.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

/// 2회차의 한 걸음: 호롱이 작은 질문 → 학생이 보기를 누름 → 호롱이 반응 → 칠판에 이 걸음의 결과가 쌓임.
class ElemTwoPassStep {
  const ElemTwoPassStep({
    required this.ask,
    required this.choices,
    required this.answer,
    required this.ifRight,
    required this.ifWrong,
    required this.board,
    this.figure,
    this.explain,
  }) : assert(answer >= 0 && answer < choices.length);

  /// 호롱이 묻는 작은 질문(해요체).
  final String ask;

  /// 누를 보기 2~4개(글자 수가 짧은 것).
  final List<String> choices;

  /// 정답 보기 번호.
  final int answer;

  /// 정답일 때 호롱 반응(왜 맞는지 한 줄).
  final String ifRight;

  /// 오답일 때 호롱 반응(어디를 다시 볼지 힌트, 답은 말하지 않는다).
  final String ifWrong;

  /// 이 걸음이 끝나면 칠판에 쌓이는 줄(수식 글, 예: `P(t, 0)으로 놓는다`).
  final String board;

  /// 이 걸음에서 왼쪽에 보여 줄 그림(없으면 앞 걸음 그림을 이어 쓴다).
  final ElemFigure? figure;

  /// (선택) 1회차 「호롱이 풀이」에서 호롱이 이 걸음을 직접 풀어 설명하는 말.
  /// [ElemTwoPassView.explainFirst] 가 켜졌을 때만 쓰인다(없으면 질문 · 정답 · 정답 반응으로 만든다).
  final String? explain;
}

/// 같은 문제의 다른 풀이 하나(「다른 풀이 · 비교」 구역, 2026-12-11 장휘님 승인).
class ElemTwoPassAlt {
  const ElemTwoPassAlt({required this.name, required this.how});

  /// 풀이 이름(예: 「칸별 뺄셈」).
  final String name;

  /// 어떻게 푸는지 한두 줄.
  final String how;
}

/// 문제 하나에 붙는 두 번 풀이 안내.
class ElemTwoPass {
  const ElemTwoPass({
    required this.kind,
    required this.asked,
    required this.data,
    required this.firstMove,
    required this.steps,
    this.figure,
    this.workedExample,
    this.handoff = '이제 마지막 계산은 직접 해 봐요.',
    this.entryPrompt,
    this.alternatives = const [],
    this.comparison,
    this.whyNot,
  });

  /// 문제 유형 이름(예: 「움직이는 점과 거리의 제곱의 합」).
  final String kind;

  /// 1회차 ①: 무엇을 묻는지.
  final String asked;

  /// 1회차 ②: 어떤 값이 중요한지.
  final String data;

  /// 1회차 ③: 첫 걸음.
  final String firstMove;

  /// 2회차 걸음들(보통 3~4개).
  final List<ElemTwoPassStep> steps;

  /// 1회차에 보여 줄 그림(없으면 문제 그림).
  final ElemFigure? figure;

  /// 2회차를 마친 뒤 호롱이 학생에게 남기는 말.
  final String handoff;

  /// 별도 예제. 안내에 채점 문항의 정답을 노출하지 않으며 유형당 한 번만 연다.
  final ({String id, String prompt, String summary})? workedExample;

  // ── 선택 구역(2026-12-11 추가, 비워 두면 예전과 똑같이 동작) ──

  /// 진입 물음(예: 「풀이를 같이 해 보고 갈까요, 바로 풀까요?」). 첫 호롱 말 뒤에 붙는다.
  final String? entryPrompt;

  /// 「다른 풀이 · 비교」: 같은 문제를 푸는 다른 길. 2회차를 마친 뒤 호롱이 하나씩 보여 준다.
  final List<ElemTwoPassAlt> alternatives;

  /// 두 풀이를 견준 한두 줄(어느 때 어느 풀이가 나은지).
  final String? comparison;

  /// 「안 되는 경우」: 익숙한 풀이가 통하지 않거나 너무 어려워지는 경우와 그 이유.
  final String? whyNot;

  /// 2회차 뒤에 보여 줄 선택 구역이 있는지.
  bool get hasMoreWays => alternatives.isNotEmpty || (comparison?.trim().isNotEmpty ?? false) || (whyNot?.trim().isNotEmpty ?? false);
}
