// 단원 원고: 물리학Ⅰ · 물질의 전기적 · 자기적 성질 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(에너지띠 간격 표 · p-n 접합 다이오드 회로 표) → ③ 실전 → ④ 확장(초전도체)
import 'kit.dart';

/// 물질 풀: (이름, 띠 간격 표기, 분류 0=도체 1=반도체 2=절연체)
const _mats = [('구리', '없음 (겹침)', 0), ('규소', '1.1', 1), ('저마늄', '0.7', 1), ('다이아몬드', '5.5', 2), ('유리', '9.0', 2), ('알루미늄', '없음 (겹침)', 0)];
const _kinds = ['도체', '반도체', '절연체'];
const _perms = [
  [0, 1, 3, 2], [1, 3, 0, 4], [3, 2, 5, 1], [4, 0, 1, 3], [2, 4, 3, 0], [5, 3, 2, 4], [1, 2, 4, 5], [3, 5, 1, 2],
];

TableSpec _gapTable(List<int> perm, {Set<int> hi = const {}, bool names = false}) => TableSpec([
      ['물질', '띠 간격 (eV)', '실온 전기 전도', if (names) '분류'],
      for (var i = 0; i < 4; i++)
        ['ABCD'[i], _mats[perm[i]].$2, const ['매우 잘 통함', '조금 통함', '거의 안 통함'][_mats[perm[i]].$3], if (names) '${_mats[perm[i]].$1} · ${_kinds[_mats[perm[i]].$3]}'],
    ], colFlex: names ? const [2, 4, 4, 5] : const [2, 4, 4], hiRows: {for (final i in hi) i + 1: kBlue}, dense: names, caption: '에너지띠 자료');

/// 다이오드 회로 표: 가지 1 = A, 가지 2 = B·C 직렬, 가지 3 = D. dir 비트 1 = p형이 (+)극 쪽
TableSpec _diode(int dir, {Set<int>? lit, Set<int>? off}) => TableSpec([
      ['가지', 'LED', 'p형 쪽 연결', if (lit != null) '켜짐'],
      for (final (b, name, i) in const [('1', 'A', 0), ('2', 'B', 1), ('2', 'C', 2), ('3', 'D', 3)])
        [b, name, dir & (1 << i) != 0 ? '(+)극' : '(−)극', if (lit != null) (lit.contains(i) ? 'O' : 'X')],
    ], colFlex: lit != null ? const [2, 2, 4, 2] : const [2, 2, 4], hiRows: lit == null ? const {} : {for (final i in lit) i + 1: kGreen, for (final i in off ?? const <int>{}) i + 1: kRed}, caption: '전지에 병렬로 연결된 세 가지 (가지 2 는 B, C 직렬)');

Set<int> _litOf(int dir) {
  bool f(int i) => dir & (1 << i) != 0;
  return {if (f(0)) 0, if (f(1) && f(2)) ...[1, 2], if (f(3)) 3};
}

