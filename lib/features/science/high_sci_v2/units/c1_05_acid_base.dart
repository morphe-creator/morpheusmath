// 단원 원고: 화학Ⅰ · 동적 평형과 산 · 염기 중화 반응 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(동적 평형 · 물의 자동 이온화) → ② Step(수소 이온 농도 표 · 중화 적정 표 + 이온 수 그래프) → ③ 실전 → ④ 확장(완충 용액)
import 'kit.dart';

String _e(int n) => m('1 \\times 10^{-$n}');

/// 0 = [H3O+] 주고 pH · 1 = [OH-] 주고 pH · 2 = [H3O+] 주고 pOH
TableSpec _phTable(int type, int a, {bool sol = false}) {
  final ph = type == 1 ? 14 - a : a;
  return TableSpec([
    const ['구분', '값 (25 °C)'],
    if (type != 1) ['${chem(r'[H_{3}O')}${m('^{+}')}] (M)', _e(a)] else ['[${chem(r'OH')}${m('^{-}')}] (M)', _e(a)],
    ['pH', sol ? '$ph' : '?'],
    if (type == 2) ['pOH', sol ? '${14 - ph}' : '?'],
  ], colFlex: const [5, 5], hiRows: sol ? {type == 2 ? 3 : 2: kPurple} : const {}, caption: r'물의 이온화 상수 $K_{w} = 1 \times 10^{-14}$');
}

BarSpec _phBar(int ph) => BarSpec([BarItem('산성', 3, color: kRed), BarItem('중성', 7, color: kGreen), BarItem('이 용액', ph.toDouble(), color: kPurple)], yMax: 14, yStep: 2, yTitle: 'pH', hi: const {2});

/// 중화 적정: 산 (이름, 가수) · 산 농도 ma(×0.1 M) · 부피 va · 염기 NaOH 농도 mb(×0.1 M)
const _acids = [(r'HCl', 1), (r'H_{2}SO_{4}', 2)];

TableSpec _titr(int ai, int ma, int va, int mb, {int? vb}) {
  final (f, n) = _acids[ai];
  return TableSpec([
    const ['용액', '몰 농도 (M)', '부피 (mL)'],
    ['${chem(f)} ($n가 산)', '0.$ma', '$va'],
    ['NaOH (1가 염기)', '0.$mb', vb == null ? '?' : '$vb'],
    if (vb != null) ['${m(r'\text{H}^{+}')} · ${m(r'\text{OH}^{-}')} (mmol)', '${n * ma * va ~/ 10}', '${mb * vb ~/ 10}'],
  ], colFlex: const [6, 4, 4], hiRows: vb == null ? const {} : const {3: kPurple}, caption: r'중화점 : 산의 $\text{H}^{+}$ 양 = 염기의 $\text{OH}^{-}$ 양');
}

/// HCl 에 NaOH 를 넣을 때 전체 이온 수 (상댓값): 중화점 전 일정, 이후 증가
GraphSpec _ions(int veq, {bool sol = false}) => GraphSpec(
      tMax: veq * 2.0,
      vMax: 4,
      tStep: veq / 2,
      vStep: 1,
      grid: sol,
      tTicks: [veq / 2, veq.toDouble(), veq * 1.5],
      vTicks: const [1, 2, 3],
      vTitle: '전체 이온 수 (상댓값)',
      tTitle: 'NaOH (mL)',
      shapes: [
        GLine([(0, 2), (veq.toDouble(), 2), (veq * 1.8, 3.6)], kPurple, w: 3.6),
        if (sol) GLine([(veq.toDouble(), 0), (veq.toDouble(), 2)], kRed, w: 1.8, dashed: true),
      ],
      labels: sol ? [GLabel(veq.toDouble(), 2.6, '중화점', color: kRed, boxed: true, size: 14)] : const [],
      caption: '산 수용액에 NaOH 를 넣을 때',
    );

final acidBaseUnit = UnitSpec(
  area: SciArea.chemistry,
  badge: '화학1-05',
  title: '동적 평형과 산 · 염기 중화 반응',
  conceptTitle: '개념 · 멈춘 듯 움직이는 동적 평형',
  conceptHint: '가역 반응의 동적 평형에서 출발해 물의 자동 이온화 · pH, 그리고 중화 반응의 양적 관계로 이어요.',
  deepLabel: '화학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.local_drink_rounded, '뚜껑 닫은 물병\n물이 줄지 않아요'), (Icons.swap_vert_rounded, '증발 = 응축\n속도가 같아요'), (Icons.escalator_rounded, '에스컬레이터 위\n제자리 걷기')], caption: '겉보기엔 멈춤, 속에선 움직임')],
      explain: '뚜껑을 닫은 물병의 물은 시간이 지나도 양이 그대로예요. 그렇다고 증발이 멈춘 게 아니라, 증발하는 속도와 수증기가 다시 물이 되는 **응축 속도가 같아진** 거예요. 이렇게 정반응과 역반응이 **같은 속도로 계속** 일어나 겉으로는 변화가 없어 보이는 상태를 **동적 평형**이라고 해요. 물 분자도 아주 조금씩 이온화와 재결합을 반복하며 평형을 이루어요.',
      explainShort: '정반응 속도 = 역반응 속도 → 겉보기 변화 없음 = **동적 평형**. 물의 이온화도 평형이에요.',
      say: '동적 평형 상태의 물병 속에서 증발은 멈췄을까요, 계속 일어나고 있을까요?',
      sayShort: '동적 평형 상태에서 증발은 멈췄을까?',
      reply: '계속 일어나요. 응축과 속도가 같을 뿐이에요',
      then: '맞아요! 이제 물의 자동 이온화와 산 · 염기를 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      [_phTable(0, 3, sol: true), _phBar(3)],
      intro: '물은 아주 조금 스스로 이온화해요.',
      points: ['${chem(r'2H_{2}O')} ${m(r'\rightleftharpoons')} ${chem(r'H_{3}O')}${m('^{+}')} + ${chem('OH')}${m('^{-}')} (동적 평형)', '25 °C : ${m(r'K_{w} = [\text{H}_{3}\text{O}^{+}][\text{OH}^{-}] = 1 \times 10^{-14}')}', '${m(r'\text{pH} = -\text{log}\,[\text{H}_{3}\text{O}^{+}]')}, pH + pOH = 14', 'pH 가 1 작아지면 ${m(r'\text{H}_{3}\text{O}^{+}')} 농도는 **10배**'],
      tone: kPurple,
    ),
    learnScreen(
      [_titr(0, 1, 20, 1, vb: 20), _ions(20, sol: true)],
      intro: '산의 ${m(r'\text{H}^{+}')} 와 염기의 ${m(r'\text{OH}^{-}')} 가 1 : 1 로 반응해 물이 돼요.',
      points: ['중화 반응 : ${m(r'\text{H}^{+} + \text{OH}^{-} \to \text{H}_{2}\text{O}')}', '중화점 : ${m('nMV = n\'M\'V\'')} (n = 가수)', 'HCl 에 NaOH 를 넣으면 ${m(r'\text{H}^{+}')} 가 ${m(r'\text{Na}^{+}')} 로 바뀌어 이온 수 **일정**', '중화점 이후엔 ${m(r'\text{Na}^{+}')}, ${m(r'\text{OH}^{-}')} 가 쌓여 이온 수 **증가**'],
      tone: kPurple,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.science_rounded, 'pH 2 용액'), (Icons.science_outlined, 'pH 4 용액')], caption: '산성의 세기 비교')],
      ask: 'pH 2 용액의 ${m(r'\text{H}_{3}\text{O}^{+}')} 농도는 pH 4 용액의 몇 배일까요?',
      reply: 'pH 차이가 2 이니 10 × 10 = 100배예요',
      confirm: '정답! pH 는 **로그** 눈금이라 1 차이가 10배예요. 숫자 차이가 작아 보여도 농도 차이는 매우 커요.',
      summary: '동적 평형 · Kw · pH + pOH = 14 · nMV = n′M′V′',
    ),
  ],
  steps: [
    StepSpec(title: '물의 자동 이온화와 pH', kind: '수소 이온 농도 표', icon: Icons.opacity_rounded, hint: 'pH 는 수소 이온 농도의 지수, pH + pOH = 14 를 이용해요.', dialogue: [
      dataExplain(
        [_phTable(1, 4, sol: true), _phBar(10)],
        explain: '물속 ${m(r'\text{H}_{3}\text{O}^{+}')} 와 ${m(r'\text{OH}^{-}')} 는 시소처럼 움직여요. 25 °C 에서 둘의 농도를 곱한 값은 항상 ${m(r'1 \times 10^{-14}')} 이라, 한쪽이 10배 커지면 다른 쪽은 10배 작아져요. pH 는 ${m(r'\text{H}_{3}\text{O}^{+}')} 농도의 **지수 부분**만 떼어 쓴 값이라 ${m(r'1 \times 10^{-3}')} M 이면 pH 3 이에요. 표처럼 ${m(r'\text{OH}^{-}')} 농도가 ${m(r'1 \times 10^{-4}')} M 로 주어지면 먼저 pOH = 4 를 구하고, pH + pOH = 14 를 써서 pH = **10** 이에요. 막대에서 보듯 7 보다 크니 **염기성**이에요.',
        explainShort: '두 이온 농도의 곱은 ${m(r'10^{-14}')} 으로 일정한 시소. ${m(r'[\text{OH}^{-}] = 10^{-4}')} → pOH 4 → pH = 14 − 4 = **10**(염기성).',
        key: [r'$\text{pH} + \text{pOH} = 14$', 'pH 1 차이 = 농도 10배'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_phTable(1, 4, sol: true), _phBar(10)],
        ask: '이 용액(pH 10)의 ${m(r'\text{H}_{3}\text{O}^{+}')} 농도는 몇 M 일까요?',
        askShort: 'pH 10 용액의 ${m(r'\text{H}_{3}\text{O}^{+}')} 농도는?',
        opts: [
          q(_e(14), '${_e(14)} 은 ${m('K_{w}')} 값 자체예요. 이것을 ${m(r'\text{OH}^{-}')} 농도로 나눠야 ${m(r'\text{H}_{3}\text{O}^{+}')} 농도가 나와요.', s: 'Kw 값 자체예요'),
          q(_e(10), '정답! pH = 10 이면 ${m(r'[\text{H}_{3}\text{O}^{+}] = 1 \times 10^{-10}')} M 이에요. ${m(r'10^{-10} \times 10^{-4} = 10^{-14}')} 으로 검산도 맞아요. 염기성 용액에도 ${m(r'\text{H}_{3}\text{O}^{+}')} 는 **아주 조금** 있어요.', ok: true),
          q(_e(7), '${_e(7)} M 는 중성(pH 7)일 때예요. 이 용액은 pH 10 인 염기성이라 ${m(r'\text{H}_{3}\text{O}^{+}')} 가 더 적어요.', s: '중성일 때 값이에요'),
          q(_e(4), '${_e(4)} M 는 ${m(r'\text{OH}^{-}')} 의 농도예요. 두 이온의 농도를 곱해 ${m(r'10^{-14}')} 이 되어야 해요.', s: '수산화 이온 농도예요'),
        ],
      ),
    ], rule: rule([R('t', 0, 2), R('a', 1, 13)], {'t': 0, 'a': 3}, valid: (p) => p['t'] != 2 || 14 - p['a']! >= 1, (p) {
      final t = p['t']!, a = p['a']!;
      final ph = t == 1 ? 14 - a : a;
      final ans = t == 2 ? 14 - ph : ph;
      return pi(
        stem: t == 1
            ? '표는 25 °C 수용액의 ${m(r'\text{OH}^{-}')} 농도이다. 이 수용액의 **pH** 는?'
            : '표는 25 °C 수용액의 ${m(r'\text{H}_{3}\text{O}^{+}')} 농도이다. 이 수용액의 **${t == 2 ? 'pOH' : 'pH'}** 는?',
        q: [_phTable(t, a)],
        sol: [_phTable(t, a, sol: true), _phBar(ph)],
        correct: ans,
        wrong: [14 - ans, a + 1, ans + 2, ans - 2],
        fill: 1,
        min: 1,
        max: 14,
        unit: '',
        bubble: t == 1 ? '${m(r'\text{OH}^{-}')} 지수로 **pOH** 를 먼저 구하고, 14 에서 빼요.' : '${m(r'\text{H}_{3}\text{O}^{+}')} 의 지수가 곧 **pH** 예요${t == 2 ? '. pOH = 14 − pH' : ''}.',
        steps: [
          t == 1 ? 'pOH = $a' : 'pH = $a',
          t == 1 ? 'pH = 14 − $a = $ph' : (t == 2 ? 'pOH = 14 − $a = $ans' : '${ph < 7 ? '산성' : ph == 7 ? '중성' : '염기성'} 용액'),
          '${t == 2 ? 'pOH' : 'pH'} = **$ans**  → 정답',
        ],
        trap: '${14 - ans} 는 ${t == 2 ? 'pH' : 'pOH'} 예요. 표에 주어진 이온이 ${m(r'\text{H}_{3}\text{O}^{+}')} 인지 ${m(r'\text{OH}^{-}')} 인지 먼저 확인해요.',
      );
    })),
    StepSpec(title: '중화 적정과 중화점 부피', kind: '중화 적정 표 + 이온 수 그래프', icon: Icons.science_rounded, hint: '산의 수소 이온 양 = 염기의 수산화 이온 양이 되는 부피가 중화점이에요.', dialogue: [
      dataExplain(
        [_titr(1, 1, 20, 2, vb: 20), _ions(20, sol: true)],
        explain: '중화는 **짝 맞추기** 게임이에요. 산이 내놓는 ${m(r'\text{H}^{+}')} 하나와 염기의 ${m(r'\text{OH}^{-}')} 하나가 만나 물 하나가 되니, 둘의 **개수(몰)** 가 같아지는 순간이 중화점이에요. 이때 ${chem(r'H_{2}SO_{4}')} 처럼 한 분자가 ${m(r'\text{H}^{+}')} 를 **2개** 내놓는 2가 산은 몰 농도에 2를 곱해야 해요. 표에서 산의 ${m(r'\text{H}^{+}')} 는 2 × 0.1 × 20 = 4 mmol 이고, 0.2 M NaOH 로 4 mmol 의 ${m(r'\text{OH}^{-}')} 를 주려면 4 ÷ 0.2 = **20 mL** 가 필요해요. 그래프에서 이온 수가 일정하다가 꺾여 늘기 시작하는 점이 바로 중화점이에요.',
        explainShort: '${m(r'\text{H}^{+}')} 수 = ${m(r'\text{OH}^{-}')} 수. 2가 산은 × 2! 2 × 0.1 × 20 = 4 mmol → 4 ÷ 0.2 = **20 mL**.',
        key: [r"$nMV = n'M'V'$", '그래프가 꺾이는 점 = 중화점'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_titr(1, 1, 20, 2, vb: 20), _ions(20, sol: true)],
        ask: '산을 같은 농도 · 부피의 **HCl**(1가 산)로 바꾸면 중화에 필요한 0.2 M NaOH 는 몇 mL 일까요?',
        askShort: 'HCl 0.1 M 20 mL 를 0.2 M NaOH 로 중화하려면?',
        opts: [
          q('5 mL', '5 mL 는 부피를 한 번 더 반으로 나눈 값이에요. HCl 의 ${m(r'\text{H}^{+}')} 는 1 × 0.1 × 20 = 2 mmol 이에요.', s: '2 mmol ÷ 0.2 를 다시 계산'),
          q('10 mL', '정답! HCl 은 1가라 ${m(r'\text{H}^{+}')} 가 2 mmol 뿐이에요. 2 ÷ 0.2 = 10 mL 로, 2가 산일 때의 **절반**이에요. 가수(n)가 반이면 필요한 염기도 반이에요.', ok: true),
          q('20 mL', '20 mL 는 2가 산 ${chem(r'H_{2}SO_{4}')} 일 때예요. 산의 가수가 바뀌면 ${m(r'\text{H}^{+}')} 의 양도 바뀌어요.', s: '2가 산일 때 값이에요'),
          q('40 mL', '40 mL 는 가수를 2배로 잘못 곱한 값이에요. 1가 산은 오히려 ${m(r'\text{H}^{+}')} 가 더 적어요.', s: '1가 산은 수소 이온이 더 적어요'),
        ],
      ),
    ], rule: rule([R('ai', 0, 1), R('ma', 1, 2), R('va', 10, 30, 10), R('mb', 1, 2)], {'ai': 0, 'ma': 1, 'va': 20, 'mb': 1}, valid: (p) => (_acids[p['ai']!].$2 * p['ma']! * p['va']!) % p['mb']! == 0, (p) {
      final ai = p['ai']!, ma = p['ma']!, va = p['va']!, mb = p['mb']!;
      final n = _acids[ai].$2, vb = n * ma * va ~/ mb;
      return pi(
        stem: '표는 산 수용액과 NaOH 수용액의 몰 농도와 부피이다. 산 수용액을 완전히 중화하는 데 필요한 **NaOH 수용액의 부피**는?',
        q: [_titr(ai, ma, va, mb)],
        sol: [_titr(ai, ma, va, mb, vb: vb), _ions(vb, sol: true)],
        correct: vb,
        wrong: [ma * va ~/ mb, n * ma * va, va, vb * 2, if (n == 2) vb ~/ 4 > 0 ? vb ~/ 4 : vb + 10],
        fill: 5,
        unit: 'mL',
        bubble: '산의 ${m(r'\text{H}^{+}')} 양(**가수 × M × V**)을 먼저 구하고, 같은 양의 ${m(r'\text{OH}^{-}')} 를 주는 부피를 구해요.',
        steps: ['${m(r'\text{H}^{+}')} = $n × 0.$ma × $va = ${n * ma * va ~/ 10} mmol', 'NaOH 부피 = ${n * ma * va ~/ 10} ÷ 0.$mb', '필요한 부피 = **$vb mL**  → 정답'],
        trap: n == 2 ? '${chem(r'H_{2}SO_{4}')} 는 **2가 산**이에요. 가수 2 를 곱하지 않으면 절반 값이 나와요.' : '산과 염기의 **농도가 다르면** 부피도 달라요. 같은 부피를 고르면 안 돼요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '완충 용액 · 평형의 이동',
  deepHint: '약산과 그 짝염기가 함께 있으면 산 · 염기를 조금 넣어도 pH 가 거의 변하지 않아요.',
  deep: [
    deepScreen(
      const [TableSpec([['넣은 물질', '물 (pH 7)', '혈액 (완충)'], ['처음 pH', '7.0', '7.4'], ['산 조금 추가', '3.0', '7.3'], ['염기 조금 추가', '11.0', '7.5']], colFlex: [5, 4, 4], caption: '완충 작용 비교 (예시 값)')],
      say: '우리 혈액은 탄산과 탄산수소 이온이 함께 있는 **완충 용액**이라, 산이나 염기가 들어와도 평형이 이동하며 받아 내서 pH 7.4 근처를 유지해요. 동적 평형이 생명을 지키는 예예요.',
      formula: [ln('혈액의 완충계', size: 19, color: kGrey, bold: true), ln(r'$\text{H}_{2}\text{CO}_{3} \rightleftharpoons \text{H}^{+} + \text{HCO}_{3}^{-}$', size: 26, bold: true, center: true, color: dPurple)],
      check: [ln(r'확인  산이 들어오면 → 역반응 쪽으로 이동해 $\text{H}^{+}$ 소비', size: 19)],
      subject: '화학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '이온 수 그래프 + 표 · HCl 과 NaOH 의 중화',
    stem: '그래프는 0.1 M HCl 20 mL 에 0.1 M NaOH 를 넣을 때 혼합 용액의 전체 이온 수를, 표는 혼합 용액 (가), (나)를 나타낸 것이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [
      _ions(20),
      const TableSpec([['용액', 'NaOH 부피 (mL)'], ['(가)', '10'], ['(나)', '30']], colFlex: [1, 1]),
    ],
    sol: [
      _ions(20, sol: true),
      const TableSpec([['용액', 'NaOH 부피 (mL)', '액성'], ['(가)', '10', '산성'], ['(나)', '30', '염기성']], colFlex: [1, 1, 1], hiRows: {1: kRed, 2: kBlue}),
    ],
    boxes: [
      bx('(가)는 산성이다.', true, '중화점(20 mL) 전이라 ${m(r'\text{H}^{+}')} 가 남아 있어 **산성**이에요.'),
      bx('(가)와 중화점에서 전체 이온 수는 같다.', true, '중화점 전에는 사라지는 ${m(r'\text{H}^{+}')} 만큼 ${m(r'\text{Na}^{+}')} 가 들어와 이온 수가 **일정**해요.'),
      bx('(나)에 들어 있는 ${m(r'\text{Cl}^{-}')} 수는 (가)의 1.5배이다.', false, '${m(r'\text{Cl}^{-}')} 는 반응에 참여하지 않는 구경꾼 이온이라 **항상 같아요**.'),
    ],
    bubble: '구경꾼 이온(${m(r'\text{Na}^{+}')}, ${m(r'\text{Cl}^{-}')})과 반응하는 이온(${m(r'\text{H}^{+}')}, ${m(r'\text{OH}^{-}')})을 나눠 생각해요.',
    trap: '${m(r'\text{Cl}^{-}')} 는 NaOH 를 넣어도 줄거나 늘지 않아요. 처음 HCl 에서 온 양 그대로예요.',
  ),
  multi(
    title: '그래프 + 표 · 미지 산의 농도',
    stem: '그래프는 HCl 수용액 10 mL 에 0.2 M NaOH 를 넣을 때 전체 이온 수이고, 표는 실험 조건이다. **HCl 수용액의 몰 농도**는?',
    q: [
      _ions(15),
      const TableSpec([['용액', '몰 농도 (M)', '부피 (mL)'], ['HCl', '?', '10'], ['NaOH', '0.2', '넣은 만큼']], colFlex: [3, 3, 3]),
    ],
    sol: [
      _ions(15, sol: true),
      const TableSpec([['용액', '몰 농도 (M)', '부피 (mL)'], ['HCl', '0.3', '10'], ['NaOH', '0.2', '15 (중화점)']], colFlex: [3, 3, 3], hiRows: {1: kPurple}),
    ],
    choices: const ['0.1 M', '0.15 M', '0.2 M', '0.3 M', '0.6 M'],
    answer: 3,
    bubble: '그래프가 **꺾이는 부피**가 중화점이에요. 그때 ${m(r'\text{H}^{+}')} 양 = ${m(r'\text{OH}^{-}')} 양.',
    steps: ['중화점 = NaOH 15 mL', r'$\text{OH}^{-}$ = 0.2 × 15 = 3 mmol', 'HCl 농도 = 3 ÷ 10 = **0.3 M**  → 정답'],
    trap: '0.2 M 는 NaOH 의 농도예요. 중화점 부피가 10 mL 가 아니라 **15 mL** 라서 산이 더 진해요.',
  ),
];
