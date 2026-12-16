// 단원 원고: 지구과학Ⅰ · 대기와 해양의 상호 작용 · 기후 변화 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(용승 · 엘니뇨 · 라니냐 · 지구 열수지 · 온실 효과) → ② Step(엘니뇨 관측 표 · 열수지 표) → ③ 실전 → ④ 확장(밀란코비치 주기)
import 'kit.dart';

/// 동태평양 수온 편차 그래프 (월) : 엘니뇨(+) 뒤 라니냐(−)
GraphSpec _anom({bool sol = false}) => GraphSpec(
      tMax: 24,
      vMin: -3,
      vMax: 3,
      tStep: 2,
      vStep: 1,
      grid: sol,
      tTicks: const [6, 12, 18],
      vTicks: const [-2, -1, 0, 1, 2],
      vTitle: '수온 편차 (°C)',
      tTitle: '시간 (월)',
      shapes: [
        GLine(const [(0, 0), (3, 1), (6, 2), (9, 1.5), (12, 0), (15, -1), (18, -2), (21, -1), (24, 0)], kTeal, w: 3.6),
        if (sol) GLine(const [(0, 0.5), (24, 0.5)], kRed, w: 1.6, dashed: true),
        if (sol) GLine(const [(0, -0.5), (24, -0.5)], kBlue, w: 1.6, dashed: true),
      ],
      labels: sol ? [GLabel(6, 2.6, '엘니뇨', color: kRed, boxed: true, size: 13), GLabel(18, -2.6, '라니냐', color: kBlue, boxed: true, size: 13)] : const [],
      caption: '동태평양 적도 해역 표층 수온 편차 (평년 = 0)',
    );

/// 관측 문장 : (내용, 엘니뇨이면 true)
const _obs = [
  ('무역풍이 평상시보다 약하다', true),
  ('동태평양의 용승이 약하다', true),
  ('서태평양의 강수량이 줄어든다', true),
  ('동태평양 수온 약층이 깊어진다', true),
  ('무역풍이 평상시보다 강하다', false),
  ('동태평양의 용승이 강하다', false),
  ('서태평양의 강수량이 늘어난다', false),
  ('동태평양 수온 약층이 얕아진다', false),
];

/// 관측 A~D : 비트가 1 이면 엘니뇨 문장(i), 0 이면 라니냐 문장(i+4)
TableSpec _obsTable(int mask, {bool sol = false, int ask = 0}) => TableSpec([
      ['관측', '내용', if (sol) '시기'],
      for (var i = 0; i < 4; i++)
        ['ABCD'[i], _obs[(mask >> i) & 1 == 1 ? i : i + 4].$1, if (sol) ((mask >> i) & 1 == 1 ? '엘니뇨' : '라니냐')],
    ], colFlex: sol ? const [2, 8, 3] : const [2, 8], hiRows: sol ? {for (var i = 0; i < 4; i++) if (((mask >> i) & 1 == 1) == (ask == 0)) i + 1: kTeal} : const {}, caption: '태평양 적도 부근의 관측 A ~ D');

/// 지구 열수지 : 태양 복사 100 중 반사 r, 대기 흡수 a, 지표 흡수 100 − r − a
TableSpec _heat(int r, int a, {int? ask, bool sol = false}) {
  String c(int v, int k) => !sol && ask == k ? '?' : '$v';
  return TableSpec([
    const ['태양 복사 100 의 행방', '양 (상댓값)'],
    ['반사 (구름 · 대기 · 지표)', c(r, 3)],
    ['대기 흡수', c(a, 2)],
    ['지표 흡수', c(100 - r - a, 0)],
    ['지구가 우주로 방출', c(100 - r, 1)],
  ], colFlex: const [7, 4], hiRows: sol && ask != null ? {[3, 4, 2][ask]: kTeal} : const {}, caption: '복사 평형 : 흡수량 = 방출량');
}

BarSpec _heatBar(int r, int a) => BarSpec([
      BarItem('반사', r.toDouble(), color: kGrey),
      BarItem('대기 흡수', a.toDouble(), color: kTeal),
      BarItem('지표 흡수', (100 - r - a).toDouble(), color: kOrange),
    ], yMax: 70, yStep: 10, yTitle: '상댓값', hi: const {2}, caption: '합 = 100');

