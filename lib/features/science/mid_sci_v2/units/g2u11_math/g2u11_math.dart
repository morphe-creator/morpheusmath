/// 중과 (11) 물질의 구성 — 수학학습소 흐름(3차시: 원소 · 원자 · 주기율표 / 분자 · 화학식 / 이온).
///
/// 원고: g2u11_sources.g.dart (content/g2u11_*.md 에서 생성). 그림: g2u11_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g2u11_figures.dart';
import 'g2u11_prereq.g.dart';
import 'g2u11_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u11_stable', topic: '왜 18족 원소는 안정할까요', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u11Plan(kG2u11BranchStable)));
  midSciRegisterBranch(MidSciBranch(id: 'u11_charge', topic: '전하', backLabel: '원래 흐름으로', plan: () => g2u11Plan(kG2u11BranchCharge)));
  midSciRegisterBranch(MidSciBranch(id: 'u11_solid', topic: '고체 소금에 전류가 흐르지 않는 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u11Plan(kG2u11BranchSolid)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan g2u11Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG2u11Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _l1() => g2u11Plan(kG2u11Lesson1);
ElemLessonPlan _l2() => g2u11Plan(kG2u11Lesson2);
ElemLessonPlan _l3() => g2u11Plan(kG2u11Lesson3);
ElemLessonPlan _l4() => g2u11Plan(kG2u11Lesson4);
ElemLessonPlan _wrap() => g2u11Plan(kG2u11Wrap);
ElemLessonPlan _s1() => g2u11Plan(kG2u11Solve1);
ElemLessonPlan _s2() => g2u11Plan(kG2u11Solve2);

/// 어려운 문제 ① 전자 수로 이온의 전하 구하기(두 번 풀이 + 전하 식으로 검산).
final _tpCharge = MathTwoPassSpec(
  problem: ElemProblem(
    prompt: '원자 번호 20인 칼슘 원자가 이온이 되었더니 전자가 18개였어요. 이 이온의 전하는 +몇일까요?',
    answer: '2',
    explanation: '양성자 20개, 전자 18개라 20 − 18 = +2, 칼슘 이온 Ca²⁺이에요.',
    figure: ElemExternalFigure('u11_ionize', args: ['ca', 'q'], caption: '칼슘 이온 · 양성자 20 · 전자 18'),
  ),
  guide: ElemTwoPass(
    kind: '이온의 전하 · 원자 번호와 전자 수로',
    asked: '칼슘 이온이 띠는 전하가 +몇인지 물어요.',
    data: '원자 번호 20과 이온의 전자 수 18이 중요해요. 원자 번호에서 양성자 수를 알 수 있어요.',
    firstMove: '이온이 되어도 원자핵은 그대로예요. 먼저 양성자 수를 정하고, 전자가 줄었는지 늘었는지 봐요.',
    figure: ElemExternalFigure('u11_ionize', args: ['ca', 'atom'], caption: '칼슘 원자 · 양성자 20 · 전자 20'),
    steps: [
      ElemTwoPassStep(
        ask: '칼슘 이온의 양성자 수는?',
        choices: ['18개', '20개', '22개'],
        answer: 1,
        ifRight: '맞아요. 원자 번호 20 = 양성자 20개, 이온이 되어도 그대로예요.',
        ifWrong: '18은 이온의 전자 수예요. 양성자 수는 원자 번호와 같아요.',
        board: '양성자 = 원자 번호 = 20개',
        explain: '먼저 양성자 수부터 정해요. 원자 번호가 양성자 수이고, 이온이 되어도 원자핵 속 양성자는 그대로예요. 그래서 칼슘 이온의 양성자는 20개예요.',
      ),
      ElemTwoPassStep(
        ask: '원자일 때 전자 20개가 이온에서 18개가 되었어요. 전자는 어떻게 되었나요?',
        choices: ['2개를 잃었어요', '2개를 얻었어요', '그대로예요'],
        answer: 0,
        ifRight: '맞아요. 20개에서 18개, 전자 2개를 잃었어요.',
        ifWrong: '20개가 18개로 줄었어요. 줄었으면 잃은 거예요.',
        board: '전자: 20 → 18 (2개 잃음)',
        explain: '원자일 때는 양성자 수와 같은 20개의 전자가 있었어요. 이온이 되어 18개가 되었으니, 전자 20 − 18 = 2개를 잃었어요.',
        figure: ElemExternalFigure('u11_ionize', args: ['ca', 'q'], caption: '전자 2개가 떠났어요'),
      ),
      ElemTwoPassStep(
        ask: '(−)전하인 전자 2개를 잃었으면 이온은 어떤 전하를 띨까요?',
        choices: ['(+)전하', '(−)전하', '전하 없음'],
        answer: 0,
        ifRight: '맞아요. (−)를 잃었으니 (+)가 남아 양이온이에요.',
        ifWrong: '(−)를 잃으면 남는 것은 (+)예요.',
        board: '전자를 잃음 → 양이온(+)',
        explain: '(−)전하를 띤 전자 2개를 잃으면 (+)가 2만큼 더 많아져요. 그래서 이 이온은 +2의 양이온 Ca²⁺이에요.',
      ),
    ],
    handoff: '다른 방법도 있어요. 「전하 = 양성자 수 − 전자 수」로 한 번에 계산해도 돼요. 마지막 계산은 직접 해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 반대 방향 이동 · 두 이온 사이 거리(두 번 풀이 + 표로 세기 비교).
final _tpMigrate = MathTwoPassSpec(
  problem: ElemProblem(
    prompt: '같은 점에서 출발한 보라색 이온은 1분에 3 mm, 파란색 이온은 1분에 2 mm씩 서로 반대 방향으로 움직여요. 두 이온 사이가 40 mm가 되는 것은 몇 분 뒤일까요?',
    answer: '8',
    explanation: '반대 방향이라 1분에 3 + 2 = 5 mm씩 벌어지고, 40 ÷ 5 = 8분이에요.',
    figure: ElemExternalFigure('u11_migline', args: ['3', '2'], caption: '보라 1분에 3 mm · 파랑 1분에 2 mm'),
  ),
  guide: ElemTwoPass(
    kind: '이온의 이동 · 반대 방향일 때 사이 거리',
    asked: '두 이온 사이가 40 mm가 되는 시간을 물어요.',
    data: '두 이온의 빠르기(3 mm, 2 mm)와 「반대 방향」이라는 말이 중요해요.',
    firstMove: '반대 방향이면 사이 거리는 두 거리를 더한 값이에요. 먼저 1분 동안 벌어지는 거리부터 구해요.',
    figure: ElemExternalFigure('u11_migrate', args: ['on'], caption: '보라는 (+)극, 파랑은 (−)극으로'),
    steps: [
      ElemTwoPassStep(
        ask: '보라색 이온과 파란색 이온은 왜 반대 방향으로 움직일까요?',
        choices: ['전하가 반대라서', '색이 달라서', '크기가 달라서'],
        answer: 0,
        ifRight: '맞아요. 음이온은 (+)극, 양이온은 (−)극으로 끌려가요.',
        ifWrong: '이온을 끄는 것은 전기력이에요. 두 이온의 전하를 비교해 봐요.',
        board: '보라(−) → (+)극 · 파랑(+) → (−)극',
        explain: '먼저 방향을 봐요. 보라색 이온은 (−)전하라 (+)극으로, 파란색 이온은 (+)전하라 (−)극으로 끌려가요. 전하가 반대라서 서로 반대쪽으로 움직여요.',
      ),
      ElemTwoPassStep(
        ask: '1분 동안 두 이온 사이는 몇 mm 벌어질까요?',
        choices: ['1 mm', '5 mm', '6 mm'],
        answer: 1,
        ifRight: '맞아요. 반대 방향이라 3 + 2 = 5 mm씩 벌어져요.',
        ifWrong: '반대 방향이면 빼지 말고 더해요.',
        board: '1분에 3 + 2 = 5 mm',
        explain: '반대쪽으로 움직이니 두 이온 사이는 1분마다 두 거리를 더한 만큼 벌어져요. 3 + 2 = 5 mm씩 멀어져요.',
        figure: ElemExternalFigure('u11_migline', args: ['3', '2', '4'], caption: '4분 뒤: 12 + 8 = 20 mm'),
      ),
      ElemTwoPassStep(
        ask: '40 mm가 되려면 1분에 5 mm씩 몇 번 벌어져야 할까요?',
        choices: ['40 × 5번', '40 ÷ 5번', '40 − 5번'],
        answer: 1,
        ifRight: '맞아요. 40을 5씩 나누면 몇 분인지 나와요.',
        ifWrong: '1분에 5 mm씩 쌓여 40 mm가 돼요. 40 안에 5가 몇 번 들어가나요?',
        board: '걸린 시간 = 40 ÷ 5',
        explain: '1분에 5 mm씩 벌어지니, 40 mm가 되려면 40 ÷ 5 = 8분이 걸려요.',
      ),
    ],
    handoff: '다른 방법으로는 표를 그려 2분에 10 mm, 4분에 20 mm처럼 세어 가도 돼요. 나누기가 빠르고, 표는 검산에 좋아요. 이제 직접 풀어 봐요.',
  ),
  solve: _s2,
);

final g2u11MathStyle = MathStyleSpec(
  prereq: g2u11Prereq,
  wideChoices: true,
  route: '1차시 원소 · 원자 · 주기율표 → 2차시 분자 · 화학식 → 3차시 이온 → 실험 · 심화 → 최종정리, 한 칸씩 내 속도로',
  nodes: [
    MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념 ①', title: '원소와 원자', sub: '7쪽 · 직접 해 보기 2', hint: '물을 전기로 나눠 보고, 양성자를 하나씩 넣으며 원소가 바뀌는 까닭을 알아봐요.', icon: Icons.blur_circular_rounded, lesson: _l1),
    MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념 ②', title: '주기율표', sub: '5쪽 · 직접 해 보기 1', hint: '원자 번호 순서로 늘어놓은 표에서 같은 족끼리 왜 닮았는지 봐요.', icon: Icons.grid_on_rounded, lesson: _l2),
    MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '분자와 화학식', sub: '6쪽 · 직접 해 보기 1', hint: '물 분자를 쪼개 보고, 화학식의 숫자로 원자 수를 세어요.', icon: Icons.bubble_chart_rounded, lesson: _l3),
    MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '분자 속 원자 수 세기', sub: '자료 소통 → 변형 풀이', hint: '막대그래프로 분자 1개의 원자 수를 읽고, 분자 수를 곱해요.', icon: Icons.bar_chart_rounded, step: 2),
    MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '이온', sub: '7쪽 · 직접 해 보기 4', hint: '전자를 직접 옮겨 이온을 만들고, 소금물에 전류가 흐르는 까닭과 이온의 이동을 봐요.', icon: Icons.electric_bolt_rounded, lesson: _l4),
    MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제 ①', title: '이온의 양성자 수와 전자 수', sub: '두 번 풀이 → 직접 → 변형', hint: '호롱이와 두 번에 나눠 이온의 전하를 구하고, 표 문제로 넓혀요.', icon: Icons.table_chart_rounded, step: 0, twoPass: _tpCharge),
    MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제 ②', title: '이온의 이동 거리', sub: '두 번 풀이 → 직접 → 변형', hint: '반대 방향으로 움직이는 두 이온 사이의 거리를 구하고, 그래프 문제로 넓혀요.', icon: Icons.show_chart_rounded, step: 1, twoPass: _tpMigrate),
    MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '전자 수 바꾸기 · 분류 놀이 · 화학 결합', sub: '조작 놀이 + 화학 맛보기', hint: '전자 수를 바꾸고 원소와 화합물을 나눠 본 뒤, 고등 화학의 화학 결합을 살짝 맛봐요.', icon: Icons.sports_esports_rounded),
    MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '원소에서 이온까지 이어 보기', sub: '연관관계 · 첫 질문에 답하기', hint: '원자 · 분자 · 이온을 한 장으로 묶고 앞뒤 단원과 이어요.', icon: Icons.hub_rounded, lesson: _wrap),
  ],
);

/// 원고 전체(테스트 · Word 용).
const g2u11Sources = {
  'lesson1': kG2u11Lesson1,
  'lesson2': kG2u11Lesson2,
  'lesson3': kG2u11Lesson3,
  'lesson4': kG2u11Lesson4,
  'wrap': kG2u11Wrap,
  'solve1': kG2u11Solve1,
  'solve2': kG2u11Solve2,
  'branch_charge': kG2u11BranchCharge,
  'branch_solid': kG2u11BranchSolid,
  'branch_stable': kG2u11BranchStable,
};
