// 단원 원고: 화학Ⅰ · 산화 · 환원 반응과 반응열 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(전자 이동 · 산화수 · 발열/흡열) → ② Step(산화수 표 · 열량계 표 + 온도 그래프) → ③ 실전 → ④ 확장(손난로 · 냉찜질 팩)
import 'kit.dart';

/// 산화수 문제 풀: (화학식, 대상 원소, 산화수, 계산 근거)
const _ox = [
  (r'H_{2}O', 'O', -2, 'H 2개 = +2 → O = −2'),
  (r'H_{2}O_{2}', 'O', -1, 'H 2개 = +2 → O 2개 = −2'),
  (r'NH_{3}', 'N', -3, 'H 3개 = +3 → N = −3'),
  (r'HNO_{3}', 'N', 5, '+1 + N + (−6) = 0'),
  (r'NO_{2}', 'N', 4, 'N + (−4) = 0'),
  (r'CH_{4}', 'C', -4, 'H 4개 = +4 → C = −4'),
  (r'CO_{2}', 'C', 4, 'C + (−4) = 0'),
  (r'CO', 'C', 2, 'C + (−2) = 0'),
  (r'H_{2}SO_{4}', 'S', 6, '+2 + S + (−8) = 0'),
  (r'SO_{2}', 'S', 4, 'S + (−4) = 0'),
  (r'H_{2}S', 'S', -2, 'H 2개 = +2 → S = −2'),
  (r'KMnO_{4}', 'Mn', 7, '+1 + Mn + (−8) = 0'),
  (r'MnO_{2}', 'Mn', 4, 'Mn + (−4) = 0'),
  (r'Fe_{2}O_{3}', 'Fe', 3, '2Fe + (−6) = 0'),
  (r'FeO', 'Fe', 2, 'Fe + (−2) = 0'),
  (r'K_{2}Cr_{2}O_{7}', 'Cr', 6, '+2 + 2Cr + (−14) = 0'),
  (r'Cl_{2}', 'Cl', 0, '홑원소 물질 = 0'),
  (r'HCl', 'Cl', -1, 'H = +1 → Cl = −1'),
  (r'HClO', 'Cl', 1, '+1 + Cl + (−2) = 0'),
  (r'NaH', 'H', -1, '금속 수소화물 : Na = +1'),
  (r'CuO', 'Cu', 2, 'Cu + (−2) = 0'),
  (r'Al_{2}O_{3}', 'Al', 3, '2Al + (−6) = 0'),
];

String _sg(int v) => v > 0 ? '+$v' : v < 0 ? '−${-v}' : '0';

TableSpec _oxTable(int i, {bool sol = false}) {
  final (f, el, v, how) = _ox[i];
  return TableSpec([
    const ['항목', '내용'],
    ['화학식', chem(f)],
    ['대상 원소', el],
    ['산화수', sol ? _sg(v) : '?'],
    if (sol) ['근거', how],
  ], colFlex: const [4, 6], hiRows: sol ? const {3: kPurple} : const {}, caption: '규칙 : H = +1, O = −2, 전체 합 = 0');
}

const _rules = TableSpec([
  ['원소 · 경우', '산화수'],
  ['홑원소 물질', '0'],
  ['H (화합물 속)', '+1'],
  ['O (화합물 속)', '−2'],
  ['1족 · 2족 금속', '+1 · +2'],
], colFlex: [6, 4], caption: '예외 : 과산화물 O = −1, 금속 수소화물 H = −1');

/// 열량계: 물 m g, 온도 변화 dt (°C), 녹인 양 n (×0.1 mol), up = 발열
TableSpec _cal(int mw, int dt, int n, bool up, {bool sol = false}) {
  final qj = 4 * mw * dt;
  return TableSpec([
    const ['측정 항목', '값'],
    ['물의 질량', '$mw g'],
    ['온도 변화', '${up ? '+' : '−'}$dt °C'],
    ['녹인 물질', '0.$n mol'],
    if (sol) ['출입한 열량', '${qj ~/ 1000} kJ'],
    if (sol) ['1 mol 당 열량', '${qj ~/ (100 * n)} kJ'],
  ], colFlex: const [5, 5], hiRows: sol ? const {5: kPurple} : const {}, caption: r'물의 비열 $4 \text{ J/(g} \cdot \text{°C)}$ (가정)');
}

