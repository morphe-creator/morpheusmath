// 단원 원고: 역학과 에너지 · 일과 역학적 에너지 보존 · 용수철과 빗면 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(용수철 F-x 그래프 → 빗면 최고 높이 · 마찰 구간 에너지 막대) → ③ 실전 → ④ 확장(용수철 진자 단진동)
import '../units/kit.dart';

const _fill = Color(0x333557D6);

/// 용수철 F-x 그래프: x 만큼 압축했을 때 힘 f
GraphSpec _fx(int f, int x, {bool sol = false}) {
  final step = f <= 100 ? 20 : 40;
  return GraphSpec(
    tMax: 3,
    vMax: f + step.toDouble(),
    tTicks: const [1, 2],
    vTicks: [for (var v = step; v <= f; v += step) v.toDouble()],
    tTitle: 'x (m)',
    vTitle: 'F (N)',
    grid: sol,
    shapes: [
      if (sol) GPoly([(0, 0), (x.toDouble(), f.toDouble()), (x.toDouble(), 0)], _fill),
      GLine([(0, 0), (x.toDouble(), f.toDouble())], kBlue, w: 3.6),
      GDots([(x.toDouble(), f.toDouble())], kBlue),
    ],
    labels: sol ? [GLabel(x * 0.62, f * 0.28, '넓이 = ${f * x ~/ 2} J', color: dBlue, boxed: true, size: 15)] : const [],
    caption: '용수철을 압축하는 힘과 압축 거리',
  );
}

TableSpec _mass(int mass, {int? h}) => TableSpec([
      const ['물체 질량 (kg)', '빗면 · 수평면', '최고 높이 (m)'],
      ['$mass', '마찰 없음', h == null ? '?' : '$h'],
    ], colFlex: const [1, 1, 1], hiRows: h == null ? const {} : const {1: kGreen}, caption: r'$g = 10$ $\text{m/s}^{2}$');

BarSpec _ke(int ep, int eq, {bool sol = false}) => BarSpec([
      BarItem('P 점 운동 에너지', ep.toDouble(), color: kBlue),
      BarItem('Q 점 운동 에너지', eq.toDouble(), color: kOrange),
    ], yMax: ep + 100.0, yStep: 100, yTitle: '에너지 (J)', hi: sol ? const {0, 1} : const {}, caption: sol ? '차이 ${ep - eq} J = 마찰력이 한 일' : '마찰 구간 PQ 의 앞과 뒤');

TableSpec _rough(int s, {int? f}) => TableSpec([
      const ['마찰 구간 PQ 길이 (m)', '마찰력 (N)'],
      ['$s', f == null ? '?' : '$f'],
    ], colFlex: const [3, 2], hiRows: f == null ? const {} : const {1: kOrange}, caption: 'P → Q 수평 구간에서만 마찰');

GraphSpec _track({bool sol = false}) => GraphSpec(
      tMax: 13,
      vMax: 24,
      tStep: 1,
      vStep: 4,
      tTicks: const [4, 8, 12],
      vTicks: const [4, 8, 12, 16, 20],
      tTitle: 'x (m)',
      vTitle: '높이 (m)',
      grid: sol,
      shapes: [
        const GLine([(0, 20), (4, 0), (8, 0), (12, 24)], kBlue, w: 3.4),
        const GDots([(0, 20)], kBlue),
        if (sol) const GLine([(4, 0), (8, 0)], kOrange, w: 5),
        if (sol) const GLine([(0, 16), (10.67, 16)], kGreen, w: 2.4, dashed: true),
      ],
      labels: sol ? const [GLabel(6, 2, '마찰 구간', color: dOrange, size: 14), GLabel(10.67, 16, '16 m', color: dGreen, size: 15, anchor: Alignment.centerLeft, nudge: Offset(8, 0))] : const [],
      caption: '물체가 지나는 길의 모양',
    );

