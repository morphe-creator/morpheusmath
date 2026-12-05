/// 중과 (5) 힘의 작용 — 수학학습소 흐름(3차시: 힘 · 합력 · 평형 · 알짜힘 / 중력 · 탄성력 / 마찰력 · 부력).
///
/// 원고: g1u05_sources.g.dart (content/g1u05_*.md 에서 생성). 그림: g1u05_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart'
    show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g1u05_figures.dart';
import 'g1u05_prereq.g.dart';
import 'g1u05_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u05_newton', topic: '1 N의 느낌', backLabel: '원래 흐름으로', plan: () => g1u05Plan(kG1u05BranchNewton)));
  midSciRegisterBranch(MidSciBranch(id: 'u05_length', topic: '늘어난 길이와 전체 길이', backLabel: '원래 흐름으로', plan: () => g1u05Plan(kG1u05BranchLength)));
  midSciRegisterBranch(MidSciBranch(id: 'u05_buoyup', topic: '부력이 위쪽인 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u05Plan(kG1u05BranchBuoyup)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan g1u05Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSciG1u05Figures();
  _registerBranches();
  return ElemConceptMarkdown.parseDocument(raw).single.plan!;
});

ElemLessonPlan _l1() => g1u05Plan(kG1u05Lesson1);
ElemLessonPlan _l2() => g1u05Plan(kG1u05Lesson2);
ElemLessonPlan _l3() => g1u05Plan(kG1u05Lesson3);
ElemLessonPlan _l4() => g1u05Plan(kG1u05Lesson4);
ElemLessonPlan _wrap() => g1u05Plan(kG1u05Wrap);
ElemLessonPlan _s1() => g1u05Plan(kG1u05Solve1);
ElemLessonPlan _s2() => g1u05Plan(kG1u05Solve2);

