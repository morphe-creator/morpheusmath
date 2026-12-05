/// 중과 (8) 물질의 특성 — 수학학습소 흐름(2차시: 밀도 / 끓는점 · 용해도).
///
/// 원고: g2u08_sources.g.dart (content/*.md 에서 생성). 그림: g2u08_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g2u08_figures.dart';
import 'g2u08_prereq.g.dart';
import 'g2u08_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u08_density', topic: '물질마다 밀도가 다른 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u08Plan(kG2u08BranchDensity)));
  midSciRegisterBranch(MidSciBranch(id: 'u08_plateau', topic: '녹는 동안 온도가 그대로인 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u08Plan(kG2u08BranchPlateau)));
  midSciRegisterBranch(MidSciBranch(id: 'u08_unsat', topic: '최대로 녹이지 않았을 때', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u08Plan(kG2u08BranchUnsat)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan g2u08Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG2u08Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _l1() => g2u08Plan(kG2u08Lesson1);
ElemLessonPlan _l2a() => g2u08Plan(kG2u08Lesson2a);
ElemLessonPlan _l2b() => g2u08Plan(kG2u08Lesson2b);
ElemLessonPlan _wrap() => g2u08Plan(kG2u08Wrap);
ElemLessonPlan _s1() => g2u08Plan(kG2u08Solve1);
ElemLessonPlan _s2() => g2u08Plan(kG2u08Solve2);

/// 어려운 문제 ① 용해도 곡선 · 물 200 g 석출량(두 번 풀이 + 다른 방법 비교).
final _tpCurve = MathTwoPassSpec(
  problem: ElemProblem(
    prompt: '80 °C 물 200 g에 A를 최대로 녹인 뒤 40 °C로 식히면 석출되는 A는 몇 g일까요?',
    answer: '140',
    explanation: '물 100 g 기준 120 − 50 = 70 g, 물이 2배라 140 g이에요.',
    figure: ElemExternalFigure('sci_solcurve', args: ['80', '40', '200', 'q'], caption: '물질 A · 80 °C → 40 °C · 물 200 g'),
  ),
  guide: ElemTwoPass(
    kind: '용해도 곡선 · 물의 양이 100 g이 아닐 때',
    asked: '식혔을 때 녹아 있지 못하고 결정으로 나오는 A의 질량을 물어요.',
    data: '처음 온도 80 °C, 나중 온도 40 °C, 그리고 물이 100 g이 아니라 200 g이라는 점이 중요해요.',
    firstMove: '곡선은 늘 물 100 g 기준이에요. 먼저 물 100 g일 때로 풀고, 마지막에 물의 양에 맞춰요.',
    figure: ElemExternalFigure('sci_solcurve', caption: '물질 A의 용해도 곡선(물 100 g 기준)'),
    steps: [
      ElemTwoPassStep(
        ask: '80 °C에서 물 100 g에 녹는 A의 최대 양은?',
        choices: ['80 g', '120 g', '50 g'],
        answer: 1,
        ifRight: '맞아요. 80 °C 눈금에서 곡선 높이가 120이에요.',
        ifWrong: '가로축 80 °C에서 곡선까지 올라가 세로축을 다시 읽어 봐요.',
        board: '80 °C: 물 100 g에 120 g',
        explain: '먼저 처음 온도에서 얼마나 녹아 있었는지 읽어요. 가로축 80 °C에서 곡선까지 올라가 세로축을 읽으면 120이에요. 최대로 녹였으니 물 100 g에 A가 120 g 녹아 있어요.',
        figure: ElemExternalFigure('sci_solcurve', caption: '80 °C 눈금에서 곡선까지 올라가 읽어요'),
      ),
      ElemTwoPassStep(
        ask: '40 °C로 식히면 물 100 g에 녹아 있을 수 있는 양은?',
        choices: ['30 g', '50 g', '120 g'],
        answer: 1,
        ifRight: '맞아요. 40 °C에서는 50 g까지예요.',
        ifWrong: '이번엔 식힌 온도 40 °C의 높이를 읽어요.',
        board: '40 °C: 물 100 g에 50 g',
        explain: '이번엔 식힌 온도 40 °C의 높이를 읽어요. 곡선 높이가 50이라서, 40 °C의 물 100 g에는 A가 50 g까지만 녹아 있을 수 있어요.',
        figure: ElemExternalFigure('sci_solcurve', args: ['80', '40', '100', 'q'], caption: '80 °C에서 40 °C로 식혀요'),
      ),
      ElemTwoPassStep(
        ask: '물 100 g이라면 결정으로 나오는 양은?',
        choices: ['70 g', '170 g', '50 g'],
        answer: 0,
        ifRight: '맞아요. 녹아 있지 못하는 120 − 50 = 70 g이 나와요.',
        ifWrong: '처음 녹아 있던 양에서 식힌 뒤 녹을 수 있는 양을 빼요.',
        board: '물 100 g: 120 − 50 = 70 g',
        explain: '녹아 있던 120 g 가운데 50 g만 남을 수 있으니, 넘친 만큼이 결정으로 나와요. 물 100 g이라면 120 − 50 = 70 g이 석출돼요.',
      ),
      ElemTwoPassStep(
        ask: '물이 200 g이면 석출량은 어떻게 될까요?',
        choices: ['70 g 그대로', '2배가 돼요', '절반이 돼요'],
        answer: 1,
        ifRight: '맞아요. 물이 2배면 녹는 양도, 나오는 양도 2배예요.',
        ifWrong: '물 200 g은 물 100 g이 두 개 있는 것과 같아요.',
        board: '물 200 g: 70 × 2 = ?',
        explain: '그런데 물은 200 g이에요. 곡선은 늘 물 100 g 기준이라, 물이 2배면 녹는 양도 나오는 양도 2배예요. 그래서 70 × 2 = 140 g이 석출돼요.',
        figure: ElemExternalFigure('sci_solcurve', args: ['80', '40', '200', 'q'], caption: '물 200 g = 물 100 g 두 개'),
      ),
    ],
    handoff: '다른 방법도 있어요. 처음부터 2배로 바꿔 240 g − 100 g을 해도 같은 답이 나와요. 마지막 계산은 직접 해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 재결정(두 물질을 따로 보기).
final _tpRecryst = MathTwoPassSpec(
  problem: ElemProblem(
    prompt: '80 °C 물 100 g에 질산 칼륨 100 g과 염화 나트륨 10 g을 모두 녹인 뒤 20 °C로 식혔어요. 결정으로 나오는 질산 칼륨은 몇 g일까요?',
    answer: '68',
    explanation: '질산 칼륨 100 − 32 = 68 g, 염화 나트륨은 녹은 채 남아요.',
    figure: ElemExternalFigure('sci_cool', caption: '80 °C → 20 °C · 질산 칼륨만 결정'),
  ),
  guide: ElemTwoPass(
    kind: '재결정 · 두 물질이 섞여 있을 때',
    asked: '식혔을 때 결정으로 나오는 질산 칼륨의 질량을 물어요.',
    data: '20 °C 용해도(질산 칼륨 32, 염화 나트륨 36)와 처음 넣은 양(100 g, 10 g)이 중요해요.',
    firstMove: '두 물질은 서로 상관없이 따로 녹아요. 한 물질씩 「녹아 있을 수 있나?」를 따져요.',
    steps: [
      ElemTwoPassStep(
        ask: '20 °C에서 질산 칼륨은 물 100 g에 몇 g까지 녹아 있을 수 있나요?',
        choices: ['32 g', '36 g', '100 g'],
        answer: 0,
        ifRight: '맞아요. 질산 칼륨의 20 °C 용해도는 32예요.',
        ifWrong: '36은 염화 나트륨의 값이에요. 질산 칼륨의 용해도를 찾아봐요.',
        board: '질산 칼륨: 20 °C에 32 g까지',
        explain: '두 물질은 서로 상관없이 따로 녹아요. 먼저 질산 칼륨부터 봐요. 20 °C에서 질산 칼륨의 용해도는 32라서, 물 100 g에 32 g까지만 녹아 있을 수 있어요.',
      ),
      ElemTwoPassStep(
        ask: '그럼 결정으로 나오는 질산 칼륨은?',
        choices: ['32 g', '68 g', '100 g'],
        answer: 1,
        ifRight: '맞아요. 100 − 32 = 68 g이 결정으로 나와요.',
        ifWrong: '녹아 있던 100 g 중 32 g만 녹아 있을 수 있어요. 나머지를 구해요.',
        board: '질산 칼륨 결정 = 100 − 32',
        explain: '질산 칼륨은 100 g이 녹아 있었는데 32 g만 남을 수 있으니, 100 − 32 = 68 g이 결정으로 나와요.',
      ),
      ElemTwoPassStep(
        ask: '염화 나트륨 10 g은 어떻게 될까요?',
        choices: ['모두 녹아 있어요', '10 g 모두 나와요', '6 g이 나와요'],
        answer: 0,
        ifRight: '맞아요. 10 g은 용해도 36보다 적어서 그대로 녹아 있어요. 그래서 질산 칼륨만 순수하게 얻어요.',
        ifWrong: '20 °C에서 36 g까지 녹을 수 있는데 10 g만 있어요.',
        board: '염화 나트륨: 10 g < 36 g → 녹은 채',
        explain: '이제 염화 나트륨이에요. 20 °C 용해도가 36인데 10 g밖에 없어서 모두 녹은 채 남아요. 그래서 결정으로는 질산 칼륨만 순수하게 얻어요.',
      ),
    ],
    handoff: '다른 방법으로 보면, 「녹아 있을 수 있는 양보다 많은 물질만 나온다」 한 줄로 두 물질을 한꺼번에 판단할 수 있어요. 이제 직접 풀어 봐요.',
  ),
  solve: _s2,
);

final g2u08MathStyle = MathStyleSpec(
  prereq: g2u08Prereq,
  wideChoices: true,
  route: '1차시 밀도 → 2차시 끓는점 · 용해도 → 실험 · 심화 → 최종정리, 한 칸씩 내 속도로',
  nodes: [
    MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '밀도로 구별하고 나누기', sub: '7쪽 · 직접 해 보기 4', hint: '부엌에서 식용유와 물을 저어 보며 밀도가 왜 위아래를 정하는지 알아봐요.', icon: Icons.menu_book_rounded, lesson: _l1),
    MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '질량과 부피로 밀도 구하기', sub: '자료 소통 → 변형 풀이', hint: '표의 질량과 부피로 밀도를 구하고, 같은 물질을 찾아요.', icon: Icons.table_chart_rounded, step: 0),
    MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념 ①', title: '녹는점 · 끓는점과 증류', sub: '5쪽 · 그래프 4', hint: '라면 물을 센 불로 끓여도 왜 100 °C인지, 끓는점 차로 어떻게 나누는지 봐요.', icon: Icons.local_fire_department_rounded, lesson: _l2a),
    MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념 ②', title: '용해도 · 석출 · 크로마토그래피', sub: '9쪽 · 직접 해 보기 1', hint: '온도를 바꾸며 녹는 양을 보고, 석출 · 재결정 · 거름 · 크로마토그래피까지 이어요.', icon: Icons.science_rounded, lesson: _l2b),
    MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제 ①', title: '용해도 곡선과 석출량', sub: '두 번 풀이 → 직접 → 변형', hint: '호롱이와 두 번에 나눠 풀고, 같은 문제를 직접 푼 뒤 변형 문제로 가요.', icon: Icons.show_chart_rounded, step: 1, twoPass: _tpCurve),
    MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제 ②', title: '재결정 · 용해도 비교', sub: '두 번 풀이 → 직접 → 변형', hint: '두 물질을 따로 따지는 재결정 문제를 풀고, 막대그래프 문제로 넓혀요.', icon: Icons.bar_chart_rounded, step: 2, twoPass: _tpRecryst),
    MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '밀도 탑 · 분류 놀이 · 분별 증류', sub: '조작 놀이 + 화학 맛보기', hint: '직접 움직여 보는 놀이 뒤, 고등 화학의 분별 증류를 살짝 맛봐요.', icon: Icons.sports_esports_rounded),
    MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '이름표로 이어 보기', sub: '연관관계 · 분리 설계', hint: '배운 이름표를 앞뒤 단원과 잇고, 모래 · 소금 · 철가루를 나누는 순서를 설계해요.', icon: Icons.hub_rounded, lesson: _wrap),
  ],
);

/// 원고 전체(테스트 · Word 용).
const g2u08Sources = {
  'lesson1': kG2u08Lesson1,
  'lesson2a': kG2u08Lesson2a,
  'lesson2b': kG2u08Lesson2b,
  'wrap': kG2u08Wrap,
  'solve1': kG2u08Solve1,
  'solve2': kG2u08Solve2,
  'branch_density': kG2u08BranchDensity,
  'branch_plateau': kG2u08BranchPlateau,
  'branch_unsat': kG2u08BranchUnsat,
};
