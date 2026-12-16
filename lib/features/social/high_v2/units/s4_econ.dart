// 단원 원고: 경제 · 경제생활과 경제 문제 (희소성 · 기회비용 · 합리적 선택) — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② 원리 납득 자료해석(설명 → 이해 확인) → ③ 수치 변형 풀이 → ④ 실전(수능·모의고사형) → ⑤ 확장(수요 · 공급)
import 'package:morpheusmath/features/social/high_v2/units/kit.dart';
import 'package:morpheusmath/features/social/high_v2/units/soc_kit.dart' show glossaryScreen;
import 'package:morpheusmath/features/social/high_v2/units/plus/econ_plus.dart';

// ───────── Step 1: 기회비용 = 명시적 비용 + 암묵적 비용 ─────────
const _movieScene = PassageSpec([('상황', '민수는 토요일 4시간 동안 영화 관람, 아르바이트, 학원 특강 중 하나만 할 수 있다. 영화를 보면 입장료를 내야 하고, 선택하지 않은 활동의 이익은 얻지 못한다.')], kind: '지문', title: '민수의 토요일 선택');

/// f: 영화 입장료, a: 아르바이트 소득, b: 특강 가치 (모두 만 원)
TableSpec _oppTable(int f, int a, int b, {bool sol = false}) {
  final mx = a > b ? a : b;
  return TableSpec([
    ['선택지', '직접 지출', '얻을 수 있는 이익'],
    ['영화 관람', '$f', '—'],
    ['아르바이트', '0', '$a'],
    ['학원 특강', '0', '$b'],
    if (sol) ['영화의 기회비용', '$f + $mx', '= ${f + mx}'],
  ], colFlex: const [4, 3, 3], hiRows: sol ? {4: kOrange, (a > b ? 2 : 3): kGreen} : const {}, caption: '단위: 만 원');
}

// ───────── Step 2: 생산 가능 곡선 (직선) Y = s(m − X) ─────────
const _ppfScene = PassageSpec([('상황', '어떤 나라가 한정된 자원으로 X재와 Y재를 생산한다. 그래프는 자원을 모두 사용할 때 생산할 수 있는 X재와 Y재의 조합이다.')], kind: '지문', title: '생산 가능 곡선');

GraphSpec _ppf(int m, int s, {int? a, int? b, bool sol = false, Map<String, int>? named}) {
  final shapes = <GShape>[
    GLine([(0, (s * m).toDouble()), (m.toDouble(), 0)], kGreen, w: 3.6),
    if (a != null && b != null) GDots([(a.toDouble(), (s * (m - a)).toDouble()), (b.toDouble(), (s * (m - b)).toDouble())], kOrange, r: 7),
    if (sol && a != null && b != null) ...[
      GLine([(0, (s * (m - a)).toDouble()), (a.toDouble(), (s * (m - a)).toDouble())], kGrey, w: 1.6, dashed: true),
      GLine([(0, (s * (m - b)).toDouble()), (b.toDouble(), (s * (m - b)).toDouble())], kGrey, w: 1.6, dashed: true),
      GLine([(a.toDouble(), 0), (a.toDouble(), (s * (m - a)).toDouble())], kGrey, w: 1.6, dashed: true),
      GLine([(b.toDouble(), 0), (b.toDouble(), (s * (m - b)).toDouble())], kGrey, w: 1.6, dashed: true),
    ],
  ];
  return GraphSpec(
    tMax: m + 1,
    vMax: (s * m + s).toDouble(),
    tTicks: [for (var i = 1; i <= m; i++) i.toDouble()],
    vTicks: [for (var i = 1; i <= m; i++) (s * i).toDouble()],
    tTitle: 'X재 (개)',
    vTitle: 'Y재 (개)',
    grid: false,
    shapes: shapes,
    labels: [
      if (sol && a != null && b != null) GLabel(m * 0.5, (s * (m - a)).toDouble() * 0.5 + s * (m - b) * 0.5 + s * 1.0, 'Y재 ${s * (b - a)}개 감소', color: kRed, boxed: true, size: 15),
      if (named != null) for (final e in named.entries) GLabel(e.value.toDouble(), (s * (m - e.value)).toDouble(), e.key, color: kOrange, boxed: true, size: 16, nudge: const Offset(18, -18)),
    ],
    caption: '직선: 기울기의 크기 = X재 1개의 기회비용',
  );
}

