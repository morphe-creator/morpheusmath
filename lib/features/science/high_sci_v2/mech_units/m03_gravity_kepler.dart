// 단원 원고: 역학과 에너지 · 행성의 운동과 만유인력 · 케플러 법칙 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(조화 법칙 궤도 표 · 타원 궤도와 면적 속도 일정) → ③ 실전 → ④ 확장(원 궤도 속력)
import 'dart:math' as math;
import '../units/kit.dart';

/// 타원 궤도: 원일점 거리 ra, 근일점 거리 rp (AU). 원일점 x = 1, 태양 x = 1 + ra, 근일점 x = 1 + ra + rp
List<P> _ellipse(int rp, int ra) {
  final a = (rp + ra) / 2, b = math.sqrt(rp * ra), cx = 1 + a;
  return [for (var i = 0; i <= 72; i++) (cx + a * math.cos(2 * math.pi * i / 72), b * math.sin(2 * math.pi * i / 72))];
}

GraphSpec _orbit(int rp, int ra, {bool sol = false}) {
  final sun = 1.0 + ra, peri = 1.0 + ra + rp;
  final yMax = (math.sqrt(rp * ra)).ceilToDouble() + 1;
  return GraphSpec(
    tMax: peri + 1,
    vMax: yMax,
    vMin: -yMax,
    tTicks: [for (var i = 1; i <= peri; i++) i.toDouble()],
    vTicks: [for (var i = -yMax.toInt() + 1; i < yMax; i++) if (i != 0) i.toDouble()],
    tTitle: 'x (AU)',
    vTitle: 'y (AU)',
    grid: sol,
    shapes: [
      GLine(_ellipse(rp, ra), kBlue, w: 3.2),
      GDots([(sun, 0)], kOrange, r: 9),
      GDots([(1, 0), (peri, 0)], kBlue, r: 6),
      if (sol) GDim((1, -0.6), (sun, -0.6), kPurple),
      if (sol) GDim((sun, -0.6), (peri, -0.6), kGreen),
    ],
    labels: sol
        ? [
            GLabel(1, 0, 'Q', color: dBlue, size: 16, anchor: Alignment.centerRight, nudge: const Offset(-8, 0)),
            GLabel(peri, 0, 'P', color: dBlue, size: 16, anchor: Alignment.centerLeft, nudge: const Offset(8, 0)),
            GLabel((1 + sun) / 2, -0.6, '$ra AU', color: dPurple, size: 14, anchor: Alignment.topCenter, nudge: const Offset(0, 4)),
            GLabel((sun + peri) / 2, -0.6, '$rp AU', color: dGreen, size: 14, anchor: Alignment.topCenter, nudge: const Offset(0, 4)),
          ]
        : const [],
    caption: '● 주황 = 태양 (타원의 초점)',
  );
}

TableSpec _speeds(int vp, {int? va}) => TableSpec([
      const ['위치', '속력 (km/s)'],
      ['근일점 P (오른쪽 끝)', '$vp'],
      ['원일점 Q (왼쪽 끝)', va == null ? '?' : '$va'],
    ], colFlex: const [3, 2], hiRows: va == null ? const {} : const {2: kGreen});

TableSpec _kepler(int ta, int aa, int n, {int? tx}) => TableSpec([
      const ['행성', '긴반지름 (AU)', '공전 주기 (년)'],
      ['A', '$aa', '$ta'],
      ['B', '${aa * n * n}', tx == null ? '?' : '$tx'],
    ], colFlex: const [2, 3, 3], hiRows: tx == null ? const {} : const {2: kBlue}, caption: '같은 별을 도는 두 행성');

const _invSq = [(1.0, 36.0), (2.0, 9.0), (3.0, 4.0)];

