// 과학 2 · (12) 식물과 에너지 (9과12-01~03) — 순수 데이터
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g2u12_math/g2u12_math.dart';

const _lea = StudyImage('assets/images/mid_science/v2/msci_g2u12_leaf.webp', '햇빛을 받는 잎, 물속 수초에서 나오는 기포, 잎 뒷면의 기공');
const _sto = StudyImage('assets/images/mid_science/v2/msci_g2u12_store.webp', '고구마 · 감자 · 사과 · 콩 등 식물이 양분을 저장한 기관');
const _hi = Color(0xFF229B64);

// Step 1: 전등과 수초 사이 거리에 따른 1분 동안의 기포 수
const _dist = [10, 20, 30, 40];
const _bub = [
  [40, 24, 15, 10],
  [36, 20, 12, 8],
];
List<List<String>> _bubRows(int s) => [
      ['전등과의 거리 (cm)', for (final d in _dist) '$d'],
      ['1분 동안 기포 수 (개)', for (final b in _bub[s]) '$b'],
    ];

// Step 2: 빛의 세기와 광합성량 (광포화)
GraphSpec _satGraph(int s, int l, {bool mark = false}) => GraphSpec(
      tMax: 10,
      vMax: 80,
      tStep: 1,
      vStep: 10,
      xTitle: '빛의 세기 (단계)',
      yTitle: '1분 동안 기포 수 (개)',
      shapes: [
        GLine([(0, 0), (l.toDouble(), (s * l).toDouble()), (10, (s * l).toDouble())], const Color(0xFF229B64)),
        GDots([for (var x = 0; x <= 10; x += 2) (x.toDouble(), (s * math.min(x, l)).toDouble())], const Color(0xFF146B44)),
        if (mark) GLine([(l.toDouble(), 0), (l.toDouble(), (s * l).toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: mark ? [GLabel(l.toDouble(), (s * l).toDouble(), '$l단계부터 ${s * l}개로 일정', color: const Color(0xFFD9262B), anchor: Alignment.bottomRight)] : const [],
      caption: '이산화 탄소와 온도는 충분하게 유지',
    );

// Step 3: 1시간 동안 광합성으로 만든 산소량과 호흡으로 쓴 산소량
BarSpec _o2Bars(int pp, int r, {Set<int> hi = const {}}) => BarSpec(
      [BarItem('광합성 (빛)', pp.toDouble()), BarItem('호흡 (항상)', r.toDouble())],
      yMax: 16,
      yStep: 2,
      yTitle: '1시간 동안 산소의 양 (mL)',
      hi: hi,
      caption: '어떤 식물이 1시간 동안 만들거나 쓰는 산소의 양',
    );

final g2u12 = UnitSpec(
  area: SciArea.life,
  badge: '중과 (12)',
  book: '과학 2',
  title: '식물과 에너지',
  standards: const ['9과12-01', '9과12-02', '9과12-03'],
  study: const [
    StudyScreen(image: _lea, tag: StudyTag.example, headline: '햇빛 아래 수초에서 기포가 뽀글뽀글!', steps: [
      '햇빛이 드는 어항의 수초 잎에서 작은 기포가 올라와요.',
      '어두운 곳에 두면 기포가 거의 나오지 않아요.',
      '이 기포는 무엇이고, 식물은 무엇을 만들고 있을까요?',
    ]),
    StudyScreen(image: _lea, tag: StudyTag.principle, headline: '**광합성**: 빛으로 양분 만들기', steps: [
      '**광합성**: 빛에너지로 물과 이산화 탄소를 이용해 포도당을 만들고 산소를 내보내요.',
      '잎의 세포 속 초록색 **엽록체**에서 일어나요.',
      '수초의 기포는 광합성으로 나온 **산소**예요.',
    ], terms: ['광합성', '엽록체']),
    StudyScreen(image: _lea, tag: StudyTag.principle, headline: '광합성에 영향을 주는 조건', steps: [
      '빛이 셀수록, 이산화 탄소가 많을수록 광합성량이 늘어요.',
      '하지만 어느 세기 이상이면 더 늘지 않아요 — **광포화**',
      '온도는 알맞을 때 가장 활발하고, 너무 높으면 오히려 줄어요.',
    ], terms: ['광포화']),
    StudyScreen(image: _lea, tag: StudyTag.term, headline: '**증산 작용**과 기공', steps: [
      '**증산 작용**: 잎의 **기공**을 통해 물이 수증기로 빠져나가는 현상',
      '증산 작용 덕분에 뿌리에서 흡수한 물이 잎까지 올라가요.',
      '기공은 공변세포가 열고 닫으며, 주로 낮에 열려요.',
    ], terms: ['증산 작용', '기공', '공변세포']),
    StudyScreen(image: _sto, tag: StudyTag.term, headline: '**호흡**과 양분의 이용 · 저장', steps: [
      '**호흡**: 포도당을 산소로 분해해 생명 활동 에너지를 얻는 과정 — 밤낮 항상 일어나요.',
      '낮에는 광합성량이 호흡량보다 많아 산소를 내보내요.',
      '포도당은 녹말로 바뀌었다가 설탕으로 바뀌어 이동해요.',
      '남은 양분은 고구마(뿌리) · 감자(줄기) · 콩(씨) 등에 저장돼요.',
    ], terms: ['호흡', '녹말', '저장 기관']),
  ],
  dialogue: const [
    DialogueTurn(image: _lea, ask: '수초에서 나오는 기포의 주성분은?', choices: ['산소', '이산화 탄소', '질소'], correct: 0,
        hints: {1: '이산화 탄소는 광합성에 쓰이는 재료예요.', 2: '광합성으로 만들어지는 기체를 떠올려요.'}, right: '맞아요! 광합성으로 생긴 **산소**예요.'),
    DialogueTurn(image: _lea, ask: '광합성이 일어나는 세포 속 구조는?', choices: ['엽록체', '핵', '세포벽'], correct: 0,
        hints: {1: '핵은 유전 물질이 있는 곳이에요.', 2: '세포벽은 세포를 지지해요.'}, right: '정답! 초록색 **엽록체**에서 일어나요.'),
    DialogueTurn(image: _lea, ask: '빛을 아주 세게 하면 광합성량은 계속 늘까요?', choices: ['계속 늘어요', '어느 순간부터 일정해요', '0이 돼요'], correct: 1,
        hints: {0: '그래프는 어느 지점에서 평평해져요.', 2: '빛이 세다고 멈추지는 않아요.'}, right: '맞아요! **광포화** 이후로는 더 늘지 않아요.'),
    DialogueTurn(image: _lea, ask: '증산 작용이 활발한 조건은?', choices: ['햇빛이 강하고 건조할 때', '어둡고 습할 때', '바람이 없고 추울 때'], correct: 0,
        hints: {1: '어두우면 기공이 닫혀요.', 2: '춥고 바람이 없으면 물이 잘 증발하지 않아요.'}, right: '정답! 빛이 강하고, 덥고, 건조하고, 바람이 불 때 활발해요.'),
    DialogueTurn(image: _sto, ask: '식물의 호흡은 언제 일어날까요?', choices: ['낮에만', '밤에만', '낮과 밤 모두'], correct: 2,
        hints: {0: '낮에만 일어나는 것은 광합성이에요.', 1: '살아 있는 세포는 항상 에너지가 필요해요.'}, right: '맞아요! 호흡은 **항상** 일어나요.'),
  ],
  steps: [
    StepSpec(
      title: '빛의 세기와 기포 수',
      kind: '표 자료 · 광합성 실험',
      icon: Icons.table_chart_rounded,
      hint: '전등이 가까울수록 빛이 세져요. 1분 동안의 값에 시간을 곱해요.',
      talks: [
        DataTalk(
          lead: '수초는 광합성으로 산소를 만들어 **기포**로 내보내요. 전등과의 거리를 바꾸면 수초가 받는 빛의 세기가 달라져요.',
          materials: [TableSpec(_bubRows(0))],
          ask: '전등이 수초에서 멀어질수록 기포 수는?',
          choices: const ['늘어요', '줄어요', '같아요'],
          correct: 1,
          hints: const {0: '40 → 24 → 15 → 10으로 변해요.', 2: '값이 거리마다 달라요.'},
          explain: '멀어질수록 빛이 약해져 광합성량, 즉 기포 수가 **줄어요**.',
        ),
        DataTalk(
          lead: '표의 기포 수는 **1분 동안** 센 값이에요. 시간이 늘면 기포 수도 같은 비율로 늘어나요.',
          materials: [TableSpec(_bubRows(0), hiRows: {1: _hi})],
          ask: '20 cm 거리에서 3분 동안 나오는 기포는?',
          choices: const ['24개', '48개', '72개'],
          correct: 2,
          hints: const {0: '24개는 1분 동안이에요.', 1: '3분이에요, 2분이 아니에요.'},
          explain: '24 × 3 = **72개**',
          keyPoint: '빛이 셀수록(가까울수록) 광합성이 활발해요',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('s', [0, 1]), ParamRange('i', [0, 1, 2, 3]), ParamRange('m', [3, 5]), ParamRange('q', [0, 1])],
        defaults: const {'s': 0, 'i': 1, 'm': 3, 'q': 0},
        valid: (p) => p['q'] == 0 || p['i'] != 0,
        build: (p) {
          final s = p['s']!, i = p['i']!, m = p['m']!, q = p['q']!;
          final b = _bub[s][i], b0 = _bub[s][0];
          final ans = q == 0 ? b * m : (b0 - b) * m;
          return PracticeInstance(
            stem: q == 0
                ? '표는 전등과 수초 사이의 거리에 따른 기포 수이다. 거리 **${_dist[i]} cm**에서 **$m분** 동안 나오는 기포는 몇 개인가?'
                : '표는 전등과 수초 사이의 거리에 따른 기포 수이다. **$m분** 동안 10 cm일 때는 ${_dist[i]} cm일 때보다 기포가 몇 개 더 나오는가?',
            questionMaterials: [TableSpec(_bubRows(s))],
            solutionMaterials: [TableSpec(_bubRows(s), hiRows: {1: _hi}, caption: '해설: 1분 동안 값 × 시간')],
            correct: ans,
            distractors: q == 0 ? [b, b * (m - 1), b0 * m] : [b0 - b, b0 * m, b * m],
            fillStep: m,
            unit: '개',
            solution: q == 0
                ? [SolStep('${_dist[i]} cm: 1분에 **$b개**'), SolStep('$b × $m = **$ans개**')]
                : [SolStep('1분 차이: $b0 − $b = ${b0 - b}개'), SolStep('${b0 - b} × $m = **$ans개**')],
            trap: '1분 동안의 값에서 멈추지 말고 시간($m분)을 곱해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '빛의 세기와 광포화',
      kind: '선그래프 · 광합성량',
      icon: Icons.show_chart_rounded,
      hint: '그래프가 평평해지기 시작하는 지점이 광포화예요.',
      talks: [
        DataTalk(
          lead: '빛이 세질수록 광합성량이 늘다가, 어느 세기부터는 더 세져도 늘지 않아요. 이 지점을 **광포화**라고 해요.',
          materials: [_satGraph(10, 6)],
          ask: '빛의 세기가 8단계일 때와 10단계일 때 기포 수는?',
          choices: const ['같아요', '10단계가 더 많아요', '8단계가 더 많아요'],
          correct: 0,
          hints: const {1: '6단계 이후 그래프가 평평해요.', 2: '그래프가 내려가지 않아요.'},
          explain: '6단계부터 그래프가 평평 — 빛을 더 세게 해도 광합성량이 **같아요**.',
        ),
        DataTalk(
          lead: '광포화 이후에는 빛이 아닌 **다른 조건**이 광합성을 제한해요. 광합성의 재료와 온도를 떠올려 봐요.',
          materials: [_satGraph(10, 6, mark: true)],
          ask: '이때 광합성량을 더 늘리려면 무엇을 바꿔야 할까요?',
          choices: const ['빛을 더 세게', '이산화 탄소를 더 많이', '전등을 끄기'],
          correct: 1,
          hints: const {0: '빛은 이미 충분해요(광포화).', 2: '빛이 없으면 광합성을 못 해요.'},
          explain: '빛이 충분하면 다른 조건(**이산화 탄소**, 온도)이 광합성량을 결정해요.',
          keyPoint: '광포화 = 빛을 세게 해도 더 늘지 않는 상태',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('s', [5, 10]), ParamRange('l', [4, 6, 8]), ParamRange('q', [0, 1])],
        defaults: const {'s': 10, 'l': 6, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final s = p['s']!, l = p['l']!, q = p['q']!;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 빛의 세기에 따른 수초의 기포 수이다. 빛을 더 세게 해도 기포 수가 늘지 않기 시작하는 빛의 세기는 몇 단계인가?'
                : '그래프는 빛의 세기에 따른 수초의 기포 수이다. 이 수초가 1분 동안 낼 수 있는 기포는 최대 몇 개인가?',
            questionMaterials: [_satGraph(s, l)],
            solutionMaterials: [_satGraph(s, l, mark: true)],
            correct: q == 0 ? l : s * l,
            distractors: q == 0 ? [10, l + 2, l - 2] : [s * 10, s * (l - 2), s * l + s],
            fillStep: q == 0 ? 1 : s,
            unit: q == 0 ? '단계' : '개',
            solution: [
              SolStep('그래프는 **$l단계**까지 오르다가 평평해져요 → 광포화'),
              if (q == 1) SolStep('평평한 구간의 값 = **${s * l}개** — 빛을 더 세게 해도 그대로')
              else SolStep('$l단계 이후에는 기포 수가 ${s * l}개로 일정'),
            ],
            trap: q == 0 ? '가장 센 빛(10단계)이 답이 아니에요 — 평평해지기 **시작**하는 곳을 찾아요.' : '그래프가 계속 오른다고 가정해 ${s * 10}개로 늘리지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '광합성과 호흡의 산소 수지',
      kind: '막대그래프 · 광합성과 호흡',
      icon: Icons.bar_chart_rounded,
      hint: '빛이 있을 때는 광합성과 호흡이 함께, 어두울 때는 호흡만 일어나요.',
      talks: [
        DataTalk(
          lead: '빛이 있으면 식물은 광합성으로 산소를 만들면서 **호흡에도 산소를 써요**. 막대는 두 양을 나타내요.',
          materials: [_o2Bars(12, 2)],
          ask: '빛이 있을 때 1시간 동안 식물 밖으로 나오는 산소는?',
          choices: const ['2 mL', '10 mL', '14 mL'],
          correct: 1,
          hints: const {0: '2 mL는 호흡에 쓴 양이에요.', 2: '호흡으로 쓴 양은 빼야 해요.'},
          explain: '만든 12 mL 중 2 mL는 호흡에 쓰고 12 − 2 = **10 mL**가 밖으로 나와요.',
          keyPoint: '밖으로 나오는 산소 = 광합성량 − 호흡량',
        ),
        DataTalk(
          lead: '빛이 없으면 광합성은 멈추고 **호흡만** 계속 일어나요. 이때 산소가 어떻게 이동할지 생각해 봐요.',
          materials: [_o2Bars(12, 2, hi: {1})],
          ask: '밤에 이 식물은 산소를?',
          choices: const ['내보내요', '흡수해요', '아무 변화 없어요'],
          correct: 1,
          hints: const {0: '밤에는 광합성이 멈춰요.', 2: '호흡은 밤에도 계속돼요.'},
          explain: '밤에는 호흡만 → 1시간에 2 mL씩 산소를 **흡수**해요.',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 심화형 · 그래프 해석',
        params: const [ParamRange('pp', [12, 15]), ParamRange('r', [2, 3]), ParamRange('h', [10, 12]), ParamRange('q', [0, 1, 2])],
        defaults: const {'pp': 12, 'r': 2, 'h': 12, 'q': 0},
        valid: (p) => !(p['q'] == 1 && p['pp'] == 15),
        build: (p) {
          final pp = p['pp']!, r = p['r']!, h = p['h']!, q = p['q']!, n = 24 - h;
          final ans = switch (q) { 0 => (pp - r) * h, 1 => r * n, _ => pp * h - 24 * r };
          return PracticeInstance(
            stem: switch (q) {
              0 => '그래프는 어떤 식물이 1시간 동안 만들거나 쓰는 산소량이다. 빛을 **$h시간** 비출 때 식물 밖으로 나오는 산소는 몇 mL인가?',
              1 => '그래프는 어떤 식물이 1시간 동안 만들거나 쓰는 산소량이다. 하루 중 빛이 **$h시간** 비칠 때, 어두운 시간 동안 흡수하는 산소는 몇 mL인가?',
              _ => '그래프는 어떤 식물이 1시간 동안 만들거나 쓰는 산소량이다. 하루 중 빛이 **$h시간** 비칠 때, 하루 동안 식물 밖으로 나오는 산소는 모두 몇 mL인가?',
            },
            questionMaterials: [_o2Bars(pp, r)],
            solutionMaterials: [_o2Bars(pp, r, hi: q == 1 ? {1} : {0, 1})],
            correct: ans,
            distractors: switch (q) {
              0 => [pp * h, (pp + r) * h, (pp - r) * n],
              1 => [r * h, r * 24, pp * n],
              _ => [(pp - r) * h, pp * h, pp * h - r * h - r],
            },
            fillStep: 6,
            unit: 'mL',
            solution: switch (q) {
              0 => [SolStep('빛이 있을 때 1시간: $pp − $r = ${pp - r} mL'), SolStep('${pp - r} × $h = **$ans mL**')],
              1 => [SolStep('어두운 시간 = 24 − $h = $n시간, 호흡만 일어남'), SolStep('$r × $n = **$ans mL**')],
              _ => [SolStep('광합성으로 만든 산소: $pp × $h = ${pp * h} mL'), SolStep('호흡은 24시간 내내: $r × 24 = ${24 * r} mL'), SolStep('${pp * h} − ${24 * r} = **$ans mL**')],
            },
            trap: q == 2 ? '호흡은 빛이 있을 때만이 아니라 **24시간** 일어나요.' : '광합성과 호흡이 함께 일어나는지, 호흡만 일어나는지 시간대를 구분해요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '빛의 세기 실험실',
      guide: '빛의 세기를 바꿔 봐요. 광합성량이 호흡량(20)보다 많아지는 순간과 더 늘지 않는 순간을 찾아요!',
      varLabel: '빛의 세기',
      unit: '단계',
      min: 0,
      max: 10,
      step: 1,
      zones: const [
        LabZone('CO₂ 방출', 0, 2, Color(0xFFB9B4C9), '광합성량 < 호흡량 — 식물이 이산화 탄소를 내보내요.'),
        LabZone('보상점', 2, 3, Color(0xFFE6E2A8), '광합성량 = 호흡량 — 겉으로 기체 출입이 없어 보여요.'),
        LabZone('O₂ 방출', 3, 6, Color(0xFFA8DDB9), '광합성량 > 호흡량 — 산소를 내보내며 양분이 쌓여요.'),
        LabZone('광포화', 6, 10.01, Color(0xFF6CC48D), '빛을 더 세게 해도 광합성량이 더 늘지 않아요.'),
      ],
      readouts: [LabReadout('광합성량', '', (x) => math.min(10 * x, 60), 60), LabReadout('호흡량', '', (x) => 20, 60)],
      missions: [
        LabMission('보상점 찾기', (x, s) => x.round() == 2),
        LabMission('광포화가 시작되는 세기 찾기', (x, s) => x.round() == 6),
        LabMission('네 구간 모두 확인하기', (x, s) => s.length >= 4),
      ],
    ),
    const SortSpec(
      title: '광합성 · 호흡 분류 놀이',
      guide: '특징 카드를 골라 광합성, 호흡, 둘 다 중 어디에 해당하는지 나눠 봐요!',
      bins: ['광합성', '호흡', '둘 다'],
      items: [
        SortItem('빛 필요', 0, '광합성은 빛에너지가 있어야 일어나요.'),
        SortItem('엽록체', 0, '광합성이 일어나는 장소예요.'),
        SortItem('산소 생성', 0, '광합성 결과 산소가 나와요.'),
        SortItem('양분 생성', 0, '포도당을 만들어요.'),
        SortItem('밤에도', 1, '호흡은 빛이 없어도 항상 일어나요.'),
        SortItem('에너지 방출', 1, '양분을 분해해 에너지를 얻어요.'),
        SortItem('CO₂ 방출', 1, '호흡 결과 이산화 탄소가 나와요.'),
        SortItem('기체 교환', 2, '둘 다 기공으로 기체가 드나들어요.'),
        SortItem('살아 있는 세포', 2, '둘 다 식물의 살아 있는 세포에서 일어나요.'),
      ],
    ),
  ],
  deepTitle: '생명과학 맛보기 · 세포 호흡과 ATP',
  deep: const [
    DeepScreen(
      image: _sto,
      headline: '고등 **생명과학**에서는 세포가 양분에서 에너지를 꺼내 쓰는 방법을 배워요.',
      cards: [
        ('미토콘드리아', '세포 호흡이 주로 일어나는 세포 속 발전소 — 포도당을 분해해요.'),
        ('ATP', '세포 호흡으로 얻은 에너지를 저장하는 에너지 화폐 — 근육 운동, 물질 합성에 쓰여요.'),
      ],
      ask: '세포 호흡으로 얻은 에너지를 저장하는 물질은?',
      choices: ['ATP', '녹말', '엽록소'],
      correct: 0,
      answerNote: '맞아요! **ATP**가 분해될 때 나오는 에너지로 생명 활동을 해요.',
    ),
  ],
  mathStyle: g2u12MathStyle,
);
