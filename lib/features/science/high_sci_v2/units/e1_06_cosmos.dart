// 단원 원고: 지구과학Ⅰ · 외계 행성계와 우주 (외계 행성 탐사 · 외부 은하 · 우주 팽창) — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(풍선 비유 · 탐사법 · 허블 법칙 · 빅뱅) → ② Step(시선 속도 곡선 · 은하 거리-속도 표) → ③ 실전 → ④ 확장(우주 구성)
import 'kit.dart';

String _n(double x) => x == x.roundToDouble() ? '${x.round()}' : '$x';

/// 별의 시선 속도 곡선 (주기 P 일, 진폭 A m/s) : + 멀어짐, − 다가옴
GraphSpec _rv(int pd, int amp, {bool sol = false, int ask = 0}) {
  final p = pd.toDouble(), a = amp.toDouble();
  return GraphSpec(
    tMax: 3 * p,
    vMin: -1.5 * a,
    vMax: 1.5 * a,
    tStep: p / 2,
    vStep: a / 2,
    grid: sol,
    tTicks: [for (var i = 1; i <= 5; i++) p * i / 2],
    vTicks: [-a, 0, a],
    tTitle: '시간 (일)',
    vTitle: '시선 속도 (m/s)',
    shapes: [
      GLine(waveCurve(0, a, p, p / 4, 3 * p), kTeal, w: 3.6),
      if (sol && ask == 0) ...[
        GLine([(p / 4, 0), (p / 4, 1.25 * a)], kRed, w: 1.6, dashed: true),
        GLine([(5 * p / 4, 0), (5 * p / 4, 1.25 * a)], kRed, w: 1.6, dashed: true),
        GLine([(p / 4, 1.15 * a), (5 * p / 4, 1.15 * a)], kRed, w: 1.8, dashed: true),
      ],
      if (sol && ask == 1) GLine([(0, a), (3 * p, a)], kRed, w: 1.8, dashed: true),
    ],
    labels: sol ? [if (ask == 0) GLabel(3 * p / 4 + p / 4, 1.37 * a, '주기 $pd 일', color: kRed, boxed: true, size: 13) else GLabel(2.2 * p, 1.22 * a, '최대 $amp m/s', color: kRed, boxed: true, size: 13)] : const [],
    caption: '중심별의 시선 속도 변화',
  );
}

/// 식 현상 : 상대 밝기 (%) — depth % 만큼 줄어들었다 회복
GraphSpec _transit(int depth, {bool sol = false}) => GraphSpec(
      tMax: 8,
      vMin: 100 - 2.0 * depth,
      vMax: 101,
      tStep: 2,
      vStep: 1,
      grid: sol,
      tTicks: const [2, 4, 6],
      vTicks: [for (var v = 100 - 2 * depth; v <= 100; v++) v.toDouble()],
      tTitle: '시간 (시간)',
      vTitle: '상대 밝기 (%)',
      shapes: [
        GLine([(0, 100), (2, 100), (2.5, 100.0 - depth), (5.5, 100.0 - depth), (6, 100), (8, 100)], kTeal, w: 3.6),
        if (sol) GLine([(0, 100.0 - depth), (5.5, 100.0 - depth)], kRed, w: 1.6, dashed: true),
      ],
      labels: sol ? [GLabel(4, 100.0 - depth - 0.45, '$depth % 감소', color: kRed, boxed: true, size: 13)] : const [],
      caption: '행성이 중심별 앞을 지날 때의 밝기',
    );

/// 은하 거리-후퇴 속도 표 (ask 0 = B 의 속도, 1 = B 의 거리)
TableSpec _galTable(int h, int d1, int d2, int ask, {bool sol = false}) => TableSpec([
      const ['은하', '거리 (Mpc)', '후퇴 속도 (km/s)'],
      ['A', '$d1', '${h * d1}'],
      ['B', !sol && ask == 1 ? '?' : '$d2', !sol && ask == 0 ? '?' : '${h * d2}'],
    ], colFlex: const [2, 4, 5], hiRows: sol ? {2: kTeal} : const {}, caption: '외부 은하의 거리와 후퇴 속도');

