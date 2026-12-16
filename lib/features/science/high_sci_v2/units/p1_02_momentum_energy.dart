// 단원 원고: 물리학Ⅰ · 운동량과 충격량 · 일과 에너지 · 열역학 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(F-t 그래프 넓이 · P-V 그래프와 열역학 제1법칙) → ③ 실전 → ④ 확장(열기관 효율)
import 'kit.dart';

const _fill = Color(0x332F6FDE);
const _fill2 = Color(0x33EF8A1D);

/// F-t 그래프: 크기 f 인 힘이 0 ~ t 초 동안 일정하게 작용
GraphSpec _ft(int f, int t, {bool sol = false}) => GraphSpec(
      tMax: t + 1.0,
      vMax: f + 2.0,
      tStep: 1,
      vStep: 2,
      grid: sol,
      tTicks: [for (var i = 1; i <= t; i++) i.toDouble()],
      vTicks: [for (var v = 2; v <= f; v += 2) v.toDouble()],
      vTitle: 'F (N)',
      shapes: [
        if (sol) GPoly([(0, 0), (0, f.toDouble()), (t.toDouble(), f.toDouble()), (t.toDouble(), 0)], _fill),
        GLine([(0, f.toDouble()), (t.toDouble(), f.toDouble()), (t.toDouble(), 0)], kBlue, w: 3.6),
      ],
      labels: sol ? [GLabel(t / 2, f / 2, '넓이 = 충격량 ${f * t} N·s', color: dBlue, boxed: true, size: 15)] : const [],
      caption: '물체에 작용한 힘',
    );

TableSpec _cart(int m, int v0, {int? v1}) => TableSpec([
      const ['질량 (kg)', '처음 속도 (m/s)', '나중 속도 (m/s)'],
      ['$m', '$v0', v1 == null ? '?' : '$v1'],
    ], colFlex: const [1, 1, 1], hiRows: v1 == null ? const {} : const {1: kBlue}, caption: '마찰 없는 수평면 · 힘과 같은 방향으로 운동');

/// P-V 그래프: 압력 p (kPa) 일정, 부피 a → b (L)
GraphSpec _pv(int p, int a, int b, {bool sol = false}) => GraphSpec(
      tMax: b + 1.0,
      vMax: p + 100.0,
      tStep: 1,
      vStep: 100,
      grid: sol,
      tTicks: [for (var i = 1; i <= b; i++) i.toDouble()],
      vTicks: [for (var v = 100; v <= p; v += 100) v.toDouble()],
      vTitle: 'P (kPa)',
      tTitle: 'V (L)',
      shapes: [
        if (sol) GPoly([(a.toDouble(), 0), (a.toDouble(), p.toDouble()), (b.toDouble(), p.toDouble()), (b.toDouble(), 0)], _fill2),
        GLine([(a.toDouble(), p.toDouble()), (b.toDouble(), p.toDouble())], kOrange, w: 3.6),
        GDots([(a.toDouble(), p.toDouble()), (b.toDouble(), p.toDouble())], kOrange, r: 6),
      ],
      labels: [
        GLabel(a.toDouble(), p.toDouble(), 'A', color: dOrange, size: 17, anchor: Alignment.bottomCenter, nudge: const Offset(0, -10), bold: true),
        GLabel(b.toDouble(), p.toDouble(), 'B', color: dOrange, size: 17, anchor: Alignment.bottomCenter, nudge: const Offset(0, -10), bold: true),
        if (sol) GLabel((a + b) / 2, p / 2, 'W = ${p * (b - a)} J', color: dOrange, boxed: true, size: 15),
      ],
      caption: '기체의 압력-부피 (A → B)',
    );

