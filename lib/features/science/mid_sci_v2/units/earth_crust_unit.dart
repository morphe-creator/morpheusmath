// ════════════════════════════════════════════════════════════════════
//  단원 데이터: 지권의 변화 (2022 개정 중학교 과학 2 · (9), 성취기준 9과09-01~05)
//  순수 데이터 — UI 코드 없음. 다음 단원도 이 파일 형식으로 하나 더 만들면 된다.
//  교육과정 범위 메모: 지진파의 특성 · 진도/규모는 2022 개정에서 다루지 않음 → 넣지 않음.
//                     판 경계의 세부 지질 특성은 고등 <지구과학> → 「심화」에만.
// ════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g2u09_math/g2u09_math.dart';

const _img = 'assets/images/mid_science/v2';
const _egg = StudyImage('$_img/msci_g2u9_egg_analogy.webp', '반으로 자른 삶은 달걀과 복숭아');
const _earth = StudyImage('$_img/msci_g2u9_earth_layers.webp', '한 조각을 잘라 낸 지구 — 겉에서 속까지 색이 다른 층');
const _min = StudyImage('$_img/msci_g2u9_minerals.webp', '석영 · 장석 · 흑운모 · 방해석 · 자철석과 조흔판, 묽은 염산, 자석');
const _rock = StudyImage('$_img/msci_g2u9_rocks_coast.webp', '층이 보이는 바닷가 절벽, 기둥 모양 암석, 얼룩무늬 바위');
const _plate = StudyImage('$_img/msci_g2u9_plate_volcano.webp', '바다 쪽 판이 대륙 아래로 들어가는 곳의 화산');

// 지권의 층 (교과서 대표값, 대륙 지각 기준)
const _crustC = Color(0xFF8D6E4F), _mantleC = Color(0xFFD2622A), _outerC = Color(0xFFEE9A1E), _innerC = Color(0xFFF3C93F);
const layers = [
  Band('지각', 0, 35, '고체', _crustC, '가장 얇은 겉층이고, 대륙 지각이 해양 지각보다 두꺼워요.'),
  Band('맨틀', 35, 2900, '고체', _mantleC, '지구 부피의 대부분(약 80 % 이상)을 차지해요.'),
  Band('외핵', 2900, 5100, '액체', _outerC, '네 층 가운데 유일하게 액체 상태예요.'),
  Band('내핵', 5100, 6400, '고체', _innerC, '가장 뜨겁지만 압력이 매우 커서 고체예요.'),
];

const _depthRows = [
  ['층', '깊이 (km)', '상태'],
  ['지각', '0 ~ 35', '고체'],
  ['맨틀', '35 ~ 2900', '고체'],
  ['외핵', '2900 ~ 5100', '액체'],
  ['내핵', '5100 ~ 6400', '고체'],
];
const _hi = Color(0xFF0E96A3);

// ───────── Step 1 변형 규칙: 깊이 표 → 지구 모형 축척 ─────────
// (묻는 양, 실제 km, 표 강조 줄, 구하는 식, 실수 값들(km))
const _s1q = [
  ('지표에서 외핵이 시작되는 깊이', 2900, {3}, '표에서 외핵이 시작되는 깊이 = **2900 km**', [5100, 2200, 6400], '외핵의 **두께(2200 km)**와 헷갈리지 않기 — “시작 깊이”는 표의 앞 숫자예요.'),
  ('외핵의 두께', 2200, {3}, '외핵의 두께 = 끝 깊이 − 시작 깊이 = \$5100 - 2900 = 2200\$ km', [5100, 2900, 8000], '두께는 **빼기**예요. 끝 깊이 5100 km를 그대로 쓰면 안 돼요.'),
  ('내핵의 반지름', 1300, {4}, '내핵의 반지름 = \$6400 - 5100 = 1300\$ km', [5100, 6400, 2200], '내핵의 반지름은 지구 중심(6400 km)까지 남은 길이예요.'),
  ('지표에서 내핵이 시작되는 깊이', 5100, {4}, '표에서 내핵이 시작되는 깊이 = **5100 km**', [2900, 2200, 1300], '“깊이”는 지표에서부터 잰 길이 — 내핵의 반지름(1300 km)과 달라요.'),
];

