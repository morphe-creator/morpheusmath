// 단원 원고: 화학Ⅰ · 화학 결합과 분자의 세계 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(원자가 전자 표 → 루이스 구조 · 분자 모양과 극성 표) → ③ 실전 → ④ 확장(전자쌍 반발 이론)
import 'kit.dart';

/// (화학식, 공유 전자쌍, 비공유 전자쌍, 구조 설명)
const _lewis = [
  (r'H_{2}O', 2, 2, 'O 가 H 2개와 단일 결합'),
  (r'NH_{3}', 3, 1, 'N 이 H 3개와 단일 결합'),
  (r'CO_{2}', 4, 4, 'C 가 O 2개와 2중 결합'),
  (r'N_{2}', 3, 2, 'N 끼리 3중 결합'),
  (r'O_{2}', 2, 4, 'O 끼리 2중 결합'),
  (r'HCN', 4, 1, 'C–H 단일 · C≡N 3중'),
  (r'CH_{2}O', 4, 2, 'C=O 2중 · C–H 2개'),
  (r'F_{2}', 1, 6, 'F 끼리 단일 결합'),
  (r'HF', 1, 3, 'H–F 단일 결합'),
  (r'OF_{2}', 2, 8, 'O 가 F 2개와 단일 결합'),
  (r'NF_{3}', 3, 10, 'N 이 F 3개와 단일 결합'),
  (r'CCl_{4}', 4, 12, 'C 가 Cl 4개와 단일 결합'),
];

const _valence = TableSpec([
  ['원소', 'H', 'C', 'N', 'O', 'F · Cl'],
  ['원자가 전자', '1', '4', '5', '6', '7'],
], colFlex: [4, 2, 2, 2, 2, 3], caption: '모든 원자가 옥텟(H 는 2개)을 만족');

TableSpec _molT(int i, {bool sol = false}) {
  final (f, sh, lp, how) = _lewis[i];
  return TableSpec([
    ['분자', chem(f)],
    ['공유 전자쌍', sol ? '$sh쌍' : '?'],
    ['비공유 전자쌍', sol ? '$lp쌍' : '?'],
    if (sol) ['구조', how],
  ], colFlex: const [4, 6], hiRows: sol ? const {1: kPurple, 2: kOrange} : const {}, caption: '루이스 구조로 세기');
}

List<MaterialSpec> _valTable(int i, {bool sol = false}) => [_valence, _molT(i, sol: sol)];

/// 분자 모양 풀: (화학식, 모양, 결합각, 극성?)
const _shape = [
  (r'CO_{2}', '직선형', 180, false),
  (r'H_{2}O', '굽은 형', 104, true),
  (r'NH_{3}', '삼각뿔형', 107, true),
  (r'CH_{4}', '정사면체형', 109, false),
  (r'BF_{3}', '평면 삼각형', 120, false),
  (r'HCN', '직선형', 180, true),
  (r'CH_{2}O', '평면 삼각형', 120, true),
  (r'CCl_{4}', '정사면체형', 109, false),
];
const _sp = [
  [0, 1, 4, 2], [3, 5, 1, 6], [2, 7, 0, 5], [6, 4, 3, 1], [1, 0, 6, 7], [5, 2, 4, 0], [7, 6, 2, 4], [4, 3, 5, 1],
];
const _askShape = ['극성 분자', '무극성 분자', '모든 원자가 한 평면에 있는 분자'];
bool _hit(int k, int i) {
  final (_, sh, _, pol) = _shape[i];
  return switch (k) { 0 => pol, 1 => !pol, _ => sh != '정사면체형' && sh != '삼각뿔형' };
}

TableSpec _shapeTable(List<int> perm, {Set<int> hi = const {}, bool sol = false}) => TableSpec([
      ['분자', 'A', 'B', 'C', 'D'],
      ['화학식', for (final i in perm) chem(_shape[i].$1)],
      if (sol) ['모양', for (final i in perm) _shape[i].$2],
      if (sol) ['극성', for (final i in perm) _shape[i].$4 ? '극성' : '무극성'],
    ], colFlex: const [3, 3, 3, 3, 3], hiRows: {for (final i in hi) i: kPurple}, dense: sol, caption: '중심 원자의 전자쌍 배치로 모양 판단');

