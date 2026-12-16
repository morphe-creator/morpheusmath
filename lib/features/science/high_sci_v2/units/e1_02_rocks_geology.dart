// 단원 원고: 지구과학Ⅰ · 암석과 지질 구조 · 지구의 역사 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(화성암 · 퇴적암 · 지사 해석 법칙 · 절대 연령) → ② Step(반감기 그래프 + 비율 표 · 화성암 성분 표) → ③ 실전 → ④ 확장(지질 시대)
import 'kit.dart';

/// 반감기 곡선 : 반감기 h (억 년), n 번 지난 시점 강조
GraphSpec _decay(int h, {int? n, bool sol = false}) => GraphSpec(
      tMax: h * 4.0,
      vMax: 110,
      tStep: h.toDouble(),
      vStep: 25,
      grid: sol,
      tTicks: [h.toDouble(), h * 2.0, h * 3.0],
      vTicks: const [12.5, 25, 50, 100],
      vTitle: '모원소의 양 (%)',
      tTitle: '시간 (억 년)',
      shapes: [
        GLine(decayCurve(h.toDouble(), h * 4.0), kTeal, w: 3.6),
        if (sol && n != null) GLine([(h * n.toDouble(), 0), (h * n.toDouble(), 100 / (1 << n))], kOrange, w: 1.8, dashed: true),
      ],
      labels: sol && n != null ? [GLabel(h * n + h * .15, 100 / (1 << n) + 14, '$n 번 반감', color: kOrange, boxed: true, size: 13, anchor: Alignment.centerLeft)] : const [],
      caption: '방사성 동위 원소 X 의 붕괴',
    );

TableSpec _ratio(int n, {int? h, bool sol = false}) => TableSpec([
      ['암석', '모원소 : 자원소', if (sol) '반감기 횟수'],
      ['P', '1 : ${(1 << n) - 1}', if (sol) '$n 번'],
    ], colFlex: sol ? const [2, 4, 4] : const [2, 4], hiRows: sol ? const {1: kTeal} : const {}, caption: sol && h != null ? '나이 = $n × $h = ${n * h} 억 년' : '화성암 P 속 X 와 자원소의 비 (처음 자원소 0)');

/// 화성암 A~D : acid 비트 = 산성암, coarse 비트 = 심성암(결정 큼)
const _igPat = [(0x5, 0x3), (0x6, 0x9), (0x3, 0xA), (0x9, 0x6), (0xC, 0x5), (0xA, 0xC)];
const _igAsk = ['심성암', '화산암', '산성암', '염기성암'];

String _rockName(bool acid, bool coarse) => acid ? (coarse ? '화강암' : '유문암') : (coarse ? '반려암' : '현무암');

TableSpec _igTable(int pat, {bool sol = false, int? ask}) {
  final (ac, co) = _igPat[pat];
  int ans(int k) => [co, ~co & 15, ac, ~ac & 15][k];
  return TableSpec([
    ['암석', '${chem(r'SiO_{2}')} (%)', '결정 크기', if (sol) '이름'],
    for (var i = 0; i < 4; i++)
      ['ABCD'[i], (ac >> i) & 1 == 1 ? ['70', '66'][i % 2] : ['48', '50'][i % 2], (co >> i) & 1 == 1 ? '크다' : '작다', if (sol) _rockName((ac >> i) & 1 == 1, (co >> i) & 1 == 1)],
  ], colFlex: sol ? const [2, 3, 3, 3] : const [2, 3, 3], hiRows: sol && ask != null ? {for (var i = 0; i < 4; i++) if ((ans(ask) >> i) & 1 == 1) i + 1: kTeal} : const {}, caption: '산성암 ${chem(r'SiO_{2}')} 63 % 이상 · 염기성암 52 % 이하');
}