final materialsUnit = UnitSpec(
  area: SciArea.physics,
  badge: '물리1-05',
  title: '물질의 전기적 · 자기적 성질',
  conceptTitle: '개념 · 띠 간격이 전기 전도를 정해요',
  conceptHint: '에너지띠와 띠 간격으로 도체 · 반도체 · 절연체를 나누고, 다이오드와 자성체로 이어요.',
  deepLabel: '물리Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.cable_rounded, '구리 전선\n전기가 잘 통함'), (Icons.memory_rounded, '규소 칩\n조건에 따라 통함'), (Icons.wine_bar_rounded, '유리컵\n거의 안 통함')], caption: '전기가 통하는 정도가 달라요')],
      explain: '고체 속 전자는 아무 에너지나 가질 수 없고 **허용된 띠** 안의 에너지만 가져요. 전자가 꽉 찬 **원자가 띠**와 비어 있는 **전도띠** 사이에는 전자가 머물 수 없는 **띠 간격**이 있어요. 전자가 전도띠로 뛰어올라야 자유롭게 움직여 전류가 흐르니, 띠 간격이 **좁을수록** 전기가 잘 통해요.',
      explainShort: '원자가 띠 → 전도띠로 올라가야 전류. 띠 간격이 **좁을수록** 전기가 잘 통해요.',
      say: '띠 간격이 아예 없는(띠가 겹친) 구리와, 띠 간격이 9 eV 인 유리 중 어느 쪽이 도체일까요?',
      sayShort: '띠가 겹친 구리 vs 띠 간격 9 eV 유리 — 도체는?',
      reply: '띠가 겹친 구리가 도체예요',
      then: '맞아요! 이제 반도체와 도핑, 다이오드까지 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      [_gapTable(_perms[0], names: true, hi: const {1})],
      intro: '띠 간격으로 세 종류를 나눠요.',
      points: ['**도체** : 띠가 겹치거나 전도띠에 전자가 있어 잘 통해요', '**반도체** : 띠 간격이 작아(약 1 eV) 열 · 빛으로 일부 전자가 올라가요', '**절연체** : 띠 간격이 커서 거의 안 통해요', '반도체는 온도가 높을수록 전기가 **더 잘** 통해요'],
      tone: kBlue,
    ),
    learnScreen(
      const [TableSpec([
        ['구분', '첨가 원소', '주된 운반자'],
        ['n형', '원자가 전자 5개 (인)', '전자'],
        ['p형', '원자가 전자 3개 (붕소)', '양공'],
        ['순방향', 'p형 → (+)극', '전류 흐름'],
        ['역방향', 'p형 → (−)극', '전류 거의 0'],
      ], colFlex: [3, 6, 4], caption: '도핑과 p-n 접합 다이오드')],
      intro: '순수한 규소에 다른 원소를 섞는 것을 **도핑**이라 해요.',
      points: ['원자가 전자 5개 원소 → 남는 **전자** → n형', '원자가 전자 3개 원소 → 빈자리 **양공** → p형', '다이오드는 p형을 (+)극에 연결할 때만 전류가 흘러요 (**정류 작용**)', 'LED 는 전자와 양공이 만나며 띠 간격만큼 빛을 내요'],
      tone: kBlue,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.hardware_rounded, '쇠못 (철)\n자석에 붙음'), (Icons.water_drop_rounded, '물\n살짝 밀려남'), (Icons.circle_outlined, '알루미늄\n아주 약하게 끌림')], caption: '자석을 가까이 가져가면?')],
      ask: '자석을 치운 뒤에도 쇠못이 다른 클립을 끌어당긴다면, 쇠못은 어떤 자성체일까요?',
      reply: '자기화가 남아 있으니 강자성체예요',
      confirm: '정답! **강자성체**는 자기 구역이 정렬된 채 남아 자석이 돼요. 상자성체는 외부 자기장 방향으로 약하게, 반자성체는 **반대 방향**으로 자기화되고, 둘 다 자기장을 없애면 바로 사라져요.',
      summary: '띠 간격 · 도핑(n형 · p형) · 정류 · 강자성 · 상자성 · 반자성',
    ),
  ],
  steps: [
    StepSpec(title: '에너지띠 간격과 전기 전도성', kind: '에너지띠 표', icon: Icons.stacked_bar_chart_rounded, hint: '띠 간격이 없으면 도체, 약 1 eV 이면 반도체, 수 eV 이상이면 절연체예요.', dialogue: [
      dataExplain(
        [_gapTable(_perms[0], names: true, hi: const {1})],
        explain: '띠 간격은 전자가 넘어야 하는 **담장 높이**라고 생각하면 쉬워요. 구리처럼 띠가 겹쳐 담장이 아예 없으면 전자가 자유롭게 움직여 **도체**예요. 규소(1.1 eV)나 저마늄(0.7 eV)처럼 담장이 낮으면 실온의 열에너지만으로도 일부 전자가 넘어가 조금 통하는 **반도체**가 되고, 온도를 높이면 넘어가는 전자가 많아져 더 잘 통해요. 다이아몬드(5.5 eV)나 유리(9 eV)는 담장이 너무 높아 거의 안 통하는 **절연체**예요. 그래서 표에서는 띠 간격 숫자와 전도 정도를 **함께** 읽어 분류해요.',
        explainShort: '띠 간격 = 담장 높이. 없음 → **도체**, 약 1 eV → **반도체**(열로 일부 통과), 5 eV 이상 → **절연체**.',
        key: ['띠 간격 : 도체 < 반도체 < 절연체', '반도체는 온도 ↑ → 전도성 ↑'],
      ),
      dataCheck(
        [_gapTable(_perms[0], names: true, hi: const {1})],
        ask: '반도체 B(규소)의 온도를 **높이면** 전기 전도성은 어떻게 될까요?',
        askShort: '반도체 B 의 온도를 높이면 전도성은?',
        opts: [
          q('커진다', '정답! 온도가 높아지면 열에너지를 받아 띠 간격을 넘어 전도띠로 올라가는 전자(와 남는 양공)가 **많아져요**. 그래서 반도체는 금속과 달리 뜨거울수록 전기가 잘 통해요.', ok: true),
          q('작아진다', '온도가 높아질 때 전도성이 작아지는 것은 **금속(도체)** 이에요. 원자 진동이 전자 흐름을 방해하기 때문이고, 반도체는 운반자가 늘어나는 효과가 더 커요.', s: '작아지는 건 **금속**이에요'),
          q('변하지 않는다', '띠 간격은 그대로여도 그 담장을 넘는 전자의 **수**는 온도에 따라 달라져요.', s: '넘어가는 전자 수가 달라져요'),
          q('절연체가 된다', '온도를 높이면 오히려 더 잘 통해져요. 절연체가 되려면 띠 간격이 커져야 하는데, 온도로 띠 간격이 크게 바뀌지 않아요.', s: '오히려 더 잘 통해요'),
        ],
      ),
    ], rule: rule([R('q', 0, 2), R('k', 0, 7)], {'q': 1, 'k': 1}, (p) {
      final kind = p['q']!, perm = _perms[p['k']!];
      var bits = 0;
      final rows = <int>{};
      for (var i = 0; i < 4; i++) {
        if (_mats[perm[i]].$3 == kind) {
          bits |= 1 << i;
          rows.add(i);
        }
      }
      final (choices, idx) = setChoices(bits);
      return pi(
        stem: '표는 고체 A ~ D 의 띠 간격과 실온에서의 전기 전도 정도이다. A ~ D 중 **${_kinds[kind]}** 에 해당하는 것만을 있는 대로 고른 것은?',
        q: [_gapTable(perm)],
        sol: [_gapTable(perm, hi: rows, names: true)],
        correct: idx,
        choices: choices,
        unit: '',
        bubble: '띠 간격 **없음 → 도체 · 약 1 eV → 반도체 · 5 eV 이상 → 절연체** 로 나눠요.',
        steps: ['분류: ${[for (var i = 0; i < 4; i++) '${'ABCD'[i]} ${_kinds[_mats[perm[i]].$3]}'].join(' · ')}', '${_kinds[kind]} = ${[for (final i in rows) 'ABCD'[i]].join(', ')}', '정답 = **${choices[idx]}**  → 정답'],
        trap: kind == 1 ? '반도체는 "조금 통함" 이에요. 띠 간격이 **0 이 아니면서 작은** 것을 골라요.' : '띠 간격이 **클수록** 전기가 안 통해요. 숫자가 큰 쪽이 절연체예요.',
      );
    })),
    StepSpec(title: 'p-n 접합 다이오드와 정류 작용', kind: '다이오드 회로 표', icon: Icons.lightbulb_rounded, hint: 'p형이 (+)극 쪽이면 순방향(켜짐). 직렬 가지는 하나라도 역방향이면 모두 꺼져요.', dialogue: [
      dataExplain(
        [_diode(11, lit: _litOf(11))],
        explain: '다이오드는 **한쪽으로만 열리는 회전문**과 같아요. p형 쪽을 전지의 (+)극에 연결하면(순방향) p형의 양공과 n형의 전자가 접합면으로 밀려 와 만나며 전류가 흐르고, LED 라면 빛이 나요. 반대로 연결하면(역방향) 양공과 전자가 접합면에서 멀어져 전류가 거의 흐르지 않아요. 표의 가지 1(A)과 가지 3(D)은 각자 판단하면 되지만, 가지 2 는 B 와 C 가 **직렬**이라 둘 중 하나만 역방향이어도 그 가지 전체가 막혀요. 그래서 B 는 순방향이지만 C 가 역방향이라 **B 도 꺼져요**.',
        explainShort: 'p형 → (+)극 = **순방향**(켜짐). 가지 2 는 B · C **직렬** — 하나라도 역방향이면 둘 다 꺼져요.',
        key: ['순방향 : p형 → (+)극', '직렬 가지 = 모두 순방향일 때만 켜짐'],
        tone: kOrange,
        keyColor: dOrange,
      ),
      dataCheck(
        [_diode(11, lit: _litOf(11))],
        ask: '이 회로에서 **C 의 연결만 반대로** 바꾸면 켜지는 LED 는 모두 몇 개일까요?',
        askShort: 'C 의 연결만 반대로 바꾸면 켜지는 LED 수는?',
        opts: [
          q('2개', '2개는 지금 상태(A, D)예요. C 를 뒤집으면 가지 2 의 B, C 가 모두 순방향이 돼요.', s: '지금 상태의 개수예요'),
          q('3개', '3개는 C 만 켜진다고 본 값이에요. 직렬 가지에서는 **B 와 C 가 함께** 켜지고 꺼져요.', s: '직렬은 함께 켜져요'),
          q('4개', '정답! C 를 뒤집으면 C 도 p형이 (+)극 쪽이 되어 가지 2 가 열려 B, C 가 함께 켜지고, A, D 는 그대로 켜져서 모두 4개예요. 직렬 가지는 **가장 약한 고리**가 전체를 정해요.', ok: true),
          q('1개', 'C 를 바꿔도 A, D 의 방향은 그대로라 꺼질 이유가 없어요. 병렬 가지는 서로 **영향을 주지 않아요**.', s: '병렬 가지는 서로 독립'),
        ],
      ),
    ], rule: rule([R('dir', 1, 15), R('neg', 0, 1)], {'dir': 13, 'neg': 0}, valid: (p) {
      final lit = _litOf(p['dir']!);
      return p['neg'] == 0 ? lit.isNotEmpty : lit.length < 4;
    }, (p) {
      final dir = p['dir']!, neg = p['neg'] == 1;
      final lit = _litOf(dir);
      final set = neg ? {0, 1, 2, 3}.difference(lit) : lit;
      var bits = 0;
      for (final i in set) {
        bits |= 1 << i;
      }
      final (choices, idx) = setChoices(bits);
      return pi(
        stem: '표는 전지에 병렬로 연결된 세 가지에 들어 있는 LED A ~ D 의 p형 반도체 쪽이 연결된 극이다. 가지 2 에는 B 와 C 가 직렬로 연결되어 있다. 스위치를 닫았을 때 **${neg ? '켜지지 않는' : '켜지는'}** LED 만을 있는 대로 고른 것은?',
        q: [_diode(dir)],
        sol: [_diode(dir, lit: lit, off: neg ? set : null)],
        correct: idx,
        choices: choices,
        unit: '',
        bubble: 'LED 마다 **순방향**인지 보고, 가지 2 는 B · C 가 **둘 다** 순방향인지 확인해요.',
        steps: ['순방향 LED = ${[for (var i = 0; i < 4; i++) if (dir & (1 << i) != 0) 'ABCD'[i]].join(', ')}', '켜지는 LED = ${lit.isEmpty ? '없음' : [for (final i in lit.toList()..sort()) 'ABCD'[i]].join(', ')}', '정답 = **${choices[idx]}**  → 정답'],
        trap: '가지 2 의 한 LED 가 순방향이어도, 직렬로 이어진 다른 LED 가 역방향이면 **둘 다 꺼져요**.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '초전도체와 자기 부상',
  deepHint: '아주 낮은 온도에서 저항이 0 이 되고 자기장을 밀어내는 물질 — MRI 와 자기 부상 열차.',
  deep: [
    deepScreen(
      const [FlowSpec([FlowNode('냉각', sub: '임계 온도 이하', icon: Icons.ac_unit_rounded), FlowNode('저항 0', sub: '전류가 계속 흐름', icon: Icons.all_inclusive_rounded), FlowNode('마이스너 효과', sub: '자기장을 밀어냄', icon: Icons.train_rounded)], edges: ['', ''], notes: ['MRI · 자기 부상 열차'], caption: '초전도 현상')],
      say: '**초전도체**는 임계 온도 아래에서 전기 저항이 **0** 이 되어 열 손실 없이 큰 전류를 흘릴 수 있어요. 또 내부의 자기장을 밀어내는 **마이스너 효과**로 자석 위에 떠요 — 반자성의 극단적인 경우예요.',
      formula: [ln('초전도체의 두 성질', size: 19, color: kGrey, bold: true), ln('전기 저항 = 0', size: 28, bold: true, center: true, color: dPurple), ln('완전 반자성 (자기장 배제)', size: 26, bold: true, center: true, color: dPurple)],
      check: [ln('확인  MRI 는 초전도 코일로 강한 자기장을 만들어요', size: 19)],
      subject: '물리Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '자기화 표 · 강자성 · 상자성 · 반자성',
    stem: '표는 자성체 A, B, C 를 외부 자기장 속에 놓았을 때와 외부 자기장을 제거한 후의 자기화 상태이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: const [
      TableSpec([['자성체', '자기장 속', '제거 후'], ['A', '같은 방향 (강함)', '유지됨'], ['B', '같은 방향 (약함)', '사라짐'], ['C', '반대 방향 (약함)', '사라짐']], colFlex: [2, 4, 3]),
    ],
    sol: const [
      TableSpec([['자성체', '자기장 속', '제거 후', '종류'], ['A', '같은 방향 (강함)', '유지됨', '강자성'], ['B', '같은 방향 (약함)', '사라짐', '상자성'], ['C', '반대 방향 (약함)', '사라짐', '반자성']], colFlex: [2, 4, 3, 3], hiRows: {1: kBlue, 3: kOrange}, dense: true),
    ],
    boxes: [
      bx('A 는 하드 디스크의 정보 저장에 이용할 수 있다.', true, '자기화가 **유지**되는 강자성체라 정보를 기록할 수 있어요.'),
      bx('B 를 자석 가까이 가져가면 자석에서 밀려난다.', false, 'B 는 같은 방향으로 자기화되는 **상자성체**라 약하게 **끌려요**.'),
      bx('C 는 초전도체처럼 외부 자기장과 반대 방향으로 자기화된다.', true, 'C 는 **반자성체**예요. 초전도체는 완전 반자성이에요.'),
    ],
    bubble: '**방향**(같음/반대)과 **제거 후 유지** 여부 두 가지로 세 자성체를 나눠요.',
    trap: '상자성체도 자석에 **끌려요**(약할 뿐). 밀려나는 것은 반자성체예요.',
  ),
  multi(
    title: '막대 + 표 · LED 의 띠 간격과 빛의 파장',
    stem: '그래프는 LED A, B, C 를 이루는 반도체의 띠 간격이고, 표는 광자 에너지와 파장의 관계이다. **B 에서 방출되는 빛의 파장**은? (단, 방출되는 광자의 에너지는 띠 간격과 같다.)',
    q: const [
      BarSpec([BarItem('A', 1.77, color: kRed), BarItem('B', 2.48, color: kGreen), BarItem('C', 3.1, color: kBlue)], yMax: 4, yStep: 1, yTitle: '띠 간격 (eV)', valueSuffix: ''),
      TableSpec([['관계식', r'$E\,(\text{eV}) = 1240 \div \lambda\,(\text{nm})$'], ['예', '3.1 eV ↔ 400 nm']], colFlex: [2, 5]),
    ],
    sol: const [
      BarSpec([BarItem('A', 1.77, color: kRed), BarItem('B', 2.48, color: kGreen), BarItem('C', 3.1, color: kBlue)], yMax: 4, yStep: 1, yTitle: '띠 간격 (eV)', hi: {1}, caption: 'B : 2.48 eV'),
      TableSpec([['관계식', r'$E\,(\text{eV}) = 1240 \div \lambda\,(\text{nm})$'], ['B', '1240 ÷ 2.48 = 500 nm']], colFlex: [2, 5], hiRows: {1: kGreen}),
    ],
    choices: const ['400 nm', '500 nm', '620 nm', '700 nm', '800 nm'],
    answer: 1,
    bubble: '띠 간격 = 광자 에너지. **파장 = 1240 ÷ 에너지** 로 바꿔요.',
    steps: ['B 의 띠 간격 = 2.48 eV', '파장 = 1240 ÷ 2.48', '파장 = **500 nm** (초록빛)  → 정답'],
    trap: '띠 간격이 **클수록 파장은 짧아요**. 가장 긴 막대 C 가 가장 짧은 400 nm 예요.',
  ),
];
