// 단원 원고: 생명과학Ⅰ · 우리 몸의 방어 작용 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(비특이적 · 특이적 방어, 1차 · 2차 면역 반응, ABO 혈액형) → ② Step(항체 농도 그래프 · 응집 반응 표) → ③ 실전 → ④ 확장(백신)
import 'kit.dart';

/// 항체 농도 그래프: 1차 최고 p1, 2차 최고 p2, 2차 주사일 d, 2차 반응 지연 lag (일)
GraphSpec _ab(int p1, int p2, int d, {int lag = 7, bool sol = false, bool newY = false}) {
  final base = p1 * .25;
  return GraphSpec(
    tMax: 70,
    vMax: 14,
    tStep: 7,
    vStep: 2,
    grid: sol,
    tTicks: [14, d.toDouble(), (d + lag).toDouble()],
    vTicks: [p1.toDouble(), p2.toDouble()],
    vTitle: '항체 농도 (상댓값)',
    tTitle: '시간 (일)',
    shapes: [
      GLine([(0, 0), (6, 0), (10, p1 * .6), (14, p1.toDouble()), (20, p1 * .5), (d.toDouble(), base), (d + lag * .4, p2 * .5), (d + lag.toDouble(), p2.toDouble()), (70, p2 * .7)], kGreen, w: 3.6),
      if (newY) GLine([(d.toDouble(), 0), (d + 6.0, 0), (d + 10.0, p1 * .6), (d + 14.0, p1.toDouble()), (70, p1 * .5)], kOrange, w: 3.6),
      if (sol) GLine([(d.toDouble(), 0), (d.toDouble(), 14)], kGrey, w: 1.6, dashed: true),
    ],
    labels: sol
        ? [
            GLabel(14, p1 + 1.3, '1차', color: kBlue, boxed: true, size: 13),
            GLabel(d + lag.toDouble(), (p2 + 1.3).clamp(0, 13.2).toDouble(), '2차', color: kRed, boxed: true, size: 13),
          ]
        : const [],
    caption: newY ? '0일 : 항원 X 주사, 2차 주사일 : X 와 Y 주사' : '0일과 2차 주사일에 같은 항원 X 를 주사',
  );
}

/// 집단의 ABO 응집 결과: 전체 tot, A형 a, B형 b, AB형 ab
TableSpec _agg(int tot, int a, int b, int ab, {bool sol = false}) => TableSpec([
      const ['구분', '사람 수 (명)'],
      ['전체', '$tot'],
      ['항 A 혈청에 응집', '${a + ab}'],
      ['항 B 혈청에 응집', '${b + ab}'],
      ['두 혈청 모두 응집', '$ab'],
      if (sol) ['두 혈청 모두 응집 안 함 (O형)', '${tot - a - b - ab}'],
    ], colFlex: const [7, 4], hiRows: sol ? const {5: kGreen} : const {}, caption: '어떤 집단의 ABO 혈액형 응집 반응');

BarSpec _types(int tot, int a, int b, int ab, {Set<int> hi = const {}}) => BarSpec([
      BarItem('A형', a.toDouble(), color: kRed),
      BarItem('B형', b.toDouble(), color: kBlue),
      BarItem('AB형', ab.toDouble(), color: kPurple),
      BarItem('O형', (tot - a - b - ab).toDouble(), color: kGreen),
    ], yMax: 60, yStep: 10, yTitle: '사람 수 (명)', hi: hi, caption: '혈액형별 사람 수');

