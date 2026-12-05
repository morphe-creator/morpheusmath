// 과학 3 · (16) 화학 반응의 규칙성 (9과16-01~06) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g3u16_math/g3u16_math.dart';

const _rea = StudyImage('assets/images/mid_science/v2/msci_g3u16_reaction.webp', '풍선 씌운 플라스크, 타는 강철솜, 앙금이 생기는 비커, 녹슨 못, 윗접시저울');
const _hea = StudyImage('assets/images/mid_science/v2/msci_g3u16_heat.webp', '따뜻한 손난로, 차가운 냉찜질 팩, 모닥불');
const _hi = Color(0xFF7B4FD1);

// Step 1: 구리 + 산소 → 산화 구리 (구리 : 산소 = 4 : 1)
List<List<String>> _cuRows(int x, int q, {bool answer = false}) {
  String cell(bool asked, String v) => answer ? v : (asked ? '?' : v);
  return [
    ['구리 (g)', '4', '8', '12', cell(q == 2, '$x')],
    ['산화 구리 (g)', '5', '10', '15', q == 1 && !answer ? '–' : cell(q == 0, '${x * 5 ~/ 4}')],
    ['결합한 산소 (g)', '1', '2', '3', q != 1 && !answer ? '–' : cell(q == 1, '${x ~/ 4}')],
  ];
}

