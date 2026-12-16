// 단원 원고: 역학과 에너지 · 포물선 운동과 등속 원운동 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(수평 투사 궤적 그래프 · 구심력 측정 표) → [실험실: 포물선 발사대] → ③ 실전 → ④ 확장(연직 원운동)
import 'dart:math' as math;
import '../units/kit.dart';

const _drop = {5: 1, 20: 2, 45: 3}; // 낙하 높이 (m) → 시간 (s), g = 10

/// 수평 투사 궤적: 높이 h 에서 v0 로 던짐
GraphSpec _throw(int h, int v0, {bool sol = false}) {
  final t = _drop[h]!, r = v0 * t;
  return GraphSpec(
    tMax: r + v0 * 0.6,
    vMax: h + 6.0,
    tTicks: [for (var k = 1; k <= t; k++) (v0 * k).toDouble()],
    vTicks: [for (final y in const [5, 20, 45]) if (y <= h) y.toDouble()],
    tTitle: 'x (m)',
    vTitle: '높이 (m)',
    grid: sol,
    shapes: [
      GLine([for (var i = 0; i <= 40; i++) (v0 * t * i / 40, h - 5 * math.pow(t * i / 40, 2).toDouble())], kBlue, w: 3.6),
      GDots([(0, h.toDouble()), (r.toDouble(), 0)], kBlue),
      if (sol) GDots([for (var k = 1; k < t; k++) ((v0 * k).toDouble(), (h - 5 * k * k).toDouble())], kOrange, r: 5),
      if (sol) GLine([(0, 0), (r.toDouble(), 0)], kOrange, w: 3, dashed: true),
    ],
    labels: sol
        ? [
            GLabel(r / 2, h * 0.55 + 1, '낙하 시간 $t s', color: dBlue, size: 15, boxed: true),
            GLabel(r / 2, 1.6, '수평 거리 $r m', color: dOrange, size: 15),
          ]
        : const [],
    caption: '수평으로 던진 공의 궤적 (공기 저항 무시)',
  );
}

TableSpec _circle(int mass, int r, int v, {int? f}) => TableSpec([
      const ['질량 (kg)', '반지름 (m)', '속력 (m/s)', '구심력 (N)'],
      ['$mass', '$r', '$v', f == null ? '?' : '$f'],
    ], colFlex: const [1, 1, 1, 1], hiRows: f == null ? const {} : const {1: kBlue}, caption: '수평면에서 줄에 매달려 등속 원운동');

GraphSpec _twoArcs({bool sol = false}) => GraphSpec(
      tMax: 40,
      vMax: 18,
      tStep: 10,
      vStep: 5,
      tTicks: const [10, 20, 30],
      vTicks: const [5, 10, 15],
      tTitle: 'x (m)',
      vTitle: '높이 (m)',
      grid: sol,
      shapes: [
        GLine([for (var i = 0; i <= 40; i++) (10 * math.sqrt(3) * 2 * i / 40, 10 * 2 * i / 40 - 5 * math.pow(2 * i / 40, 2).toDouble())], kBlue, w: 3.4),
        GLine([for (var i = 0; i <= 40; i++) (10 * 2 * math.sqrt(3) * i / 40, 10 * math.sqrt(3) * 2 * math.sqrt(3) * i / 40 - 5 * math.pow(2 * math.sqrt(3) * i / 40, 2).toDouble())], kOrange, w: 3.4),
        if (sol) GLine([(0, 5), (17.3, 5)], kBlue, w: 2.4, dashed: true),
        if (sol) GLine([(0, 15), (17.3, 15)], kOrange, w: 2.4, dashed: true),
      ],
      labels: sol
          ? [
              GLabel(17.3, 5, '최고점 5 m', color: dBlue, size: 14, anchor: Alignment.topCenter, nudge: const Offset(0, 6)),
              GLabel(17.3, 15, '최고점 15 m', color: dOrange, size: 14, anchor: Alignment.bottomCenter, nudge: const Offset(0, -6)),
              GLabel(34.6, 0, '같은 지점', color: dGreen, size: 14, anchor: Alignment.bottomCenter, nudge: const Offset(0, -6)),
            ]
          : const [],
      caption: 'A : 파란 선 · B : 주황 선',
    );

