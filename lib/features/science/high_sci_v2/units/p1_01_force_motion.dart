// 단원 원고: 물리학Ⅰ · 힘과 운동 (등가속도 직선 운동 · v-t 그래프 · 뉴턴 운동 법칙) — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② 원리 납득 자료해석(설명 → 이해 확인) → ③ 수치 변형 풀이 → ④ 실전(학력평가형) → ⑤ 확장(운동량·충격량)
import 'kit.dart';

const _fill = Color(0x332F6FDE);
const _fill2 = Color(0x33EF8A1D);

/// v-t 그래프 (등가속도): v0 → v1, 0 ~ t 초
GraphSpec _vt(int v0, int v1, int t, {bool sol = false}) {
  final vMax = ((v1 + 3) ~/ 2) * 2.0 + 2;
  return GraphSpec(
    tMax: t + 1.0,
    vMax: vMax,
    tStep: 1,
    vStep: 2,
    grid: sol,
    tTicks: [for (var i = 1; i <= t; i++) i.toDouble()],
    vTicks: {if (v0 > 0) v0.toDouble(), v1.toDouble()}.toList(),
    shapes: [
      if (sol) GPoly([(0, 0), (0, v0.toDouble()), (t.toDouble(), v1.toDouble()), (t.toDouble(), 0)], _fill),
      GLine([(0, v0.toDouble()), (t.toDouble(), v1.toDouble())], kBlue, w: 3.6),
      GDots([(0, v0.toDouble()), (t.toDouble(), v1.toDouble())], kBlue, r: 6),
      if (sol) GLine([(t.toDouble(), 0), (t.toDouble(), v1.toDouble())], kRed, w: 1.8, dashed: true),
    ],
    labels: sol
        ? [
            GLabel(t * 0.5, (v0 + v1) / 4, '넓이 = 변위', color: dBlue, boxed: true, size: 16),
            GLabel(t * 0.55, v0 + (v1 - v0) * 0.55 + vMax * 0.08, '기울기 = 가속도', color: kRed, boxed: true, size: 15, anchor: Alignment.centerRight),
          ]
        : const [],
  );
}

/// 두 물체 함께 가속: v = a t (0 ~ 4 초)
GraphSpec _accel(int a, {bool sol = false}) => GraphSpec(
      tMax: 5,
      vMax: (4 * a + 2).toDouble(),
      tStep: 1,
      vStep: a.toDouble(),
      grid: sol,
      tTicks: const [1, 2, 3, 4],
      vTicks: [for (var i = 1; i <= 4; i++) (a * i).toDouble()],
      shapes: [
        GLine([(0, 0), (4, 4.0 * a)], kBlue, w: 3.6),
        GDots([(4, 4.0 * a)], kBlue, r: 6),
        if (sol) GLine([(2, 0), (2, 2.0 * a), (0, 2.0 * a)], kRed, w: 1.8, dashed: true),
      ],
      labels: sol ? [GLabel(2.3, a * 1.0, '가속도 $a ${m(r'\text{m/s}^{2}')}', color: kRed, boxed: true, size: 15, anchor: Alignment.centerLeft)] : const [],
      caption: '물체 A, B 의 속도 (함께 운동)',
    );

TableSpec _mass(int ma, int mb, {bool sol = false}) => TableSpec([
      const ['물체', 'A', 'B', 'A + B'],
      ['질량 (kg)', '$ma', '$mb', sol ? '${ma + mb}' : '?'],
    ], hiRows: sol ? const {1: kBlue} : const {}, caption: '수평면 · 마찰 무시 · B 를 힘 F 로 당김');