final workEnergyUnit = UnitSpec(
  area: SciArea.mechanics,
  badge: '역학-04',
  title: '일과 역학적 에너지 보존 · 용수철과 빗면',
  conceptTitle: '개념 · 일-에너지 정리 · 역학적 에너지 보존',
  conceptHint: '일이 에너지를 바꾸는 과정, 중력 · 탄성 퍼텐셜 에너지와 운동 에너지 사이의 전환을 익혀요.',
  deepLabel: '역학과 에너지 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.attractions_rounded, '롤러코스터\n높이 → 속력'), (Icons.downhill_skiing_rounded, '스키 점프\n내려오며 빨라짐'), (Icons.sports_gymnastics_rounded, '트램펄린\n탄성 에너지')], caption: '에너지는 모습만 바뀌어요')],
      explain: '롤러코스터는 처음 꼭대기까지만 끌어 올리면 그다음엔 모터 없이도 달려요. 높은 곳의 **중력 퍼텐셜 에너지**가 내려가며 **운동 에너지**로 바뀌고, 올라가면 다시 퍼텐셜 에너지로 돌아오기 때문이에요. 마찰이 없으면 둘을 더한 **역학적 에너지**는 처음 값 그대로예요.',
      explainShort: '퍼텐셜 에너지 ⇄ 운동 에너지. 마찰이 없으면 합(**역학적 에너지**)이 일정해요.',
      say: '질량 2 kg 인 공이 높이 5 m 에서 마찰 없는 미끄럼틀을 내려와요. 바닥에서 공의 운동 에너지는 몇 J 일까요? (${m('g = 10')} ${m(r'\text{m/s}^{2}')})',
      sayShort: '2 kg 공이 5 m 내려오면 바닥에서 운동 에너지는?',
      reply: '2 × 10 × 5 = 100 J 이에요',
      then: '맞아요! 줄어든 퍼텐셜 에너지 100 J 이 모두 운동 에너지가 됐어요. 이제 일과 용수철 에너지까지 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      [_fx(100, 2, sol: true)],
      intro: '힘이 물체를 움직이면 **일**을 하고, 그만큼 에너지가 바뀌어요.',
      points: ['일 ${m('W = Fs')} : 힘 방향으로 이동한 거리만큼', '알짜힘이 한 일 = **운동 에너지 변화량** (일-에너지 정리)', '중력 퍼텐셜 에너지 ${m('E_{p} = mgh')}', '탄성 퍼텐셜 에너지 ${m(r'E_{p} = \frac{1}{2}kx^{2}')} = F-x 그래프 **넓이**'],
      tone: kBlue,
    ),
    learnScreen(
      const [TableSpec([
        ['위치', '운동 E (J)', '퍼텐셜 E (J)', '합 (J)'],
        ['꼭대기 5 m', '0', '100', '100'],
        ['중간 3 m', '40', '60', '100'],
        ['바닥 0 m', '100', '0', '100'],
      ], colFlex: [4, 3, 3, 3], hiRows: {}, caption: '2 kg 공이 5 m 에서 내려올 때 (마찰 없음)')],
      intro: '어느 위치에서든 운동 + 퍼텐셜 에너지의 **합은 일정**해요.',
      points: ['내려간 높이만큼 퍼텐셜 에너지 → 운동 에너지', '빗면 기울기와 상관없이 **높이 차**만으로 속력이 정해져요', '마찰이 있으면 줄어든 역학적 에너지만큼 **열**이 생겨요', '용수철을 누르면 운동 에너지 → **탄성 퍼텐셜 에너지**'],
      tone: kBlue,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.compress_rounded, '용수철 상수 100 N/m\n1 m 압축'), (Icons.sports_baseball_rounded, '질량 1 kg 공\n발사 속력은?')], caption: '마찰 없는 수평면')],
      ask: '용수철 상수 **100 N/m** 인 용수철을 **1 m** 압축했다가 놓아 질량 1 kg 공을 쏘면, 공의 속력은 몇 m/s 일까요?',
      reply: '탄성 에너지 50 J = 운동 에너지라 10 m/s 예요',
      confirm: '정답! ${m(r'\frac{1}{2}')} × 100 × 1 = 50 J 이 모두 운동 에너지 ${m(r'\frac{1}{2}')} × 1 × ${m('v^{2}')} 로 바뀌어 ${m('v^{2}')} = 100, v = 10 m/s 예요.',
      summary: r'$W = \Delta E_{k}$ · $mgh$ · $\frac{1}{2}kx^{2}$ · 합 일정',
    ),
  ],
  steps: [
    StepSpec(title: '용수철 에너지로 빗면 오르기', kind: 'F-x 그래프 + 표', icon: Icons.compress_rounded, hint: 'F-x 그래프의 넓이로 탄성 에너지를 구하고, 그 에너지로 올라갈 높이를 구해요.', dialogue: [
      dataExplain(
        [_fx(100, 2, sol: true), _mass(1, h: 10)],
        explain: '새총 고무줄을 많이 당길수록 돌이 멀리 날아가죠? 용수철을 누를 때 해 준 일은 **탄성 퍼텐셜 에너지**로 저장되고, F-x 그래프에서 그 일은 그래프 아래 **삼각형 넓이**예요. 그래프에서 2 m 압축할 때 힘이 100 N 이니 저장된 에너지는 ${m(r'\frac{1}{2}')} × 2 × 100 = **100 J** 이에요. 놓으면 이 에너지가 운동 에너지가 됐다가 빗면을 오르며 중력 퍼텐셜 에너지로 바뀌어요. 마찰이 없으니 1 × 10 × h = 100 에서 최고 높이는 **10 m** 예요.',
        explainShort: '탄성 에너지 = F-x **넓이** = ${m(r'\frac{1}{2}')} × 2 × 100 = 100 J → 1 × 10 × h = 100 → h = **10 m**.',
        key: ['탄성 에너지 = F-x 그래프 넓이', r'$\frac{1}{2}Fx = mgh$'],
      ),
      dataCheck(
        [_fx(100, 2, sol: true), _mass(1, h: 10)],
        ask: '같은 용수철로 질량 **2 kg** 인 물체를 쏘아 올리면, 마찰 없는 빗면에서 최고 몇 m 까지 올라갈까요?',
        askShort: '같은 용수철, 2 kg 물체의 최고 높이는?',
        opts: [
          q('5 m', '정답! 저장된 에너지는 그대로 100 J 이고 2 × 10 × h = 100 에서 h = 5 m 예요. 질량이 2배면 같은 에너지로 **절반 높이**까지 올라가요.', ok: true),
          q('10 m', '10 m 는 1 kg 일 때예요. 무거운 물체는 같은 에너지로 덜 올라가요.', s: '1 kg 일 때 값'),
          q('20 m', '20 m 는 질량이 커질수록 더 올라간다고 본 값이에요. 퍼텐셜 에너지 mgh 에서 m 이 커지면 h 는 작아져요.', s: '거꾸로 계산했어요'),
        ],
      ),
    ], rule: rule([R('f', 20, 200, 20), R('x', 1, 2), R('mass', 1, 2)], {'f': 120, 'x': 2, 'mass': 2}, valid: (p) => p['f']! * p['x']! % (20 * p['mass']!) == 0, (p) {
      final f = p['f']!, x = p['x']!, mass = p['mass']!, e = f * x ~/ 2, h = e ~/ (10 * mass);
      return pi(
        stem: '그래프는 용수철을 압축할 때 용수철에 작용한 힘의 크기를 압축 거리에 따라 나타낸 것이다. 용수철을 $x m 압축했다가 놓았더니 표의 물체가 마찰 없는 수평면과 빗면을 따라 올라갔다. **물체가 올라간 최고 높이**는?',
        q: [_fx(f, x), _mass(mass)],
        sol: [_fx(f, x, sol: true), _mass(mass, h: h)],
        correct: h,
        wrong: [h * 2, if (f * x % (10 * mass) == 0 && f * x ~/ (10 * mass) != h * 2) f * x ~/ (10 * mass), if (h % 2 == 0) h ~/ 2, h + mass, f ~/ 10],
        unit: 'm',
        bubble: 'F-x 그래프 **넓이**가 저장된 에너지예요. 그 에너지가 모두 ${m('mgh')} 가 돼요.',
        steps: ['탄성 에너지 = ${m(r'\frac{1}{2}')} × $x × $f = $e J', '$mass × 10 × h = $e', '최고 높이 h = **$h m**  → 정답'],
        trap: '넓이를 구할 때 ${m(r'\frac{1}{2}')} 을 빼먹으면 에너지가 2배(${f * x} J)가 돼 높이도 2배로 틀려요.',
      );
    })),
    StepSpec(title: '마찰 구간과 일-에너지 정리', kind: '에너지 막대 그래프 + 표', icon: Icons.bar_chart_rounded, hint: '마찰 구간 앞뒤 운동 에너지 차이가 마찰력이 한 일이에요. 구간 길이로 나눠 마찰력을 구해요.', dialogue: [
      dataExplain(
        [_ke(300, 260, sol: true), _rough(4, f: 10)],
        explain: '아스팔트 위를 달리던 자전거가 모래밭을 지나면 확 느려지죠? 마찰력은 운동 방향과 **반대**로 일을 해서 운동 에너지를 열로 바꿔 버려요. 이것이 **일-에너지 정리**예요: 물체가 받은 일(여기서는 마찰력이 한 음(−)의 일) = 운동 에너지 변화량. 막대에서 P 점은 300 J, Q 점은 260 J 이니 마찰 구간에서 **40 J** 이 줄었어요. 마찰력 × 거리 = 40 J 이고 구간이 4 m 이니 마찰력은 40 ÷ 4 = **10 N** 이에요.',
        explainShort: '줄어든 운동 에너지 300 − 260 = **40 J** = 마찰력 × 4 m → 마찰력 **10 N**.',
        key: ['마찰력이 한 일 = 운동 에너지 감소량', '마찰력 = 감소량 ÷ 구간 길이'],
        tone: kOrange,
        keyColor: dOrange,
      ),
      dataCheck(
        [_ke(300, 260, sol: true), _rough(4, f: 10)],
        ask: '같은 물체가 같은 마찰력을 받으며 마찰 구간을 **두 번** 더 지나면(총 3번), 처음 300 J 이던 운동 에너지는 몇 J 이 될까요?',
        askShort: '마찰 구간을 모두 3번 지나면 운동 에너지는?',
        opts: [
          q('140 J', '140 J 은 매번 40 J 보다 많이 잃는다고 본 값이에요. 같은 구간 · 같은 마찰력이면 잃는 양도 같아요.', s: '잃는 양은 매번 같아요'),
          q('180 J', '정답! 한 번 지날 때마다 10 × 4 = 40 J 씩, 3번이면 120 J 을 잃어 300 − 120 = 180 J 이에요. 마찰력이 한 일은 **지나간 거리**에 비례해요.', ok: true),
          q('220 J', '220 J 은 두 번만 지난 값이에요. 처음 한 번 + 두 번 더 = 모두 3번이에요.', s: '모두 3번이에요'),
          q('260 J', '260 J 은 한 번 지난 뒤의 값이에요. 지날 때마다 에너지가 더 줄어요.', s: '한 번 지난 값'),
        ],
      ),
    ], rule: rule([R('ep', 100, 400, 100), R('loss', 20, 80, 20), R('s', 2, 5)], {'ep': 300, 'loss': 60, 's': 3}, valid: (p) => p['s'] != 3 || p['loss'] == 60, (p) {
      final ep = p['ep']!, loss = p['loss']!, s = p['s']!, eq = ep - loss, f = loss ~/ s;
      return pi(
        stem: '그래프는 마찰이 있는 수평 구간 PQ 를 지나는 물체의 P 점과 Q 점에서의 운동 에너지이고, 표는 구간 PQ 의 길이이다. **구간 PQ 에서 물체에 작용한 마찰력의 크기**는?',
        q: [_ke(ep, eq), _rough(s)],
        sol: [_ke(ep, eq, sol: true), _rough(s, f: f)],
        correct: f,
        wrong: [loss, if (eq % s == 0) eq ~/ s, f * 2, loss * s, f + s],
        fill: f >= 10 ? 5 : 1,
        unit: 'N',
        bubble: '두 막대의 **차이**가 마찰력이 한 일이에요. 구간 길이로 나눠요.',
        steps: ['줄어든 운동 에너지 = $ep − $eq = $loss J', '마찰력 × $s m = $loss J', '마찰력 = $loss ÷ $s = **$f N**  → 정답'],
        trap: '$loss 은 마찰력이 한 **일(J)** 이에요. 길이 $s m 로 나눠야 힘(N)이 돼요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '용수철 진자와 단진동',
  deepHint: '마찰 없는 용수철 진자에서는 탄성 에너지와 운동 에너지가 끊임없이 바뀌며 진동해요.',
  deep: [
    deepScreen(
      const [TableSpec([
        ['위치', '탄성 E', '운동 E'],
        ['양 끝 (x = A)', '최대', '0'],
        ['가운데 (x = 0)', '0', '최대'],
      ], colFlex: [4, 3, 3], hiRows: {2: kPurple}, caption: '용수철 진자의 에너지')],
      say: '용수철에 매단 물체는 양 끝에서 멈추고 가운데서 가장 빨라요. 양 끝의 **탄성 에너지**가 가운데에서 모두 **운동 에너지**가 되기 때문이에요.',
      formula: [ln('단진동의 최대 속력', size: 19, color: kGrey, bold: true), ln(r'$\frac{1}{2}kA^{2} = \frac{1}{2}mv_{\text{max}}^{2}$', size: 28, bold: true, center: true, color: dPurple)],
      check: [ln('확인  k = 100 N/m, A = 1 m, m = 1 kg', size: 19), ln(r'50 J = $\frac{1}{2}$ × 1 × $v^{2}$ → 최대 속력 10 m/s', size: 20)],
      subject: '역학과 에너지',
    ),
  ],
);

// ───────── 실전(모의고사 참고 심화) ─────────
final _mock = [
  combo(
    title: '그래프 + 표 · 용수철 · 빗면 에너지 전환',
    stem: '그래프는 용수철을 압축하는 힘을 압축 거리에 따라 나타낸 것이다. 용수철을 1 m 압축했다 놓았더니 표의 물체가 마찰 없는 면을 따라 빗면을 올라갔다. 옳은 것만을 <보기>에서 있는 대로 고른 것은? (단, ${m('g = 10')} ${m(r'\text{m/s}^{2}')})',
    q: [
      const GraphSpec(tMax: 2, vMax: 240, tStep: 1, vStep: 40, tTicks: [1], vTicks: [40, 80, 120, 160, 200], tTitle: 'x (m)', vTitle: 'F (N)', shapes: [GLine([(0, 0), (1, 200)], kBlue, w: 3.6), GDots([(1, 200)], kBlue)]),
      const TableSpec([['물체 질량', '압축 거리', '마찰'], ['2 kg', '1 m', '없음']], colFlex: [1, 1, 1]),
    ],
    sol: [
      const GraphSpec(tMax: 2, vMax: 240, tStep: 1, vStep: 40, grid: true, tTicks: [1], vTicks: [40, 80, 120, 160, 200], tTitle: 'x (m)', vTitle: 'F (N)', shapes: [GPoly([(0, 0), (1, 200), (1, 0)], _fill), GLine([(0, 0), (1, 200)], kBlue, w: 3.6), GDots([(1, 200)], kBlue)], labels: [GLabel(0.65, 50, '100 J', color: dBlue, boxed: true, size: 15)]),
      const TableSpec([['높이 (m)', '퍼텐셜 E (J)', '운동 E (J)'], ['0', '0', '100'], ['1', '20', '80'], ['5', '100', '0']], colFlex: [1, 1, 1], hiRows: {2: kGreen, 3: kBlue}),
    ],
    boxes: [
      bx('용수철이 물체에 한 일은 100 J 이다.', true, 'F-x 넓이 = ${m(r'\frac{1}{2}')} × 1 × 200 = 100 J 이에요.'),
      bx('물체가 올라가는 최고 높이는 5 m 이다.', true, '2 × 10 × h = 100 → h = 5 m 예요.'),
      bx('압축 거리를 2배로 하면 최고 높이도 2배가 된다.', false, '탄성 에너지는 ${m(r'\frac{1}{2}kx^{2}')} 이라 압축 거리 2배면 에너지 · 높이 모두 **4배**예요.'),
    ],
    bubble: '용수철 에너지 → 운동 에너지 → 중력 퍼텐셜 에너지로 **차례로 바뀌는 양이 같다**는 것만 붙잡아요.',
    trap: 'F-x 그래프가 직선이라 압축 거리와 에너지도 비례할 것 같지만, 넓이는 **삼각형**이라 거리의 제곱에 비례해요.',
  ),
  multi(
    title: '그래프 + 표 · 마찰 구간을 지난 뒤 최고 높이',
    stem: '그래프는 물체가 지나는 길의 높이이다. 표의 물체를 x = 0 에서 가만히 놓았더니 마찰 구간(x = 4 m ~ 8 m)을 지나 오른쪽 빗면을 올라갔다. **오른쪽 빗면에서 올라간 최고 높이**는? (단, 마찰 구간 밖의 마찰은 무시한다.)',
    q: [
      _track(),
      const TableSpec([['물체 질량', '마찰 구간 길이', '마찰력'], ['1 kg', '4 m', '10 N']], colFlex: [1, 1, 1]),
    ],
    sol: [
      _track(sol: true),
      const TableSpec([['물체 질량', '마찰 구간 길이', '마찰력'], ['1 kg', '4 m', '10 N']], colFlex: [1, 1, 1], hiRows: {1: kOrange}),
    ],
    choices: const ['4 m', '12 m', '16 m', '18 m', '20 m'],
    answer: 2,
    bubble: '처음 퍼텐셜 에너지에서 **마찰로 잃은 에너지**를 빼고, 남은 에너지로 높이를 구해요.',
    steps: ['처음 에너지 = 1 × 10 × 20 = 200 J', '마찰로 잃은 에너지 = 10 × 4 = 40 J → 남은 160 J', '1 × 10 × h = 160 → h = **16 m**  → 정답'],
    trap: '그래프의 오른쪽 빗면 끝(24 m)이나 처음 높이(20 m)를 고르면 안 돼요. 마찰 구간에서 **40 J** 을 잃었어요.',
  ),
];
