// 단원 원고: 역학과 에너지 · 힘의 합성과 평형 · 돌림힘(토크) — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(시소 토크 평형 표 · 빗면 위 힘의 분해) → [실험실: 토크 시소] → ③ 실전 → ④ 확장(비스듬한 힘의 돌림힘)
import '../units/kit.dart';

const _fill = Color(0x333557D6);
const _gCap = r'판의 질량 무시 · $g = 10$ $\text{m/s}^{2}$';

/// 시소 표: A(왼쪽) 질량·거리, B(오른쪽) 질량, 거리는 ? 또는 답
TableSpec _seesaw(int m1, int d1, int m2, {int? d2}) => TableSpec([
      const ['물체', '질량 (kg)', '받침점까지 거리 (m)'],
      ['A (왼쪽)', '$m1', '$d1'],
      ['B (오른쪽)', '$m2', d2 == null ? '?' : '$d2'],
    ], colFlex: const [4, 3, 5], hiRows: d2 == null ? const {} : const {1: kBlue, 2: kOrange}, caption: _gCap);

/// 빗면 그래프: 밑변 b, 높이 h (빗변 5 m) — 3 : 4 : 5 직각삼각형
GraphSpec _slope(int b, int h, {bool sol = false, int? mg}) => GraphSpec(
      tMax: b + 1.0,
      vMax: h + 1.0,
      tTicks: [for (var i = 1; i <= b; i++) i.toDouble()],
      vTicks: [for (var i = 1; i <= h; i++) i.toDouble()],
      tTitle: '수평 거리 (m)',
      vTitle: '높이 (m)',
      grid: sol,
      shapes: [
        if (sol) GPoly([(0, 0), (b.toDouble(), 0), (b.toDouble(), h.toDouble())], _fill),
        GLine([(0, 0), (b.toDouble(), 0), (b.toDouble(), h.toDouble()), (0, 0)], kBlue, w: 3.4),
        if (sol) GLine([(b.toDouble(), 0), (b.toDouble(), h.toDouble())], kOrange, w: 3, dashed: true),
      ],
      labels: sol
          ? [
              GLabel(b / 2, h / 2 + 0.6, '빗변 5 m', color: dBlue, size: 15, boxed: true),
              GLabel(b - 0.2, h / 2, '높이 $h', color: dOrange, size: 15, anchor: Alignment.centerRight),
              if (mg != null) GLabel(b * 0.62, 0.45, '빗면 방향 ${mg * h ~/ 5} N', color: dGreen, size: 15, boxed: true),
            ]
          : const [],
      caption: '빗면의 모양 (마찰 없음)',
    );

TableSpec _block(int mass, {int? ans, String ask = '?'}) => TableSpec([
      const ['물체 질량 (kg)', '무게 (N)', '구하는 힘 (N)'],
      ['$mass', ans == null ? '?' : '${mass * 10}', ans == null ? ask : '$ans'],
    ], colFlex: const [1, 1, 1], hiRows: ans == null ? const {} : const {1: kGreen}, caption: r'$g = 10$ $\text{m/s}^{2}$ · 줄은 빗면과 나란히 당김');