final projectileCircularUnit = UnitSpec(
  area: SciArea.mechanics,
  badge: '역학-02',
  title: '포물선 운동과 등속 원운동',
  conceptTitle: '개념 · 포물선 운동 · 등속 원운동',
  conceptHint: '운동을 수평 · 연직으로 나눠 보는 눈과, 원운동을 만드는 구심력을 익혀요.',
  deepLabel: '역학과 에너지 확장',
  lab: const LabSpec(kind: LabKind.projectileLauncher, title: '포물선 발사대 궤적 맞추기', hint: '발사 각도와 처음 속력을 바꿔 과녁에 정확히 명중시켜요.', icon: Icons.rocket_launch_rounded),
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.sports_basketball_rounded, '농구 슛\n포물선 궤적'), (Icons.water_drop_rounded, '분수 물줄기\n수평 + 낙하'), (Icons.attractions_rounded, '회전 놀이기구\n원운동')], caption: '휘어지는 운동 두 가지')],
      explain: '책상 끝에서 공 하나는 수평으로 굴려 떨어뜨리고, 다른 하나는 그냥 떨어뜨리면 두 공은 **동시에** 바닥에 닿아요. 수평 방향의 속도는 연직 방향 낙하에 아무 영향을 주지 않기 때문이에요. 그래서 포물선 운동은 **수평 = 등속 운동**, **연직 = 자유 낙하**로 나눠서 풀어요.',
      explainShort: '수평 속도는 낙하에 영향 없음 → **수평 = 등속**, **연직 = 자유 낙하**로 나눠 풀어요.',
      say: '높이 **20 m** 에서 공을 수평으로 10 m/s 로 던졌어요. 바닥에 닿을 때까지 몇 초 걸릴까요? (${m('g = 10')} ${m(r'\text{m/s}^{2}')})',
      sayShort: '20 m 높이에서 수평으로 던지면 몇 초 뒤 닿을까요?',
      reply: '연직은 자유 낙하라 20 = 5 × t × t 에서 2초예요',
      then: '맞아요! 그동안 수평으로는 10 × 2 = 20 m 날아가요. 이제 비스듬히 던진 운동과 원운동까지 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      [_throw(20, 10, sol: true)],
      intro: '포물선 운동은 **두 방향으로 나눠** 봐요.',
      points: ['수평: 힘이 없어 **등속** ${m('x = v_{0}t')}', '연직: 중력만 → **등가속도** ${m(r'y = \frac{1}{2}gt^{2}')}', '떨어지는 시간은 **높이로만** 정해져요', '비스듬히 던지면 ${m(r'v_{x} = v\,\text{cos}\,\theta')}, ${m(r'v_{y} = v\,\text{sin}\,\theta')}'],
      tone: kBlue,
    ),
    learnScreen(
      const [TableSpec([
        ['물리량', '식', '뜻'],
        ['속력', r'$v = 2\pi r \div T$', '원둘레 ÷ 주기'],
        ['구심 가속도', r'$a = v^{2} \div r$', '중심 방향'],
        ['구심력', r'$F = mv^{2} \div r$', '중심 향하는 알짜힘'],
      ], colFlex: [4, 5, 5], caption: '등속 원운동')],
      intro: '등속 원운동은 속력은 일정해도 **방향이 계속 바뀌는** 가속도 운동이에요.',
      points: ['가속도와 알짜힘은 언제나 **원의 중심**을 향해요', '구심력은 새로운 힘이 아니라 장력 · 마찰력 · 중력이 맡아요', '속력이 2배면 구심력은 **4배**', '반지름이 2배면(속력 같을 때) 구심력은 **절반**'],
      tone: kBlue,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.sports_handball_rounded, '줄에 매단 공\n질량 1 kg'), (Icons.autorenew_rounded, '반지름 2 m\n속력 4 m/s')], caption: '수평면 위 등속 원운동')],
      ask: '질량 1 kg 인 공이 반지름 **2 m** 원을 **4 m/s** 로 돌아요. 줄이 당기는 구심력은 몇 N 일까요?',
      reply: '1 × 16 ÷ 2 = 8 N 이에요',
      confirm: '정답! ${m(r'F = \frac{mv^{2}}{r}')} 에서 속력은 **제곱**으로 들어가요. 줄의 장력이 바로 이 구심력 역할을 해요.',
      summary: r'수평 등속 · 연직 낙하 · $F = mv^{2} \div r$',
    ),
  ],
  steps: [
    StepSpec(title: '수평으로 던진 공의 궤적', kind: '궤적 그래프', icon: Icons.timeline_rounded, hint: '높이로 낙하 시간을 먼저 구하고, 수평 거리를 시간으로 나눠 처음 속력을 구해요.', dialogue: [
      dataExplain(
        [_throw(20, 10, sol: true)],
        explain: '절벽 위에서 돌을 수평으로 던진다고 생각해 보세요. 세게 던질수록 멀리 가지만 **바닥에 닿는 시간은 똑같아요**. 낙하 시간은 높이만으로 정해져서 ${m(r'h = \frac{1}{2}gt^{2}')} 에 20 m 를 넣으면 20 = 5 × t × t, 즉 **2초**예요. 그래프에서 공은 2초 동안 수평으로 **20 m** 를 갔으니 처음 속력은 20 ÷ 2 = **10 m/s** 예요. 주황 점은 1초마다 공의 위치인데, 수평 간격은 똑같고 아래로 떨어진 거리는 점점 커져요.',
        explainShort: '20 m 높이 → 낙하 **2초**. 수평 20 m ÷ 2초 = **10 m/s**. 낙하 시간은 높이로만 정해져요.',
        key: ['낙하 시간: 높이로만 결정', r'처음 속력 = 수평 거리 ÷ 낙하 시간'],
      ),
      dataCheck(
        [_throw(20, 10, sol: true)],
        ask: '같은 높이 20 m 에서 처음 속력을 **2배(20 m/s)** 로 던지면 바닥에 닿기까지 걸리는 시간은 몇 초일까요?',
        askShort: '속력만 2배로 하면 낙하 시간은?',
        opts: [
          q('1 s', '빨리 던져도 아래로 떨어지는 운동은 그대로예요. 시간이 줄지 않아요.', s: '시간은 줄지 않아요'),
          q('2 s', '정답! 낙하 시간은 **높이로만** 정해져서 그대로 2초예요. 대신 수평 거리가 2배인 40 m 가 돼요.', ok: true),
          q('4 s', '4초는 수평 **거리**가 2배 된 것을 시간으로 착각한 거예요. 연직 운동은 수평 속력과 무관해요.', s: '거리와 시간을 헷갈렸어요'),
        ],
      ),
    ], rule: rule([R('h', 5, 45, 5), R('v0', 2, 20, 2)], {'h': 45, 'v0': 6}, valid: (p) => _drop.containsKey(p['h']), (p) {
      final h = p['h']!, v0 = p['v0']!, t = _drop[h]!, r = v0 * t;
      return pi(
        stem: '그래프는 높이 $h m 에서 수평으로 던진 공이 바닥에 닿을 때까지의 궤적이다. **공의 처음 속력**은? (단, ${m('g = 10')} ${m(r'\text{m/s}^{2}')}, 공기 저항은 무시한다.)',
        q: [_throw(h, v0)],
        sol: [_throw(h, v0, sol: true)],
        correct: v0,
        wrong: [r, if (r % h == 0) r ~/ h, v0 * t * t, v0 * 2, v0 + t],
        fill: 2,
        unit: 'm/s',
        bubble: '**높이 → 낙하 시간**을 먼저 구하고, 수평 거리를 그 시간으로 나눠요.',
        steps: ['$h = 5 × t × t → 낙하 시간 t = $t s', '수평 거리(그래프) = $r m', '처음 속력 = $r ÷ $t = **$v0 m/s**  → 정답'],
        trap: t == 1 ? '1초라서 수평 거리와 속력이 같아 보여요. 높이가 바뀌면 시간이 달라지니 꼭 낙하 시간부터 구해요.' : '$r m/s 는 수평 **거리**를 그대로 쓴 값이에요. 낙하 시간 $t초로 나눠야 해요.',
      );
    })),
    StepSpec(title: '등속 원운동의 구심력', kind: '측정 표', icon: Icons.autorenew_rounded, hint: '질량 · 반지름 · 속력을 표에서 읽어 구심력 ${m(r'F = \frac{mv^{2}}{r}')} 를 구해요.', dialogue: [
      dataExplain(
        [_circle(2, 2, 4, f: 16)],
        explain: '줄에 공을 매달아 빙빙 돌리면 손이 공을 **중심 쪽으로** 계속 당기는 게 느껴져요. 공은 직진하려 하지만 줄이 중심으로 당겨 방향을 바꾸는 거예요. 이 중심 방향 알짜힘이 **구심력** ${m(r'F = \frac{mv^{2}}{r}')} 이에요. 표의 공은 질량 2 kg, 반지름 2 m, 속력 4 m/s 이니 2 × 4 × 4 ÷ 2 = **16 N** 이에요. 속력이 **제곱**으로 들어가서 조금만 빨라져도 줄이 훨씬 세게 당겨야 해요.',
        explainShort: '구심력 ${m(r'F = \frac{mv^{2}}{r}')} = 2 × 4 × 4 ÷ 2 = **16 N**. 속력은 **제곱**으로 영향을 줘요.',
        key: [r'$F = mv^{2} \div r$', '속력 2배 → 구심력 4배'],
      ),
      dataCheck(
        [_circle(2, 2, 4, f: 16)],
        ask: '같은 공(2 kg)을 같은 반지름 2 m 로, 속력만 **2배(8 m/s)** 로 돌리면 구심력은 몇 N 일까요?',
        askShort: '속력만 8 m/s 로 2배 하면 구심력은?',
        opts: [
          q('8 N', '8 N 은 오히려 절반이에요. 빨라지면 줄이 더 세게 당겨야 해요.', s: '빨라지면 커져요'),
          q('16 N', '16 N 은 처음과 같은 값이에요. 속력이 바뀌었으니 구심력도 바뀌어요.', s: '속력이 바뀌었어요'),
          q('32 N', '32 N 은 구심력이 속력에 **정비례**한다고 본 값이에요. 속력은 제곱으로 들어가요.', s: '속력은 제곱'),
          q('64 N', '정답! 2 × 8 × 8 ÷ 2 = 64 N 이에요. 속력이 2배면 구심력은 ${m('2^{2}')} = **4배**가 돼요.', ok: true),
        ],
      ),
    ], rule: rule([R('m', 1, 4), R('r', 1, 4), R('v', 2, 6, 2)], {'m': 3, 'r': 2, 'v': 6}, valid: (p) => p['r'] != 3, (p) {
      final mm = p['m']!, r = p['r']!, v = p['v']!, f = mm * v * v ~/ r;
      return pi(
        stem: '표는 수평면에서 줄에 매달려 등속 원운동하는 물체의 질량, 반지름, 속력이다. **줄이 물체를 당기는 힘(구심력)의 크기**는?',
        q: [_circle(mm, r, v)],
        sol: [_circle(mm, r, v, f: f)],
        correct: f,
        wrong: [mm * v * v, if (mm * v % r == 0) mm * v ~/ r, mm * v * v * r, f * 2],
        fill: f >= 8 ? 4 : 1,
        unit: 'N',
        bubble: '${m(r'F = \frac{mv^{2}}{r}')} 에 표의 값을 넣어요. 속력은 **제곱**!',
        steps: ['${m('mv^{2}')} = $mm × $v × $v = ${mm * v * v}', '반지름으로 나누기: ${mm * v * v} ÷ $r', '구심력 = **$f N**  → 정답'],
        trap: r == 1 ? '반지름이 1 m 라 나누기를 빼먹어도 같아 보여요. 속력을 제곱하지 않으면 ${mm * v} N 이 되니 주의해요.' : '${mm * v * v} N 은 반지름 $r m 로 **나누지 않은** 값이에요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '연직 원운동 · 롤러코스터 꼭대기',
  deepHint: '꼭대기에서 떨어지지 않으려면 중력만으로도 구심력이 될 만큼 빨라야 해요.',
  deep: [
    deepScreen(
      const [IconSceneSpec([(Icons.attractions_rounded, '롤러코스터 고리\n반지름 10 m'), (Icons.arrow_downward_rounded, '꼭대기\n중력 = 구심력')], caption: '연직 원운동의 꼭대기')],
      say: '롤러코스터가 고리 꼭대기를 지날 때 레일이 미는 힘이 0 이 되는 **최소 속력**에서는 중력 ${m('mg')} 하나가 구심력 역할을 해요.',
      formula: [ln('꼭대기에서 떨어지지 않을 최소 속력', size: 19, color: kGrey, bold: true), ln(r'$mg = \frac{mv^{2}}{r}$ → $v = \sqrt{gr}$', size: 28, bold: true, center: true, color: dPurple)],
      check: [ln('확인  반지름 10 m 고리 (g = 10)', size: 19), ln(r'$v = \sqrt{10 \times 10}$ = 10 m/s', size: 20)],
      subject: '역학과 에너지',
    ),
  ],
);

// ───────── 실전(모의고사 참고 심화) ─────────
final _mock = [
  combo(
    title: '그래프 + 표 · 같은 속력, 다른 각도',
    stem: '그래프는 수평면에서 같은 속력 20 m/s 로 비스듬히 던진 공 A, B 의 궤적이고, 표는 던진 각도이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은? (단, ${m('g = 10')} ${m(r'\text{m/s}^{2}')}, 공기 저항은 무시한다.)',
    q: [
      _twoArcs(),
      const TableSpec([['공', '던진 각도', '처음 속력 (m/s)'], ['A', '30°', '20'], ['B', '60°', '20']], colFlex: [1, 1, 1]),
    ],
    sol: [
      _twoArcs(sol: true),
      const TableSpec([['공', '처음 연직 속도 (m/s)', '공중에 머문 시간'], ['A', '10', '2 s'], ['B', r'$10\sqrt{3}$', r'$2\sqrt{3}$ s']], colFlex: [1, 2, 2], hiRows: {1: kBlue, 2: kOrange}),
    ],
    boxes: [
      bx('A 와 B 의 수평 도달 거리는 같다.', true, '두 각도의 합이 90° 라 도달 거리가 같아요. 둘 다 ${m(r'20\sqrt{3}')} m 예요.'),
      bx('최고점의 높이는 B 가 A 의 3배이다.', true, '최고점 높이 = ${m(r'v_{y}^{2} \div 2g')} : A 는 100 ÷ 20 = 5 m, B 는 300 ÷ 20 = 15 m → **3배**예요.'),
      bx('공중에 머문 시간은 A 가 B 보다 길다.', false, '시간 = ${m(r'2v_{y} \div g')} : A 는 2 s, B 는 ${m(r'2\sqrt{3}')} s 로 **B 가 더 길어요**.'),
    ],
    bubble: '처음 속도를 **수평 · 연직 성분**으로 나눈 뒤, 높이와 시간은 연직 성분으로만 따져요.',
    trap: '도달 거리가 같다고 시간도 같은 건 아니에요. 높이 올라간 B 가 더 **오래** 날고, 수평 속도가 작아 같은 거리에 도착해요.',
  ),
  multi(
    title: '그래프 + 표 · 구심력과 속력의 관계',
    stem: '그래프는 반지름 2 m 로 등속 원운동하는 물체 P 의 속력에 따른 구심력의 크기이고, 표는 P 와 질량이 같은 물체 Q 의 운동이다. **Q 에 작용하는 구심력의 크기**는?',
    q: [
      GraphSpec(tMax: 5, vMax: 18, tStep: 1, vStep: 4, tTicks: const [1, 2, 3, 4], vTicks: const [4, 8, 12, 16], tTitle: 'v (m/s)', vTitle: 'F (N)', shapes: [
        GLine([for (var i = 0; i <= 40; i++) (4 * i / 40, 16 * math.pow(i / 40, 2).toDouble())], kBlue, w: 3.6),
        const GDots([(2, 4), (4, 16)], kBlue),
      ], caption: '물체 P (반지름 2 m)'),
      const TableSpec([['물체', '반지름 (m)', '속력 (m/s)'], ['Q', '1', '3']], colFlex: [1, 1, 1]),
    ],
    sol: [
      GraphSpec(tMax: 5, vMax: 18, tStep: 1, vStep: 4, grid: true, tTicks: const [1, 2, 3, 4], vTicks: const [4, 8, 12, 16], tTitle: 'v (m/s)', vTitle: 'F (N)', shapes: [
        GLine([for (var i = 0; i <= 40; i++) (4 * i / 40, 16 * math.pow(i / 40, 2).toDouble())], kBlue, w: 3.6),
        const GDots([(2, 4), (4, 16)], kBlue),
        const GLine([(2, 0), (2, 4), (0, 4)], kOrange, w: 2.4, dashed: true),
      ], labels: [GLabel(2.2, 6.5, '${m('m')} = 4 × 2 ÷ 4 = 2 kg', color: dBlue, size: 14, boxed: true, anchor: Alignment.centerLeft)], caption: '물체 P (반지름 2 m)'),
      const TableSpec([['물체', '반지름 (m)', '속력 (m/s)'], ['Q', '1', '3']], colFlex: [1, 1, 1], hiRows: {1: kOrange}),
    ],
    choices: const ['9 N', '12 N', '18 N', '24 N', '36 N'],
    answer: 2,
    bubble: '그래프의 한 점으로 **질량**부터 구하고, Q 의 반지름 · 속력을 넣어요.',
    steps: ['그래프: v = 2 m/s 일 때 F = 4 N', '${m(r'm = \frac{Fr}{v^{2}}')} = 4 × 2 ÷ 4 = 2 kg', 'Q: 2 × 3 × 3 ÷ 1 = **18 N**  → 정답'],
    trap: '그래프에서 3 m/s 의 값(9 N)을 그대로 읽으면 안 돼요. Q 는 반지름이 **절반**이라 구심력이 2배예요.',
  ),
];
