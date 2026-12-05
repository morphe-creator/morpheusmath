// 과학 1 · (5) 힘의 작용 (9과05-01~04) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g1u05_math/g1u05_math.dart';

const _frc = StudyImage('assets/images/mid_science/v2/msci_g1u5_force.webp', '용수철저울에 매단 사과 · 늘어난 용수철 · 빗면 위 나무토막');
const _flt = StudyImage('assets/images/mid_science/v2/msci_g1u5_float.webp', '물에 뜨는 배와 통나무, 가라앉는 돌, 얼음길 신발과 스케이트');
const _hi = Color(0xFF2F6FDE);

// Step 1: 용수철에 매단 추의 무게와 늘어난 길이 (k cm/N)
GraphSpec _springGraph(int k, {int? w}) => GraphSpec(
      tMax: 10,
      vMax: (12 * k).toDouble(),
      tStep: 2,
      vStep: (2 * k).toDouble(),
      xTitle: '추의 무게 (N)',
      yTitle: '늘어난 길이 (cm)',
      shapes: [
        GLine([(0, 0), (8, (8 * k).toDouble())], const Color(0xFF2F6FDE)),
        GDots([for (var x = 2; x <= 8; x += 2) (x.toDouble(), (k * x).toDouble())], const Color(0xFF1B4A9C)),
        if (w != null && w > 8) GLine([(8, (8 * k).toDouble()), (w.toDouble(), (k * w).toDouble())], const Color(0xFFD9262B), w: 2.2, dashed: true),
        if (w != null) GLine([(w.toDouble(), 0), (w.toDouble(), (k * w).toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: w == null ? const [] : [GLabel(w.toDouble(), (k * w).toDouble(), '${k * w} cm', color: const Color(0xFFD9262B), anchor: Alignment.bottomRight)],
      caption: '용수철이 늘어나는 범위 안에서 측정',
    );

// Step 2: 지구와 달에서 잰 무게
List<List<String>> _moonRows(int w, int q, {bool answer = false}) => [
      ['물체', '지구에서 무게 (N)', '달에서 무게 (N)'],
      ['A', '60', '10'],
      ['B', q == 0 || answer ? '$w' : '?', q == 1 || answer ? '${w ~/ 6}' : '?'],
    ];

// Step 3: 공기 중 · 물속에서 잰 무게
BarSpec _buoyBars(int aA, int bA, int bB, {Set<int> hi = const {}}) => BarSpec(
      [BarItem('A 공기 중', aA.toDouble()), BarItem('A 물속', (aA - bA).toDouble()), BarItem('B 공기 중', 9), BarItem('B 물속', (9 - bB).toDouble())],
      yMax: 14,
      yStep: 2,
      yTitle: '용수철저울 눈금 (N)',
      hi: hi,
      caption: '물체 A, B를 용수철저울에 매달아 공기 중과 물속에서 측정',
    );

final g1u05 = UnitSpec(
  area: SciArea.physics,
  badge: '중과 (5)',
  book: '과학 1',
  title: '힘의 작용',
  standards: const ['9과05-01', '9과05-02', '9과05-03', '9과05-04'],
  study: const [
    StudyScreen(image: _frc, tag: StudyTag.example, headline: '용수철저울에 사과를 걸면?', steps: [
      '사과를 걸면 용수철이 쭉 늘어나요.',
      '사과를 손에 들면 무게가 느껴지고, 놓으면 아래로 떨어져요.',
      '물체의 모양이나 운동 상태를 바꾸는 원인, 바로 **힘**이에요!',
    ]),
    StudyScreen(image: _frc, tag: StudyTag.term, headline: '힘을 나타내는 방법', steps: [
      '힘은 **화살표**로 나타내요: 시작점 = 작용점, 방향 = 힘의 방향, 길이 = 힘의 크기.',
      '힘의 단위는 **N(뉴턴)**이에요.',
      '크기가 같고 방향이 반대인 두 힘이 한 물체에 작용하면 **힘의 평형** — 물체가 움직이지 않아요.',
    ], terms: ['힘', 'N(뉴턴)', '힘의 평형']),
    StudyScreen(image: _frc, tag: StudyTag.principle, headline: '**중력**과 **탄성력**', steps: [
      '**중력**: 지구가 물체를 당기는 힘, 그 크기가 **무게** — 질량 1 kg의 무게는 약 9.8 N.',
      '달의 중력은 지구의 약 6분의 1 → 무게도 6분의 1, **질량은 그대로**.',
      '**탄성력**: 변형된 물체가 원래대로 돌아가려는 힘 — 용수철이 늘어난 길이는 힘의 크기에 비례해요.',
    ], terms: ['중력', '무게', '질량', '탄성력']),
    StudyScreen(image: _flt, tag: StudyTag.principle, headline: '**마찰력**과 **부력**', steps: [
      '**마찰력**: 물체의 운동을 방해하는 힘 — 접촉면이 거칠수록, 무게가 클수록 커요.',
      '미끄럼 방지 밑창은 마찰력을 크게, 스케이트 날은 작게 이용해요.',
      '**부력**: 물이나 공기가 물체를 위로 밀어 올리는 힘 — 부력 = 공기 중 무게 − 물속 무게',
    ], terms: ['마찰력', '부력']),
    StudyScreen(image: _flt, tag: StudyTag.term, headline: '힘과 **운동 상태**의 변화', steps: [
      '운동 방향으로 힘을 받으면 점점 빨라지고, 반대 방향이면 느려져요.',
      '운동 방향과 수직으로 힘을 받으면 운동 방향이 바뀌어요.',
      '힘의 평형 상태에서 멈춘 물체는 계속 멈춰 있어요.',
    ], terms: ['운동 상태']),
  ],
  dialogue: const [
    DialogueTurn(image: _frc, ask: '힘의 크기를 화살표로 나타낼 때 무엇으로 표현할까요?', choices: ['화살표의 색', '화살표의 길이', '화살표의 굵기'], correct: 1,
        hints: {0: '색은 정해진 약속이 아니에요.', 2: '굵기가 아니라 다른 것을 재요.'}, right: '맞아요! 화살표가 **길수록** 힘이 커요.'),
    DialogueTurn(image: _frc, ask: '질량 6 kg인 물체를 달에 가져가면 질량은?', choices: ['1 kg', '6 kg', '36 kg'], correct: 1,
        hints: {0: '6분의 1이 되는 건 무게예요.', 2: '질량이 늘어날 까닭이 없어요.'}, right: '정답! **질량**은 장소가 바뀌어도 변하지 않는 물질의 고유한 양이에요.'),
    DialogueTurn(image: _frc, ask: '용수철에 거는 힘이 2배가 되면 늘어난 길이는?', choices: ['2분의 1', '그대로', '2배'], correct: 2,
        hints: {0: '힘이 커지면 더 많이 늘어나요.', 1: '무거운 추를 걸면 더 늘어나요.'}, right: '맞아요! 늘어난 길이는 힘의 크기에 **비례**해요.'),
    DialogueTurn(image: _flt, ask: '빙판길에서 덜 미끄러지려면 어떤 신발이 좋을까요?', choices: ['밑창이 매끈한 신발', '밑창이 울퉁불퉁한 신발', '바퀴 달린 신발'], correct: 1,
        hints: {0: '매끈하면 마찰력이 작아요.', 2: '바퀴는 마찰을 줄여 더 잘 굴러가요.'}, right: '정답! 거친 밑창은 **마찰력**을 크게 해요.'),
    DialogueTurn(image: _flt, ask: '물속에서 돌이 공기 중보다 가볍게 느껴지는 까닭은?', choices: ['부력 때문에', '마찰력 때문에', '중력이 사라져서'], correct: 0,
        hints: {1: '마찰력은 운동을 방해하는 힘이에요.', 2: '물속에서도 중력은 그대로 작용해요.'}, right: '맞아요! 물이 위로 밀어 올리는 **부력** 때문이에요.'),
  ],
  steps: [
    StepSpec(
      title: '추의 무게와 용수철이 늘어난 길이',
      kind: '선그래프 · 비례 관계',
      icon: Icons.show_chart_rounded,
      hint: '그래프에서 1 N당 늘어난 길이를 구해 비례식으로 계산해요.',
      talks: [
        DataTalk(
          lead: '그래프는 추의 무게에 따라 용수철이 늘어난 길이예요. 원점을 지나는 직선이면 두 값이 **비례**한다는 뜻이에요.',
          materials: [_springGraph(2)],
          ask: '추의 무게가 2배가 되면 늘어난 길이는?',
          choices: const ['그대로', '2배', '4배'],
          correct: 1,
          hints: const {0: '그래프가 오른쪽 위로 올라가요.', 2: '원점을 지나는 직선이에요. 제곱이 아니에요.'},
          explain: '그래프가 원점을 지나는 **직선** → 늘어난 길이는 무게에 **비례**해요.',
        ),
        DataTalk(
          lead: '비례하면 **1 N당 늘어난 길이**를 먼저 구한 뒤, 걸어 준 무게만큼 곱하면 돼요.',
          materials: [_springGraph(2, w: 5)],
          ask: '1 N에 2 cm씩 늘어나는 용수철에 5 N을 걸면?',
          choices: const ['7 cm', '10 cm', '25 cm'],
          correct: 1,
          hints: const {0: '더하지 말고 곱해요.', 2: '5 × 5가 아니라 2 × 5예요.'},
          explain: '2 cm × 5 = **10 cm**',
          keyPoint: '늘어난 길이 = 1 N당 길이 × 무게',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 그래프 해석',
        params: const [ParamRange('k', [1, 2, 3]), ParamRange('w', [5, 7, 12]), ParamRange('q', [0, 1])],
        defaults: const {'k': 2, 'w': 7, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final k = p['k']!, w = p['w']!, q = p['q']!, l = k * w;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 용수철에 매단 추의 무게와 늘어난 길이의 관계이다. 이 용수철에 **$w N**의 추를 매달면 늘어난 길이는 몇 cm인가?'
                : '그래프는 용수철에 매단 추의 무게와 늘어난 길이의 관계이다. 어떤 물체를 매달았더니 용수철이 **$l cm** 늘어났다. 이 물체의 무게는 몇 N인가?',
            questionMaterials: [_springGraph(k)],
            solutionMaterials: [_springGraph(k, w: w)],
            correct: q == 0 ? l : w,
            distractors: q == 0 ? [w, l + k, l - k, k + w] : [l, l * k, w + 1, w - 1],
            fillStep: q == 0 ? k : 1,
            unit: q == 0 ? 'cm' : 'N',
            solution: [
              SolStep('그래프에서 2 N일 때 ${2 * k} cm → 1 N당 **$k cm**'),
              if (q == 0) SolStep('$k × $w = **$l cm**') else SolStep('$l ÷ $k = **$w N**'),
            ],
            trap: q == 0 ? '무게와 1 N당 길이를 더하지 않기 — 비례 관계이므로 곱해요.' : '늘어난 길이($l)를 그대로 무게로 답하지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '지구와 달에서 잰 무게',
      kind: '표 자료 · 무게와 질량',
      icon: Icons.table_chart_rounded,
      hint: '달에서의 무게는 지구의 6분의 1, 질량은 그대로라는 것을 표에서 확인해요.',
      talks: [
        DataTalk(
          lead: '**무게**는 물체에 작용하는 중력의 크기라서 장소에 따라 달라져요. 달의 중력은 지구보다 약해요.',
          materials: [TableSpec(_moonRows(120, 0))],
          ask: 'A의 무게는 지구에서 60 N, 달에서 10 N이에요. 달에서의 무게는 지구의 몇 분의 몇일까요?',
          choices: const ['2분의 1', '6분의 1', '10분의 1'],
          correct: 1,
          hints: const {0: '60의 절반은 30이에요.', 2: '60을 10으로 나누면 6이에요.'},
          explain: '60 ÷ 10 = 6 → 달에서의 무게는 지구의 **6분의 1**이에요. 달의 중력이 지구의 약 6분의 1이기 때문!',
        ),
        DataTalk(
          lead: '**질량**은 물체가 가진 물질의 양이라 어디서 재도 변하지 않아요. 무게와 질량을 구별해 봐요.',
          materials: [TableSpec(_moonRows(120, 0), hiRows: {1: _hi})],
          ask: '그렇다면 A의 **질량**은 달에서 어떻게 될까요?',
          choices: const ['줄어요', '그대로예요', '늘어나요'],
          correct: 1,
          hints: const {0: '줄어드는 것은 무게예요.', 2: '물질의 양이 늘지 않았어요.'},
          explain: '질량은 장소와 관계없이 **그대로**예요. 무게(중력의 크기)만 6분의 1로 줄어요.',
          keyPoint: '무게는 장소에 따라 변함 · 질량은 그대로',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('w', [120, 180, 240, 300, 360]), ParamRange('q', [0, 1])],
        defaults: const {'w': 240, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final w = p['w']!, q = p['q']!, m = w ~/ 6;
          return PracticeInstance(
            stem: q == 0 ? '표에서 물체 B를 달에서 재면 무게는 몇 N인가?' : '표에서 달에서 잰 B의 무게가 $m N이다. 지구에서 재면 B의 무게는 몇 N인가?',
            questionMaterials: [TableSpec(_moonRows(w, q))],
            solutionMaterials: [TableSpec(_moonRows(w, q, answer: true), hiRows: {1: _hi, 2: _hi}, caption: '해설: A 줄의 비율을 B에 적용')],
            correct: q == 0 ? m : w,
            distractors: q == 0 ? [w, m + 10, w - 60, m * 2] : [m, w + 60, w - 60, w * 2],
            fillStep: 10,
            unit: 'N',
            solution: [
              SolStep('A: 지구 60 N → 달 10 N, 달에서의 무게는 지구의 **6분의 1**'),
              if (q == 0) SolStep('B: $w ÷ 6 = **$m N**') else SolStep('B: $m × 6 = **$w N**'),
            ],
            trap: q == 0 ? '질량이 변하지 않는다고 무게까지 그대로라고 착각하지 않기.' : '지구 무게를 구할 때는 6으로 나누는 게 아니라 곱해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '공기 중과 물속에서 잰 무게',
      kind: '막대그래프 · 부력',
      icon: Icons.bar_chart_rounded,
      hint: '두 막대의 차이로 부력의 크기를 구해요.',
      talks: [
        DataTalk(
          lead: '물속에 잠긴 물체는 물이 위로 밀어 올리는 힘, **부력**을 받아요. 그래서 물속에서 잰 무게가 줄어요.',
          materials: [_buoyBars(10, 4, 3)],
          ask: '물속에서 잰 무게가 더 작은 까닭은?',
          choices: const ['물이 위로 밀어 올려서', '물이 아래로 당겨서', '질량이 줄어서'],
          correct: 0,
          hints: const {1: '아래로 당기면 더 무거워지겠죠?', 2: '물체의 질량은 그대로예요.'},
          explain: '물이 물체를 **위로** 밀어 올리는 부력 때문에 저울 눈금이 줄어요.',
        ),
        DataTalk(
          lead: '부력의 크기는 **공기 중 무게에서 물속 무게를 뺀 값**이에요. 두 막대를 비교해 봐요.',
          materials: [_buoyBars(10, 4, 3, hi: {0, 1})],
          ask: 'A가 받는 부력은?',
          choices: const ['4 N', '6 N', '10 N'],
          correct: 0,
          hints: const {1: '6 N은 물속에서 잰 값이에요.', 2: '10 N은 공기 중에서 잰 값이에요.'},
          explain: '부력 = 공기 중 무게 − 물속 무게 = 10 − 6 = **4 N**',
          keyPoint: '부력 = 공기 중 − 물속',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('aA', [8, 10, 12]), ParamRange('bA', [2, 4]), ParamRange('bB', [1, 3]), ParamRange('j', [0, 1])],
        defaults: const {'aA': 12, 'bA': 4, 'bB': 3, 'j': 0},
        valid: (p) => p['bA']! != p['bB']!,
        build: (p) {
          final aA = p['aA']!, bA = p['bA']!, bB = p['bB']!, j = p['j']!;
          final air = j == 0 ? aA : 9, water = j == 0 ? aA - bA : 9 - bB, ans = air - water;
          final nm = j == 0 ? 'A' : 'B';
          return PracticeInstance(
            stem: '그래프는 물체 A, B를 용수철저울에 매달아 공기 중과 물속에서 잰 값이다. 물체 **$nm**가 물속에서 받는 부력의 크기는 몇 N인가?',
            questionMaterials: [_buoyBars(aA, bA, bB)],
            solutionMaterials: [_buoyBars(aA, bA, bB, hi: j == 0 ? {0, 1} : {2, 3})],
            correct: ans,
            distractors: [water, air, j == 0 ? bB : bA, air + water],
            fillStep: 1,
            unit: 'N',
            solution: [
              SolStep('$nm: 공기 중 **$air N**, 물속 **$water N**'),
              SolStep('부력 = $air − $water = **$ans N**'),
            ],
            trap: '물속에서 잰 값($water N)을 부력으로 착각하지 않기 — 두 값의 차이가 부력이에요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '용수철 늘이기 실험',
      guide: '1 N에 2 cm씩 늘어나는 용수철에 추를 걸어 봐요. 무게가 2배, 3배가 되면 길이는 어떻게 될까요?',
      varLabel: '추의 무게',
      unit: 'N',
      min: 0,
      max: 10,
      step: 1,
      readouts: [LabReadout('늘어난 길이', 'cm', (x) => 2 * x, 20), LabReadout('탄성력의 크기', 'N', (x) => x, 10)],
      missions: [
        LabMission('용수철을 6 cm 늘이기', (x, s) => x.round() == 3),
        LabMission('6 cm의 2배인 12 cm 늘이기', (x, s) => x.round() == 6),
        LabMission('가장 무거운 10 N 걸어 보기', (x, s) => x.round() == 10),
      ],
    ),
    const SortSpec(
      title: '힘의 종류 분류 놀이',
      guide: '생활 장면 카드를 골라 어떤 힘과 관련 있는지 바구니에 넣어 봐요!',
      bins: ['중력', '탄성력', '마찰력', '부력'],
      items: [
        SortItem('나무에서 사과가 떨어진다', 0, '지구가 사과를 당겨요.'),
        SortItem('체중계로 몸무게를 잰다', 0, '몸무게는 중력의 크기예요.'),
        SortItem('활시위를 놓으면 화살이 날아간다', 1, '휘어진 활이 원래대로 돌아가려 해요.'),
        SortItem('트램펄린에서 높이 튀어 오른다', 1, '늘어난 그물이 되돌아가려 해요.'),
        SortItem('자전거 브레이크를 잡으면 멈춘다', 2, '브레이크와 바퀴 사이 마찰이 운동을 방해해요.'),
        SortItem('빙판길에 모래를 뿌린다', 2, '접촉면을 거칠게 해 미끄러짐을 줄여요.'),
        SortItem('커다란 배가 물에 뜬다', 3, '물이 배를 위로 밀어 올려요.'),
        SortItem('헬륨 풍선이 떠오른다', 3, '공기도 풍선을 위로 밀어 올려요.'),
      ],
    ),
  ],
  mathStyle: g1u05MathStyle,
  deepTitle: '물리학 맛보기 · 뉴턴 운동 법칙',
  deep: const [
    DeepScreen(
      image: _flt,
      headline: '고등 **물리학**에서는 힘과 운동의 관계를 **뉴턴 운동 법칙**으로 정리해요.',
      cards: [
        ('관성 법칙', '힘이 작용하지 않으면 멈춘 물체는 계속 멈추고, 움직이는 물체는 같은 빠르기로 계속 움직여요.'),
        ('가속도 법칙', '같은 물체라면 힘이 클수록 더 빨리 빨라져요.'),
        ('작용 반작용 법칙', '벽을 밀면 벽도 나를 같은 크기로 반대 방향으로 밀어요.'),
      ],
      ask: '버스가 갑자기 출발하면 몸이 뒤로 쏠리는 까닭은?',
      choices: ['관성', '부력', '마찰력'],
      correct: 0,
      answerNote: '맞아요! 몸은 멈춰 있던 상태를 유지하려는 **관성** 때문에 뒤로 쏠려요.',
    ),
  ],
);
