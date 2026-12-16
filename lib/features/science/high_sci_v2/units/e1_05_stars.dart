// 단원 원고: 지구과학Ⅰ · 별의 물리량과 진화 (겉보기 · 절대 등급, H-R도, 별의 진화) — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(등급 · H-R도 · 진화) → ② Step(등급 · 거리 표 / 표면 온도 · 광도 · 반지름 표) → ③ 실전 → ④ 확장(질량별 최후)
import 'dart:math' as math;
import 'kit.dart';

String _sg(int v) => v < 0 ? '−${-v}' : '$v';

/// 별 X 의 등급 표 (a = 0 : m, M 을 주고 거리 / a = 1 : m, 거리를 주고 M)
TableSpec _magTable(int mg, int absM, int k, int a, {bool sol = false}) => TableSpec([
      a == 0 ? const ['별', '겉보기 등급 (m)', '절대 등급 (M)'] : const ['별', '겉보기 등급 (m)', '거리 (pc)'],
      a == 0 ? ['X', _sg(mg), '$absM'] : ['X', _sg(mg), '${[1, 10, 100, 1000][k]}'],
    ], colFlex: const [2, 5, 5], hiRows: sol ? {1: kTeal} : const {}, caption: '별 X 의 관측 자료');

/// m − M 과 거리 기준표
TableSpec _pcRef({int? hi}) => TableSpec([
      const ['m − M', '거리 (pc)'],
      const ['−5', '1'],
      const ['0', '10'],
      const ['5', '100'],
      const ['10', '1000'],
    ], colFlex: const [1, 1], hiRows: hi == null ? const {} : {hi + 1: kTeal}, caption: '거리가 10배 → m − M 은 5 증가');

const _hrXTitle = '표면 온도  (높음 ← → 낮음)';
const _hrVTitle = '광도 지수 (태양 = 0)';

/// 개념용 H-R도 (설명 자료)
GraphSpec _hrConcept() => const GraphSpec(
      tMax: 10,
      vMin: -4,
      vMax: 6,
      tStep: 2,
      vStep: 2,
      grid: true,
      tTicks: [],
      vTicks: [-4, -2, 0, 2, 4, 6],
      tTitle: _hrXTitle,
      vTitle: _hrVTitle,
      shapes: [
        GLine([(0.5, 5.1), (9.5, -2.1)], kBlue, w: 3.4),
        GDots([(5, 0)], kOrange, r: 7),
        GDots([(7.4, 3.0), (8.2, 2.4), (6.8, 2.0)], kRed, r: 6),
        GDots([(5.8, 5.0), (8.6, 5.3)], kPurple, r: 6),
        GDots([(1.5, -2.6), (2.5, -3.2)], kGrey, r: 6),
      ],
      labels: [
        GLabel(2.2, 4.1, '주계열성', color: dBlue, boxed: true, size: 13),
        GLabel(5, -0.9, '태양', color: dOrange, boxed: true, size: 13),
        GLabel(7.4, 3.9, '거성', color: kRed, boxed: true, size: 13),
        GLabel(7.2, 5.6, '초거성', color: dPurple, boxed: true, size: 13),
        GLabel(2.0, -1.4, '백색 왜성', color: kGrey, boxed: true, size: 13),
      ],
      caption: 'H-R도 : 가로 = 표면 온도, 세로 = 광도',
    );

/// 표: 태양 대비 별 X (표면 온도 · 광도 · 반지름), ask 0 = 반지름 / 1 = 광도
const _tTex = ['0.5', '1', '2'];
const _tVal = [0.5, 1.0, 2.0];

TableSpec _starTable(int tt, int r, int l, int ask, {bool sol = false}) => TableSpec([
      const ['별', '표면 온도', '광도', '반지름'],
      const ['태양', '1', '1', '1'],
      ['X', _tTex[tt], !sol && ask == 1 ? '?' : '$l', !sol && ask == 0 ? '?' : '$r'],
    ], colFlex: const [3, 4, 4, 4], hiRows: sol ? {2: kTeal} : const {}, caption: '태양을 1 로 했을 때의 값');

