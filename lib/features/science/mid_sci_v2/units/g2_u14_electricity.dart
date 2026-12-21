// 과학 2 · (14) 전기와 자기 (9과14-01~04) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g2u14_math/g2u14_math.dart';

const _sta = StudyImage('assets/images/mid_science/v2/msci_g2u14_static.webp', '풍선에 붙어 올라간 머리카락, 털과 막대, 검전기');
const _cir = StudyImage('assets/images/mid_science/v2/msci_g2u14_circuit.webp', '전지 · 전구 · 스위치가 연결된 회로와 전자석, 나침반');
const _hi = Color(0xFF2F6FDE);

// Step 1: 니크롬선 하나에 걸린 전압과 전류 (옴의 법칙)
List<List<String>> _ohmRows(int r, int v2, int q, {bool answer = false}) => [
      ['전압 (V)', '2', '4', '6', '$v2'],
      ['전류 (mA)', '${2000 ~/ r}', '${4000 ~/ r}', '${6000 ~/ r}', q == 1 && !answer ? '?' : '${v2 * 1000 ~/ r}'],
    ];

// Step 2: 두 니크롬선 A, B의 전압-전류 그래프
GraphSpec _ivGraph(int ra, int rb, {double? at}) => GraphSpec(
      tMax: 12,
      vMax: 600,
      tStep: 2,
      vStep: 50,
      xTitle: '전압 (V)',
      yTitle: '전류 (mA)',
      shapes: [
        GLine([(0, 0), (12, 12000 / ra)], const Color(0xFF2F6FDE)),
        GLine([(0, 0), (12, 12000 / rb)], const Color(0xFFD9822B)),
        GDots([(6, 6000 / ra), (12, 12000 / ra)], const Color(0xFF1D4FA8)),
        GDots([(6, 6000 / rb), (12, 12000 / rb)], const Color(0xFFA85E14)),
        if (at != null) GLine([(at, 0), (at, at * 1000 / ra)], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: at == null
          ? const []
          : [
              GLabel(at, at * 1000 / ra, 'A ${(at * 1000 / ra).round()} mA', color: const Color(0xFF2F6FDE), anchor: Alignment.bottomRight),
              GLabel(at, at * 1000 / rb, 'B ${(at * 1000 / rb).round()} mA', color: const Color(0xFFD9822B), anchor: Alignment.topLeft),
            ],
      caption: '파란색 선: 니크롬선 A · 주황색 선: 니크롬선 B',
    );

// Step 3: 전기 기구의 소비 전력
const _dev = ['LED 전등', '선풍기', 'TV', '컴퓨터'];
const _w = [10, 40, 120, 200];
BarSpec _wBars({Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem(_dev[i], _w[i].toDouble())],
      yMax: 240,
      yStep: 40,
      yTitle: '소비 전력 (W)',
      hi: hi,
      caption: '가정용 전기 기구의 소비 전력 (어림값)',
    );

final g2u14 = UnitSpec(
  area: SciArea.physics,
  badge: '중과 (14)',
  book: '과학 2',
  title: '전기와 자기',
  standards: const ['9과14-01', '9과14-02', '9과14-03', '9과14-04'],
  study: const [
    StudyScreen(image: _sta, tag: StudyTag.example, headline: '풍선을 문지르면 머리카락이 쭈뼛!', steps: [
      '풍선을 머리카락에 문지르면 머리카락이 풍선에 달라붙어요.',
      '겨울에 문손잡이를 잡으면 따끔해요.',
      '보이지 않는 무엇이 끌어당기는 걸까요?',
    ]),
    StudyScreen(image: _sta, tag: StudyTag.principle, headline: '**마찰 전기**와 정전기 유도', steps: [
      '두 물체를 문지르면 전자가 이동해 한쪽은 (+), 한쪽은 (−)전하를 띠어요 — **마찰 전기**',
      '다른 전하끼리는 끌어당기고(인력), 같은 전하끼리는 밀어내요(척력).',
      '**정전기 유도**: 대전체를 가까이 하면 금속 속 전자가 이동해요 — 검전기의 원리',
    ], terms: ['마찰 전기', '정전기 유도', '검전기']),
    StudyScreen(image: _cir, tag: StudyTag.principle, headline: '전류 · 전압 · 저항: **옴의 법칙**', steps: [
      '**전류**는 전하의 흐름이에요. 1초에 단면을 통과하는 전하량으로 전류의 세기(A)를 나타내요.',
      '**전압**(V)은 두 지점 사이의 전위차예요. 1 V는 전하 1 C당 에너지 차이가 1 J라는 뜻이에요.',
      '**저항**: 전류의 흐름을 방해하는 정도 (Ω)',
      '**옴의 법칙**: 온도 등이 일정해 저항 R이 변하지 않는 저항기에서는 I = V ÷ R이에요. 3 Ω에 3 V를 걸면 1 A, 6 V를 걸면 2 A가 흘러요.',
    ], terms: ['전류', '전압', '저항', '옴의 법칙']),
    StudyScreen(image: _cir, tag: StudyTag.principle, headline: '저항의 **직렬연결**과 **병렬연결**', steps: [
      '전구 하나를 빼도 다른 전구가 켜졌던 회로를 기억하나요? 이번에는 저항 두 개를 연결해 전압과 전류를 비교해 봐요.',
      '직렬로 이으면 전류가 지나는 길이 하나예요. 두 저항에 같은 세기의 전류가 흐르고, 전체 저항은 두 저항의 합이에요.',
      '병렬로 이으면 각 저항의 양 끝이 같은 두 지점에 연결돼요. 두 지점의 전위차가 같으므로 각 저항에 걸리는 전압도 같아요.',
      '가상 전원은 6 V예요. 3 Ω과 6 Ω을 병렬로 이으면 각각 6 ÷ 3 = 2 A, 6 ÷ 6 = 1 A가 흘러요. 전압이 같아도 전류는 다를 수 있어요.',
    ], terms: ['직렬연결', '병렬연결']),
    StudyScreen(image: _cir, tag: StudyTag.term, headline: '**전력**과 **전력량**', steps: [
      '**전력**은 단위 시간에 사용하는 전기 에너지예요. 1 W는 1초에 1 J를 쓰는 경우예요. 같은 시간 동안에는 전력이 큰 기구가 에너지를 더 많이 써요.',
      '**전력량** = 전력 × 사용 시간 (Wh)',
      '예를 들어 100 W를 1시간, 50 W를 3시간 쓰면 어느 쪽이 더 많이 쓸까요? 100 Wh와 150 Wh이므로 두 번째예요.',
      '전기 에너지는 빛 · 열 · 소리 · 운동 에너지로 바뀌어 쓰여요.',
    ], terms: ['전력', '전력량']),
    StudyScreen(image: _cir, tag: StudyTag.principle, headline: '전류가 만드는 **자기장**', steps: [
      '전류가 흐르는 도선 주위에는 **자기장**이 생겨 나침반 바늘이 움직여요.',
      '코일에 철심을 넣고 전류를 흘리면 **전자석** — 전류를 끊으면 자석이 사라져요.',
      '자기장 속 도선은 힘을 받아요 — 이 힘으로 **전동기**가 돌아가요.',
    ], terms: ['자기장', '전자석', '전동기']),
  ],
  dialogue: const [
    DialogueTurn(image: _sta, ask: '(−)전하를 띤 풍선과 (+)전하를 띤 머리카락 사이에 작용하는 힘은?', choices: ['끌어당기는 힘', '밀어내는 힘', '힘이 없어요'], correct: 0,
        hints: {1: '같은 전하끼리 밀어내요.', 2: '전하를 띤 물체 사이에는 전기력이 있어요.'}, right: '맞아요! 다른 전하끼리는 **끌어당겨요**.'),
    DialogueTurn(image: _cir, ask: '저항이 같을 때 전압을 2배로 하면 전류는?', choices: ['절반', '그대로', '2배'], correct: 2,
        hints: {0: '전압이 클수록 전류가 세져요.', 1: '전류 = 전압 ÷ 저항이에요.'}, right: '정답! 전류는 전압에 **비례**해요.'),
    DialogueTurn(image: _cir, ask: '가정의 전기 기구들은 어떻게 연결되어 있을까요?', choices: ['병렬연결', '직렬연결'], correct: 0,
        hints: {1: '직렬이면 하나를 끄면 모두 꺼져요.'}, right: '맞아요! **병렬연결**이라 각각 켜고 끌 수 있어요.'),
    DialogueTurn(image: _cir, ask: '100 W 전등을 2시간 켜 두면 전력량은?', choices: ['50 Wh', '102 Wh', '200 Wh'], correct: 2,
        hints: {0: '나누지 말고 곱해요.', 1: '더하지 말고 곱해요.'}, right: '정답! 100 × 2 = **200 Wh**'),
    DialogueTurn(image: _cir, ask: '전자석의 자기장을 더 세게 하려면?', choices: ['전류를 세게 한다', '철심을 뺀다', '코일 감은 수를 줄인다'], correct: 0,
        hints: {1: '철심이 자기장을 강하게 해요.', 2: '많이 감을수록 세져요.'}, right: '맞아요! **전류**를 세게 하거나 코일을 많이 감아요.'),
  ],
  steps: [
    StepSpec(
      title: '전압과 전류의 관계',
      kind: '표 자료 · 옴의 법칙',
      icon: Icons.table_chart_rounded,
      hint: '전류는 전압에 비례해요. 저항 = 전압 ÷ 전류 (1 A = 1000 mA)',
      talks: [
        DataTalk(
          lead: '같은 니크롬선에 걸어 준 전압을 바꾸면 흐르는 전류도 변해요. 전류가 전압에 **비례**하는지 표에서 확인해요.',
          materials: [TableSpec(_ohmRows(20, 10, 0))],
          ask: '전압이 2 V에서 4 V로 2배가 되면 전류는?',
          choices: const ['절반', '2배', '4배'],
          correct: 1,
          hints: const {0: '100 mA → 200 mA로 변했어요.', 2: '전류도 전압과 같은 비율로 변해요.'},
          explain: '100 mA → 200 mA, 전류는 전압에 **비례**해요.',
        ),
        DataTalk(
          lead: '**저항**은 전압을 전류로 나눈 값이에요. 전류가 mA로 적혀 있으면 1000으로 나누어 A로 바꾼 뒤 계산해요.',
          materials: [TableSpec(_ohmRows(20, 10, 0), hiRows: {1: _hi})],
          ask: '이 니크롬선의 저항은?',
          choices: const ['20 Ω', '50 Ω', '100 Ω'],
          correct: 0,
          hints: const {1: '전압을 A 단위 전류로 나눠요: 2 V ÷ 0.1 A', 2: '100은 mA 값이에요.'},
          explain: '2 V ÷ 0.1 A(100 mA) = **20 Ω**',
          keyPoint: '저항 = 전압 ÷ 전류(A)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('r', [10, 20, 25, 40, 50]), ParamRange('v', [10, 12]), ParamRange('q', [0, 1])],
        defaults: const {'r': 20, 'v': 12, 'q': 1},
        valid: (p) => p['q'] == 1 || p['v'] == 10,
        build: (p) {
          final r = p['r']!, v = p['v']!, q = p['q']!, i1 = 2000 ~/ r, iv = v * 1000 ~/ r;
          return PracticeInstance(
            stem: q == 0 ? '표는 니크롬선 하나에 걸린 전압과 전류이다. 이 니크롬선의 저항은 몇 Ω인가?' : '표는 니크롬선 하나에 걸린 전압과 전류이다. 전압이 **$v V**일 때 전류는 몇 mA인가?',
            questionMaterials: [TableSpec(_ohmRows(r, v, q))],
            solutionMaterials: [TableSpec(_ohmRows(r, v, q, answer: true), hiRows: {1: _hi}, caption: '해설: 전류는 전압에 비례')],
            correct: q == 0 ? r : iv,
            distractors: q == 0 ? [i1, 2 * r, r ~/ 2] : [iv ~/ 2, i1 * (v - 2), 6000 ~/ r + i1],
            fillStep: q == 0 ? 5 : i1,
            unit: q == 0 ? 'Ω' : 'mA',
            solution: q == 0
                ? [SolStep('2 V일 때 $i1 mA = ${_fmtA(i1)} A'), SolStep('저항 = 2 ÷ ${_fmtA(i1)} = **$r Ω**')]
                : [SolStep('전압 2 V마다 $i1 mA씩 늘어요 (비례).'), SolStep('$v V는 2 V의 ${v ~/ 2}배 → $i1 × ${v ~/ 2} = **$iv mA**')],
            trap: q == 0 ? 'mA를 그대로 나누지 않기 — A로 바꿔요 (1000 mA = 1 A).' : '전압이 늘어난 만큼 전류도 같은 비율로 늘어요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '두 니크롬선의 저항 비교',
      kind: '선그래프 · 전압과 전류',
      icon: Icons.show_chart_rounded,
      hint: '같은 전압에서 전류가 작은 쪽이 저항이 커요. 저항 = 전압 ÷ 전류(A)',
      talks: [
        DataTalk(
          lead: '두 선은 니크롬선 A와 B의 전압-전류 그래프예요. 같은 전압에서 전류가 **작게** 흐르는 쪽이 전류를 더 방해해요.',
          materials: [_ivGraph(20, 40)],
          ask: '저항이 더 큰 니크롬선은?',
          choices: const ['A', 'B'],
          correct: 1,
          hints: const {0: '같은 전압에서 A에 전류가 더 많이 흘러요.'},
          explain: '같은 전압에서 전류가 적은 **B**가 전류를 더 많이 방해해요.',
        ),
        DataTalk(
          lead: '저항은 **전압 ÷ 전류(A)**예요. 그래프에서 한 전압을 정해 그때의 전류를 읽어 계산해요.',
          materials: [_ivGraph(20, 40, at: 6)],
          ask: '6 V일 때 B에 흐르는 전류 150 mA로 구한 B의 저항은?',
          choices: const ['20 Ω', '40 Ω', '150 Ω'],
          correct: 1,
          hints: const {0: '20 Ω은 A의 저항이에요.', 2: '150은 전류(mA) 값이에요.'},
          explain: '6 V ÷ 0.15 A = **40 Ω**',
          keyPoint: '그래프의 기울기가 작을수록 저항이 커요',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('a', [20, 30, 40]), ParamRange('b', [30, 40, 60]), ParamRange('q', [0, 1, 2])],
        defaults: const {'a': 20, 'b': 40, 'q': 2},
        valid: (p) => p['a']! < p['b']!,
        build: (p) {
          final a = p['a']!, b = p['b']!, q = p['q']!, ia = 6000 ~/ a, ib = 6000 ~/ b;
          return PracticeInstance(
            stem: switch (q) {
              0 => '그래프는 니크롬선 A, B에 걸린 전압과 전류이다. **A**의 저항은 몇 Ω인가?',
              1 => '그래프는 니크롬선 A, B에 걸린 전압과 전류이다. **B**의 저항은 몇 Ω인가?',
              _ => '그래프는 니크롬선 A, B에 걸린 전압과 전류이다. 6 V일 때 A에 흐르는 전류는 B보다 몇 mA 많은가?',
            },
            questionMaterials: [_ivGraph(a, b)],
            solutionMaterials: [_ivGraph(a, b, at: 6)],
            correct: switch (q) { 0 => a, 1 => b, _ => ia - ib },
            distractors: switch (q) { 0 => [b, ia, a * 2], 1 => [a, ib, b * 2], _ => [ia, ib, ia + ib] },
            fillStep: q < 2 ? 10 : 50,
            unit: q < 2 ? 'Ω' : 'mA',
            solution: switch (q) {
              0 => [SolStep('6 V일 때 A: $ia mA = ${_fmtA(ia)} A'), SolStep('6 ÷ ${_fmtA(ia)} = **$a Ω**')],
              1 => [SolStep('6 V일 때 B: $ib mA = ${_fmtA(ib)} A'), SolStep('6 ÷ ${_fmtA(ib)} = **$b Ω**')],
              _ => [SolStep('6 V일 때 A $ia mA, B $ib mA'), SolStep('$ia − $ib = **${ia - ib} mA**')],
            },
            trap: q < 2 ? '선의 색(A 파랑, B 주황)을 확인하고, mA를 A로 바꿔 나눠요.' : '두 선의 같은 전압(6 V)에서 값을 읽어요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '소비 전력과 전력량',
      kind: '막대그래프 · 전기 에너지',
      icon: Icons.bar_chart_rounded,
      hint: '전력량(Wh) = 소비 전력(W) × 사용 시간(시간)',
      talks: [
        DataTalk(
          lead: '**소비 전력**(W)은 1초 동안 쓰는 전기 에너지예요. 막대가 높을수록 같은 시간에 에너지를 많이 써요.',
          materials: [_wBars()],
          ask: '1시간 동안 전기 에너지를 가장 많이 쓰는 기구는?',
          choices: const ['LED 전등', '선풍기', '컴퓨터'],
          correct: 2,
          hints: const {0: 'LED 전등은 10 W로 가장 적어요.', 1: '선풍기는 40 W예요.'},
          explain: '소비 전력이 가장 큰 **컴퓨터**(200 W)가 같은 시간 동안 가장 많이 써요.',
        ),
        DataTalk(
          lead: '**전력량**(Wh)은 소비 전력에 **사용 시간**을 곱한 값이에요. 막대에서 기구의 소비 전력을 먼저 읽어요.',
          materials: [_wBars(hi: {1})],
          ask: '선풍기를 3시간 켜면 전력량은?',
          choices: const ['43 Wh', '120 Wh', '240 Wh'],
          correct: 1,
          hints: const {0: '더하지 말고 곱해요.', 2: '3시간이에요.'},
          explain: '40 W × 3시간 = **120 Wh**',
          keyPoint: '전력량 = 전력 × 시간',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 그래프 해석',
        params: const [ParamRange('x', [0, 1, 2, 3]), ParamRange('y', [0, 1, 2, 3]), ParamRange('q', [0, 1])],
        defaults: const {'x': 3, 'y': 1, 'q': 0},
        valid: (p) {
          final x = p['x']!, y = p['y']!;
          return p['q'] == 0 ? (x > y && _w[x] % _w[y] == 0) : y < 3;
        },
        build: (p) {
          final x = p['x']!, y = p['y']!, q = p['q']!;
          if (q == 0) {
            final k = _w[x] ~/ _w[y];
            return PracticeInstance(
              stem: '그래프는 전기 기구의 소비 전력이다. 같은 시간 동안 **${_dev[x]}**는 **${_dev[y]}**보다 전기 에너지를 몇 배 쓰는가?',
              questionMaterials: [_wBars()],
              solutionMaterials: [_wBars(hi: {x, y})],
              correct: k,
              distractors: [k + 1, k * 2, _w[x] - _w[y]],
              fillStep: 1,
              unit: '배',
              solution: [SolStep('${_dev[x]} ${_w[x]} W, ${_dev[y]} ${_w[y]} W'), SolStep('${_w[x]} ÷ ${_w[y]} = **$k배**')],
              trap: '두 값의 차(${_w[x] - _w[y]})가 아니라 몇 배인지 물었어요.',
            );
          }
          final h = const [2, 3, 5][y];
          final ans = _w[x] * h;
          return PracticeInstance(
            stem: '그래프는 전기 기구의 소비 전력이다. **${_dev[x]}**를 **$h시간** 사용했을 때 전력량은 몇 Wh인가?',
            questionMaterials: [_wBars()],
            solutionMaterials: [_wBars(hi: {x})],
            correct: ans,
            distractors: [_w[x] + h, _w[x], _w[x] * (h + 1)],
            fillStep: _w[x],
            unit: 'Wh',
            solution: [SolStep('${_dev[x]}: **${_w[x]} W**'), SolStep('${_w[x]} × $h = **$ans Wh**')],
            trap: '소비 전력과 시간을 더하지 말고 곱해요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '옴의 법칙 실험실',
      guide: '저항이 20 Ω인 니크롬선에 걸린 전압을 바꿔 봐요. 전류는 어떻게 변할까요?',
      varLabel: '전압',
      unit: 'V',
      min: 0,
      max: 12,
      step: 1,
      zones: const [
        LabZone('꺼짐', 0, 1, Color(0xFFD5D8E0), '전압이 없으면 전류가 흐르지 않아요.'),
        LabZone('약하게', 1, 5, Color(0xFFBFD5F2), '전류가 약해 꼬마전구가 희미해요.'),
        LabZone('밝게', 5, 10, Color(0xFF8DB8E8), '전압이 커지는 만큼 전류도 커져요.'),
        LabZone('아주 밝게', 10, 12.01, Color(0xFF5E93D6), '전압이 12 V면 전류는 600 mA — 0 V일 때의 기울기 그대로 늘어요.'),
      ],
      readouts: [LabReadout('전류', 'mA', (x) => 50 * x, 600)],
      missions: [
        LabMission('전류 300 mA 만들기', (x, s) => x.round() == 6),
        LabMission('네 구간 모두 확인하기', (x, s) => s.length >= 4),
      ],
    ),
    const SortSpec(
      title: '직렬 · 병렬 분류 놀이',
      guide: '생활 속 연결 카드를 골라 직렬연결과 병렬연결로 나눠 봐요!',
      bins: ['직렬연결', '병렬연결'],
      items: [
        SortItem('손전등 건전지', 0, '전지를 직렬로 이어 전압을 높여요.'),
        SortItem('퓨즈', 0, '회로에 직렬로 연결해 과전류를 끊어요.'),
        SortItem('전등 스위치', 0, '전등과 직렬로 연결해 켜고 꺼요.'),
        SortItem('두꺼비집 차단기', 0, '집 전체 회로와 직렬로 연결돼요.'),
        SortItem('멀티탭 콘센트', 1, '각 기구에 같은 전압이 걸려요.'),
        SortItem('집 안 전등들', 1, '하나가 꺼져도 다른 전등은 켜져요.'),
        SortItem('가로등', 1, '하나가 고장 나도 나머지는 켜져요.'),
        SortItem('냉장고와 TV', 1, '따로 켜고 끌 수 있어요.'),
      ],
    ),
  ],
  deepTitle: '물리학 맛보기 · 전자기 유도',
  deep: const [
    DeepScreen(
      image: _cir,
      headline: '고등 **물리학**에서는 자석으로 전기를 만드는 **전자기 유도**를 배워요.',
      cards: [
        ('전자기 유도', '코일 근처에서 자석을 움직이면 코일에 전류가 흘러요.'),
        ('발전기와 무선 충전', '발전소의 발전기, 스마트폰 무선 충전, 교통 카드가 모두 이 원리예요.'),
      ],
      ask: '코일 속에서 자석을 움직일 때 생기는 현상은?',
      choices: ['전류가 흘러요', '코일이 녹아요', '자석이 사라져요'],
      correct: 0,
      answerNote: '맞아요! 자기장이 변하면 코일에 **유도 전류**가 흘러요.',
    ),
  ],
  mathStyle: g2u14MathStyle,
);

String _fmtA(int mA) {
  final s = (mA / 1000).toString();
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}