GraphSpec _pvQ(int p, int a, int b) => GraphSpec(
      tMax: b + 1.0,
      vMax: p + 100.0,
      tStep: 1,
      vStep: 100,
      tTicks: [for (var i = 1; i <= b; i++) i.toDouble()],
      vTicks: [for (var v = 100; v <= p; v += 100) v.toDouble()],
      vTitle: 'P (kPa)',
      tTitle: 'V (L)',
      shapes: [
        GLine([(a.toDouble(), p.toDouble()), (b.toDouble(), p.toDouble())], kOrange, w: 3.6),
        GDots([(a.toDouble(), p.toDouble()), (b.toDouble(), p.toDouble())], kOrange, r: 6),
      ],
      caption: '기체의 압력-부피 (A → B)',
    );

TableSpec _heat(int q, {int? w}) => TableSpec([
      const ['과정', '흡수한 열 Q (J)', '한 일 W (J)', r'$\Delta U$ (J)'],
      ['A → B', '$q', w == null ? '?' : '$w', w == null ? '?' : '${q - w}'],
    ], colFlex: const [1, 1, 1, 1], hiRows: w == null ? const {} : const {1: kOrange}, caption: '열역학 제1법칙 : Q = ΔU + W');

final momentumEnergyUnit = UnitSpec(
  area: SciArea.physics,
  badge: '물리1-02',
  title: '운동량과 충격량 · 역학적 에너지와 열역학',
  conceptTitle: '개념 · 충격량 · 에너지 보존 · 열역학',
  conceptHint: '운동량 · 충격량, 일과 역학적 에너지 보존, 열역학 제1법칙을 차례로 이어요.',
  deepLabel: '물리Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.egg_rounded, '날달걀 받기\n손을 뒤로 빼면 안 깨져요'), (Icons.sports_baseball_rounded, '야구공 받기\n글러브는 푹신하게'), (Icons.airline_seat_recline_extra_rounded, '자동차 에어백\n충돌 시간 늘리기')], caption: '같은 충격량, 다른 힘')],
      explain: '날아오는 날달걀을 손으로 받을 때 손을 **뒤로 빼면서** 받으면 잘 깨지지 않아요. 달걀을 멈추게 하려면 달걀의 운동량을 0 으로 만들어야 하는데, 이 변화량(**충격량**)은 어떻게 받든 같아요. 충격량은 **힘 × 시간**이라 시간을 늘리면 **힘이 작아져요**. 에어백과 글러브도 같은 원리예요.',
      explainShort: '운동량 변화(충격량)는 같아요. 충격량 = **힘 × 시간** → 시간을 늘리면 **힘이 작아져요**.',
      say: '같은 달걀을 0.1초 만에 멈추면 받는 힘이 10 N 이에요. **0.5초** 동안 천천히 멈추면 힘은 몇 N 일까요?',
      sayShort: '0.1초에 10 N 이면, 0.5초에 멈출 때 힘은?',
      reply: '충격량 1 N·s 가 같으니 1 ÷ 0.5 = 2 N 이에요',
      then: '맞아요! 시간이 5배가 되니 힘은 5분의 1이에요. 이제 운동량과 에너지를 공식으로 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      [_ft(6, 3, sol: true)],
      intro: '운동량과 충격량은 **F-t 그래프**로 읽어요.',
      points: ['운동량 ${m('p = mv')} : 질량이 크고 빠를수록 멈추기 어려워요', '충격량 ${m(r'I = F\Delta t')} = F-t 그래프 **넓이**', '충격량 = 운동량의 변화량 ${m(r'\Delta p = mv - mv_{0}')}', '충돌 전후 **운동량의 합은 보존**돼요 (외력 0)'],
      tone: kBlue,
    ),
    learnScreen(
      const [TableSpec([
        ['개념', '식', '뜻'],
        ['일', r'$W = Fs$', '힘 방향으로 이동'],
        ['운동 에너지', r'$mv^{2} \div 2$', '속력의 제곱에 비례'],
        ['중력 퍼텐셜', r'$mgh$', '높이에 비례'],
        ['열역학 1법칙', r'$Q = \Delta U + W$', '열 = 내부 에너지 + 일'],
      ], colFlex: [4, 4, 5], caption: '일 · 에너지 · 열')],
      intro: '일을 해 주면 그만큼 **에너지가 바뀌어요**.',
      points: ['알짜힘이 한 일 = **운동 에너지 변화량**', '마찰이 없으면 운동 + 퍼텐셜 = **역학적 에너지 일정**', '기체가 받은 열은 **내부 에너지 증가 + 외부에 한 일**', '부피가 늘면 기체가 일을 하고, P-V 넓이 = 일'],
      tone: kBlue,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.sports_volleyball_rounded, '공 떨어뜨리기\n높이 5 m'), (Icons.south_rounded, '바닥 직전\n속력은?')], caption: r'g = 10 $\text{m/s}^{2}$ · 공기 저항 무시')],
      ask: '높이 **5 m** 에서 공을 가만히 놓으면 바닥에 닿기 직전 속력은 몇 m/s 일까요?',
      reply: '${m('mgh')} = ${m(r'\frac{1}{2}mv^{2}')} 에서 v = 10 m/s 예요',
      confirm: '정답! 질량 m 이 양쪽에서 지워져서 **질량과 관계없이** 10 m/s 예요. 퍼텐셜 에너지가 모두 운동 에너지로 바뀐 거예요.',
      summary: 'F-t 넓이 = 충격량 · 역학적 에너지 보존 · Q = ΔU + W',
    ),
  ],
  steps: [
    StepSpec(title: 'F-t 그래프의 넓이와 운동량 변화', kind: 'F-t 그래프 + 표', icon: Icons.area_chart_rounded, hint: 'F-t 그래프 넓이로 충격량을 구하고, 질량으로 나눠 속도 변화를 구해요.', dialogue: [
      dataExplain(
        [_ft(6, 3, sol: true), _cart(2, 1, v1: 10)],
        explain: '썰매를 친구가 계속 밀어 준다고 생각해 보세요. 세게 밀수록, 또 오래 밀수록 썰매는 더 빨라지죠. 그래서 힘이 운동에 준 효과는 **힘 × 시간**, 즉 **충격량**으로 재요. F-t 그래프에서 세로(힘) × 가로(시간)는 바로 그래프 아래 **넓이**예요. 6 N 으로 3초 밀었으니 넓이는 **18 N·s** 이고, 이만큼 운동량이 늘어요. 질량 2 kg 이면 속도는 18 ÷ 2 = 9 m/s 만큼 커져서 1 → **10 m/s** 가 돼요.',
        explainShort: '충격량 = F-t **넓이** = 6 × 3 = 18 N·s = 운동량 변화. 2 kg 이면 속도 변화 9 m/s → 1 + 9 = **10 m/s**.',
        key: ['넓이 = 충격량 = Δp', '속도 변화 = 충격량 ÷ 질량'],
      ),
      dataCheck(
        [_ft(6, 3, sol: true), _cart(2, 1, v1: 10)],
        ask: '같은 18 N·s 의 충격량을 질량 **3 kg** 인 물체(처음 정지)에 주면 나중 속도는 몇 m/s 일까요?',
        askShort: '18 N·s 를 3 kg 정지 물체에 주면 나중 속도는?',
        opts: [
          q('3 m/s', '3 은 질량을 그대로 속도로 쓴 값이에요. 속도 변화는 **충격량 ÷ 질량**으로 구해요.', s: '질량 ≠ 속도. 충격량 ÷ 질량'),
          q('6 m/s', '정답! 처음 운동량이 0 이니 나중 운동량 = 18 N·s, 속도 = 18 ÷ 3 = 6 m/s 예요. 같은 충격량이면 **무거울수록 속도 변화가 작아요**.', ok: true),
          q('9 m/s', '9 m/s 는 2 kg 물체일 때의 속도 변화예요. 질량이 3 kg 로 바뀌었으니 다시 나눠야 해요.', s: '2 kg 일 때 값이에요'),
          q('54 m/s', '54 는 충격량에 질량을 **곱한** 값이에요. ${m(r'\Delta p = m\Delta v')} 이므로 속도 변화는 나눠서 구해요.', s: '곱하지 말고 나눠요'),
        ],
      ),
    ], rule: rule([R('f', 2, 8, 2), R('t', 1, 4), R('m', 1, 4), R('v0', 0, 2, 2)], {'f': 6, 't': 2, 'm': 3, 'v0': 0}, valid: (p) => p['f']! * p['t']! % p['m']! == 0, (p) {
      final f = p['f']!, t = p['t']!, mm = p['m']!, v0 = p['v0']!, imp = f * t, dv = imp ~/ mm, ans = v0 + dv;
      return pi(
        stem: '그래프는 마찰이 없는 수평면에서 운동하는 물체에 운동 방향으로 작용한 힘을 시간에 따라 나타낸 것이고, 표는 물체의 질량과 처음 속도이다. **$t초일 때 물체의 속도**는?',
        q: [_ft(f, t), _cart(mm, v0)],
        sol: [_ft(f, t, sol: true), _cart(mm, v0, v1: ans)],
        correct: ans,
        wrong: [imp, if (v0 > 0) dv, v0 + f ~/ mm, v0 + imp * mm, ans * 2],
        fill: 1,
        unit: 'm/s',
        bubble: '**넓이 = 충격량 = 운동량 변화** 를 쓰고, 질량으로 나눠 속도 변화를 구해요.',
        steps: ['충격량 = $f × $t = $imp N·s', '속도 변화 = $imp ÷ $mm = $dv m/s', '나중 속도 = $v0 + $dv = **$ans m/s**  → 정답'],
        trap: v0 > 0 ? '$dv m/s 는 **속도 변화량**이에요. 처음 속도 $v0 m/s 를 더해야 나중 속도예요.' : '$imp 은 충격량(N·s)이에요. 질량 $mm kg 으로 **나눠야** 속도가 돼요.',
      );
    })),
    StepSpec(title: 'P-V 그래프와 열역학 제1법칙', kind: 'P-V 그래프 + 표', icon: Icons.local_fire_department_rounded, hint: 'P-V 그래프 넓이로 기체가 한 일을 구하고, Q = ΔU + W 로 내부 에너지 변화를 구해요.', dialogue: [
      dataExplain(
        [_pv(200, 1, 4, sol: true), _heat(1000, w: 600)],
        explain: '피스톤이 달린 주사기 속 기체를 데운다고 해 보세요. 기체가 받은 열은 두 군데로 나뉘어 써져요. 일부는 기체 분자를 더 빠르게 해서 **내부 에너지**(온도)를 올리고, 나머지는 피스톤을 밀어내는 **일**을 해요. 이게 **열역학 제1법칙** ${m(r'Q = \Delta U + W')} 예요. 압력이 일정할 때 기체가 한 일은 **압력 × 부피 변화**, 즉 P-V 그래프 아래 **넓이**예요. 200 kPa × 3 L = **600 J** 이니, 1000 J 을 받았다면 ΔU = 1000 − 600 = **400 J** 이에요.',
        explainShort: '받은 열 = **내부 에너지 증가 + 한 일**. 한 일 = P-V **넓이** = 200 × 3 = 600 J → ΔU = 1000 − 600 = **400 J**.',
        key: ['W = P-V 그래프 넓이 (kPa × L = J)', r'$Q = \Delta U + W$'],
        tone: kOrange,
        keyColor: dOrange,
      ),
      dataCheck(
        [_pv(200, 1, 4, sol: true), _heat(1000, w: 600)],
        ask: '같은 기체를 **부피가 변하지 않게** 고정하고 1000 J 의 열을 주면, 내부 에너지는 몇 J 증가할까요?',
        askShort: '부피 고정 상태에서 1000 J 을 주면 ΔU 는?',
        opts: [
          q('0 J', '부피가 그대로면 일을 하지 않을 뿐, 받은 열은 사라지지 않아요. 열은 모두 **내부 에너지**로 가요.', s: '열은 사라지지 않아요'),
          q('400 J', '400 J 은 부피가 3 L 늘며 600 J 의 일을 했을 때 값이에요. 부피가 고정이면 W = 0 이에요.', s: '부피 고정 → W = 0'),
          q('600 J', '600 J 은 앞 과정에서 기체가 **한 일**이에요. 부피가 변하지 않으면 그래프 아래 넓이가 없어요.', s: '600 J 은 한 일이었어요'),
          q('1000 J', '정답! 부피가 변하지 않으면 W = 0 이라 ${m(r'Q = \Delta U')}, 받은 1000 J 이 **모두 내부 에너지 증가**로 가요. 그래서 같은 열을 받아도 부피 고정일 때 온도가 더 많이 올라요.', ok: true),
        ],
      ),
    ], rule: rule([R('p', 100, 300, 100), R('a', 1, 2), R('dv', 1, 3), R('du', 100, 400, 100)], {'p': 200, 'a': 1, 'dv': 3, 'du': 400}, (p) {
      final pr = p['p']!, a = p['a']!, dv = p['dv']!, du = p['du']!, w = pr * dv, qq = w + du;
      return pi(
        stem: '그래프는 일정량의 이상 기체가 상태 A 에서 B 로 변할 때 압력과 부피를, 표는 이 과정에서 기체가 흡수한 열량을 나타낸 것이다. A → B 과정에서 **기체의 내부 에너지 증가량**은?',
        q: [_pvQ(pr, a, a + dv), _heat(qq)],
        sol: [_pv(pr, a, a + dv, sol: true), _heat(qq, w: w)],
        correct: du,
        wrong: [qq, w, qq + w, du + w ~/ 2],
        fill: 100,
        unit: 'J',
        bubble: '그래프 **넓이**로 기체가 한 일을 구한 뒤, 받은 열에서 빼요.',
        steps: ['한 일 W = $pr kPa × $dv L = $w J', '${m(r'\Delta U = Q - W')} = $qq − $w', '내부 에너지 증가량 = **$du J**  → 정답'],
        trap: '$qq J 을 그대로 고르면 기체가 피스톤을 밀며 **한 일 $w J** 을 빼먹은 거예요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '열기관과 열효율',
  deepHint: '열을 받아 일을 하고 남은 열을 버리는 열기관 — 열역학 제2법칙과 효율로 이어져요.',
  deep: [
    deepScreen(
      const [FlowSpec([FlowNode('고열원', sub: r'$Q_{1}$ = 1000 J', icon: Icons.local_fire_department_rounded), FlowNode('열기관', sub: 'W = 300 J', icon: Icons.settings_rounded), FlowNode('저열원', sub: r'$Q_{2}$ = 700 J', icon: Icons.ac_unit_rounded)], edges: ['열 흡수', '열 방출'], notes: ['효율 = 300 ÷ 1000 = 30 %'], caption: '열기관의 에너지 흐름')],
      say: '자동차 엔진 같은 **열기관**은 고열원에서 열 ${m('Q_{1}')} 을 받아 일 W 를 하고, 남은 열 ${m('Q_{2}')} 를 버려요. 받은 열을 **모두 일로 바꿀 수는 없다**는 것이 열역학 제2법칙이에요.',
      formula: [ln('열효율', size: 19, color: kGrey, bold: true), ln(r'$e = \frac{W}{Q_{1}} = 1 - \frac{Q_{2}}{Q_{1}}$', size: 30, bold: true, center: true, color: dPurple)],
      check: [ln('확인  1000 J 받고 700 J 버림 → W = 300 J', size: 19), ln('효율 = 300 ÷ 1000 = 0.3 = 30 %', size: 20)],
      subject: '물리Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '표 + 막대 · 역학적 에너지 보존',
    stem: '질량 2 kg 인 공을 높이 20 m 인 A 점에서 가만히 놓았더니 B, C 점을 지나 떨어졌다. 표는 각 점의 높이와 속력이고, 그래프는 B 점에서 공의 에너지이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은? (단, g = 10 ${m(r'\text{m/s}^{2}')}, 공기 저항은 무시한다.)',
    q: const [
      TableSpec([['위치', '높이 (m)', '속력 (m/s)'], ['A', '20', '0'], ['B', '(가)', '10'], ['C', '0', '(나)']], colFlex: [1, 1, 1]),
      BarSpec([BarItem('운동 에너지', 100, color: kBlue), BarItem('퍼텐셜 에너지', 300, color: kOrange)], yMax: 400, yStep: 100, yTitle: 'B 점 에너지 (J)'),
    ],
    sol: const [
      TableSpec([['위치', '높이 (m)', '속력 (m/s)'], ['A', '20', '0'], ['B', '15', '10'], ['C', '0', '20']], colFlex: [1, 1, 1], hiRows: {2: kBlue, 3: kGreen}),
      BarSpec([BarItem('운동 에너지', 100, color: kBlue), BarItem('퍼텐셜 에너지', 300, color: kOrange)], yMax: 400, yStep: 100, yTitle: 'B 점 에너지 (J)', hi: {0, 1}, caption: '합 400 J = A 점 퍼텐셜 에너지'),
    ],
    boxes: [
      bx('B 점에서 공의 운동 에너지는 100 J 이다.', true, '${m(r'\frac{1}{2}')} × 2 × 10 × 10 = 100 J 이에요.'),
      bx('(가)는 15 이다.', true, '퍼텐셜 에너지 300 J = 2 × 10 × h → h = 15 m 예요.'),
      bx('(나)는 (B 점 속력)의 4배이다.', false, '400 J = ${m(r'\frac{1}{2}')} × 2 × v × v → v = 20 m/s 로 **2배**예요. 에너지가 4배면 속력은 2배예요.'),
    ],
    bubble: '어느 점에서든 **운동 + 퍼텐셜 = 400 J** (A 점 mgh) 으로 일정해요.',
    trap: '운동 에너지는 속력의 **제곱**에 비례해요. 에너지가 4배라고 속력까지 4배는 아니에요.',
  ),
  multi(
    title: 'F-t 그래프 + 표 · 충격량과 나중 속도',
    stem: '그래프는 마찰이 없는 수평면에서 운동하는 물체에 운동 방향으로 작용한 힘을 시간에 따라 나타낸 것이고, 표는 물체의 질량과 처음 속도이다. **4초일 때 물체의 속력**은?',
    q: const [
      GraphSpec(tMax: 5, vMax: 12, tStep: 1, vStep: 2, tTicks: [1, 2, 3, 4], vTicks: [2, 4, 6, 8, 10], vTitle: 'F (N)', shapes: [GLine([(0, 0), (2, 10), (4, 0)], kBlue, w: 3.6)]),
      TableSpec([['질량 (kg)', '처음 속도 (m/s)'], ['2', '3']], colFlex: [1, 1]),
    ],
    sol: const [
      GraphSpec(tMax: 5, vMax: 12, tStep: 1, vStep: 2, grid: true, tTicks: [1, 2, 3, 4], vTicks: [2, 4, 6, 8, 10], vTitle: 'F (N)', shapes: [GPoly([(0, 0), (2, 10), (4, 0)], _fill), GLine([(0, 0), (2, 10), (4, 0)], kBlue, w: 3.6)], labels: [GLabel(2, 3.5, '넓이 20 N·s', color: dBlue, boxed: true, size: 15)]),
      TableSpec([['질량 (kg)', '처음 속도 (m/s)'], ['2', '3']], colFlex: [1, 1], hiRows: {1: kBlue}),
    ],
    choices: const ['5 m/s', '10 m/s', '13 m/s', '20 m/s', '23 m/s'],
    answer: 2,
    bubble: '삼각형 **넓이**로 충격량을 구하고, 질량으로 나눠 처음 속도에 더해요.',
    steps: ['충격량 = ${m(r'\frac{1}{2}')} × 4 × 10 = 20 N·s', '속도 변화 = 20 ÷ 2 = 10 m/s', '나중 속력 = 3 + 10 = **13 m/s**  → 정답'],
    trap: '10 m/s 는 **속도 변화량**이에요. 처음 3 m/s 로 움직이고 있었다는 표를 함께 읽어요.',
  ),
];
