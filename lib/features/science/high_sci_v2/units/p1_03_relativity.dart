// 단원 원고: 물리학Ⅰ · 특수 상대성 이론과 질량-에너지 등가성 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(γ 그래프 + 관측 표 · 핵반응 질량 결손 표) → ③ 실전 → ④ 확장(태양의 핵융합)
import 'dart:math' as math;
import 'kit.dart';

double _g(double v) => 1 / math.sqrt(1 - v * v);

/// 로런츠 인자 γ - 속력(c 단위) 그래프
GraphSpec _gamma({bool sol = false, double? hiV}) => GraphSpec(
      tMax: 1.0,
      vMax: 3,
      tStep: 0.2,
      vStep: 0.5,
      grid: sol,
      tTicks: const [0.2, 0.4, 0.6, 0.8],
      vTicks: const [1, 1.5, 2, 2.5],
      vTitle: 'γ',
      tTitle: 'v (c)',
      shapes: [
        GLine([for (var i = 0; i <= 46; i++) (i * 0.02, _g(i * 0.02))], kBlue, w: 3.4),
        GDots(const [(0.6, 1.25), (0.8, 5 / 3)], kBlue, r: 6),
        if (sol && hiV != null) GLine([(hiV, 0), (hiV, _g(hiV)), (0, _g(hiV))], kRed, w: 1.8, dashed: true),
      ],
      labels: sol ? [GLabel(0.28, 2.3, r'$\gamma = \frac{1}{\sqrt{1 - v^{2}/c^{2}}}$', color: dBlue, boxed: true, size: 15), if (hiV != null) GLabel(hiV, _g(hiV), hiV == 0.6 ? 'γ = 1.25 (5/4)' : 'γ = 5/3', color: kRed, boxed: true, size: 14, anchor: Alignment.centerRight, nudge: const Offset(-10, -14))] : const [],
      caption: '우주선 속력에 따른 γ',
    );

/// 관측 표: 시간(time=true) 또는 길이
TableSpec _obs(bool time, int v10, int own, int moving, {bool sol = false}) => TableSpec([
      const ['측정자', '우주선 안 A', '지구 B'],
      ['우주선 속력', '0', '0.$v10${m('c')}'],
      time ? ['빛 시계 왕복 (ns)', '$own', sol ? '$moving' : '?'] : ['우주선 길이 (m)', '$own', sol ? '$moving' : '?'],
    ], colFlex: const [5, 4, 4], hiRows: sol ? const {2: kBlue} : const {}, caption: time ? 'A 와 함께 움직이는 시계 = 고유 시간' : 'A 가 잰 길이 = 고유 길이');

/// 핵반응 질량 표 (상대 질량 단위 M)
TableSpec _nuc(int ra, int dA, int rb, int dB, {bool sol = false}) => TableSpec([
      const ['반응', '반응 전 질량 합', '반응 후 질량 합', '질량 결손'],
      ['(가)', '$ra', '${ra - dA}', sol ? '$dA' : ''],
      ['(나)', '$rb', '${rb - dB}', sol ? '$dB' : ''],
    ], colFlex: const [3, 4, 4, 3], hiRows: sol ? const {1: kOrange, 2: kOrange} : const {}, caption: '질량 단위 M (같은 단위)');

BarSpec _ebar(int ea, {int? eb}) => BarSpec([BarItem('(가)', ea.toDouble(), color: kOrange), if (eb != null) BarItem('(나)', eb.toDouble(), color: kBlue)], yMax: ((eb ?? ea) > ea ? (eb ?? ea) : ea) + 4.0, yStep: 4, yTitle: '방출 에너지 (MeV)', hi: eb == null ? const {} : const {1});

