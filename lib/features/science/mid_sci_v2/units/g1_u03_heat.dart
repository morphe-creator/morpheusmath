// 과학 1 · (3) 열 (9과03-01~03) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g1u03_math/g1u03_math.dart';

const _heat = StudyImage('assets/images/mid_science/v2/msci_g1u3_heat.webp', '뜨거운 코코아와 얼음물, 가스레인지 위 냄비');
const _beach = StudyImage('assets/images/mid_science/v2/msci_g1u3_beach.webp', '한낮의 해변과 바닷가 철로');
const _hi = Color(0xFF2F6FDE);

// Step 1: 뜨거운 물과 차가운 물 섞기
List<List<String>> _mixRows(int m1, int t1, int m2, int t2, {int? eq}) => [
      ['', '질량 (g)', '처음 온도 (°C)', '열평형 온도 (°C)'],
      ['뜨거운 물', '$m1', '$t1', eq == null ? '?' : '$eq'],
      ['차가운 물', '$m2', '$t2', eq == null ? '?' : '$eq'],
    ];

// Step 2: 물과 식용유 가열 (같은 질량 · 같은 불꽃)
const _water = Color(0xFF0E96A3), _oil = Color(0xFFD9822B);
GraphSpec _heatGraph(int a, int r, {int? at}) {
  final oilEnd = ((80 / (r * a)).floor()).clamp(1, 10);
  return GraphSpec(
    tMax: 10,
    vMax: 100,
    tStep: 2,
    vStep: 10,
    xTitle: '가열 시간 (분)',
    yTitle: '온도 (°C)',
    shapes: [
      GLine([(0, 20), (8, (20 + 8 * a).toDouble())], _water),
      GLine([(0, 20), (oilEnd.toDouble(), (20 + oilEnd * r * a).toDouble())], _oil),
      if (at != null) GLine([(at.toDouble(), (20 + at * a).toDouble()), (at.toDouble(), (20 + at * r * a).toDouble())], const Color(0xFFD9262B), w: 2.2, dashed: true),
    ],
    labels: at == null
        ? const []
        : [
            GLabel(at.toDouble(), (20 + at * a).toDouble(), '${20 + at * a} °C', color: _water, anchor: Alignment.topLeft),
            GLabel(at.toDouble(), (20 + at * r * a).toDouble(), '${20 + at * r * a} °C', color: _oil, anchor: Alignment.bottomRight),
          ],
    caption: '청록 선 = 물, 주황 선 = 식용유 (같은 질량, 같은 불꽃)',
  );
}

// Step 3: 1 kg을 10 °C 높이는 데 필요한 열량
const _subs = ['물', '식용유', '모래', '철'];
const _need = [10, 5, 2, 1];
BarSpec _needBars({Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem(_subs[i], _need[i].toDouble())],
      yMax: 12,
      yStep: 2,
      yTitle: '필요한 열량 (kcal)',
      hi: hi,
      caption: '각 물질 1 kg의 온도를 10 °C 높이는 데 필요한 열량 (단순화한 값)',
    );