final bondingUnit = UnitSpec(
  area: SciArea.chemistry,
  badge: '화학1-04',
  title: '화학 결합과 분자의 세계',
  conceptTitle: '개념 · 옥텟을 향한 결합',
  conceptHint: '이온 결합 · 공유 결합을 옥텟 규칙으로 이해하고, 전기 음성도 · 루이스 구조 · 분자 모양과 극성으로 이어요.',
  deepLabel: '화학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.handshake_rounded, '전자 주고받기\nNa → Cl'), (Icons.link_rounded, '전자 함께 쓰기\nH–H'), (Icons.star_rounded, '목표 : 바깥 껍질 8개')], caption: '원자들이 결합하는 이유')],
      explain: '원자들은 가장 바깥 껍질에 전자 **8개**(He 처럼 첫 껍질만 있으면 2개)를 채운 18족 원소처럼 안정해지려 해요. 이를 **옥텟 규칙**이라 해요. 금속과 비금속이 만나면 전자를 **주고받아** 이온이 되고, 비금속끼리는 전자를 **함께 써서** 옥텟을 채워요. 함께 쓰는 전자 2개가 **공유 전자쌍**이에요.',
      explainShort: '목표는 바깥 전자 **8개**(옥텟). 금속 + 비금속 → **이온 결합**, 비금속끼리 → 전자쌍 공유(**공유 결합**).',
      say: '염화 나트륨(NaCl)과 물(${chem(r'H_{2}O')}) 중 이온 결합 물질은 어느 쪽일까요?',
      sayShort: 'NaCl 과 ${chem(r'H_{2}O')} 중 이온 결합 물질은?',
      reply: '금속 Na 와 비금속 Cl 로 된 NaCl 이에요',
      then: '맞아요! 이제 결합 종류와 전기 음성도를 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      const [TableSpec([
        ['결합', '구성', '전자', '예'],
        ['이온 결합', '금속 + 비금속', '주고받음', 'NaCl'],
        ['공유 결합', '비금속 + 비금속', '공유', r'$\text{H}_{2}\text{O}$'],
        ['금속 결합', '금속', '자유 전자', 'Cu'],
      ], colFlex: [4, 5, 4, 3], caption: '화학 결합의 종류')],
      intro: '전자를 어떻게 다루느냐로 결합을 나눠요.',
      points: ['이온 결합 물질 : 고체는 전기 X, **녹이면 전기 O**', '공유 결합 : 단일 · 2중 · 3중 결합 (전자쌍 1 · 2 · 3개)', '**전기 음성도** : 공유 전자쌍을 끌어당기는 힘 (F 가 최대)', '전기 음성도가 다른 두 원자 사이 = **극성 공유 결합**'],
      tone: kPurple,
    ),
    learnScreen(
      [_shapeTable(_sp[0], sol: true)],
      intro: '**분자 모양**은 중심 원자의 전자쌍이 서로 멀리 떨어지려 해서 정해져요.',
      points: ['전자쌍 2개 → 직선(180°), 3개 → 평면 삼각형(120°), 4개 → 사면체(109.5°)', '비공유 전자쌍이 있으면 결합각이 더 작아져요 (${chem(r'NH_{3}')} 107°, ${chem(r'H_{2}O')} 104.5°)', '결합의 극성이 있어도 **대칭**이면 무극성 분자 (${chem(r'CO_{2}')}, ${chem(r'CH_{4}')})', '극성 분자는 물에 잘 녹고 전기장에서 배열돼요'],
      tone: kPurple,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.water_drop_rounded, '가는 물줄기'), (Icons.bolt_rounded, '대전된 막대를\n가까이')], caption: '물줄기가 휘어요!')],
      ask: '대전된 막대를 가까이 하면 물줄기는 휘는데 사염화 탄소(${chem(r'CCl_{4}')}) 줄기는 휘지 않아요. 왜일까요?',
      reply: '물은 극성 분자, ${chem(r'CCl_{4}')} 는 대칭이라 무극성이에요',
      confirm: '정답! ${chem(r'CCl_{4}')} 도 C–Cl 결합은 극성이지만 정사면체로 **대칭**이라 극성이 상쇄돼요. 물은 굽은 형이라 상쇄되지 않아요.',
      summary: '옥텟 규칙 · 전기 음성도 · 루이스 구조 · 모양 → 극성',
    ),
  ],
  steps: [
    StepSpec(title: '루이스 구조와 전자쌍 세기', kind: '원자가 전자 표', icon: Icons.scatter_plot_rounded, hint: '원자가 전자를 모두 더하고, 결합에 쓰인 쌍(공유)과 남은 쌍(비공유)을 나눠 세요.', dialogue: [
      dataExplain(
        _valTable(2, sol: true),
        explain: '루이스 구조는 원자들이 전자를 "어떻게 나눠 쓰는지" 그린 **좌석 배치도**예요. ${chem(r'CO_{2}')} 를 예로 들면, C 는 원자가 전자 4개, O 는 6개씩이라 전체 4 + 6 + 6 = **16개(8쌍)** 예요. C 가 옥텟을 채우려면 양쪽 O 와 전자쌍 2개씩을 함께 써야 해서 **2중 결합 2개**, 즉 공유 전자쌍 **4쌍**이 돼요. 남은 8 − 4 = **4쌍**은 O 원자에 2쌍씩 앉아 있는 **비공유 전자쌍**이에요. 이렇게 전체 쌍 수 = 공유 + 비공유 로 검산하면 실수가 줄어요.',
        explainShort: '전체 전자 ÷ 2 = 전체 쌍. ${chem(r'CO_{2}')} : 16개 = 8쌍 → 2중 결합 2개(공유 **4쌍**) + 비공유 **4쌍**.',
        key: ['전체 쌍 = 원자가 전자 합 ÷ 2', '공유 + 비공유 = 전체 쌍'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        _valTable(2, sol: true),
        ask: '같은 방법으로 질소 분자(${chem(r'N_{2}')})의 **공유 전자쌍** 수를 구하면 몇 쌍일까요?',
        askShort: '${chem(r'N_{2}')} 의 공유 전자쌍 수는?',
        opts: [
          q('1쌍', '단일 결합만 하면 N 은 전자가 6개뿐이라 옥텟을 못 채워요. 더 많은 쌍을 함께 써야 해요.', s: '단일 결합으론 옥텟이 안 돼요'),
          q('2쌍', '2중 결합이면 N 이 7개를 가져 아직 하나 모자라요. 질소 원자는 원자가 전자가 5개예요.', s: 'N 은 하나 더 모자라요'),
          q('3쌍', '정답! N 2개의 원자가 전자는 10개(5쌍)예요. 각 N 이 옥텟이 되려면 **3중 결합**(공유 3쌍)을 하고, 남은 2쌍은 N 마다 1쌍씩 비공유 전자쌍이에요.', ok: true),
          q('5쌍', '5쌍은 전체 전자쌍 수예요. 그중 각 N 에 1쌍씩, 2쌍은 결합에 쓰이지 않는 **비공유** 전자쌍이에요.', s: '5쌍은 **전체** 전자쌍'),
        ],
      ),
    ], rule: rule([R('i', 0, 11), R('k', 0, 1)], {'i': 1, 'k': 1}, valid: (p) => (p['k'] == 0 ? _lewis[p['i']!].$2 : _lewis[p['i']!].$3) >= 1, (p) {
      final i = p['i']!, k = p['k']!;
      final (f, sh, lp, how) = _lewis[i];
      final ans = k == 0 ? sh : lp;
      return pi(
        stem: '표는 원소의 원자가 전자 수와 분자 ${chem(f)} 이다. ${chem(f)} 의 루이스 구조에서 **${k == 0 ? '공유 전자쌍' : '비공유 전자쌍'} 수**는? (단, 모든 원자는 옥텟 규칙(H 는 2개)을 만족한다.)',
        q: _valTable(i),
        sol: _valTable(i, sol: true),
        correct: ans,
        wrong: [k == 0 ? lp : sh, sh + lp, ans * 2, ans + 1],
        fill: 1,
        unit: '쌍',
        bubble: '원자가 전자 합 ÷ 2 로 **전체 쌍**을 구하고, 옥텟을 채우는 결합부터 배치해요.',
        steps: ['전체 전자쌍 = ${sh + lp}쌍', '$how → 공유 $sh쌍', '${k == 0 ? '공유' : '비공유'} 전자쌍 = **$ans쌍**  → 정답'],
        trap: '${sh + lp}쌍은 **전체** 전자쌍이에요. 결합에 쓰인 쌍과 원자에 남은 쌍을 나눠 세요.',
      );
    })),
    StepSpec(title: '분자 모양과 분자의 극성', kind: '분자 모양 표', icon: Icons.category_rounded, hint: '중심 원자의 전자쌍 수로 모양을 정하고, 대칭이면 무극성이에요.', dialogue: [
      dataExplain(
        [_shapeTable(_sp[0], sol: true)],
        explain: '분자의 극성은 **줄다리기**로 생각하면 쉬워요. 각 결합에서 전기 음성도가 큰 원자 쪽으로 공유 전자쌍이 끌려가는데, 이 줄들이 **사방으로 대칭**으로 당기면 힘이 상쇄되어 **무극성 분자**가 돼요. ${chem(r'CO_{2}')} 는 직선형이라 양쪽 O 가 정반대로 당기고, ${chem(r'BF_{3}')} 는 평면 삼각형으로 120° 씩 고르게 당겨서 상쇄돼요. 반면 ${chem(r'H_{2}O')} 는 O 의 비공유 전자쌍 때문에 **굽은 형**이라 한쪽으로 쏠려 **극성 분자**예요. 그래서 판단 순서는 "결합에 극성이 있는가 → 모양이 대칭인가" 두 단계예요.',
        explainShort: '결합 극성 = 줄다리기. **대칭**이면 상쇄 → 무극성(${chem(r'CO_{2}')}, ${chem(r'BF_{3}')}). 굽은 형 ${chem(r'H_{2}O')} → **극성**.',
        key: ['대칭 → 무극성', '비공유 전자쌍 있는 중심 원자 → 대개 극성'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_shapeTable(_sp[0], sol: true)],
        ask: '${chem(r'CH_{4}')} 의 H 하나를 Cl 로 바꾼 ${chem(r'CH_{3}Cl')} 은 극성 분자일까요, 무극성 분자일까요?',
        askShort: '${chem(r'CH_{3}Cl')} 은 극성 분자일까?',
        opts: [
          q('극성 분자', '정답! 모양은 사면체지만 C–Cl 과 C–H 의 당기는 힘이 서로 **달라서** 대칭이 깨져요. 그래서 상쇄되지 않고 극성 분자가 돼요. 모양뿐 아니라 **결합의 종류가 모두 같은지**도 봐야 해요.', ok: true),
          q('무극성 분자', '사면체 모양만 보고 무극성이라고 하면 안 돼요. 네 방향의 당김이 **모두 같을 때만** 상쇄되는데, Cl 이 H 보다 훨씬 세게 당겨요.', s: '당기는 힘이 달라 상쇄 안 돼요'),
          q('이온 결합 물질', 'C, H, Cl 은 모두 비금속이라 전자를 **공유**해요. 이온 결합은 금속과 비금속 사이에서 생겨요.', s: '비금속끼리 → 공유 결합'),
        ],
      ),
    ], rule: rule([R('k', 0, 2), R('p', 0, 7)], {'k': 0, 'p': 1}, valid: (p) => [for (final i in _sp[p['p']!]) _hit(p['k']!, i)].any((e) => e), (p) {
      final k = p['k']!, perm = _sp[p['p']!];
      var bits = 0;
      final rows = <int>{};
      for (var i = 0; i < 4; i++) {
        if (_hit(k, perm[i])) {
          bits |= 1 << i;
          rows.add(i);
        }
      }
      final (choices, idx) = setChoices(bits);
      return pi(
        stem: '표는 분자 A ~ D 의 화학식이다. A ~ D 중 **${_askShape[k]}** 만을 있는 대로 고른 것은?',
        q: [_shapeTable(perm)],
        sol: [_shapeTable(perm, sol: true, hi: k == 2 ? const {2} : const {3})],
        correct: idx,
        choices: choices,
        unit: '',
        bubble: '중심 원자의 **전자쌍 수**로 모양을 정한 뒤, 대칭인지 확인해요.',
        steps: [
          for (final pair in const [[0, 1], [2, 3]]) [for (final i in pair) '${'ABCD'[i]} ${_shape[perm[i]].$2} · ${_shape[perm[i]].$4 ? '극성' : '무극성'}'].join('  /  '),
          '정답 = **${choices[idx]}**  → 정답',
        ],
        trap: k == 2 ? '사면체 · 삼각뿔은 입체 구조라 모든 원자가 한 평면에 놓일 수 없어요.' : '극성 결합이 있어도 **대칭**이면 무극성 분자예요(${chem(r'CO_{2}')}, ${chem(r'CCl_{4}')}).',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '전자쌍 반발 이론과 결합각',
  deepHint: '비공유 전자쌍은 공유 전자쌍보다 더 크게 밀어내서 결합각을 줄여요.',
  deep: [
    deepScreen(
      [BarSpec([BarItem(chem(r'CH_{4}'), 109.5, color: kPurple), BarItem(chem(r'NH_{3}'), 107, color: kPurple), BarItem(chem(r'H_{2}O'), 104.5, color: kPurple)], yMax: 120, yStep: 20, yTitle: '결합각 (°)', hi: const {2}, caption: '비공유 전자쌍 0 · 1 · 2개')],
      say: '세 분자 모두 중심 원자 주위에 전자쌍이 4개지만, **비공유 전자쌍**은 한 원자에만 붙어 있어 더 넓게 퍼지고 더 세게 밀어내요. 그래서 비공유 전자쌍이 많을수록 결합각이 작아져요.',
      formula: [ln('반발력 크기', size: 19, color: kGrey, bold: true), ln('비공유–비공유 > 비공유–공유 > 공유–공유', size: 24, bold: true, center: true, color: dPurple)],
      check: [ln('확인  109.5° → 107° → 104.5°', size: 20)],
      subject: '화학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '물성 표 · 이온 결합과 공유 결합',
    stem: '표는 물질 A ~ C 의 성질이다. A ~ C 는 각각 NaCl, ${chem(r'H_{2}O')}, Cu 중 하나이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: const [
      TableSpec([['물질', 'A', 'B', 'C'], ['녹는점 (°C)', '801', '0', '1085'], ['고체 전기 전도', 'X', 'X', 'O'], ['액체 전기 전도', 'O', 'X', 'O']], colFlex: [5, 3, 3, 3]),
    ],
    sol: const [
      TableSpec([['물질', 'A', 'B', 'C'], ['녹는점 (°C)', '801', '0', '1085'], ['고체 전기 전도', 'X', 'X', 'O'], ['액체 전기 전도', 'O', 'X', 'O'], ['정체', 'NaCl', r'$\text{H}_{2}\text{O}$', 'Cu']], colFlex: [5, 3, 3, 3], hiRows: {4: kPurple}),
    ],
    boxes: [
      bx('A 는 이온 결합 물질이다.', true, '고체에선 이온이 고정되어 전기가 안 통하고, 녹이면 이온이 움직여 통하는 **NaCl** 이에요.'),
      bx('B 를 이루는 원자들은 전자를 주고받아 결합한다.', false, 'B 는 ${chem(r'H_{2}O')} 로 전자쌍을 **공유**하는 공유 결합 물질이에요.'),
      bx('C 는 자유 전자가 있어 고체 상태에서 전기 전도성이 있다.', true, 'C 는 금속 Cu 로 **자유 전자**가 전류를 운반해요.'),
    ],
    bubble: '**고체 · 액체 전기 전도성**을 함께 보면 결합 종류가 바로 보여요.',
    trap: '이온 결합 물질도 **고체**에서는 전기가 통하지 않아요. 녹이거나 물에 녹여야 통해요.',
  ),
  multi(
    title: '막대 + 표 · 결합의 극성과 비공유 전자쌍',
    stem: '그래프는 원소의 전기 음성도이고, 표는 분자 (가) ~ (라)이다. 결합의 극성이 **가장 큰** 결합을 가진 분자의 **비공유 전자쌍 수**는?',
    q: const [
      BarSpec([BarItem('H', 2.1, color: kPurple), BarItem('C', 2.5, color: kPurple), BarItem('N', 3.0, color: kPurple), BarItem('O', 3.5, color: kPurple), BarItem('F', 4.0, color: kPurple)], yMax: 5, yStep: 1, yTitle: '전기 음성도'),
      TableSpec([['분자', '(가)', '(나)', '(다)', '(라)'], ['화학식', r'$\text{CH}_{4}$', r'$\text{NH}_{3}$', r'$\text{H}_{2}\text{O}$', 'HF']], colFlex: [3, 3, 3, 3, 3]),
    ],
    sol: const [
      BarSpec([BarItem('H', 2.1, color: kPurple), BarItem('C', 2.5, color: kPurple), BarItem('N', 3.0, color: kPurple), BarItem('O', 3.5, color: kPurple), BarItem('F', 4.0, color: kPurple)], yMax: 5, yStep: 1, yTitle: '전기 음성도', hi: {0, 4}, caption: 'H–F 차이 1.9 (최대)'),
      TableSpec([['분자', '(가)', '(나)', '(다)', '(라)'], ['화학식', r'$\text{CH}_{4}$', r'$\text{NH}_{3}$', r'$\text{H}_{2}\text{O}$', 'HF'], ['차이', '0.4', '0.9', '1.4', '1.9']], colFlex: [3, 3, 3, 3, 3], hiRows: {2: kPurple}),
    ],
    choices: const ['0', '1', '2', '3', '4'],
    answer: 3,
    bubble: '결합한 두 원자의 **전기 음성도 차이**가 클수록 극성이 커요.',
    steps: ['차이 : C–H 0.4 · N–H 0.9 · O–H 1.4 · F–H 1.9', '극성 최대 = HF', 'HF 의 F 에 남은 비공유 전자쌍 = **3**  → 정답'],
    trap: '2 는 ${chem(r'H_{2}O')} 의 비공유 전자쌍이에요. 차이가 가장 큰 결합은 **H–F** 예요.',
  ),
];