final forceMotionUnit = UnitSpec(
  area: SciArea.physics,
  badge: '물리1-01',
  title: '힘과 운동 · 등가속도 운동과 뉴턴 운동 법칙',
  conceptTitle: '개념 · 속도가 일정하게 변하면 등가속도 운동',
  conceptHint: '가속도의 뜻과 등가속도 운동 공식, 뉴턴 운동 법칙 3가지를 먼저 정리해요.',
  deepLabel: '물리Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.directions_car_rounded, '출발하는 자동차\n매초 2 m/s 씩 빨라져요'), (Icons.speed_rounded, '속도계\n0 → 2 → 4 → 6'), (Icons.timer_rounded, '1초마다\n같은 양 변화')], caption: '속도 변화가 일정한 운동')],
      explain: '**평균 가속도**는 속도 변화량을 걸린 시간으로 나눈 값이에요. 직선에서 정한 +방향으로 정지한 자동차의 속도가 매초 **2 m/s** 씩 일정하게 증가하면 가속도는 ${m(r'+2\,\text{m/s}^{2}')} 이에요. 이렇게 가속도가 일정한 운동이 **등가속도 직선 운동**이에요.',
      explainShort: '평균 가속도 = 속도 변화량 ÷ 걸린 시간. 매초 +2 m/s → ${m(r'+2\,\text{m/s}^{2}')}',
      say: '그럼 이 자동차가 출발하고 **3초** 뒤의 속력은 몇 m/s 일까요?',
      reply: '2 m/s 씩 3번 → 6 m/s 예요',
      then: '맞아요! 처음 속도에 **가속도 × 시간**을 더하면 나중 속도예요. 공식으로 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      [_vt(2, 10, 4, sol: true)],
      intro: '공식은 모두 **v-t 그래프**에서 나와요.',
      points: ['가속도 ${m(r'a = \frac{\Delta v}{\Delta t}')} = **기울기**', '나중 속도 ${m('v = v_{0} + at')}', '변위 ${m(r's = v_{0}t + \frac{1}{2}at^{2}')} = **넓이**', '시간이 없으면 ${m('2as = v^{2} - v_{0}^{2}')}'],
      tone: kBlue,
    ),
    learnScreen(
      [TableSpec(const [
        ['법칙', '내용'],
        ['관성 법칙', '알짜힘 0 → 운동 유지'],
        ['가속도 법칙', r'$F = ma$'],
        ['작용 반작용', '같은 크기 · 반대 방향'],
      ], colFlex: const [4, 6], caption: '뉴턴 운동 법칙')],
      intro: '가속도의 원인은 **알짜힘**이에요.',
      points: ['관성: 버스가 출발하면 몸이 뒤로 쏠려요', '가속도: 같은 힘이면 질량 2배 → 가속도 **절반**', '작용 반작용: 노로 물을 밀면 물이 배를 밀어요', '줄로 연결된 물체는 **같은 가속도**로 움직여요'],
      tone: kBlue,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.shopping_cart_rounded, '빈 수레\n질량 10 kg'), (Icons.add_shopping_cart_rounded, '짐 실은 수레\n질량 20 kg')], caption: '같은 힘 20 N 으로 밀기')],
      ask: '같은 **20 N** 으로 밀면 빈 수레와 짐 실은 수레의 가속도는 각각 얼마일까요?',
      reply: '${m(r'2\,\text{m/s}^{2}')} 와 ${m(r'1\,\text{m/s}^{2}')} 예요',
      confirm: '정답! ${m(r'a = \frac{F}{m}')} 이라 질량이 2배면 가속도는 **절반**이에요.',
      summary: '기울기 = 가속도 · 넓이 = 변위 · F = ma',
    ),
  ],
  steps: [
    StepSpec(title: 'v-t 그래프의 기울기와 넓이', kind: 'v-t 그래프', icon: Icons.show_chart_rounded, hint: 'v-t 그래프의 기울기로 가속도를, 아래 넓이로 변위를 구해요.', dialogue: [
      dataExplain(
        [_vt(2, 10, 4, sol: true)],
        explain: '자동차 속도계를 1초마다 사진으로 찍어 점을 이은 것이 v-t 그래프예요. 오른쪽으로 1칸 갈 때 위로 몇 칸 올라가는지, 즉 **기울기**는 "1초 동안 속도가 얼마나 변했나" 라서 **가속도**예요. 여기서는 4초 동안 2 m/s → 10 m/s 이니 (10 − 2) ÷ 4 = ${m(r'2\,\text{m/s}^{2}')} 예요. 그래프 아래 **넓이**는 아주 짧은 시간마다 (속도 × 시간)을 모두 더한 값이라 **변위**가 돼요. 이 넓이는 사다리꼴이니 (2 + 10) ÷ 2 × 4 = **24 m** 예요. 윗변·아랫변을 더해 반으로 나누는 것은 결국 **평균 속도 6 m/s 로 4초** 달린 것과 같아요.',
        explainShort: '기울기 = (10 − 2) ÷ 4 = **2** → 가속도. 넓이 = (2 + 10) ÷ 2 × 4 = **24 m** → 변위',
        key: ['기울기 = 가속도', '넓이 = 변위'],
      ),
      dataCheck(
        [_vt(2, 10, 4, sol: true)],
        ask: '같은 운동이 2초만 이어졌다면(2 m/s → 6 m/s) 2초 동안의 변위는 몇 m 일까요?',
        askShort: '2초 동안(2 → 6 m/s)의 변위는?',
        opts: [
          q('6 m', '변위를 끝 속도로 착각하면 6 이 나와요. 6 m/s 는 2초 **뒤의 속도**이고, 변위는 그래프 아래 **넓이**예요.', s: '6 은 2초 뒤 **속도**예요. 변위 = 넓이'),
          q('8 m', '정답! (2 + 6) ÷ 2 × 2 = 8 m. 넓이를 **평균 속도 × 시간**으로 보면 공식 ${m(r's = v_{0}t + \frac{1}{2}at^{2}')} 과 같은 값이에요.', ok: true, s: '정답! (2 + 6) ÷ 2 × 2 = **8 m**'),
          q('12 m', '12 m 는 끝 속도 6 m/s 로 2초 내내 달렸다고 본 **직사각형** 넓이예요. 처음엔 2 m/s 로 느렸으니 사다리꼴이에요.', s: '6 × 2 직사각형은 과대 계산 → 사다리꼴'),
          q('24 m', '24 m 는 4초 동안의 변위예요. 질문은 **2초 동안**이라 그래프 앞부분 넓이만 봐야 해요.', s: '24 m 는 **4초** 동안 값이에요'),
        ],
      ),
    ], rule: rule([R('v0', 1, 4), R('a', 1, 3), R('t', 2, 6, 2)], {'v0': 2, 'a': 2, 't': 4}, (p) {
      final v0 = p['v0']!, a = p['a']!, t = p['t']!, v1 = v0 + a * t;
      final ans = v0 * t + a * t * t ~/ 2;
      return pi(
        stem: '그래프는 직선 위를 운동하는 물체의 속도를 시간에 따라 나타낸 것이다. **0 ~ $t초** 동안 물체의 **변위**는?',
        q: [_vt(v0, v1, t)],
        sol: [_vt(v0, v1, t, sol: true)],
        correct: ans,
        wrong: [v0 * t, a * t * t ~/ 2, v1 * t, v1 * t ~/ 2],
        fill: 2,
        unit: 'm',
        bubble: '변위는 그래프 아래 **사다리꼴 넓이**예요. 윗변 $v0, 아랫변 $v1, 높이 $t.',
        steps: ['기울기(가속도) = ($v1 − $v0) ÷ $t = $a ${m(r'\text{m/s}^{2}')}', '넓이 = ($v0 + $v1) ÷ 2 × $t', '변위 = **$ans m**  → 정답'],
        trap: '${v1 * t} m 는 나중 속도로만 계산한 직사각형 넓이예요. 처음 속도가 $v0 m/s 이므로 **평균 속도**를 써요.',
      );
    })),
    StepSpec(title: r'연결된 두 물체와 $F = ma$', kind: 'v-t 그래프 + 표', icon: Icons.link_rounded, hint: 'v-t 그래프로 가속도를 읽고, 표의 질량으로 줄이 당기는 힘을 구해요.', dialogue: [
      dataExplain(
        [_accel(2, sol: true), _mass(2, 3, sol: true)],
        explain: '줄로 묶인 두 수레를 생각해 보세요. 줄이 팽팽하면 둘은 떨어질 수도, 부딪힐 수도 없으니 **같은 가속도**로 움직여요. 그래프 기울기에서 가속도는 8 ÷ 4 = ${m(r'2\,\text{m/s}^{2}')} 예요. 이때 두 물체를 **한 덩어리**(2 + 3 = 5 kg)로 보면, 바깥에서 당긴 힘 F 만 남고 서로 당기는 줄의 힘은 안에서 상쇄돼요. 그래서 F = 5 × 2 = **10 N**. 반대로 줄이 A 를 당기는 힘(장력)을 알고 싶으면 **A 하나만** 떼어 보면 돼요. A 를 움직이는 힘은 줄뿐이니 T = 2 × 2 = **4 N** 예요.',
        explainShort: '같은 가속도 2. 한 덩어리: F = 5 × 2 = **10 N**. A 만: T = 2 × 2 = **4 N**',
        key: ['전체 : ${m(r"F = (m_{A} + m_{B})a")}', '한 물체만 : ${m(r"T = m_{A}a")}'],
      ),
      dataCheck(
        [_accel(2, sol: true), _mass(2, 3, sol: true)],
        ask: 'B 에 작용하는 **알짜힘**은 몇 N 일까요? (B 에는 F 와 줄의 장력이 반대로 작용해요)',
        askShort: 'B 에 작용하는 알짜힘은?',
        opts: [
          q('4 N', '4 N 은 줄이 **A 를** 당기는 장력이에요. B 에는 F(앞쪽)와 장력(뒤쪽)이 함께 작용하니 둘의 차이를 봐야 해요.', s: '4 N 은 A 의 장력이에요'),
          q('6 N', '정답! B 의 알짜힘 = 10 − 4 = 6 N 이고, 3 kg × 2 = 6 N 으로도 같아요. 어느 물체든 **알짜힘 = 그 물체의 질량 × 가속도**예요.', ok: true, s: '정답! 10 − 4 = 3 × 2 = **6 N**'),
          q('10 N', '10 N 은 B 를 당긴 힘 F 자체예요. 줄이 B 를 **뒤로** 4 N 당기므로 그만큼 빼야 알짜힘이에요.', s: 'F 에서 장력 4 N 을 빼야 해요'),
          q('14 N', '14 N 은 F 와 장력을 **더한** 값이에요. 두 힘은 방향이 반대라 더하면 안 돼요.', s: '반대 방향 힘은 **빼요**'),
        ],
      ),
    ], rule: rule([R('ma', 1, 4), R('mb', 1, 4), R('a', 1, 3)], {'ma': 2, 'mb': 3, 'a': 2}, (p) {
      final ma = p['ma']!, mb = p['mb']!, a = p['a']!, ans = ma * a;
      return pi(
        stem: '수평면에서 줄로 연결된 물체 A, B 중 **B 를 일정한 힘으로 당겼더니** 그래프와 같이 운동하였다. 질량은 표와 같다. **줄이 A 를 당기는 힘**의 크기는? (마찰과 줄의 질량은 무시한다.)',
        q: [_accel(a), _mass(ma, mb)],
        sol: [_accel(a, sol: true), _mass(ma, mb, sol: true)],
        correct: ans,
        wrong: [(ma + mb) * a, mb * a, a],
        fill: 1,
        unit: 'N',
        bubble: '그래프 **기울기**로 가속도를 먼저 읽고, 줄은 **A 만** 당긴다는 점을 써요.',
        steps: ['가속도 = 기울기 = ${4 * a} ÷ 4 = $a ${m(r'\text{m/s}^{2}')}', '전체 힘 F = ($ma + $mb) × $a = ${(ma + mb) * a} N', '장력 T = $ma × $a = **$ans N**  → 정답'],
        trap: '${(ma + mb) * a} N 은 **B 를 당긴 힘 F** 예요. 줄은 A 하나만 가속시켜요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '운동량과 충격량 · F-t 그래프의 넓이',
  deepHint: 'v-t 그래프 넓이가 변위였듯, F-t 그래프 넓이는 충격량 — 물리Ⅰ 다음 단원 미리보기.',
  deep: [
    deepScreen(
      const [GraphSpec(tMax: 5, vMax: 12, tStep: 1, vStep: 2, grid: true, tTicks: [1, 2, 3, 4], vTicks: [2, 4, 6, 8, 10], vTitle: 'F (N)', tTitle: 't (s)', shapes: [GPoly([(0, 0), (0, 10), (2, 10), (2, 0)], _fill2), GLine([(0, 10), (2, 10), (2, 0)], kOrange, w: 3.4)], labels: [GLabel(1, 5, '넓이 = 20 N·s', color: dOrange, boxed: true, size: 16)], caption: '힘-시간 그래프')],
      say: 'v-t 그래프의 넓이가 **변위**였듯, **F-t 그래프의 넓이**는 **충격량**이에요. 충격량만큼 물체의 **운동량**(질량 × 속도)이 변해요.',
      formula: [ln('운동량과 충격량', size: 19, color: kGrey, bold: true), ln(r'$p = mv$', size: 30, bold: true, center: true, color: dPurple), ln(r'$I = F\Delta t = \Delta p$', size: 30, bold: true, center: true, color: dPurple)],
      check: [ln('확인  10 N 으로 2초 → 충격량 20 N·s', size: 19), ln('질량 4 kg 이면 속도 변화 = 20 ÷ 4 = 5 m/s', size: 20)],
      subject: '물리Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: 'v-t 그래프 + 표 · 구간별 운동',
    stem: '그래프는 직선 위를 운동하는 물체의 속도를, 표는 구간별 이동 거리를 나타낸 것이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: const [
      GraphSpec(tMax: 9, vMax: 8, tStep: 1, vStep: 2, tTicks: [2, 4, 6, 8], vTicks: [2, 4, 6], shapes: [GLine([(0, 0), (2, 6), (6, 6), (8, 0)], kBlue, w: 3.6)]),
      TableSpec([['구간 (s)', '이동 거리 (m)'], ['0 ~ 2', '6'], ['2 ~ 6', '24'], ['6 ~ 8', '(가)']], colFlex: [1, 1]),
    ],
    sol: const [
      GraphSpec(tMax: 9, vMax: 8, tStep: 1, vStep: 2, grid: true, tTicks: [2, 4, 6, 8], vTicks: [2, 4, 6], shapes: [GPoly([(6, 0), (6, 6), (8, 0)], _fill), GLine([(0, 0), (2, 6), (6, 6), (8, 0)], kBlue, w: 3.6)], labels: [GLabel(1.0, 5.2, '기울기 3', color: kRed, boxed: true, size: 15), GLabel(4, 3, '알짜힘 0', color: dBlue, boxed: true, size: 15), GLabel(6.7, 1.6, '6 m', color: dBlue, boxed: true, size: 15)]),
      TableSpec([['구간 (s)', '이동 거리 (m)'], ['0 ~ 2', '6'], ['2 ~ 6', '24'], ['6 ~ 8', '6']], colFlex: [1, 1], hiRows: {3: kBlue}),
    ],
    boxes: [
      bx('0 ~ 2초 동안 가속도의 크기는 ${m(r"3\,\text{m/s}^{2}")} 이다.', true, '기울기 = 6 ÷ 2 = 3 이에요.'),
      bx('2 ~ 6초 동안 물체에 작용하는 알짜힘은 0 이다.', true, '속도가 일정(가속도 0)하니 알짜힘도 0 이에요.'),
      bx('(가)는 12 이다.', false, '6 ~ 8초 넓이는 삼각형 ${m(r"\frac{1}{2}")} × 2 × 6 = 6 m 예요.'),
    ],
    bubble: '구간마다 **기울기**(가속도)와 **넓이**(이동 거리)를 따로 읽어요.',
    trap: '속도가 일정한 구간도 물체는 **움직여요**. 알짜힘이 0 이라고 정지한 것은 아니에요.',
  ),
  multi(
    title: 'v-t 그래프 + 표 · 두 물체의 알짜힘',
    stem: '그래프는 물체 A, B 의 속도를 시간에 따라 나타낸 것이고, 표는 두 물체의 질량이다. 0 ~ 4초 동안 **A 와 B 에 작용하는 알짜힘 크기의 합**은?',
    q: const [
      GraphSpec(tMax: 5, vMax: 10, tStep: 1, vStep: 2, tTicks: [1, 2, 3, 4], vTicks: [2, 4, 6, 8], shapes: [GLine([(0, 0), (4, 8)], kBlue, w: 3.6), GLine([(0, 0), (4, 4)], kOrange, w: 3.6)], caption: '파랑 A · 주황 B'),
      TableSpec([['물체', 'A', 'B'], ['질량 (kg)', '3', '4']]),
    ],
    sol: const [
      GraphSpec(tMax: 5, vMax: 10, tStep: 1, vStep: 2, grid: true, tTicks: [1, 2, 3, 4], vTicks: [2, 4, 6, 8], shapes: [GLine([(0, 0), (4, 8)], kBlue, w: 3.6), GLine([(0, 0), (4, 4)], kOrange, w: 3.6)], labels: [GLabel(2.2, 6.4, 'A : 2', color: dBlue, boxed: true, size: 15, anchor: Alignment.centerRight), GLabel(3.2, 1.6, 'B : 1', color: dOrange, boxed: true, size: 15)], caption: '파랑 A · 주황 B'),
      TableSpec([['물체', 'A', 'B'], ['질량 (kg)', '3', '4']], hiRows: {1: kBlue}),
    ],
    choices: const ['4 N', '6 N', '10 N', '12 N', '14 N'],
    answer: 2,
    bubble: '그래프로 각 물체의 **가속도**를, 표로 **질량**을 읽어 F = ma 를 따로 계산해요.',
    steps: ['A : 가속도 8 ÷ 4 = 2, F = 3 × 2 = 6 N', 'B : 가속도 4 ÷ 4 = 1, F = 4 × 1 = 4 N', '합 = 6 + 4 = **10 N**  → 정답'],
    trap: '14 N 은 질량 합(7 kg) × 가속도 2 로, B 도 같은 가속도라고 본 값이에요. 물체마다 기울기가 달라요.',
  ),
];
