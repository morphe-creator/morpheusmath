// 단원 원고: 생명과학Ⅰ · 흥분의 전도와 전달 · 근수축 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(휴지 전위 · 활동 전위 · 근육 원섬유 마디) → ② Step(흥분 도달 표 + 활동 전위 그래프 · 근육 원섬유 마디 표) → ③ 실전 → ④ 확장(시냅스 전달)
import 'kit.dart';

/// 활동 전위 곡선 (시작 t0 ms)
List<P> _apPts(double t0) => [
      (0, -70), (t0, -70), (t0 + .3, -60), (t0 + .6, 0), (t0 + .9, 30), (t0 + 1.2, 10), (t0 + 1.6, -50), (t0 + 2.0, -80), (t0 + 2.6, -76), (t0 + 3.4, -70), (8, -70),
    ];

GraphSpec _ap({bool sol = false, String? caption}) => GraphSpec(
      tMax: 8,
      vMin: -90,
      vMax: 40,
      tStep: 1,
      vStep: 10,
      grid: sol,
      tTicks: const [2, 4, 6],
      vTicks: const [-70, 0, 30],
      vTitle: '막전위 (mV)',
      tTitle: '시간 (ms)',
      shapes: [
        GLine(_apPts(2), kGreen, w: 3.6),
        if (sol) GLine([(2.3, -60), (2.9, 30)], kRed, w: 2, dashed: true),
        if (sol) GLine([(3.2, 10), (4.0, -80)], kBlue, w: 2, dashed: true),
      ],
      labels: sol
          ? [
              GLabel(1.9, 18, '탈분극 : ${ion('Na', '+')} 유입', color: kRed, boxed: true, size: 13, anchor: Alignment.centerRight),
              GLabel(4.3, -25, '재분극 : ${ion('K', '+')} 유출', color: kBlue, boxed: true, size: 13, anchor: Alignment.centerLeft),
            ]
          : const [],
      caption: caption ?? '한 지점의 막전위 변화',
    );

/// 흥분 도달 표: 속도 v (cm/ms), 도달 시간 t1, t2, t3
TableSpec _arrive(int v, int t1, int t2, int t3, {bool sol = false}) => TableSpec([
      const ['지점', '자극점에서 거리 (cm)', '흥분 도달 시간 (ms)'],
      ['P', '${v * t1}', '$t1'],
      ['Q', '${v * t2}', '$t2'],
      ['R', '${v * t3}', sol ? '$t3' : '?'],
    ], colFlex: const [2, 5, 5], hiRows: sol ? const {3: kGreen} : const {}, caption: sol ? '전도 속도 = 거리 ÷ 시간 = $v cm/ms' : '한 뉴런의 축삭 돌기 (자극 시각 = 0 ms)');

/// 근육 원섬유 마디: t1 의 X 길이 x1, t2 의 X 길이 x2 (nm). A대 1600, 액틴 한쪽 1000
TableSpec _sarc(int x1, int x2, {int? ask, bool sol = false}) {
  String c(int v, int col) => !sol && ask == col ? '?' : '$v';
  return TableSpec([
    const ['시점', 'X', 'A대', 'I대', 'H대'],
    [t1Label, '$x1', '1600', '${x1 - 1600}', '${x1 - 2000}'],
    [t2Label, '$x2', '1600', c(x2 - 1600, 0), c(x2 - 2000, 1)],
  ], colFlex: const [3, 3, 3, 3, 3], hiRows: sol ? const {2: kGreen} : const {}, caption: '길이 (nm) · 액틴 필라멘트 한 가닥 1000 nm');
}

const t1Label = r'$t_{1}$', t2Label = r'$t_{2}$';

BarSpec _parts(int x, {bool sol = false}) => BarSpec([
      BarItem('X', x / 100, color: kGreen),
      BarItem('A대', 16, color: kTeal),
      BarItem('I대', (x - 1600) / 100, color: kOrange),
      BarItem('H대', (x - 2000) / 100, color: kPurple),
    ], yMax: 34, yStep: 4, yTitle: '길이 (× 100 nm)', hi: sol ? const {2, 3} : const {}, caption: '수축할수록 X · I대 · H대만 짧아져요');

