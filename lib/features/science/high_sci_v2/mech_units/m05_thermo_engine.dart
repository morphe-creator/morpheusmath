// 단원 원고: 역학과 에너지 · 열역학 법칙과 열기관 · 엔트로피 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(P-V 순환 과정과 열효율 · 카르노 기관 에너지 흐름) → ③ 실전 → ④ 확장(엔트로피와 비가역 과정)
import '../units/kit.dart';

const _fill = Color(0x33EF8A1D);

/// 직사각형 순환 과정: 부피 1 → 1 + dv (L), 압력 100 → 100 + dp (kPa), A(1, 고압) → B → C → D (시계 방향)
GraphSpec _cycle(int dp, int dv, {bool sol = false}) {
  final v1 = 1.0, v2 = 1.0 + dv, p1 = 100.0, p2 = 100.0 + dp;
  return GraphSpec(
    tMax: v2 + 1,
    vMax: p2 + 100,
    tStep: 1,
    vStep: 100,
    tTicks: [for (var i = 1; i <= v2; i++) i.toDouble()],
    vTicks: [for (var v = 100; v <= p2; v += 100) v.toDouble()],
    tTitle: 'V (L)',
    vTitle: 'P (kPa)',
    grid: sol,
    shapes: [
      if (sol) GPoly([(v1, p1), (v1, p2), (v2, p2), (v2, p1)], _fill),
      GLine([(v1, p2), (v2, p2), (v2, p1), (v1, p1), (v1, p2)], kOrange, w: 3.4),
      GDots([(v1, p2), (v2, p2), (v2, p1), (v1, p1)], kOrange, r: 6),
    ],
    labels: sol
        ? [
            GLabel(v1, p2, 'A', color: dOrange, size: 16, anchor: Alignment.bottomCenter, nudge: const Offset(0, -8)),
            GLabel(v2, p2, 'B', color: dOrange, size: 16, anchor: Alignment.bottomCenter, nudge: const Offset(0, -8)),
            GLabel(v2, p1, 'C', color: dOrange, size: 16, anchor: Alignment.topCenter, nudge: const Offset(0, 8)),
            GLabel(v1, p1, 'D', color: dOrange, size: 16, anchor: Alignment.topCenter, nudge: const Offset(0, 8)),
            GLabel((v1 + v2) / 2, (p1 + p2) / 2, '한 일 ${dp * dv} J', color: dOrange, boxed: true, size: 15),
          ]
        : const [],
    caption: '순환 방향 : 왼쪽 위 → 오른쪽 위 → 오른쪽 아래 → 왼쪽 아래 (시계 방향)',
  );
}

TableSpec _heatIn(int q1, {int? e}) => TableSpec([
      const ['한 번 순환할 때', '값'],
      [r'흡수한 열 $Q_{1}$', '$q1 J'],
      ['열효율', e == null ? '?' : '$e %'],
    ], colFlex: const [3, 2], hiRows: e == null ? const {} : const {2: kOrange}, caption: 'kPa × L = J');

FlowSpec _carnot(int t1, int t2, int q1, {int? w}) => FlowSpec([
      FlowNode('고열원', sub: '${m('T_{1}')} = $t1 K', icon: Icons.local_fire_department_rounded),
      FlowNode('카르노 기관', sub: '${m('Q_{1}')} = $q1 J 흡수', icon: Icons.settings_rounded),
      FlowNode('저열원', sub: '${m('T_{2}')} = $t2 K', icon: Icons.ac_unit_rounded),
    ], edges: const ['열 흡수', '열 방출'], hi: w == null ? const {} : const {1}, notes: w == null ? const [] : ['효율 = 1 − $t2 ÷ $t1 = ${100 - 100 * t2 ~/ t1} %', '일 W = **$w J**, 방출 열 ${q1 - w} J'], caption: '카르노 기관의 에너지 흐름');