final econUnit = UnitSpec(
  area: SubjArea.econ,
  badge: '경제1-01',
  title: '경제생활과 경제 문제 · 기회비용과 선택',
  conceptTitle: '개념 · 희소성 때문에 선택하고, 선택에는 대가가 있어요',
  conceptHint: '희소성 · 기회비용(명시적 + 암묵적) · 합리적 선택(편익 − 비용)을 익히고 수치로 연습해요.',
  deepLabel: '경제 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.savings_rounded, '용돈 2만 원\n한정된 자원'), (Icons.set_meal_rounded, '치킨 먹기'), (Icons.movie_rounded, '영화 보기')], caption: '둘 다 하고 싶은데 돈은 2만 원뿐!')],
      explain: '용돈이 2만 원인데 치킨도 먹고 싶고 영화도 보고 싶어요. 원하는 것은 많은데 돈과 시간은 한정되어 있죠. 이것이 **희소성**이에요. 희소성 때문에 **선택**이 생기고, 하나를 고르면 다른 하나를 **포기**해야 해요. 치킨을 골랐다면 포기한 영화의 가치가 **기회비용**이에요.',
      explainShort: '원하는 것 > 자원 = **희소성** → **선택** → 포기한 것의 가치 = **기회비용**',
      say: '치킨을 먹고 영화를 포기했다면, 영화를 보며 얻었을 만족의 가치는 무엇이라 부를까요?',
      reply: '기회비용이에요',
      then: '맞아요! 포기한 것 중 **가장 가치가 큰 것**이 기회비용이에요. 이제 눈에 보이는 비용과 안 보이는 비용으로 나눠 볼게요.',
    ),
    learnScreen(
      more: true,
      const [TableSpec([
        ['구분', '명시적 비용', '암묵적 비용'],
        ['뜻', '실제로 지불하는 비용', '포기한 대안의 가치'],
        ['예', '입장료 · 교통비', '그 시간에 벌 수 있던 소득'],
        ['눈에 보이나?', '보여요 (돈이 나감)', '안 보여요 (돈은 안 나감)'],
        ['기회비용', '두 비용을 합친 것', ''],
      ], colFlex: [3, 5, 5], dense: true, caption: '기회비용 = 명시적 비용 + 암묵적 비용')],
      intro: '기회비용은 **돈이 나간 것**만이 아니에요.',
      points: ['**명시적 비용**: 영화 입장료처럼 실제로 내는 돈', '**암묵적 비용**: 알바 소득처럼 포기한 **대안의 가치**', '포기한 대안이 여러 개면 그중 **가장 큰 것 하나**만 포함해요', '기회비용 = 명시적 비용 + 암묵적 비용'],
      tone: kGreen,
    ),
    learnScreen(
      more: true,
      const [TableSpec([
        ['대안', '편익', '비용', '순편익'],
        ['A', '10', '6', '4'],
        ['B', '12', '5', '7'],
        ['C', '9', '4', '5'],
      ], hiRows: {2: kGreen}, caption: '합리적 선택: 순편익이 가장 큰 B (단위: 만 원)')],
      intro: '**합리적 선택**은 편익과 비용을 비교해요.',
      points: ['순편익 = **편익 − 비용** (비용에는 암묵적 비용도 포함)', '순편익이 **가장 큰 대안**을 선택하는 것이 합리적이에요', '이미 써 버려 되돌릴 수 없는 **매몰 비용**은 선택에서 고려하지 않아요'],
      tone: kGreen,
    ),
    glossaryScreen(econ01Gloss, tone: kGreen),
    talkScreen(
      const [IconSceneSpec([(Icons.trending_up_rounded, '편익 12\n비용 5 → 순편익 7'), (Icons.trending_flat_rounded, '편익 10\n비용 6 → 순편익 4')])],
      ask: '편익 12 · 비용 5 인 대안과 편익 10 · 비용 6 인 대안 중 어느 쪽을 선택하는 것이 합리적일까요?',
      reply: '순편익이 7 로 더 큰 앞의 대안이에요',
      confirm: '정답! 편익이 크다고 무조건 좋은 게 아니라 **편익 − 비용**이 큰 쪽을 골라요. 12 − 5 = 7, 10 − 6 = 4 예요.',
      confirmShort: '12 − 5 = **7** > 10 − 6 = 4 → 순편익이 큰 쪽',
      summary: '희소성 → 선택 → 기회비용 → 순편익이 큰 선택',
    ),
  ],
  steps: [
    StepSpec(title: '기회비용 계산하기', kind: '지문 + 선택지 표', icon: Icons.calculate_rounded, hint: '명시적 비용과 암묵적 비용을 구분해 기회비용을 수치로 계산해요. 자료는 왼쪽 탭에서 바꿔 봐요.', dialogue: [
      dataExplain(
        [_movieScene, _oppTable(2, 6, 4)],
        explain: '용돈 2만 원으로 치킨과 영화 사이에서 고민한 장면을 떠올려 봐요. **하나를 고르면** 다른 하나는 포기해야 해요. 자료 1의 민수도 4시간 동안 영화, 아르바이트, 특강 중 **하나만** 할 수 있어요.',
        more: ['영화를 고르면 내는 입장료는 눈에 보이는 **명시적 비용**이에요. 그런데 그 4시간에 아르바이트를 했다면 벌었을 돈은 눈에 안 보여도 실제로 포기한 **암묵적 비용**이에요. 둘을 더해야 영화의 진짜 비용, **기회비용**이 돼요.'],
        explainShort: '입장료 = **명시적 비용**, 포기한 알바 소득 = **암묵적 비용** → 둘을 더한 것이 기회비용',
        go: '표 숫자로 계산해 볼게요  ›',
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataExplain(
        [_movieScene, _oppTable(2, 6, 4, sol: true)],
        tab: 1,
        explain: '자료 2를 읽어 볼게요. 영화를 선택하면 입장료 **2만 원**이 명시적 비용이에요. 그리고 4시간을 영화에 쓰면 아르바이트(6만 원)나 특강(4만 원)을 못 해요. 포기한 선택지 중 **가장 가치가 큰 것** 하나만 암묵적 비용으로 넣어요. 여기서는 **6만 원**이에요.',
        more: ['그래서 기회비용은 2 + 6 = **8만 원**이에요. 아르바이트와 특강을 모두 더해 12만 원이라고 하면 틀려요. 한 번에 하나만 선택할 수 있으니 포기한 것 중 **차선책 하나**가 기준이에요.'],
        explainShort: '입장료 2 + 포기한 최선의 대안(알바) 6 = **8만 원**',
        key: ['기회비용 = 직접 지출 + 포기한 최선의 대안', '포기한 대안은 가장 큰 것 하나만'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_movieScene, _oppTable(1, 3, 8, sol: true)],
        tab: 1,
        ask: '이번엔 입장료 1만 원, 아르바이트 3만 원, 특강 8만 원이에요. 영화 관람의 기회비용은 얼마일까요?',
        askShort: '입장료 1, 알바 3, 특강 8 → 영화의 기회비용은?',
        reply: '1 + 8 = 9만 원이에요',
        confirm: '정답! 포기한 것 중 가치가 가장 큰 **특강 8만 원**이 암묵적 비용이에요.',
        more: ['흔한 함정: 입장료만 보고 1만 원이라 하거나, 알바 3과 특강 8 을 모두 더해 12만 원이라 하는 거예요. **직접 지출 + 포기한 최선의 대안 하나**예요.'],
        confirmShort: '1 + 8 = **9만 원**. 최선의 대안 하나만 더해요',
        ack: '이해했어요 ✓',
        go: '한 문제 더 확인할게요  ›',
      ),
      dataCheck(
        [_movieScene, _oppTable(2, 6, 4, sol: true)],
        tab: 1,
        ask: '아르바이트로 벌 6만 원은 지갑에서 나가지 않는데 왜 비용일까요?',
        askShort: '돈이 안 나가는 6만 원이 왜 비용일까?',
        reply: '그 시간에 알바를 했다면 얻을 수 있던 가치를 포기했기 때문이에요',
        confirm: '정답! 비용은 돈이 나가는 것만이 아니라 **포기한 가치**예요.',
        more: ['보기에 2 + 4 = 6 이 있다면 **작은 가치(특강)** 를 더한 함정이에요. 포기한 것 중 **가장 큰 값**(6)을 골라야 해요. 표에서 큰 값부터 찾아요.'],
        confirmShort: '포기한 가치도 비용. 포기한 것 중 **가장 큰 값**을 더해요',
      ),
    ], rule: rule([R('f', 1, 3), R('a', 3, 9), R('b', 3, 9)], {'f': 2, 'a': 6, 'b': 4}, valid: (p) => p['a'] != p['b'], (p) {
      final f = p['f']!, a = p['a']!, b = p['b']!, mx = a > b ? a : b, mn = a > b ? b : a;
      return pi(
        stem: '표는 민수가 토요일 4시간 동안 할 수 있는 활동 중 하나를 고를 때의 정보이다. 민수가 **영화 관람**을 선택할 때의 기회비용(만 원)은?',
        q: [_movieScene, _oppTable(f, a, b)],
        sol: [_movieScene, _oppTable(f, a, b, sol: true)],
        correct: f + mx,
        wrong: [f + mn, mx, f + a + b, f],
        fill: 1,
        unit: '만 원',
        bubble: '**직접 지출(명시적)** 과 **포기한 최선의 대안(암묵적)** 을 구분해서 더해요.',
        steps: ['명시적 비용 = 입장료 $f만 원', '포기한 대안: 아르바이트 $a, 특강 $b → 가장 큰 값 $mx만 원 (암묵적 비용)', '$f + $mx = **${f + mx}만 원**  → 정답'],
        trap: '${f + mn}은 **작은 대안($mn만 원)** 을 더한 값, ${f + a + b}는 대안을 **모두** 더한 값, $mx 는 입장료를 **빠뜨린** 값, $f 는 암묵적 비용을 빠뜨린 값이에요.',
      );
    })),
    StepSpec(title: '생산 가능 곡선과 기회비용', kind: '지문 + 그래프', icon: Icons.show_chart_rounded, hint: '생산 가능 곡선에서 X재를 늘릴 때 포기하는 Y재의 양을 읽어 기회비용을 구해요.', dialogue: [
      dataExplain(
        [_ppfScene, _ppf(6, 3)],
        explain: '과자와 음료를 만드는 작은 공장을 떠올려 봐요. 일손이 정해져 있어서 과자를 더 만들면 음료는 줄어들어요. 자원이 **한정**되어 있으니 한쪽을 늘리려면 다른 쪽을 **포기**해야 하죠. 이 관계를 그린 것이 **생산 가능 곡선**이에요.',
        more: ['자료 1의 나라도 X재와 Y재를 만들어요. 곡선 위의 점은 자원을 **모두 효율적으로 쓴** 조합이고, 오른쪽으로 갈수록 X재는 늘고 Y재는 줄어요. 이 **줄어든 양이 곧 기회비용**이에요.'],
        explainShort: '곡선 위 = 자원을 모두 사용한 조합. X재를 늘리면 Y재가 줄어요 → **기회비용**',
        go: '그래프를 읽어 볼게요  ›',
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataExplain(
        [_ppfScene, _ppf(6, 3, a: 2, b: 5, sol: true)],
        tab: 1,
        explain: '자료 2를 읽어 볼게요. X재가 2개일 때 Y재는 12개, X재가 5개일 때 Y재는 3개예요. X재를 3개 늘렸더니 Y재가 12 → 3, 곧 **9개 줄었어요**. 이 9개가 X재 3개를 더 만들 때의 기회비용이에요.',
        more: ['직선이면 X재 1개를 늘릴 때 포기하는 Y재가 **언제나 3개**로 같아요(기울기의 크기). 그래서 3 × 3 = 9개로도 구할 수 있어요. 곡선이 휘면 기회비용이 변하지만, 지금은 직선으로 원리부터 익혀요.'],
        explainShort: 'X재 2 → 5 (3개 증가): Y재 12 → 3, **9개 감소** = 3 × 3',
        key: ['기회비용 = 줄어든 Y재의 양', '직선: X재 1개당 Y재 3개씩 포기'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_ppfScene, _ppf(6, 3, a: 1, b: 4, sol: true)],
        tab: 1,
        ask: '이번엔 X재를 1개에서 4개로 늘려요. 포기해야 하는 Y재는 몇 개일까요?',
        askShort: 'X재 1 → 4 개, 포기하는 Y재는?',
        reply: '3개 늘렸으니 3 × 3 = 9개예요',
        confirm: '정답! Y재가 15개에서 6개가 되었으니 15 − 6 = 9개 줄었어요.',
        more: ['함정! 그래프에서 4개일 때의 **남은 Y재 6개**를 답으로 고르기 쉬워요. 묻는 것은 **줄어든 양**(차이)이지 남은 양이 아니에요. 두 점의 값을 모두 읽어서 빼요.'],
        confirmShort: '15 − 6 = **9개 감소** (남은 6개가 아님)',
        ack: '이해했어요 ✓',
        go: '한 문제 더 확인할게요  ›',
      ),
      dataCheck(
        [_ppfScene, _ppf(6, 3, a: 0, b: 1, sol: true)],
        tab: 1,
        ask: 'X재가 0개일 때 Y재는 18개예요. 이 점에서 X재 1개를 만들려면 Y재를 몇 개 포기할까요?',
        askShort: 'X재 0 → 1 개, 포기하는 Y재는?',
        reply: '3개예요. 직선이라 어디서든 기울기와 같아요',
        confirm: '정답! 직선 곡선은 **시작점과 관계없이** X재 1개당 기회비용이 같아요.',
        more: ['그래서 문제의 두 점이 어디이든 **늘린 X재 개수 × 3**이에요. 눈금을 하나하나 읽기 전에 "개수 차이 × 기울기"로 검산하면 실수가 줄어요.'],
        confirmShort: '직선 → X재 1개당 **3개**로 일정. 검산: 개수 차이 × 3',
      ),
    ], rule: rule([R('m', 4, 6), R('s', 1, 4), R('a', 0, 3), R('d', 1, 3)], {'m': 6, 's': 3, 'a': 2, 'd': 3}, valid: (p) => p['a']! + p['d']! <= p['m']!, (p) {
      final m = p['m']!, s = p['s']!, a = p['a']!, d = p['d']!, b = a + d;
      return pi(
        stem: '그래프는 어떤 나라의 생산 가능 곡선이다. X재 생산량을 **$a개에서 $b개로** 늘릴 때 포기해야 하는 Y재의 수량(개)은?',
        q: [_ppfScene, _ppf(m, s)],
        sol: [_ppfScene, _ppf(m, s, a: a, b: b, sol: true)],
        correct: s * d,
        wrong: [s, s * (m - b), s * (m - a), s * m],
        fill: s,
        unit: '개',
        bubble: '두 점의 **Y재 값을 읽어 빼요.** 남은 양이 아니라 **줄어든 양**이 기회비용이에요.',
        steps: ['X재 $a개 → Y재 ${s * (m - a)}개, X재 $b개 → Y재 ${s * (m - b)}개', '줄어든 Y재 = ${s * (m - a)} − ${s * (m - b)} = ${s * d}개', '검산: 늘린 X재 $d개 × 기울기 $s = **${s * d}개**  → 정답'],
        trap: '${s * (m - b)}개는 $b개일 때 **남은 Y재**, ${s * (m - a)}개는 $a개일 때의 Y재, $s개는 **X재 1개당** 기회비용이에요. 묻는 것은 늘린 구간 전체의 감소량이에요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '수요 · 공급과 시장 가격',
  deepHint: '소비자와 생산자가 만나 가격이 정해지는 원리를 미리 살펴봐요 — 경제 다음 단원 미리보기.',
  deep: [
    deepScreen(
      [GraphSpec(
        tMax: 10,
        vMax: 10,
        tTicks: const [],
        vTicks: const [],
        tTitle: '수량',
        vTitle: '가격',
        shapes: const [GLine([(1, 9), (9, 1)], kBlue, w: 3.6), GLine([(1, 1), (9, 9)], kRed, w: 3.6), GDots([(5, 5)], kOrange, r: 8)],
        labels: const [GLabel(1.2, 9.4, '수요 D', color: kBlue, size: 17), GLabel(8.6, 9.4, '공급 S', color: kRed, size: 17), GLabel(5.4, 4.2, '균형 E', color: kOrange, size: 17)],
        caption: '수요곡선 · 공급곡선 · 균형',
      )],
      say: '가격이 오르면 소비자는 **덜 사려** 하고(수요 감소), 생산자는 **더 팔려** 해요(공급 증가). 두 곡선이 만나는 점에서 **균형 가격과 균형 거래량**이 정해져요. 모든 선택에 기회비용이 있듯, 시장 가격도 선택들이 모여 만들어져요.',
      formula: [ln('시장 균형', size: 19, color: kGrey, bold: true), ln('수요량 = 공급량 → 균형 가격', size: 24, bold: true, center: true, color: dGreen)],
      check: [ln('확인  가격 ↑ → 수요량 ↓', size: 19), ln('가격 ↑ → 공급량 ↑', size: 20)],
      subject: '경제',
    ),
  ],
);

// ───────── 실전(수능·모의고사형) ─────────
const _optScene = PassageSpec([('상황', '병은 방과 후 시간에 할 수 있는 세 가지 활동 A ~ C 중 하나를 선택하려 한다. 단위는 만 원이며, 순편익은 편익에서 명시적 비용과 암묵적 비용을 모두 뺀 값이다.')], kind: '지문', title: '활동 선택');

final _mock = [
  combo(
    title: '지문 + 표 · 기회비용과 합리적 선택',
    stem: '표는 병이 선택할 수 있는 활동 A ~ C 의 편익과 비용이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은? (단, 병은 하나만 선택할 수 있다.)',
    q: const [
      _optScene,
      TableSpec([
        ['대안', '편익', '명시적 비용', '암묵적 비용'],
        ['A', '8', '2', '3'],
        ['B', '10', '2', '6'],
        ['C', '7', '1', '1'],
      ], colFlex: [2, 3, 4, 4], caption: '단위: 만 원'),
    ],
    sol: const [
      _optScene,
      TableSpec([
        ['대안', '편익', '명시적', '암묵적', '순편익'],
        ['A', '8', '2', '3', '3'],
        ['B', '10', '2', '6', '2'],
        ['C', '7', '1', '1', '5'],
      ], colFlex: [2, 3, 3, 3, 3], hiRows: {3: kGreen}, caption: '순편익 = 편익 − (명시적 + 암묵적)'),
    ],
    boxes: [
      bx('A 를 선택할 때의 기회비용은 5만 원이다.', true, '명시적 2 + 암묵적 3 = **5만 원**이에요.'),
      bx('병의 합리적 선택은 C 이다.', true, '순편익이 A 3, B 2, C **5**로 C 가 가장 커요.'),
      bx('B 의 암묵적 비용 6만 원은 병이 실제로 지불하는 돈이다.', false, '암묵적 비용은 **포기한 대안의 가치**이지 실제로 내는 돈이 아니에요. 실제 지출은 명시적 비용 2만 원이에요.'),
    ],
    bubble: '**순편익 = 편익 − (명시적 + 암묵적)** 을 대안마다 구하고, 기회비용은 두 비용의 합이에요.',
    trap: '편익이 가장 큰 B(10)를 고르기 쉬워요. 합리적 선택은 **비용까지 뺀 순편익**이 가장 큰 대안이에요.',
  ),
  multi(
    title: '그래프 + 표 · 생산 가능 곡선의 기회비용',
    stem: '그래프는 A국의 생산 가능 곡선이고, 표는 생산 조합 P, Q 의 X재 생산량이다. P 에서 Q 로 이동할 때 포기해야 하는 **Y재의 수량**은?',
    q: [
      _ppf(6, 3),
      const TableSpec([
        ['조합', 'P', 'Q'],
        ['X재 (개)', '2', '5'],
      ], caption: '두 조합은 모두 곡선 위의 점'),
    ],
    sol: [
      _ppf(6, 3, a: 2, b: 5, sol: true, named: const {'P': 2, 'Q': 5}),
      const TableSpec([
        ['조합', 'P', 'Q'],
        ['X재 (개)', '2', '5'],
        ['Y재 (개)', '12', '3'],
      ], hiRows: {2: kOrange}),
    ],
    choices: const ['3개', '6개', '9개', '12개', '15개'],
    answer: 2,
    bubble: '곡선에서 P, Q 의 **Y재 값**을 각각 읽고, 줄어든 양을 구해요.',
    steps: ['P: X재 2개 → Y재 12개', 'Q: X재 5개 → Y재 3개', '12 − 3 = **9개**  (검산: X재 3개 × 3)  → 정답'],
    trap: '3개는 Q 에서 **남은 Y재** 또는 X재 1개당 기회비용이고, 12개는 P 의 Y재예요. 묻는 것은 두 점 사이에서 **줄어든 양**이에요.',
  ),
];
