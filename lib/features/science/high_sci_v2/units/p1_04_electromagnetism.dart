// 단원 원고: 물리학Ⅰ · 전기장과 전류 · 자기장 · 전자기 유도 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(쿨롱 힘 비교 표 · 자기 선속-시간 그래프) → ③ 실전 → ④ 확장(변압기)
import 'kit.dart';

/// 쿨롱 힘 비교 표: 기준 (q, q, r, F0) 과 바뀐 조건 (a q, b q, d r, ?)
TableSpec _coul(int a, int b, int d, int f0, {int? ans}) => TableSpec([
      const ['경우', 'A 전하량', 'B 전하량', '거리', '힘 크기 (N)'],
      ['(가)', r'$q$', r'$q$', r'$r$', '$f0'],
      ['(나)', a == 1 ? r'$q$' : '$a${m('q')}', b == 1 ? r'$q$' : '$b${m('q')}', d == 1 ? r'$r$' : '$d${m('r')}', ans == null ? '?' : '$ans'],
    ], colFlex: const [3, 3, 3, 3, 4], hiRows: ans == null ? const {} : const {2: kBlue}, caption: '두 점전하 사이의 전기력');

/// 자기 선속 Φ - 시간 그래프: 0 ~ t 초 동안 0 → f, 이후 2초 일정
GraphSpec _phi(int f, int t, {bool sol = false}) => GraphSpec(
      tMax: t + 3.0,
      vMax: f + 2.0,
      tStep: 1,
      vStep: 2,
      grid: sol,
      tTicks: [for (var i = 1; i <= t + 2; i++) i.toDouble()],
      vTicks: [for (var v = 2; v <= f; v += 2) v.toDouble()],
      vTitle: 'Φ (Wb)',
      shapes: [
        GLine([(0, 0), (t.toDouble(), f.toDouble()), (t + 2.0, f.toDouble())], kPurple, w: 3.6),
        GDots([(t.toDouble(), f.toDouble())], kPurple, r: 6),
        if (sol) GLine([(t.toDouble(), 0), (t.toDouble(), f.toDouble())], kRed, w: 1.8, dashed: true),
      ],
      labels: sol
          ? [
              GLabel(t * 0.5, f * 0.5 + f * 0.18, '기울기 = ${fmtNum(f / t)} Wb/s', color: kRed, boxed: true, size: 14, anchor: Alignment.centerRight),
              GLabel(t + 1.0, f - f * 0.22, '변화 없음 → 0', color: dBlue, boxed: true, size: 14),
            ]
          : const [],
      caption: '코일을 지나는 자기 선속',
    );

TableSpec _coil(int n, {int? r, bool sol = false}) => TableSpec([
      ['코일 감은 수', if (r != null) '저항 (Ω)'],
      ['$n 회', if (r != null) '$r'],
    ], colFlex: r == null ? const [1] : const [1, 1], hiRows: sol ? const {1: kPurple} : const {}, caption: '코일과 연결된 회로');