/// 어려운 문제 ① 용수철 · 전체 길이와 늘어난 길이(두 번 풀이 + 비례식으로 검산).
final _tpSpring = MathTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '원래 길이가 10 cm인 용수철에 3 N을 걸었더니 길이가 16 cm가 되었어요. 용수철의 길이가 24 cm가 되려면 몇 N을 걸어야 할까요?',
    answer: '7',
    explanation:
        '3 N에 6 cm 늘어나니 1 N에 2 cm, 24 cm가 되려면 14 cm 늘어나야 해서 14 ÷ 2 = 7 N이에요.',
    figure: ElemExternalFigure(
      'u05_springq',
      args: ['10', '3', '16', '24'],
      caption: '원래 10 cm · 3 N에 16 cm · 24 cm가 되려면?',
    ),
  ),
  guide: ElemTwoPass(
    kind: '용수철 · 전체 길이와 늘어난 길이',
    asked: '용수철 전체 길이가 24 cm가 될 때 걸어 준 힘을 물어요.',
    data:
        '원래 길이 10 cm, 3 N일 때 16 cm, 목표 24 cm가 중요해요. 16 cm와 24 cm는 늘어난 길이가 아니라 전체 길이예요.',
    firstMove: '늘어난 길이는 힘에 비례해요. 그러니 전체 길이에서 원래 길이를 빼 늘어난 길이부터 구해요.',
    figure: ElemExternalFigure(
      'u05_springq',
      args: ['10', '3', '16'],
      caption: '원래 10 cm · 3 N에 16 cm',
    ),
    steps: [
      ElemTwoPassStep(
        ask: '3 N을 걸었을 때 용수철이 늘어난 길이는?',
        choices: ['16 cm', '6 cm', '3 cm'],
        answer: 1,
        ifRight: '맞아요. 16 cm는 전체 길이라서 원래 길이 10 cm를 빼면 6 cm예요.',
        ifWrong: '16 cm는 전체 길이예요. 원래 길이를 빼야 늘어난 길이가 나와요.',
        board: '늘어난 길이 = 16 − 10 = 6 cm',
        explain: '먼저 늘어난 길이를 구해요. 16 cm는 전체 길이라서 원래 길이 10 cm를 빼야 해요. 16 − 10 = 6 cm가 늘어났어요.',
      ),
      ElemTwoPassStep(
        ask: '그럼 1 N에 몇 cm씩 늘어날까요?',
        choices: ['2 cm', '3 cm', '6 cm'],
        answer: 0,
        ifRight: '맞아요. 3 N에 6 cm이니 6 ÷ 3 = 2 cm씩이에요.',
        ifWrong: '6 cm를 3 N으로 나눠 봐요.',
        board: '1 N당 6 ÷ 3 = 2 cm',
        explain: '3 N에 6 cm 늘어났으니, 1 N에는 6 ÷ 3 = 2 cm씩 늘어나요.',
        figure: ElemExternalFigure(
          'u05_spring',
          args: ['3'],
          caption: '1 N에 2 cm씩 · 3 N이면 6 cm',
        ),
      ),
      ElemTwoPassStep(
        ask: '전체 길이가 24 cm가 되려면 몇 cm 늘어나야 할까요?',
        choices: ['24 cm', '14 cm', '8 cm'],
        answer: 1,
        ifRight: '맞아요. 24 − 10 = 14 cm 늘어나야 해요.',
        ifWrong: '여기서도 원래 길이 10 cm를 빼야 해요.',
        board: '필요한 늘어난 길이 = 24 − 10 = 14 cm',
        explain: '전체 길이가 24 cm가 되려면 원래 길이 10 cm에서 24 − 10 = 14 cm가 늘어나야 해요. 1 N에 2 cm씩이니 14 ÷ 2 = 7 N을 걸어야 해요.',
      ),
    ],
    handoff:
        '다른 방법도 있어요. 비례식 3 N : 6 cm = □ N : 14 cm로 세워도 같은 답이 나와요. 마지막 나눗셈은 직접 해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 부력 · 잠긴 부피와 저울 눈금(두 번 풀이 + 줄어드는 양으로 검산).
final _tpBuoy = MathTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '공기 중에서 12 N인 물체를 용수철저울에 매달아 물에 절반만 담갔더니 눈금이 9 N이었어요. 물체를 물에 완전히 담그면 저울의 눈금은 몇 N일까요?',
    answer: '6',
    explanation: '절반 잠겼을 때 부력 3 N, 다 잠기면 2배인 6 N이라 눈금은 12 − 6 = 6 N이에요.',
    figure: ElemExternalFigure(
      'u05_buoyq',
      args: ['12', '9', 'q'],
      caption: '공기 중 12 N · 절반 잠김 9 N · 다 잠기면?',
    ),
  ),
  guide: ElemTwoPass(
    kind: '부력 · 잠긴 부피와 저울 눈금',
    asked: '물체가 다 잠겼을 때 용수철저울의 눈금을 물어요.',
    data:
        '공기 중 12 N, 절반 잠겼을 때 9 N이 중요해요. 「절반」과 「완전히」라는 말에서 잠긴 부피가 2배가 된다는 것을 읽어요.',
    firstMove:
        '저울 눈금이 줄어든 만큼이 부력이에요. 절반일 때 부력을 먼저 구하고, 잠긴 부피에 따라 부력이 어떻게 바뀌는지 봐요.',
    figure: ElemExternalFigure(
      'u05_buoyq',
      args: ['12', '9', 'half'],
      caption: '공기 중 12 N · 절반 잠김 9 N',
    ),
    steps: [
      ElemTwoPassStep(
        ask: '절반 잠겼을 때 물체가 받는 부력은?',
        choices: ['9 N', '3 N', '12 N'],
        answer: 1,
        ifRight: '맞아요. 12 N에서 9 N으로 3 N이 줄었으니 부력은 3 N이에요.',
        ifWrong: '9 N은 물속에서 잰 눈금이에요. 줄어든 만큼이 부력이에요.',
        board: '부력 = 12 − 9 = 3 N',
        explain: '먼저 절반 잠겼을 때의 부력을 구해요. 공기 중 12 N이 물속에서 9 N으로 줄었으니, 물이 위로 밀어 준 부력은 12 − 9 = 3 N이에요.',
      ),
      ElemTwoPassStep(
        ask: '완전히 잠기면 잠긴 부피와 부력은 어떻게 될까요?',
        choices: ['2배 · 부력 6 N', '그대로 · 부력 3 N', '2배 · 부력 3 N'],
        answer: 0,
        ifRight: '맞아요. 잠긴 부피가 2배라 부력도 3 × 2 = 6 N이에요.',
        ifWrong: '부력은 잠긴 부피가 클수록 커요. 절반에서 전부가 되면 몇 배일까요?',
        board: '잠긴 부피 2배 → 부력 3 × 2 = 6 N',
        explain: '부력은 잠긴 부피에 따라 커져요. 절반에서 완전히 잠기면 잠긴 부피가 2배가 되니, 부력도 3 × 2 = 6 N이 돼요.',
        figure: ElemExternalFigure(
          'u05_buoy',
          args: ['3'],
          caption: '다 잠기면 부력이 가장 커요',
        ),
      ),
      ElemTwoPassStep(
        ask: '부력을 알면 저울 눈금은 어떻게 구할까요?',
        choices: ['12 − 6', '12 + 6', '9 − 6'],
        answer: 0,
        ifRight: '맞아요. 공기 중 무게에서 부력을 빼면 저울 눈금이에요.',
        ifWrong: '부력은 위로 밀어 올려 눈금을 줄여요. 공기 중 무게에서 빼요.',
        board: '눈금 = 공기 중 무게 − 부력',
        explain: '저울 눈금은 공기 중 무게에서 부력만큼 줄어든 값이에요. 그래서 완전히 잠기면 눈금은 12 − 6 = 6 N이에요.',
      ),
    ],
    handoff:
        '다른 방법으로는 눈금이 줄어드는 양을 봐도 돼요. 절반 잠길 때마다 3 N씩 줄어 12 → 9 → □예요. 다 잠긴 뒤로는 더 깊이 넣어도 눈금이 그대로라는 것도 기억해요. 이제 직접 풀어 봐요.',
  ),
  solve: _s2,
);