/// 해설용 거리-속도 그래프
GraphSpec _galGraph(int h, int d1, int d2) {
  final v2 = (h * d2).toDouble();
  return GraphSpec(
    tMax: d2 * 1.25,
    vMax: v2 * 1.25,
    tStep: d2 / 4,
    vStep: v2 / 4,
    grid: true,
    tTicks: [for (var i = 1; i <= 4; i++) d2 * i / 4],
    vTicks: [for (var i = 1; i <= 4; i++) v2 * i / 4],
    tTitle: '거리 (Mpc)',
    vTitle: '후퇴 속도 (km/s)',
    shapes: [
      GLine([(0, 0), (d2 * 1.2, v2 * 1.2)], kTeal, w: 3.2),
      GDots([(d1.toDouble(), (h * d1).toDouble())], kBlue, r: 6),
      GDots([(d2.toDouble(), v2)], kOrange, r: 6),
    ],
    labels: [
      GLabel(d1.toDouble(), (h * d1).toDouble(), 'A', color: dBlue, size: 16, anchor: Alignment.bottomCenter, nudge: const Offset(0, -10)),
      GLabel(d2.toDouble(), v2, 'B', color: dOrange, size: 16, anchor: Alignment.bottomCenter, nudge: const Offset(0, -10)),
      GLabel(d2 * 0.35, v2 * 1.0, '허블 상수 $h', color: kRed, boxed: true, size: 13),
    ],
    caption: '직선 = 속도 ÷ 거리가 일정',
  );
}

/// 실전·개념용 허블 그래프 : 파랑 A · 주황 B · 보라 C (속도 단위 : 천 km/s)
GraphSpec _hubbleMock({bool sol = false}) => GraphSpec(
      tMax: 400,
      vMax: 26,
      tStep: 100,
      vStep: 7,
      grid: sol,
      tTicks: const [100, 200, 300],
      vTicks: const [7, 14, 21],
      tTitle: '거리 (Mpc)',
      vTitle: '후퇴 속도 (천 km/s)',
      shapes: [
        GDots(const [(100, 7)], kBlue, r: 7),
        GDots(const [(200, 14)], kOrange, r: 7),
        GDots(const [(300, 21)], kPurple, r: 7),
        if (sol) const GLine([(0, 0), (370, 25.9)], kGrey, w: 1.6, dashed: true),
      ],
      labels: sol
          ? const [
              GLabel(100, 7, 'A', color: dBlue, size: 17, anchor: Alignment.bottomCenter, nudge: Offset(0, -10)),
              GLabel(200, 14, 'B', color: dOrange, size: 17, anchor: Alignment.bottomCenter, nudge: Offset(0, -10)),
              GLabel(300, 21, 'C', color: dPurple, size: 17, anchor: Alignment.bottomCenter, nudge: Offset(0, -10)),
              GLabel(250, 6, '속도 ÷ 거리 = 일정', color: kRed, boxed: true, size: 13),
            ]
          : const [],
      caption: '파랑 A · 주황 B · 보라 C',
    );