/// 해설용 H-R도 : 태양과 별 X
GraphSpec _hrPoint(int tt, int l) {
  final x = 5 - 2.5 * (math.log(_tVal[tt]) / math.ln2);
  final v = math.log(l) / math.ln10;
  return GraphSpec(
    tMax: 10,
    vMin: -1,
    vMax: 5,
    tStep: 2.5,
    vStep: 1,
    grid: true,
    tTicks: const [],
    vTicks: const [0, 1, 2, 3, 4],
    tTitle: _hrXTitle,
    vTitle: _hrVTitle,
    shapes: [GDots([(5, 0)], kOrange, r: 7), GDots([(x, v)], kTeal, r: 7)],
    labels: [
      GLabel(5, 0, '태양', color: dOrange, size: 15, anchor: Alignment.bottomCenter, nudge: const Offset(0, -10)),
      GLabel(x, v, 'X', color: dTeal, size: 17, anchor: Alignment.bottomCenter, nudge: const Offset(0, -10)),
    ],
    caption: 'H-R도 위의 태양과 별 X',
  );
}

/// 실전용 H-R도 : 파랑 A · 주황 B · 보라 C · 초록 D
GraphSpec _hrMock({bool sol = false}) => GraphSpec(
      tMax: 10,
      vMin: -4,
      vMax: 6,
      tStep: 2,
      vStep: 2,
      grid: sol,
      tTicks: const [],
      vTicks: const [-4, -2, 0, 2, 4, 6],
      tTitle: _hrXTitle,
      vTitle: _hrVTitle,
      shapes: [
        GDots(const [(1.5, 4.3)], kBlue, r: 7),
        GDots(const [(6.5, 0.3)], kOrange, r: 7),
        GDots(const [(7.5, 3.0)], kPurple, r: 7),
        GDots(const [(2.0, -2.5)], kGreen, r: 7),
        if (sol) const GLine([(0.5, 5.1), (9.5, -2.1)], kGrey, w: 1.6, dashed: true),
      ],
      labels: sol
          ? const [
              GLabel(1.5, 4.3, 'A', color: dBlue, size: 17, anchor: Alignment.bottomCenter, nudge: Offset(0, -10)),
              GLabel(6.5, 0.3, 'B', color: dOrange, size: 17, anchor: Alignment.bottomCenter, nudge: Offset(0, -10)),
              GLabel(7.5, 3.0, 'C', color: dPurple, size: 17, anchor: Alignment.bottomCenter, nudge: Offset(0, -10)),
              GLabel(2.0, -2.5, 'D', color: dGreen, size: 17, anchor: Alignment.bottomCenter, nudge: Offset(0, -10)),
              GLabel(8.0, -0.6, '점선 = 주계열', color: kGrey, boxed: true, size: 13),
            ]
          : const [],
      caption: '파랑 A · 주황 B · 보라 C · 초록 D',
    );

