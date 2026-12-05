// 과학 2 · (15) 별과 우주 (9과15-01~04) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g2u15_math/g2u15_math.dart';

const _str = StudyImage('assets/images/mid_science/v2/msci_g2u15_stars.webp', '색과 밝기가 서로 다른 별들이 빛나는 밤하늘');
const _gal = StudyImage('assets/images/mid_science/v2/msci_g2u15_galaxy.webp', '나선 모양의 우리은하와 성운 · 성단');
const _hi = Color(0xFF0E96A3);

// Step 1: 연주 시차와 거리 (거리(pc) = 1 ÷ 연주 시차(″))
const _px = ['0.5', '0.25', '0.2', '0.1', '0.05'];
const _pc = [2, 4, 5, 10, 20];
List<List<String>> _pxRows(int i, int j, int q, {bool answer = false}) => [
      ['별', '연주 시차 (″)', '거리 (pc)'],
      ['A', _px[i], q == 0 || answer ? '${_pc[i]}' : '?'],
      ['B', _px[j], answer ? '${_pc[j]}' : '?'],
    ];

// Step 2: 은하까지의 거리와 멀어지는 속력 (허블 법칙)
GraphSpec _hubGraph(int h, {int? at}) => GraphSpec(
      tMax: 12,
      vMax: 36,
      tStep: 2,
      vStep: 4,
      xTitle: '은하까지의 거리 (억 광년)',
      yTitle: '1초에 멀어지는 거리 (천 km)',
      shapes: [
        GLine([(0, 0), (12, (12 * h).toDouble())], const Color(0xFF0E96A3)),
        GDots([for (var d = 0; d <= 12; d += 4) (d.toDouble(), (h * d).toDouble())], const Color(0xFF086A73)),
        if (at != null) GLine([(at.toDouble(), 0), (at.toDouble(), (h * at).toDouble()), (0, (h * at).toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: at == null ? const [] : [GLabel(at.toDouble(), (h * at).toDouble(), '$at억 광년 → ${h * at}천 km', color: const Color(0xFFD9262B), anchor: Alignment.bottomRight)],
      caption: '여러 은하의 거리와 멀어지는 속력',
    );

// Step 3: 거리에 따른 별의 밝기 (같은 별)
BarSpec _brBars({Set<int> hi = const {}}) => BarSpec(
      const [BarItem('거리 1배', 36), BarItem('2배', 9), BarItem('3배', 4), BarItem('6배', 1)],
      yMax: 40,
      yStep: 4,
      yTitle: '관측되는 밝기 (상댓값)',
      hi: hi,
      caption: '같은 별을 점점 먼 거리에서 관측할 때의 밝기',
    );

final g2u15 = UnitSpec(
  area: SciArea.earth,
  badge: '중과 (15)',
  book: '과학 2',
  title: '별과 우주',
  standards: const ['9과15-01', '9과15-02', '9과15-03', '9과15-04'],
  study: const [
    StudyScreen(image: _str, tag: StudyTag.example, headline: '밤하늘의 별은 색도 밝기도 달라요', steps: [
      '오리온자리의 베텔게우스는 붉고, 리겔은 푸르스름해요.',
      '어떤 별은 아주 밝고, 어떤 별은 겨우 보여요.',
      '별까지의 거리와 별의 색은 무엇을 알려 줄까요?',
    ]),
    StudyScreen(image: _str, tag: StudyTag.principle, headline: '**연주 시차**로 별까지의 거리 재기', steps: [
      '**시차**: 한쪽 눈씩 감고 손가락을 보면 위치가 달라 보이는 현상',
      '**연주 시차**: 지구가 공전 궤도 양 끝에서 본 별의 시차의 절반',
      '가까운 별일수록 연주 시차가 커요 — 거리(pc) = 1 ÷ 연주 시차(″)',
    ], terms: ['시차', '연주 시차', '파섹(pc)']),
    StudyScreen(image: _str, tag: StudyTag.principle, headline: '별의 **밝기**와 **등급**', steps: [
      '같은 별도 거리가 2배가 되면 밝기는 4분의 1, 3배면 9분의 1로 줄어요.',
      '**겉보기 등급**: 눈에 보이는 밝기 · **절대 등급**: 10 pc에 두었을 때의 밝기',
      '등급이 작을수록 밝고, 1등급 차이는 약 2.5배 밝기 차이예요.',
    ], terms: ['겉보기 등급', '절대 등급']),
    StudyScreen(image: _str, tag: StudyTag.term, headline: '별의 **색**과 표면 온도', steps: [
      '표면 온도가 높은 별은 파란색, 낮은 별은 붉은색으로 보여요.',
      '파랑 → 청백 → 흰색 → 노랑 → 주황 → 빨강 순으로 온도가 낮아져요.',
      '태양은 표면 온도 약 6000 °C인 노란색 별이에요.',
    ], terms: ['표면 온도', '별의 색']),
    StudyScreen(image: _gal, tag: StudyTag.term, headline: '**우리은하**와 **팽창하는 우주**', steps: [
      '**우리은하**: 태양계가 속한 막대 나선 모양의 은하 — 은하수는 그 단면',
      '**성운**: 가스와 먼지 구름 · **성단**: 별이 무리 지은 집단',
      '멀리 있는 은하일수록 더 빨리 멀어져요 — 우주는 **팽창**하고 있어요.',
      '우주 망원경과 탐사선으로 우주를 탐사하고, 인공위성은 생활에도 쓰여요.',
    ], terms: ['우리은하', '성운', '성단', '우주 팽창']),
  ],
  dialogue: const [
    DialogueTurn(image: _str, ask: '연주 시차가 큰 별은?', choices: ['가까운 별', '먼 별', '큰 별'], correct: 0,
        hints: {1: '멀수록 위치 변화가 작게 보여요.', 2: '크기와는 관계없어요.'}, right: '맞아요! **가까운 별**일수록 연주 시차가 커요.'),
    DialogueTurn(image: _str, ask: '같은 별을 2배 먼 곳에서 보면 밝기는?', choices: ['2분의 1', '4분의 1', '그대로'], correct: 1,
        hints: {0: '빛은 넓이로 퍼져요 — 거리의 제곱이에요.', 2: '멀어지면 어두워져요.'}, right: '정답! 2 × 2 = 4 → **4분의 1**로 어두워져요.'),
    DialogueTurn(image: _str, ask: '표면 온도가 가장 높은 별의 색은?', choices: ['파란색', '노란색', '붉은색'], correct: 0,
        hints: {1: '노란색은 태양 정도예요.', 2: '붉은 별은 온도가 낮아요.'}, right: '맞아요! **파란색** 별이 가장 뜨거워요.'),
    DialogueTurn(image: _gal, ask: '플레이아데스처럼 별이 모여 있는 집단은?', choices: ['성단', '성운', '행성'], correct: 0,
        hints: {1: '성운은 가스와 먼지 구름이에요.', 2: '행성은 별 주위를 도는 천체예요.'}, right: '정답! 별들의 무리는 **성단**이에요.'),
    DialogueTurn(image: _gal, ask: '멀리 있는 은하일수록 더 빨리 멀어지는 것은 무엇을 뜻할까요?', choices: ['우주가 팽창한다', '우주가 줄어든다', '은하가 멈춰 있다'], correct: 0,
        hints: {1: '은하들이 서로 멀어지고 있어요.', 2: '은하들은 움직이고 있어요.'}, right: '맞아요! **우주가 팽창**하고 있다는 증거예요.'),
  ],
  steps: [
    StepSpec(
      title: '연주 시차와 별까지의 거리',
      kind: '표 자료 · 연주 시차',
      icon: Icons.table_chart_rounded,
      hint: '거리(pc) = 1 ÷ 연주 시차(″) — 연주 시차가 작을수록 멀어요.',
      talks: [
        DataTalk(
          lead: '**연주 시차**는 지구가 공전할 때 별이 움직여 보이는 각의 절반이에요. 가까운 별일수록 크게 움직여 보여요.',
          materials: [TableSpec(_pxRows(0, 3, 0))],
          ask: '연주 시차가 0.1″인 별 B까지의 거리는?',
          choices: const ['1 pc', '10 pc', '100 pc'],
          correct: 1,
          hints: const {0: '1 ÷ 0.1을 계산해요.', 2: '0.01″일 때가 100 pc예요.'},
          explain: '1 ÷ 0.1 = **10 pc**',
          keyPoint: '거리(pc) = 1 ÷ 연주 시차(″)',
        ),
        DataTalk(
          lead: '별까지의 거리(pc)는 **1 ÷ 연주 시차(″)**로 구해요. 연주 시차가 작을수록 거리는 어떻게 될까요?',
          materials: [TableSpec(_pxRows(0, 3, 0, answer: true), hiRows: {2: _hi})],
          ask: '더 멀리 있는 별은?',
          choices: const ['A', 'B'],
          correct: 1,
          hints: const {0: 'A는 2 pc, B는 10 pc예요.'},
          explain: '연주 시차가 더 작은 **B**가 더 멀어요 (10 pc).',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('i', [0, 1, 2, 3]), ParamRange('j', [1, 2, 3, 4]), ParamRange('q', [0, 1, 2])],
        defaults: const {'i': 0, 'j': 3, 'q': 0},
        valid: (p) {
          final i = p['i']!, j = p['j']!;
          if (i >= j) return false;
          return p['q'] != 1 || _pc[j] % _pc[i] == 0;
        },
        build: (p) {
          final i = p['i']!, j = p['j']!, q = p['q']!, da = _pc[i], db = _pc[j];
          final ans = switch (q) { 0 => db, 1 => db ~/ da, _ => db - da };
          return PracticeInstance(
            stem: switch (q) {
              0 => '표는 두 별 A, B의 연주 시차이다. 별 **B**까지의 거리는 몇 pc인가?',
              1 => '표는 두 별 A, B의 연주 시차이다. 별 B까지의 거리는 별 A까지의 거리의 몇 배인가?',
              _ => '표는 두 별 A, B의 연주 시차이다. 별 B는 별 A보다 몇 pc 더 먼가?',
            },
            questionMaterials: [TableSpec(_pxRows(i, j, q))],
            solutionMaterials: [TableSpec(_pxRows(i, j, q, answer: true), hiRows: {2: _hi}, caption: '해설: 거리 = 1 ÷ 연주 시차')],
            correct: ans,
            distractors: switch (q) { 0 => [da, db * 10, db ~/ 2 > 0 ? db ~/ 2 : 3], 1 => [ans + 1, ans * 2, db - da], _ => [db, da + db, db ~/ da + 1] },
            fillStep: q == 1 ? 1 : (q == 0 ? 1 : 2),
            unit: q == 1 ? '배' : 'pc',
            solution: [
              SolStep('A: 1 ÷ ${_px[i]} = $da pc, B: 1 ÷ ${_px[j]} = $db pc'),
              SolStep(switch (q) { 0 => 'B까지의 거리 = **$db pc**', 1 => '$db ÷ $da = **$ans배**', _ => '$db − $da = **$ans pc**' }),
            ],
            trap: '연주 시차가 클수록 가까워요 — 연주 시차 값을 거리처럼 비교하지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '은하의 거리와 후퇴 속력',
      kind: '선그래프 · 우주 팽창',
      icon: Icons.show_chart_rounded,
      hint: '거리가 2배면 멀어지는 속력도 2배 — 원점을 지나는 직선이에요.',
      talks: [
        DataTalk(
          lead: '그래프는 은하까지의 거리와 은하가 멀어지는 속력이에요. 원점을 지나는 직선이면 두 값이 **비례**해요.',
          materials: [_hubGraph(2)],
          ask: '먼 은하일수록 멀어지는 속력은?',
          choices: const ['빨라요', '느려요', '같아요'],
          correct: 0,
          hints: const {1: '그래프가 오른쪽 위로 올라가요.', 2: '거리마다 값이 달라요.'},
          explain: '거리에 비례해 **빨라져요** — 우주가 팽창한다는 증거(허블 법칙)!',
        ),
        DataTalk(
          lead: '비례하면 거리가 몇 배가 될 때 멀어지는 속력도 **같은 배수**로 커져요. 이것이 허블 법칙이에요.',
          materials: [_hubGraph(2, at: 8)],
          ask: '8억 광년 떨어진 은하는 1초에 몇 km씩 멀어질까요?',
          choices: const ['8000 km', '16000 km', '24000 km'],
          correct: 1,
          hints: const {0: '8은 거리 값이에요.', 2: '그래프에서 8억 광년 위의 점을 읽어요.'},
          explain: '8억 광년 → 16천 km = **1만 6천 km** — 1초에!',
          keyPoint: '멀어지는 속력은 거리에 비례',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('h', [2, 3]), ParamRange('d', [5, 10, 6]), ParamRange('q', [0, 1])],
        defaults: const {'h': 2, 'd': 10, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final h = p['h']!, d = p['d']!, q = p['q']!, v = h * d;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 은하까지의 거리와 1초에 멀어지는 거리이다. **$d억 광년** 떨어진 은하는 1초에 몇 천 km씩 멀어지는가?'
                : '그래프는 은하까지의 거리와 1초에 멀어지는 거리이다. 1초에 **$v천 km**씩 멀어지는 은하까지의 거리는 몇 억 광년인가?',
            questionMaterials: [_hubGraph(h)],
            solutionMaterials: [_hubGraph(h, at: d)],
            correct: q == 0 ? v : d,
            distractors: q == 0 ? [d, v + h, h * (d + 2)] : [v, d + 2, d - 2],
            fillStep: q == 0 ? h : 1,
            unit: q == 0 ? '천 km' : '억 광년',
            solution: [
              SolStep('그래프에서 4억 광년마다 ${4 * h}천 km씩 늘어요 → 1억 광년마다 $h천 km'),
              q == 0 ? SolStep('$d × $h = **$v천 km**') : SolStep('$v ÷ $h = **$d억 광년**'),
            ],
            trap: '눈금에 없는 값은 비례 관계로 구해요. 거리와 속력 축을 바꿔 읽지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '거리에 따른 별의 밝기',
      kind: '막대그래프 · 별의 밝기',
      icon: Icons.bar_chart_rounded,
      hint: '거리가 k배가 되면 밝기는 (k × k)분의 1이 돼요.',
      talks: [
        DataTalk(
          lead: '같은 밝기의 별도 멀어질수록 빛이 넓게 퍼져 **어둡게** 보여요. 막대는 거리별로 보이는 밝기예요.',
          materials: [_brBars()],
          ask: '거리가 2배가 되면 밝기는 몇 분의 1이 될까요?',
          choices: const ['2분의 1', '4분의 1', '8분의 1'],
          correct: 1,
          hints: const {0: '36이 18이 아니라 9가 되었어요.', 2: '36 ÷ 9를 계산해요.'},
          explain: '36 → 9, **4분의 1** = 2 × 2분의 1',
          keyPoint: '밝기는 거리의 제곱에 반비례',
        ),
        DataTalk(
          lead: '밝기는 거리 × 거리에 **반비례**해요. 거리가 k배가 되면 밝기는 (k × k)분의 1이 돼요.',
          materials: [_brBars(hi: {0, 2})],
          ask: '거리가 3배일 때 밝기는 처음의 몇 분의 1일까요?',
          choices: const ['3분의 1', '6분의 1', '9분의 1'],
          correct: 2,
          hints: const {0: '36 ÷ 4 = 9배 차이예요.', 1: '거리를 두 번 곱해요: 3 × 3'},
          explain: '36 ÷ 4 = 9 → **9분의 1** (3 × 3 = 9)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 심화형 · 그래프 해석',
        params: const [ParamRange('k', [2, 3, 4, 5, 6, 8, 10]), ParamRange('q', [0, 1])],
        defaults: const {'k': 4, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final k = p['k']!, q = p['q']!, k2 = k * k;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 같은 별을 여러 거리에서 관측한 밝기이다. 이 별까지의 거리가 **$k배**가 되면 처음보다 몇 배 어둡게 보이는가?'
                : '그래프는 같은 별을 여러 거리에서 관측한 밝기이다. 이 별이 처음보다 **$k2배** 어둡게 보였다면 거리는 처음의 몇 배인가?',
            questionMaterials: [_brBars()],
            solutionMaterials: [_brBars(hi: {0, 1})],
            correct: q == 0 ? k2 : k,
            distractors: q == 0 ? [k, 2 * k, k2 + k] : [k2, k2 ~/ 2, k + 1],
            fillStep: q == 0 ? k : 1,
            unit: '배',
            solution: [
              SolStep('그래프: 거리 2배 → 36에서 9로 4배 어두워짐 (2 × 2)'),
              q == 0 ? SolStep('거리 $k배 → $k × $k = **$k2배** 어두워져 **$k2분의 1**') : SolStep('$k2 = $k × $k → 거리는 **$k배**'),
            ],
            trap: '밝기는 거리에 그냥 반비례하지 않아요 — 거리를 **두 번** 곱해요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '별의 색 온도계',
      guide: '별의 표면 온도를 바꿔 봐요. 온도에 따라 별의 색이 어떻게 달라질까요?',
      varLabel: '표면 온도 (천 °C)',
      unit: '천 °C',
      min: 3,
      max: 30,
      step: 1,
      zones: const [
        LabZone('붉은색', 3, 4, Color(0xFFE5715A), '가장 차가운 별 — 베텔게우스, 안타레스'),
        LabZone('주황색', 4, 5, Color(0xFFF2A35E), '알데바란처럼 주황빛으로 보여요.'),
        LabZone('노란색', 5, 7, Color(0xFFF5DA6B), '태양(약 6천 °C)이 여기에 속해요.'),
        LabZone('흰색', 7, 10, Color(0xFFF2F2EA), '시리우스, 베가처럼 하얗게 빛나요.'),
        LabZone('청백색', 10, 20, Color(0xFFC6DDF5), '리겔, 스피카처럼 푸르스름해요.'),
        LabZone('파란색', 20, 30.01, Color(0xFF8FB8F0), '가장 뜨거운 별 — 수명이 짧아요.'),
      ],
      readouts: [LabReadout('태양과 비교 (배)', '배', (x) => x / 6, 5)],
      missions: [
        LabMission('태양의 색 찾기 (6천 °C)', (x, s) => x.round() == 6),
        LabMission('여섯 가지 색 모두 보기', (x, s) => s.length >= 6),
      ],
    ),
    const SortSpec(
      title: '성운 · 성단 · 은하 분류 놀이',
      guide: '천체 카드를 골라 성운, 성단, 은하로 나눠 봐요!',
      bins: ['성운', '성단', '은하'],
      items: [
        SortItem('오리온 대성운', 0, '빛나는 가스와 먼지 구름 — 별이 태어나는 곳이에요.'),
        SortItem('말머리 성운', 0, '빛을 가리는 어두운 먼지 구름이에요.'),
        SortItem('게 성운', 0, '폭발한 별이 남긴 가스 구름이에요.'),
        SortItem('플레이아데스', 1, '젊은 별 수백 개가 모인 산개 성단이에요.'),
        SortItem('M13', 1, '늙은 별 수십만 개가 공 모양으로 모인 구상 성단이에요.'),
        SortItem('우리은하', 2, '태양계가 속한 막대 나선 은하예요.'),
        SortItem('안드로메다', 2, '맨눈으로 보이는 가장 먼 은하 중 하나예요.'),
        SortItem('마젤란은하', 2, '남반구에서 보이는 우리은하의 이웃 은하예요.'),
      ],
    ),
  ],
  deepTitle: '지구과학 맛보기 · H-R도와 별의 일생',
  deep: const [
    DeepScreen(
      image: _gal,
      headline: '고등 **지구과학**에서는 별의 온도와 밝기로 별의 일생을 읽어요.',
      cards: [
        ('H-R도', '가로축은 표면 온도, 세로축은 광도 — 대부분의 별은 주계열성 띠에 놓여요.'),
        ('별의 일생', '성운에서 태어나 주계열성 → 거성 → 백색 왜성 또는 초신성 폭발로 마무리돼요.'),
      ],
      ask: '별이 태어나는 곳은?',
      choices: ['성운', '백색 왜성', '블랙홀'],
      correct: 0,
      answerNote: '맞아요! 가스와 먼지가 모인 **성운**에서 별이 태어나요.',
    ),
  ],
  mathStyle: g2u15MathStyle,
);
