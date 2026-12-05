/// 중과 (14) 전기와 자기 — 수학학습소 흐름(4차시: 마찰 전기 · 정전기 유도 / 전류 · 전압 · 저항 · 옴의 법칙 / 직렬 · 병렬 · 전기 에너지 · 소비 전력 / 전류의 자기 작용 · 전동기).
///
/// 원고: g2u14_sources.g.dart (content/g2u14_*.md 에서 생성). 그림: g2u14_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g2u14_figures.dart';
import 'g2u14_prereq.g.dart';
import 'g2u14_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u14_current', topic: '전류 방향의 약속', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u14Plan(kG2u14BranchCurrent)));
  midSciRegisterBranch(MidSciBranch(id: 'u14_commutator', topic: '정류자가 하는 일', backLabel: '원래 흐름으로', plan: () => g2u14Plan(kG2u14BranchCommutator)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan g2u14Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG2u14Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _l1() => g2u14Plan(kG2u14Lesson1);
ElemLessonPlan _l2() => g2u14Plan(kG2u14Lesson2);
ElemLessonPlan _l3() => g2u14Plan(kG2u14Lesson3);
ElemLessonPlan _l4() => g2u14Plan(kG2u14Lesson4);
ElemLessonPlan _wrap() => g2u14Plan(kG2u14Wrap);
ElemLessonPlan _s1() => g2u14Plan(kG2u14Solve1);
ElemLessonPlan _s2() => g2u14Plan(kG2u14Solve2);

/// 어려운 문제 ① 전압을 바꿀 때 흐르는 전류(두 번 풀이 + 저항을 먼저 구하는 방법과 비교).
/// 1회차: 호롱이 무엇을 묻는지 · 중요한 값 · 첫 걸음을 설명. 2회차: 호롱이 한 걸음씩 묻고 학생이 보기를 고른다.
final _tpOhm = MathTwoPassSpec(
  problem: ElemProblem(
    prompt: '어떤 니크롬선에 3 V를 걸었더니 150 mA의 전류가 흘렀어요. 같은 니크롬선에 12 V를 걸면 몇 mA의 전류가 흐를까요?',
    answer: '600',
    explanation: '저항이 같으니 전류는 전압에 비례해요. 12 V는 3 V의 4배라 150 × 4 = 600 mA예요.',
    figure: ElemExternalFigure('u14_circuit', args: ['3'], caption: '3 V · 150 mA → 12 V면?'),
  ),
  guide: ElemTwoPass(
    kind: '옴의 법칙 · 전압과 전류의 비례',
    asked: '같은 니크롬선에 12 V를 걸 때 흐르는 전류(mA)를 물어요. 저항을 묻는 게 아니에요.',
    data: '처음 전압 3 V, 그때 전류 150 mA, 바꾼 전압 12 V가 중요해요. 「같은 니크롬선」이라 저항이 그대로라는 게 열쇠예요.',
    firstMove: '저항이 같으면 전류는 전압에 비례해요. 그러니 전압이 몇 배가 되었는지부터 찾아요.',
    figure: ElemExternalFigure('u14_circuit', args: ['3'], caption: '3 V를 걸었을 때 150 mA'),
    steps: [
      ElemTwoPassStep(
        ask: '같은 니크롬선이라면 저항은 어떻게 될까요?',
        choices: ['그대로예요', '4배가 돼요', '절반이 돼요'],
        answer: 0,
        ifRight: '맞아요. 같은 니크롬선이라 저항은 바뀌지 않아요.',
        ifWrong: '저항은 니크롬선의 길이 · 굵기 · 물질로 정해져요. 전압을 바꿔도 그대로예요.',
        board: '저항 일정 → 전류는 전압에 비례',
        explain: '먼저 저항부터 봐요. 같은 니크롬선이라 길이 · 굵기 · 물질이 그대로니까 저항도 그대로예요. 저항이 같으면 전류는 전압에 비례해요.',
      ),
      ElemTwoPassStep(
        ask: '12 V는 3 V의 몇 배일까요?',
        choices: ['4배', '9배', '36배'],
        answer: 0,
        ifRight: '맞아요. 12 ÷ 3 = 4배예요.',
        ifWrong: '몇 배인지는 나눠서 구해요. 12 ÷ 3을 해 봐요.',
        board: '12 V ÷ 3 V = 4배',
        explain: '전압이 몇 배가 되었는지 나눠서 구해요. 12 ÷ 3 = 4이니까 전압이 4배가 되었어요.',
      ),
      ElemTwoPassStep(
        ask: '그러면 전류는 어떻게 구할까요?',
        choices: ['150 × 4', '150 + 4', '150 ÷ 4'],
        answer: 0,
        ifRight: '맞아요. 전류도 4배가 돼요. 곱셈은 직접 해 봐요.',
        ifWrong: '비례하면 같은 배수만큼 커져요. 더하거나 나누지 않아요.',
        board: '전류 = 150 mA × 4',
        explain: '전류도 같은 배수만큼 커져요. 그래서 150 mA에 4를 곱하면 돼요. 곱셈은 2회차에서 직접 해 봐요.',
      ),
    ],
    handoff:
        '다른 방법으로도 확인해 봐요. 먼저 저항을 구하면 3 ÷ 0.15 = 20 Ω이고, 12 V를 20 Ω으로 나누면 0.6 A예요. 비례로 푼 답과 같은지 직접 풀어 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 한 달 동안 쓴 전력량(두 번 풀이 + 모든 시간을 먼저 더하는 방법과 비교).
final _tpWh = MathTwoPassSpec(
  problem: ElemProblem(
    prompt: '소비 전력이 10 W인 LED 전등을 하루에 5시간씩 30일 동안 켰어요. 사용한 전력량은 모두 몇 Wh일까요?',
    answer: '1500',
    explanation: '하루 10 × 5 = 50 Wh이고, 30일이면 50 × 30 = 1500 Wh예요.',
    figure: ElemExternalFigure('u14_bars', args: ['led'], caption: 'LED 전등 10 W · 하루 5시간 · 30일'),
  ),
  guide: ElemTwoPass(
    kind: '소비 전력과 전력량',
    asked: '30일 동안 쓴 전기 에너지의 양(전력량, Wh)을 물어요. 소비 전력을 묻는 게 아니에요.',
    data: '소비 전력 10 W, 하루 사용 시간 5시간, 날 수 30일이 중요해요. 단위가 W와 시간이라 곱하면 Wh가 나와요.',
    firstMove: '전력량은 소비 전력 × 사용 시간이에요. 먼저 하루에 쓴 전력량부터 구해요.',
    figure: ElemExternalFigure('u14_bars', args: ['led'], caption: 'LED 전등의 소비 전력'),
    steps: [
      ElemTwoPassStep(
        ask: '하루에 쓴 전력량은 어떻게 구할까요?',
        choices: ['10 × 5', '10 + 5', '10 ÷ 5'],
        answer: 0,
        ifRight: '맞아요. 10 × 5 = 50 Wh예요.',
        ifWrong: '전력량은 소비 전력과 시간을 곱해요.',
        board: '하루 = 10 W × 5시간 = 50 Wh',
        explain: '전력량은 소비 전력 × 사용 시간이에요. 하루에는 10 W × 5시간 = 50 Wh를 써요.',
      ),
      ElemTwoPassStep(
        ask: '30일 동안 쓴 전력량은 하루 전력량의 몇 배일까요?',
        choices: ['30배', '5배', '10배'],
        answer: 0,
        ifRight: '맞아요. 날마다 똑같이 썼으니 30배예요.',
        ifWrong: '날 수가 30일이에요.',
        board: '30일 = 하루 전력량 × 30',
        explain: '날마다 똑같이 썼으니 30일 동안은 하루 전력량의 30배예요.',
      ),
      ElemTwoPassStep(
        ask: 'kWh로 나타내려면 Wh 값을 어떻게 할까요?',
        choices: ['1000으로 나눠요', '1000을 곱해요', '60으로 나눠요'],
        answer: 0,
        ifRight: '맞아요. 1 kWh = 1000 Wh예요. 답은 Wh로 직접 구해 봐요.',
        ifWrong: 'k는 1000을 뜻해요. 1000 Wh가 1 kWh예요.',
        board: '1 kWh = 1000 Wh',
        explain: '마지막으로 단위를 확인해요. 1 kWh = 1000 Wh이고, 이 문제는 Wh로 답하면 돼요.',
      ),
    ],
    handoff: '다른 방법도 있어요. 모든 사용 시간을 먼저 더하면 5 × 30 = 150시간이고, 10 W × 150시간을 해도 돼요. 두 방법의 답이 같은지 직접 풀어 확인해 봐요.',
  ),
  solve: _s2,
);

final g2u14MathStyle = _buildMathStyle();

MathStyleSpec _buildMathStyle() {
  registerMidSciG2u14Figures();
  return MathStyleSpec(
  prereq: g2u14Prereq,
    wideChoices: true,
    route: '1차시 마찰 전기 · 정전기 유도 → 2차시 전류 · 전압 · 저항 → 3차시 직렬 · 병렬 · 전기 에너지 → 4차시 전류의 자기 작용 · 전동기 → 실험 · 심화 → 최종정리, 한 칸씩 내 속도로',
    nodes: [
      MathNode(
        kind: MathNodeKind.concept,
        session: '1차시',
        label: '개념',
        title: '마찰 전기와 전기력, 정전기 유도',
        sub: '6쪽 · 직접 해 보기 3',
        hint: '풍선을 문질러 전자가 옮겨 가는 모습을 보고, 검전기에 대전체를 가까이 해 금속박이 벌어지는 까닭을 봐요.',
        icon: Icons.bolt_rounded,
        lesson: _l1,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '2차시',
        label: '개념',
        title: '전류와 전압, 저항, 옴의 법칙',
        sub: '6쪽 · 직접 해 보기 3',
        hint: '물 흐름 모형으로 전압 · 전류 · 저항을 잇고, 전압을 바꿔 전류계를 읽으며 옴의 법칙을 찾아요.',
        icon: Icons.electrical_services_rounded,
        lesson: _l2,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '2차시',
        label: '문제 ①',
        title: '전압을 바꿀 때 흐르는 전류',
        sub: '두 번 풀이 → 직접 → 변형',
        hint: '호롱이와 두 번에 나눠 비례로 전류를 구하고, 저항을 먼저 구하는 방법과 비교해요.',
        icon: Icons.table_chart_rounded,
        step: 0,
        twoPass: _tpOhm,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '2차시',
        label: '문제',
        title: '두 니크롬선의 저항 비교',
        sub: '자료 소통 → 변형 풀이',
        hint: '전압-전류 그래프에서 같은 전압의 전류를 읽어 저항을 비교해요.',
        icon: Icons.show_chart_rounded,
        step: 1,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '3차시',
        label: '개념',
        title: '직렬연결과 병렬연결, 전기 에너지와 소비 전력',
        sub: '6쪽 · 직접 해 보기 2',
        hint: '전구 하나를 빼 보며 직렬과 병렬을 비교하고, 부엌의 기구로 에너지 전환과 전력량을 봐요.',
        icon: Icons.lightbulb_rounded,
        lesson: _l3,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '3차시',
        label: '문제 ②',
        title: '한 달 동안 쓴 전력량',
        sub: '두 번 풀이 → 직접 → 변형',
        hint: '하루 전력량부터 구해 30일로 넓히고, 모든 시간을 먼저 더하는 방법과 비교해요.',
        icon: Icons.bar_chart_rounded,
        step: 2,
        twoPass: _tpWh,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '4차시',
        label: '개념',
        title: '전류가 만드는 자기장, 전동기',
        sub: '6쪽 · 직접 해 보기 3',
        hint: '도선에 전류를 흘려 나침반을 돌리고, 그네 도선과 전동기로 자기장 속 전류가 받는 힘을 봐요.',
        icon: Icons.cyclone_rounded,
        lesson: _l4,
      ),
      MathNode(
        kind: MathNodeKind.play,
        session: '실험',
        label: '실험 · 심화',
        title: '옴의 법칙 실험실 · 직렬 병렬 분류 · 전자기 유도',
        sub: '조작 놀이 + 물리학 맛보기',
        hint: '전압을 바꿔 전류를 맞히고, 생활 속 연결을 직렬과 병렬로 나눈 뒤 고등 물리학의 전자기 유도를 살짝 맛봐요.',
        icon: Icons.sports_esports_rounded,
      ),
      MathNode(
        kind: MathNodeKind.wrap,
        session: '정리',
        label: '최종정리',
        title: '전자의 이동에서 전동기까지',
        sub: '연관관계 · 설계 · 첫 질문에 답하기',
        hint: '정전기 · 전류 · 연결 · 에너지 · 자기를 한 장으로 묶고 물질의 구성 · 다음 단원 운동과 에너지와 이어요.',
        icon: Icons.hub_rounded,
        lesson: _wrap,
      ),
    ],
  );
}

/// 원고 전체(테스트 · Word 용).
const g2u14Sources = {
  'lesson1': kG2u14Lesson1,
  'lesson2': kG2u14Lesson2,
  'lesson3': kG2u14Lesson3,
  'lesson4': kG2u14Lesson4,
  'wrap': kG2u14Wrap,
  'solve1': kG2u14Solve1,
  'solve2': kG2u14Solve2,
  'branch_current': kG2u14BranchCurrent,
  'branch_commutator': kG2u14BranchCommutator,
};
