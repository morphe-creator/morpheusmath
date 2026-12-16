// 단원 원고: 화학Ⅰ · 화학 반응식과 양적 관계 · 몰 농도 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(반응 전후 몰 표 · 희석 표 + 막대) → ③ 실전 → ④ 확장(기체 반응 법칙)
import 'kit.dart';

/// 반응식 (A, B, C, 계수 a, b, c, 반응식 문자열)
final _rx = [
  (r'N_{2}', r'H_{2}', r'NH_{3}', 1, 3, 2),
  (r'H_{2}', r'O_{2}', r'H_{2}O', 2, 1, 2),
  (r'CO', r'O_{2}', r'CO_{2}', 2, 1, 2),
];

String _eq(int r) {
  final (a, b, c, ka, kb, kc) = _rx[r];
  String co(int k) => k == 1 ? '' : '$k';
  return '${co(ka)}${chem(a)} + ${co(kb)}${chem(b)} → ${co(kc)}${chem(c)}';
}

/// 반응 전후 몰 표. sol 이면 반응 · 반응 후 줄까지
TableSpec _molTable(int r, int na, int nb, {bool sol = false}) {
  final (a, b, c, ka, kb, kc) = _rx[r];
  // 반응 진행 정도 x (분수 피하려고 2배 단위로 계산 후 정수 확인)
  final x = na * kb <= nb * ka ? na / ka : nb / kb;
  String f(double v) => fmtNum(double.parse(v.toStringAsFixed(2)));
  return TableSpec([
    ['구분', chem(a), chem(b), chem(c)],
    ['반응 전 (mol)', '$na', '$nb', '0'],
    if (sol) ['반응 (mol)', '−${f(ka * x)}', '−${f(kb * x)}', '+${f(kc * x)}'],
    if (sol) ['반응 후 (mol)', f(na - ka * x), f(nb - kb * x), f(kc * x)],
  ], colFlex: const [5, 3, 3, 3], hiRows: sol ? const {3: kPurple} : const {}, caption: _eq(r));
}

/// 희석 표: 처음 (M1, V1) → 나중 M2
TableSpec _dil(int m1, int v1, int m2, {int? add}) => TableSpec([
      const ['용액', '몰 농도 (M)', '부피 (mL)', '용질 (mmol)'],
      ['처음', '$m1', '$v1', add == null ? '?' : '${m1 * v1}'],
      ['물 추가 후', '$m2', add == null ? '?' : '${v1 + add}', add == null ? '?' : '${m1 * v1}'],
    ], colFlex: const [4, 4, 4, 4], hiRows: add == null ? const {} : const {2: kPurple}, caption: '같은 용질 · 물만 더 넣음');

BarSpec _dilBar(int n, {bool sol = false}) => BarSpec([BarItem('처음', n.toDouble(), color: kPurple), BarItem('물 추가 후', n.toDouble(), color: kBlue)], yMax: n * 1.4, yStep: (n * 1.4 / 4).roundToDouble(), yTitle: '용질의 양 (mmol)', hi: sol ? const {0, 1} : const {}, caption: sol ? '희석해도 용질의 양은 그대로' : null);