final rocksUnit = UnitSpec(
  area: SciArea.earth,
  badge: '지구1-02',
  title: '암석과 지질 구조 · 지구의 역사',
  conceptTitle: '개념 · 암석이 쓴 지구의 일기',
  conceptHint: '화성암의 성분과 냉각 속도, 지층의 선후 관계, 방사성 동위 원소로 지구의 역사를 읽어요.',
  deepLabel: '지구과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.layers_rounded, '쌓인 신문 더미\n아래가 오래됨'), (Icons.hourglass_bottom_rounded, '모래시계\n일정한 속도로 줄어듦'), (Icons.icecream_rounded, '천천히 언 얼음\n결정이 큼')], caption: '지층 · 연령 · 결정')],
      explain: '책상 위에 매일 신문을 쌓으면 **맨 아래가 가장 오래된** 신문이죠. 지층도 마찬가지로 뒤집히지 않았다면 아래층이 먼저 쌓였어요(**누중의 법칙**). 하지만 이 방법으로는 "몇 년 전"인지는 알 수 없어요. 그래서 **모래시계**처럼 일정한 속도로 줄어드는 방사성 원소를 이용해 **절대 연령**을 구해요. 한편 마그마가 땅속에서 천천히 식으면 얼음처럼 결정이 크게 자라요.',
      explainShort: '아래층이 오래됨(**누중**) = 상대 순서, 방사성 원소 모래시계 = **절대 연령**.',
      say: '지층의 순서만 알면 그 지층이 몇 억 년 전에 쌓였는지도 알 수 있을까요?',
      sayShort: '순서만으로 몇 억 년 전인지 알 수 있을까?',
      reply: '아니요, 순서만 알 수 있어서 방사성 원소가 필요해요',
      then: '맞아요! 먼저 암석의 종류와 지사 해석 법칙부터 정리할게요.',
    ),
    learnScreen(
      more: true,
      [_igTable(0, sol: true, ask: 0)],
      intro: '화성암은 **${chem(r'SiO_{2}')} 함량**과 **냉각 속도**로 분류해요.',
      points: ['${chem(r'SiO_{2}')} 많음(산성암) : 밝은색, 유문암 · 화강암', '${chem(r'SiO_{2}')} 적음(염기성암) : 어두운색, 현무암 · 반려암', '땅속 깊이 천천히 냉각 → **결정 큼**(심성암)', '지표 근처 빠르게 냉각 → **결정 작음**(화산암)'],
      tone: kTeal,
    ),
    learnScreen(
      [_decay(2, n: 2, sol: true), _ratio(2, h: 2, sol: true)],
      intro: '지사 해석 법칙으로 순서를, 반감기로 나이를 구해요.',
      points: ['누중 · 관입(관입한 암석이 더 젊음) · 부정합(침식 후 다시 퇴적)', '반감기 : 모원소가 **절반**으로 줄어드는 시간', '1번 → 50 %, 2번 → 25 %, 3번 → 12.5 %', '모원소 : 자원소 = 1 : 3 이면 **2번** 반감'],
      tone: kTeal,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.circle_rounded, '모원소 1'), (Icons.circle_outlined, '자원소 7')], caption: '반감기 몇 번?')],
      ask: '모원소와 자원소의 비가 1 : 7 이면 반감기가 몇 번 지났을까요?',
      reply: '모원소가 1/8 남았으니 3번이에요',
      confirm: '정답! 전체 8 중 모원소가 1, 곧 ${m(r'(1/2)^{3}')} 이니 **3번** 지났어요. 반감기에 3을 곱하면 나이가 돼요.',
      summary: '산성 · 염기성 · 심성 · 화산 · 누중 · 관입 · 반감기',
    ),
  ],
  steps: [
    StepSpec(title: '반감기와 절대 연령', kind: '반감기 그래프 + 비율 표', icon: Icons.hourglass_bottom_rounded, hint: '모원소 : 자원소 비로 반감기 횟수를 구하고 반감기를 곱해요.', dialogue: [
      dataExplain(
        [_decay(2, n: 2, sol: true), _ratio(2, h: 2, sol: true)],
        explain: '방사성 원소는 **간식을 매번 절반씩 나눠 먹는** 것처럼 줄어들어요. 그래프에서 모원소는 2억 년마다 절반이 되니 반감기는 **2억 년**이에요. 표의 암석 P 는 모원소 : 자원소 = 1 : 3, 곧 전체 4 중 모원소가 1 이라 **25 %** 가 남았어요. 100 → 50 → 25 로 반감기를 **2번** 지났으니 나이는 2 × 2 = **4억 년**이에요. 그래프에서 25 % 높이를 가로로 따라가 곡선과 만나는 시각을 읽어도 같은 답이 나와요.',
        explainShort: '1 : 3 → 모원소 25 % → 반감 2번 × 2억 년 = **4억 년**.',
        key: ['모원소 % → 반감 횟수', '나이 = 횟수 × 반감기'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_decay(2, n: 2, sol: true), _ratio(2, h: 2, sol: true)],
        ask: '다른 암석 Q 는 모원소 : 자원소 = **1 : 1** 이에요. Q 의 나이는 몇 억 년일까요?',
        askShort: '모원소 : 자원소 = 1 : 1 인 Q 의 나이는?',
        opts: [
          q('1억 년', '1억 년은 반감기의 절반이에요. 1 : 1 이면 모원소가 **정확히 절반** 남은 거예요.', s: '절반 = 반감기 1번'),
          q('2억 년', '정답! 1 : 1 이면 모원소가 **50 %** 로, 반감기를 딱 1번 지났어요. 반감기가 2억 년이니 Q 는 **2억 년**이에요. P(4억 년)보다 젊은 암석이에요.', ok: true),
          q('4억 년', '4억 년은 1 : 3 인 P 의 나이예요. Q 는 자원소가 더 적으니 더 **젊어요**.', s: 'P 의 나이예요'),
          q('6억 년', '6억 년은 반감기 3번(1 : 7)일 때예요. 1 : 1 은 1번이에요.', s: '1 : 7 일 때 값이에요'),
        ],
      ),
    ], rule: rule([R('h', 1, 8), R('n', 1, 3)], {'h': 2, 'n': 2}, (p) {
      final h = p['h']!, n = p['n']!;
      return pi(
        stem: '그래프는 방사성 동위 원소 X 의 붕괴 곡선이고, 표는 화성암 P 속 X 와 자원소의 비이다. **P 의 절대 연령**은?',
        q: [_decay(h), _ratio(n)],
        sol: [_decay(h, n: n, sol: true), _ratio(n, h: h, sol: true)],
        correct: n * h,
        wrong: [h, (1 << n) * h, (n + 1) * h, ((1 << n) - 1) * h],
        fill: h,
        unit: '억 년',
        bubble: '모원소 : 자원소 = 1 : ${(1 << n) - 1} → 모원소가 전체의 **1/${1 << n}** 이에요. 몇 번 절반이 되었는지 세요.',
        steps: ['모원소 = 1/${1 << n} = ${100 / (1 << n)} %'.replaceAll('.0 %', ' %'), '반감기 $n 번 × $h 억 년', '절대 연령 = **${n * h} 억 년**  → 정답'],
        trap: '비의 숫자 ${(1 << n) - 1} 을 반감기 횟수로 착각하면 안 돼요. 모원소 비율로 **횟수**를 구해요.',
      );
    })),
    StepSpec(title: '화성암의 분류', kind: '화성암 성분 표', icon: Icons.landscape_rounded, hint: '이산화 규소 함량으로 산성 · 염기성, 결정 크기로 심성 · 화산암을 나눠요.', dialogue: [
      dataExplain(
        [_igTable(0, sol: true, ask: 0)],
        explain: '화성암 분류는 **두 개의 질문으로 된 스무고개**예요. 첫째, ${chem(r'SiO_{2}')} 가 63 % 이상이면 밝은색 **산성암**, 52 % 이하면 어두운색 **염기성암**이에요. 둘째, 결정이 크면 땅속 깊이에서 **천천히** 식은 심성암, 작으면 지표 근처에서 **빨리** 식은 화산암이에요. 표의 A 는 ${chem(r'SiO_{2}')} 70 % 에 결정이 크니 화강암, B 는 48 % 에 결정이 크니 반려암이에요. 두 질문의 답을 조합하면 네 가지 암석 이름이 정해져요.',
        explainShort: '${chem(r'SiO_{2}')} → 산성 / 염기성, 결정 크기 → 심성 / 화산. 조합하면 이름이 정해져요.',
        key: ['결정 큼 = 천천히 냉각 = 심성암', '${chem(r'SiO_{2}')} 63 % 이상 = 산성암'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_igTable(0, sol: true, ask: 0)],
        ask: '용암이 바다로 흘러 들어가 **아주 빨리** 식었다면, 만들어진 암석의 결정은 어떨까요?',
        askShort: '용암이 바다에서 급히 식으면 결정은?',
        opts: [
          q('결정이 매우 크다', '결정이 크게 자라려면 원자들이 모일 **시간**이 필요해요. 급히 식으면 그럴 시간이 없어요.', s: '자랄 시간이 없어요'),
          q('결정이 매우 작거나 없다', '정답! 빨리 식을수록 결정이 자랄 시간이 없어 **작아지고**, 아주 급하면 유리질이 돼요. 현무암이 대표적인 예예요.', ok: true),
          q('${chem(r'SiO_{2}')} 함량에 따라 커진다', '${chem(r'SiO_{2}')} 함량은 **색과 성분**을 정할 뿐, 결정 크기는 냉각 속도가 정해요.', s: '결정 크기는 냉각 속도로'),
          q('심성암이 된다', '심성암은 땅속 **깊은 곳**에서 천천히 식은 암석이에요. 지표에서 식으면 화산암이에요.', s: '지표 냉각 = 화산암'),
        ],
      ),
    ], rule: rule([R('pt', 0, 5), R('k', 0, 3)], {'pt': 0, 'k': 0}, (p) {
      final pt = p['pt']!, k = p['k']!;
      final (ac, co) = _igPat[pt];
      final ans = [co, ~co & 15, ac, ~ac & 15][k];
      final (choices, idx) = setChoices(ans);
      return pi(
        stem: '표는 화성암 A ~ D 의 ${chem(r'SiO_{2}')} 함량과 결정 크기이다. A ~ D 중 **${_igAsk[k]}** 만을 있는 대로 고른 것은?',
        q: [_igTable(pt)],
        sol: [_igTable(pt, sol: true, ask: k)],
        correct: idx,
        choices: choices,
        unit: '',
        bubble: k < 2 ? '**결정 크기**만 보면 돼요 : 크다 = 심성암, 작다 = 화산암.' : '**${chem(r'SiO_{2}')} 함량**만 보면 돼요 : 63 % 이상 = 산성, 52 % 이하 = 염기성.',
        steps: [
          [for (var i = 0; i < 2; i++) '${'ABCD'[i]} ${_rockName((ac >> i) & 1 == 1, (co >> i) & 1 == 1)}'].join(' · '),
          [for (var i = 2; i < 4; i++) '${'ABCD'[i]} ${_rockName((ac >> i) & 1 == 1, (co >> i) & 1 == 1)}'].join(' · '),
          '정답 = **${choices[idx]}**  → 정답',
        ],
        trap: k < 2 ? '${chem(r'SiO_{2}')} 함량은 심성 · 화산 구분과 **관계없어요**. 결정 크기로만 나눠요.' : '결정 크기는 산성 · 염기성 구분과 **관계없어요**. 성분으로만 나눠요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '지질 시대와 표준 화석',
  deepHint: '넓은 지역에 짧은 기간 살았던 생물의 화석으로 지층의 시대를 정해요.',
  deep: [
    deepScreen(
      const [TableSpec([['지질 시대', '표준 화석'], ['고생대', '삼엽충 · 갑주어'], ['중생대', '암모나이트 · 공룡'], ['신생대', '화폐석 · 매머드']], colFlex: [3, 5], caption: '표준 화석 = 넓게 분포 · 짧게 생존')],
      say: '표준 화석은 **넓은 지역**에 걸쳐 **짧은 기간** 번성한 생물이라 시대를 정하는 시계처럼 써요. 반대로 고사리처럼 특정 환경에서 오래 산 생물은 **시상 화석**으로, 당시 환경을 알려 줘요.',
      formula: [ln('화석의 두 역할', size: 19, color: kGrey, bold: true), ln('표준 화석 → 시대', size: 25, bold: true, center: true, color: dTeal), ln('시상 화석 → 환경', size: 25, bold: true, center: true, color: dTeal)],
      check: [ln('확인  산호 화석 = 따뜻하고 얕은 바다', size: 19)],
      tone: kTeal,
      subject: '지구과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '지사 해석 · 사건의 순서',
    stem: '그림은 어떤 지역에서 일어난 지질 사건을 순서대로 나타낸 것이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [const FlowSpec([FlowNode('A 퇴적', icon: Icons.layers_rounded), FlowNode('B 퇴적', icon: Icons.layers_rounded), FlowNode('C 관입', icon: Icons.whatshot_rounded), FlowNode('융기 · 침식', icon: Icons.terrain_rounded), FlowNode('D 퇴적', icon: Icons.layers_rounded)], edges: ['', '', '', ''])],
    sol: [
      const FlowSpec([FlowNode('A 퇴적', icon: Icons.layers_rounded), FlowNode('B 퇴적', icon: Icons.layers_rounded), FlowNode('C 관입', icon: Icons.whatshot_rounded), FlowNode('융기 · 침식', icon: Icons.terrain_rounded), FlowNode('D 퇴적', icon: Icons.layers_rounded)], edges: ['', '', '', ''], hi: {3}, notes: ['침식면 = 부정합']),
    ],
    boxes: [
      bx('C 는 B 보다 나중에 형성되었다.', true, '관입한 암석은 관입당한 지층보다 **젊어요**(관입의 법칙).'),
      bx('B 와 D 사이에는 부정합이 있다.', true, '융기 · 침식 후 다시 퇴적했으니 그 경계는 **부정합**이에요.'),
      bx('A 가 가장 젊다.', false, 'A 는 가장 먼저 쌓였으니 가장 **오래된** 지층이에요.'),
    ],
    bubble: '먼저 일어난 사건이 더 오래돼요. **관입 · 침식** 같은 사건도 순서에 넣어요.',
    trap: '"젊다"는 나중에 생겼다는 뜻이에요. 가장 먼저 쌓인 A 는 가장 늙은 지층이에요.',
  ),
  multi(
    title: '그래프 + 표 · 화성암의 나이',
    stem: '그래프는 방사성 동위 원소 X 의 붕괴 곡선이고, 표는 화성암 P 의 측정 결과이다. **P 의 절대 연령**은?',
    q: [
      _decay(2),
      const TableSpec([['항목', '값'], ['처음 X 의 양', '100 %'], ['현재 X 의 양', '25 %']], colFlex: [3, 2]),
    ],
    sol: [
      _decay(2, n: 2, sol: true),
      const TableSpec([['항목', '값'], ['반감기', '2억 년'], ['반감 횟수', '2번']], colFlex: [3, 2], hiRows: {2: kTeal}),
    ],
    choices: const ['1억 년', '2억 년', '3억 년', '4억 년', '6억 년'],
    answer: 3,
    bubble: '그래프에서 **반감기**를 읽고, 25 % 가 되기까지 몇 번 절반이 되는지 세요.',
    steps: ['반감기 = 2억 년 (50 % 가 되는 시각)', '100 → 50 → 25 % : 2번', '2 × 2 = **4억 년**  → 정답'],
    trap: '2억 년은 반감기 자체예요. 25 % 는 반감기를 **두 번** 지난 값이에요.',
  ),
];