final g1u05MathStyle = _buildMathStyle();

/// 그림을 먼저 등록한 뒤 만든다(두 번 풀이 문제 칸을 개념 칸보다 먼저 열어도 그림이 보이게).
MathStyleSpec _buildMathStyle() {
  registerMidSciG1u05Figures();
  return MathStyleSpec(
  prereq: g1u05Prereq,
    wideChoices: true,
    route:
        '1차시 힘 · 합력 · 평형 · 알짜힘 → 2차시 중력 · 탄성력 → 3차시 마찰력 · 부력 → 실험 · 심화 → 최종정리, 한 칸씩 내 속도로',
    nodes: [
      MathNode(
        kind: MathNodeKind.concept,
        session: '1차시',
        label: '개념 ①',
        title: '힘의 표현과 힘의 평형',
        sub: '6쪽 · 직접 해 보기 1',
        hint: '힘을 화살표로 그리고 합쳐 본 뒤, 줄다리기로 힘의 평형을 직접 확인해요.',
        icon: Icons.compare_arrows_rounded,
        lesson: _l1,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '1차시',
        label: '개념 ②',
        title: '알짜힘과 운동 상태',
        sub: '6쪽 · 직접 해 보기 4',
        hint: '퍽을 쳐 보고 밀어 보며, 알짜힘에 따라 빨라지고 느려지고 방향이 바뀌는 까닭을 봐요.',
        icon: Icons.sports_hockey_rounded,
        lesson: _l2,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '2차시',
        label: '개념',
        title: '중력과 탄성력',
        sub: '7쪽 · 직접 해 보기 2',
        hint: '저울을 달로 가져가 무게와 질량을 구별하고, 추를 걸어 탄성력의 비례를 봐요.',
        icon: Icons.public_rounded,
        lesson: _l3,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '2차시',
        label: '문제',
        title: '지구와 달에서 잰 무게',
        sub: '자료 소통 → 변형 풀이',
        hint: '표에서 달의 무게 비율을 읽고 다른 물체에 적용해요.',
        icon: Icons.table_chart_rounded,
        step: 1,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '2차시',
        label: '문제 ①',
        title: '용수철의 길이와 힘',
        sub: '두 번 풀이 → 직접 → 변형',
        hint: '호롱이와 두 번에 나눠 늘어난 길이와 전체 길이를 구별하고, 그래프 문제로 넓혀요.',
        icon: Icons.show_chart_rounded,
        step: 0,
        twoPass: _tpSpring,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '3차시',
        label: '개념',
        title: '마찰력과 부력',
        sub: '7쪽 · 직접 해 보기 3',
        hint: '상자를 끌고 조건을 바꿔 마찰력을 재 보고, 물체를 물에 담가 부력을 봐요.',
        icon: Icons.waves_rounded,
        lesson: _l4,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '3차시',
        label: '문제 ②',
        title: '물에 담근 물체의 저울 눈금',
        sub: '두 번 풀이 → 직접 → 변형',
        hint: '잠긴 부피와 부력의 관계로 저울 눈금을 구하고, 막대그래프 문제로 넓혀요.',
        icon: Icons.bar_chart_rounded,
        step: 2,
        twoPass: _tpBuoy,
      ),
      MathNode(
        kind: MathNodeKind.play,
        session: '실험',
        label: '실험 · 심화',
        title: '용수철 실험 · 힘 분류 놀이 · 뉴턴 운동 법칙',
        sub: '조작 놀이 + 물리 맛보기',
        hint: '추를 걸어 용수철을 늘이고 생활 속 힘을 나눠 본 뒤, 고등 물리의 뉴턴 운동 법칙을 살짝 맛봐요.',
        icon: Icons.sports_esports_rounded,
      ),
      MathNode(
        kind: MathNodeKind.wrap,
        session: '정리',
        label: '최종정리',
        title: '힘에서 운동까지 이어 보기',
        sub: '연관관계 · 설계 · 첫 질문에 답하기',
        hint: '네 가지 힘과 알짜힘을 한 장으로 묶고 앞뒤 단원 · 고등 역학과 에너지와 이어요.',
        icon: Icons.hub_rounded,
        lesson: _wrap,
      ),
    ],
  );
}

/// 원고 전체(테스트 · Word 용).
const g1u05Sources = {
  'lesson1': kG1u05Lesson1,
  'lesson2': kG1u05Lesson2,
  'lesson3': kG1u05Lesson3,
  'lesson4': kG1u05Lesson4,
  'wrap': kG1u05Wrap,
  'solve1': kG1u05Solve1,
  'solve2': kG1u05Solve2,
  'branch_newton': kG1u05BranchNewton,
  'branch_length': kG1u05BranchLength,
  'branch_buoyup': kG1u05BranchBuoyup,
};