// Step 2: 마그네슘 + 산소 → 산화 마그네슘 (마그네슘 : 산소 = 3 : 2)
GraphSpec _mgGraph({int? at}) => GraphSpec(
      tMax: 12,
      vMax: 20,
      tStep: 3,
      vStep: 2,
      xTitle: '마그네슘의 질량 (g)',
      yTitle: '질량 (g)',
      shapes: [
        const GLine([(0, 0), (12, 20)], Color(0xFF7B4FD1)),
        const GLine([(0, 0), (12, 8)], Color(0xFFD9822B)),
        const GDots([(3, 5), (6, 10), (9, 15), (12, 20)], Color(0xFF4E2E94)),
        const GDots([(3, 2), (6, 4), (9, 6), (12, 8)], Color(0xFFA85E14)),
        if (at != null) GLine([(at.toDouble(), 0), (at.toDouble(), at * 5 / 3)], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: at == null
          ? const []
          : [
              GLabel(at.toDouble(), at * 5 / 3, '산화 마그네슘 ${at * 5 ~/ 3} g', color: const Color(0xFF7B4FD1), anchor: Alignment.bottomRight),
              GLabel(at.toDouble(), at * 2 / 3, '산소 ${at * 2 ~/ 3} g', color: const Color(0xFFD9822B), anchor: Alignment.topLeft),
            ],
      caption: '보라색 선: 생성된 산화 마그네슘 · 주황색 선: 결합한 산소',
    );

// Step 3: 수소 + 산소 → 수증기 (부피비 2 : 1 : 2, 같은 온도 · 압력)
BarSpec _gasBars({Set<int> hi = const {}}) => BarSpec(
      const [BarItem('수소', 20), BarItem('산소', 10), BarItem('수증기', 20)],
      yMax: 24,
      yStep: 4,
      yTitle: '반응한 · 생성된 기체 부피 (mL)',
      hi: hi,
      caption: '수소와 산소가 남김없이 반응한 실험 (같은 온도 · 압력)',
    );

final g3u16 = UnitSpec(
  area: SciArea.chemistry,
  badge: '중과 (16)',
  book: '과학 3',
  title: '화학 반응의 규칙성',
  standards: const ['9과16-01', '9과16-02', '9과16-03', '9과16-04', '9과16-05', '9과16-06'],
  study: const [
    StudyScreen(image: _rea, tag: StudyTag.example, headline: '양초가 타면 질량이 사라질까요?', steps: [
      '양초는 타면서 점점 작아지는데, 강철솜은 타고 나면 오히려 무거워져요.',
      '반응 전후에 물질은 어디로 가고, 어디서 온 걸까요?',
      '화학 반응에는 언제나 지켜지는 규칙이 숨어 있어요.',
    ]),
    StudyScreen(image: _rea, tag: StudyTag.term, headline: '**물리 변화**와 **화학 변화**', steps: [
      '**물리 변화**: 모양이나 상태만 바뀌고 물질의 성질은 그대로예요 (얼음이 녹음).',
      '**화학 변화**: 원자의 배열이 바뀌어 성질이 다른 새로운 물질이 생겨요 (철이 녹슮).',
      '**화학 반응식** 2H₂ + O₂ → 2H₂O에서 계수의 비 2 : 1 : 2는 분자 수의 비예요.',
    ], terms: ['물리 변화', '화학 변화', '화학 반응식']),
    StudyScreen(image: _rea, tag: StudyTag.principle, headline: '**질량 보존 법칙**', steps: [
      '화학 반응 전후에 원자의 종류와 수는 변하지 않고 배열만 바뀌어요.',
      '그래서 반응 전 물질의 총질량 = 반응 후 물질의 총질량이에요.',
      '열린 용기에서 기체가 빠져나가면 줄어든 것처럼 보일 뿐, 닫힌 용기에서는 그대로예요.',
    ], terms: ['질량 보존 법칙']),
    StudyScreen(image: _rea, tag: StudyTag.principle, headline: '**일정 성분비 법칙**과 **기체 반응 법칙**', steps: [
      '화합물을 이루는 원소의 질량비는 항상 일정해요 — 구리 : 산소 = 4 : 1, 마그네슘 : 산소 = 3 : 2',
      '기체끼리 반응하면 부피 사이에 간단한 정수비가 성립해요 — 수소 : 산소 : 수증기 = 2 : 1 : 2',
      '비율보다 많이 넣은 물질은 반응하지 못하고 그대로 남아요.',
    ], terms: ['일정 성분비 법칙', '기체 반응 법칙']),
    StudyScreen(image: _hea, tag: StudyTag.term, headline: '화학 반응과 **열에너지**', steps: [
      '**발열 반응**: 에너지를 방출해 주위가 따뜻해져요 — 연소, 손난로(철가루의 산화)',
      '**흡열 반응**: 에너지를 흡수해 주위가 차가워져요 — 냉찜질 팩, 베이킹파우더 가열',
      '이 성질을 이용해 손난로 · 냉각 팩 같은 생활 도구를 만들어요.',
    ], terms: ['발열 반응', '흡열 반응']),
  ],
  dialogue: const [
    DialogueTurn(image: _rea, ask: '종이를 태우는 것은 어떤 변화일까요?', choices: ['물리 변화', '화학 변화'], correct: 1,
        hints: {0: '타고 남은 재는 종이와 성질이 전혀 달라요.'}, right: '맞아요! 새로운 물질(재, 이산화 탄소, 수증기)이 생기는 **화학 변화**예요.'),
    DialogueTurn(image: _rea, ask: '2H₂ + O₂ → 2H₂O에서 수소 분자 4개가 모두 반응하면 물 분자는?', choices: ['2개', '4개', '8개'], correct: 1,
        hints: {0: '계수 비가 수소 : 물 = 2 : 2예요.', 2: '분자 수를 두 배로 늘리지 않아요.'}, right: '정답! 수소 : 물 = 2 : 2 = 1 : 1 → **4개**'),
    DialogueTurn(image: _rea, ask: '닫힌 용기에서 앙금이 생기는 반응이 끝나면 전체 질량은?', choices: ['줄어요', '그대로예요', '늘어나요'], correct: 1,
        hints: {0: '닫힌 용기라 빠져나간 물질이 없어요.', 2: '들어온 물질도 없어요.'}, right: '맞아요! 원자의 종류와 수가 그대로라 **질량이 보존**돼요.'),
    DialogueTurn(image: _rea, ask: '구리 8 g이 모두 산소와 반응할 때 결합하는 산소는?', choices: ['1 g', '2 g', '4 g'], correct: 1,
        hints: {0: '1 g은 구리 4 g일 때예요.', 2: '구리 : 산소 = 4 : 1이에요.'}, right: '정답! 4 : 1 = 8 : **2** → 산화 구리 10 g이 생겨요.'),
    DialogueTurn(image: _hea, ask: '손난로가 따뜻해지는 반응은?', choices: ['발열 반응', '흡열 반응'], correct: 0,
        hints: {1: '흡열 반응은 주위가 차가워져요.'}, right: '맞아요! 철가루가 산소와 반응하며 열을 내는 **발열 반응**이에요.'),
  ],
  steps: [
    StepSpec(
      title: '구리의 산화와 일정 성분비',
      kind: '표 자료 · 일정 성분비 법칙',
      icon: Icons.table_chart_rounded,
      hint: '구리 : 산소 = 4 : 1 — 산화 구리는 구리 질량의 4분의 5배예요.',
      talks: [
        DataTalk(
          lead: '표의 구리와 산화 구리의 질량을 견줘 보면, 구리 4 g마다 산화 구리가 5 g씩 생겨요. 늘어난 1 g은 공기 중에서 결합한 **산소**의 질량이에요.',
          materials: [TableSpec(_cuRows(20, 0, answer: true))],
          ask: '구리와 결합한 산소의 질량비는?',
          choices: const ['구리 : 산소 = 4 : 1', '구리 : 산소 = 1 : 4', '구리 : 산소 = 5 : 1'],
          correct: 0,
          hints: const {1: '구리가 산소보다 훨씬 무거워요.', 2: '5는 산화 구리의 질량이에요.'},
          explain: '4 : 1, 8 : 2, 12 : 3 — 양을 늘려도 비는 **4 : 1**로 일정해요.',
          keyPoint: '화합물 속 원소의 질량비는 일정 (일정 성분비 법칙)',
        ),
        DataTalk(
          lead: '같은 화합물이면 성분 원소의 질량비가 항상 같아요. 그래서 구리의 질량만 알면 산화 구리의 질량을 비례식으로 구할 수 있어요.',
          materials: [TableSpec(_cuRows(20, 0), hiRows: {1: _hi})],
          ask: '구리 20 g을 모두 산화시키면 산화 구리는 몇 g일까요?',
          choices: const ['20 g', '25 g', '100 g'],
          correct: 1,
          hints: const {0: '산소가 결합한 만큼 무거워져요.', 2: '4 : 5 = 20 : ?를 다시 계산해요.'},
          explain: '구리 4 g → 5 g이므로 20 g → 20 × 5 ÷ 4 = **25 g**',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('x', [20, 24, 28, 32, 40]), ParamRange('q', [0, 1, 2])],
        defaults: const {'x': 24, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final x = p['x']!, q = p['q']!, ox = x * 5 ~/ 4, o = x ~/ 4;
          return PracticeInstance(
            stem: switch (q) {
              0 => '표는 구리를 가열할 때 생성되는 산화 구리의 질량이다. 구리 **$x g**을 모두 반응시키면 산화 구리는 몇 g 생기는가?',
              1 => '표는 구리를 가열할 때 결합하는 산소의 질량이다. 구리 **$x g**과 결합하는 산소는 몇 g인가?',
              _ => '표는 구리를 가열할 때 생성되는 산화 구리의 질량이다. 산화 구리 **$ox g**을 얻으려면 구리는 몇 g 필요한가?',
            },
            questionMaterials: [TableSpec(_cuRows(x, q))],
            solutionMaterials: [TableSpec(_cuRows(x, q, answer: true), hiRows: {q == 1 ? 2 : (q == 0 ? 1 : 0): _hi}, caption: '해설: 구리 : 산소 : 산화 구리 = 4 : 1 : 5')],
            correct: switch (q) { 0 => ox, 1 => o, _ => x },
            distractors: switch (q) { 0 => [x + 1, x * 4, x + 4], 1 => [x ~/ 5, ox, o + 1], _ => [ox * 5 ~/ 4, ox - 1, ox - 4] },
            fillStep: q == 1 ? 1 : 5,
            unit: 'g',
            solution: [
              const SolStep('구리 : 산소 : 산화 구리 = **4 : 1 : 5** (질량비 일정)'),
              SolStep(switch (q) {
                0 => '$x × 5 ÷ 4 = **$ox g**',
                1 => '$x ÷ 4 = **$o g**',
                _ => '$ox × 4 ÷ 5 = **$x g**',
              }),
            ],
            trap: q == 1 ? '산화 구리의 질량과 결합한 산소의 질량을 구별해요.' : '질량비를 거꾸로(1 : 4) 쓰지 않기 — 구리가 산소보다 4배 무거워요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '마그네슘의 연소 그래프',
      kind: '선그래프 · 질량 보존과 성분비',
      icon: Icons.show_chart_rounded,
      hint: '마그네슘 3 g → 산화 마그네슘 5 g, 결합한 산소 2 g (3 : 2 : 5)',
      talks: [
        DataTalk(
          lead: '두 선이 모두 원점을 지나는 직선이에요. 마그네슘을 2배로 늘리면 결합하는 산소도, 생기는 산화 마그네슘도 2배 — 질량이 **비례**한다는 뜻이에요.',
          materials: [_mgGraph()],
          ask: '마그네슘 3 g이 연소할 때 결합한 산소는?',
          choices: const ['2 g', '3 g', '5 g'],
          correct: 0,
          hints: const {1: '3 g은 마그네슘의 질량이에요.', 2: '5 g은 생성된 산화 마그네슘이에요.'},
          explain: '주황색 선에서 3 g일 때 **2 g** — 5 g − 3 g = 2 g으로 질량 보존과도 맞아요.',
        ),
        DataTalk(
          lead: '질량 보존 법칙에 따라 (마그네슘) + (결합한 산소) = (산화 마그네슘)이에요. 두 선의 값을 더하면 확인할 수 있어요.',
          materials: [_mgGraph(at: 6)],
          ask: '마그네슘 6 g이 모두 연소하면 산화 마그네슘은?',
          choices: const ['4 g', '6 g', '10 g'],
          correct: 2,
          hints: const {0: '4 g은 결합한 산소예요.', 1: '산소가 결합해 더 무거워져요.'},
          explain: '6 g + 4 g = **10 g**, 그래프의 보라색 선 값과 같아요.',
          keyPoint: '마그네슘 : 산소 : 산화 마그네슘 = 3 : 2 : 5',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('m', [15, 18, 21, 24, 30]), ParamRange('q', [0, 1, 2])],
        defaults: const {'m': 15, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final m = p['m']!, q = p['q']!, ox = m * 5 ~/ 3, o = m * 2 ~/ 3;
          return PracticeInstance(
            stem: switch (q) {
              0 => '그래프는 마그네슘을 연소시킬 때의 질량 관계이다. 마그네슘 **$m g**이 모두 연소하면 산화 마그네슘은 몇 g 생기는가?',
              1 => '그래프는 마그네슘을 연소시킬 때의 질량 관계이다. 마그네슘 **$m g**과 결합하는 산소는 몇 g인가?',
              _ => '그래프는 마그네슘을 연소시킬 때의 질량 관계이다. 산화 마그네슘 **$ox g**을 얻으려면 마그네슘은 몇 g 필요한가?',
            },
            questionMaterials: [_mgGraph()],
            solutionMaterials: [_mgGraph(at: 3)],
            correct: switch (q) { 0 => ox, 1 => o, _ => m },
            distractors: switch (q) { 0 => [m + 2, m + 5, ox + o], 1 => [m ~/ 3, ox, o + 2], _ => [ox - o, o, ox * 3 ~/ 5 + 3] },
            fillStep: q == 1 ? 2 : 5,
            unit: 'g',
            solution: [
              const SolStep('그래프: 마그네슘 3 g → 산소 2 g → 산화 마그네슘 5 g'),
              SolStep(switch (q) {
                0 => '$m g은 3 g의 ${m ~/ 3}배 → 5 × ${m ~/ 3} = **$ox g**',
                1 => '$m g은 3 g의 ${m ~/ 3}배 → 2 × ${m ~/ 3} = **$o g**',
                _ => '$ox g은 5 g의 ${m ~/ 3}배 → 3 × ${m ~/ 3} = **$m g**',
              }),
            ],
            trap: '그래프 밖의 값은 3 : 2 : 5 비로 늘려서 구해요. 두 선의 색을 바꿔 읽지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '기체 반응의 부피비',
      kind: '막대그래프 · 기체 반응 법칙',
      icon: Icons.bar_chart_rounded,
      hint: '수소 : 산소 : 수증기 = 2 : 1 : 2 — 비율보다 많은 기체는 남아요.',
      talks: [
        DataTalk(
          lead: '같은 온도와 압력에서 기체끼리 반응하면 부피 사이에 간단한 정수비가 생겨요. 막대에서 수소 20 mL, 산소 10 mL가 반응해 수증기 20 mL가 생겼어요.',
          materials: [_gasBars()],
          ask: '반응한 수소 : 산소 : 수증기의 부피비는?',
          choices: const ['1 : 1 : 1', '1 : 2 : 1', '2 : 1 : 2'],
          correct: 2,
          hints: const {0: '수소 막대가 산소 막대의 2배예요.', 1: '수소와 산소를 바꿔 읽었어요.'},
          explain: '20 : 10 : 20 = **2 : 1 : 2** — 화학 반응식 2H₂ + O₂ → 2H₂O의 계수 비와 같아요.',
        ),
        DataTalk(
          lead: '수소 2부피와 산소 1부피가 짝을 이뤄 반응해요. 짝이 맞지 않고 넘치는 기체는 반응하지 못하고 **그대로 남아요**.',
          materials: [_gasBars(hi: {0, 1})],
          ask: '수소 40 mL와 산소 30 mL를 반응시키면 남는 기체는?',
          choices: const ['수소 10 mL', '산소 10 mL', '산소 20 mL'],
          correct: 1,
          hints: const {0: '수소 40 mL는 산소 20 mL와 모두 반응해요.', 2: '산소는 20 mL가 반응했어요.'},
          explain: '수소 40 mL는 산소 20 mL와 반응 → 산소 30 − 20 = **10 mL** 남음',
          keyPoint: '기체 반응의 부피비는 일정 (기체 반응 법칙)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 심화형 · 그래프 해석',
        params: const [ParamRange('a', [20, 40, 60]), ParamRange('b', [10, 20, 30, 40]), ParamRange('q', [0, 1])],
        defaults: const {'a': 40, 'b': 30, 'q': 0},
        valid: (p) => p['q'] == 1 || p['a'] != 2 * p['b']!,
        build: (p) {
          final a = p['a']!, b = p['b']!, q = p['q']!;
          final water = a < 2 * b ? a : 2 * b;
          final hLeft = a > 2 * b;
          final left = hLeft ? a - 2 * b : b - a ~/ 2;
          return PracticeInstance(
            stem: q == 0
                ? '막대그래프는 수소와 산소가 반응한 실험 결과이다. 같은 조건에서 수소 **$a mL**와 산소 **$b mL**를 반응시키면 반응 후 남는 기체는 몇 mL인가?'
                : '막대그래프는 수소와 산소가 반응한 실험 결과이다. 같은 조건에서 수소 **$a mL**와 산소 **$b mL**를 반응시키면 생성되는 수증기는 몇 mL인가?',
            questionMaterials: [_gasBars()],
            solutionMaterials: [_gasBars(hi: {0, 1, 2})],
            correct: q == 0 ? left : water,
            distractors: q == 0 ? [(a - b).abs(), b, a] : [a + b, a ~/ 2, a + b - water ~/ 2],
            fillStep: 10,
            unit: 'mL',
            solution: [
              const SolStep('부피비 수소 : 산소 : 수증기 = 2 : 1 : 2'),
              SolStep(hLeft ? '산소 $b mL가 모두 반응 → 수소 ${2 * b} mL만 반응' : '수소 $a mL가 모두 반응 → 산소 ${a ~/ 2} mL만 반응'),
              SolStep(q == 0 ? '남는 기체: ${hLeft ? '수소' : '산소'} **$left mL**' : '생성된 수증기 = 반응한 수소와 같은 **$water mL**'),
            ],
            trap: '넣어 준 양을 그대로 쓰지 말고, 2 : 1로 짝이 맞는 만큼만 반응시켜요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '기체 반응 실험실',
      guide: '수소 40 mL가 든 장치에 넣는 산소의 부피를 바꿔 봐요. 언제 두 기체가 남김없이 반응할까요?',
      varLabel: '넣은 산소 부피',
      unit: 'mL',
      min: 0,
      max: 40,
      step: 5,
      zones: const [
        LabZone('수소 남음', 0, 20, Color(0xFFD9CCF2), '산소가 부족해요. 산소 1부피에 수소 2부피만 반응하고 수소가 남아요.'),
        LabZone('딱 맞음', 20, 25, Color(0xFFB59BE8), '수소 40 : 산소 20 = 2 : 1 — 남는 기체 없이 수증기 40 mL가 생겨요.'),
        LabZone('산소 남음', 25, 40.01, Color(0xFF8E6BD9), '수소가 모두 반응해 수증기는 더 늘지 않고, 넘친 산소가 남아요.'),
      ],
      readouts: [
        LabReadout('생긴 수증기', 'mL', (x) => x < 20 ? 2 * x : 40, 40),
        LabReadout('남은 기체', 'mL', (x) => x < 20 ? 40 - 2 * x : x - 20, 40),
      ],
      missions: [
        LabMission('남는 기체가 없게 만들기', (x, s) => x.round() == 20),
        LabMission('세 구간 모두 확인하기', (x, s) => s.length >= 3),
      ],
    ),
    const SortSpec(
      title: '물리 변화 · 화학 변화 분류 놀이',
      guide: '생활 속 변화 카드를 골라 물리 변화와 화학 변화로 나눠 봐요!',
      bins: ['물리 변화', '화학 변화'],
      items: [
        SortItem('얼음 녹음', 0, '상태만 바뀌고 물 그대로예요.'),
        SortItem('종이 접기', 0, '모양만 바뀌었어요.'),
        SortItem('설탕 녹임', 0, '설탕 입자가 물에 퍼졌을 뿐이에요.'),
        SortItem('유리 깨짐', 0, '조각나도 유리의 성질은 같아요.'),
        SortItem('철 녹슮', 1, '철이 산소와 반응해 새 물질이 생겨요.'),
        SortItem('종이 연소', 1, '재와 기체라는 새 물질이 생겨요.'),
        SortItem('우유 상함', 1, '미생물이 새 물질을 만들어요.'),
        SortItem('달걀 익힘', 1, '단백질의 성질이 바뀌어 되돌릴 수 없어요.'),
      ],
    ),
  ],
  deepTitle: '화학 맛보기 · 몰과 반응의 양적 관계',
  deep: const [
    DeepScreen(
      image: _hea,
      headline: '고등 **화학**에서는 입자 수를 묶어 세는 **몰**로 반응의 양을 정확히 계산해요.',
      cards: [
        ('몰과 양적 관계', '화학 반응식의 계수로 반응물과 생성물의 몰 수 · 질량 · 기체 부피를 계산해요.'),
        ('반응열', '반응에서 출입하는 열의 양을 수치로 나타내 발열 · 흡열 반응을 비교해요.'),
      ],
      ask: '화학 반응식에서 계수의 비가 나타내는 것은?',
      choices: ['입자 수의 비', '질량의 비', '색깔의 비'],
      correct: 0,
      answerNote: '맞아요! 계수 비 = 입자(분자) 수의 비, 기체라면 같은 조건에서 부피비이기도 해요.',
    ),
  ],
  mathStyle: g3u16MathStyle,
);
