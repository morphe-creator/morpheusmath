/// 중과 (3) 열 — 수학학습소 흐름(4차시: 온도 · 열평형 / 전도 · 대류 · 복사 · 단열 / 비열 · 열량 / 열팽창).
///
/// 원고: g1u03_sources.g.dart (content/g1u03_*.md 에서 생성). 그림: g1u03_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g1u03_figures.dart';
import 'g1u03_prereq.g.dart';
import 'g1u03_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u03_foam', topic: '갇힌 공기가 열을 막는 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u03Plan(kG1u03BranchFoam)));
  midSciRegisterBranch(MidSciBranch(id: 'u03_ttuk', topic: '뚝배기가 오래 뜨거운 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u03Plan(kG1u03BranchTtuk)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan g1u03Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG1u03Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _l1() => g1u03Plan(kG1u03Lesson1);
ElemLessonPlan _l2() => g1u03Plan(kG1u03Lesson2);
ElemLessonPlan _l3() => g1u03Plan(kG1u03Lesson3);
ElemLessonPlan _l4() => g1u03Plan(kG1u03Lesson4);
ElemLessonPlan _wrap() => g1u03Plan(kG1u03Wrap);
ElemLessonPlan _s1() => g1u03Plan(kG1u03Solve1);
ElemLessonPlan _s2() => g1u03Plan(kG1u03Solve2);

/// 어려운 문제 ① 질량이 다른 물을 섞을 때(두 번 풀이 + 가중 평균으로 구하는 방법과 비교).
/// 1회차: 호롱이 무엇을 묻는지 · 중요한 값 · 첫 걸음을 설명. 2회차: 호롱이 한 걸음씩 묻고 학생이 보기를 고른다.
final _tpMix = MathTwoPassSpec(
  problem: ElemProblem(
    prompt: '80 °C 물 200 g과 20 °C 물 100 g을 섞었어요. 열이 밖으로 빠져나가지 않는다면 열평형 온도는 몇 °C일까요?',
    answer: '60',
    explanation: '질량이 2 : 1이라 온도 변화는 1 : 2예요. 온도 차 60 °C를 1 : 2로 나누면 뜨거운 물은 20 °C 내려가고 찬물은 40 °C 올라가 60 °C에서 만나요.',
    figure: ElemExternalFigure('u03_mix', args: ['80', '200', '20', '100'], caption: '80 °C 200 g + 20 °C 100 g → ?'),
  ),
  guide: ElemTwoPass(
    kind: '열평형 온도 · 잃은 열 = 얻은 열',
    asked: '두 물을 섞어 온도가 같아졌을 때의 온도(열평형 온도, °C)를 물어요. 온도 차나 열량을 묻는 게 아니에요.',
    data: '뜨거운 물 80 °C · 200 g, 찬물 20 °C · 100 g이 중요해요. 같은 물이라 비열이 같고, 열이 빠져나가지 않으니 잃은 열 = 얻은 열이에요.',
    firstMove: '질량이 같지 않으니 한가운데(50 °C)가 아니에요. 질량이 큰 쪽이 온도가 덜 변한다는 것부터 써요.',
    figure: ElemExternalFigure('u03_mix', args: ['80', '200', '20', '100'], caption: '질량이 다른 두 물'),
    steps: [
      ElemTwoPassStep(
        ask: '두 물 중 온도가 덜 변하는 쪽은?',
        choices: ['질량이 큰 80 °C 물', '질량이 작은 20 °C 물', '똑같이 변해요'],
        answer: 0,
        ifRight: '맞아요. 질량이 크면 같은 열을 주고받아도 온도가 덜 변해요.',
        ifWrong: '질량이 큰 쪽은 입자가 많아 같은 열에 온도가 덜 변해요.',
        board: '질량 큼 → 온도 변화 작음',
        explain: '두 물은 같은 물이라 비열이 같아요. 그러면 질량이 큰 쪽이 같은 열을 주고받아도 온도가 덜 변해요. 200 g인 80 °C 물이 덜 변해요.',
      ),
      ElemTwoPassStep(
        ask: '질량이 200 g : 100 g = 2 : 1이면, 온도 변화(뜨거운 물 : 찬물)는?',
        choices: ['1 : 2', '2 : 1', '1 : 1'],
        answer: 0,
        ifRight: '맞아요. 질량 × 온도 변화가 같아야 하니 반대 비율이에요.',
        ifWrong: '질량 × 온도 변화가 양쪽에서 같아요. 질량이 2배인 쪽은 온도 변화가 절반이에요.',
        board: '200 × (내려간 온도) = 100 × (올라간 온도)',
        explain: '잃은 열 = 얻은 열이니 질량 × 온도 변화가 같아야 해요. 질량이 2 : 1이면 온도 변화는 반대로 1 : 2예요.',
      ),
      ElemTwoPassStep(
        ask: '두 온도 차 60 °C를 1 : 2로 나누면 뜨거운 물은 몇 °C 내려갈까요?',
        choices: ['20 °C', '40 °C', '30 °C'],
        answer: 0,
        ifRight: '맞아요. 60을 세 몫으로 나눈 한 몫이 20 °C예요. 열평형 온도는 직접 구해 봐요.',
        ifWrong: '1 : 2면 모두 3몫이에요. 60 ÷ 3 = 20이 한 몫이에요.',
        board: '뜨거운 물 −20 °C · 찬물 +40 °C',
        explain: '두 물의 온도 차는 80 − 20 = 60 °C예요. 이걸 1 : 2로 나누면 한 몫이 20 °C라서, 뜨거운 물은 20 °C 내려가고 찬물은 40 °C 올라가요.',
      ),
    ],
    handoff: '다른 방법으로도 확인해 봐요. 질량을 무게로 삼아 평균을 내면 (80 × 200 + 20 × 100) ÷ 300이에요. 몫으로 나눈 답과 같은지 직접 풀어 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 같은 열량을 받은 식용유의 온도 변화(두 번 풀이 + 비열의 비로 구하는 방법과 비교).
final _tpSpec = MathTwoPassSpec(
  problem: ElemProblem(
    prompt: '물 1 kg과 식용유 1 kg에 각각 10 kcal의 열량을 주었어요. 물의 비열은 1, 식용유의 비열은 0.5 kcal/(kg·°C)예요. 식용유의 온도는 몇 °C 올라갈까요?',
    answer: '20',
    explanation: '온도 변화 = 열량 ÷ (비열 × 질량) = 10 ÷ (0.5 × 1) = 20 °C예요. 물은 10 °C만 올라가요.',
    figure: ElemExternalFigure('u03_heatgraph', caption: '같은 열량에서 물과 식용유의 온도 변화'),
  ),
  guide: ElemTwoPass(
    kind: '비열과 온도 변화',
    asked: '식용유의 온도가 몇 °C 올라가는지(온도 변화)를 물어요. 나중 온도나 열량을 묻는 게 아니에요.',
    data: '열량 10 kcal, 식용유의 질량 1 kg, 비열 0.5 kcal/(kg·°C)가 중요해요. 물의 값은 비교용이에요.',
    firstMove: '열량 = 비열 × 질량 × 온도 변화에서 온도 변화만 모르니, 그것만 남기도록 식을 바꿔요.',
    figure: ElemExternalFigure('u03_heatgraph', caption: '기울기가 가파른 쪽 = 비열이 작은 쪽'),
    steps: [
      ElemTwoPassStep(
        ask: '온도 변화를 구하는 식은?',
        choices: ['열량 ÷ (비열 × 질량)', '열량 × 비열 × 질량', '비열 ÷ 열량'],
        answer: 0,
        ifRight: '맞아요. 모르는 온도 변화만 남기고 나눠요.',
        ifWrong: '열량 = 비열 × 질량 × 온도 변화예요. 온도 변화를 남기려면 비열 × 질량으로 나눠요.',
        board: '온도 변화 = 열량 ÷ (비열 × 질량)',
        explain: '열량 = 비열 × 질량 × 온도 변화예요. 온도 변화를 구하려면 열량을 비열 × 질량으로 나눠요.',
      ),
      ElemTwoPassStep(
        ask: '식용유의 비열 × 질량은?',
        choices: ['0.5', '1.5', '5'],
        answer: 0,
        ifRight: '맞아요. 0.5 × 1 = 0.5예요.',
        ifWrong: '0.5 × 1을 해 봐요.',
        board: '0.5 × 1 = 0.5',
        explain: '식용유의 비열은 0.5, 질량은 1 kg이니 비열 × 질량 = 0.5 × 1 = 0.5예요.',
      ),
      ElemTwoPassStep(
        ask: '그러면 온도 변화는 어떻게 구할까요?',
        choices: ['10 ÷ 0.5', '10 × 0.5', '10 − 0.5'],
        answer: 0,
        ifRight: '맞아요. 나눗셈은 직접 해 봐요.',
        ifWrong: '열량을 비열 × 질량으로 나눠요.',
        board: '온도 변화 = 10 ÷ 0.5',
        explain: '그래서 온도 변화는 10 ÷ 0.5로 구해요. 나눗셈은 2회차에서 직접 해 봐요.',
      ),
    ],
    handoff: '다른 방법도 있어요. 같은 열량 · 같은 질량이면 물은 10 ÷ 1 = 10 °C 올라요. 식용유의 비열은 물의 절반이니 온도 변화는 물의 2배예요. 두 방법의 답이 같은지 직접 풀어 확인해 봐요.',
  ),
  solve: _s2,
);

final g1u03MathStyle = _buildMathStyle();

MathStyleSpec _buildMathStyle() {
  registerMidSciG1u03Figures();
  return MathStyleSpec(
  prereq: g1u03Prereq,
    wideChoices: true,
    route: '1차시 온도 · 열평형 → 2차시 전도 · 대류 · 복사 · 단열 → 3차시 비열 · 열량 → 4차시 열팽창 → 실험 · 심화 → 최종정리, 한 칸씩 내 속도로',
    nodes: [
      MathNode(
        kind: MathNodeKind.concept,
        session: '1차시',
        label: '개념',
        title: '온도와 입자 운동, 열평형',
        sub: '6쪽 · 직접 해 보기 2',
        hint: '물을 가열해 입자가 빨라지는 모습을 보고, 뜨거운 것과 차가운 것을 맞대 열평형에 이르는 과정을 봐요.',
        icon: Icons.thermostat_rounded,
        lesson: _l1,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '1차시',
        label: '문제 ①',
        title: '질량이 다른 물을 섞을 때',
        sub: '두 번 풀이 → 직접 → 변형',
        hint: '호롱이와 두 번에 나눠 질량의 비로 열평형 온도를 구하고, 가중 평균으로 구하는 방법과 비교해요.',
        icon: Icons.table_chart_rounded,
        step: 0,
        twoPass: _tpMix,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '2차시',
        label: '개념',
        title: '전도 · 대류 · 복사와 단열',
        sub: '6쪽 · 직접 해 보기 3',
        hint: '막대의 촛농, 방 안 공기, 검은 캔과 흰 캔으로 열이 이동하는 세 길을 보고 보온병의 단열을 풀어 봐요.',
        icon: Icons.local_fire_department_rounded,
        lesson: _l2,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '3차시',
        label: '개념',
        title: '비열과 열량, 해륙풍',
        sub: '6쪽 · 직접 해 보기 2',
        hint: '같은 불꽃으로 물과 식용유를 가열해 비열을 정의하고, 열량을 계산하며 바닷가 바람을 설명해요.',
        icon: Icons.beach_access_rounded,
        lesson: _l3,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '3차시',
        label: '문제',
        title: '물과 식용유 가열 그래프',
        sub: '자료 소통 → 변형 풀이',
        hint: '가열 그래프의 기울기로 온도가 빨리 오르는 물질과 비열을 비교해요.',
        icon: Icons.show_chart_rounded,
        step: 1,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '3차시',
        label: '문제 ②',
        title: '같은 열량을 받은 식용유의 온도 변화',
        sub: '두 번 풀이 → 직접 → 변형',
        hint: '열량 식을 바꿔 온도 변화를 구하고, 비열의 비로 구하는 방법과 비교해요.',
        icon: Icons.bar_chart_rounded,
        step: 2,
        twoPass: _tpSpec,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '4차시',
        label: '개념',
        title: '열팽창과 그 활용',
        sub: '6쪽 · 직접 해 보기 2',
        hint: '가열한 구슬이 고리에 걸리는 모습과 휘는 바이메탈을 보고, 레일의 틈과 온도계로 열팽창의 대비 · 활용을 봐요.',
        icon: Icons.straighten_rounded,
        lesson: _l4,
      ),
      MathNode(
        kind: MathNodeKind.play,
        session: '실험',
        label: '실험 · 심화',
        title: '열평형 혼합 실험실 · 열 이동 분류 · 열기관',
        sub: '조작 놀이 + 물리학 맛보기',
        hint: '뜨거운 물의 양을 바꿔 섞은 온도를 맞히고, 생활 속 열 이동을 전도 · 대류 · 복사로 나눈 뒤 고등 물리학의 열기관을 살짝 맛봐요.',
        icon: Icons.sports_esports_rounded,
      ),
      MathNode(
        kind: MathNodeKind.wrap,
        session: '정리',
        label: '최종정리',
        title: '입자 운동으로 열을 한 줄로',
        sub: '연관관계 · 설계 · 첫 질문에 답하기',
        hint: '열평형 · 열의 이동 · 비열 · 열팽창을 한 장으로 묶고 초등 온도와 열 · 다음 단원 물질의 상태 변화와 이어요.',
        icon: Icons.hub_rounded,
        lesson: _wrap,
      ),
    ],
  );
}

/// 원고 전체(테스트 · Word 용).
const g1u03Sources = {
  'lesson1': kG1u03Lesson1,
  'lesson2': kG1u03Lesson2,
  'lesson3': kG1u03Lesson3,
  'lesson4': kG1u03Lesson4,
  'wrap': kG1u03Wrap,
  'solve1': kG1u03Solve1,
  'solve2': kG1u03Solve2,
  'branch_foam': kG1u03BranchFoam,
  'branch_ttuk': kG1u03BranchTtuk,
};