final torqueEquilibriumUnit = UnitSpec(
  area: SciArea.mechanics,
  badge: '역학-01',
  title: '힘의 합성과 평형 · 돌림힘(토크)',
  conceptTitle: '개념 · 힘의 합성·분해 · 평형 · 돌림힘',
  conceptHint: '힘을 벡터로 더하고 나누는 법, 물체가 이동도 회전도 하지 않는 평형 조건을 익혀요.',
  deepLabel: '역학과 에너지 확장',
  lab: const LabSpec(kind: LabKind.torqueSeesaw, title: '돌림힘(토크) 시소 평형 실험실', hint: '추의 질량과 거리를 바꿔 시계·반시계 방향 토크를 정확히 맞춰 봐요.', icon: Icons.balance_rounded),
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.door_front_door_rounded, '문 손잡이\n경첩에서 먼 곳'), (Icons.build_rounded, '긴 렌치\n볼트가 쉽게 풀려요'), (Icons.balance_rounded, '시소\n가벼운 쪽은 멀리')], caption: '돌리는 효과 = 거리 × 힘')],
      explain: '문 손잡이는 언제나 경첩에서 **가장 먼 곳**에 달려 있어요. 같은 힘으로 밀어도 회전축에서 멀수록 문이 훨씬 쉽게 돌아가기 때문이에요. 물체를 돌리는 효과를 **돌림힘(토크)** 이라 하고, ${m(r'\tau = rF')} (회전축까지 거리 × 힘)로 나타내요.',
      explainShort: '회전축에서 멀수록 잘 돌아가요. 돌림힘(토크) ${m(r'\tau = rF')} = **거리 × 힘**.',
      say: '경첩에서 1 m 떨어진 손잡이를 10 N 으로 밀면 토크는 10 N·m 예요. 경첩 쪽 ${m(r'\frac{1}{2}')} m 지점을 밀어 **같은 토크**를 만들려면 몇 N 이 필요할까요?',
      sayShort: '1 m × 10 N 과 같은 토크를 ${m(r'\frac{1}{2}')} m 에서 만들려면?',
      reply: '거리가 절반이니 힘은 2배, 20 N 이에요',
      then: '맞아요! 거리가 줄면 그만큼 힘이 커져야 해요. 이제 힘을 더하고 나누는 법과 **평형 조건**을 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      [
        GraphSpec(
          tMax: 5,
          vMax: 4,
          tTicks: const [1, 2, 3, 4],
          vTicks: const [1, 2, 3],
          tTitle: '가로 성분 (N)',
          vTitle: '세로 성분 (N)',
          grid: true,
          shapes: const [
            GLine([(0, 0), (4, 3)], kBlue, w: 3.8),
            GLine([(0, 0), (4, 0)], kOrange, w: 3, dashed: true),
            GLine([(4, 0), (4, 3)], kGreen, w: 3, dashed: true),
            GDots([(4, 3)], kBlue),
          ],
          labels: [
            GLabel(1.45, 1.9, '${m('F')} = 5 N', color: dBlue, size: 16, boxed: true),
            GLabel(2, 0.35, '${m('F_{x}')} = 4 N', color: dOrange, size: 15),
            GLabel(4.15, 1.5, '${m('F_{y}')} = 3 N', color: dGreen, size: 15, anchor: Alignment.centerLeft),
          ],
          caption: '힘의 분해 (3 : 4 : 5)',
        ),
      ],
      intro: '힘은 크기와 방향을 가진 **벡터**예요.',
      points: ['두 힘의 **합력** = 두 화살표로 만든 평행사변형의 대각선', '한 힘을 서로 수직인 두 힘으로 **분해**할 수 있어요', '5 N 의 힘 → 가로 4 N + 세로 3 N (3 : 4 : 5)', '빗면에서는 무게를 **빗면 방향**과 **수직 방향**으로 나눠요'],
      tone: kBlue,
    ),
    learnScreen(
      const [TableSpec([
        ['조건', '식', '뜻'],
        ['힘의 평형', r'$\Sigma F = 0$', '이동하지 않음'],
        ['돌림힘 평형', r'$\Sigma \tau = 0$', '회전하지 않음'],
        ['돌림힘', r'$\tau = rF$', '거리 × 힘'],
        ['받침점의 힘', r'$N$ = 전체 무게', '위로 떠받침'],
      ], colFlex: [4, 4, 4], caption: '정역학적 평형의 두 조건')],
      intro: '물체가 **가만히 있으려면** 두 조건이 모두 필요해요.',
      points: ['알짜힘이 0 → 물체가 **이동하지 않아요**', '시계·반시계 방향 토크가 같으면 **회전하지 않아요**', '받침점(받침대)은 위에 놓인 무게를 **모두 떠받쳐요**', '판의 무게는 **무게중심** 한 점에 모여 있다고 봐요'],
      tone: kBlue,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.man_rounded, '아빠 60 kg\n받침점에서 1 m'), (Icons.child_care_rounded, '아이 20 kg\n받침점에서 ? m')], caption: '시소 평형 (시소 질량 무시)')],
      ask: '시소에서 60 kg 인 아빠가 받침점에서 **1 m** 에 앉아 있어요. 20 kg 인 아이는 반대편 몇 m 에 앉아야 평형일까요?',
      reply: '60 × 1 = 20 × d 이니 d = 3 m 예요',
      confirm: '정답! 시계·반시계 토크가 같아야 하니 **가벼운 쪽이 더 멀리** 앉아요. 이때 받침점은 두 사람 무게를 합친 800 N 을 떠받쳐요.',
      summary: r'$\Sigma F = 0$ · $\Sigma \tau = 0$ · $\tau = rF$',
    ),
  ],
  steps: [
    StepSpec(title: '시소의 토크 평형 · 거리 구하기', kind: '토크 표', icon: Icons.balance_rounded, hint: '반시계 방향 토크를 먼저 구하고, 같은 토크를 만드는 거리를 찾아요.', dialogue: [
      dataExplain(
        [_seesaw(3, 2, 2, d2: 3)],
        explain: '시소 놀이에서 몸무게가 다른 친구와 균형을 맞출 때 무거운 친구가 **안쪽으로** 당겨 앉던 기억이 있죠? 왼쪽 추 A 는 시소를 반시계 방향으로, 오른쪽 추 B 는 시계 방향으로 돌리려 해요. 각 토크는 **질량 × g × 거리**라서 A 의 토크는 3 × 10 × 2 = **60 N·m** 예요. 평형이 되려면 B 도 60 N·m 를 만들어야 하니 2 × 10 × d = 60 에서 d = **3 m** 예요. 가벼운 B 가 더 멀리 앉아야 하는 이유가 바로 이거예요.',
        explainShort: 'A 토크 = 3 × 10 × 2 = **60 N·m**. B 도 60 N·m → 2 × 10 × d = 60 → d = **3 m**.',
        key: ['반시계 토크 = 시계 토크', r'$m_{1}d_{1} = m_{2}d_{2}$'],
      ),
      dataCheck(
        [_seesaw(3, 2, 2, d2: 3)],
        ask: '같은 시소에서 A(3 kg, 2 m)는 그대로 두고 B 대신 **6 kg** 인 물체를 올리면, 받침점에서 몇 m 에 놓아야 평형일까요?',
        askShort: 'A 그대로, B 를 6 kg 로 바꾸면 거리는?',
        opts: [
          q('1 m', '정답! 6 × 10 × d = 60 N·m 에서 d = 1 m 예요. 질량이 3배가 되면 거리는 **3분의 1**로 줄어요.', ok: true),
          q('2 m', '2 m 는 A 와 같은 거리예요. 질량이 다르면 거리도 달라야 토크가 같아져요.', s: 'A 와 질량이 달라요'),
          q('3 m', '3 m 는 2 kg 일 때의 거리예요. 더 무거운 6 kg 은 **더 가까이** 놓아야 해요.', s: '2 kg 일 때 값이에요'),
          q('6 m', '6 m 에 놓으면 토크가 360 N·m 로 너무 커져 시계 방향으로 기울어요.', s: '토크가 너무 커져요'),
        ],
      ),
    ], rule: rule([R('m1', 2, 6), R('d1', 1, 4), R('m2', 1, 6)], {'m1': 4, 'd1': 3, 'm2': 6}, valid: (p) => p['m1'] != p['m2'] && p['m1']! * p['d1']! % p['m2']! == 0 && p['m1']! * p['d1']! ~/ p['m2']! <= 8 && p['m1']! * p['d1']! ~/ p['m2']! != p['d1'], (p) {
      final m1 = p['m1']!, d1 = p['d1']!, m2 = p['m2']!, tq = m1 * 10 * d1, d2 = m1 * d1 ~/ m2;
      return pi(
        stem: '표는 수평으로 평형을 이룬 시소 위 두 물체의 질량과 받침점까지 거리를 나타낸 것이다. **B 의 받침점까지 거리**는?',
        q: [_seesaw(m1, d1, m2)],
        sol: [_seesaw(m1, d1, m2, d2: d2)],
        correct: d2,
        wrong: [if (m2 * d1 % m1 == 0) m2 * d1 ~/ m1, d1, m1, d2 * 2, d2 + d1],
        unit: 'm',
        bubble: '**반시계 토크 = 시계 토크** 로 놓고 B 의 거리를 구해요.',
        steps: ['A 의 토크 = $m1 × 10 × $d1 = $tq N·m', 'B 의 토크 = $m2 × 10 × d = $tq N·m', 'd = $tq ÷ ${m2 * 10} = **$d2 m**  → 정답'],
        trap: '질량과 거리는 **반비례**해요. 질량 비를 거리에 그대로 곱하면(거꾸로 쓰면) 무거운 쪽이 더 멀리 가는 틀린 답이 나와요.',
      );
    })),
    StepSpec(title: '빗면 위 물체의 힘 분해와 평형', kind: '빗면 그래프 + 표', icon: Icons.change_history_rounded, hint: '무게를 빗면 방향과 빗면에 수직인 방향으로 나눠 줄의 장력·수직항력을 구해요.', dialogue: [
      dataExplain(
        [_slope(4, 3, sol: true, mg: 100), _block(10, ans: 60)],
        explain: '썰매를 언덕 위에 세워 두면 무게 전체가 아니라 **일부만** 썰매를 아래로 끌어내려요. 무게를 **빗면 방향**과 **빗면에 수직인 방향**으로 분해하면, 빗면 방향 성분은 높이 ÷ 빗변, 수직 성분은 밑변 ÷ 빗변 비율이에요. 그래프의 빗면은 밑변 4 m, 높이 3 m, 빗변 5 m 라서 무게 100 N 중 빗면 방향은 100 × 3 ÷ 5 = **60 N**, 수직 방향은 100 × 4 ÷ 5 = **80 N** 이에요. 줄이 60 N 으로 당기면 빗면 방향 알짜힘이 0 이고, 빗면이 80 N 으로 떠받치면 수직 방향도 0 이라 물체는 정지해 있어요.',
        explainShort: '무게 100 N → 빗면 방향 100 × 3 ÷ 5 = **60 N** (장력), 수직 100 × 4 ÷ 5 = **80 N** (수직항력).',
        key: ['빗면 방향 = 무게 × 높이 ÷ 빗변', '수직항력 = 무게 × 밑변 ÷ 빗변'],
      ),
      dataCheck(
        [_slope(4, 3, sol: true, mg: 100), _block(10, ans: 60)],
        ask: '같은 빗면에서 질량 **5 kg** 인 물체를 빗면과 나란한 줄로 잡고 있어요. 줄이 당기는 힘은 몇 N 일까요?',
        askShort: '같은 빗면, 5 kg 물체의 줄 장력은?',
        opts: [
          q('30 N', '정답! 무게 50 N 의 빗면 방향 성분은 50 × 3 ÷ 5 = 30 N 이에요. 줄은 이 성분만큼만 당기면 **평형**이 돼요.', ok: true),
          q('40 N', '40 N 은 빗면에 **수직인** 성분(50 × 4 ÷ 5)이에요. 줄이 당기는 방향은 빗면과 나란해요.', s: '수직 성분이에요'),
          q('50 N', '50 N 은 무게 전체예요. 빗면이 일부를 떠받쳐서 줄은 그보다 작은 힘으로 충분해요.', s: '무게 전체예요'),
          q('60 N', '60 N 은 10 kg 물체일 때 값이에요. 질량이 절반이면 장력도 절반이에요.', s: '10 kg 일 때 값'),
        ],
      ),
    ], rule: rule([R('mass', 1, 10), R('steep', 0, 1), R('ask', 0, 1)], {'mass': 4, 'steep': 0, 'ask': 0}, (p) {
      final mass = p['mass']!, steep = p['steep']! == 1, ask = p['ask']!;
      final b = steep ? 3 : 4, h = steep ? 4 : 3, w = mass * 10, along = w * h ~/ 5, normal = w * b ~/ 5;
      final ans = ask == 0 ? along : normal, other = ask == 0 ? normal : along;
      final what = ask == 0 ? '빗면과 나란한 줄이 물체를 당기는 힘의 크기' : '빗면이 물체를 떠받치는 수직항력의 크기';
      return pi(
        stem: '그래프는 마찰이 없는 빗면의 모양이고, 표는 빗면 위에 정지해 있는 물체의 질량이다. 물체는 빗면과 나란한 줄에 매달려 있다. **$what**는?',
        q: [_slope(b, h), _block(mass, ask: '?')],
        sol: [_slope(b, h, sol: true, mg: w), _block(mass, ans: ans)],
        correct: ans,
        wrong: [other, w, w - ans, ans + other],
        fill: 2,
        unit: 'N',
        bubble: '빗변 5 m 를 그래프에서 확인하고, 무게를 **빗면 방향 · 수직 방향**으로 나눠요.',
        steps: ['무게 = $mass × 10 = $w N', ask == 0 ? '빗면 방향 성분 = $w × $h ÷ 5' : '빗면에 수직인 성분 = $w × $b ÷ 5', '${ask == 0 ? '장력' : '수직항력'} = **$ans N**  → 정답'],
        trap: ask == 0 ? '$other N 은 빗면에 **수직인** 성분이에요. 줄은 빗면과 나란히 당기니 높이 쪽 비율 ${m('\\frac{$h}{5}')} 을 써요.' : '$other N 은 빗면 **방향** 성분이에요. 수직항력은 밑변 쪽 비율 ${m('\\frac{$b}{5}')} 을 써요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '비스듬한 힘의 돌림힘',
  deepHint: '힘이 비스듬하면 회전축에 수직인 성분만 돌림힘을 만들어요.',
  deep: [
    deepScreen(
      const [TableSpec([
        ['힘의 각도', r'$\text{sin}\,\theta$', '돌림힘'],
        ['90°', '1', '20 N·m'],
        ['30°', '0.5', '10 N·m'],
        ['0°', '0', '0'],
      ], colFlex: [1, 1, 1], hiRows: {2: kPurple}, caption: '렌치 길이 1 m · 힘 20 N')],
      say: '렌치를 비스듬히 당기면 같은 힘이라도 잘 안 돌아가요. 렌치에 **수직인 성분** ${m(r'F\,\text{sin}\,\theta')} 만 돌림힘을 만들기 때문이에요.',
      formula: [ln('비스듬한 힘의 돌림힘', size: 19, color: kGrey, bold: true), ln(r'$\tau = rF\,\text{sin}\,\theta$', size: 30, bold: true, center: true, color: dPurple)],
      check: [ln('확인  1 m 렌치를 20 N 으로 30° 방향으로 당기면', size: 19), ln(r'$\tau$ = 1 × 20 × $\frac{1}{2}$ = 10 N·m', size: 20)],
      subject: '역학과 에너지',
    ),
  ],
);

// ───────── 실전(모의고사 참고 심화) ─────────
final _mock = [
  combo(
    title: '표 + 막대 · 받침대 두 개의 수직항력',
    stem: '길이 6 m, 무게 120 N 인 균일한 판이 양 끝의 받침대 P, Q 위에 수평으로 놓여 있고, 무게 60 N 인 물체가 P 에서 1 m 떨어진 곳에 놓여 있다. 표는 위치를, 그래프는 무게를 나타낸 것이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: const [
      TableSpec([['대상', 'P 에서 거리 (m)'], ['받침대 P', '0'], ['물체', '1'], ['판의 무게중심', '3'], ['받침대 Q', '6']], colFlex: [3, 2]),
      BarSpec([BarItem('판', 120, color: kBlue), BarItem('물체', 60, color: kOrange)], yMax: 150, yStep: 30, yTitle: '무게 (N)'),
    ],
    sol: const [
      TableSpec([['대상', 'P 에서 거리 (m)'], ['받침대 P', '0'], ['물체', '1'], ['판의 무게중심', '3'], ['받침대 Q', '6']], colFlex: [3, 2], hiRows: {2: kOrange, 3: kBlue}),
      BarSpec([BarItem('판', 120, color: kBlue), BarItem('물체', 60, color: kOrange)], yMax: 150, yStep: 30, yTitle: '무게 (N)', hi: {0, 1}, caption: 'P 기준 토크: 120 × 3 + 60 × 1 = 420 N·m'),
    ],
    boxes: [
      bx('P 와 Q 가 판을 떠받치는 힘의 합은 180 N 이다.', true, '힘의 평형 ${m(r'\Sigma F = 0')} → 받침대 두 힘의 합 = 120 + 60 = 180 N 이에요.'),
      bx('Q 가 판을 떠받치는 힘의 크기는 70 N 이다.', true, 'P 를 회전축으로 잡으면 ${m('N_{Q}')} × 6 = 120 × 3 + 60 × 1 = 420 → ${m('N_{Q}')} = 70 N 이에요.'),
      bx('물체를 Q 쪽으로 옮기면 P 가 떠받치는 힘이 커진다.', false, '물체가 Q 에 가까워지면 Q 가 더 많이 떠받치고, P 가 받치는 힘(180 − ${m('N_{Q}')})은 **작아져요**.'),
    ],
    bubble: '모르는 힘이 둘이면 **한 받침대를 회전축**으로 잡아 그 힘의 토크를 0 으로 만들어요.',
    trap: '판의 무게도 **무게중심(3 m)** 에서 토크를 만들어요. 물체의 토크만 계산하면 ${m('N_{Q}')} = 10 N 으로 틀려요.',
  ),
  multi(
    title: '막대 + 표 · 판의 무게까지 고려한 시소 평형',
    stem: '길이 8 m, 질량 4 kg 인 균일한 판이 왼쪽 끝에서 3 m 인 지점의 받침점 위에 수평으로 평형을 이루고 있다. 그래프는 판 위 물체 A, B, C 의 질량이고, 표는 받침점에서 각 물체까지의 거리이다. **C 의 받침점까지 거리**는? (단, ${m('g = 10')} ${m(r'\text{m/s}^{2}')})',
    q: const [
      BarSpec([BarItem('A', 3, color: kBlue), BarItem('B', 2, color: kBlue), BarItem('C', 4, color: kOrange), BarItem('판', 4, color: kGrey)], yMax: 5, yStep: 1, yTitle: '질량 (kg)'),
      TableSpec([['대상', '받침점에서 거리'], ['A', '왼쪽 2 m'], ['B', '왼쪽 3 m'], ['판의 무게중심', '오른쪽 1 m'], ['C', '오른쪽 ?']], colFlex: [3, 3]),
    ],
    sol: const [
      BarSpec([BarItem('A', 3, color: kBlue), BarItem('B', 2, color: kBlue), BarItem('C', 4, color: kOrange), BarItem('판', 4, color: kGrey)], yMax: 5, yStep: 1, yTitle: '질량 (kg)', hi: {2, 3}),
      TableSpec([['대상', '받침점에서 거리'], ['A', '왼쪽 2 m'], ['B', '왼쪽 3 m'], ['판의 무게중심', '오른쪽 1 m'], ['C', '오른쪽 2 m']], colFlex: [3, 3], hiRows: {3: kGrey, 4: kOrange}),
    ],
    choices: const ['1 m', '2 m', '3 m', '4 m', '5 m'],
    answer: 1,
    bubble: '판의 무게중심은 판 가운데(왼쪽 끝에서 4 m) — 받침점에서 **오른쪽 1 m** 라 시계 방향 토크를 만들어요.',
    steps: ['반시계: 3 × 10 × 2 + 2 × 10 × 3 = 120 N·m', '시계: 판 4 × 10 × 1 = 40 N·m, C 는 4 × 10 × d', '40 + 40d = 120 → d = **2 m**  → 정답'],
    trap: '판의 무게를 빼먹으면 40d = 120 에서 3 m 가 나와요. 받침점이 판의 **가운데가 아니면** 판의 무게도 토크를 만들어요.',
  ),
];
