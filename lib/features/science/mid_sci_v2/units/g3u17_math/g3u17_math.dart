/// 중과 (17) 날씨와 기후변화 — 수학학습소 흐름(4차시: 대기권 · 복사 평형 · 온실 효과 / 대기 대순환 / 상대습도 · 구름 · 강수 / 기압 · 기단 · 전선 · 일기도).
///
/// 원고: g3u17_sources.g.dart (content/g3u17_*.md 에서 생성). 그림: g3u17_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart'
    show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../template/math_style.dart';
import '../g1_u03_heat.dart' show g1u03;
import '../g1_u04_states.dart' show g1u04;
import '../g1_u06_gas.dart' show g1u06;
import 'g3u17_figures.dart';
import 'g3u17_l1_drill.dart';
import 'g3u17_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan g3u17Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSciG3u17Figures();
  return ElemConceptMarkdown.parseDocument(raw).single.plan!;
});

ElemLessonPlan _l1() => g3u17Plan(kG3u17Lesson1);
ElemLessonPlan _l2() => g3u17Plan(kG3u17Lesson2);
ElemLessonPlan _l3() => g3u17Plan(kG3u17Lesson3);
ElemLessonPlan _l4() => g3u17Plan(kG3u17Lesson4);
ElemLessonPlan _wrap() => g3u17Plan(kG3u17Wrap);
ElemLessonPlan _s1() => g3u17Plan(kG3u17Solve1);
ElemLessonPlan _s2() => g3u17Plan(kG3u17Solve2);

/// 1차시 문제 노드(자료 읽기 원고 + O/X 은행 + 실전).
MathDrillSpec g3u17L1Drill() => u17L1Drill(() => g3u17Plan(kG3u17Lesson1Problems));

