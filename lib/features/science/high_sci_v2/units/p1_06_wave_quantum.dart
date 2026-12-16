// 단원 원고: 물리학Ⅰ · 파동과 빛 · 물질의 이중성 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(굴절 · 전반사 · 간섭) → ② Step(광전 효과 Ek-f 그래프 · 물질파 표) → ③ 실전 → ④ 확장(전자 현미경)
import 'kit.dart';

/// 광전자 최대 운동 에너지 - 진동수 그래프 (상댓값, 기울기 1). metals = [(문턱 진동수, 색)]
GraphSpec _ek(List<(int, Color)> metals, {bool sol = false, int? f, String? cap}) => GraphSpec(
      tMax: 10,
      vMax: 8,
      tStep: 1,
      vStep: 1,
      grid: sol,
      tTicks: const [1, 2, 3, 4, 5, 6, 7, 8, 9],
      vTicks: const [1, 2, 3, 4, 5, 6, 7],
      vTitle: r'$E_{k}$ (상댓값)',
      tTitle: 'f (상댓값)',
      shapes: [
        for (final (f0, c) in metals) GLine([(f0.toDouble(), 0), ((f0 + 7 > 9 ? 9 : f0 + 7).toDouble(), ((f0 + 7 > 9 ? 9 : f0 + 7) - f0).toDouble())], c, w: 3.4),
        if (sol && f != null) GLine([(f.toDouble(), 0), (f.toDouble(), 7.5)], kRed, w: 1.8, dashed: true),
      ],
      labels: sol ? [for (final (f0, c) in metals) GLabel(f0.toDouble(), 0, '문턱 $f0', color: c, boxed: true, size: 13, anchor: Alignment.bottomCenter, nudge: const Offset(0, -8))] : const [],
      caption: cap ?? '금속 A',
    );

TableSpec _light(int fb, int f, {int? ek}) => TableSpec([
      const ['구분', '값 (상댓값)'],
      ['금속 B 의 문턱 진동수', '$fb'],
      ['비추는 빛의 진동수', '$f'],
      if (ek != null) ['B 의 광전자 최대 운동 에너지', '$ek'],
    ], colFlex: const [6, 3], hiRows: ek == null ? const {} : const {3: kBlue}, caption: '빛의 진동수와 금속 B');

/// 물질파 표: A (m, v, λ0) · B (a m, b v, ?)
TableSpec _wave(int a, int b, int l0, {int? ans}) => TableSpec([
      const ['입자', '질량', '속력', '물질파 파장 (pm)'],
      ['A', r'$m$', r'$v$', '$l0'],
      ['B', a == 1 ? r'$m$' : '$a${m('m')}', b == 1 ? r'$v$' : '$b${m('v')}', ans == null ? '?' : '$ans'],
    ], colFlex: const [2, 3, 3, 5], hiRows: ans == null ? const {} : const {2: kPurple}, caption: '드브로이 파장 비교');