final step1 = StepSpec(
  title: '지권의 깊이 표 → 지구 모형 만들기',
  kind: '표 자료 · 축척 계산',
  icon: Icons.table_chart_rounded,
  hint: '지권 깊이 표에서 두께를 읽고, 축척을 바꿔 가며 지구 모형 크기를 구해요.',
  talks: const [
    DataTalk(
      lead: '표는 지표에서부터의 **깊이 범위**로 각 층을 나타냈어요. 한 층의 두께는 그 층이 시작하는 깊이와 끝나는 깊이로 알 수 있어요.',
      materials: [TableSpec(_depthRows, caption: '지권의 층상 구조 (대륙 지각 기준 대표값)')],
      ask: '표에서 **외핵의 두께**는 어떻게 구할까요?',
      choices: ['5100 km를 그대로 읽어요', '5100 − 2900 으로 빼요', '2900 + 5100 으로 더해요'],
      correct: 1,
      hints: {0: '5100 km는 외핵이 **끝나는 깊이**예요. 두께는 시작과 끝 사이의 길이!', 2: '두 깊이를 더하면 지구 반지름보다 길어져요. 사이의 길이를 구해야 해요.'},
      explain: '깊이 범위의 **끝 − 시작**이 그 층의 두께예요. \$5100 - 2900 = 2200\$, 외핵은 **2200 km** 두께!',
      keyPoint: '두께 = 끝 깊이 − 시작 깊이',
    ),
    DataTalk(
      lead: '지구 모형을 만들려면 실제 길이를 일정한 비율로 줄이는 **축척**이 필요해요. 실제 반지름과 모형 반지름을 비교해 봐요.',
      materials: [TableSpec(_depthRows, hiRows: {3: _hi}, caption: '지권의 층상 구조 (대륙 지각 기준 대표값)')],
      ask: '반지름 64 cm인 원으로 지구 모형을 만들면, 모형의 1 cm는 실제로 몇 km일까요?',
      choices: ['10 km', '100 km', '1000 km'],
      correct: 1,
      hints: {0: '실제 반지름 6400 km를 64칸으로 나눠 봐요.', 2: '1 cm가 1000 km라면 모형 반지름은 6.4 cm밖에 안 돼요.'},
      explain: '\$6400 \\div 64 = 100\$ → 모형 1 cm = 실제 **100 km**. 그래서 외핵 두께 2200 km는 모형에서 **22 cm**예요.',
      keyPoint: '모형 길이 = 실제 길이 ÷ (1 cm가 나타내는 km)',
    ),
  ],
  rule: VariantRule(
    typeLabel: '내신 기출형 · 표 해석',
    params: const [ParamRange('q', [0, 1, 2, 3]), ParamRange('s', [50, 100, 200])],
    defaults: const {'q': 1, 's': 100},
    valid: (p) => _s1q[p['q']!].$2 % p['s']! == 0,
    build: (p) {
      final q = _s1q[p['q']!], s = p['s']!;
      final r = 6400 ~/ s;
      final ans = q.$2 ~/ s;
      return PracticeInstance(
        stem: '표는 지권의 층상 구조를 나타낸 것이다. 반지름이 **$r cm**인 원으로 지구 내부 모형을 만들 때, 모형에서 **${q.$1}**는 몇 cm인가?',
        questionMaterials: const [TableSpec(_depthRows)],
        solutionMaterials: [TableSpec(_depthRows, hiRows: {for (final i in q.$3) i: _hi}, caption: '해설: 필요한 줄만 강조')],
        correct: ans,
        distractors: [for (final d in q.$5) if (d % s == 0) d ~/ s],
        fillStep: 1,
        unit: 'cm',
        solution: [
          SolStep('모형 반지름 $r cm = 실제 6400 km → \$6400 \\div $r = $s\$, 모형 1 cm는 실제 **$s km**'),
          SolStep(q.$4),
          SolStep('모형 길이 = \$${q.$2} \\div $s = $ans\$ → **$ans cm**'),
        ],
        trap: q.$6,
      );
    },
  ),
);