final cosmosUnit = UnitSpec(
  area: SciArea.earth,
  badge: '지구1-06',
  title: '외계 행성계와 우주 · 팽창하는 우주',
  conceptTitle: '개념 · 별 너머의 행성, 은하 너머의 우주',
  conceptHint: '외계 행성을 찾는 방법, 허블 법칙으로 알아낸 우주 팽창, 빅뱅 우주론의 증거를 정리해요.',
  deepLabel: '지구과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.bubble_chart_rounded, '풍선 위의 점들'), (Icons.open_in_full_rounded, '풍선을 불면\n모든 점이 멀어짐'), (Icons.speed_rounded, '멀리 있는 점이\n더 빨리 멀어짐')], caption: '풍선으로 보는 우주 팽창')],
      explain: '점을 찍은 풍선을 불어 보세요. 풍선이 커지면 어느 점에서 보아도 **다른 점들이 모두 멀어지는데**, 처음에 멀리 있던 점일수록 같은 시간에 더 많이 벌어져서 더 빠르게 멀어져요. 우주의 은하들도 이와 같아서 우리 은하에서 멀리 있는 은하일수록 더 빨리 멀어져요. 이것이 **우주 팽창**이에요.',
      explainShort: '풍선이 커지면 멀리 있는 점일수록 더 빨리 멀어져요. 은하들도 같아요 → **우주 팽창**.',
      say: '풍선 위에서 어떤 점까지의 거리가 2배라면, 그 점이 멀어지는 속도는 어떻게 될까요?',
      sayShort: '거리가 2배이면 멀어지는 속도는?',
      reply: '속도도 2배가 돼요',
      then: '맞아요! **거리와 속도가 비례**해요. 이 관계가 허블 법칙이에요. 먼저 별 하나의 행성을 찾는 방법부터 볼게요.',
    ),
    learnScreen(
      more: true,
      [_rv(10, 40, sol: true), _transit(1, sol: true)],
      intro: '외계 행성은 너무 어두워서 **중심별의 변화**로 찾아요.',
      points: ['시선 속도 변화 : 행성이 별을 흔들어 스펙트럼 편이가 주기적으로 바뀜', '다가오면 청색 편이(−), 멀어지면 적색 편이(+)', '식 현상 : 행성이 별을 가려 밝기가 주기적으로 약간 감소', '감소량 = (행성 반지름 ÷ 별 반지름)의 제곱', '미세 중력 렌즈 : 행성의 중력이 뒤 별빛을 일시적으로 밝게 함'],
      tone: kTeal,
      size: 19,
    ),
    learnScreen(
      [_hubbleMock(sol: true), const TableSpec([['증거', '내용'], ['우주 팽창', '은하의 적색 편이 · 허블 법칙'], ['우주 배경 복사', '약 2.7 K, 모든 방향에서 거의 균일'], ['원소 비율', '수소 약 75 % · 헬륨 약 25 % (질량비)']], colFlex: [4, 8], dense: true, caption: '빅뱅 우주론의 증거')],
      intro: '**허블 법칙**과 빅뱅 우주론의 증거예요.',
      points: ['허블 법칙 : 후퇴 속도 v = H × 거리 d (H = 허블 상수)', '멀수록 빨리 멀어지고, 어느 은하에서 봐도 똑같아 팽창의 중심은 없음', '은하의 스펙트럼 흡수선이 긴 파장 쪽으로 이동 (적색 편이)', '과거로 갈수록 우주는 작고 뜨거웠음 → 약 138억 년 전 빅뱅', '증거 : 우주 배경 복사, 수소와 헬륨의 질량비 약 3 : 1'],
      tone: kTeal,
      size: 19,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.zoom_out_map_rounded, '지금의 우주'), (Icons.compress_rounded, '과거의 우주\n작고 뜨거움')], caption: '시간을 거슬러 올라가면')],
      ask: '우주가 지금 팽창하고 있다면, 시간을 거슬러 과거로 갈수록 우주는 어떤 모습이었을까요?',
      reply: '더 작고 뜨거웠어요',
      confirm: '정답! 팽창을 거꾸로 돌리면 우주는 점점 **작고 밀도가 높고 뜨거워져요**. 이 뜨거운 시작이 **빅뱅**이고, 그때 남은 빛이 식어 지금의 **우주 배경 복사(약 2.7 K)**로 관측돼요.',
      summary: '시선 속도 · 식 현상 · 허블 법칙 · 빅뱅',
    ),
  ],
  steps: [
    StepSpec(title: '시선 속도 변화와 행성', kind: '시선 속도 곡선', icon: Icons.show_chart_rounded, hint: '곡선의 주기 = 행성의 공전 주기, 최대 속도 = 진폭이에요.', dialogue: [
      dataExplain(
        [_rv(8, 40, sol: true)],
        explain: '행성이 별을 돌 때 별도 가만히 있지 않아요. 별과 행성은 **공통 질량 중심**을 함께 돌기 때문에, 별은 작게 **흔들려요**. 별이 지구 쪽으로 다가올 때는 스펙트럼이 파란색 쪽으로 옮겨지는 **청색 편이**(시선 속도 −), 멀어질 때는 붉은색 쪽으로 옮겨지는 **적색 편이**(시선 속도 +)가 나타나요. 이 속도를 시간에 따라 그린 곡선은 사인 곡선 모양이고, 한 번 완전히 반복하는 시간인 **주기**가 곧 행성의 공전 주기예요. 곡선의 최댓값(진폭)이 클수록 행성이 별을 더 세게 끌어당기는 것이므로 행성의 질량이 커요.',
        explainShort: '별의 시선 속도가 주기적으로 변해요. 곡선의 주기 = 행성 공전 주기, 진폭이 클수록 행성 질량이 커요.',
        key: ['곡선의 주기 = 공전 주기', '진폭 ↑ = 행성 질량 ↑'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_rv(8, 40, sol: true)],
        ask: '별의 스펙트럼 흡수선이 **파란색 쪽**으로 옮겨져 관측될 때, 별은 지구에 대해 어떻게 움직이고 있을까요?',
        askShort: '흡수선이 파란색 쪽으로 옮겨지면 별은 어떻게 움직이나요?',
        opts: [
          q('지구 쪽으로 다가오고 있다', '정답! 별이 다가오면 빛의 파장이 **짧아져** 파란색 쪽으로 옮겨져요. 이를 청색 편이라 하고, 시선 속도는 − 로 나타내요.', ok: true),
          q('지구에서 멀어지고 있다', '멀어지는 별은 파장이 **길어져** 붉은색 쪽(적색 편이)으로 옮겨져요. 청색 편이와 반대예요.', s: '멀어지면 적색 편이예요'),
          q('지구 둘레를 돌고 있다', '별이 지구 둘레를 도는 것이 아니라, 별과 행성이 **공통 질량 중심**을 돌아요. 편이는 시선 방향 속도로 생겨요.', s: '지구 둘레를 도는 것이 아니에요'),
          q('정지해 있다', '정지해 있으면 편이가 **없어요**. 흡수선이 옮겨졌다는 것은 시선 방향으로 움직인다는 뜻이에요.', s: '편이가 있으면 움직이는 거예요'),
        ],
      ),
    ], rule: rule([R('P', 4, 12, 2), R('A', 20, 60, 10), R('k', 0, 1)], {'P': 8, 'A': 40, 'k': 0}, (p) {
      final pd = p['P']!, amp = p['A']!, k = p['k']!;
      return pi(
        stem: k == 0 ? '그래프는 어떤 별의 시선 속도를 시간에 따라 나타낸 것이다. 이 별을 도는 **행성의 공전 주기(일)**는?' : '그래프는 어떤 별의 시선 속도를 시간에 따라 나타낸 것이다. 이 별의 **시선 속도의 최댓값(m/s)**은?',
        q: [_rv(pd, amp)],
        sol: [_rv(pd, amp, sol: true, ask: k)],
        correct: k == 0 ? pd : amp,
        wrong: k == 0 ? [pd ~/ 2, 2 * pd, pd + 2, pd - 2] : [2 * amp, amp ~/ 2, amp + 10, amp - 10],
        fill: k == 0 ? 2 : 10,
        unit: k == 0 ? '일' : 'm/s',
        bubble: k == 0 ? '곡선이 **처음 모양으로 돌아오는 데** 걸린 시간이 주기예요. 봉우리 → 다음 봉우리를 재요.' : '곡선의 가장 높은 곳이 최댓값이에요. 가로 점선이 가리키는 세로축 눈금을 읽어요.',
        steps: k == 0
            ? ['첫 봉우리 ${_n(pd / 4)} 일, 다음 봉우리 ${_n(5 * pd / 4)} 일', '주기 = 다음 봉우리 − 첫 봉우리', '주기 = **$pd 일**  → 정답']
            : ['가장 높은 점이 가리키는 세로축 눈금 읽기', '가로 점선이 $amp 를 가리킴', '최댓값 = **$amp m/s**  → 정답'],
        trap: k == 0 ? '봉우리에서 **골짜기**까지는 주기의 절반이에요. 봉우리 → 봉우리를 재야 해요.' : '봉우리에서 골짜기까지의 차(2배)가 아니라 **0 에서 봉우리까지**가 최댓값이에요.',
      );
    })),
    StepSpec(title: '은하의 거리와 후퇴 속도', kind: '은하 표', icon: Icons.table_chart_rounded, hint: '허블 법칙 v = H × d : 속도 ÷ 거리는 모든 은하에서 같아요.', dialogue: [
      dataExplain(
        [_galTable(70, 40, 160, 0, sol: true), _galGraph(70, 40, 160)],
        explain: '허블은 먼 은하일수록 **더 빠르게 멀어진다**는 사실을 발견했어요. 풍선 위의 점들처럼, 거리가 2배이면 후퇴 속도도 2배, 3배이면 3배가 되는 **정비례** 관계예요. 식으로는 v = H × d 이고, H 를 **허블 상수**라고 불러요. 표의 은하 A 에서 속도 ÷ 거리를 계산하면 H 가 나오고, 이 값은 다른 은하에도 **똑같이** 적용돼요. 그래서 은하 B 의 속도는 H 에 B 의 거리를 곱하면 구할 수 있어요. H 의 역수(1 ÷ H)는 우주의 나이를 짐작하게 해 줘요.',
        explainShort: 'v = H × d. 속도 ÷ 거리(H)는 모든 은하에서 같아서, A 로 H 를 구하면 B 에 적용할 수 있어요.',
        key: ['v = H × d', 'H = 속도 ÷ 거리 (모든 은하 같음)'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_galTable(70, 40, 160, 0, sol: true), _galGraph(70, 40, 160)],
        ask: '은하 B 가 은하 A 보다 거리가 **2배** 멀다면, B 의 후퇴 속도는 A 의 몇 배일까요?',
        askShort: 'B 의 거리가 A 의 2배이면 속도는?',
        opts: [
          q('같다', '허블 법칙에서 속도는 거리에 **비례**해요. 거리가 달라지면 속도도 달라져야 해요.', s: '속도는 거리에 비례해요'),
          q('2배', '정답! v = H × d 에서 H 가 같으니 거리가 2배이면 속도도 **2배**가 돼요. 거리와 속도는 정비례하기 때문이에요.', ok: true),
          q('4배', '4배는 속도가 거리의 **제곱**에 비례할 때의 값이에요. 허블 법칙에서는 거리의 1제곱에 비례해요.', s: '제곱이 아니라 정비례예요'),
          q('절반', '멀리 있는 은하일수록 더 **빠르게** 멀어져요. 거리가 늘면 속도도 늘어나야 해요.', s: '멀수록 더 빨라요'),
        ],
      ),
    ], rule: rule([R('H', 50, 100, 10), R('d1', 20, 60, 20), R('d2', 80, 240, 40), R('k', 0, 1)], {'H': 70, 'd1': 40, 'd2': 160, 'k': 0}, (p) {
      final h = p['H']!, d1 = p['d1']!, d2 = p['d2']!, k = p['k']!;
      final v1 = h * d1, v2 = h * d2;
      return pi(
        stem: k == 0
            ? '표는 외부 은하 A, B 의 거리와 후퇴 속도이다. 허블 법칙이 성립할 때 **은하 B 의 후퇴 속도(km/s)**는?'
            : '표는 외부 은하 A, B 의 거리와 후퇴 속도이다. 허블 법칙이 성립할 때 **은하 B 까지의 거리(Mpc)**는?',
        q: [_galTable(h, d1, d2, k)],
        sol: [_galTable(h, d1, d2, k, sol: true), _galGraph(h, d1, d2)],
        correct: k == 0 ? v2 : d2,
        wrong: k == 0 ? [h * (d2 - d1), h * (d2 + d1), v1 + d2, 2 * v2] : [d2 - d1, d2 + d1, d2 ~/ 2, 2 * d2],
        fill: k == 0 ? h : 40,
        unit: k == 0 ? 'km/s' : 'Mpc',
        bubble: '먼저 은하 A 로 **허블 상수 H = 속도 ÷ 거리** 를 구하고, 같은 H 를 B 에 적용해요.',
        steps: k == 0
            ? ['A : $v1 ÷ $d1 = $h  (허블 상수)', 'B : v = H × d = $h × $d2', '속도 = **$v2 km/s**  → 정답']
            : ['A : $v1 ÷ $d1 = $h  (허블 상수)', 'B : d = v ÷ H = $v2 ÷ $h', '거리 = **$d2 Mpc**  → 정답'],
        trap: '거리가 달라도 **속도 ÷ 거리는 모든 은하에서 같아요**. 거리의 차나 합으로 계산하면 틀려요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '우주의 구성과 가속 팽창',
  deepHint: '우리가 아는 보통 물질은 우주의 일부일 뿐이에요. 암흑 물질과 암흑 에너지가 우주를 좌우해요.',
  deep: [
    deepScreen(
      const [BarSpec([BarItem('보통 물질', 5, color: kBlue), BarItem('암흑 물질', 27, color: kPurple), BarItem('암흑 에너지', 68, color: kOrange)], yMax: 80, yStep: 20, yTitle: '우주 구성 (%)', caption: '현재 우주의 에너지 구성 (대략)')],
      say: '별과 은하를 이루는 **보통 물질**은 우주의 약 5 % 뿐이에요. 약 27 % 는 빛을 내지 않지만 중력으로 은하를 붙잡는 **암흑 물질**, 약 68 % 는 우주 팽창을 **가속**시키는 **암흑 에너지**로 추정돼요. 먼 초신성 관측에서 우주 팽창이 점점 빨라지고 있음이 밝혀졌어요.',
      formula: [ln('암흑 에너지 → 우주 가속 팽창', size: 26, bold: true, center: true, color: dTeal)],
      check: [ln('확인  암흑 물질은 중력으로 은하를 붙잡아 줘요', size: 19)],
      tone: kTeal,
      subject: '지구과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '거리-후퇴 속도 · 허블 법칙',
    stem: '그림은 외부 은하 A ~ C 의 거리와 후퇴 속도를 나타낸 것이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [_hubbleMock()],
    sol: [_hubbleMock(sol: true)],
    boxes: [
      bx('A 의 후퇴 속도는 B 의 후퇴 속도의 2배이다.', false, 'A 는 7 천 km/s, B 는 14 천 km/s 이므로 **B 가 A 의 2배**예요. A 가 B 의 2배라는 말은 거꾸로예요.'),
      bx('허블 상수(속도 ÷ 거리)는 세 은하에서 모두 같다.', true, '세 점이 원점을 지나는 한 직선 위에 있어요. 속도 ÷ 거리가 **모두 같다**는 뜻이에요.'),
      bx('C 의 스펙트럼 흡수선은 정지해 있을 때보다 긴 파장 쪽으로 이동해 있다.', true, 'C 는 멀어지고 있으므로 파장이 **길어지는 적색 편이**가 나타나요.'),
    ],
    bubble: '점들이 **원점을 지나는 직선** 위에 있으면 속도 ÷ 거리가 같아요. 멀어지는 천체는 적색 편이예요.',
    trap: '속도는 B 가 A 보다 **커요**. 누가 몇 배인지 방향을 헷갈리지 않게 확인해요.',
  ),
  multi(
    title: '그래프 + 표 · 식 현상으로 구한 행성 반지름',
    stem: '그래프는 중심별 X 앞을 행성이 지날 때 관측한 상대 밝기이고, 표는 X 의 반지름이다. **이 행성의 반지름은 지구 반지름의 몇 배**인가? (밝기 감소량은 별 단면적에 대한 행성 단면적의 비이다.)',
    q: [
      _transit(1),
      const TableSpec([['중심별', '반지름 (지구 = 1)'], ['X', '100']], colFlex: [1, 2]),
    ],
    sol: [
      _transit(1, sol: true),
      const TableSpec([['중심별', '반지름 (지구 = 1)'], ['X', '100']], colFlex: [1, 2], hiRows: {1: kTeal}),
    ],
    choices: const ['1 배', '5 배', '10 배', '50 배', '100 배'],
    answer: 2,
    bubble: '밝기 감소량은 **면적비**이므로 반지름비는 그 **제곱근**이에요.',
    steps: ['그래프에서 밝기 감소 = 100 − 99 = 1 %', '면적비 1 % = 0.01 이므로 반지름비 = 0.1', '행성 반지름 = 100 × 0.1 = **10 배**  → 정답'],
    trap: '1 배는 감소량 1 % 를 반지름비로 착각한 값이에요. 가린 면적비는 반지름비의 **제곱**이에요.',
  ),
];