final waveQuantumUnit = UnitSpec(
  area: SciArea.physics,
  badge: '물리1-06',
  title: '파동과 빛 · 빛과 물질의 이중성',
  conceptTitle: '개념 · 빛은 파동이자 입자예요',
  conceptHint: '굴절 · 전반사 · 간섭으로 파동성을, 광전 효과로 입자성을, 물질파로 전자의 파동성을 이어요.',
  deepLabel: '물리Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.local_drink_rounded, '물컵 속 빨대\n꺾여 보여요'), (Icons.cable_rounded, '광섬유\n빛이 갇혀 가요'), (Icons.bubble_chart_rounded, '비눗방울 무지개\n빛의 간섭')], caption: '빛의 파동성')],
      explain: '물컵에 꽂은 빨대가 꺾여 보이는 것은 빛이 공기에서 물로 들어가며 **속력이 느려져 진행 방향이 꺾이는** 굴절 때문이에요. 반대로 빛이 굴절률이 큰 물질에서 작은 물질로 갈 때 입사각이 **임계각보다 크면** 빛이 빠져나가지 못하고 모두 반사돼요. 이 **전반사**를 이용해 광섬유는 빛을 멀리 보내요.',
      explainShort: '느려지면 꺾여요(굴절). 굴절률 큰 → 작은 쪽, 임계각보다 크면 **전반사** → 광섬유.',
      say: '광섬유의 코어와 클래딩 중 굴절률이 더 커야 하는 쪽은 어디일까요?',
      sayShort: '광섬유에서 굴절률이 더 커야 하는 쪽은?',
      reply: '빛이 지나가는 안쪽 코어가 더 커야 해요',
      then: '맞아요! 이제 빛의 간섭과, 빛이 입자처럼 행동하는 광전 효과로 넘어가 볼게요.',
    ),
    learnScreen(
      more: true,
      const [TableSpec([
        ['현상', '조건', '예'],
        ['굴절', '속력이 다른 매질', '빨대가 꺾여 보임'],
        ['전반사', '큰 n → 작은 n', '광섬유'],
        ['보강 간섭', '마루와 마루가 만남', '밝은 무늬'],
        ['상쇄 간섭', '마루와 골이 만남', '소음 제거 이어폰'],
      ], colFlex: [3, 5, 4], caption: '빛의 파동성')],
      intro: '빛이 **파동**이라는 증거예요.',
      points: ['굴절률 ${m('n')} 이 클수록 빛의 속력이 느려요 (${m(r'v = \frac{c}{n}')})', '전반사는 굴절률이 **큰 쪽 → 작은 쪽**에서만 일어나요', '같은 위상으로 만나면 보강, 반대 위상이면 상쇄', '이중 슬릿의 밝고 어두운 무늬 = 간섭'],
      tone: kBlue,
    ),
    learnScreen(
      [_ek(const [(3, kBlue)], sol: true)],
      intro: '그런데 **광전 효과**는 파동으로 설명이 안 돼요.',
      points: ['문턱 진동수보다 **작은** 진동수의 빛은 아무리 세게 비춰도 광전자가 안 나와요', '광자 에너지 ${m('E = hf')} — 빛은 에너지 덩어리(광자)', '${m(r'E_{k} = hf - W')} : 그래프 기울기 = 플랑크 상수 h', '빛을 세게 하면 광전자 **수**만 늘어요'],
      tone: kBlue,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.flashlight_on_rounded, '아주 밝은 빨간빛'), (Icons.highlight_rounded, '희미한 보라빛'), (Icons.hexagon_rounded, '문턱이 초록빛인 금속')], caption: '어느 빛이 전자를 떼어 낼까?')],
      ask: '문턱 진동수가 초록빛인 금속에 아주 **밝은 빨간빛**과 **희미한 보라빛**을 비추면, 광전자는 어느 빛에서 나올까요?',
      reply: '진동수가 큰 보라빛에서만 나와요',
      confirm: '정답! 밝기가 아니라 광자 하나의 에너지(**진동수**)가 문턱을 넘어야 해요. 빛의 **입자성**이에요. 반대로 전자도 회절 · 간섭하는 **파동성**을 가져요.',
      summary: r'$E_{k} = hf - W$ · 물질파 $\lambda = h \div mv$',
    ),
  ],
  steps: [
    StepSpec(title: '광전 효과 · 문턱 진동수와 최대 운동 에너지', kind: 'Ek-f 그래프 + 표', icon: Icons.flash_on_rounded, hint: '그래프가 가로축과 만나는 점이 문턱 진동수, 기울기는 모든 금속이 같아요.', dialogue: [
      dataExplain(
        [_ek(const [(3, kBlue), (5, kOrange)], sol: true, f: 7, cap: '파랑 A · 주황 B'), _light(5, 7, ek: 2)],
        explain: '광전 효과를 **자판기**로 생각해 보세요. 금속에서 전자를 꺼내려면 정해진 "동전 값"(일함수)이 필요하고, 빛은 광자라는 동전을 하나씩 넣어요. 동전 하나의 값은 **진동수**로 정해지니, 진동수가 문턱보다 작으면 동전을 아무리 많이(밝게) 넣어도 전자가 안 나와요. 문턱을 넘으면 남는 값이 전자의 **최대 운동 에너지**가 돼서 그래프는 문턱 진동수에서 출발하는 직선이에요. 기울기는 플랑크 상수 h 라 **모든 금속이 같고**, 금속마다 출발점(문턱)만 달라요. 그래서 B(문턱 5)에 진동수 7 의 빛을 비추면 7 − 5 = **2** 예요.',
        explainShort: '진동수 = 광자 하나의 에너지. 문턱을 넘은 만큼이 Ek. 기울기는 **모두 같음**. B : 7 − 5 = **2**.',
        key: [r'$E_{k} = hf - hf_{0}$', '기울기 = h (금속과 무관)'],
      ),
      dataCheck(
        [_ek(const [(3, kBlue), (5, kOrange)], sol: true, f: 7, cap: '파랑 A · 주황 B'), _light(5, 7, ek: 2)],
        ask: '진동수 7 인 빛의 **세기만 2배**로 하여 B 에 비추면, 광전자의 최대 운동 에너지는 얼마일까요?',
        askShort: '같은 빛(진동수 7)의 세기만 2배 → B 의 최대 Ek 는?',
        opts: [
          q('1', '1 은 에너지가 반으로 줄었다고 본 값이에요. 세기를 높여도 광자 하나의 에너지는 줄지 않아요.', s: '광자 에너지는 그대로예요'),
          q('2', '정답! 세기를 2배로 하면 광자 **수**가 2배가 되어 튀어나오는 전자 수가 늘 뿐, 광자 하나의 에너지는 진동수로 정해져 그대로예요. 그래서 최대 운동 에너지는 7 − 5 = 2 그대로예요.', ok: true),
          q('4', '4 는 세기에 비례해 에너지가 늘었다고 본 값이에요. 이것이 빛을 파동으로만 볼 때의 잘못된 예상이에요.', s: '세기 ↑ → 전자 **수** ↑'),
          q('7', '7 은 광자의 에너지 전체예요. 전자를 떼어 내는 데 일함수(문턱 5)만큼을 먼저 써야 해요.', s: '일함수만큼 빼야 해요'),
        ],
      ),
    ], rule: rule([R('a', 2, 4), R('b', 3, 6), R('f', 6, 9)], {'a': 3, 'b': 5, 'f': 7}, valid: (p) => p['f']! > p['b']! && p['a'] != p['b'] && p['f']! - p['a']! <= 7, (p) {
      final a = p['a']!, b = p['b']!, f = p['f']!, ans = f - b;
      return pi(
        stem: '그래프는 금속 A 에 비춘 빛의 진동수에 따른 광전자의 최대 운동 에너지이고, 표는 금속 B 의 문턱 진동수와 비추는 빛의 진동수이다. 이 빛을 **B 에 비출 때 광전자의 최대 운동 에너지**는? (단, 단위는 그래프와 같은 상댓값이다.)',
        q: [_ek([(a, kBlue)]), _light(b, f)],
        sol: [_ek([(a, kBlue), (b, kOrange)], sol: true, f: f, cap: '파랑 A · 주황 B'), _light(b, f, ek: ans)],
        correct: ans,
        wrong: [f - a, f, b, f + b - a],
        fill: 1,
        unit: '',
        bubble: '그래프 **기울기는 모든 금속이 같아요**. B 의 직선은 A 를 문턱 $b 로 옮긴 것이에요.',
        steps: ['A 의 기울기 = 1 (문턱 $a 에서 출발)', 'B 의 ${m(r'E_{k}')} = 빛 진동수 − B 의 문턱 = $f − $b', 'B 의 최대 운동 에너지 = **$ans**  → 정답'],
        trap: '${f - a} 는 **금속 A** 에 비췄을 때 값이에요. 금속이 바뀌면 문턱(출발점)이 바뀌어요.',
      );
    })),
    StepSpec(title: '물질파 · 드브로이 파장', kind: '물질파 표', icon: Icons.waves_rounded, hint: '파장은 운동량(질량 × 속력)에 반비례해요.', dialogue: [
      dataExplain(
        [_wave(2, 3, 30, ans: 5)],
        explain: '빛이 입자처럼 행동한다면, 반대로 전자 같은 입자도 파동처럼 행동하지 않을까요? 드브로이는 움직이는 모든 입자가 ${m(r'\lambda = \frac{h}{mv}')} 인 **물질파**를 가진다고 했어요. 분모가 **운동량**(질량 × 속력)이라서 무겁거나 빠를수록 파장이 짧아져요. 야구공은 운동량이 커서 파장이 너무 짧아 파동성을 느낄 수 없고, 아주 가벼운 전자는 파장이 원자 크기 정도라 회절이 보여요. 표의 B 는 질량 2배, 속력 3배라 운동량이 6배이고, 파장은 30 ÷ 6 = **5 pm** 이에요.',
        explainShort: '${m(r'\lambda = h \div mv')} — 운동량에 **반비례**. B : 질량 2배 × 속력 3배 = 6배 → 30 ÷ 6 = **5 pm**.',
        key: [r'$\lambda = \frac{h}{mv} = \frac{h}{p}$', '운동량 k 배 → 파장 1/k 배'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_wave(2, 3, 30, ans: 5)],
        ask: 'A 와 **운동량이 같은** 입자 C 가 있다면, C 의 물질파 파장은 몇 pm 일까요? (C 는 질량이 A 의 3배)',
        askShort: 'A 와 운동량이 같은 입자 C(질량 3배)의 파장은?',
        opts: [
          q('10 pm', '10 은 질량 3배만 보고 나눈 값이에요. 운동량이 같다면 C 는 속력이 1/3 이라 효과가 상쇄돼요.', s: '속력이 1/3 이라 상쇄돼요'),
          q('30 pm', '정답! 파장은 질량이나 속력 하나가 아니라 **운동량**에 반비례해요. 운동량이 같으면 질량이 달라도 파장은 같은 30 pm 이에요.', ok: true),
          q('60 pm', '60 은 파장을 2배로 늘린 값인데, 운동량이 같으니 파장이 바뀔 이유가 없어요.', s: '운동량이 같으면 파장도 같아요'),
          q('90 pm', '90 은 질량 3배를 **곱한** 값이에요. 질량이 커지면 파장은 오히려 짧아지는 쪽이에요.', s: '질량 ↑ 면 파장 ↓'),
        ],
      ),
    ], rule: rule([R('a', 1, 3), R('b', 1, 4), R('l', 12, 48, 12)], {'a': 2, 'b': 3, 'l': 36}, valid: (p) => p['a']! * p['b']! > 1 && p['l']! % (p['a']! * p['b']!) == 0, (p) {
      final a = p['a']!, b = p['b']!, l = p['l']!, k = a * b, ans = l ~/ k;
      return pi(
        stem: '표는 입자 A, B 의 질량, 속력과 A 의 물질파 파장이다. **B 의 물질파 파장**은?',
        q: [_wave(a, b, l)],
        sol: [_wave(a, b, l, ans: ans)],
        correct: ans,
        wrong: [l * k, if (a > 1) l ~/ a, if (b > 1) l ~/ b, l],
        fill: 1,
        unit: 'pm',
        bubble: '파장은 **운동량 = 질량 × 속력** 에 반비례해요.',
        steps: ['B 의 운동량 = $a × $b = $k배', '파장 = $l ÷ $k', 'B 의 물질파 파장 = **$ans pm**  → 정답'],
        trap: '${l * k} pm 은 운동량에 **비례**한다고 본 값이에요. 무겁고 빠를수록 파장은 **짧아져요**.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '전자 현미경 · 물질파의 활용',
  deepHint: '전자의 물질파는 가시광선보다 파장이 훨씬 짧아 더 작은 것을 볼 수 있어요.',
  deep: [
    deepScreen(
      const [TableSpec([['구분', '광학 현미경', '전자 현미경'], ['사용 파동', '가시광선', '전자의 물질파'], ['파장', '약 500 nm', '약 0.005 nm'], ['분해능', '낮음', '매우 높음']], colFlex: [3, 4, 4], caption: '파장이 짧을수록 더 작은 구조를 구별')],
      say: '현미경은 사용하는 파동의 **파장이 짧을수록** 가까운 두 점을 잘 구별해요(분해능 ↑). 전자를 빠르게 가속하면 물질파 파장이 가시광선보다 수만 배 짧아져서 바이러스나 원자 배열까지 볼 수 있어요.',
      formula: [ln('전자를 더 빠르게 → 운동량 ↑', size: 19, color: kGrey, bold: true), ln(r'$\lambda = \frac{h}{mv}$  ↓  →  분해능 ↑', size: 28, bold: true, center: true, color: dPurple)],
      check: [ln('확인  속력 2배 → 파장 1/2 → 더 선명하게', size: 19)],
      subject: '물리Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '굴절률 표 · 전반사와 광섬유',
    stem: '표는 매질 A, B, C 의 굴절률이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: const [
      TableSpec([['매질', 'A', 'B', 'C'], ['굴절률', '1.0', '1.5', '2.0']], colFlex: [3, 2, 2, 2]),
    ],
    sol: const [
      TableSpec([['매질', 'A', 'B', 'C'], ['굴절률', '1.0', '1.5', '2.0'], ['빛의 속력 (c 배)', '1', '2/3', '1/2']], colFlex: [5, 2, 2, 2], hiRows: {2: kBlue}),
    ],
    boxes: [
      bx('빛의 속력은 C 에서가 B 에서보다 느리다.', true, '굴절률이 클수록 느려요. C(2.0) 에서 ${m('c')}/2 로 가장 느려요.'),
      bx('빛이 A 에서 B 로 진행할 때 전반사가 일어날 수 있다.', false, '전반사는 굴절률이 **큰 쪽 → 작은 쪽**에서만 일어나요. A → B 는 작은 → 큰 쪽이에요.'),
      bx('광섬유의 코어를 C, 클래딩을 B 로 만들 수 있다.', true, '코어(C 2.0)가 클래딩(B 1.5)보다 굴절률이 커서 전반사가 가능해요.'),
    ],
    bubble: '굴절률이 클수록 **느리고**, 전반사는 **큰 n → 작은 n** 방향에서만 일어나요.',
    trap: '굴절률이 큰 매질로 **들어갈 때**는 아무리 비스듬해도 전반사가 일어나지 않아요.',
  ),
  multi(
    title: 'Ek-f 그래프 + 표 · 두 금속의 광전 효과',
    stem: '그래프는 금속 P, Q 에 비춘 빛의 진동수에 따른 광전자의 최대 운동 에너지이고, 표는 빛 (가), (나)의 진동수이다. **(나)를 Q 에 비출 때 광전자의 최대 운동 에너지**는? (단, 단위는 상댓값이다.)',
    q: [
      _ek(const [(2, kBlue), (4, kOrange)], cap: '파랑 P · 주황 Q'),
      const TableSpec([['빛', '(가)', '(나)'], ['진동수 (상댓값)', '3', '7']], colFlex: [4, 2, 2]),
    ],
    sol: [
      _ek(const [(2, kBlue), (4, kOrange)], sol: true, f: 7, cap: '파랑 P · 주황 Q'),
      const TableSpec([['빛', '(가)', '(나)'], ['진동수 (상댓값)', '3', '7'], ['Q 의 최대 Ek', '방출 X', '3']], colFlex: [4, 2, 2], hiRows: {2: kOrange}),
    ],
    choices: const ['1', '2', '3', '5', '7'],
    answer: 2,
    bubble: 'Q 의 **문턱 진동수**를 그래프에서 읽고, 빛의 진동수에서 빼요.',
    steps: ['Q 의 문턱 진동수 = 4', '(나) 진동수 7 > 4 → 광전자 방출', 'Q 의 최대 운동 에너지 = 7 − 4 = **3**  → 정답'],
    trap: '5 는 **P** 에 (나)를 비췄을 때 값이에요. (가)는 Q 의 문턱보다 작아 광전자가 나오지 않아요.',
  ),
];