final neuronMuscleUnit = UnitSpec(
  area: SciArea.life,
  badge: '생명1-02',
  title: '흥분의 전도와 전달 · 근수축',
  conceptTitle: '개념 · 전기 신호와 근육',
  conceptHint: '뉴런의 막전위가 바뀌며 흥분이 전도되고, 근육은 필라멘트가 미끄러지며 수축해요.',
  deepLabel: '생명과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.sports_rounded, '스타디움 파도타기\n자리에서 일어났다 앉기'), (Icons.bolt_rounded, '뉴런의 흥분\n막전위가 차례로 뒤집힘'), (Icons.fitness_center_rounded, '팔 굽히기\n근육 원섬유 마디 짧아짐')], caption: '신호는 이웃으로 전달돼요')],
      explain: '야구장 파도타기에서 관중은 제자리에서 일어났다 앉을 뿐인데, 파도는 경기장을 한 바퀴 돌아요. 뉴런의 흥분도 똑같아요. 축삭의 한 지점에서 ${ion('Na', '+')} 가 들어와 막전위가 **뒤집히면**(활동 전위), 그 전기가 옆 지점을 자극해 같은 일이 **차례로** 일어나요. 이온이 멀리 이동하는 게 아니라 **막전위 변화가 이동**하는 거예요. 이 신호가 근육에 닿으면 근육 원섬유 마디가 짧아지며 수축해요.',
      explainShort: '파도타기처럼 **막전위 변화가 이웃으로** 차례로 번져요 = 흥분 전도.',
      say: '흥분이 전도될 때 ${ion('Na', '+')} 이온이 축삭 끝까지 헤엄쳐 가는 걸까요?',
      sayShort: '흥분 전도 = 이온이 끝까지 이동?',
      reply: '아니요, 각 지점의 막전위 변화가 옆으로 이어져요',
      then: '정확해요! 한 지점에서 막전위가 어떻게 변하는지 그래프로 볼게요.',
    ),
    learnScreen(
      more: true,
      [_ap(sol: true)],
      intro: '휴지 상태 뉴런의 안쪽은 바깥보다 **음(−)** 전하를 띠어요.',
      points: ['휴지 전위 약 −70 mV : ${m(r'\text{Na}^{+}\text{-K}^{+}')} 펌프가 유지', '탈분극 : ${ion('Na', '+')} 통로 열림 → ${ion('Na', '+')} **유입**', '재분극 : ${ion('K', '+')} 통로 열림 → ${ion('K', '+')} **유출**', '전도 속도 = 이동 거리 ÷ 걸린 시간 (말이집 신경이 빠름)'],
      tone: kGreen,
    ),
    learnScreen(
      [_sarc(2800, 2400, sol: true), _parts(2400, sol: true)],
      intro: '근수축은 **액틴**이 **마이오신** 사이로 미끄러져 들어가는 운동이에요.',
      points: ['**A대**(마이오신 길이)는 수축해도 **일정**', 'X(마디) = A대 + I대, H대 = X − 2 × 액틴', '수축하면 X · I대 · H대가 **같은 만큼** 또는 절반씩 짧아짐', '근수축 에너지는 **ATP** 분해에서 얻어요'],
      tone: kGreen,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.straighten_rounded, 'X 가 400 nm 짧아짐'), (Icons.help_outline_rounded, 'I대 · H대는?')], caption: '같은 양씩 줄어들까?')],
      ask: 'X 가 400 nm 짧아지면 I대와 H대는 각각 얼마나 짧아질까요?',
      reply: 'A대가 그대로이니 I대 400 nm, H대도 400 nm 줄어요',
      confirm: '정답! X = A대 + I대 에서 A대가 일정하니 I대는 X 와 **같은 만큼** 줄어요. H대도 양쪽 액틴이 200 nm 씩 들어와 **400 nm** 줄어요.',
      summary: '${ion('Na', '+')} 유입 → 탈분극 · ${ion('K', '+')} 유출 → 재분극 · A대 일정',
    ),
  ],
  steps: [
    StepSpec(title: '흥분 전도 속도', kind: '흥분 도달 표 + 활동 전위 그래프', icon: Icons.bolt_rounded, hint: '두 지점의 거리 차 ÷ 시간 차로 속도를 구해 다음 지점의 도달 시간을 예측해요.', dialogue: [
      dataExplain(
        [_arrive(2, 1, 3, 5, sol: true), _ap(sol: true)],
        explain: '흥분 전도는 **일정한 속도로 달리는 릴레이**예요. 표에서 P(2 cm)는 1 ms, Q(6 cm)는 3 ms 에 흥분이 도착했으니, 2 ms 동안 4 cm 를 달려 속도는 **2 cm/ms** 예요. 같은 축삭이면 속도가 변하지 않으니 R(10 cm)에는 10 ÷ 2 = **5 ms** 에 도착해요. 그래프는 흥분이 도착한 지점의 막전위가 −70 mV 에서 +30 mV 로 솟았다가 돌아오는 모습이에요. 즉 도달 시간이 늦은 지점일수록 이 그래프가 **오른쪽으로 밀린** 모양이 돼요.',
        explainShort: '(6 − 2) cm ÷ (3 − 1) ms = **2 cm/ms** → R 10 cm 는 **5 ms** 도달.',
        key: ['전도 속도 = 거리 ÷ 시간', '먼 지점 = 그래프가 오른쪽으로 밀림'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_arrive(2, 1, 3, 5, sol: true), _ap(sol: true)],
        ask: '같은 축삭에서 자극점으로부터 **14 cm** 떨어진 지점에는 흥분이 몇 ms 에 도달할까요?',
        askShort: '14 cm 지점의 흥분 도달 시간은?',
        opts: [
          q('5 ms', '5 ms 는 10 cm 지점(R)의 값이에요. 더 먼 지점은 더 늦게 도착해요.', s: 'R 지점의 값이에요'),
          q('7 ms', '정답! 속도가 2 cm/ms 로 일정하니 14 ÷ 2 = **7 ms** 예요. R 보다 4 cm 더 멀어서 2 ms 늦게 도착해요.', ok: true),
          q('14 ms', '14 ms 는 거리를 그대로 시간으로 읽은 값이에요. 속도 2 cm/ms 로 나눠야 해요.', s: '거리 ÷ 속도 를 해요'),
          q('28 ms', '28 ms 는 거리에 속도를 곱한 값이에요. 시간 = 거리 ÷ 속도예요.', s: '곱하지 말고 나눠요'),
        ],
      ),
    ], rule: rule([R('v', 1, 4), R('t1', 1, 3), R('k', 1, 2)], {'v': 2, 't1': 1, 'k': 1}, (p) {
      final v = p['v']!, t1 = p['t1']!, t2 = t1 + 2, t3 = t2 + 2 * p['k']!;
      return pi(
        stem: '표는 한 뉴런의 축삭 돌기에서 자극점으로부터 떨어진 지점에 흥분이 도달한 시간이다. **R 에 흥분이 도달하는 시간**은? (전도 속도는 일정하다.)',
        q: [_arrive(v, t1, t2, t3), _ap()],
        sol: [_arrive(v, t1, t2, t3, sol: true), _ap(sol: true)],
        correct: t3,
        wrong: [v * t3, t2, t3 + 1, t3 * 2],
        fill: 1,
        unit: 'ms',
        bubble: 'P · Q 의 **거리 차 ÷ 시간 차**로 속도를 구하고, R 거리를 속도로 나눠요.',
        steps: ['속도 = (${v * t2} − ${v * t1}) ÷ ($t2 − $t1) = $v cm/ms', 'R : ${v * t3} ÷ $v', '도달 시간 = **$t3 ms**  → 정답'],
        trap: '${v * t3} 은 R 의 **거리(cm)** 예요. 시간은 거리를 속도로 나눠야 해요.',
      );
    })),
    StepSpec(title: '근육 원섬유 마디의 길이', kind: '근육 원섬유 마디 표', icon: Icons.fitness_center_rounded, hint: 'A대는 일정, X = A대 + I대, H대 = X − 2000 nm 를 이용해요.', dialogue: [
      dataExplain(
        [_sarc(3000, 2600, sol: true), _parts(2600, sol: true)],
        explain: '근육 원섬유 마디는 **양쪽에서 미는 미닫이문**과 같아요. 가운데 굵은 마이오신(A대)은 제자리에 있고, 양쪽 Z선에 붙은 가는 액틴이 안쪽으로 **미끄러져** 들어와요. 그래서 수축해도 **A대 1600 nm 는 그대로**이고, X 가 줄어든 만큼 I대도 똑같이 줄어요. 표에서 X 가 3000 → 2600 nm 로 400 nm 줄었으니 I대는 1400 → **1000 nm**, H대는 1000 → **600 nm** 가 돼요. 막대에서 A대만 키가 변하지 않는 것을 확인해 보세요.',
        explainShort: 'A대 일정. X 400 nm 감소 → I대 1000 nm, H대 600 nm (둘 다 400 nm 감소).',
        key: ['X = A대 + I대 (A대 = 1600)', 'H대 = X − 2000'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_sarc(3000, 2600, sol: true), _parts(2600, sol: true)],
        ask: '더 수축해 X 가 **2200 nm** 가 되면 H대의 길이는 몇 nm 일까요?',
        askShort: 'X = 2200 nm 일 때 H대 길이는?',
        opts: [
          q('200 nm', '정답! H대 = X − 2 × 1000 = 2200 − 2000 = **200 nm** 예요. 양쪽 액틴이 마이오신 가운데 거의 닿을 만큼 들어온 상태예요.', ok: true),
          q('600 nm', '600 nm 는 I대 길이(2200 − 1600)예요. H대는 액틴 두 가닥 길이(2000)를 빼야 해요.', s: 'I대 길이예요'),
          q('1000 nm', '1000 nm 는 X 가 3000 일 때 H대예요. X 가 줄면 H대도 같은 만큼 줄어요.', s: '처음 상태의 값이에요'),
          q('1600 nm', '1600 nm 는 **A대**(마이오신) 길이로, 수축해도 변하지 않는 값이에요. H대는 X 에서 2000 을 빼요.', s: 'A대 길이예요'),
        ],
      ),
    ], rule: rule([R('x1', 2400, 3200, 200), R('d', 200, 400, 200), R('a', 0, 2)], {'x1': 2800, 'd': 400, 'a': 1}, valid: (p) => p['x1']! - p['d']! > 2000, (p) {
      final x1 = p['x1']!, d = p['d']!, a = p['a']!, x2 = x1 - d;
      final ans = [x2 - 1600, x2 - 2000, (3600 - x2) ~/ 2][a];
      final name = ['I대', 'H대', '액틴과 마이오신이 겹친 부분(한쪽)'][a];
      return pi(
        stem: '표는 근육 원섬유 마디 X 의 두 시점 길이이다. $t2Label 일 때 **$name 의 길이**는?',
        q: [_sarc(x1, x2, ask: a == 2 ? null : a)],
        sol: [_sarc(x1, x2, sol: true), _parts(x2, sol: true)],
        correct: ans,
        wrong: a == 0 ? [x1 - 1600, x2 - 2000, ans - d] : a == 1 ? [x1 - 2000, x2 - 1600, ans + d ~/ 2] : [(3600 - x1) ~/ 2, ans + d, x2 - 2000],
        fill: 100,
        min: 100,
        unit: 'nm',
        bubble: 'A대(1600 nm)와 액틴(1000 nm)은 길이가 **변하지 않아요**. 변하는 건 둘이 겹치는 정도예요.',
        steps: [
          'X : $x1 → $x2 nm ($d nm 감소)',
          a == 0 ? 'I대 = $x2 − 1600' : a == 1 ? 'H대 = $x2 − 2000' : '겹친 부분 = (2000 + 1600 − $x2) ÷ 2',
          '$name = **$ans nm**  → 정답',
        ],
        trap: a == 2 ? '겹친 부분은 수축할수록 **길어져요**. X 감소량의 절반만큼 늘어나요.' : '${a == 0 ? 'I대' : 'H대'} 는 X 와 **같은 길이만큼** 줄어요. 절반으로 계산하지 않아요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '시냅스에서의 흥분 전달',
  deepHint: '뉴런과 뉴런 사이에서는 신경 전달 물질이 한 방향으로만 신호를 넘겨요.',
  deep: [
    deepScreen(
      const [FlowSpec([FlowNode('축삭 돌기 말단', sub: '시냅스 소포', icon: Icons.scatter_plot_rounded), FlowNode('시냅스 틈', sub: '신경 전달 물질 확산', icon: Icons.blur_on_rounded), FlowNode('다음 뉴런', sub: '가지 돌기 · 신경 세포체', icon: Icons.hub_rounded)], edges: ['방출', '결합'], title: '흥분 전달의 방향')],
      say: '시냅스 소포는 **축삭 돌기 말단에만** 있어서, 신경 전달 물질은 앞 뉴런에서 뒤 뉴런으로만 건너가요. 그래서 흥분 **전도**는 양방향이 가능해도 **전달**은 한 방향이에요. 전달 과정에 확산 시간이 들어 전도보다 느려요.',
      formula: [ln('전도 vs 전달', size: 19, color: kGrey, bold: true), ln('전도 : 한 뉴런 안 · 양방향 가능', size: 23, bold: true, color: dGreen), ln('전달 : 뉴런 사이 · 한 방향', size: 23, bold: true, color: dGreen)],
      check: [ln('확인  가지 돌기를 자극하면 앞 뉴런으로는 전달되지 않아요', size: 19)],
      tone: kGreen,
      subject: '생명과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '활동 전위 그래프 · 이온의 이동',
    stem: '그래프는 뉴런의 한 지점에 역치 이상의 자극을 준 후 막전위 변화를, 표는 두 시점을 나타낸 것이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [
      _ap(),
      TableSpec([['시점', '시간 (ms)'], [r'$t_{1}$', '2.5'], [r'$t_{2}$', '3.6']], colFlex: const [1, 1]),
    ],
    sol: [
      _ap(sol: true),
      TableSpec([['시점', '시간 (ms)', '구간'], [r'$t_{1}$', '2.5', '탈분극'], [r'$t_{2}$', '3.6', '재분극']], colFlex: const [1, 1, 1], hiRows: const {1: kRed, 2: kBlue}),
    ],
    boxes: [
      bx(r'$t_{1}$ 일 때 ' '${ion('Na', '+')} 가 세포 안으로 확산된다.', true, '탈분극 구간이라 ${ion('Na', '+')} 통로가 열려 **유입**돼요.'),
      bx(r'$t_{2}$ 일 때 ' '${ion('K', '+')} 의 농도는 세포 밖이 안보다 높다.', false, '${ion('K', '+')} 농도는 **언제나 세포 안**이 더 높아요. 그래서 밖으로 확산돼요.'),
      bx('이 뉴런의 휴지 전위는 −70 mV 이다.', true, '자극 전과 회복 후 일정한 값이 **−70 mV** 예요.'),
    ],
    bubble: '구간마다 열리는 통로를 짝지어요 : 상승 = ${ion('Na', '+')} 유입, 하강 = ${ion('K', '+')} 유출.',
    trap: '이온의 **농도 차이 방향**은 활동 전위 동안에도 뒤집히지 않아요. 바뀌는 건 막전위예요.',
  ),
  multi(
    title: '표 + 막대 · 수축 후 마디 길이',
    stem: r'표는 시점 $t_{1}$ 의 근육 원섬유 마디 X, 막대는 두 시점의 H대 길이이다. **$t_{2}$ 일 때 X 의 길이**는?',
    q: [
      const TableSpec([['구간', '길이 (nm)'], ['X', '2800'], ['A대', '1600'], ['H대', '800']], colFlex: [1, 1], caption: r'시점 $t_{1}$'),
      const BarSpec([BarItem(r'$t_{1}$', 8, color: kGreen), BarItem(r'$t_{2}$', 4, color: kGreen)], yMax: 10, yStep: 2, yTitle: 'H대 (× 100 nm)'),
    ],
    sol: [
      const TableSpec([['구간', r'$t_{1}$', r'$t_{2}$'], ['X', '2800', '2400'], ['A대', '1600', '1600'], ['H대', '800', '400']], colFlex: [1, 1, 1], hiRows: {1: kGreen}),
      const BarSpec([BarItem(r'$t_{1}$', 8, color: kGreen), BarItem(r'$t_{2}$', 4, color: kOrange)], yMax: 10, yStep: 2, yTitle: 'H대 (× 100 nm)', hi: {1}),
    ],
    choices: const ['2000 nm', '2200 nm', '2400 nm', '2600 nm', '2800 nm'],
    answer: 2,
    bubble: 'H대가 줄어든 만큼 X 도 **똑같이** 줄어요.',
    steps: ['H대 : 800 → 400 nm (400 nm 감소)', 'X 도 400 nm 감소', r'$t_{2}$ 의 X = 2800 − 400 = **2400 nm**  → 정답'],
    trap: '2600 nm 는 감소량을 절반(200 nm)으로 본 값이에요. H대와 X 는 같은 양이 줄어요.',
  ),
];