// ───────── Step 2 변형 규칙: 판이 벌어지는 거리–시간 그래프 ─────────
GraphSpec spreadGraph(int v, {bool guide = false}) => GraphSpec(
      tMax: 10,
      vMax: 50,
      tStep: 2,
      vStep: 10,
      xTitle: '시간 (년)',
      yTitle: '벌어진 거리 (cm)',
      shapes: [
        GLine([(0, 0), (10, 10.0 * v)], const Color(0xFF0E96A3)),
        GDots([for (var t = 2; t <= 10; t += 2) (t.toDouble(), (t * v).toDouble())], const Color(0xFF0B6F79)),
        if (guide) ...[GLine([(10, 0), (10, 10.0 * v)], const Color(0xFFD9262B), w: 2.2, dashed: true), GLine([(0, 10.0 * v), (10, 10.0 * v)], const Color(0xFFD9262B), w: 2.2, dashed: true)],
      ],
      labels: guide ? [GLabel(5, 10.0 * v, '10년에 ${10 * v} cm', color: const Color(0xFFD9262B), anchor: Alignment.bottomCenter)] : const [],
      caption: '두 대륙 사이 거리가 벌어진 양 (측정값)',
    );

final step2 = StepSpec(
  title: '대륙이 벌어지는 속도 그래프',
  kind: '그래프 자료 · 대륙 이동',
  icon: Icons.show_chart_rounded,
  hint: '시간–거리 그래프에서 1년에 벌어지는 거리를 읽고, 긴 시간 뒤의 거리를 구해요.',
  talks: [
    DataTalk(
      lead: '그래프는 시간에 따라 두 대륙 사이가 벌어진 거리예요. 일정한 시간 동안 늘어난 거리를 보면 **1년에 벌어지는 거리**를 알 수 있어요.',
      materials: [spreadGraph(3)],
      ask: '그래프를 보면, 두 대륙은 1년에 몇 cm씩 멀어질까요?',
      choices: const ['0.3 cm', '3 cm', '30 cm'],
      correct: 1,
      hints: const {0: '10년 동안 30 cm예요. 1년이면 30을 10으로 나눠요.', 2: '30 cm는 **10년** 동안 벌어진 거리예요.'},
      explain: '10년 동안 30 cm → \$30 \\div 10 = 3\$, 1년에 **3 cm**씩! 손톱이 자라는 빠르기와 비슷해요.',
      keyPoint: '1년에 벌어지는 거리 = 벌어진 거리 ÷ 걸린 시간',
    ),
    DataTalk(
      lead: '대륙은 판을 타고 매우 느리지만 **꾸준히** 움직여요. 빠르기가 일정할 때 그래프 모양을 생각해 봐요.',
      materials: [spreadGraph(3, guide: true)],
      ask: '같은 빠르기로 계속 벌어진다면, 그래프는 어떤 모양일까요?',
      choices: const ['기울기가 일정한 직선', '점점 가팔라지는 곡선', '가로로 누운 수평선'],
      correct: 0,
      hints: const {1: '해마다 똑같이 3 cm씩 늘어나면 기울기가 변하지 않아요.', 2: '수평선이면 거리가 전혀 늘지 않는다는 뜻이에요.'},
      explain: '해마다 같은 거리만큼 늘어나니 **기울기가 일정한 직선**! 그래서 오랜 시간 뒤의 거리도 곱하기로 구할 수 있어요.',
      keyPoint: '벌어진 거리 = (1년에 벌어지는 거리) × (시간)',
    ),
  ],
  rule: VariantRule(
    typeLabel: '자료 해석 · 그래프',
    params: const [ParamRange('v', [2, 3, 4, 5]), ParamRange('T', [100, 200, 500, 1000])],
    defaults: const {'v': 3, 'T': 200},
    valid: (p) => true,
    build: (p) {
      final v = p['v']!, t = p['T']!;
      final cm = v * t, ans = cm ~/ 100;
      return PracticeInstance(
        stem: '그래프는 두 대륙 사이의 거리가 벌어진 양을 시간에 따라 나타낸 것이다. 같은 빠르기로 계속 벌어진다면, **$t년** 동안 벌어지는 거리는 몇 m인가?',
        questionMaterials: [spreadGraph(v)],
        solutionMaterials: [spreadGraph(v, guide: true)],
        correct: ans,
        distractors: [cm ~/ 10, if (cm % 1000 == 0) cm ~/ 1000, (v + 1) * t ~/ 100, (v - 1) * t ~/ 100],
        fillStep: t ~/ 100,
        unit: 'm',
        solution: [
          SolStep('그래프: 10년 동안 ${10 * v} cm → 1년에 **$v cm**'),
          SolStep('$t년 동안: \$$v \\times $t = $cm\$ cm'),
          SolStep('100 cm = 1 m 이므로 $cm cm = **$ans m**'),
        ],
        trap: '10년 동안의 값(${10 * v} cm)을 1년 값으로 쓰거나, cm를 m로 바꿀 때 100으로 나누는 것을 빠뜨리기 쉬워요.',
      );
    },
  ),
);