final immunityUnit = UnitSpec(
  area: SciArea.life,
  badge: '생명1-04',
  title: '우리 몸의 방어 작용',
  conceptTitle: '개념 · 몸을 지키는 방어선',
  conceptHint: '피부 · 식세포의 비특이적 방어와 림프구의 특이적 방어, 기억 세포가 만드는 2차 면역 반응을 익혀요.',
  deepLabel: '생명과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.fort_rounded, '성벽 · 경비병\n누구든 막음'), (Icons.badge_rounded, '수배 전단\n특정 범인만 추적'), (Icons.vaccines_rounded, '예방 접종\n범인 얼굴을 미리 기억')], caption: '두 단계의 방어')],
      explain: '성을 지킬 때는 먼저 **성벽과 경비병**이 들어오는 누구든 막아요. 우리 몸의 피부, 점막, 식세포가 바로 이런 **비특이적 방어**예요. 그래도 뚫고 들어온 적에게는 **수배 전단**을 붙여 그 범인만 골라 잡는 **특이적 방어**가 일어나요. 림프구가 특정 항원에 꼭 맞는 **항체**를 만들고, 그 범인의 얼굴을 기억하는 **기억 세포**를 남겨요. 예방 접종은 이 기억을 미리 만들어 두는 방법이에요.',
      explainShort: '피부 · 식세포 = **비특이적**(누구든), 림프구 · 항체 = **특이적**(특정 항원만) + **기억 세포**.',
      say: '같은 병원체가 두 번째로 들어오면 왜 더 빨리 막아 낼 수 있을까요?',
      sayShort: '두 번째 침입을 더 빨리 막는 이유는?',
      reply: '기억 세포가 남아 있어서 바로 항체를 많이 만들어요',
      then: '정확해요! 그 차이를 항체 농도 그래프로 확인해 볼게요.',
    ),
    learnScreen(
      more: true,
      [_ab(2, 10, 35, sol: true)],
      intro: '특이적 방어는 **체액성 면역**(항체)과 **세포성 면역**(세포독성 T 림프구)으로 나뉘어요.',
      points: ['1차 반응 : 보조 T → B 림프구 → **형질 세포**가 항체 생성 (느리고 적음)', '이때 **기억 세포**가 함께 만들어져요', '2차 반응 : 기억 세포 → 형질 세포 (빠르고 많음)', '항원-항체 반응은 **특이적** : 한 항체는 한 항원에만'],
      tone: kGreen,
    ),
    learnScreen(
      [_agg(100, 30, 20, 10, sol: true), _types(100, 30, 20, 10, hi: const {3})],
      intro: 'ABO 혈액형은 적혈구 표면의 **응집원**과 혈장의 **응집소**로 정해요.',
      points: ['A형 : 응집원 A · 응집소 β', 'B형 : 응집원 B · 응집소 α', 'AB형 : 응집원 A, B · 응집소 없음', 'O형 : 응집원 없음 · 응집소 α, β → 항 A · 항 B 혈청 모두 응집 안 함'],
      tone: kGreen,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.bloodtype_rounded, '항 A 혈청 : 응집'), (Icons.bloodtype_outlined, '항 B 혈청 : 응집 안 함')], caption: '혈액형은?')],
      ask: '어떤 사람의 혈액이 항 A 혈청에만 응집했어요. 이 사람의 혈액형은 무엇일까요?',
      reply: '응집원 A 만 있으니 A형이에요',
      confirm: '정답! 항 A 혈청(응집소 α)에 엉긴다는 건 적혈구에 **응집원 A** 가 있다는 뜻이에요. 항 B 에는 안 엉기니 응집원 B 는 없어요.',
      summary: '1차 느림 · 2차 빠르고 많음 · 응집원 ↔ 응집소',
    ),
  ],
  steps: [
    StepSpec(title: '1차 · 2차 면역 반응', kind: '항체 농도 그래프', icon: Icons.show_chart_rounded, hint: '두 봉우리의 높이와, 주사 후 최고점까지 걸린 날 수를 비교해요.', dialogue: [
      dataExplain(
        [_ab(2, 10, 35, sol: true)],
        explain: '처음 만난 손님의 이름은 한참 걸려 외우지만, 두 번째엔 **바로** 알아보죠. 그래프의 첫 봉우리는 항원 X 를 처음 만난 **1차 반응**이라 14일이나 걸려 겨우 2 까지 올라가요. 35일에 같은 X 를 다시 넣자 이미 있던 **기억 세포**가 곧장 형질 세포로 바뀌어, 7일 만에 10 까지 치솟아요. 그래서 2차 반응은 1차보다 **5배** 많고 훨씬 빨라요. 세로축은 항체의 양, 가로축은 날짜라는 것을 먼저 확인하고 읽어야 해요.',
        explainShort: '1차 : 14일 만에 2. 2차 : 7일 만에 10 → **5배**, 더 빠름(기억 세포 덕분).',
        key: ['2차 = 빠르고 많음', '기억 세포 → 형질 세포'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_ab(2, 10, 35, sol: true)],
        ask: '35일에 X 대신 **처음 보는 항원 Y** 를 넣었다면, Y 에 대한 항체 농도는 어떻게 변할까요?',
        askShort: '35일에 새 항원 Y 를 넣으면?',
        opts: [
          q('7일 만에 10 까지 오른다', '그건 X 의 **기억 세포**가 있을 때의 2차 반응이에요. Y 에 대한 기억 세포는 아직 없어요.', s: 'Y 의 기억 세포는 없어요'),
          q('X 의 항체가 Y 도 막는다', '항원-항체 반응은 **특이적**이라 X 의 항체는 Y 에 결합하지 못해요.', s: '항체는 특이적이에요'),
          q('1차 반응처럼 천천히 조금 오른다', '정답! Y 는 처음 만난 항원이라 **1차 반응**이 일어나요. 약 14일에 걸쳐 2 정도까지만 천천히 올라가요. 기억은 항원마다 따로 만들어져요.', ok: true),
          q('항체가 전혀 생기지 않는다', '처음 보는 항원이어도 B 림프구가 활성화되어 **1차 반응**은 일어나요.', s: '1차 반응은 일어나요'),
        ],
      ),
    ], rule: rule([R('p1', 1, 2), R('k', 3, 6), R('d', 28, 42, 7), R('a', 0, 1)], {'p1': 2, 'k': 5, 'd': 35, 'a': 0}, (p) {
      final p1 = p['p1']!, k = p['k']!, d = p['d']!, a = p['a']!, p2 = p1 * k;
      final ans = a == 0 ? k : 7;
      return pi(
        stem: a == 0
            ? '그래프는 0일과 $d일에 같은 항원 X 를 주사했을 때 X 에 대한 항체 농도이다. 2차 반응의 최고 농도는 1차 반응의 **몇 배**인가?'
            : '그래프는 0일과 $d일에 같은 항원 X 를 주사했을 때 X 에 대한 항체 농도이다. 2차 주사 후 항체 농도가 **최고가 될 때까지 걸린 기간**은?',
        q: [_ab(p1, p2, d)],
        sol: [_ab(p1, p2, d, sol: true)],
        correct: ans,
        wrong: a == 0 ? [p2, p2 - p1, k + 1] : [14, d + 7, 21],
        fill: 1,
        min: a == 0 ? 2 : 1,
        unit: a == 0 ? '배' : '일',
        bubble: a == 0 ? '두 봉우리의 **최고 높이**를 세로축 눈금에서 읽어 나눠요.' : '2차 주사일($d일)부터 2차 봉우리까지 **날짜 차이**를 세요.',
        steps: a == 0 ? ['1차 최고 = $p1', '2차 최고 = $p2', '$p2 ÷ $p1 = **$k배**  → 정답'] : ['2차 주사 = $d일', '2차 최고 = ${d + 7}일', '${d + 7} − $d = **7일**  → 정답'],
        trap: a == 0 ? '$p2 은 2차 최고 **농도**예요. 몇 배인지는 1차 최고로 나눠야 해요.' : '14일은 **1차** 반응의 기간이에요. 2차는 기억 세포 덕분에 더 짧아요.',
      );
    })),
    StepSpec(title: 'ABO 혈액형과 응집 반응', kind: '응집 반응 표', icon: Icons.bloodtype_rounded, hint: '항 A 응집 = A형 + AB형, 항 B 응집 = B형 + AB형 을 이용해요.', dialogue: [
      dataExplain(
        [_agg(100, 30, 20, 10, sol: true), _types(100, 30, 20, 10, hi: const {3})],
        explain: '응집 반응표는 **두 개의 출석부**로 생각하면 쉬워요. 항 A 혈청 출석부에는 응집원 A 를 가진 A형과 AB형이 함께 이름을 올리고, 항 B 출석부에는 B형과 AB형이 올라요. 그래서 AB형 10명은 **두 출석부에 모두** 적혀 있어요. 항 A 응집 40명에서 AB형 10명을 빼면 A형은 30명, 항 B 응집 30명에서 빼면 B형은 20명이에요. 어느 출석부에도 없는 사람이 O형이니 100 − 30 − 20 − 10 = **40명**이에요.',
        explainShort: 'A형 = 40 − 10 = 30, B형 = 30 − 10 = 20, O형 = 100 − 30 − 20 − 10 = **40명**.',
        key: ['항 A 응집 = A형 + AB형', 'AB형은 두 번 세지 않기'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_agg(100, 30, 20, 10, sol: true), _types(100, 30, 20, 10, hi: const {3})],
        ask: '이 집단에서 **응집소 α 를 가진 사람**은 몇 명일까요?',
        askShort: '응집소 α 를 가진 사람 수는?',
        opts: [
          q('20명', '20명은 B형만 센 값이에요. O형도 응집소 α 와 β 를 **둘 다** 가져요.', s: 'O형도 α 를 가져요'),
          q('40명', '40명은 O형만 센 값이에요. B형도 응집소 α 를 가지고 있어요.', s: 'B형도 더해요'),
          q('60명', '정답! 응집소 α 는 응집원 A 가 **없는** 사람, 곧 B형(20)과 O형(40)이 가져요. 20 + 40 = **60명**이에요. A 가 있으면 α 가 없어야 자기 피가 엉기지 않아요.', ok: true),
          q('70명', '70명은 A형까지 더한 값이에요. A형은 응집원 A 가 있어 응집소 α 를 가질 수 **없어요**.', s: 'A형은 α 가 없어요'),
        ],
      ),
    ], rule: rule([R('ab', 5, 10, 5), R('a', 20, 40, 10), R('b', 15, 25, 10), R('t', 0, 2)], {'ab': 10, 'a': 30, 'b': 15, 't': 2}, (p) {
      final ab = p['ab']!, a = p['a']!, b = p['b']!, t = p['t']!;
      const tot = 100;
      final o = tot - a - b - ab;
      final ans = [a, b, o][t];
      final name = ['A형', 'B형', 'O형'][t];
      return pi(
        stem: '표는 100명으로 이루어진 집단의 ABO 혈액형 응집 반응 결과이다. 이 집단에서 **$name 인 사람 수**는?',
        q: [_agg(tot, a, b, ab)],
        sol: [_agg(tot, a, b, ab, sol: true), _types(tot, a, b, ab, hi: {t == 2 ? 3 : t})],
        correct: ans,
        wrong: t == 2 ? [o + ab, tot - (a + ab) - (b + ab), o - 5] : [ans + ab, ab, ans - ab],
        fill: 5,
        min: 5,
        unit: '명',
        bubble: '**AB형**(두 혈청 모두 응집)을 먼저 빼서 A형 · B형을 구하고, 나머지가 O형이에요.',
        steps: ['A형 = ${a + ab} − $ab = $a', 'B형 = ${b + ab} − $ab = $b, O형 = 100 − $a − $b − $ab = $o', '$name = **$ans명**  → 정답'],
        trap: t == 2 ? 'AB형을 **두 번** 빼면 ${tot - (a + ab) - (b + ab)}명이 돼요. AB형은 한 번만 빼야 해요.' : '항 ${t == 0 ? 'A' : 'B'} 혈청에 응집한 ${ans + ab}명에는 **AB형**도 들어 있어요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '백신과 혈청 요법',
  deepHint: '백신은 기억 세포를 미리 만들고, 혈청 요법은 만들어진 항체를 바로 넣어 줘요.',
  deep: [
    deepScreen(
      const [TableSpec([['방법', '넣는 것', '효과'], ['백신', '약화된 항원', '기억 세포 생성 (예방)'], ['혈청 요법', '항체', '즉시 방어 (치료)']], colFlex: [3, 3, 5], caption: '능동 면역 vs 수동 면역')],
      say: '백신은 약하게 만든 항원으로 **1차 반응**을 미리 일으켜 기억 세포를 남겨요. 그래서 진짜 병원체가 오면 곧바로 2차 반응이 일어나요. 반면 뱀에 물렸을 때처럼 급할 때는 다른 동물이 만든 **항체(혈청)** 를 바로 넣어 줘요.',
      formula: [ln('예방 vs 치료', size: 19, color: kGrey, bold: true), ln('백신 → 기억 세포 → 2차 반응', size: 23, bold: true, center: true, color: dGreen), ln('혈청 → 항체 즉시 작용', size: 23, bold: true, center: true, color: dGreen)],
      check: [ln('확인  혈청 요법은 기억 세포를 남기지 않아요', size: 19)],
      tone: kGreen,
      subject: '생명과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '항체 그래프 · 항원 X 와 Y',
    stem: '그래프는 어떤 생쥐에 0일에 항원 X 를, 35일에 X 와 Y 를 함께 주사했을 때 X(초록)와 Y(주황)에 대한 항체 농도이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [_ab(2, 10, 35, newY: true)],
    sol: [
      _ab(2, 10, 35, newY: true, sol: true),
      const TableSpec([['항원', '35일 이후 반응'], ['X', '2차 (기억 세포)'], ['Y', '1차 (처음)']], colFlex: [1, 2], hiRows: {1: kGreen, 2: kOrange}),
    ],
    boxes: [
      bx('35일 이후 X 에 대한 반응에서 기억 세포가 형질 세포로 분화한다.', true, 'X 는 두 번째라 **기억 세포**가 빠르게 형질 세포로 바뀌어요.'),
      bx('35일 이후 Y 에 대한 항체 생성은 2차 면역 반응이다.', false, 'Y 는 처음 들어왔으니 **1차** 반응이에요. 그래서 느리고 적어요.'),
      bx('X 에 대한 항체는 Y 와 결합하지 않는다.', true, '항원-항체 반응은 **특이적**이에요.'),
    ],
    bubble: '같은 시점에 넣어도 **처음인지 두 번째인지**에 따라 반응이 달라요.',
    trap: '35일에 함께 주사했다고 해서 Y 도 2차 반응인 것은 아니에요. 기억 세포는 항원마다 따로예요.',
  ),
  multi(
    title: '표 + 막대 · 집단의 O형 수',
    stem: '표는 160명 집단의 응집 반응 결과이고, 막대는 이 집단의 AB형 사람 수이다. 이 집단에서 **O형인 사람 수**는?',
    q: [
      const TableSpec([['구분', '사람 수 (명)'], ['전체', '160'], ['항 A 혈청에 응집', '70'], ['항 B 혈청에 응집', '50']], colFlex: [7, 4]),
      const BarSpec([BarItem('AB형', 20, color: kPurple)], yMax: 30, yStep: 10, yTitle: '사람 수 (명)'),
    ],
    sol: [
      const TableSpec([['구분', '사람 수 (명)'], ['A형', '70 − 20 = 50'], ['B형', '50 − 20 = 30'], ['O형', '160 − 100 = 60']], colFlex: [4, 6], hiRows: {3: kGreen}),
      const BarSpec([BarItem('A형', 50, color: kRed), BarItem('B형', 30, color: kBlue), BarItem('AB형', 20, color: kPurple), BarItem('O형', 60, color: kGreen)], yMax: 70, yStep: 10, yTitle: '사람 수 (명)', hi: {3}),
    ],
    choices: const ['40명', '50명', '60명', '70명', '80명'],
    answer: 2,
    bubble: 'AB형 20명을 두 응집 수에서 각각 빼서 A형 · B형을 구해요.',
    steps: ['A형 = 70 − 20 = 50명', 'B형 = 50 − 20 = 30명', 'O형 = 160 − 50 − 30 − 20 = **60명**  → 정답'],
    trap: '160 − 70 − 50 = 40명은 AB형을 **두 번** 뺀 값이에요.',
  ),
];