GraphSpec _forceGraph({bool sol = false}) => GraphSpec(
      tMax: 4,
      vMax: 40,
      tStep: 1,
      vStep: 4,
      tTicks: const [1, 2, 3],
      vTicks: const [4, 9, 36],
      tTitle: 'r (만 km)',
      vTitle: 'F (N)',
      grid: sol,
      shapes: [
        GLine([for (var i = 0; i <= 40; i++) (1 + 2 * i / 40, 36 / math.pow(1 + 2 * i / 40, 2).toDouble())], kBlue, w: 3.6),
        GDots([for (final p in _invSq) p], kBlue),
        if (sol) const GLine([(3, 0), (3, 4), (0, 4)], kOrange, w: 2.4, dashed: true),
      ],
      labels: sol ? [const GLabel(3, 12, '거리 3배 → 힘 9분의 1', color: dOrange, size: 14, boxed: true)] : const [],
      caption: '위성 A 가 행성에서 받는 만유인력',
    );

final gravityKeplerUnit = UnitSpec(
  area: SciArea.mechanics,
  badge: '역학-03',
  title: '행성의 운동과 만유인력 · 케플러 법칙',
  conceptTitle: '개념 · 만유인력 · 케플러 세 법칙',
  conceptHint: '거리 제곱에 반비례하는 만유인력과, 행성 궤도를 설명하는 케플러 법칙을 연결해요.',
  deepLabel: '역학과 에너지 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.public_rounded, '지구 공전\n1년'), (Icons.wb_sunny_rounded, '태양\n타원의 초점'), (Icons.satellite_alt_rounded, '인공위성\n지구 둘레')], caption: '하늘의 운동 = 땅의 운동')],
      explain: '사과가 땅으로 떨어지는 것과 달이 지구 둘레를 도는 것은 **같은 힘** 때문이에요. 뉴턴은 질량을 가진 모든 물체가 서로 끌어당긴다는 **만유인력 법칙**을 찾았어요. 이 힘은 두 질량의 곱에 비례하고 **거리의 제곱에 반비례**해요.',
      explainShort: '모든 물체는 서로 끌어당겨요. 만유인력은 **거리 제곱에 반비례**해요.',
      say: '두 물체 사이 거리가 **2배**가 되면 만유인력은 처음의 몇 배가 될까요?',
      reply: '거리 제곱에 반비례하니 ${m(r'\frac{1}{4}')} 배예요',
      then: '맞아요! 거리 3배면 ${m(r'\frac{1}{9}')} 배예요. 이 힘이 행성 궤도를 어떻게 만드는지 케플러 법칙으로 이어 볼게요.',
    ),
    learnScreen(
      more: true,
      [
        GraphSpec(tMax: 12, vMax: 5, vMin: -5, tTicks: const [1, 3, 9, 11], vTicks: const [-4, 4], tTitle: 'x (AU)', vTitle: 'y (AU)', grid: true, shapes: [
          GLine([for (var i = 0; i <= 72; i++) (6 + 5 * math.cos(2 * math.pi * i / 72), 4 * math.sin(2 * math.pi * i / 72))], kBlue, w: 3.2),
          const GDots([(9, 0)], kOrange, r: 9),
          const GPoly([(9, 0), (11, 0), (10.8, 1.7)], Color(0x5530A46C)),
          const GPoly([(9, 0), (1, 0), (1.2, -1.7)], Color(0x5530A46C)),
        ], labels: const [
          GLabel(9, 0.4, '태양', color: dOrange, size: 15, anchor: Alignment.bottomCenter),
          GLabel(11, 0, '근일점', color: dBlue, size: 14, anchor: Alignment.centerLeft, nudge: Offset(4, 10)),
          GLabel(1, 0, '원일점', color: dBlue, size: 14, anchor: Alignment.centerLeft, nudge: Offset(4, 14)),
        ], caption: '같은 시간 → 같은 넓이 (초록)'),
      ],
      intro: '케플러는 행성 관측 자료에서 **세 가지 규칙**을 찾았어요.',
      points: ['**제1법칙** 타원 궤도: 태양은 타원의 한 **초점**에', '**제2법칙** 면적 속도 일정: 태양에 **가까울수록 빠르게**', '**제3법칙** 조화 법칙: ${m(r'T^{2} \propto a^{3}')} (a = 긴반지름)', '세 법칙은 모두 **만유인력**으로 설명돼요'],
      tone: kBlue,
    ),
    learnScreen(
      const [TableSpec([
        ['개념', '식', '뜻'],
        ['만유인력', r'$F = GMm \div r^{2}$', '거리 제곱에 반비례'],
        ['원 궤도', '만유인력 = 구심력', '궤도 속력 결정'],
        ['조화 법칙', r'$T^{2} \propto a^{3}$', '멀수록 주기 김'],
        ['면적 속도', r'$r_{1}v_{1} = r_{2}v_{2}$', '근일점·원일점에서'],
      ], colFlex: [3, 4, 4], caption: '만유인력과 행성 운동')],
      intro: '만유인력이 행성을 붙잡는 **구심력**이에요.',
      points: ['만유인력 ${m(r'F = \frac{GMm}{r^{2}}')}', '거리 2배 → 힘 ${m(r'\frac{1}{4}')} 배, 3배 → ${m(r'\frac{1}{9}')} 배', '근일점 · 원일점에서: 거리 × 속력이 같아요', '긴반지름 4배 → 주기 ${m(r'\sqrt{4^{3}}')} = 8배'],
      tone: kBlue,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.public_rounded, '지구\n긴반지름 1 AU · 1년'), (Icons.circle_outlined, '행성 X\n긴반지름 4 AU')], caption: '같은 태양을 도는 두 행성')],
      ask: '긴반지름이 지구의 **4배**인 행성의 공전 주기는 몇 년일까요?',
      reply: '${m('T^{2} = 4^{3} = 64')} 이니 8년이에요',
      confirm: '정답! 조화 법칙 ${m(r'T^{2} \propto a^{3}')} 에서 주기는 ${m(r'\sqrt{64}')} = 8년이에요. 멀리 있는 행성일수록 **훨씬 느리게** 돌아요.',
      summary: r'$F \propto 1 \div r^{2}$ · 면적 속도 일정 · $T^{2} \propto a^{3}$',
    ),
  ],
  steps: [
    StepSpec(title: '조화 법칙으로 공전 주기 구하기', kind: '궤도 표', icon: Icons.table_chart_rounded, hint: '긴반지름이 몇 배인지 보고 ${m(r'T^{2} \propto a^{3}')} 로 주기의 배수를 구해요.', dialogue: [
      dataExplain(
        [_kepler(2, 1, 2, tx: 16)],
        explain: '운동장 트랙을 생각해 보세요. 바깥 트랙은 한 바퀴가 길 뿐 아니라, 행성의 경우 바깥으로 갈수록 **달리는 속력도 느려져요**. 그래서 주기는 거리보다 훨씬 빠르게 늘어나고, 그 관계가 조화 법칙 ${m(r'T^{2} \propto a^{3}')} 예요. 표에서 B 의 긴반지름은 A 의 **4배**라서 ${m('T^{2}')} 은 ${m('4^{3}')} = 64배, 주기는 ${m(r'\sqrt{64}')} = **8배**예요. A 의 주기가 2년이니 B 는 2 × 8 = **16년**이에요. 이 관계는 같은 별을 도는 행성끼리만 비교할 수 있어요.',
        explainShort: '긴반지름 4배 → ${m('T^{2}')} 은 64배 → 주기 **8배**. 2년 × 8 = **16년**.',
        key: [r'$T^{2} \propto a^{3}$', r'긴반지름 $n^{2}$ 배 → 주기 $n^{3}$ 배'],
      ),
      dataCheck(
        [_kepler(2, 1, 2, tx: 16)],
        ask: '같은 별을 도는 행성 C 의 긴반지름이 A 의 **9배**라면, C 의 공전 주기는 몇 년일까요?',
        askShort: '긴반지름이 A 의 9배인 행성 C 의 주기는?',
        opts: [
          q('6년', '6년은 주기가 긴반지름의 **제곱근**(3배)에 비례한다고 본 값이에요. 지수는 ${m(r'\frac{3}{2}')} 이에요.', s: '3배가 아니에요'),
          q('18년', '18년은 주기가 긴반지름에 **정비례**한다고 본 값이에요. 조화 법칙은 세제곱 · 제곱 관계예요.', s: '정비례가 아니에요'),
          q('54년', '정답! 9배 → ${m('T^{2}')} 은 ${m('9^{3}')} 배 → 주기는 ${m('3^{3}')} = 27배라서 2 × 27 = 54년이에요. 긴반지름이 ${m('n^{2}')} 배면 주기는 ${m('n^{3}')} 배예요.', ok: true),
          q('162년', '162년은 주기 자체가 ${m('9^{2}')} 배라고 본 값이에요. 제곱해서 ${m('9^{3}')} 배가 되는 것은 ${m('T^{2}')} 이에요.', s: '제곱이 들어간 건 T 쪽'),
        ],
      ),
    ], rule: rule([R('ta', 1, 6), R('aa', 1, 3), R('n', 2, 3)], {'ta': 3, 'aa': 1, 'n': 3}, (p) {
      final ta = p['ta']!, aa = p['aa']!, n = p['n']!, tx = ta * n * n * n;
      return pi(
        stem: '표는 같은 별 주위를 타원 궤도로 공전하는 행성 A, B 의 긴반지름과 공전 주기이다. **B 의 공전 주기**는?',
        q: [_kepler(ta, aa, n)],
        sol: [_kepler(ta, aa, n, tx: tx)],
        correct: tx,
        wrong: [ta * n * n, ta * n, ta * n * n * n * n, tx * 2],
        fill: ta,
        unit: '년',
        bubble: '긴반지름이 **몇 배**인지 먼저 보고, ${m(r'T^{2} \propto a^{3}')} 로 주기 배수를 구해요.',
        steps: ['긴반지름: ${aa * n * n} ÷ $aa = ${n * n}배', '${m('T^{2}')} 은 ${m('${n * n}^{3}')} 배 → 주기는 ${m('$n^{3}')} = ${n * n * n}배', 'B 의 주기 = $ta × ${n * n * n} = **$tx 년**  → 정답'],
        trap: '${ta * n * n} 년은 주기가 긴반지름에 **정비례**한다고 본 값이에요. 주기는 긴반지름의 ${m(r'\frac{3}{2}')} 제곱에 비례해요.',
      );
    })),
    StepSpec(title: '타원 궤도와 면적 속도 일정 법칙', kind: '궤도 그래프 + 표', icon: Icons.blur_circular_rounded, hint: '그래프에서 태양까지 거리를 읽고, 거리 × 속력이 같다는 관계로 원일점 속력을 구해요.', dialogue: [
      dataExplain(
        [_orbit(1, 3, sol: true), _speeds(36, va: 12)],
        explain: '피겨 선수가 팔을 몸에 붙이면 빨리 돌고, 팔을 펴면 느려지죠? 행성도 태양에 가까울 때 빠르고 멀 때 느려요. 같은 시간 동안 태양과 행성을 이은 선이 쓸고 지나가는 **넓이가 같다**는 것이 케플러 제2법칙이에요. 근일점과 원일점에서는 이 관계가 **거리 × 속력 = 일정**이 돼요. 그래프에서 태양까지 근일점 P 는 1 AU, 원일점 Q 는 3 AU 이니 36 × 1 = ${m('v_{Q}')} × 3 에서 ${m('v_{Q}')} = **12 km/s** 예요.',
        explainShort: '근일점 · 원일점: **거리 × 속력 일정**. 36 × 1 = ${m('v_{Q}')} × 3 → ${m('v_{Q}')} = **12 km/s**.',
        key: [r'$r_{P}v_{P} = r_{Q}v_{Q}$', '가까울수록 빠르다'],
      ),
      dataCheck(
        [_orbit(1, 3, sol: true), _speeds(36, va: 12)],
        ask: '같은 궤도에서 근일점과 원일점 중 행성의 **운동 에너지**가 더 큰 곳과, 그곳의 속력은 원일점 속력의 몇 배인지 고르세요.',
        askShort: '운동 에너지가 더 큰 곳과 속력 배수는?',
        opts: [
          q('근일점, 3배', '정답! 근일점이 원일점보다 3배 가까워서 속력도 **3배** 빨라요. 운동 에너지는 속력 제곱에 비례하니 근일점에서 9배 커요.', ok: true),
          q('근일점, 9배', '9배는 **운동 에너지**의 비율이에요. 속력은 거리에 반비례해 3배예요.', s: '9배는 에너지 비율'),
          q('원일점, 3배', '원일점은 태양에서 멀어 **가장 느린** 곳이에요. 운동 에너지도 가장 작아요.', s: '원일점은 가장 느려요'),
          q('두 곳이 같다', '두 곳의 속력은 36 km/s 와 12 km/s 로 달라요. 같은 것은 **거리 × 속력**이에요.', s: '거리 × 속력이 같아요'),
        ],
      ),
    ], rule: rule([R('rp', 1, 2), R('ra', 2, 6), R('vp', 12, 60, 12)], {'rp': 1, 'ra': 4, 'vp': 48}, valid: (p) => p['ra']! > p['rp']! && p['ra'] != 5 && p['vp']! * p['rp']! % p['ra']! == 0, (p) {
      final rp = p['rp']!, ra = p['ra']!, vp = p['vp']!, va = vp * rp ~/ ra;
      return pi(
        stem: '그래프는 태양 주위를 타원 궤도로 도는 행성의 궤도이고, 표는 근일점 P 에서의 속력이다. **원일점 Q 에서 행성의 속력**은?',
        q: [_orbit(rp, ra), _speeds(vp)],
        sol: [_orbit(rp, ra, sol: true), _speeds(vp, va: va)],
        correct: va,
        wrong: [if (vp * ra % rp == 0) vp * ra ~/ rp, vp, if (vp % ra == 0) vp ~/ ra, va * 2, va + rp],
        fill: va >= 6 ? 2 : 1,
        unit: 'km/s',
        bubble: '그래프에서 **태양(초점)까지 거리**를 근일점 · 원일점 각각 읽어요.',
        steps: ['근일점 거리 $rp AU, 원일점 거리 $ra AU (그래프)', '$vp × $rp = ${m('v_{Q}')} × $ra', '${m('v_{Q}')} = **$va km/s**  → 정답'],
        trap: '원일점이 더 **멀어서 느려요**. 거리 비를 거꾸로 곱하면 원일점이 더 빠른 틀린 답이 나와요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '원 궤도 위성의 속력',
  deepHint: '만유인력이 구심력이 되는 조건에서 궤도 반지름과 속력의 관계를 찾아요.',
  deep: [
    deepScreen(
      const [TableSpec([
        ['궤도 반지름', '속력', '주기'],
        [r'$r$', r'$v$', r'$T$'],
        [r'$4r$', r'$v \div 2$', r'$8T$'],
      ], colFlex: [1, 1, 1], hiRows: {2: kPurple}, caption: '같은 행성을 도는 원 궤도 위성')],
      say: '위성이 원 궤도를 돌 때는 **만유인력 = 구심력**이에요. 식을 정리하면 높이 올라갈수록 위성은 **느려지고** 주기는 길어져요.',
      formula: [ln('원 궤도 위성의 속력', size: 19, color: kGrey, bold: true), ln(r'$\frac{GMm}{r^{2}} = \frac{mv^{2}}{r}$ → $v = \sqrt{\frac{GM}{r}}$', size: 26, bold: true, center: true, color: dPurple)],
      check: [ln(r'확인  반지름 4배 → 속력은 $\frac{1}{\sqrt{4}}$ = $\frac{1}{2}$ 배', size: 19), ln(r'주기 = 둘레 ÷ 속력 → 4 × 2 = 8배 ($T^{2} \propto r^{3}$)', size: 19)],
      subject: '역학과 에너지',
    ),
  ],
);

// ───────── 실전(모의고사 참고 심화) ─────────
final _mock = [
  combo(
    title: '표 · 두 위성의 만유인력과 운동',
    stem: '표는 같은 행성 주위를 원 궤도로 도는 질량이 같은 두 위성 A, B 의 궤도 반지름이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: const [
      TableSpec([['위성', '질량', '궤도 반지름'], ['A', r'$m$', r'$r$'], ['B', r'$m$', r'$2r$']], colFlex: [1, 1, 1]),
    ],
    sol: const [
      TableSpec([['위성', '만유인력', '속력', '주기'], ['A', r'$4F$', r'$\sqrt{2}v$', r'$T$'], ['B', r'$F$', r'$v$', r'$2\sqrt{2}T$']], colFlex: [1, 1, 1, 1], hiRows: {1: kBlue, 2: kOrange}),
    ],
    boxes: [
      bx('행성이 A 에 작용하는 만유인력은 B 에 작용하는 만유인력의 4배이다.', true, '거리가 절반이라 만유인력은 ${m('2^{2}')} = 4배예요.'),
      bx('공전 주기는 B 가 A 의 2배이다.', false, '${m(r'T^{2} \propto r^{3}')} → 주기는 ${m(r'2\sqrt{2}')} 배예요.'),
      bx('속력은 A 가 B 보다 크다.', true, '${m(r'v = \sqrt{GM \div r}')} → 반지름이 작은 A 가 더 빨라요.'),
    ],
    bubble: '만유인력 → **거리 제곱 반비례**, 주기 → **조화 법칙**, 속력 → **만유인력 = 구심력**으로 하나씩 따져요.',
    trap: '반지름이 2배라고 주기도 2배인 건 아니에요. 둘레가 2배 길어지는 데다 속력까지 **느려져서** ${m(r'2\sqrt{2}')} 배가 돼요.',
  ),
  multi(
    title: '그래프 + 표 · 거리에 따른 만유인력',
    stem: '그래프는 위성 A 가 행성 중심으로부터 거리 r 에서 받는 만유인력의 크기이고, 표는 같은 행성 주위의 위성 B 의 질량과 거리이다. **행성이 B 에 작용하는 만유인력의 크기**는?',
    q: [
      _forceGraph(),
      const TableSpec([['위성', '질량', '행성 중심까지 거리'], ['A', r'$m$', '그래프'], ['B', r'$3m$', '6 만 km']], colFlex: [2, 2, 3]),
    ],
    sol: [
      _forceGraph(sol: true),
      const TableSpec([['위성', '질량', '행성 중심까지 거리'], ['A', r'$m$', '그래프'], ['B', r'$3m$', '6 만 km']], colFlex: [2, 2, 3], hiRows: {2: kOrange}),
    ],
    choices: const ['1 N', '2 N', '3 N', '4 N', '6 N'],
    answer: 2,
    bubble: '그래프에서 읽을 수 있는 점을 고르고, **거리 비의 제곱**과 **질량 비**를 차례로 곱해요.',
    steps: ['그래프: 3 만 km 에서 A 가 받는 힘 = 4 N', '거리 6 만 km 는 3 만 km 의 2배 → 힘은 ${m(r'\frac{1}{4}')} 배 = 1 N (질량 m 기준)', '질량 3m 이면 3배 → **3 N**  → 정답'],
    trap: '거리 2배를 힘 ${m(r'\frac{1}{2}')} 배로 계산하면 6 N 이 나와요. 만유인력은 거리 **제곱**에 반비례해요.',
  ),
];