// ───────── Step 3 변형 규칙: 판의 경계와 지진 분포 (막대그래프) ─────────
const _bins = ['0~100', '100~200', '200~300', '300 이상'];
BarSpec quakeBars(List<int> c, {Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem('${_bins[i]}\nkm', c[i].toDouble())],
      yMax: 300,
      yStep: 50,
      yTitle: '지진 수 (회)',
      hi: hi,
      caption: '판의 경계로부터의 거리별 지진 수 (전체 500회)',
    );

final step3 = StepSpec(
  title: '판의 경계와 지진 분포 막대그래프',
  kind: '막대그래프 · 빅데이터 탐구',
  icon: Icons.bar_chart_rounded,
  hint: '판의 경계에서 거리별 지진 수를 읽고, 경계 가까이에서 일어난 비율(%)을 구해요.',
  talks: [
    DataTalk(
      lead: '막대는 판의 경계에서 떨어진 거리별로 일어난 지진 수예요. 판과 판이 부딪치고 어긋나는 곳에서 **힘이 집중**돼요.',
      materials: [quakeBars(const [260, 140, 60, 40])],
      ask: '막대가 가장 높은 구간은 어디이고, 무엇을 뜻할까요?',
      choices: const ['0~100 km — 경계 가까이에서 지진이 많아요', '300 km 이상 — 경계에서 멀수록 많아요', '모든 구간이 비슷해요'],
      correct: 0,
      hints: const {1: '300 km 이상 구간의 막대는 40회로 가장 낮아요.', 2: '막대 높이가 260회부터 40회까지 크게 달라요.'},
      explain: '판의 경계에 가까울수록 지진이 많아요. 그래서 **지진대는 판의 경계와 거의 일치**해요!',
      keyPoint: '지진대 · 화산대 ≈ 판의 경계',
    ),
    DataTalk(
      lead: '비율(%)은 부분을 **전체로 나눈 뒤 100을 곱해** 구해요. 먼저 모든 막대를 더해 전체 지진 수를 확인해요.',
      materials: [quakeBars(const [260, 140, 60, 40], hi: {0, 1})],
      ask: '전체 500회 가운데 100회는 전체의 몇 %일까요?',
      choices: const ['5 %', '20 %', '50 %'],
      correct: 1,
      hints: const {0: '100을 500으로 나눈 뒤 100을 곱해 봐요.', 2: '50 %는 500회의 절반인 250회예요.'},
      explain: '\$\\frac{100}{500} \\times 100 = 20\$ → **20 %**. 강조한 두 막대(200 km 이내)는 \$260 + 140 = 400\$회, 즉 **80 %**!',
      keyPoint: '비율(%) = (부분 ÷ 전체) × 100',
    ),
  ],
  rule: VariantRule(
    typeLabel: '내신 기출형 · 그래프 해석',
    params: const [ParamRange('a', [200, 220, 240, 260, 280]), ParamRange('b', [100, 120, 140]), ParamRange('c', [40, 60, 80]), ParamRange('k', [1, 2, 3])],
    defaults: const {'a': 240, 'b': 120, 'c': 80, 'k': 2},
    valid: (p) {
      final d = 500 - p['a']! - p['b']! - p['c']!;
      return d >= 20 && d <= p['c']!;
    },
    build: (p) {
      final a = p['a']!, b = p['b']!, c = p['c']!, d = 500 - a - b - c, k = p['k']!;
      final cs = [a, b, c, d];
      int sum(int n) => cs.take(n).fold(0, (x, y) => x + y);
      final part = sum(k), ans = part ~/ 5;
      final within = '${k * 100} km 이내';
      final parts = [for (var i = 0; i < k; i++) _bins[i]].join(' + ');
      return PracticeInstance(
        stem: '그래프는 어느 기간에 기록된 지진 500회를 판의 경계로부터의 거리에 따라 나눈 것이다. 판의 경계로부터 **$within**에서 발생한 지진은 전체의 몇 %인가?',
        questionMaterials: [quakeBars(cs)],
        solutionMaterials: [quakeBars(cs, hi: {for (var i = 0; i < k; i++) i})],
        correct: ans,
        distractors: [if (k > 1) sum(k - 1) ~/ 5, sum(k + 1) ~/ 5, (500 - part) ~/ 5, if (k == 1) cs[1] ~/ 5],
        fillStep: 4,
        unit: '%',
        solution: [
          SolStep(k == 1 ? '$within = 0~100 km 구간 하나 → **$part회**' : '$within = $parts km 구간 → ${cs.take(k).join(' + ')} = **$part회**'),
          SolStep('\$\\frac{$part}{500} \\times 100 = $ans\$ → **$ans %**'),
        ],
        trap: k == 1 ? '“100 km 이내”는 첫 막대 하나뿐! 횟수($part회)를 그대로 답하지 않고 전체 500회에 대한 비율로 바꿔요.' : '“$within”는 첫 막대만이 아니라 **$k개 막대를 더한** 값이에요. 횟수($part회)를 그대로 답하지 않기!',
      );
    },
  ),
);