final relativityUnit = UnitSpec(
  area: SciArea.physics,
  badge: '물리1-03',
  title: '특수 상대성 이론 · 질량-에너지 등가성',
  conceptTitle: '개념 · 빛의 속력은 누구에게나 같아요',
  conceptHint: '두 가정에서 시간 팽창 · 길이 수축 · 동시성의 상대성이 나오고, 질량은 에너지로 바뀔 수 있어요.',
  deepLabel: '물리Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.train_rounded, '달리는 기차 안\n빛을 위아래로 쏘기'), (Icons.person_rounded, '기차 밖 관찰자\n빛이 비스듬히 가요'), (Icons.timer_rounded, '빛의 속력은 같은데\n경로가 길어요')], caption: '빛 시계로 본 시간 팽창')],
      explain: '기차 안에서 빛을 천장 거울로 쏘아 올렸다 받는 **빛 시계**를 생각해 보세요. 기차 안 사람에게 빛은 곧게 위아래로만 움직여요. 그런데 밖에서 보면 기차가 앞으로 가니 빛은 **비스듬히 더 긴 길**을 가요. 빛의 속력은 누구에게나 같으므로, 길이 길면 **시간이 더 걸린** 것으로 보여요.',
      explainShort: '밖에서 보면 빛이 **더 긴 길**을 가요. 빛 속력은 같으니 → 움직이는 시계는 **느리게** 가요.',
      say: '그럼 밖에서 볼 때, 달리는 기차 안의 시계는 빠르게 갈까요, 느리게 갈까요?',
      reply: '같은 한 번 왕복에 시간이 더 걸리니 느리게 가요',
      then: '맞아요! 이것이 **시간 팽창**이에요. 특수 상대성 이론의 두 가정부터 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      [_gamma(sol: true)],
      intro: '두 가정이 모든 결과를 만들어요.',
      points: ['**상대성 원리** : 모든 관성계에서 물리 법칙은 같아요', '**광속 불변** : 빛의 속력은 관찰자와 광원 속력에 관계없이 ${m('c')}', '시간 팽창 : ${m(r't = \gamma t_{0}')} (움직이는 시계가 느림)', '길이 수축 : ${m(r'L = \frac{L_{0}}{\gamma}')} (운동 방향으로만)'],
      tone: kBlue,
    ),
    learnScreen(
      const [TableSpec([
        ['개념', '기준', '관계'],
        ['고유 시간', '함께 있는 시계', '가장 짧아요'],
        ['고유 길이', '함께 있는 사람이 잼', '가장 길어요'],
        ['동시성', '관성계마다 달라요', '같은 곳은 같아요'],
        ['질량-에너지', r'$E = mc^{2}$', '질량 결손 → 에너지'],
      ], colFlex: [4, 5, 5], caption: '고유량과 질량-에너지 등가성')],
      intro: '**누가 재느냐**를 먼저 정해야 헷갈리지 않아요.',
      points: ['물체와 함께 움직이는 사람이 잰 시간 · 길이 = **고유량**', '한 관성계에서 동시인 두 사건이 다른 관성계에선 동시가 아닐 수 있어요', '핵반응 후 질량이 줄어든 만큼(질량 결손) 에너지가 나와요', '${m(r'E = \Delta m c^{2}')} — 에너지는 질량 결손에 **비례**해요'],
      tone: kBlue,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.cloud_rounded, '대기 상층\n뮤온 생성'), (Icons.south_rounded, '빠르게 낙하\n0.99c'), (Icons.public_rounded, '지표면 도달!\n수명보다 멀리')], caption: '뮤온의 수명 수수께끼')],
      ask: '수명이 아주 짧은 뮤온이 지표까지 오는 이유를 **지표 관찰자**는 어떻게 설명할까요?',
      reply: '뮤온의 시간이 느리게 가서(시간 팽창) 더 오래 살아요',
      confirm: '정답! 지표에서는 **시간 팽창**, 뮤온 입장에서는 대기 두께가 짧아지는 **길이 수축**으로 설명해요. 관점만 다를 뿐 결과는 같아요.',
      summary: r'시간 팽창 · 길이 수축 · $E = \Delta mc^{2}$',
    ),
  ],
  steps: [
    StepSpec(title: 'γ 그래프로 시간 팽창 · 길이 수축', kind: 'γ 그래프 + 관측 표', icon: Icons.rocket_launch_rounded, hint: 'γ 그래프에서 속력별 γ 를 읽고, 고유 시간 × γ, 고유 길이 ÷ γ 로 계산해요.', dialogue: [
      dataExplain(
        [_gamma(sol: true, hiV: 0.6), _obs(true, 6, 40, 50, sol: true)],
        explain: '그래프의 γ 는 "움직이는 쪽의 시간과 길이가 몇 배로 달라 보이나" 를 알려 주는 배율이에요. 속력이 느리면 γ 는 거의 1 이라 일상에서는 차이를 못 느끼고, 빛의 속력에 가까워질수록 **가파르게 커져요**. 0.6${m('c')} 에서는 γ = 1.25(= 5/4), 0.8${m('c')} 에서는 5/3 이에요. 우주선 안 A 의 빛 시계가 40 ns 걸렸다면 이것은 시계와 함께 있는 **고유 시간**이고, 지구 B 는 γ 배인 40 × 5/4 = **50 ns** 로 늘어난 시간을 재요. 반대로 길이는 A 가 잰 **고유 길이**를 γ 로 **나눠** 짧아져요.',
        explainShort: 'γ = 늘어나는 배율. 0.6c → 5/4, 0.8c → 5/3. 고유 시간 40 ns × 5/4 = **50 ns**, 길이는 고유 길이 **÷ γ**.',
        key: [r'$t = \gamma t_{0}$  (고유 시간이 가장 짧음)', r'$L = L_{0} \div \gamma$  (고유 길이가 가장 김)'],
      ),
      dataCheck(
        [_gamma(sol: true, hiV: 0.8), _obs(false, 8, 30, 18, sol: true)],
        ask: '우주선이 0.8${m('c')} 로 날고, A 가 잰 우주선 길이가 30 m 예요. **지구 B** 가 잰 길이는 몇 m 일까요?',
        askShort: '0.8c, A 가 잰 길이 30 m → B 가 잰 길이는?',
        opts: [
          q('18 m', '정답! 0.8${m('c')} 에서 γ = 5/3 이니 30 ÷ 5/3 = 18 m 예요. A 는 우주선과 함께 있으니 30 m 가 **고유 길이**(가장 긴 값)이고, 움직이는 우주선을 보는 B 에겐 짧아져요.', ok: true),
          q('24 m', '24 m 는 0.6${m('c')} 의 γ = 5/4 로 나눈 값이에요. 이번 속력은 0.8${m('c')} 라 그래프에서 γ 를 다시 읽어야 해요.', s: '0.8c 의 γ = 5/3'),
          q('30 m', '30 m 는 A 가 잰 고유 길이 그대로예요. B 에게 우주선은 **움직이므로** 운동 방향 길이가 줄어들어요.', s: '움직이면 길이가 **줄어요**'),
          q('50 m', '50 m 는 γ 를 **곱한** 값이에요. 시간은 늘어나지만 길이는 **줄어들어요** — 방향을 바꿔 생각해요.', s: '길이는 ÷ γ 예요'),
        ],
      ),
    ], rule: rule([R('time', 0, 1), R('v', 6, 8, 2), R('k', 1, 6)], {'time': 1, 'v': 6, 'k': 8 ~/ 4}, (p) {
      final time = p['time'] == 1, v = p['v']!, k = p['k']!;
      // γ = 5/4 (0.6c) · 5/3 (0.8c). 시간: 고유 (4k 또는 3k) → 5k, 길이: 고유 5k → 4k 또는 3k
      final small = v == 6 ? 4 * k : 3 * k, big = 5 * k;
      final own = time ? small : big, ans = time ? big : small;
      final gTxt = v == 6 ? '5/4' : '5/3';
      return pi(
        stem: time
            ? '그래프는 속력에 따른 γ 이고, 표는 우주선 안 A 와 지구 B 가 같은 빛 시계의 한 번 왕복 시간을 측정한 것이다. 우주선이 0.$v${m('c')} 로 운동할 때 **B 가 측정한 왕복 시간**은?'
            : '그래프는 속력에 따른 γ 이고, 표는 우주선 안 A 와 지구 B 가 우주선의 길이를 측정한 것이다. 우주선이 0.$v${m('c')} 로 운동 방향과 나란하게 날 때 **B 가 측정한 우주선 길이**는?',
        q: [_gamma(), _obs(time, v, own, ans)],
        sol: [_gamma(sol: true, hiV: v / 10), _obs(time, v, own, ans, sol: true)],
        correct: ans,
        wrong: [own, if (!time) ans * 2, if (time) small * 2, ans + k, ans - k],
        fill: k,
        unit: time ? 'ns' : 'm',
        bubble: time ? '함께 움직이는 A 의 시간이 **고유 시간**. B 에게는 γ 배로 **늘어나요**.' : 'A 가 잰 길이가 **고유 길이**. B 에게는 γ 로 나눈 만큼 **줄어요**.',
        steps: ['그래프에서 0.$v${m('c')} 의 γ = $gTxt', time ? '고유 시간 $own ns × $gTxt' : '고유 길이 $own m ÷ $gTxt', '${time ? 'B 의 측정 시간' : 'B 의 측정 길이'} = **$ans ${time ? 'ns' : 'm'}**  → 정답'],
        trap: time ? '시간은 **늘어나요**. $own ns 를 γ 로 나누면 거꾸로 줄어든 값이 돼요.' : '길이는 **줄어요**. γ 를 곱하면 고유 길이보다 긴 값이 나와 모순이에요.',
      );
    })),
    StepSpec(title: '핵반응의 질량 결손과 에너지', kind: '핵반응 질량 표 + 막대', icon: Icons.bolt_rounded, hint: '반응 전 − 반응 후 질량 = 질량 결손, 방출 에너지는 질량 결손에 비례해요.', dialogue: [
      dataExplain(
        [_nuc(30, 2, 40, 5, sol: true), _ebar(8, eb: 20)],
        explain: '핵반응을 저울에 올려 보면 이상한 일이 생겨요. 반응 **후** 입자들의 질량 합이 반응 **전** 보다 조금 가벼워져요. 사라진 질량을 **질량 결손** ${m(r'\Delta m')} 이라 하고, 이것이 ${m(r'E = \Delta m c^{2}')} 만큼의 에너지로 바뀌어 나와요. ${m('c^{2}')} 은 모든 반응에 똑같은 상수라서, 방출 에너지는 **질량 결손에 정비례**해요. 표에서 (가)의 결손은 30 − 28 = 2, (나)는 40 − 35 = 5 이니 (나)는 (가)의 5/2 배인 8 × 5/2 = **20 MeV** 예요. 반응 전 질량이 크다고 에너지가 큰 게 아니라 **줄어든 양**이 중요해요.',
        explainShort: '반응 전 − 후 = **질량 결손**. E ∝ Δm. (가) 2 → 8 MeV 이면 (나) 5 → 8 × 5/2 = **20 MeV**.',
        key: [r'$E = \Delta m c^{2}$', '에너지 비 = 질량 결손 비'],
        tone: kOrange,
        keyColor: dOrange,
      ),
      dataCheck(
        [_nuc(30, 2, 40, 5, sol: true), _ebar(8, eb: 20)],
        ask: '질량 결손이 (가)의 **3배**인 반응 (다)가 있다면, (다)에서 방출되는 에너지는 몇 MeV 일까요?',
        askShort: '질량 결손이 (가)의 3배인 반응의 에너지는?',
        opts: [
          q('8 MeV', '8 MeV 는 (가) 자신의 에너지예요. 질량 결손이 커지면 에너지도 그만큼 커져요.', s: '(가)의 값 그대로예요'),
          q('20 MeV', '20 MeV 는 질량 결손이 5 인 (나)의 값이에요. (다)의 결손은 2 × 3 = 6 이에요.', s: '(나)의 값이에요'),
          q('24 MeV', '정답! ${m(r'E = \Delta m c^{2}')} 에서 ${m('c^{2}')} 이 상수라 에너지는 질량 결손에 **정비례**해요. 결손 3배 → 8 × 3 = 24 MeV 예요.', ok: true),
          q('72 MeV', '72 는 3 을 두 번 곱한(9배) 값이에요. ${m('c^{2}')} 의 제곱은 빛의 속력에 붙은 것이지, 질량 결손에 붙은 게 아니에요.', s: '제곱은 c 에만 붙어요'),
        ],
      ),
    ], rule: rule([R('da', 1, 2), R('db', 1, 6), R('e', 2, 5)], {'da': 2, 'db': 5, 'e': 4}, valid: (p) => p['da'] != p['db'], (p) {
      final da = p['da']!, db = p['db']!, e = p['e']!, ea = e * da, eb = e * db;
      final ra = 20 + 5 * da, rb = 30 + 4 * db;
      return pi(
        stem: '표는 핵반응 (가), (나)의 반응 전후 질량 합이고, 그래프는 (가)에서 방출된 에너지이다. **(나)에서 방출되는 에너지**는? (단, 질량 단위는 같다.)',
        q: [_nuc(ra, da, rb, db), _ebar(ea)],
        sol: [_nuc(ra, da, rb, db, sol: true), _ebar(ea, eb: eb)],
        correct: eb,
        wrong: [ea, e, ea + db, eb + ea, eb * da],
        fill: e,
        unit: 'MeV',
        bubble: '두 반응의 **질량 결손**을 먼저 구하고, 에너지 비 = 질량 결손 비 를 써요.',
        steps: ['(가) 결손 = $ra − ${ra - da} = $da → $ea MeV', '(나) 결손 = $rb − ${rb - db} = $db', '(나) 에너지 = $ea × $db ÷ $da = **$eb MeV**  → 정답'],
        trap: '반응 전 질량($rb)이 크다고 에너지가 큰 게 아니에요. **줄어든 질량**만 에너지로 바뀌어요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '태양 에너지와 핵융합',
  deepHint: '수소 원자핵 4개가 헬륨 1개가 될 때 줄어든 질량이 태양 빛이 돼요.',
  deep: [
    deepScreen(
      const [FlowSpec([FlowNode('수소 원자핵 4개', sub: '질량 합 4.032', icon: Icons.blur_on_rounded), FlowNode('헬륨 원자핵 1개', sub: '질량 4.003', icon: Icons.circle_rounded), FlowNode('에너지 방출', sub: '결손 0.029', icon: Icons.wb_sunny_rounded)], edges: ['핵융합', r'$E = \Delta m c^{2}$'], notes: ['질량의 약 0.7 % 가 에너지로'], caption: '태양 중심부의 수소 핵융합 (질량 단위 u)')],
      say: '태양은 중심부에서 수소 원자핵 4개를 헬륨 원자핵 1개로 합치는 **핵융합**을 해요. 이때 질량이 약 0.7 % 줄고, 이 질량 결손이 빛과 열로 우주에 퍼져요.',
      formula: [ln('핵융합 · 핵분열 공통', size: 19, color: kGrey, bold: true), ln(r'$E = \Delta m c^{2}$', size: 32, bold: true, center: true, color: dPurple)],
      check: [ln('확인  결손 0.029 u, 반응 전 4.032 u', size: 19), ln('비율 ≈ 0.029 ÷ 4.032 ≈ 0.7 %', size: 20)],
      subject: '물리Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '관측 표 · 시간 팽창과 길이 수축',
    stem: '우주선 A 가 지구의 관찰자 B 에 대해 0.8${m('c')} 의 속력으로 등속 직선 운동한다. 표는 A 와 B 가 측정한 값이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은? (단, ${m('c')} 는 빛의 속력이다.)',
    q: const [
      TableSpec([['측정 대상', 'A 의 측정', 'B 의 측정'], ['우주선 길이', '60 m', '(가)'], ['A 의 시계 1회 주기', '3 s', '5 s'], ['빛의 속력', r'$c$', '(나)']], colFlex: [5, 4, 4]),
    ],
    sol: const [
      TableSpec([['측정 대상', 'A 의 측정', 'B 의 측정'], ['우주선 길이', '60 m', '36 m'], ['A 의 시계 1회 주기', '3 s', '5 s'], ['빛의 속력', r'$c$', r'$c$']], colFlex: [5, 4, 4], hiRows: {1: kBlue, 3: kGreen}),
    ],
    boxes: [
      bx('B 가 측정할 때 A 의 시계는 B 의 시계보다 느리게 간다.', true, '고유 시간 3 s 가 B 에게 5 s 로 늘어나요 — **시간 팽창**이에요.'),
      bx('(가)는 60 m 보다 길다.', false, '60 m 가 **고유 길이**(가장 김)예요. (가) = 60 ÷ 5/3 = 36 m 로 짧아요.'),
      bx('(나)는 ${m('c')} 이다.', true, '**광속 불변** — 빛의 속력은 모든 관성계에서 ${m('c')} 예요.'),
    ],
    bubble: '먼저 **누가 고유량을 재는지** 정해요. 우주선 길이와 A 의 시계는 A 에게 고유량이에요.',
    trap: '시간이 늘어난다고 길이도 늘어나는 건 아니에요. 움직이는 쪽의 길이는 **짧아져요**.',
  ),
  multi(
    title: 'γ 그래프 + 표 · 길이 수축',
    stem: '그래프는 속력에 따른 γ 이고, 표는 지구에 대해 0.6${m('c')} 로 운동하는 우주선 안에서 측정한 우주선의 길이이다. **지구의 관찰자가 측정한 우주선의 길이**는?',
    q: [
      _gamma(),
      const TableSpec([['측정자', '우주선 안 승무원'], ['우주선 속력', r'0.6$c$'], ['우주선 길이', '50 m']], colFlex: [1, 1]),
    ],
    sol: [
      _gamma(sol: true, hiV: 0.6),
      const TableSpec([['측정자', '우주선 안 승무원'], ['우주선 속력', r'0.6$c$'], ['우주선 길이', '50 m']], colFlex: [1, 1], hiRows: {2: kBlue}),
    ],
    choices: const ['30 m', '40 m', '50 m', '60 m', '62.5 m'],
    answer: 1,
    bubble: '그래프에서 0.6${m('c')} 의 **γ = 5/4** 를 읽고, 고유 길이를 γ 로 나눠요.',
    steps: ['0.6${m('c')} → γ = 1.25 = 5/4', '50 m 는 승무원이 잰 고유 길이', '지구 관찰자 = 50 ÷ 5/4 = **40 m**  → 정답'],
    trap: '62.5 m 는 γ 를 **곱한** 값이에요. 움직이는 물체의 길이는 짧아져요.',
  ),
];