/// 이산화 탄소 농도 그래프 (1980 → 2020)
GraphSpec _co2({bool sol = false}) => GraphSpec(
      tMax: 44,
      vMax: 440,
      tStep: 10,
      vStep: 20,
      grid: sol,
      tTicks: const [10, 20, 30, 40],
      vTicks: const [340, 380, 400, 420],
      vTitle: r'$\text{CO}_{2}$ (ppm)',
      tTitle: '1980년 이후 (년)',
      shapes: [
        GLine(const [(0, 340), (40, 420)], kTeal, w: 3.6),
        if (sol) GLine(const [(30, 0), (30, 400)], kOrange, w: 1.8, dashed: true),
      ],
      labels: sol ? [GLabel(30, 412, '2010년 : 400', color: kOrange, boxed: true, size: 13, anchor: Alignment.centerRight)] : const [],
      caption: '대기 중 이산화 탄소 농도',
    );

final climateUnit = UnitSpec(
  area: SciArea.earth,
  badge: '지구1-04',
  title: '대기 · 해양 상호 작용과 기후 변화',
  conceptTitle: '개념 · 바다와 바람의 줄다리기',
  conceptHint: '무역풍과 용승이 만드는 엘니뇨 · 라니냐, 그리고 지구 열수지와 온실 효과로 기후 변화를 이해해요.',
  deepLabel: '지구과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.bathtub_rounded, '욕조 물을 한쪽으로\n불면 쌓임'), (Icons.air_rounded, '무역풍\n동 → 서로 붊'), (Icons.waves_rounded, '빈자리에\n찬물이 솟음(용승)')], caption: '바람이 바다를 민다')],
      explain: '욕조 물을 한쪽으로 불면 표면 물이 반대편에 쌓이고, 빈자리로 아래 찬물이 올라와요. 태평양 적도에서는 **무역풍**이 동쪽에서 서쪽으로 불며 이 일을 해요. 그래서 평소 서태평양은 따뜻하고 비가 많고, 동태평양은 **찬물이 솟는 용승**으로 차가워요. 무역풍이 **약해지면** 따뜻한 물이 동쪽으로 돌아가 동태평양 수온이 오르는 **엘니뇨**가 돼요. 반대로 무역풍이 강해지면 **라니냐**가 돼요.',
      explainShort: '무역풍 약화 → 따뜻한 물이 동쪽으로 → **엘니뇨**. 무역풍 강화 → **라니냐**.',
      say: '무역풍이 약해지면 동태평양의 용승은 강해질까요, 약해질까요?',
      sayShort: '무역풍이 약해지면 동태평양 용승은?',
      reply: '밀어내는 힘이 약하니 용승도 약해져요',
      then: '정확해요! 수온 편차 그래프로 두 현상을 구별해 볼게요.',
    ),
    learnScreen(
      more: true,
      [_anom(sol: true)],
      intro: '동태평양 수온 편차가 **+** 이면 엘니뇨, **−** 이면 라니냐예요.',
      points: ['엘니뇨 : 무역풍 약화, 동태평양 용승 약화 · 수온 약층 깊어짐', '엘니뇨 : 동태평양 강수 ↑, 서태평양 가뭄', '라니냐 : 무역풍 강화, 용승 강화 · 수온 약층 얕아짐', '라니냐 : 서태평양 강수 ↑, 동태평양 건조'],
      tone: kTeal,
    ),
    learnScreen(
      [_heat(30, 20, sol: true), _heatBar(30, 20)],
      intro: '지구는 받은 만큼 내보내는 **복사 평형** 상태예요.',
      points: ['태양 복사 100 중 30 은 반사(반사율 30 %)', '흡수한 70 = 우주로 방출하는 지구 복사 70', '온실 기체는 지표 복사를 흡수했다 **다시 지표로** 방출', '온실 기체 증가 → 지표 평균 기온 상승 (지구 온난화)'],
      tone: kTeal,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.ac_unit_rounded, '빙하가 녹음'), (Icons.wb_sunny_rounded, '반사율 ↓')], caption: '온난화가 빨라지는 이유')],
      ask: '빙하가 녹아 지표 반사율이 낮아지면 지구 온난화는 어떻게 될까요?',
      reply: '흡수하는 태양 에너지가 늘어 더 빨라져요',
      confirm: '정답! 하얀 빙하 대신 어두운 바다 · 땅이 드러나면 햇빛을 더 **흡수**해 더 따뜻해지고, 그래서 빙하가 또 녹아요. 이렇게 스스로 강해지는 고리를 **양성 피드백**이라고 해요.',
      summary: '엘니뇨 · 라니냐 · 복사 평형 · 온실 효과',
    ),
  ],
  steps: [
    StepSpec(title: '엘니뇨와 라니냐', kind: '관측 표', icon: Icons.waves_rounded, hint: '무역풍 약화와 연결되는 현상이면 엘니뇨, 강화와 연결되면 라니냐예요.', dialogue: [
      dataExplain(
        [_obsTable(5, sol: true), _anom(sol: true)],
        explain: '엘니뇨와 라니냐는 **무역풍 다이얼 하나**로 모두 설명돼요. 다이얼을 **약하게** 돌리면(엘니뇨) 따뜻한 물이 동쪽으로 퍼져 동태평양 용승이 약해지고, 따뜻한 층이 두꺼워져 수온 약층이 **깊어져요**. 비구름도 따뜻한 물을 따라 동쪽으로 가서 서태평양은 가물어요. 표의 A(무역풍 약함)와 C(서태평양 강수 감소)는 이 경우라 엘니뇨예요. 반대로 B(용승 강함)와 D(수온 약층 얕아짐)는 다이얼을 **세게** 돌린 라니냐의 모습이에요.',
        explainShort: '무역풍 약 → 엘니뇨(A, C), 무역풍 강 → 라니냐(B, D). 모든 현상이 무역풍에서 출발해요.',
        key: ['엘니뇨 = 무역풍 약화', '라니냐 = 무역풍 강화'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_obsTable(5, sol: true), _anom(sol: true)],
        ask: '엘니뇨 시기에 **동태평양 연안의 어획량**은 어떻게 될까요?',
        askShort: '엘니뇨 때 동태평양 어획량은?',
        opts: [
          q('늘어난다', '어획량이 늘려면 영양염이 풍부한 찬물이 많이 솟아야 해요. 엘니뇨에는 용승이 **약해져요**.', s: '용승이 약해져요'),
          q('줄어든다', '정답! 용승은 깊은 곳의 **영양염**을 올려 플랑크톤과 물고기를 키워요. 엘니뇨로 용승이 약해지면 영양염 공급이 줄어 **어획량이 감소**해요. 페루 어부들이 이 현상을 처음 알아챘어요.', ok: true),
          q('변화 없다', '어획량은 용승이 나르는 영양염에 크게 좌우돼요. 용승이 바뀌면 어획량도 **변해요**.', s: '용승이 바뀌면 변해요'),
          q('서태평양과 같아진다', '두 해역은 정반대로 변해요. 엘니뇨 때 서태평양은 **가뭄**, 동태평양은 비가 많아져요.', s: '두 해역은 반대로 변해요'),
        ],
      ),
    ], rule: rule([R('mk', 1, 14), R('a', 0, 1)], {'mk': 5, 'a': 0}, (p) {
      final mk = p['mk']!, a = p['a']!;
      final ans = a == 0 ? mk : (~mk) & 15;
      final (choices, idx) = setChoices(ans);
      final who = a == 0 ? '엘니뇨' : '라니냐';
      return pi(
        stem: '표는 태평양 적도 부근에서 관측한 현상 A ~ D 이다. A ~ D 중 **$who 시기**에 나타나는 것만을 있는 대로 고른 것은?',
        q: [_obsTable(mk)],
        sol: [_obsTable(mk, sol: true, ask: a), _anom(sol: true)],
        correct: idx,
        choices: choices,
        unit: '',
        bubble: '각 현상이 **무역풍 약화**(엘니뇨)에서 나오는지, **강화**(라니냐)에서 나오는지 따져요.',
        steps: [
          [for (var i = 0; i < 2; i++) '${'ABCD'[i]} ${(mk >> i) & 1 == 1 ? '엘니뇨' : '라니냐'}'].join(' · '),
          [for (var i = 2; i < 4; i++) '${'ABCD'[i]} ${(mk >> i) & 1 == 1 ? '엘니뇨' : '라니냐'}'].join(' · '),
          '정답 = **${choices[idx]}**  → 정답',
        ],
        trap: '엘니뇨 때 수온 약층은 **깊어져요**. 따뜻한 물이 두껍게 쌓이기 때문이에요.',
      );
    })),
    StepSpec(title: '지구의 열수지', kind: '열수지 표', icon: Icons.wb_sunny_rounded, hint: '태양 복사 100 = 반사 + 대기 흡수 + 지표 흡수, 방출 = 100 − 반사.', dialogue: [
      dataExplain(
        [_heat(30, 20, sol: true), _heatBar(30, 20)],
        explain: '지구의 열수지는 **월급 가계부**와 같아요. 태양에서 100 을 받으면 30 은 구름과 지표가 그대로 **반사**해 돌려보내요. 나머지 70 중 20 은 대기가, **50** 은 지표가 흡수해요. 지구 전체로 보면 흡수한 70 만큼을 다시 우주로 내보내야 기온이 일정하게 유지되는데, 이것이 **복사 평형**이에요. 그래서 우주로 방출하는 양은 100 − 30 = **70** 이에요. 반사가 늘거나 줄면 이 가계부 전체가 바뀌어요.',
        explainShort: '반사 30 · 대기 20 · 지표 **50**. 방출 = 흡수 = 100 − 30 = **70** (복사 평형).',
        key: ['100 = 반사 + 대기 흡수 + 지표 흡수', '방출 = 흡수 = 100 − 반사'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_heat(30, 20, sol: true), _heatBar(30, 20)],
        ask: '온실 기체가 늘어도 복사 평형이 다시 이루어진다면, 우주로 방출하는 양(반사율은 그대로)은 어떻게 될까요?',
        askShort: '온실 기체 증가 후 새 평형에서 방출량은?',
        opts: [
          q('70 보다 줄어든다', '방출이 줄어든 채로는 평형이 아니에요. 지구는 데워져서 결국 흡수량 70 만큼 **다시 방출**해요.', s: '평형이면 흡수 = 방출'),
          q('70 으로 같다', '정답! 반사율이 그대로면 흡수량은 70 이고, 새 평형에서도 방출량은 **70** 이에요. 다만 그 70 을 내보내기 위해 지표 온도가 **더 높은** 상태에서 평형을 이뤄요. 이것이 온난화예요.', ok: true),
          q('70 보다 늘어난다', '방출이 흡수보다 많으면 지구가 계속 식게 돼요. 평형에서는 **같아요**.', s: '평형이면 같아요'),
          q('100 이 된다', '100 은 받은 태양 복사 전체예요. 그중 30 은 반사로 이미 나갔어요.', s: '반사 30 을 빼야 해요'),
        ],
      ),
    ], rule: rule([R('r', 25, 35, 5), R('a', 15, 25, 5), R('k', 0, 2)], {'r': 30, 'a': 20, 'k': 0}, (p) {
      final r = p['r']!, a = p['a']!, k = p['k']!;
      final ans = [100 - r - a, 100 - r, a][k];
      final name = ['지표가 흡수하는 양', '지구가 우주로 방출하는 양', '대기가 흡수하는 양'][k];
      return pi(
        stem: '표는 지구에 들어오는 태양 복사 100 의 행방이다. 지구가 복사 평형 상태일 때 **$name**은?',
        q: [_heat(r, a, ask: k)],
        sol: [_heat(r, a, ask: k, sol: true), _heatBar(r, a)],
        correct: ans,
        wrong: k == 0 ? [100 - r, 100 - a, ans + 10] : k == 1 ? [100 - r - a, r, 100] : [100 - r, r, ans + 10],
        fill: 5,
        max: 100,
        unit: '',
        bubble: k == 1 ? '복사 평형이면 **흡수 = 방출**이에요. 흡수량 = 100 − 반사.' : '세 행방의 합이 **100** 이 되도록 맞춰요.',
        steps: k == 0
            ? ['100 − 반사 $r − 대기 $a', '= ${100 - r - a}', '$name = **$ans**  → 정답']
            : k == 1
                ? ['흡수 = 100 − $r = ${100 - r}', '방출 = 흡수', '$name = **$ans**  → 정답']
                : ['방출 ${100 - r} = 대기 흡수 + 지표 흡수 ${100 - r - a}', '${100 - r} − ${100 - r - a}', '$name = **$ans**  → 정답'],
        trap: k == 1 ? '반사된 $r 은 흡수되지 않았으니 방출에 포함하지 않아요.' : '반사 $r 을 빼는 것을 잊으면 값이 커져요. 합은 항상 **100** 이에요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '기후 변화의 자연적 요인',
  deepHint: '지구 공전 궤도와 자전축의 변화(밀란코비치 주기)가 빙하기를 만들어요.',
  deep: [
    deepScreen(
      const [TableSpec([['요인', '주기 (약)', '변화'], ['이심률', '10만 년', '궤도 모양'], ['자전축 기울기', '4만 1천 년', '21.5° ~ 24.5°'], ['세차 운동', '2만 6천 년', '자전축 방향']], colFlex: [4, 4, 4], caption: '밀란코비치 주기')],
      say: '자전축 기울기가 **커지면** 여름엔 더 덥고 겨울엔 더 추워져 계절 차가 커져요. 이런 천문학적 변화가 수만 년 주기로 겹쳐 빙하기와 간빙기가 번갈아 왔어요. 하지만 지금의 온난화는 이 주기보다 훨씬 **빠르게** 일어나 인간 활동이 주원인으로 꼽혀요.',
      formula: [ln('기울기 ↑ → 연교차 ↑', size: 26, bold: true, center: true, color: dTeal)],
      check: [ln('확인  화산 분출 화산재 → 반사율 ↑ → 일시적 냉각', size: 19)],
      tone: kTeal,
      subject: '지구과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '수온 편차 그래프 · 엘니뇨와 라니냐',
    stem: '그래프는 동태평양 적도 해역의 표층 수온 편차이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [_anom()],
    sol: [_anom(sol: true)],
    boxes: [
      bx('6개월일 때는 엘니뇨 시기이다.', true, '수온 편차가 **+2 °C** 로 평년보다 높아요.'),
      bx('무역풍은 18개월일 때가 6개월일 때보다 강하다.', true, '18개월은 라니냐 시기라 무역풍이 **강해요**.'),
      bx('동태평양의 용승은 6개월일 때가 18개월일 때보다 강하다.', false, '엘니뇨(6개월)에는 용승이 **약해요**.'),
    ],
    bubble: '편차가 **+** 이면 엘니뇨(무역풍 약), **−** 이면 라니냐(무역풍 강)로 짝지어요.',
    trap: '동태평양 수온이 높다는 것은 찬물 용승이 **약하다**는 뜻이에요.',
  ),
  multi(
    title: '그래프 + 표 · 온난화와 이산화 탄소',
    stem: '그래프는 대기 중 이산화 탄소 농도 변화이고, 표는 연도별 지구 평균 기온 편차이다. **기온 편차가 +0.8 °C 인 해의 이산화 탄소 농도**는?',
    q: [
      _co2(),
      const TableSpec([['연도', '기온 편차 (°C)'], ['1990', '+0.4'], ['2000', '+0.6'], ['2010', '+0.8']], colFlex: [1, 1]),
    ],
    sol: [
      _co2(sol: true),
      const TableSpec([['연도', '기온 편차 (°C)'], ['1990', '+0.4'], ['2000', '+0.6'], ['2010', '+0.8']], colFlex: [1, 1], hiRows: {3: kOrange}),
    ],
    choices: const ['380 ppm', '390 ppm', '400 ppm', '410 ppm', '420 ppm'],
    answer: 2,
    bubble: '표에서 **연도**를 찾고, 그래프 가로축(1980년 이후)으로 바꿔 읽어요.',
    steps: ['기온 편차 +0.8 °C → 2010년', '2010년 = 1980년 이후 30년', '그래프 30년 → **400 ppm**  → 정답'],
    trap: '420 ppm 은 2020년(40년) 값이에요. 가로축은 연도가 아니라 **1980년 이후 경과 년수**예요.',
  ),
];