final stoichUnit = UnitSpec(
  area: SciArea.chemistry,
  badge: '화학1-02',
  title: '화학 반응식과 양적 관계 · 몰 농도',
  conceptTitle: '개념 · 계수 비 = 몰 비',
  conceptHint: '반응식의 계수로 양적 관계를 세우고, 한계 반응물과 용액의 몰 농도 · 희석으로 이어요.',
  deepLabel: '화학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.bakery_dining_rounded, '샌드위치 1개\n빵 2장 + 햄 1장'), (Icons.inventory_2_rounded, '빵 10장 · 햄 3장'), (Icons.no_food_rounded, '햄이 먼저 떨어져요\n빵 4장 남음')], caption: '한계 반응물은 먼저 바닥나는 재료')],
      explain: '샌드위치 1개에 빵 2장과 햄 1장이 필요하다면, 빵 10장과 햄 3장으로는 샌드위치를 3개밖에 못 만들어요. 햄이 **먼저 떨어지기** 때문이에요. 화학 반응도 똑같이 반응식의 **계수 비**대로만 반응하고, 먼저 바닥나는 반응물(**한계 반응물**)이 생성물의 양을 정해요.',
      explainShort: '계수 비대로만 반응해요. **먼저 바닥나는** 반응물(한계 반응물)이 생성물의 양을 정해요.',
      say: '${chem(r'2H_{2}')} + ${chem(r'O_{2}')} → ${chem(r'2H_{2}O')} 에서 ${chem(r'H_{2}')} 4 mol 과 ${chem(r'O_{2}')} 3 mol 을 반응시키면 무엇이 남을까요?',
      sayShort: '${chem(r'H_{2}')} 4 mol + ${chem(r'O_{2}')} 3 mol → 남는 것은?',
      reply: '${chem(r'H_{2}')} 4 mol 이 ${chem(r'O_{2}')} 2 mol 과 반응하니 ${chem(r'O_{2}')} 1 mol 이 남아요',
      then: '맞아요! 이제 반응식의 양적 관계와 몰 농도를 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      [_molTable(0, 2, 3, sol: true)],
      intro: '반응식의 **계수 비 = 몰 비** (기체는 부피 비) 예요.',
      points: ['반응 전 · 반응 · 반응 후로 **표를 세워** 계산해요', '반응 줄은 계수 비 그대로, 반응물은 −, 생성물은 +', '각 반응물 ÷ 계수 → 가장 작은 쪽이 **한계 반응물**', '질량 보존 : 반응 전후 원자의 종류와 수가 같아요'],
      tone: kPurple,
    ),
    learnScreen(
      [_dil(2, 100, 1, add: 100)],
      intro: '용액에서는 **몰 농도**로 양을 세요.',
      points: ['몰 농도 (M) = 용질의 양 (mol) ÷ 용액의 부피 (L)', '용질의 양 = 몰 농도 × 부피 (M × mL = mmol)', '물을 넣어 묽혀도 **용질의 양은 그대로**', '희석 : ${m(r'M_{1}V_{1} = M_{2}V_{2}')}'],
      tone: kPurple,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.science_rounded, '0.5 M 포도당 수용액\n200 mL'), (Icons.scale_rounded, '포도당의 양은?')], caption: '몰 농도 → 몰')],
      ask: '0.5 M 포도당 수용액 **200 mL** 에 들어 있는 포도당은 몇 mol 일까요?',
      reply: '0.5 × 0.2 L = 0.1 mol 이에요',
      confirm: '정답! 부피를 **L 로 바꿔** 곱하는 것이 핵심이에요. mL 로 곱하면 mmol(100 mmol) 이 되고, 둘은 같은 양이에요.',
      summary: r'계수 비 = 몰 비 · 한계 반응물 · $M_{1}V_{1} = M_{2}V_{2}$',
    ),
  ],
  steps: [
    StepSpec(title: '한계 반응물과 생성물의 양', kind: '반응 전후 몰 표', icon: Icons.table_chart_rounded, hint: '반응물 ÷ 계수가 작은 쪽이 한계 반응물. 그 양으로 생성물을 계산해요.', dialogue: [
      dataExplain(
        [_molTable(0, 2, 3, sol: true)],
        explain: '${chem(r'N_{2}')} 1개가 ${chem(r'H_{2}')} 3개와 짝을 이뤄 ${chem(r'NH_{3}')} 2개를 만드는 "조립 설명서" 가 반응식이에요. 그래서 각 반응물을 **계수로 나눈 값**이 "설명서를 몇 번 따라 할 수 있는가" 예요. ${chem(r'N_{2}')} 2 mol ÷ 1 = 2번, ${chem(r'H_{2}')} 3 mol ÷ 3 = 1번이니 ${chem(r'H_{2}')} 가 먼저 바닥나는 **한계 반응물**이고 반응은 1번만 일어나요. 표의 반응 줄은 계수 비대로 −1, −3, +2 이고, 반응 후에는 ${chem(r'N_{2}')} 1 mol 이 남고 ${chem(r'NH_{3}')} **2 mol** 이 생겨요. 생성물의 양은 넉넉한 쪽이 아니라 **바닥난 쪽**이 정해요.',
        explainShort: '반응물 ÷ 계수 → 작은 쪽이 **한계 반응물**. ${chem(r'H_{2}')} 3 ÷ 3 = 1번 → ${chem(r'NH_{3}')} **2 mol**, ${chem(r'N_{2}')} 1 mol 남음.',
        key: ['반응물 ÷ 계수 → 작은 쪽 = 한계 반응물', '반응 줄 = 계수 비'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_molTable(0, 2, 3, sol: true)],
        ask: '같은 반응에서 ${chem(r'N_{2}')} 2 mol 은 그대로 두고 ${chem(r'H_{2}')} 를 **9 mol** 로 늘리면 생성되는 ${chem(r'NH_{3}')} 는 몇 mol 일까요?',
        askShort: '${chem(r'N_{2}')} 2 mol + ${chem(r'H_{2}')} 9 mol → ${chem(r'NH_{3}')} 는?',
        opts: [
          q('2 mol', '2 mol 은 ${chem(r'H_{2}')} 3 mol 일 때 값이에요. ${chem(r'H_{2}')} 를 늘렸으니 한계 반응물이 바뀌었는지 다시 확인해요.', s: '이전 조건의 값이에요'),
          q('4 mol', '정답! ${chem(r'N_{2}')} 2 ÷ 1 = 2번, ${chem(r'H_{2}')} 9 ÷ 3 = 3번이라 이번엔 ${chem(r'N_{2}')} 가 한계 반응물이에요. 반응이 2번 일어나 ${chem(r'NH_{3}')} 는 2 × 2 = 4 mol 이고 ${chem(r'H_{2}')} 3 mol 이 남아요.', ok: true),
          q('6 mol', '6 mol 은 ${chem(r'H_{2}')} 9 mol 이 모두 반응한다고 본 값이에요. ${chem(r'H_{2}')} 9 mol 을 다 쓰려면 ${chem(r'N_{2}')} 가 3 mol 필요해요.', s: '${chem(r'N_{2}')} 가 부족해요'),
          q('11 mol', '11 은 반응물을 그냥 더한 값이에요. 생성물의 양은 계수 비로 정해지고, 반응물의 합과는 달라요.', s: '반응물을 더하면 안 돼요'),
        ],
      ),
    ], rule: rule([R('r', 0, 2), R('na', 1, 6), R('nb', 1, 6)], {'r': 0, 'na': 2, 'nb': 3}, valid: (p) {
      final (_, _, _, ka, kb, kc) = _rx[p['r']!];
      final na = p['na']!, nb = p['nb']!;
      // 생성물 = kc × min(na/ka, nb/kb) 이 정수 · 두 반응물 모두 남거나 딱 맞는 경우 제외(한 쪽은 남아야 함)
      final lim = na * kb <= nb * ka ? (na * kc) / ka : (nb * kc) / kb;
      return lim == lim.roundToDouble() && lim >= 1 && na * kb != nb * ka;
    }, (p) {
      final r = p['r']!, na = p['na']!, nb = p['nb']!;
      final (a, b, c, ka, kb, kc) = _rx[r];
      final aLimits = na * kb <= nb * ka;
      final ans = (aLimits ? na * kc ~/ ka : nb * kc ~/ kb);
      final other = aLimits ? nb * kc ~/ kb : na * kc ~/ ka;
      return pi(
        stem: '표는 반응 용기에 넣은 반응물의 양이다. 반응이 완결되었을 때 **생성된 ${chem(c)} 의 양**은?',
        q: [_molTable(r, na, nb)],
        sol: [_molTable(r, na, nb, sol: true)],
        correct: ans,
        wrong: [other, na + nb, if (aLimits) na else nb, ans * 2],
        fill: 1,
        unit: 'mol',
        bubble: '반응물마다 **양 ÷ 계수**를 비교해 한계 반응물을 먼저 찾아요.',
        steps: ['${chem(a)} : $na ÷ $ka, ${chem(b)} : $nb ÷ $kb → 한계 반응물 = ${chem(aLimits ? a : b)}', '${chem(c)} = ${aLimits ? na : nb} × $kc ÷ ${aLimits ? ka : kb}', '생성된 ${chem(c)} = **$ans mol**  → 정답'],
        trap: '$other mol 은 남는 쪽 반응물이 모두 반응한다고 본 값이에요. 생성물은 **먼저 바닥나는** 반응물이 정해요.',
      );
    })),
    StepSpec(title: '몰 농도와 용액의 희석', kind: '희석 표 + 막대', icon: Icons.water_drop_rounded, hint: '물을 넣어도 용질의 양(몰 농도 × 부피)은 그대로예요. 처음과 나중의 M × V 가 같아요.', dialogue: [
      dataExplain(
        [_dil(2, 100, 1, add: 100), _dilBar(200, sol: true)],
        explain: '진한 주스에 물을 부어 연하게 만들어도 컵 속 **주스 원액의 양**은 그대로예요. 용액도 같아서, 물을 넣으면 부피만 커지고 **용질의 양**(몰 농도 × 부피)은 변하지 않아요. 막대그래프에서 처음과 나중 막대 높이가 같은 이유예요. 2 M 용액 100 mL 에는 2 × 100 = **200 mmol** 의 용질이 있어요. 이 용질을 1 M 로 만들려면 200 ÷ 1 = 200 mL 가 되어야 하니, 물을 200 − 100 = **100 mL** 더 넣으면 돼요. 이 관계를 식으로 쓰면 ${m(r'M_{1}V_{1} = M_{2}V_{2}')} 예요.',
        explainShort: '물을 넣어도 **용질의 양은 그대로**. 2 M × 100 mL = 200 mmol → 1 M 이면 200 mL → 물 **100 mL** 추가.',
        key: [r'$M_{1}V_{1} = M_{2}V_{2}$', '넣을 물 = 나중 부피 − 처음 부피'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_dil(2, 100, 1, add: 100), _dilBar(200, sol: true)],
        ask: '같은 2 M 용액 100 mL 를 **0.5 M** 로 묽히려면 전체 부피를 몇 mL 로 만들어야 할까요?',
        askShort: '2 M 100 mL 를 0.5 M 로 → 전체 부피는?',
        opts: [
          q('25 mL', '25 mL 는 부피를 줄인 값이에요. 묽히려면 물을 넣어 부피를 **키워야** 해요. 농도가 1/4 이 되려면 부피는 4배예요.', s: '묽히면 부피는 **커져요**'),
          q('200 mL', '200 mL 는 1 M 로 만들 때의 부피예요. 0.5 M 는 그보다 더 묽어서 부피가 더 커야 해요.', s: '1 M 일 때 값이에요'),
          q('300 mL', '300 mL 는 400 − 100 으로 구한 **넣을 물의 양**이에요. 질문은 물을 넣은 뒤의 **전체 부피**예요.', s: '300 은 넣는 물의 양'),
          q('400 mL', '정답! 용질 200 mmol 이 0.5 M 가 되려면 200 ÷ 0.5 = 400 mL 여야 해요. 농도가 1/4 이 되니 부피는 4배예요. 물은 400 − 100 = 300 mL 넣어요.', ok: true),
        ],
      ),
    ], rule: rule([R('m1', 2, 6), R('v1', 50, 200, 50), R('m2', 1, 2)], {'m1': 3, 'v1': 100, 'm2': 1}, valid: (p) => p['m1']! > p['m2']! && p['m1'] != 5 && (p['v1']! * (p['m1']! - p['m2']!)) % p['m2']! == 0, (p) {
      final m1 = p['m1']!, v1 = p['v1']!, m2 = p['m2']!, n = m1 * v1, v2 = n ~/ m2, add = v2 - v1;
      return pi(
        stem: '표는 어떤 용질의 수용액에 물만 추가하는 실험이고, 그래프는 이때 용질의 양이다. $m1 M 수용액 $v1 mL 를 $m2 M 로 만들기 위해 **추가해야 하는 물의 부피**는?',
        q: [_dil(m1, v1, m2), _dilBar(n)],
        sol: [_dil(m1, v1, m2, add: add), _dilBar(n, sol: true)],
        correct: add,
        wrong: [v2, v1, v1 * m1, add ~/ 2 > 0 ? add ~/ 2 : add + v1],
        fill: 50,
        unit: 'mL',
        bubble: '물을 넣어도 **용질의 양(M × V)** 은 그대로예요. 나중 부피를 구한 뒤 처음 부피를 빼요.',
        steps: ['용질 = $m1 × $v1 = $n mmol', '나중 부피 = $n ÷ $m2 = $v2 mL', '추가할 물 = $v2 − $v1 = **$add mL**  → 정답'],
        trap: '$v2 mL 는 **나중 전체 부피**예요. 이미 $v1 mL 가 있으니 그만큼 빼야 넣을 물이에요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '기체 반응 법칙 · 부피 비 = 계수 비',
  deepHint: '같은 온도 · 압력에서 기체끼리의 반응은 부피 비가 간단한 정수 비예요.',
  deep: [
    deepScreen(
      [FlowSpec([FlowNode(chem(r'H_{2}'), sub: '2 L', icon: Icons.bubble_chart_rounded), FlowNode(chem(r'O_{2}'), sub: '1 L', icon: Icons.bubble_chart_outlined), FlowNode('${chem(r'H_{2}O')} (기체)', sub: '2 L', icon: Icons.cloud_rounded)], edges: const ['+', '→'], notes: const ['부피 비 2 : 1 : 2 = 계수 비'], caption: '같은 온도 · 압력')],
      say: '게이뤼삭은 기체끼리 반응할 때 **부피 비가 간단한 정수 비**가 된다는 것을 발견했어요. 아보가드로 법칙(같은 부피 = 같은 분자 수) 덕분에 부피 비가 곧 **계수 비 = 몰 비**예요.',
      formula: [ln('같은 T · P 의 기체 반응', size: 19, color: kGrey, bold: true), ln('부피 비 = 몰 비 = 계수 비', size: 28, bold: true, center: true, color: dPurple)],
      check: [ln('확인  ${chem(r'H_{2}')} 6 L 가 모두 반응 → ${chem(r'O_{2}')} 3 L 필요', size: 19)],
      subject: '화학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '반응 표 · 실린더 속 기체 반응',
    stem: '표는 실린더에 ${chem(r'H_{2}')} 와 ${chem(r'O_{2}')} 를 넣고 반응시킨 실험 Ⅰ, Ⅱ 이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은? (단, 온도와 압력은 일정하고 생성된 물은 기체이다.)',
    q: const [
      TableSpec([['실험', r'$\text{H}_{2}$ (mol)', r'$\text{O}_{2}$ (mol)'], ['Ⅰ', '4', '1'], ['Ⅱ', '2', '3']], colFlex: [2, 3, 3]),
    ],
    sol: const [
      TableSpec([['실험', r'$\text{H}_{2}$ (mol)', r'$\text{O}_{2}$ (mol)', '반응 후 (mol)'], ['Ⅰ', '4', '1', r'$\text{H}_{2}$ 2, 물 2'], ['Ⅱ', '2', '3', r'$\text{O}_{2}$ 2, 물 2']], colFlex: [2, 3, 3, 5], hiRows: {1: kPurple, 2: kBlue}, dense: true),
    ],
    boxes: [
      bx('Ⅰ 에서 한계 반응물은 ${chem(r'O_{2}')} 이다.', true, '${chem(r'H_{2}')} 4 ÷ 2 = 2, ${chem(r'O_{2}')} 1 ÷ 1 = 1 → ${chem(r'O_{2}')} 가 먼저 바닥나요.'),
      bx('생성된 물의 양은 Ⅱ 에서가 Ⅰ 에서보다 많다.', false, 'Ⅰ : ${chem(r'O_{2}')} 1 mol → 물 2 mol, Ⅱ : ${chem(r'H_{2}')} 2 mol → 물 2 mol 로 **같아요**.'),
      bx('반응 후 전체 기체의 양은 Ⅱ 가 Ⅰ 보다 많다.', false, 'Ⅰ : 2 + 2 = 4 mol, Ⅱ : 2 + 2 = 4 mol 로 **같아요**.'),
    ],
    bubble: '실험마다 **반응 전 · 반응 · 반응 후** 표를 세워 비교해요.',
    trap: '넣은 반응물의 합이 크다고 생성물이 많은 것은 아니에요. **한계 반응물**이 정해요.',
  ),
  multi(
    title: '그래프 + 표 · 남는 반응물의 질량',
    stem: '그래프는 A 12 g 에 B 를 넣으며 반응시킬 때 넣은 B 의 질량에 따른 생성물 C 의 질량이고, 표는 실험 조건이다. **B 를 6 g 넣었을 때 반응 후 남는 B 의 질량**은?',
    q: const [
      GraphSpec(tMax: 7, vMax: 20, tStep: 1, vStep: 4, tTicks: [2, 4, 6], vTicks: [4, 8, 12, 16], vTitle: 'C 의 질량 (g)', tTitle: '넣은 B (g)', shapes: [GLine([(0, 0), (4, 16), (6.5, 16)], kPurple, w: 3.6)]),
      TableSpec([['반응', 'A + B → C'], ['A 의 질량', '12 g (일정)']], colFlex: [1, 2]),
    ],
    sol: const [
      GraphSpec(tMax: 7, vMax: 20, tStep: 1, vStep: 4, grid: true, tTicks: [2, 4, 6], vTicks: [4, 8, 12, 16], vTitle: 'C 의 질량 (g)', tTitle: '넣은 B (g)', shapes: [GLine([(0, 0), (4, 16), (6.5, 16)], kPurple, w: 3.6), GLine([(4, 0), (4, 16)], kRed, w: 1.8, dashed: true)], labels: [GLabel(4, 17.5, 'A 가 모두 반응 (B 4 g)', color: kRed, boxed: true, size: 13)]),
      TableSpec([['반응', 'A + B → C'], ['A 의 질량', '12 g (일정)'], ['반응한 B', '4 g → 2 g 남음']], colFlex: [1, 2], hiRows: {2: kPurple}),
    ],
    choices: const ['1 g', '2 g', '4 g', '6 g', '8 g'],
    answer: 1,
    bubble: '그래프가 **꺾이는 점**에서 A 12 g 과 B 가 정확히 반응해요.',
    steps: ['꺾인 점 : B 4 g 에서 C 16 g (12 + 4, 질량 보존)', 'A 12 g 과 반응하는 B = 4 g', '남는 B = 6 − 4 = **2 g**  → 정답'],
    trap: '6 g 을 넣어도 C 는 16 g 에서 더 늘지 않아요. 꺾인 뒤의 B 는 **반응하지 못하고 남아요**.',
  ),
];