final g1u03 = UnitSpec(
  area: SciArea.physics,
  badge: '중과 (3)',
  book: '과학 1',
  title: '열',
  standards: const ['9과03-01', '9과03-02', '9과03-03'],
  study: const [
    StudyScreen(image: _heat, tag: StudyTag.example, headline: '뜨거운 코코아와 얼음물, 시간이 지나면?', steps: [
      '뜨거운 코코아는 점점 식고, 얼음물은 점점 미지근해져요.',
      '결국 둘 다 방 온도와 비슷해져요.',
      '열은 어디에서 어디로 이동한 걸까요?',
    ]),
    StudyScreen(image: _heat, tag: StudyTag.term, headline: '온도와 입자 운동', steps: [
      '**온도**는 물체를 이루는 입자 운동이 얼마나 활발한지를 나타내요.',
      '온도가 높을수록 입자가 **더 활발하게** 움직여요.',
      '**열**은 온도가 높은 물체에서 낮은 물체로 이동하는 에너지예요.',
    ], terms: ['온도', '열', '입자 운동']),
    StudyScreen(image: _heat, tag: StudyTag.principle, headline: '온도가 같아지면 **열평형**', steps: [
      '온도가 다른 두 물체가 닿으면 뜨거운 쪽은 식고 차가운 쪽은 데워져요.',
      '뜨거운 물체가 **잃은 열 = 차가운 물체가 얻은 열**이에요.',
      '두 물체의 온도가 같아져 더 변하지 않는 상태가 **열평형**이에요.',
    ], terms: ['열평형']),
    StudyScreen(image: _heat, tag: StudyTag.term, headline: '열이 이동하는 세 가지 방법', steps: [
      '**전도**: 입자 충돌로 열이 차례로 전달 — 국 속 숟가락 손잡이가 뜨거워져요.',
      '**대류**: 액체 · 기체가 직접 돌며 열을 옮김 — 냄비 물이 위아래로 돌아요.',
      '**복사**: 물질 없이 열이 바로 전달 — 햇볕, 난로 앞의 따뜻함.',
    ], terms: ['전도', '대류', '복사']),
    StudyScreen(image: _beach, tag: StudyTag.principle, headline: '**비열**과 **열팽창**', steps: [
      '**비열**: 물질 1 kg의 온도를 1 °C 높이는 데 필요한 열량 — 물질마다 달라요.',
      '물은 비열이 커서 천천히 데워지고 천천히 식어요. 그래서 한낮 모래는 뜨겁고 바닷물은 시원해요.',
      '**열팽창**: 가열하면 입자 운동이 활발해져 부피가 커져요 — 철로 이음새의 틈, 여름에 처지는 전깃줄.',
    ], terms: ['비열', '열팽창']),
  ],
  dialogue: const [
    DialogueTurn(image: _heat, ask: '온도가 높은 물체 속 입자는 어떻게 움직일까요?', choices: ['더 활발하게', '더 느리게', '전혀 안 움직여요'], correct: 0,
        hints: {1: '뜨거운 물에 잉크가 더 빨리 퍼지는 걸 떠올려 봐요.', 2: '입자는 언제나 움직이고 있어요.'}, right: '맞아요! 온도가 높을수록 입자 운동이 **활발**해요.'),
    DialogueTurn(image: _heat, ask: '80 °C 물과 20 °C 물을 **같은 양** 섞으면 열평형 온도는?', choices: ['20 °C', '50 °C', '100 °C'], correct: 1,
        hints: {0: '뜨거운 물이 식으면서 차가운 물을 데워요.', 2: '두 온도를 더하면 안 돼요. 섞은 온도는 두 온도 사이예요.'}, right: '정답! 같은 양이면 두 온도의 **가운데**, (80 + 20) ÷ 2 = 50 °C예요.'),
    DialogueTurn(image: _heat, ask: '난로 앞에서 얼굴이 따뜻해지는 것은 어떤 열 이동일까요?', choices: ['전도', '대류', '복사'], correct: 2,
        hints: {0: '난로에 직접 닿지 않았어요.', 1: '공기가 돌아서 온 열이 아니라, 열이 곧장 전달된 거예요.'}, right: '맞아요! 물질을 거치지 않고 바로 전달되는 **복사**예요.'),
    DialogueTurn(image: _beach, ask: '한낮 해변에서 모래가 바닷물보다 뜨거운 까닭은?', choices: ['모래의 비열이 작아서', '모래의 비열이 커서', '바닷물이 햇빛을 못 받아서'], correct: 0,
        hints: {1: '비열이 크면 천천히 데워져요.', 2: '바다도 같은 햇빛을 받아요.'}, right: '정답! 비열이 **작은** 모래는 같은 열을 받아도 온도가 빨리 올라요.'),
    DialogueTurn(image: _beach, ask: '철로 이음새에 틈을 두는 까닭은?', choices: ['여름에 레일이 늘어나도 휘지 않게', '기차 소리를 줄이려고', '레일 무게를 줄이려고'], correct: 0,
        hints: {1: '틈은 오히려 덜컹 소리를 만들어요.', 2: '틈 몇 개로 무게가 줄지는 않아요.'}, right: '맞아요! 더운 날 **열팽창**으로 늘어날 자리를 미리 남겨 둬요.'),
  ],
  steps: [
    StepSpec(
      title: '뜨거운 물과 차가운 물 섞기',
      kind: '표 자료 · 열평형 온도',
      icon: Icons.table_chart_rounded,
      hint: '잃은 열 = 얻은 열을 이용해 섞은 뒤의 온도를 구해요.',
      talks: [
        DataTalk(
          lead: '온도가 다른 두 물을 섞으면 뜨거운 물은 열을 잃고 차가운 물은 열을 얻어요. 열은 **온도가 같아질 때까지** 이동해요.',
          materials: [TableSpec(_mixRows(200, 80, 200, 20))],
          ask: '열평형이 되면 두 물의 온도는?',
          choices: const ['뜨거운 물이 더 높아요', '같아져요', '차가운 물이 더 높아요'],
          correct: 1,
          hints: const {0: '열은 온도가 같아질 때까지 이동해요.', 2: '차가운 물이 뜨거운 물보다 높아질 수는 없어요.'},
          explain: '열은 온도가 **같아질 때까지** 뜨거운 물에서 차가운 물로 이동해요. 그래서 표의 두 ? 칸은 같은 값이에요.',
        ),
        DataTalk(
          lead: '잃은 열과 얻은 열은 같아요. 질량이 같다면 두 물의 온도는 **같은 만큼** 내려가고 올라가서 만나요.',
          materials: [TableSpec(_mixRows(200, 80, 200, 20, eq: 50), hiRows: {1: _hi, 2: _hi})],
          ask: '질량이 같을 때 열평형 온도는?',
          choices: const ['40 °C', '50 °C', '60 °C'],
          correct: 1,
          hints: const {0: '뜨거운 물이 내려간 만큼 차가운 물이 올라가요.', 2: '두 물의 양이 같으니 한쪽으로 치우치지 않아요.'},
          explain: '질량이 같으면 뜨거운 물이 30 °C 내려가고 차가운 물이 30 °C 올라 **50 °C**에서 만나요.',
          keyPoint: '질량 × 온도 변화가 양쪽에서 같아요.',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 심화형 · 표 해석',
        params: const [ParamRange('m1', [100, 200, 300]), ParamRange('m2', [100, 200]), ParamRange('t1', [60, 70, 80]), ParamRange('t2', [10, 20])],
        defaults: const {'m1': 100, 'm2': 200, 't1': 80, 't2': 20},
        valid: (p) => (p['m1']! * p['t1']! + p['m2']! * p['t2']!) % (p['m1']! + p['m2']!) == 0,
        build: (p) {
          final m1 = p['m1']!, m2 = p['m2']!, t1 = p['t1']!, t2 = p['t2']!;
          final eq = (m1 * t1 + m2 * t2) ~/ (m1 + m2);
          final avg = (t1 + t2) ~/ 2;
          final swap = (m2 * t1 + m1 * t2) % (m1 + m2) == 0 ? (m2 * t1 + m1 * t2) ~/ (m1 + m2) : avg + 5;
          return PracticeInstance(
            stem: '표와 같이 뜨거운 물과 차가운 물을 섞었다. 열은 두 물 사이에서만 이동한다고 할 때, 열평형 온도는 몇 °C인가?',
            questionMaterials: [TableSpec(_mixRows(m1, t1, m2, t2))],
            solutionMaterials: [TableSpec(_mixRows(m1, t1, m2, t2, eq: eq), hiRows: {1: _hi, 2: _hi}, caption: '해설: 잃은 열 = 얻은 열')],
            correct: eq,
            distractors: [if ((t1 + t2) % 2 == 0) avg, swap, t1 - t2, eq + 10],
            fillStep: 5,
            unit: '°C',
            solution: [
              SolStep('열평형 온도를 t라 하면, 뜨거운 물이 잃은 열 = 차가운 물이 얻은 열'),
              SolStep('$m1 × ($t1 − t) = $m2 × (t − $t2)'),
              SolStep('t = ($m1 × $t1 + $m2 × $t2) ÷ ($m1 + $m2) = **$eq °C**'),
            ],
            trap: m1 == m2 ? '질량이 같을 때만 단순 평균이 돼요 — 식으로 확인하는 습관!' : '질량이 다르니 단순 평균($avg °C)이 아니에요. 질량이 큰 쪽 온도에 더 가까워져요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '물과 식용유 가열 그래프',
      kind: '선그래프 · 기울기 비교',
      icon: Icons.show_chart_rounded,
      hint: '같은 열을 받을 때 온도가 오르는 빠르기를 비교하고 온도 차이를 구해요.',
      talks: [
        DataTalk(
          lead: '두 선은 같은 불꽃으로 물과 식용유를 가열한 결과예요. 선이 **가파를수록** 온도가 빨리 오르는 물질이에요.',
          materials: [_heatGraph(5, 2)],
          ask: '같은 시간 동안 온도가 더 빨리 오르는 것은?',
          choices: const ['물', '식용유', '같아요'],
          correct: 1,
          hints: const {0: '청록 선(물)은 더 완만해요.', 2: '두 선의 기울기가 달라요.'},
          explain: '주황 선(식용유)이 더 가팔라요. 같은 열을 받아도 식용유의 온도가 **더 빨리** 올라요.',
        ),
        DataTalk(
          lead: '같은 열을 받아도 온도가 천천히 오르는 물질은 온도를 올리는 데 열이 **많이 필요**해요. 이것을 비열로 비교해요.',
          materials: [_heatGraph(5, 2, at: 4)],
          ask: '온도가 천천히 오르는 물질은 비열이 어떨까요?',
          choices: const ['커요', '작아요', '0이에요'],
          correct: 0,
          hints: const {1: '비열이 작으면 조금만 가열해도 온도가 쑥 올라요.', 2: '비열이 0인 물질은 없어요.'},
          explain: '물은 비열이 **커서** 천천히 데워져요. 4분 뒤 물 40 °C, 식용유 60 °C!',
          keyPoint: '기울기 완만 ↔ 비열 큼',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('a', [5, 10]), ParamRange('r', [2, 3]), ParamRange('t', [2, 4, 6])],
        defaults: const {'a': 5, 'r': 2, 't': 4},
        valid: (p) => 20 + p['r']! * p['a']! * p['t']! <= 100,
        build: (p) {
          final a = p['a']!, r = p['r']!, t = p['t']!;
          final w = a * t, o = r * a * t, ans = o - w;
          return PracticeInstance(
            stem: '그래프는 같은 질량의 물과 식용유를 같은 불꽃으로 가열할 때의 온도를 나타낸 것이다. 가열한 지 **$t분**이 되었을 때 두 액체의 온도 차이는 몇 °C인가?',
            questionMaterials: [_heatGraph(a, r)],
            solutionMaterials: [_heatGraph(a, r, at: t)],
            correct: ans,
            distractors: [w, o, 20 + o, ans + 10],
            fillStep: 5,
            unit: '°C',
            solution: [
              SolStep('$t분일 때 물: 20 + $w = ${20 + w} °C'),
              SolStep('$t분일 때 식용유: 20 + $o = ${20 + o} °C'),
              SolStep('차이: ${20 + o} − ${20 + w} = **$ans °C**'),
            ],
            trap: '한 액체의 온도 변화만 답하지 않기 — 두 온도의 **차이**를 구해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '물질별 필요한 열량 막대그래프',
      kind: '막대그래프 · 열량 계산',
      icon: Icons.bar_chart_rounded,
      hint: '막대 값(1 kg, 10 °C 기준)을 질량과 온도 변화에 맞게 늘려 열량을 구해요.',
      talks: [
        DataTalk(
          lead: '막대는 각 물질 1 kg의 온도를 10 °C 높이는 데 드는 열량이에요. 막대가 높을수록 열이 **많이 필요**해요.',
          materials: [_needBars()],
          ask: '같은 질량의 온도를 똑같이 높일 때 열량이 가장 많이 드는 물질은?',
          choices: const ['물', '모래', '철'],
          correct: 0,
          hints: const {1: '모래 막대는 2 kcal로 낮아요.', 2: '철 막대가 가장 낮아요.'},
          explain: '물 막대가 가장 높아요. 물은 **비열이 가장 커서** 데우는 데 열이 가장 많이 들어요.',
        ),
        DataTalk(
          lead: '필요한 열량은 **질량에 비례**해요. 질량이 2배면 같은 온도를 올리는 데 열도 2배가 들어요.',
          materials: [_needBars(hi: {0})],
          ask: '물 2 kg을 10 °C 높이려면 몇 kcal가 필요할까요?',
          choices: const ['10 kcal', '20 kcal', '40 kcal'],
          correct: 1,
          hints: const {0: '10 kcal는 1 kg일 때예요.', 2: '온도는 10 °C 그대로예요.'},
          explain: '1 kg에 10 kcal → 2 kg이면 2배, **20 kcal**',
          keyPoint: '열량은 질량과 온도 변화에 각각 비례',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 그래프 해석',
        params: const [ParamRange('s', [0, 1, 2, 3]), ParamRange('m', [1, 2, 3]), ParamRange('dt', [10, 20, 30])],
        defaults: const {'s': 1, 'm': 2, 'dt': 30},
        valid: (p) => true,
        build: (p) {
          final s = p['s']!, m = p['m']!, dt = p['dt']!;
          final b = _need[s], ans = b * m * dt ~/ 10;
          return PracticeInstance(
            stem: '그래프는 여러 물질 1 kg의 온도를 10 °C 높이는 데 필요한 열량이다. **${_subs[s]} $m kg**의 온도를 **$dt °C** 높이는 데 필요한 열량은 몇 kcal인가?',
            questionMaterials: [_needBars()],
            solutionMaterials: [_needBars(hi: {s})],
            correct: ans,
            distractors: [b * m, b * dt ~/ 10, if (s != 0) 10 * m * dt ~/ 10, b * m * dt],
            fillStep: ans >= 20 ? 5 : 1,
            unit: 'kcal',
            solution: [
              SolStep('${_subs[s]} 막대: 1 kg, 10 °C에 **$b kcal**'),
              SolStep('질량 $m배, 온도 변화 ${dt ~/ 10}배 → $b × $m × ${dt ~/ 10}'),
              SolStep('= **$ans kcal**'),
            ],
            trap: '질량만 곱하거나 온도 변화만 곱하지 않기 — 둘 다 반영해요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '열평형 혼합 실험실',
      guide: '20 °C 물 200 g에 80 °C 물을 붓는다고 해요. 뜨거운 물의 양을 바꾸면 섞은 온도는 어떻게 될까요?',
      varLabel: '80 °C 물의 양',
      unit: 'g',
      min: 0,
      max: 400,
      step: 50,
      zones: const [
        LabZone('미지근', 0, 150, Color(0xFF9CC9E8), '차가운 물이 더 많아 섞은 온도가 낮은 쪽에 가까워요.'),
        LabZone('따뜻함', 150, 300, Color(0xFFF2C38B), '두 물의 양이 비슷하면 두 온도의 가운데쯤이에요.'),
        LabZone('뜨거움', 300, 401, Color(0xFFEB8F7A), '뜨거운 물이 더 많아 섞은 온도가 높은 쪽에 가까워요.'),
      ],
      readouts: [LabReadout('섞은 뒤 온도', '°C', (x) => (80 * x + 20 * 200) / (x + 200), 80)],
      missions: [
        LabMission('섞은 온도를 50 °C로 맞추기', (x, s) => x.round() == 200),
        LabMission('섞은 온도를 60 °C 이상으로 만들기', (x, s) => (80 * x + 4000) / (x + 200) >= 60),
      ],
    ),
    const SortSpec(
      title: '열 이동 방법 분류 놀이',
      guide: '생활 장면 카드를 골라 전도 · 대류 · 복사 중 알맞은 바구니에 넣어 봐요!',
      bins: ['전도', '대류', '복사'],
      items: [
        SortItem('국 속 숟가락 손잡이가 뜨거워진다', 0, '입자 충돌로 열이 차례로 전달돼요.'),
        SortItem('프라이팬 손잡이가 데워진다', 0, '고체 속을 따라 전달돼요.'),
        SortItem('냄비 속 물이 위아래로 돈다', 1, '데워진 물이 위로, 차가운 물이 아래로 움직여요.'),
        SortItem('에어컨은 방 위쪽에 단다', 1, '차가운 공기가 아래로 내려오며 방 전체가 식어요.'),
        SortItem('난로는 방 아래쪽에 둔다', 1, '데워진 공기가 위로 올라가며 돌아요.'),
        SortItem('햇볕을 쬐면 몸이 따뜻하다', 2, '우주를 지나 물질 없이 전달돼요.'),
        SortItem('모닥불 앞 얼굴이 뜨겁다', 2, '공기를 거치지 않고 바로 전달돼요.'),
        SortItem('보온병 안쪽 벽이 은색이다', 2, '반짝이는 면이 복사열을 반사해 막아요.'),
      ],
    ),
  ],
  deepTitle: '물리학 맛보기 · 열과 에너지',
  deep: const [
    DeepScreen(
      image: _heat,
      headline: '고등 **물리학**에서는 열을 일로 바꾸는 **열기관**과 에너지 보존을 배워요.',
      cards: [
        ('열기관', '열을 일로 바꾸는 장치 — 자동차 엔진은 연료가 탈 때 나온 열로 움직여요.'),
        ('에너지 보존', '열이 일로 바뀌어도 전체 에너지의 양은 그대로예요.'),
        ('열효율', '받은 열 중 일로 바뀐 비율 — 나머지는 쓸 수 없는 열로 빠져나가요.'),
      ],
      ask: '자동차 엔진은 주로 어떤 에너지를 운동 에너지로 바꿀까요?',
      choices: ['열에너지', '소리 에너지', '빛에너지'],
      correct: 0,
      answerNote: '맞아요! 연료가 탈 때 나온 **열에너지**의 일부가 바퀴를 굴리는 운동 에너지가 돼요.',
    ),
  ],
  mathStyle: g1u03MathStyle,
);