// ───────── 단원 ─────────
final earthCrustUnit = UnitSpec(
  area: SciArea.earth,
  badge: '중과 (9)',
  book: '과학 2',
  title: '지권의 변화',
  standards: const ['9과09-01', '9과09-02', '9과09-03', '9과09-04', '9과09-05'],
  study: const [
    StudyScreen(
      image: _egg,
      tag: StudyTag.example,
      headline: '삶은 달걀을 반으로 자르면 무엇이 보일까요?',
      steps: [
        '삶은 달걀을 자르면 **껍데기 · 흰자 · 노른자**가 층층이 보여요.',
        '복숭아도 **껍질 · 과육 · 씨**로 겉과 속이 달라요.',
        '우리가 사는 땅 아래, 지구 속도 이렇게 **층**으로 나뉘어 있을까요? 함께 들어가 봐요!',
      ],
    ),
    StudyScreen(
      image: _earth,
      tag: StudyTag.term,
      headline: '지구는 여러 부분이 함께 움직이는 하나의 **지구계**예요.',
      steps: [
        '지구계는 **지권 · 수권 · 기권 · 생물권 · 외권**이 서로 영향을 주고받아요.',
        '**지권**은 땅(암석과 토양)과 그 아래 지구 내부까지를 말해요.',
        '지권은 겉에서부터 **지각 → 맨틀 → 외핵 → 내핵**, 네 층으로 나뉘어요.',
      ],
      terms: ['지구계', '지권', '층상 구조'],
    ),
    StudyScreen(
      image: _earth,
      tag: StudyTag.principle,
      headline: '네 층은 두께도, 상태도 서로 달라요.',
      steps: [
        '**지각**: 가장 얇은 겉층 — 대륙 지각이 해양 지각보다 두꺼워요.',
        '**맨틀**: 지구 부피의 대부분(약 80 % 이상)을 차지하는 **고체** 층.',
        '**외핵**: 네 층 가운데 유일하게 **액체** 상태예요.',
        '**내핵**: 가장 뜨겁지만 압력이 매우 커서 **고체** 상태예요.',
      ],
      terms: ['지각', '맨틀', '외핵', '내핵'],
    ),
    StudyScreen(
      image: _min,
      tag: StudyTag.term,
      headline: '암석을 확대하면 작은 알갱이, **광물**이 보여요.',
      steps: [
        '암석을 이루는 알갱이가 **광물**, 그중 많이 들어 있는 광물이 **조암 광물**이에요.',
        '광물은 **색 · 조흔색 · 굳기 · 염산 반응 · 자성**으로 구별해요.',
        '**조흔색**은 조흔판에 긁은 가루의 색 — 겉색이 비슷해도 조흔색은 달라요.',
        '석영은 방해석보다 **단단**하고, 방해석은 묽은 염산에 **거품**이 나며, 자철석은 **자석**에 붙어요.',
      ],
      terms: ['광물', '조암 광물', '조흔색', '굳기'],
    ),
    StudyScreen(
      image: _rock,
      tag: StudyTag.principle,
      headline: '암석은 만들어진 과정에 따라 세 가족으로 나뉘어요.',
      steps: [
        '**화성암**: 마그마가 식어 굳은 암석 — 깊은 곳에서 천천히 식으면 결정이 커요(화강암·반려암), 지표 근처에서 빨리 식으면 작아요(현무암·유문암).',
        '**퇴적암**: 퇴적물이 쌓여 굳은 암석 — **층리**와 **화석**이 보이기도 해요(이암·사암·역암·석회암).',
        '**변성암**: 열과 압력을 받아 성질이 변한 암석(편암·편마암·대리암·규암).',
        '암석은 풍화·침식, 퇴적, 변성, 녹아서 마그마가 되는 과정을 거치며 **순환**해요. 풍화된 암석 부스러기가 쌓이면 **토양**이 돼요.',
      ],
      terms: ['화성암', '퇴적암', '변성암', '암석의 순환', '풍화'],
    ),
    StudyScreen(
      image: _plate,
      tag: StudyTag.principle,
      headline: '땅은 가만히 있지 않아요 — **판**이 움직여요.',
      steps: [
        '베게너는 대륙들이 한때 하나(**판게아**)였다가 갈라져 이동했다는 **대륙이동설**을 주장했어요.',
        '지각과 맨틀 윗부분을 합친 단단한 조각을 **판**이라고 해요.',
        '지진이 자주 일어나는 **지진대**와 화산이 모인 **화산대**는 **판의 경계**와 거의 일치해요.',
      ],
      terms: ['대륙이동설', '판게아', '판의 경계', '지진대', '화산대'],
    ),
  ],
  dialogue: const [
    DialogueTurn(
      image: _egg,
      ask: '삶은 달걀에 비유하면, **노른자**는 지구의 어느 부분과 가장 비슷할까요?',
      choices: ['지각', '맨틀', '핵'],
      correct: 2,
      hints: {0: '지각은 가장 바깥의 얇은 층 — 달걀의 껍데기 쪽이에요.', 1: '맨틀은 부피가 가장 큰 층 — 달걀에서는 흰자 쪽이에요.'},
      right: '맞아요! 가운데 **노른자 = 핵**, 흰자 = 맨틀, 껍데기 = 지각이에요.',
    ),
    DialogueTurn(
      image: _earth,
      ask: '지권의 네 층 가운데 유일하게 **액체**인 층은 어디일까요?',
      choices: ['지각', '맨틀', '외핵', '내핵'],
      correct: 2,
      hints: {3: '내핵은 가장 뜨겁지만 압력이 커서 고체예요.', 1: '맨틀은 고체 층이에요.', 0: '지각은 우리가 밟고 서 있는 고체 층이에요.'},
      right: '정답! **외핵**만 액체예요. 내핵은 더 뜨겁지만 압력이 매우 커서 고체랍니다.',
    ),
    DialogueTurn(
      image: _min,
      ask: '겉색이 비슷한 금과 황철석을 구별하려면, 무엇을 확인하면 좋을까요?',
      choices: ['겉의 색', '조흔색', '알갱이 크기'],
      correct: 1,
      hints: {0: '두 광물은 겉색이 모두 노랗게 반짝여서 헷갈려요.', 2: '크기는 같은 광물이라도 제각각이에요.'},
      right: '좋아요! 조흔판에 긁으면 금은 **노란색**, 황철석은 **검은색** 가루가 나와요.',
    ),
    DialogueTurn(
      image: _min,
      ask: '묽은 염산을 떨어뜨렸더니 **거품**이 났어요. 이 광물은 무엇일까요?',
      choices: ['석영', '방해석', '흑운모'],
      correct: 1,
      hints: {0: '석영은 염산과 반응하지 않고, 방해석보다 단단해요.', 2: '흑운모는 얇게 쪼개지는 검은 광물이에요.'},
      right: '맞아요! **방해석**은 묽은 염산과 반응해 기체 거품이 생겨요.',
    ),
    DialogueTurn(
      image: _rock,
      ask: '바닷가 절벽에 줄무늬(**층리**)와 조개 화석이 보여요. 어떤 암석일까요?',
      choices: ['화성암', '퇴적암', '변성암'],
      correct: 1,
      hints: {0: '화성암은 마그마가 식어 굳은 것이라 화석이 들어 있기 어려워요.', 2: '변성암은 열과 압력으로 화석이 대부분 사라져요.'},
      right: '정답! 퇴적물이 차곡차곡 쌓여 굳은 **퇴적암**에는 층리와 화석이 남아요.',
    ),
    DialogueTurn(
      image: _rock,
      ask: '기둥 모양 **현무암**은 결정이 아주 작아요. 왜 그럴까요?',
      choices: ['마그마가 지표 근처에서 빨리 식어서', '땅속 깊은 곳에서 천천히 식어서', '열과 압력을 받아 변해서'],
      correct: 0,
      hints: {1: '천천히 식으면 결정이 크게 자라요 — 화강암이 그래요.', 2: '그건 변성암이 만들어지는 과정이에요.'},
      right: '맞아요! 빨리 식으면 결정이 자랄 시간이 부족해서 **작아요**.',
    ),
    DialogueTurn(
      image: _plate,
      ask: '지진과 화산은 주로 어디에서 많이 일어날까요?',
      choices: ['대륙의 한가운데', '판의 경계', '바다 어디든 고르게'],
      correct: 1,
      hints: {0: '대륙 한가운데는 판이 부딪치거나 갈라지는 곳이 아니에요.', 2: '지진은 고르게가 아니라 띠 모양으로 모여 일어나요.'},
      right: '정답! **지진대와 화산대는 판의 경계**와 거의 일치해요. 다음 Step에서 자료로 확인해 봐요!',
    ),
  ],
  steps: [step1, step2, step3],
  interactions: [
    DepthProbeSpec(
      title: '지구 속 탐사 드릴',
      guide: '드릴을 아래로 내려 지구 속을 탐사해 봐요! 층을 지날 때마다 이름과 상태가 밝혀져요.',
      bands: layers,
      missions: [
        Mission('맨틀까지 내려가기', (d, v) => v.contains('맨틀')),
        Mission('유일하게 **액체**인 층 찾기', (d, v) => v.contains('외핵')),
        Mission('지구 중심(6400 km)에 도착하기', (d, v) => d >= 6400),
      ],
    ),
    const SortSpec(
      title: '암석 가족 분류 놀이',
      guide: '오른쪽 암석 카드를 하나 고르고, 왼쪽 알맞은 가족 바구니를 눌러 넣어 봐요!',
      bins: ['화성암', '퇴적암', '변성암'],
      items: [
        SortItem('현무암', 0, '지표 근처에서 빨리 식어 결정이 작아요.'),
        SortItem('화강암', 0, '깊은 곳에서 천천히 식어 결정이 커요.'),
        SortItem('반려암', 0, '깊은 곳에서 식은 어두운 색 화성암이에요.'),
        SortItem('유문암', 0, '빨리 식은 밝은 색 화성암이에요.'),
        SortItem('사암', 1, '모래가 쌓여 굳었어요.'),
        SortItem('이암', 1, '진흙이 쌓여 굳었어요.'),
        SortItem('역암', 1, '자갈이 쌓여 굳었어요.'),
        SortItem('석회암', 1, '석회질 물질이 쌓여 굳었어요.'),
        SortItem('편마암', 2, '열과 압력으로 줄무늬가 생겼어요.'),
        SortItem('대리암', 2, '석회암이 열과 압력을 받아 변했어요.'),
        SortItem('규암', 2, '사암이 열과 압력을 받아 변했어요.'),
        SortItem('편암', 2, '이암 등이 변성되어 얇게 쪼개져요.'),
      ],
    ),
  ],
  deepTitle: '판의 경계 세 종류 · 지층의 기록',
  deep: const [
    DeepScreen(
      image: _plate,
      headline: '고등 **지구과학**에서는 판이 움직이는 방향에 따라 경계를 세 가지로 나눠요. 살짝 미리 볼까요?',
      cards: [
        ('발산형 경계 — 판이 서로 멀어지는 곳', '바다 밑에 해령이 생기고 새로운 해양 지각이 만들어져요. (예: 대서양 중앙 해령)'),
        ('수렴형 경계 — 판이 서로 부딪치는 곳', '해구 · 습곡 산맥 · 화산이 생겨요. 그림처럼 바다 쪽 판이 대륙 아래로 들어가요.'),
        ('보존형 경계 — 판이 엇갈려 미끄러지는 곳', '변환 단층이 생기고 지진이 자주 일어나요. (예: 산안드레아스 단층)'),
      ],
      ask: 'Step 2의 그래프처럼 두 대륙 사이가 해마다 벌어지는 곳은 어떤 경계일까요?',
      choices: ['발산형 경계', '수렴형 경계', '보존형 경계'],
      correct: 0,
      answerNote: '맞아요, **발산형 경계**! 대서양은 지금도 1년에 몇 cm씩 넓어지고 있어요.',
    ),
    DeepScreen(
      image: _rock,
      headline: '퇴적암의 층은 지구의 **일기장**이에요. 고등 지구과학에서는 이 기록을 읽어 지구의 역사를 밝혀요.',
      cards: [
        ('지층 누중의 법칙', '지층이 뒤집히지 않았다면, 아래에 있는 층일수록 먼저 쌓였어요.'),
        ('화석으로 시대 읽기', '삼엽충 화석은 고생대, 암모나이트 화석은 중생대처럼 시대를 알려 줘요.'),
      ],
      ask: '그림의 절벽에서 가장 먼저 쌓인 층은 어디일까요?',
      choices: ['맨 위층', '가운데 층', '맨 아래층'],
      correct: 2,
      answerNote: '정답! 뒤집히지 않았다면 **맨 아래층**이 가장 오래되었어요.',
    ),
  ],
  mathStyle: g2u09MathStyle,
);