final starsUnit = UnitSpec(
  area: SciArea.earth,
  badge: '지구1-05',
  title: '별의 물리량과 진화 · H-R도',
  conceptTitle: '개념 · 별의 밝기와 색으로 읽는 일생',
  conceptHint: '겉보기 · 절대 등급과 거리, H-R도의 네 영역, 질량에 따른 별의 진화를 차례로 정리해요.',
  deepLabel: '지구과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.lightbulb_rounded, '같은 전구\n가까이 → 밝게'), (Icons.visibility_rounded, '멀리 → 어둡게\n(겉보기 등급)'), (Icons.star_rounded, '10 pc 에 놓고 비교\n(절대 등급)')], caption: '거리가 밝기를 바꿔요')],
      explain: '밤하늘에서 밝게 보이는 별이 실제로도 밝은 별일까요? 같은 전구라도 가까이 있으면 밝고 멀리 있으면 어두워 보이듯, 눈에 보이는 밝기인 **겉보기 등급**은 거리의 영향을 받아요. 그래서 모든 별을 **10 pc(약 32.6광년)** 거리에 똑같이 놓았다고 가정하고 비교한 밝기를 **절대 등급**이라 하고, 이것이 별의 진짜 밝기예요. 등급은 숫자가 **작을수록 밝은** 별이에요.',
      explainShort: '겉보기 등급은 거리의 영향을 받고, **절대 등급**은 10 pc 에서 비교한 진짜 밝기예요.',
      say: '실제 밝기가 같은 두 별 중 지구에서 더 어둡게 보이는 별은 어느 쪽일까요?',
      sayShort: '실제 밝기가 같을 때 더 어둡게 보이는 별은?',
      reply: '더 멀리 있는 별이요',
      then: '맞아요! 거리가 멀수록 어둡게 보이죠. 이제 별의 색과 밝기를 한 장에 모은 **H-R도**를 볼게요.',
    ),
    learnScreen(
      more: true,
      [_hrConcept()],
      intro: '**H-R도**는 가로축에 표면 온도, 세로축에 광도를 놓은 그림이에요.',
      points: ['가로축 : 왼쪽일수록 표면 온도 높음 (파란 별)', '세로축 : 위쪽일수록 광도가 큼', '주계열성 : 왼쪽 위 → 오른쪽 아래, 별의 대부분 (태양)', '거성 · 초거성 : 오른쪽 위 → 온도 낮고 광도 큼, 반지름 큼', '백색 왜성 : 왼쪽 아래 → 온도 높고 광도 작음, 반지름 작음'],
      tone: kTeal,
      size: 19,
    ),
    learnScreen(
      const [
        FlowSpec([FlowNode('원시별', sub: '수축 · 중심 온도 상승', icon: Icons.blur_on_rounded), FlowNode('주계열성', sub: '수소 핵융합 · 일생의 대부분', icon: Icons.wb_sunny_rounded), FlowNode('적색 거성', sub: '팽창 · 표면 온도 낮아짐', icon: Icons.circle_rounded), FlowNode('백색 왜성', sub: '핵융합 끝 · 식어 감', icon: Icons.star_rounded)], edges: ['핵융합 시작', '수소 소진', '외곽 방출'], hi: {1}, title: '태양 정도 질량의 별'),
        TableSpec([['질량 (태양 = 1)', '주계열 이후', '최후'], ['1 정도', '적색 거성', '백색 왜성'], ['8 이상', '초거성', '초신성 폭발']], colFlex: [4, 4, 4], caption: '질량에 따른 진화 경로'),
      ],
      intro: '별은 **질량**에 따라 다른 길을 가요.',
      points: ['원시별이 중심 온도 1000만 K 이상이 되면 수소 핵융합 시작', '주계열 : 수소 핵융합으로 안정하게 빛남 (수명의 90 %)', '질량이 클수록 광도가 크고 주계열 수명이 짧음', '태양 정도 → 적색 거성 → 행성상 성운 → 백색 왜성', '질량이 매우 큰 별 → 초거성 → 초신성 → 중성자별 · 블랙홀'],
      tone: kTeal,
      size: 19,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.local_fire_department_rounded, '질량 큼\n연료를 빨리 태움'), (Icons.hourglass_bottom_rounded, '주계열 수명\n짧음')], caption: '질량과 수명')],
      ask: '주계열성 중 질량이 큰 별과 작은 별 가운데, 수소 연료를 먼저 다 쓰는 것은 어느 쪽일까요?',
      reply: '질량이 큰 별이요. 연료를 훨씬 빨리 태우니까요',
      confirm: '정답! 질량이 큰 별은 중심 온도가 높아 핵융합이 **매우 빠르게** 일어나요. 연료는 많아도 광도가 훨씬 커서 주계열 수명이 **짧아요**. 그래서 질량이 클수록 빨리 진화해요.',
      summary: '등급 · H-R도 · 주계열 · 질량과 진화',
    ),
  ],
  steps: [
    StepSpec(title: '겉보기 · 절대 등급과 거리', kind: '등급 표', icon: Icons.star_rounded, hint: '거리가 10배 멀어질 때마다 m − M 이 5 씩 커져요.', dialogue: [
      dataExplain(
        [_magTable(7, 2, 2, 0, sol: true), _pcRef(hi: 2)],
        explain: '별의 밝기는 두 가지 숫자로 말해요. 지구에서 보이는 밝기가 **겉보기 등급(m)**이고, 10 pc 거리에 놓았다고 가정한 밝기가 **절대 등급(M)**이에요. 등급은 **작을수록 밝고**, 5 등급 차이는 정확히 100배 밝기 차이예요. 별이 10 pc 보다 멀면 실제보다 어둡게 보여 m 이 M 보다 커지므로, **m − M 이 클수록 먼 별**이에요. 자료 2의 기준표에서 m − M = 0 이면 10 pc, 5 이면 100 pc, 10 이면 1000 pc 예요. 거리가 10배 멀어질 때마다 m − M 이 5씩 늘어난다고 기억하면 돼요.',
        explainShort: 'm − M 이 클수록 먼 별이에요. m − M = 0 → 10 pc, 5 → 100 pc, 10 → 1000 pc.',
        key: ['m − M = 0 → 10 pc', '거리 10배 → m − M 5 증가'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_magTable(7, 2, 2, 0, sol: true), _pcRef(hi: 2)],
        ask: '어떤 별의 겉보기 등급이 절대 등급보다 **작다**(m < M)면, 이 별은 10 pc 보다 가까울까요, 멀까요?',
        askShort: 'm 이 M 보다 작으면 10 pc 보다 가깝나요, 먼가요?',
        opts: [
          q('10 pc 보다 가깝다', '정답! m − M 이 **음수**이면 지구에서 보이는 밝기가 10 pc 에서의 밝기보다 밝다는 뜻이에요. 같은 별이 더 밝게 보이는 것은 **더 가까이** 있기 때문이에요.', ok: true),
          q('10 pc 보다 멀다', '멀리 있으면 어둡게 보여서 m 이 M 보다 **커져요**. m 이 더 작다는 것은 반대로 가까운 경우예요.', s: '멀면 m 이 M 보다 커져요'),
          q('정확히 10 pc 이다', '정확히 10 pc 이면 m 과 M 이 **같아요**(m − M = 0). 지금은 m 이 M 보다 작으니 10 pc 가 아니에요.', s: '10 pc 면 m = M 이에요'),
          q('이것만으로는 알 수 없다', 'm − M 의 부호만으로도 10 pc 보다 가까운지 먼지는 알 수 있어요. 기준표에서 0 보다 작은 값은 10 pc 보다 가까운 쪽이에요.', s: '부호만으로 알 수 있어요'),
        ],
      ),
    ], rule: rule([R('M', 2, 8), R('k', 0, 3), R('a', 0, 1)], {'M': 2, 'k': 2, 'a': 0}, (p) {
      final aM = p['M']!, k = p['k']!, a = p['a']!;
      final mg = aM + 5 * k - 5;
      final d = [1, 10, 100, 1000][k];
      final diff = 5 * k - 5;
      return pi(
        stem: a == 0
            ? '표는 별 X 의 겉보기 등급(m)과 절대 등급(M)이고, 자료 2는 m − M 과 거리의 관계이다. **별 X 까지의 거리**는?'
            : '표는 별 X 의 겉보기 등급(m)과 지구로부터의 거리이고, 자료 2는 m − M 과 거리의 관계이다. **별 X 의 절대 등급(M)**은?',
        q: [_magTable(mg, aM, k, a), _pcRef()],
        sol: [_magTable(mg, aM, k, a, sol: true), _pcRef(hi: k)],
        correct: a == 0 ? d : aM,
        wrong: a == 0 ? [for (final v in [1, 10, 100, 1000, 10000]) if (v != d) v] : [mg, aM + 5, aM - 5, aM + 10],
        unit: a == 0 ? 'pc' : '',
        bubble: a == 0 ? '먼저 **m − M** 을 구한 뒤 기준표에서 거리를 찾아요.' : '기준표에서 거리에 맞는 **m − M** 을 찾고, M = m − (m − M) 로 구해요.',
        steps: a == 0
            ? ['m − M = ${_sg(mg)} − $aM = ${_sg(diff)}', '기준표에서 m − M = ${_sg(diff)} → $d pc', '정답 = **$d pc**  → 정답']
            : ['기준표 : 거리 $d pc → m − M = ${_sg(diff)}', 'M = m − (m − M) = ${_sg(mg)} − (${_sg(diff)})', 'M = **$aM**  → 정답'],
        trap: a == 0 ? '거리는 m − M 이 클수록 **멀어요**. m − M 이 5 늘 때마다 거리가 10배가 된다는 점을 놓치지 마세요.' : 'M 은 m 에서 m − M 을 **빼서** 구해요. 더하면 값이 틀려요.',
      );
    })),
    StepSpec(title: '표면 온도 · 광도 · 반지름', kind: 'H-R도 자료', icon: Icons.scatter_plot_rounded, hint: '광도 = 반지름의 제곱 × 표면 온도의 네제곱 (태양 = 1).', dialogue: [
      dataExplain(
        [_starTable(0, 16, 16, 0, sol: true), _hrPoint(0, 16)],
        explain: '별은 **전구**와 같아요. 전구는 표면이 뜨거울수록 단위 면적에서 훨씬 많은 빛을 내고, 표면이 넓을수록 전체 밝기도 커져요. 이것을 식으로 쓴 것이 슈테판-볼츠만 법칙으로, 광도는 **반지름의 제곱**에 비례하고 **표면 온도의 네제곱**에 비례해요. 태양을 1 로 놓으면 광도 L = R × R × T × T × T × T 예요. 표에서 표면 온도가 태양의 절반인 별 X 의 광도가 16 이라면, T 를 네 번 곱한 값이 16분의 1 이므로 R × R = 16 × 16 이 되어 반지름은 16 배예요. H-R도에서는 오른쪽 위에 있는 별일수록 반지름이 큰 거성이에요.',
        explainShort: '광도 L = R 의 제곱 × T 의 네제곱 (태양 = 1). 온도가 낮고 광도가 크면 반지름이 아주 커요.',
        key: ['L = R × R × T × T × T × T', '오른쪽 위 = 반지름 큰 거성'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_starTable(0, 16, 16, 0, sol: true), _hrPoint(0, 16)],
        ask: '두 별의 광도가 **같을 때**, 표면 온도가 낮은 별과 높은 별 중 반지름이 더 큰 쪽은 어느 쪽일까요?',
        askShort: '광도가 같다면 반지름이 더 큰 별은?',
        opts: [
          q('표면 온도가 낮은 별', '정답! 광도가 같으면 온도가 낮은 별은 단위 면적에서 내는 빛이 적으니, 전체 빛을 맞추려면 **표면적이 넓어야** 해요. 그래서 반지름이 더 커요.', ok: true),
          q('표면 온도가 높은 별', '온도가 높으면 작은 면적으로도 같은 광도를 낼 수 있어요. 그래서 이 별의 반지름은 오히려 **더 작아요**.', s: '온도가 높으면 더 작아도 돼요'),
          q('두 별의 반지름은 같다', '광도가 같아도 온도가 다르면 반지름이 달라요. 광도에는 온도의 **네제곱**이 곱해지기 때문이에요.', s: '온도가 다르면 반지름도 달라요'),
          q('색깔에 따라 달라진다', '색은 표면 온도로 정해져요. 표면 온도로 비교하는 위 두 경우가 이미 색을 반영한 것이에요.', s: '색은 온도로 정해져요'),
        ],
      ),
    ], rule: rule([R('r4', 1, 5), R('tt', 0, 2), R('k', 0, 1)], {'r4': 4, 'tt': 0, 'k': 0}, (p) {
      final r4 = p['r4']!, tt = p['tt']!, k = p['k']!;
      final r = 4 * r4;
      final l = [r4 * r4, 16 * r4 * r4, 256 * r4 * r4][tt];
      final sq = [r4, r, 4 * r][tt]; // L 의 양의 제곱근
      final t2 = [r'\frac{1}{4}', '1', '4'][tt];
      final t4t = [r'\frac{1}{16}', '1', '16'][tt];
      return pi(
        stem: k == 0
            ? '표는 태양과 별 X 의 표면 온도 · 광도를 태양 기준으로 나타낸 것이다. 별 X 의 **반지름은 태양의 몇 배**인가?'
            : '표는 태양과 별 X 의 표면 온도 · 반지름을 태양 기준으로 나타낸 것이다. 별 X 의 **광도는 태양의 몇 배**인가?',
        q: [_starTable(tt, r, l, k)],
        sol: [_starTable(tt, r, l, k, sol: true), _hrPoint(tt, l)],
        correct: k == 0 ? r : l,
        wrong: k == 0 ? [sq, l, 2 * r, r + 4] : [r, sq, r * r],
        fill: k == 0 ? 4 : 1,
        unit: '배',
        bubble: k == 0 ? '${m(r'L=R^{2}T^{4}')} 을 R 에 대해 정리하면 **R = (L 의 제곱근) ÷ (T 의 제곱)** 이에요.' : '표의 반지름과 표면 온도를 ${m(r'L=R^{2}T^{4}')} 에 넣어요.',
        steps: k == 0
            ? ['${m(r'L=R^{2}T^{4}')} 에서 ${m(r'R=\frac{\sqrt{L}}{T^{2}}')}', '${m('\\sqrt{$l}=$sq')} ,  ${m('T^{2}=$t2')}', 'R = $sq ÷ ${m(t2)} = **$r**  → 정답']
            : [m(r'L=R^{2}T^{4}'), '${m('R^{2}=${r * r}')} ,  ${m('T^{4}=$t4t')}', 'L = ${r * r} × ${m(t4t)} = **$l**  → 정답'],
        trap: k == 0 ? '표면 온도가 태양과 다르면 반지름은 **광도의 제곱근과 같지 않아요**. 온도의 제곱으로 꼭 나눠 주어야 해요.' : '표면 온도의 영향은 **네제곱**이에요. 제곱만 하면 광도가 틀려요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '질량에 따른 별의 최후',
  deepHint: '별의 질량이 클수록 더 무거운 원소까지 만들고, 더 극적으로 생을 마쳐요.',
  deep: [
    deepScreen(
      const [TableSpec([['질량 (태양 = 1)', '핵융합 한계', '최후'], ['약 8 보다 작음', '탄소 · 산소', '백색 왜성'], ['약 8 ~ 25', '철까지', '중성자별'], ['약 25 보다 큼', '철까지', '블랙홀']], colFlex: [4, 4, 4], caption: '별의 질량과 최후')],
      say: '질량이 큰 별은 중심 온도가 높아 헬륨 → 탄소 → 산소 → … → **철**까지 차례로 핵융합해요. 철은 핵융합으로 에너지를 얻을 수 없어 중심부가 갑자기 무너지며 **초신성 폭발**이 일어나요. 철보다 무거운 원소는 이 폭발에서 만들어지고, 우리 몸을 이루는 원소의 대부분도 이런 별에서 왔어요.',
      formula: [ln('질량 ↑ → 핵융합 단계 ↑ → 초신성', size: 26, bold: true, center: true, color: dTeal)],
      check: [ln('확인  태양 질량의 별은 철까지 가지 못하고 백색 왜성이 돼요', size: 19)],
      tone: kTeal,
      subject: '지구과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: 'H-R도 · 별의 종류',
    stem: '그림은 H-R도에 별 A ~ D 를 나타낸 것이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [_hrMock()],
    sol: [_hrMock(sol: true)],
    boxes: [
      bx('A 는 B 보다 표면 온도가 높다.', true, 'H-R도에서 **왼쪽**일수록 표면 온도가 높아요. A 가 B 보다 왼쪽에 있어요.'),
      bx('C 는 B 보다 반지름이 크다.', true, 'C 는 B 보다 표면 온도는 낮은데 광도는 훨씬 커요. 단위 면적당 빛은 적은데 총 빛이 많으니 **반지름이 커야** 해요.'),
      bx('D 는 A 보다 반지름이 크다.', false, 'D 는 백색 왜성이에요. 온도는 높지만 광도가 매우 작아 반지름이 **아주 작아요**.'),
    ],
    bubble: '가로축은 **왼쪽이 고온**이에요. 광도가 크고 온도가 낮은 별은 반지름이 커요.',
    trap: '오른쪽 위 별(거성)은 광도가 커도 온도는 **낮아요**. 광도와 온도를 따로 읽어야 해요.',
  ),
  multi(
    title: '표 + 막대 · 질량과 주계열 수명',
    stem: '표는 주계열성 A, B 의 질량이고, 막대그래프는 질량에 따른 주계열 수명이다. **A 의 수명은 B 의 수명보다 몇 억 년 더 긴가**?',
    q: [
      const TableSpec([['별', '질량 (태양 = 1)'], ['A', '2'], ['B', '5']], colFlex: [1, 1]),
      const BarSpec([BarItem('1배', 100, color: kTeal), BarItem('2배', 25, color: kTeal), BarItem('5배', 4, color: kTeal), BarItem('10배', 1, color: kTeal)], yMax: 100, yStep: 20, yTitle: '수명 (억 년)', caption: '가로 = 질량 (태양 = 1)'),
    ],
    sol: [
      const TableSpec([['별', '질량 (태양 = 1)'], ['A', '2'], ['B', '5']], colFlex: [1, 1], hiRows: {1: kTeal, 2: kOrange}),
      const BarSpec([BarItem('1배', 100, color: kTeal), BarItem('2배', 25, color: kTeal), BarItem('5배', 4, color: kTeal), BarItem('10배', 1, color: kTeal)], yMax: 100, yStep: 20, yTitle: '수명 (억 년)', hi: {1, 2}, caption: 'A = 2배, B = 5배'),
    ],
    choices: const ['4 억 년', '21 억 년', '25 억 년', '75 억 년', '96 억 년'],
    answer: 1,
    bubble: '표에서 질량을 읽고, 같은 질량의 **막대 높이**(수명)를 찾아 비교해요.',
    steps: ['표에서 A 는 2배, B 는 5배', '막대에서 A 는 25 억 년, B 는 4 억 년', 'A − B = 25 − 4 = **21 억 년**  → 정답'],
    trap: '25 억 년은 A 의 수명 자체예요. 문제는 **두 별의 수명 차**를 묻고 있어요.',
  ),
];