GraphSpec _triCycle({bool sol = false}) => GraphSpec(
      tMax: 4,
      vMax: 400,
      tStep: 1,
      vStep: 100,
      tTicks: const [1, 2, 3],
      vTicks: const [100, 200, 300],
      tTitle: 'V (L)',
      vTitle: 'P (kPa)',
      grid: sol,
      shapes: [
        if (sol) GPoly([(1, 300), (3, 300), (3, 100), for (var i = 0; i <= 30; i++) (3 - 2 * i / 30, 300 / (3 - 2 * i / 30))], _fill),
        const GLine([(1, 300), (3, 300), (3, 100)], kOrange, w: 3.4),
        GLine([for (var i = 0; i <= 30; i++) (3 - 2 * i / 30, 300 / (3 - 2 * i / 30))], kOrange, w: 3.4),
        const GDots([(1, 300), (3, 300), (3, 100)], kOrange, r: 6),
      ],
      labels: sol
          ? const [
              GLabel(1, 300, 'A', color: dOrange, size: 16, anchor: Alignment.bottomCenter, nudge: Offset(0, -8)),
              GLabel(3, 300, 'B', color: dOrange, size: 16, anchor: Alignment.bottomCenter, nudge: Offset(0, -8)),
              GLabel(3, 100, 'C', color: dOrange, size: 16, anchor: Alignment.centerLeft, nudge: Offset(8, 0)),
              GLabel(1.95, 112, '등온 C → A : ΔU = 0', color: dGreen, size: 14, boxed: true),
            ]
          : const [],
      caption: '이상 기체의 순환 A → B → C → A',
    );