GraphSpec _temp(int dt, bool up, {bool sol = false}) {
  final end = up ? 20.0 + dt : 20.0 - dt;
  return GraphSpec(
    tMax: 8,
    vMax: 40,
    tStep: 2,
    vStep: 10,
    grid: sol,
    tTicks: const [2, 4, 6],
    vTicks: [end, 20.0]..sort(),
    vTitle: '온도 (°C)',
    tTitle: '시간 (분)',
    shapes: [
      GLine([(0, 20), (1, 20), (3, end), (8, end)], up ? kRed : kBlue, w: 3.6),
      if (sol) GLine([(3, 20), (3, end)], kPurple, w: 1.8, dashed: true),
    ],
    labels: sol ? [GLabel(5.5, (20 + end) / 2, up ? '발열 : 온도 상승' : '흡열 : 온도 하강', color: up ? kRed : kBlue, boxed: true, size: 14)] : const [],
    caption: '물질을 녹인 뒤 용액의 온도',
  );
}

final redoxHeatUnit = UnitSpec(
  area: SciArea.chemistry,
  badge: '화학1-06',
  title: '산화 · 환원 반응과 반응열',
  conceptTitle: '개념 · 전자를 주고받는 반응',
  conceptHint: '전자를 잃고 얻는 산화 · 환원을 산화수로 따지고, 반응에서 드나드는 열(발열 · 흡열)을 측정해요.',
  deepLabel: '화학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.build_rounded, '녹스는 못\n철이 산소와 만남'), (Icons.local_fire_department_rounded, '손난로\n철 가루가 산화'), (Icons.ac_unit_rounded, '냉찜질 팩\n녹으며 열 흡수')], caption: '생활 속 산화 · 환원과 반응열')],
      explain: '못이 녹스는 것은 철 원자가 산소에게 **전자를 빼앗기는** 과정이에요. 전자를 잃으면 **산화**, 얻으면 **환원**이라 하고, 한쪽이 잃은 전자를 다른 쪽이 받으니 둘은 **항상 동시에** 일어나요. 손난로가 따뜻해지는 것도 철 가루가 빠르게 산화되며 **열을 내놓는**(발열) 덕분이에요. 반대로 냉찜질 팩은 물질이 녹으면서 주변 열을 **빼앗아**(흡열) 차가워져요.',
      explainShort: '전자 잃음 = **산화**, 얻음 = **환원**(동시에!). 손난로 = 발열, 냉찜질 팩 = 흡열.',
      say: '산화가 일어날 때 환원도 반드시 함께 일어나는 이유는 무엇일까요?',
      sayShort: '산화와 환원이 동시에 일어나는 이유는?',
      reply: '잃은 전자를 누군가 받아야 하니까요',
      then: '정확해요! 전자를 추적하는 도구, **산화수**를 배워 볼게요.',
    ),
    learnScreen(
      more: true,
      [_rules, _oxTable(11, sol: true)],
      intro: '산화수는 전자를 완전히 주고받았다고 가정한 **가상의 전하**예요.',
      points: ['산화수 **증가** = 산화, **감소** = 환원', '화합물 속 산화수의 합 = 0, 이온은 = 이온의 전하', '${chem(r'KMnO_{4}')} : +1 + Mn + 4 × (−2) = 0 → Mn = +7', '산화제 = 자신은 환원, 환원제 = 자신은 산화'],
      tone: kPurple,
    ),
    learnScreen(
      [_cal(100, 5, 1, true, sol: true), _temp(5, true, sol: true)],
      intro: '반응열은 주변 물의 온도 변화로 측정해요.',
      points: ['발열 반응 : 주변 온도 **상승**, ${m(r'\Delta H < 0')}', '흡열 반응 : 주변 온도 **하강**, ${m(r'\Delta H > 0')}', '열량 ${m(r'Q = c m \Delta t')} (c = 비열)', '1 mol 당 열량 = Q ÷ 녹인 몰수'],
      tone: kPurple,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.whatshot_rounded, '메테인 연소'), (Icons.water_drop_rounded, '질산 암모늄 용해')], caption: '어느 쪽이 흡열일까?')],
      ask: '질산 암모늄을 물에 녹였더니 비커가 차가워졌어요. 발열일까요, 흡열일까요?',
      reply: '주변 열을 빼앗았으니 흡열이에요',
      confirm: '정답! 주변(물)의 온도가 내려갔다는 건 반응계가 열을 **흡수**했다는 뜻이에요. 그래서 ${m(r'\Delta H > 0')} 이에요.',
      summary: '산화수 증가 = 산화 · 감소 = 환원 · Q = cmΔt',
    ),
  ],
  steps: [
    StepSpec(title: '산화수 구하기', kind: '산화수 표', icon: Icons.swap_horiz_rounded, hint: 'H = +1, O = −2 를 먼저 넣고 합이 0 이 되게 맞춰요.', dialogue: [
      dataExplain(
        [_rules, _oxTable(8, sol: true)],
        explain: '산화수 구하기는 **가계부 맞추기**와 같아요. 전체 합이 0 이 되어야 하는 장부에 이미 값이 정해진 항목(H 는 +1, O 는 −2)을 먼저 적고, 남은 칸을 채우면 돼요. ${chem(r'H_{2}SO_{4}')} 라면 H 2개가 +2, O 4개가 −8 이니 S 는 +6 이어야 합이 0 이 돼요. 같은 S 라도 ${chem(r'H_{2}S')} 에서는 −2 이니, 산화수는 원소가 아니라 **어떤 화합물 속에 있느냐**로 정해져요. 위 규칙 표의 순서대로 적용하면 실수가 줄어요.',
        explainShort: '합 = 0 장부 맞추기. ${chem(r'H_{2}SO_{4}')} : +2 + S − 8 = 0 → S = **+6**.',
        key: ['H = +1 · O = −2 먼저', '화합물 합 = 0'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_rules, _oxTable(8, sol: true)],
        ask: '같은 방법으로 ${chem(r'SO_{2}')} 에서 S 의 산화수를 구하면 얼마일까요?',
        askShort: '${chem(r'SO_{2}')} 에서 S 의 산화수는?',
        opts: [
          q('−2', '−2 는 ${chem(r'H_{2}S')} 처럼 S 가 수소와 결합할 때의 값이에요. ${chem(r'SO_{2}')} 에서는 O 가 S 의 전자를 끌어가요.', s: '황화 수소일 때 값이에요'),
          q('+2', '+2 는 O 를 1개로 센 값이에요. O 가 **2개**라 −4 를 상쇄해야 해요.', s: 'O 개수를 다시 세요'),
          q('+4', '정답! O 2개가 −4 이니 S + (−4) = 0 에서 S = **+4** 예요. ${chem(r'H_{2}SO_{4}')}(+6)보다 작아서, ${chem(r'SO_{2}')} → ${chem(r'H_{2}SO_{4}')} 변화는 S 가 **산화**된 거예요.', ok: true),
          q('+6', '+6 은 ${chem(r'H_{2}SO_{4}')} 에서의 값이에요. 화합물이 바뀌면 산화수도 다시 계산해야 해요.', s: '황산일 때 값이에요'),
        ],
      ),
    ], rule: rule([R('i', 0, _ox.length - 1)], {'i': 8}, (p) {
      final i = p['i']!;
      final (f, el, v, how) = _ox[i];
      return pi(
        stem: '자료 2 의 화합물 ${chem(f)} 에서 **$el 의 산화수**는? (자료 1 의 규칙을 이용한다.)',
        q: [_rules, _oxTable(i)],
        sol: [_rules, _oxTable(i, sol: true)],
        correct: v,
        wrong: [-v, v + 2, v - 2, v + 1],
        fill: 1,
        min: -4,
        max: 7,
        unit: '',
        bubble: '값이 정해진 원소(H, O, 1족 · 2족)를 먼저 넣고, **합 = 0** 이 되게 $el 을 맞춰요.',
        steps: [how, '$el = ${_sg(v)}', '산화수 = **${_sg(v)}**  → 정답'],
        trap: v < 0 ? '$el 보다 H 가 전자를 덜 끌어요. 부호를 **음수**로 잡아야 해요.' : '원자 **개수**를 곱하는 것을 잊지 마세요. O 가 여러 개면 −2 × 개수예요.',
      );
    })),
    StepSpec(title: '열량계로 반응열 구하기', kind: '열량계 표 + 온도 그래프', icon: Icons.thermostat_rounded, hint: 'Q = 비열 × 질량 × 온도 변화, 그다음 몰수로 나눠요.', dialogue: [
      dataExplain(
        [_cal(100, 5, 1, true, sol: true), _temp(5, true, sol: true)],
        explain: '열량계는 반응이 내놓은 열을 **물이 대신 받아 적는 장부**예요. 물 1 g 의 온도를 1 °C 올리는 데 약 4 J 이 필요하다고 하면, 물 100 g 이 5 °C 오를 때 받은 열은 4 × 100 × 5 = 2000 J, 곧 **2 kJ** 이에요. 이 열은 0.1 mol 이 녹으며 낸 것이니 1 mol 당으로 바꾸면 2 ÷ 0.1 = **20 kJ** 이에요. 그래프에서 온도가 **올라가면** 반응이 열을 내놓은 발열, 내려가면 열을 빼앗은 흡열로 읽어요. 평평해진 최종 온도와 처음 온도의 차이가 온도 변화예요.',
        explainShort: 'Q = 4 × 100 × 5 = 2 kJ → 0.1 mol 로 나누면 1 mol 당 **20 kJ**(온도 상승 = 발열).',
        key: [r'$Q = c m \Delta t$', '1 mol 당 = Q ÷ 몰수'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_cal(100, 5, 1, true, sol: true), _temp(5, true, sol: true)],
        ask: '같은 물질 **0.2 mol** 을 물 100 g 에 녹이면 온도는 몇 °C 오를까요? (1 mol 당 열량은 같아요)',
        askShort: '0.2 mol 을 물 100 g 에 녹이면 몇 °C 상승?',
        opts: [
          q('2.5 °C', '2.5 °C 는 몰수가 늘었는데 거꾸로 나눈 값이에요. 녹인 양이 많을수록 나오는 열도 많아요.', s: '양이 늘면 열도 늘어요'),
          q('5 °C', '5 °C 는 0.1 mol 일 때예요. 녹인 양이 2배이니 나오는 열도 2배예요.', s: '0.1 mol 일 때 값이에요'),
          q('10 °C', '정답! 0.2 mol × 20 kJ = 4 kJ = 4000 J 이고, 4000 ÷ (4 × 100) = **10 °C** 예요. 같은 물에 열이 2배 들어가니 온도 변화도 **2배**예요.', ok: true),
          q('20 °C', '20 °C 는 열을 4배로 계산한 값이에요. 물의 양은 그대로이고 열만 2배예요.', s: '열은 2배만 늘어요'),
        ],
      ),
    ], rule: rule([R('mw', 50, 250, 50), R('dt', 5, 10, 5), R('n', 1, 2), R('up', 0, 1)], {'mw': 100, 'dt': 5, 'n': 1, 'up': 1}, (p) {
      final mw = p['mw']!, dt = p['dt']!, n = p['n']!, up = p['up']! == 1;
      final per = 4 * mw * dt ~/ (100 * n);
      return pi(
        stem: '표와 그래프는 어떤 물질을 물에 녹일 때의 측정 결과이다. 이 물질 **1 mol 이 녹을 때 ${up ? '방출하는' : '흡수하는'} 열량**은? (물의 비열 4 J/(g · °C))',
        q: [_cal(mw, dt, n, up), _temp(dt, up)],
        sol: [_cal(mw, dt, n, up, sol: true), _temp(dt, up, sol: true)],
        correct: per,
        wrong: [per * 2, per ~/ 2, 4 * mw * dt ~/ 1000, per + 10],
        fill: 5,
        unit: 'kJ',
        bubble: '물이 받은(잃은) 열 ${m(r'Q = c m \Delta t')} 를 먼저 구하고 **몰수로 나눠** 1 mol 당으로 바꿔요.',
        steps: ['Q = 4 × $mw × $dt = ${4 * mw * dt} J', '1 mol 당 = ${(4 * mw * dt) / 1000} kJ ÷ 0.$n'.replaceAll('.0 kJ', ' kJ'), '${up ? '발열' : '흡열'} **$per kJ**  → 정답'],
        trap: '구한 Q 는 0.$n mol 에 대한 값이에요. **1 mol 당**으로 바꾸려면 몰수로 나눠야 해요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '산화 · 환원 적정',
  deepHint: '산화제와 환원제가 주고받는 전자 수가 같아지는 점을 이용해 농도를 구해요.',
  deep: [
    deepScreen(
      const [TableSpec([['물질', '산화수 변화', '전자'], ['Mn', '+7 → +2', '5개 얻음'], ['Fe', '+2 → +3', '1개 잃음']], colFlex: [3, 4, 4], caption: '전자 수를 맞추면 Mn : Fe = 1 : 5')],
      say: '과망가니즈산 이온 1개는 전자 5개를 받고, 철(Ⅱ) 이온 1개는 전자 1개만 내놓아요. 그래서 둘은 **1 : 5** 로 반응해요. 주고받은 전자 수가 같아야 한다는 원리가 산화 · 환원 반응식 계수 맞추기의 핵심이에요.',
      formula: [ln('반응식', size: 19, color: kGrey, bold: true), ln(r'$\text{MnO}_{4}^{-} + 5\text{Fe}^{2+} + 8\text{H}^{+} \to \text{Mn}^{2+} + 5\text{Fe}^{3+} + 4\text{H}_{2}\text{O}$', size: 22, bold: true, center: true, color: dPurple)],
      check: [ln('확인  잃은 전자 수 = 얻은 전자 수', size: 19)],
      subject: '화학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
BarSpec _eBar({bool sol = false}) => BarSpec([
      BarItem(r'Mn ($+7 \to +2$)', 5, color: sol ? kBlue : kPurple),
      BarItem(r'Fe ($+2 \to +3$)', 1, color: sol ? kRed : kPurple),
    ], yMax: 6, yStep: 1, yTitle: '전자 수 (개)', hi: sol ? const {0, 1} : const {}, caption: sol ? 'Mn 은 얻고, Fe 는 잃어요' : null);

final _mock = [
  combo(
    title: '반응식 표 · 산화수 변화',
    stem: '표는 두 가지 반응의 반응식이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [
      TableSpec([['반응', '반응식'], ['(가)', '${chem(r'2Mg + O_{2}')} ${m(r'\to')} ${chem(r'2MgO')}'], ['(나)', '${chem(r'CuO + H_{2}')} ${m(r'\to')} ${chem(r'Cu + H_{2}O')}']], colFlex: const [2, 7]),
    ],
    sol: [
      TableSpec([['반응', '반응식', '산화수 변화'], ['(가)', '${chem(r'2Mg + O_{2}')} ${m(r'\to')} ${chem(r'2MgO')}', 'Mg 0 → +2'], ['(나)', '${chem(r'CuO + H_{2}')} ${m(r'\to')} ${chem(r'Cu + H_{2}O')}', 'Cu +2 → 0']], colFlex: const [2, 7, 4], hiRows: const {1: kRed, 2: kBlue}),
    ],
    boxes: [
      bx('(가)에서 Mg 은 산화된다.', true, 'Mg 의 산화수가 0 → +2 로 **증가**했으니 산화예요.'),
      bx('(나)에서 ${chem(r'H_{2}')} 는 산화제이다.', false, '${chem(r'H_{2}')} 의 H 는 0 → +1 로 산화되므로 **환원제**예요. 산화제는 CuO 예요.'),
      bx('(나)에서 Cu 1 mol 이 생성될 때 이동한 전자는 2 mol 이다.', true, 'Cu 의 산화수가 +2 → 0 이니 Cu 1개당 전자 **2개**를 얻어요.'),
    ],
    bubble: '반응 전후 **산화수 변화**를 적고, 증가 = 산화, 감소 = 환원으로 판단해요.',
    trap: '산화된 물질이 **환원제**예요. 이름과 역할이 반대라 헷갈리기 쉬워요.',
  ),
  multi(
    title: '표 + 막대 · 산화 · 환원 적정',
    stem: '표는 실험 조건, 그래프는 이온 1개가 반응에서 주고받는 전자 수이다. 0.5 M ${ion('Fe', '2+')} 수용액 10 mL 를 모두 반응시키는 데 필요한 0.1 M ${m(r'\text{MnO}_{4}^{-}')} 수용액의 **부피**는?',
    q: [
      const TableSpec([['용액', '몰 농도 (M)', '부피 (mL)'], ['철(Ⅱ) 이온', '0.5', '10'], ['과망가니즈산 이온', '0.1', '?']], colFlex: [5, 3, 3]),
      _eBar(),
    ],
    sol: [
      const TableSpec([['용액', '몰 농도 (M)', '부피 (mL)'], ['철(Ⅱ) 이온', '0.5', '10'], ['과망가니즈산 이온', '0.1', '10']], colFlex: [5, 3, 3], hiRows: {2: kPurple}),
      _eBar(sol: true),
    ],
    choices: const ['5 mL', '10 mL', '20 mL', '25 mL', '50 mL'],
    answer: 1,
    bubble: 'Fe 가 잃은 전자 수 = Mn 이 얻은 전자 수가 되도록 몰수 비를 구해요.',
    steps: ['Fe 의 전자 = 0.5 × 10 × 1 = 5 mmol', 'Mn 1개는 전자 5개 → Mn 1 mmol 필요', '부피 = 1 ÷ 0.1 = **10 mL**  → 정답'],
    trap: '50 mL 는 1 : 1 로 반응한다고 본 값이에요. Mn 하나가 전자 **5개**를 받아요.',
  ),
];