final electroUnit = UnitSpec(
  area: SciArea.physics,
  badge: '물리1-04',
  title: '전기장과 자기장 · 전자기 유도',
  conceptTitle: '개념 · 전하가 힘을, 전류가 자기장을',
  conceptHint: '쿨롱 법칙과 전기장, 전류가 만드는 자기장, 자기 선속 변화가 만드는 유도 전류를 이어요.',
  deepLabel: '물리Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.bolt_rounded, '풍선을 머리에 문지르기\n머리카락이 끌려와요'), (Icons.compass_calibration_rounded, '전선 옆 나침반\n바늘이 돌아가요'), (Icons.wifi_tethering_rounded, '무선 충전기\n자석 없이 전류가!')], caption: '전기와 자기는 서로 이어져 있어요')],
      explain: '풍선을 머리카락에 문지르면 전자가 옮겨 가 풍선과 머리카락이 **반대 전하**를 띠고 서로 끌어당겨요. 전하 사이의 이 힘을 **전기력**이라 하고, 거리가 가까울수록 훨씬 세져요. 또 전선에 전류를 흘리면 옆의 나침반 바늘이 돌아가요. **움직이는 전하(전류)는 자기장을 만들기** 때문이에요.',
      explainShort: '반대 전하는 끌림 · 같은 전하는 밀침. 가까울수록 힘이 세요. **전류는 자기장**을 만들어요.',
      say: '두 전하 사이 거리를 **2배**로 벌리면 전기력은 몇 배가 될까요?',
      sayShort: '거리를 2배로 벌리면 전기력은?',
      reply: '거리 제곱에 반비례하니 1/4 배예요',
      then: '맞아요! 이것이 **쿨롱 법칙**이에요. 식과 자기장 규칙을 차례로 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      [_coul(2, 1, 2, 8, ans: 4)],
      intro: '전기력은 **쿨롱 법칙**으로 계산해요.',
      points: ['${m(r'F = k\frac{q_{1}q_{2}}{r^{2}}')} : 전하량 곱에 비례, 거리 제곱에 반비례', '전기장 = 단위 (+)전하가 받는 힘, (+)에서 나와 (−)로 들어가요', '전기력선이 빽빽할수록 전기장이 세요', '같은 종류는 **척력**, 다른 종류는 **인력**'],
      tone: kBlue,
    ),
    learnScreen(
      const [TableSpec([
        ['전류 모양', '자기장 세기', '방향'],
        ['직선 도선', r'$B \propto I \div r$', '오른손 엄지 = 전류'],
        ['원형 도선 중심', r'$B \propto I \div r$', '오른손 네 손가락'],
        ['솔레노이드 내부', r'$B \propto nI$', '내부는 균일'],
      ], colFlex: [4, 4, 5], caption: '전류가 만드는 자기장')],
      intro: '전류의 모양에 따라 자기장 규칙이 달라요.',
      points: ['전류가 셀수록, 도선에서 가까울수록 자기장이 세요', '**패러데이 법칙** : 자기 선속이 빨리 변할수록 유도 기전력이 커요', '${m(r'V = N\frac{\Delta\Phi}{\Delta t}')} (N = 감은 수)', '**렌츠 법칙** : 유도 전류는 자기 선속의 변화를 **방해**하는 방향'],
      tone: kBlue,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.trip_origin_rounded, '코일'), (Icons.south_rounded, '자석 N극을\n가까이'), (Icons.speed_rounded, '검류계 바늘')], caption: '자석을 움직여 전류 만들기')],
      ask: '자석을 코일 속에 **넣은 채 가만히** 두면 검류계 바늘은 어떻게 될까요?',
      reply: '자기 선속이 변하지 않으니 0 을 가리켜요',
      confirm: '정답! 유도 전류는 자석이 있어서가 아니라 자기 선속이 **변할 때만** 흘러요. 그래서 발전기는 계속 회전해야 해요.',
      summary: '쿨롱 법칙 · 전류의 자기장 · 선속 변화 = 유도 전류',
    ),
  ],
  steps: [
    StepSpec(title: '쿨롱 법칙 · 전하량과 거리의 효과', kind: '전기력 비교 표', icon: Icons.bolt_rounded, hint: '전하량은 곱한 만큼, 거리는 제곱으로 나눈 만큼 힘이 변해요.', dialogue: [
      dataExplain(
        [_coul(2, 1, 2, 8, ans: 4)],
        explain: '전등 불빛을 떠올려 보세요. 전등에서 2배 멀어지면 같은 빛이 4배 넓은 면적에 퍼져서 밝기가 1/4 이 돼요. 전기력도 비슷하게 거리의 **제곱에 반비례**해요. 반면 전하량은 힘의 "재료" 라서 한쪽 전하량을 2배로 하면 힘도 **2배**, 양쪽을 다 2배로 하면 **4배**가 돼요. 표의 (나)는 A 전하량 2배(× 2), 거리 2배(÷ 4)라 8 × 2 ÷ 4 = **4 N** 이에요. 이렇게 변한 조건마다 배율을 따로 곱하면 복잡한 식 없이 풀 수 있어요.',
        explainShort: '전하량 2배 → 힘 2배, 거리 2배 → 힘 1/4. (나) = 8 × 2 ÷ 4 = **4 N**. 조건마다 배율을 곱해요.',
        key: [r'$F \propto q_{1}q_{2}$', r'$F \propto \frac{1}{r^{2}}$'],
      ),
      dataCheck(
        [_coul(2, 1, 2, 8, ans: 4)],
        ask: '(가)에서 **두 전하량을 모두 2배**로 하고 거리는 그대로 두면 힘은 몇 N 일까요?',
        askShort: '(가)에서 두 전하량 모두 2배 → 힘은?',
        opts: [
          q('8 N', '8 N 은 (가) 그대로예요. 전하량이 바뀌면 힘도 반드시 달라져요.', s: '그대로가 아니에요'),
          q('16 N', '16 N 은 **한쪽** 전하량만 2배로 했을 때예요. 두 전하량이 모두 2배면 곱이 4배가 돼요.', s: '한쪽만 2배일 때 값이에요'),
          q('32 N', '정답! 힘은 두 전하량의 **곱**에 비례해요. 2 × 2 = 4배라서 8 × 4 = 32 N 이에요. 거리가 그대로니 나누는 값은 없어요.', ok: true),
          q('64 N', '64 N 은 4배를 한 번 더 제곱한 값이에요. **제곱은 거리에만** 붙고, 전하량은 그냥 곱해요.', s: '제곱은 **거리**에만'),
        ],
      ),
    ], rule: rule([R('a', 1, 3), R('b', 1, 2), R('d', 1, 2), R('f', 4, 12, 4)], {'a': 2, 'b': 1, 'd': 2, 'f': 8}, valid: (p) => !(p['a'] == 1 && p['b'] == 1 && p['d'] == 1), (p) {
      final a = p['a']!, b = p['b']!, d = p['d']!, f = p['f']!, ans = f * a * b ~/ (d * d);
      return pi(
        stem: '표는 점전하 A, B 의 전하량과 거리를 바꾸며 두 전하 사이에 작용하는 전기력의 크기를 측정한 것이다. **(나)에서 전기력의 크기**는?',
        q: [_coul(a, b, d, f)],
        sol: [_coul(a, b, d, f, ans: ans)],
        correct: ans,
        wrong: [f * a * b ~/ d, f * a * b * d * d, f * a * b, if (d == 2) f * a * b ~/ 2, ans * 2],
        fill: 1,
        unit: 'N',
        bubble: '전하량은 **곱한 만큼**, 거리는 **제곱으로 나눈 만큼** 힘이 바뀌어요.',
        steps: ['전하량 곱 = $a × $b = ${a * b}배', '거리 $d배 → ${d * d}로 나누기', '(나) = $f × ${a * b} ÷ ${d * d} = **$ans N**  → 정답'],
        trap: d == 2 ? '거리를 2배 하면 힘은 1/2 이 아니라 **1/4** 이에요. 제곱을 빠뜨리지 마세요.' : '두 전하량이 바뀌면 배율을 **곱해요**. 더하면 안 돼요.',
      );
    })),
    StepSpec(title: '자기 선속 변화와 유도 기전력', kind: 'Φ-t 그래프 + 표', icon: Icons.sync_alt_rounded, hint: 'Φ-t 그래프의 기울기 × 감은 수 = 유도 기전력. 선속이 일정한 구간은 0 이에요.', dialogue: [
      dataExplain(
        [_phi(6, 2, sol: true), _coil(10, sol: true)],
        explain: '자전거 발전기는 바퀴가 돌 때만 불이 켜지고 멈추면 꺼지죠. 코일 속 자기장의 양, 즉 **자기 선속** Φ 가 변할 때만 전류가 생기기 때문이에요. 그래서 Φ-t 그래프에서 중요한 것은 높이가 아니라 **기울기**(1초 동안 선속 변화)예요. 0 ~ 2초 동안 Φ 가 6 Wb 늘었으니 기울기는 3 Wb/s 이고, 코일이 10번 감겨 있으면 같은 변화가 10번 겹쳐 기전력은 10 × 3 = **30 V** 예요. 2초 이후 Φ 가 일정한 구간은 높이가 6 이어도 기울기가 0 이라 **기전력 0** 이에요.',
        explainShort: '높이가 아니라 **기울기**! 0 ~ 2초: 6 ÷ 2 = 3 Wb/s × 10회 = **30 V**. 선속 일정 구간은 **0**.',
        key: [r'$V = N\frac{\Delta\Phi}{\Delta t}$', '선속 일정 → 유도 전류 0'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_phi(6, 2, sol: true), _coil(10, sol: true)],
        ask: '같은 코일에서 **3초일 때**(선속이 6 Wb 로 일정한 구간) 유도 기전력은 몇 V 일까요?',
        askShort: '3초일 때(선속 일정 구간) 유도 기전력은?',
        opts: [
          q('0 V', '정답! 3초 무렵은 Φ 가 6 Wb 로 **변하지 않아요**. 기울기가 0 이니 기전력도 0 이에요. 자석이 코일 안에 있어도 움직이지 않으면 전류가 없는 것과 같아요.', ok: true),
          q('3 V', '3 은 0 ~ 2초 구간의 기울기(Wb/s)예요. 질문한 시각은 기울기가 0 인 구간이에요.', s: '3초는 기울기 0 구간이에요'),
          q('30 V', '30 V 는 선속이 **증가하던** 0 ~ 2초 구간의 값이에요. 구간마다 기울기를 따로 읽어요.', s: '증가 구간의 값이에요'),
          q('60 V', '60 은 Φ 의 높이 6 × 감은 수 10 이에요. 기전력은 선속의 크기가 아니라 **변화율**로 정해져요.', s: '높이 ≠ 변화율'),
        ],
      ),
    ], rule: rule([R('n', 1, 5), R('f', 2, 6, 2), R('t', 1, 2), R('r', 0, 1)], {'n': 2, 'f': 6, 't': 2, 'r': 0}, (p) {
      final n = p['n']!, f = p['f']!, t = p['t']!, withR = p['r'] == 1;
      final emf = n * f ~/ t, res = n, cur = emf ~/ res;
      final ans = withR ? cur : emf;
      return pi(
        stem: withR
            ? '그래프는 코일을 지나는 자기 선속을 시간에 따라 나타낸 것이고, 표는 코일의 감은 수와 회로의 저항이다. 0 ~ $t초 동안 **회로에 흐르는 유도 전류의 세기**는?'
            : '그래프는 코일을 지나는 자기 선속을 시간에 따라 나타낸 것이고, 표는 코일의 감은 수이다. 0 ~ $t초 동안 **코일에 유도되는 기전력**은?',
        q: [_phi(f, t), _coil(n, r: withR ? res : null)],
        sol: [_phi(f, t, sol: true), _coil(n, r: withR ? res : null, sol: true)],
        correct: ans,
        wrong: withR ? [emf, f ~/ t, n * f] : [f ~/ t, n * f, n * f * t, emf * 2],
        fill: withR ? 1 : n,
        unit: withR ? 'A' : 'V',
        bubble: '0 ~ $t초 구간의 **기울기**(Wb/s)를 읽고 감은 수를 곱해요${withR ? ', 그다음 저항으로 나눠요' : ''}.',
        steps: ['기울기 = $f ÷ $t = ${fmtNum(f / t)} Wb/s', '기전력 = $n × ${fmtNum(f / t)} = $emf V', withR ? '전류 = $emf ÷ $res = **$cur A**  → 정답' : '유도 기전력 = **$emf V**  → 정답'],
        trap: '${n * f} 은 선속의 **크기** × 감은 수예요. 기전력은 시간당 **변화**로 정해져요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '변압기 · 상호유도',
  deepHint: '1차 코일의 변하는 전류가 2차 코일에 기전력을 유도해요 — 송전의 원리.',
  deep: [
    deepScreen(
      const [FlowSpec([FlowNode('1차 코일', sub: '100 회 · 220 V', icon: Icons.electrical_services_rounded), FlowNode('철심', sub: '변하는 자기 선속', icon: Icons.sync_rounded), FlowNode('2차 코일', sub: '50 회 · 110 V', icon: Icons.power_rounded)], edges: ['교류', '상호유도'], notes: ['전압 비 = 감은 수 비'], caption: '변압기')],
      say: '**변압기**는 1차 코일에 교류를 흘려 철심 속 자기 선속을 계속 바꾸고, 이 변화가 2차 코일에 기전력을 유도해요. 두 코일을 지나는 선속 변화가 같으니 전압은 **감은 수에 비례**해요.',
      formula: [ln('변압기 (에너지 손실 무시)', size: 19, color: kGrey, bold: true), ln(r'$\frac{V_{1}}{V_{2}} = \frac{N_{1}}{N_{2}}$', size: 30, bold: true, center: true, color: dPurple), ln(r'$V_{1}I_{1} = V_{2}I_{2}$', size: 26, bold: true, center: true, color: dPurple)],
      check: [ln('확인  100 회 : 50 회 → 220 V : 110 V', size: 19), ln('송전은 전압을 높여 전류를 줄여 손실을 줄여요', size: 19)],
      subject: '물리Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '표 + 보기 · 직선 전류의 자기장',
    stem: '표는 무한히 긴 직선 도선 A, B 의 전류 세기와 점 P 까지의 거리이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은? (단, ${m(r'B = kI \div r')})',
    q: const [
      TableSpec([['도선', '전류 세기', 'P 까지 거리'], ['A', r'$2I$', r'$d$'], ['B', r'$3I$', r'$3d$']], colFlex: [1, 1, 1]),
    ],
    sol: const [
      TableSpec([['도선', '전류 세기', 'P 까지 거리', '자기장 (비)'], ['A', r'$2I$', r'$d$', '2'], ['B', r'$3I$', r'$3d$', '1']], colFlex: [1, 1, 1, 1], hiRows: {1: kBlue, 2: kOrange}),
    ],
    boxes: [
      bx('P 에서 A 의 전류에 의한 자기장 세기는 B 에 의한 것의 2배이다.', true, 'A : 2I ÷ d = 2, B : 3I ÷ 3d = 1 → **2배**예요.'),
      bx('B 의 전류만 2배로 하면 P 에서 두 도선에 의한 자기장 세기가 같아진다.', true, 'B : 6I ÷ 3d = 2 로 A 와 같아져요.'),
      bx('A 를 P 에서 2배 먼 곳으로 옮기면 A 에 의한 자기장 세기는 1/4 이 된다.', false, '직선 전류의 자기장은 거리에 **반비례**(제곱 아님) → 1/2 이에요.'),
    ],
    bubble: '자기장 ∝ **전류 ÷ 거리** 를 도선마다 비로 계산해요.',
    trap: '쿨롱 힘(거리 제곱)과 헷갈리지 마세요. 직선 전류의 자기장은 거리에 **그냥 반비례**해요.',
  ),
  multi(
    title: 'Φ-t 그래프 + 표 · 유도 전류의 세기',
    stem: '그래프는 저항에 연결된 코일을 지나는 자기 선속을 시간에 따라 나타낸 것이고, 표는 코일의 감은 수와 저항값이다. **0 ~ 2초 동안 저항에 흐르는 전류의 세기**는?',
    q: [_phi(8, 2), _coil(5, r: 4)],
    sol: [_phi(8, 2, sol: true), _coil(5, r: 4, sol: true)],
    choices: const ['1 A', '4 A', '5 A', '10 A', '20 A'],
    answer: 2,
    bubble: '기울기 × 감은 수로 **기전력**을 구하고, 옴의 법칙으로 전류를 구해요.',
    steps: ['기울기 = 8 ÷ 2 = 4 Wb/s', '기전력 = 5 × 4 = 20 V', '전류 = 20 ÷ 4 = **5 A**  → 정답'],
    trap: '20 A 는 기전력 20 V 를 전류로 착각한 값이에요. 저항 4 Ω 으로 **나눠야** 해요.',
  ),
];