final thermoEngineUnit = UnitSpec(
  area: SciArea.mechanics,
  badge: '역학-05',
  title: '열역학 법칙과 열기관 · 엔트로피',
  conceptTitle: '개념 · 열역학 제1 · 2법칙 · 열기관',
  conceptHint: '열과 일과 내부 에너지의 관계, 열기관의 효율과 엔트로피가 알려 주는 방향을 익혀요.',
  deepLabel: '역학과 에너지 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.local_fire_department_rounded, '자동차 엔진\n열 → 일'), (Icons.ac_unit_rounded, '냉장고\n열을 거꾸로'), (Icons.coffee_rounded, '식는 커피\n뜨거운 쪽 → 찬 쪽')], caption: '열의 흐름에는 방향이 있어요')],
      explain: '뜨거운 커피는 저절로 식지만, 식은 커피가 주변 열을 모아 저절로 뜨거워지는 일은 없어요. 열은 언제나 **높은 온도에서 낮은 온도로** 흐르고, 이 한쪽 방향을 알려 주는 것이 **열역학 제2법칙**이에요. 그래도 에너지의 총량은 언제나 보존되는데, 이것이 **열역학 제1법칙** ${m(r'Q = \Delta U + W')} 예요.',
      explainShort: '에너지 총량은 보존(**제1법칙** ${m(r'Q = \Delta U + W')}), 열은 뜨거운 쪽 → 찬 쪽(**제2법칙**).',
      say: '기체에 열 500 J 을 주었더니 기체가 바깥에 200 J 의 일을 했어요. 기체의 내부 에너지는 몇 J 늘었을까요?',
      sayShort: '열 500 J 받고 일 200 J 했으면 ΔU 는?',
      reply: '500 − 200 = 300 J 늘었어요',
      then: '맞아요! 받은 열이 **내부 에너지**와 **일**로 나뉘었어요. 이제 기체의 네 가지 과정과 열기관을 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      [
        GraphSpec(tMax: 7, vMax: 400, tStep: 1, vStep: 100, tTicks: const [1, 2, 3, 4, 5, 6], vTicks: const [100, 200, 300], tTitle: 'V (L)', vTitle: 'P (kPa)', grid: true, shapes: [
          const GLine([(2, 300), (6, 300)], kBlue, w: 3.2),
          const GLine([(2, 300), (2, 100)], kGreen, w: 3.2),
          GLine([for (var i = 0; i <= 30; i++) (2 + 4 * i / 30, 600 / (2 + 4 * i / 30))], kOrange, w: 3.2),
          GLine([for (var i = 0; i <= 30; i++) (2 + 2 * i / 30, 300 * _pow53(2 / (2 + 2 * i / 30)))], kPurple, w: 3.2),
          const GDots([(2, 300)], kInk),
        ], labels: const [
          GLabel(5, 300, '등압', color: dBlue, size: 15, anchor: Alignment.bottomCenter, nudge: Offset(0, -6)),
          GLabel(2, 150, '등적', color: dGreen, size: 15, anchor: Alignment.centerRight, nudge: Offset(-6, 0)),
          GLabel(5.6, 107, '등온', color: dOrange, size: 15, anchor: Alignment.bottomCenter, nudge: Offset(0, -6)),
          GLabel(4, 95, '단열', color: dPurple, size: 15, anchor: Alignment.topCenter, nudge: Offset(0, 6)),
        ], caption: '한 상태에서 출발하는 네 가지 과정'),
      ],
      intro: '기체가 변하는 네 가지 대표 과정이에요.',
      points: ['**등적** : W = 0 → ${m(r'Q = \Delta U')}', '**등압** : W = ${m(r'P\Delta V')} (그래프 아래 넓이)', '**등온** : ${m(r'\Delta U = 0')} → Q = W', '**단열** : Q = 0 → 팽창하면 W 만큼 내부 에너지 감소'],
      tone: kOrange,
    ),
    learnScreen(
      const [TableSpec([
        ['개념', '식', '뜻'],
        ['열효율', r'$e = W \div Q_{1}$', '받은 열 중 일의 비율'],
        ['에너지 보존', r'$Q_{1} = W + Q_{2}$', '버리는 열이 꼭 있음'],
        ['카르노 효율', r'$e = 1 - T_{2} \div T_{1}$', '최대 효율 (K)'],
        ['엔트로피', r'$\Delta S = Q \div T$', '무질서도'],
      ], colFlex: [3, 4, 4], caption: '열기관과 열역학 제2법칙')],
      intro: '열기관은 **열을 일로** 바꾸는 장치예요.',
      points: ['고열원에서 ${m('Q_{1}')} 흡수 → 일 W → 저열원에 ${m('Q_{2}')} 방출', '열효율 100 % 열기관은 **불가능** (제2법칙)', '같은 두 온도 사이에서는 **카르노 기관**이 가장 효율이 높아요', '고립계의 **엔트로피**는 줄어들지 않아요'],
      tone: kOrange,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.local_fire_department_rounded, '고열원\n600 K'), (Icons.settings_rounded, '카르노 기관\n효율은?'), (Icons.ac_unit_rounded, '저열원\n300 K')], caption: '절대 온도 (K) 로 계산')],
      ask: '고열원 **600 K**, 저열원 **300 K** 사이에서 작동하는 카르노 기관의 열효율은 몇 % 일까요?',
      reply: '1 − 300 ÷ 600 = 0.5 이니 50 % 예요',
      confirm: '정답! 카르노 효율은 **절대 온도**로만 정해져요. 두 열원 사이에서 이보다 효율이 높은 열기관은 만들 수 없어요.',
      summary: r'$Q = \Delta U + W$ · $e = W \div Q_{1}$ · $e_{\text{max}} = 1 - T_{2} \div T_{1}$',
    ),
  ],
  steps: [
    StepSpec(title: 'P-V 순환 과정과 열효율', kind: 'P-V 그래프 + 표', icon: Icons.loop_rounded, hint: '순환 그래프가 둘러싼 넓이가 한 번 순환할 때 기체가 한 일이에요. 흡수한 열로 나눠 효율을 구해요.', dialogue: [
      dataExplain(
        [_cycle(200, 2, sol: true), _heatIn(1000, e: 40)],
        explain: '자동차 엔진의 피스톤은 같은 동작을 수없이 되풀이해요. 기체가 처음 상태로 돌아오는 **순환 과정**에서는 내부 에너지가 처음과 같아서, 한 번 돌 때 한 알짜 일이 곧 P-V 그래프가 **둘러싼 넓이**예요. 시계 방향으로 돌면 팽창할 때 한 일이 압축될 때 받은 일보다 커서 바깥에 일을 해 줘요. 그래프의 직사각형은 압력 차 200 kPa × 부피 차 2 L = **400 J** 이에요. 흡수한 열이 1000 J 이니 열효율은 400 ÷ 1000 = **40 %** 예요.',
        explainShort: '순환 그래프가 **둘러싼 넓이** = 한 일 = 200 × 2 = 400 J. 효율 = 400 ÷ 1000 = **40 %**.',
        key: ['한 일 = 순환 그래프 내부 넓이', r'$e = W \div Q_{1}$'],
        tone: kOrange,
        keyColor: dOrange,
      ),
      dataCheck(
        [_cycle(200, 2, sol: true), _heatIn(1000, e: 40)],
        ask: '같은 열기관이 한 번 순환할 때 저열원으로 **버리는 열**은 몇 J 일까요?',
        askShort: '한 번 순환할 때 버리는 열은?',
        opts: [
          q('0 J', '버리는 열이 0 이면 효율 100 % 인데, 열역학 제2법칙에 따라 그런 열기관은 없어요.', s: '효율 100 % 는 불가능'),
          q('400 J', '400 J 은 기체가 **한 일**이에요. 버리는 열은 받은 열에서 일을 뺀 나머지예요.', s: '400 J 은 한 일'),
          q('600 J', '정답! ${m('Q_{1} = W + Q_{2}')} 에서 1000 = 400 + ${m('Q_{2}')}, ${m('Q_{2}')} = 600 J 이에요. 받은 열의 60 % 는 일로 바뀌지 못하고 **버려져요**.', ok: true),
          q('1000 J', '1000 J 은 받은 열 전체예요. 그중 400 J 은 일이 됐어요.', s: '받은 열 전체예요'),
        ],
      ),
    ], rule: rule([R('dp', 100, 300, 100), R('dv', 1, 3), R('e', 10, 50, 10)], {'dp': 300, 'dv': 2, 'e': 20}, valid: (p) => p['dp']! * p['dv']! * 100 % p['e']! == 0, (p) {
      final dp = p['dp']!, dv = p['dv']!, e = p['e']!, w = dp * dv, q1 = w * 100 ~/ e;
      return pi(
        stem: '그래프는 열기관 속 이상 기체가 한 번 순환하는 과정을, 표는 한 번 순환할 때 기체가 흡수한 열을 나타낸 것이다. **이 열기관의 열효율**은?',
        q: [_cycle(dp, dv), _heatIn(q1)],
        sol: [_cycle(dp, dv, sol: true), _heatIn(q1, e: e)],
        correct: e,
        wrong: [100 - e, e * 2, if ((dp + 100) * dv * 100 % q1 == 0) (dp + 100) * dv * 100 ~/ q1, e + 10],
        fill: 5,
        max: 100,
        unit: '%',
        bubble: '그래프가 **둘러싼 넓이**만 일이에요. 아래쪽 압력 100 kPa 부분까지 넣지 않아요.',
        steps: ['한 일 W = $dp kPa × $dv L = $w J', '효율 = $w ÷ $q1', '열효율 = **$e %**  → 정답'],
        trap: '위쪽 변 아래 넓이 전체(${(dp + 100) * dv} J)를 쓰면 안 돼요. 압축될 때 받은 일을 빼야 해서 **둘러싼 넓이**만 알짜 일이에요.',
      );
    })),
    StepSpec(title: '카르노 기관의 에너지 흐름', kind: '에너지 흐름 도식', icon: Icons.account_tree_rounded, hint: '두 열원의 절대 온도로 카르노 효율을 구하고, 흡수한 열에 곱해 일을 구해요.', dialogue: [
      dataExplain(
        [_carnot(600, 300, 900, w: 450)],
        explain: '물레방아는 물이 **높은 곳에서 낮은 곳으로** 떨어질 때 돌아가고, 높이 차가 클수록 일을 많이 해요. 열기관도 열이 고열원에서 저열원으로 흐르는 동안 일을 하고, 온도 차가 클수록 효율이 높아요. 이상적인 **카르노 기관**의 효율은 ${m(r'e = 1 - \frac{T_{2}}{T_{1}}')} 로 절대 온도만으로 정해져요. 도식에서 600 K 와 300 K 사이이니 효율은 1 − 300 ÷ 600 = **50 %** 예요. 900 J 을 흡수했으니 일은 900 × 0.5 = **450 J**, 나머지 450 J 은 저열원으로 버려져요.',
        explainShort: '카르노 효율 = 1 − 300 ÷ 600 = **50 %** → 일 = 900 × 0.5 = **450 J**, 버리는 열 450 J.',
        key: [r'$e = 1 - T_{2} \div T_{1}$', r'$W = eQ_{1}$'],
        tone: kOrange,
        keyColor: dOrange,
      ),
      dataCheck(
        [_carnot(600, 300, 900, w: 450)],
        ask: '저열원의 온도만 **200 K** 로 낮추고 똑같이 900 J 을 흡수하면, 카르노 기관이 하는 일은 몇 J 일까요?',
        askShort: '저열원 200 K 로 낮추면 일은?',
        opts: [
          q('300 J', '300 J 은 **버리는 열**이에요. 효율이 ${m(r'\frac{2}{3}')} 이니 일은 그보다 커요.', s: '300 J 은 버리는 열'),
          q('450 J', '450 J 은 300 K 일 때의 값이에요. 저열원이 차가워지면 효율이 올라가요.', s: '300 K 일 때 값'),
          q('600 J', '정답! 효율 = 1 − 200 ÷ 600 = ${m(r'\frac{2}{3}')} 이니 일은 900 × ${m(r'\frac{2}{3}')} = 600 J 이에요. 두 열원의 **온도 차가 클수록** 효율이 높아져요.', ok: true),
          q('900 J', '900 J 이 모두 일이 되려면 효율 100 % 여야 해요. 저열원이 0 K 가 아니면 불가능해요.', s: '효율 100 % 는 불가능'),
        ],
      ),
    ], rule: rule([R('t1', 400, 800, 100), R('t2', 200, 400, 100), R('q1', 200, 1200, 200)], {'t1': 800, 't2': 200, 'q1': 1200}, valid: (p) => p['t2']! < p['t1']! && p['t1'] != 700 && p['q1']! * (p['t1']! - p['t2']!) % p['t1']! == 0 && (100 * p['t2']!) % p['t1']! == 0, (p) {
      final t1 = p['t1']!, t2 = p['t2']!, q1 = p['q1']!, w = q1 * (t1 - t2) ~/ t1;
      return pi(
        stem: '도식은 두 열원 사이에서 작동하는 카르노 기관이 한 번 순환할 때의 에너지 흐름이다. **이 열기관이 한 번 순환할 때 하는 일**은?',
        q: [_carnot(t1, t2, q1)],
        sol: [_carnot(t1, t2, q1, w: w)],
        correct: w,
        wrong: [q1 - w, q1, if (q1 * (t1 - t2) % t2 == 0) q1 * (t1 - t2) ~/ t2, w * 2, w + 100],
        fill: 50,
        unit: 'J',
        bubble: '카르노 효율은 **절대 온도의 비**로 구하고, 흡수한 열에 곱해요.',
        steps: ['효율 = 1 − $t2 ÷ $t1 = ${100 - 100 * t2 ~/ t1} %', 'W = $q1 × ${100 - 100 * t2 ~/ t1} %', 'W = **$w J**  → 정답'],
        trap: '${q1 - w} J 은 저열원으로 **버리는 열** ${m('Q_{2}')} 예요. 효율을 곱한 것이 일이에요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '엔트로피와 비가역 과정',
  deepHint: '열이 저절로 흐르는 방향은 전체 엔트로피가 늘어나는 방향이에요.',
  deep: [
    deepScreen(
      const [FlowSpec([FlowNode('뜨거운 물체', sub: '600 K', icon: Icons.local_fire_department_rounded), FlowNode('차가운 물체', sub: '300 K', icon: Icons.ac_unit_rounded)], edges: ['열 600 J'], notes: [r'뜨거운 쪽 $\Delta S$ = −600 ÷ 600 = −1 J/K', r'차가운 쪽 $\Delta S$ = +600 ÷ 300 = +2 J/K'], caption: '열이 저절로 흐를 때')],
      say: '열 Q 가 온도 T 인 물체에 들어가면 엔트로피는 ${m(r'\frac{Q}{T}')} 만큼 늘어요. 같은 열이라도 **차가운 쪽이 더 많이** 늘어나서 전체 엔트로피는 증가해요.',
      formula: [ln('엔트로피 변화', size: 19, color: kGrey, bold: true), ln(r'$\Delta S = \frac{Q}{T}$', size: 30, bold: true, center: true, color: dPurple)],
      check: [ln(r'확인  −1 + 2 = +1 J/K > 0', size: 19), ln('전체 엔트로피 증가 → 저절로 일어나는 방향', size: 20)],
      subject: '역학과 에너지',
    ),
  ],
);

double _pow53(double x) {
  // x^(5/3) : 단열 과정 곡선 (단원자 이상 기체)
  final c = x * x;
  return c / _cbrt(x);
}

double _cbrt(double x) {
  var y = x;
  for (var i = 0; i < 30; i++) {
    y = y - (y * y * y - x) / (3 * y * y);
  }
  return y;
}

// ───────── 실전(모의고사 참고 심화) ─────────
final _mock = [
  combo(
    title: '그래프 + 표 · 순환 과정의 세 단계',
    stem: '그래프는 일정량의 이상 기체가 A → B → C → A 를 따라 순환하는 과정의 압력과 부피이고, 표는 각 상태의 부피와 압력이다. A → B 는 등압, B → C 는 등적, C → A 는 등온 과정이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [
      _triCycle(),
      const TableSpec([['상태', 'A', 'B', 'C'], ['부피 (L)', '1', '3', '3'], ['압력 (kPa)', '300', '300', '100']], colFlex: [3, 2, 2, 2]),
    ],
    sol: [
      _triCycle(sol: true),
      const TableSpec([['과정', 'A → B', 'B → C', 'C → A'], ['종류', '등압', '등적', '등온'], ['W', '600 J', '0', '−'], ['ΔU', '증가', '감소', '0']], colFlex: [1, 1, 1, 1], hiRows: {2: kOrange, 3: kGreen}),
    ],
    boxes: [
      bx('A → B 과정에서 기체는 열을 흡수한다.', true, '등압 팽창: 부피가 늘며 일을 하고(300 × 2 = 600 J) 온도도 올라가 ΔU > 0 → Q = ΔU + W > 0 이에요.'),
      bx('B → C 과정에서 기체가 한 일은 0 이다.', true, '부피가 변하지 않는 **등적** 과정이라 W = 0 이에요.'),
      bx('C → A 과정에서 기체의 내부 에너지는 증가한다.', false, '**등온** 과정이라 온도가 그대로 → ΔU = 0 이에요. 압축되며 받은 일만큼 열을 **방출**해요.'),
    ],
    bubble: '과정마다 **W(부피 변화) · ΔU(온도 변화) · Q** 를 차례로 따져요.',
    trap: 'C → A 에서 압력이 커지니 내부 에너지도 커질 것 같지만, 이상 기체의 내부 에너지는 **온도**로만 정해져요.',
  ),
  multi(
    title: '막대 + 표 · 카르노 기관과 저열원 온도',
    stem: '그래프는 카르노 기관이 한 번 순환할 때 고열원에서 흡수한 열과 저열원으로 방출한 열이고, 표는 고열원의 온도이다. **저열원의 절대 온도**는?',
    q: const [
      BarSpec([BarItem(r'흡수한 열 $Q_{1}$', 1200, color: kRed), BarItem(r'방출한 열 $Q_{2}$', 400, color: kBlue)], yMax: 1400, yStep: 200, yTitle: '열 (J)'),
      TableSpec([['열원', '절대 온도'], ['고열원', '600 K'], ['저열원', '?']], colFlex: [1, 1]),
    ],
    sol: const [
      BarSpec([BarItem(r'흡수한 열 $Q_{1}$', 1200, color: kRed), BarItem(r'방출한 열 $Q_{2}$', 400, color: kBlue)], yMax: 1400, yStep: 200, yTitle: '열 (J)', hi: {0, 1}, caption: '일 W = 1200 − 400 = 800 J'),
      TableSpec([['열원', '절대 온도'], ['고열원', '600 K'], ['저열원', '200 K']], colFlex: [1, 1], hiRows: {2: kBlue}),
    ],
    choices: const ['100 K', '200 K', '300 K', '400 K', '600 K'],
    answer: 1,
    bubble: '카르노 기관에서는 ${m(r'\frac{Q_{2}}{Q_{1}} = \frac{T_{2}}{T_{1}}')} 이에요.',
    steps: ['효율 = 1 − 400 ÷ 1200 = ${m(r'\frac{2}{3}')}', '${m(r'\frac{T_{2}}{T_{1}} = \frac{Q_{2}}{Q_{1}}')} = ${m(r'\frac{1}{3}')}', '${m('T_{2}')} = 600 × ${m(r'\frac{1}{3}')} = **200 K**  → 정답'],
    trap: '효율 ${m(r'\frac{2}{3}')} 을 온도 비로 착각하면 400 K 가 나와요. 온도 비는 **방출 열 ÷ 흡수 열**과 같아요.',
  ),
];