/// 어려운 문제 ① 공기를 식힐 때 응결하는 물의 양(두 번 풀이 + 표를 한 칸씩 내려가며 세는 방법과 비교).
final _tpCondense = MathTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '기온이 25 °C이고 수증기 15 g을 품은 공기 1 kg을 10 °C까지 식혔어요. 이때 응결해 물방울이 되는 수증기는 몇 g일까요? (포화 수증기량: 10 °C 8 g · 15 °C 10 g · 20 °C 15 g · 25 °C 20 g)',
    answer: '7',
    explanation: '10 °C의 공기는 8 g까지만 품을 수 있어서 15 − 8 = 7 g이 응결해요.',
    figure: ElemExternalFigure(
      'u17_sat',
      args: ['15', '25', 'q'],
      caption: '25 °C · 수증기 15 g → 10 °C로 식히면?',
    ),
  ),
  guide: ElemTwoPass(
    kind: '상대습도 · 이슬점과 응결량',
    asked: '10 °C까지 식혔을 때 물방울로 바뀌는 수증기의 양(g)을 물어요. 상대습도나 이슬점 자체를 묻는 게 아니에요.',
    data:
        '처음 기온 25 °C, 실제 수증기량 15 g, 식힌 기온 10 °C, 그리고 표의 포화 수증기량이 중요해요. 「공기 1 kg」이라 표의 값과 그대로 비교할 수 있어요.',
    firstMove: '먼저 이 공기가 몇 °C에서 꽉 차는지(이슬점) 찾아서, 10 °C가 이슬점보다 낮은지 확인해요. 낮다면 넘친 만큼 응결해요.',
    figure: ElemExternalFigure(
      'u17_sat',
      args: ['15', '25', 'q'],
      caption: '25 °C · 수증기 15 g인 공기를 10 °C로 식혀요',
    ),
    steps: [
      ElemTwoPassStep(
        ask: '수증기 15 g을 품은 이 공기의 이슬점은 몇 °C일까요?',
        choices: ['15 °C', '20 °C', '25 °C'],
        answer: 1,
        ifRight: '맞아요. 20 °C에서 포화 수증기량이 15 g이라 그때 꽉 차요.',
        ifWrong: '포화 수증기량이 실제 수증기량 15 g과 같아지는 기온을 표에서 찾아봐요.',
        board: '이슬점 = 20 °C (포화 수증기량 15 g)',
        explain: '먼저 이슬점을 찾아요. 이 공기에는 수증기가 15 g 있어요. 표에서 포화 수증기량이 15 g인 기온은 20 °C라서, 이 공기는 20 °C까지 식으면 꽉 차요. 그래서 이슬점은 20 °C예요.',
      ),
      ElemTwoPassStep(
        ask: '10 °C의 공기 1 kg이 품을 수 있는 수증기는 최대 몇 g일까요?',
        choices: ['8 g', '10 g', '15 g'],
        answer: 0,
        ifRight: '맞아요. 10 °C까지 식히면 8 g까지만 품을 수 있어요.',
        ifWrong: '표에서 10 °C 칸의 포화 수증기량을 읽어요.',
        board: '10 °C 포화 수증기량 = 8 g',
        explain: '10 °C는 이슬점 20 °C보다 낮으니 물방울이 생겨요. 표에서 10 °C 칸을 읽으면 공기 1 kg은 수증기를 8 g까지만 품을 수 있어요.',
      ),
      ElemTwoPassStep(
        ask: '응결하는 양은 어떻게 구할까요?',
        choices: ['15 − 8', '20 − 8', '15 − 10'],
        answer: 0,
        ifRight: '맞아요. 실제로 있던 15 g에서 남을 수 있는 8 g을 빼요. 뺄셈은 직접 해 봐요.',
        ifWrong: '20 g은 25 °C의 포화 수증기량이라 실제로 있던 양이 아니에요. 실제 수증기량에서 빼요.',
        board: '응결량 = 실제 수증기량 − 10 °C 포화 수증기량',
        explain: '처음 있던 수증기 15 g 가운데 8 g만 공기에 남을 수 있으니, 넘친 만큼이 응결해요. 15 − 8 = 7 g이 물방울이 돼요. 25 °C의 포화 수증기량 20 g은 실제로 있던 양이 아니라서 빼는 데 쓰지 않아요.',
        figure: ElemExternalFigure(
          'u17_sat',
          args: ['15', '25', 'cool'],
          caption: '빨간 선만큼 응결',
        ),
      ),
    ],
    handoff:
        '다른 방법으로도 확인해 봐요. 이슬점 20 °C부터 표를 한 칸씩 내려가면 15 °C에서 15 − 10 = 5 g, 10 °C에서 10 − 8 = 2 g이 더 응결해 모두 7 g이에요. 한 번에 빼는 방법과 답이 같은지 직접 풀어 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 구름이 생기기 시작하는 높이(두 번 풀이 + 그래프에서 두 선이 만나는 점을 읽는 방법과 비교).
final _tpCloud = MathTwoPassSpec(
  problem: ElemProblem(
    prompt:
        '지표에서 기온이 26 °C이고 이슬점이 18 °C인 공기 덩어리가 산비탈을 따라 올라가요. 구름이 생기기 전에는 100 m마다 1 °C씩 내려간다고 할 때, 구름이 생기기 시작하는 높이는 몇 m일까요?',
    answer: '800',
    explanation: '26 − 18 = 8 °C를 내려가야 하고, 100 m마다 1 °C씩이라 8 × 100 = 800 m예요.',
    figure: ElemExternalFigure(
      'u17_cloud',
      args: ['26', 'q'],
      caption: '지표 26 °C · 이슬점 18 °C · 구름 밑면은?',
    ),
  ),
  guide: ElemTwoPass(
    kind: '단열 팽창 · 구름 밑면 높이',
    asked: '공기 덩어리가 올라가다 구름이 생기기 시작하는 높이(m)를 물어요. 산의 높이를 묻는 게 아니에요.',
    data: '지표 기온 26 °C, 이슬점 18 °C, 「100 m마다 1 °C」가 중요해요. 구름이 생기기 전에는 이슬점이 바뀌지 않는다고 어림해요.',
    firstMove: '구름은 공기 온도가 이슬점까지 내려가야 생겨요. 그러니 몇 °C를 내려가야 하는지부터 구해요.',
    figure: ElemExternalFigure(
      'u17_cloud',
      args: ['26', 'q'],
      caption: '올라가며 식는 공기 덩어리',
    ),
    steps: [
      ElemTwoPassStep(
        ask: '구름이 생기기 시작할 때 공기 덩어리의 온도는 몇 °C일까요?',
        choices: ['26 °C', '18 °C', '0 °C'],
        answer: 1,
        ifRight: '맞아요. 이슬점인 18 °C까지 식어야 응결이 시작돼요.',
        ifWrong: '응결이 시작되는 온도가 무엇이었는지 떠올려 봐요.',
        board: '구름 시작 = 공기 온도가 이슬점 18 °C에 이를 때',
        explain: '구름은 공기 온도가 이슬점까지 내려가 수증기가 응결하기 시작할 때 생겨요. 그래서 구름이 생기기 시작할 때 공기 덩어리의 온도는 이슬점인 18 °C예요.',
      ),
      ElemTwoPassStep(
        ask: '지표에서 그때까지 공기의 온도는 몇 °C 내려가야 할까요?',
        choices: ['8 °C', '18 °C', '44 °C'],
        answer: 0,
        ifRight: '맞아요. 26 − 18 = 8 °C를 내려가야 해요.',
        ifWrong: '지표 기온에서 이슬점을 빼요. 더하는 게 아니에요.',
        board: '내려갈 온도 = 26 − 18 = 8 °C',
        explain: '지표에서 26 °C였던 공기가 18 °C가 되려면 26 − 18 = 8 °C를 내려가야 해요.',
      ),
      ElemTwoPassStep(
        ask: '1 °C 내려가려면 몇 m 올라가야 할까요?',
        choices: ['10 m', '100 m', '1000 m'],
        answer: 1,
        ifRight: '맞아요. 100 m마다 1 °C씩이에요. 곱셈은 직접 해 봐요.',
        ifWrong: '문제에 「100 m마다 1 °C」라고 주어졌어요.',
        board: '1 °C ↔ 100 m',
        explain: '문제에서 100 m 올라갈 때마다 1 °C씩 내려간다고 했어요. 8 °C를 내려가려면 8 × 100 = 800 m를 올라가야 해요. 그래서 구름은 800 m 높이에서 생기기 시작해요.',
      ),
    ],
    handoff:
        '다른 방법도 있어요. 높이에 따른 공기 온도 그래프를 그리면 26 °C에서 시작해 내려가는 선이 이슬점 18 °C 선과 만나는 높이가 구름 밑면이에요. 계산과 그래프의 답이 같은지 직접 풀어 확인해 봐요.',
  ),
  solve: _s2,
);

/// 단원 들어가기 전 연관 개념 O/X(중1 「열」 · 「물질의 상태 변화」 · 「기체의 성질」). 4문장 · 3개 이상 맞히면 통과.
final g3u17Prereq = MathPrereq(
  items: const [
    MathPrereqItem(
      statement: '복사는 공기 같은 물질이 있어야만 열이 전달돼요.',
      isTrue: false,
      explain: '복사는 물질 없이 열이 바로 전달돼요. 그래서 태양 에너지가 텅 빈 우주를 지나 지구까지 와요.',
      conceptId: 'radiation',
    ),
    MathPrereqItem(
      statement: '냄비 속 물처럼 데워진 액체나 기체는 위로 올라가고, 찬 것은 아래로 내려오며 열을 옮겨요.',
      isTrue: true,
      explain: '이게 대류예요. 대기에서도 데워진 공기가 올라가고 찬 공기가 내려와요.',
      conceptId: 'convection',
    ),
    MathPrereqItem(
      statement: '공기 중 수증기가 차가운 컵에 닿아 물방울이 되는 것을 액화라고 해요.',
      isTrue: true,
      explain: '기체가 액체로 바뀌는 액화예요. 이번 단원에서는 수증기가 물방울이 되는 것을 응결이라고 불러요.',
      conceptId: 'liquefaction',
    ),
    MathPrereqItem(
      statement: '기체를 누르는 압력이 작아지면 기체의 부피도 작아져요.',
      isTrue: false,
      explain: '압력이 작아지면 부피는 커져요. 높은 산에서 과자 봉지가 부푸는 것과 같아요.',
      conceptId: 'gas',
    ),
  ],
  concepts: [
    MathPrereqConcept(
      id: 'radiation',
      unitLabel: '중1 「열」',
      name: '복사',
      review: const [
        '복사는 물질을 거치지 않고 열이 바로 전달되는 방법이에요. 난로 앞에 서면 난로에 닿지 않아도 얼굴이 따뜻해지는 게 복사예요.',
        '태양 에너지도 텅 빈 우주를 지나 복사로 지구까지 와요. 이번 단원의 태양 복사 에너지와 지구 복사 에너지가 모두 복사예요.',
      ],
      linkLabel: '중1 「열」 개념정리 전체 보기',
      linkUnit: () => g1u03,
    ),
    MathPrereqConcept(
      id: 'convection',
      unitLabel: '중1 「열」',
      name: '대류',
      review: const [
        '대류는 액체나 기체가 직접 돌며 열을 옮기는 방법이에요. 냄비 바닥에서 데워진 물은 위로 올라가고, 위의 찬 물은 아래로 내려와요.',
        '대기도 같아요. 지표에서 데워진 공기가 올라가고 찬 공기가 내려오면서 대류권에서 날씨가 생겨요.',
      ],
      linkLabel: '중1 「열」 개념정리 전체 보기',
      linkUnit: () => g1u03,
    ),
    MathPrereqConcept(
      id: 'liquefaction',
      unitLabel: '중1 「물질의 상태 변화」',
      name: '액화',
      review: const [
        '기체가 액체로 바뀌는 것을 액화라고 해요. 차가운 컵 표면에 물방울이 맺히는 것은 공기 중 수증기가 액화한 거예요.',
        '이번 단원에서는 수증기가 물방울이 되는 것을 응결이라고 불러요. 구름도 수증기가 응결해서 생겨요.',
      ],
      linkLabel: '중1 「물질의 상태 변화」 개념정리 전체 보기',
      linkUnit: () => g1u04,
    ),
    MathPrereqConcept(
      id: 'gas',
      unitLabel: '중1 「기체의 성질」',
      name: '압력과 부피',
      review: const [
        '기체는 누르는 압력이 작아지면 부피가 커져요. 높은 산에 오르면 과자 봉지가 부푸는 것도 바깥 압력이 작아졌기 때문이에요.',
        '이번 단원에서 위로 올라간 공기는 주위 기압이 낮아 부피가 커지며 식어요. 이것이 구름이 생기는 첫걸음이에요.',
      ],
      linkLabel: '중1 「기체의 성질」 개념정리 전체 보기',
      linkUnit: () => g1u06,
    ),
  ],
);

final g3u17MathStyle = _buildMathStyle();

/// 그림을 먼저 등록한 뒤 만든다(두 번 풀이 문제 칸을 개념 칸보다 먼저 열어도 그림이 보이게).
MathStyleSpec _buildMathStyle() {
  registerMidSciG3u17Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g3u17Prereq,
    route:
        '1차시 대기권 · 복사 평형 · 온실 효과 → 2차시 대기 대순환 → 3차시 상대습도 · 구름 · 강수 → 4차시 기압 · 기단 · 전선 · 일기도 → 실험 · 심화 → 최종정리, 한 칸씩 내 속도로',
    nodes: [
      MathNode(
        kind: MathNodeKind.concept,
        session: '1차시',
        label: '개념',
        title: '대기권과 복사 평형, 온실 효과',
        sub: '6쪽 · 직접 해 보기 2',
        hint: '열기구로 올라가며 대기권 네 층을 나누고, 온실 기체 양을 바꿔 온실 효과와 지구 온난화를 봐요.',
        icon: Icons.thermostat_rounded,
        lesson: _l1,
      ),
      MathNode(
        kind: MathNodeKind.drill,
        session: '1차시',
        label: '문제',
        title: '자료로 익히는 복사 평형과 지구 온난화',
        sub: '자료 5개 · 유형별 O/X → 실전',
        hint: '에너지 흐름 그림을 층마다 계산하고, 기온 · 이산화 탄소 · 실험 · 온난화 자료를 O/X로 익힌 뒤 실전 문제를 풀어요.',
        icon: Icons.bar_chart_rounded,
        step: 2,
        drill: g3u17L1Drill,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '2차시',
        label: '개념',
        title: '대기 대순환과 위도별 바람',
        sub: '6쪽 · 직접 해 보기 1',
        hint: '위도별 에너지 불균형을 보고, 공기를 돌려 무역풍 · 편서풍 · 극동풍이 생기는 모습을 봐요.',
        icon: Icons.public_rounded,
        lesson: _l2,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '3차시',
        label: '개념',
        title: '상대습도와 구름, 비와 눈',
        sub: '6쪽 · 직접 해 보기 3',
        hint: '기온을 바꿔 상대습도를 보고, 페트병 뚜껑을 열고 공기를 올려 보내 구름이 생기는 까닭을 봐요.',
        icon: Icons.cloud_rounded,
        lesson: _l3,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '3차시',
        label: '문제 ①',
        title: '식힌 공기에서 응결하는 물의 양',
        sub: '두 번 풀이 → 직접 → 변형',
        hint: '호롱이와 두 번에 나눠 이슬점과 응결량을 구하고, 표를 한 칸씩 내려가는 방법과 비교해요.',
        icon: Icons.table_chart_rounded,
        step: 0,
        twoPass: _tpCondense,
      ),
      MathNode(
        kind: MathNodeKind.problem,
        session: '3차시',
        label: '문제 ②',
        title: '구름이 생기기 시작하는 높이',
        sub: '두 번 풀이 → 직접 → 변형',
        hint: '계산과 그래프 읽기를 비교하고, 상승 공기 그래프 문제로 넓혀요.',
        icon: Icons.show_chart_rounded,
        step: 1,
        twoPass: _tpCloud,
      ),
      MathNode(
        kind: MathNodeKind.concept,
        session: '4차시',
        label: '개념',
        title: '기압과 바람, 기단과 전선, 일기도',
        sub: '6쪽 · 직접 해 보기 2',
        hint: '낮과 밤을 바꿔 해륙풍을 불게 하고, 전선을 움직여 구름과 비가 어떻게 달라지는지 봐요.',
        icon: Icons.air_rounded,
        lesson: _l4,
      ),
      MathNode(
        kind: MathNodeKind.play,
        session: '실험',
        label: '실험 · 심화',
        title: '상대습도 실험실 · 고기압 저기압 분류 · 태풍의 에너지',
        sub: '조작 놀이 + 지구과학 맛보기',
        hint: '기온을 바꿔 상대습도를 맞히고, 고기압과 저기압의 날씨를 나눈 뒤 고등 지구과학의 태풍을 살짝 맛봐요.',
        icon: Icons.sports_esports_rounded,
      ),
      MathNode(
        kind: MathNodeKind.wrap,
        session: '정리',
        label: '최종정리',
        title: '지구의 에너지에서 오늘의 날씨까지',
        sub: '연관관계 · 설계 · 첫 질문에 답하기',
        hint: '복사 평형 · 대기 대순환 · 구름 · 기압을 한 장으로 묶고 중1 열 · 다음 단원 수권과 이어요.',
        icon: Icons.hub_rounded,
        lesson: _wrap,
      ),
    ],
  );
}

/// 원고 전체(테스트 · Word 용).
/// 「잘 모르겠어요」 를 고르면 여는 반사 · 흡수 짧은 흐름(1차시 Step 3, 지구 에너지 그림 앞).
ElemLessonPlan g3u17BranchReflectPlan() => g3u17Plan(kG3u17BranchReflect);

/// 「궁금해요」 를 고르면 여는 짧은 흐름: 이산화 탄소를 가장 중요하게 다루는 까닭(1차시 Step 4).
ElemLessonPlan g3u17BranchCo2Plan() => g3u17Plan(kG3u17BranchCo2);

const g3u17Sources = {
  'lesson1': kG3u17Lesson1,
  'lesson1_problems': kG3u17Lesson1Problems,
  'lesson2': kG3u17Lesson2,
  'lesson3': kG3u17Lesson3,
  'lesson4': kG3u17Lesson4,
  'wrap': kG3u17Wrap,
  'solve1': kG3u17Solve1,
  'solve2': kG3u17Solve2,
  'branch_reflect': kG3u17BranchReflect,
  'branch_co2': kG3u17BranchCo2,
};
