// 단원 원고: 화학Ⅰ · 화학식량과 몰 (아보가드로 수 · 기체 부피 · 화학 반응식의 양적 관계) — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② 원리 납득 자료해석(설명 → 이해 확인) → ③ 수치 변형 풀이 → ④ 실전(학력평가형) → ⑤ 확장(한계 반응물)
import 'kit.dart';

/// (화학식, 분자량, 분자 1개의 원자 수)
const _mols = [(r'H_{2}O', 18, 3), (r'CO_{2}', 44, 3), (r'CH_{4}', 16, 5), (r'NH_{3}', 17, 4), (r'O_{2}', 32, 2), (r'N_{2}', 28, 2), (r'C_{2}H_{6}', 30, 8), (r'NO_{2}', 46, 3)];

/// 기준 기체 A (화학식, 분자량)
const _gasA = [(r'CH_{4}', 16), (r'N_{2}', 28), (r'O_{2}', 32)];

/// 미지 기체 B 의 분자량
const _gasB = [17, 30, 44, 46, 64];

TableSpec _amass({bool sol = false}) => TableSpec([
      const ['원소', 'H', 'C', 'N', 'O'],
      const ['원자량', '1', '12', '14', '16'],
    ], hiRows: sol ? const {1: kPurple} : const {}, caption: '원자량');

TableSpec _gas(String a, int va, int ga, int vb, int gb, {bool sol = false}) => TableSpec([
      ['기체', chem(a), 'B'],
      ['부피 (L)', '$va', '$vb'],
      ['질량 (g)', '$ga', '$gb'],
      if (sol) ['양 (mol)', '${va ~/ 24}', '${vb ~/ 24}'],
    ], hiRows: sol ? const {3: kPurple} : const {}, caption: 't °C, 1 atm · 기체 1 mol 의 부피 24 L');

final moleUnit = UnitSpec(
  area: SciArea.chemistry,
  badge: '화학1-01',
  title: '화학식량과 몰 · 입자를 묶음으로 세기',
  conceptTitle: '개념 · 몰(mol)은 입자를 세는 묶음 단위',
  conceptHint: '원자량 · 분자량과 몰의 뜻을 익히고, 질량 ↔ 몰 ↔ 입자 수 ↔ 기체 부피를 잇는 길을 정리해요.',
  deepLabel: '화학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.edit_rounded, '연필 1다스\n12자루'), (Icons.egg_rounded, '달걀 1판\n30개'), (Icons.blur_on_rounded, '입자 1 mol\n아보가드로 수 개')], caption: '묶음으로 세는 단위')],
      explain: '연필은 **다스**(12자루), 달걀은 **판**(30개)으로 묶어 세지요. 원자 · 분자는 너무 작아서 ${m(r'6.02\times10^{23}')} 개를 한 묶음으로 세는데, 이 묶음이 **1 몰(mol)** 이고 이 수를 **아보가드로 수**(${m(r'N_{\text{A}}')})라고 해요.',
      explainShort: '입자 ${m(r'6.02\times10^{23}')} 개 = **1 mol** (아보가드로 수 ${m(r'N_{\text{A}}')})',
      say: '물 분자 **2 mol** 에는 물 분자가 몇 개 들어 있을까요?',
      reply: '${m(r'2N_{\text{A}}')} 개예요',
      then: '맞아요! 몰 수에 ${m(r'N_{\text{A}}')} 를 곱하면 입자 수예요. 이번엔 질량과 몰을 이어 볼게요.',
    ),
    learnScreen(
      more: true,
      [_amass()],
      intro: '원자량과 분자량은 **상대적인 질량**이에요.',
      points: ['원자량: 탄소(C) = 12 를 기준으로 정한 원자의 상대 질량', '분자량 = 분자를 이루는 원자의 원자량 합 (${chem(r'H_{2}O')} = 2 + 16 = 18)', '물질 1 mol 의 질량 = **화학식량 g**', '몰 = 질량 ÷ 화학식량'],
      tone: kPurple,
    ),
    learnScreen(
      [FlowSpec(const [FlowNode('질량 (g)', sub: '÷ 화학식량', icon: Icons.scale_rounded), FlowNode('양 (mol)', sub: '모든 계산의 중심', icon: Icons.inventory_2_rounded), FlowNode('입자 수', sub: r'× $N_{\text{A}}$', icon: Icons.blur_on_rounded)], edges: ['÷ 화학식량', r'× $N_{\text{A}}$'], hi: {1}, title: '몰을 중심으로 바꾸기')],
      intro: '어떤 양이든 **몰(mol)** 로 먼저 바꾸면 쉬워요.',
      points: ['질량 → 몰: 화학식량으로 나누기', '몰 → 입자 수: ${m(r'N_{\text{A}}')} 곱하기', '기체: 같은 온도 · 압력에서 1 mol 의 부피는 **종류와 관계없이 같아요**', '분자 1개의 원자 수 × 분자의 몰 = **원자의 몰**'],
      tone: kPurple,
    ),
    talkScreen(
      [IconSceneSpec([(Icons.water_drop_rounded, '${chem(r'H_{2}O')} 18 g\n= 1 mol'), (Icons.cloud_rounded, '${chem(r'CO_{2}')} 44 g\n= 1 mol')])],
      ask: '물 18 g 과 이산화 탄소 44 g 의 **분자 수**는 어느 쪽이 더 많을까요?',
      reply: '둘 다 1 mol 이라 같아요',
      confirm: '정답! 질량은 달라도 **몰이 같으면 분자 수도 같아요**. 원자 수도 둘 다 3 mol 로 같아요.',
      summary: '질량 ÷ 화학식량 = 몰 → 입자 수 · 부피',
    ),
  ],
  steps: [
    StepSpec(title: '질량 → 몰 → 원자 수', kind: '원자량 표', icon: Icons.table_chart_rounded, hint: '원자량 표로 분자량을 구하고, 질량을 몰로 바꾼 뒤 원자의 몰까지 구해요.', dialogue: [
      dataExplain(
        [_amass(sol: true)],
        explain: '달걀을 "한 판(30개)" 으로 세듯, 원자·분자는 너무 작아서 ${m(r'6.02 \times 10^{23}')} 개를 **1 mol** 이라는 묶음으로 세요. 1 mol 의 질량은 분자량에 g 을 붙인 값이라, ${chem(r'CO_{2}')} 의 분자량 12 + 16 × 2 = **44** 를 쓰면 44 g 이 1 mol 이에요. 그러니 88 g 은 88 ÷ 44 = **2 mol** 이에요. 분자 1개 안에는 C 1개와 O 2개, 모두 **원자 3개**가 들어 있어요. 분자 묶음이 2개면 원자 묶음은 3배인 **6 mol** 이 되는 거예요. 이 표에서 원자량을 읽어 분자량을 만들고, 질량 ÷ 분자량 → × 원자 수 순서로 가요.',
        explainShort: '${chem(r'CO_{2}')} = 44 → 88 g = **2 mol**. 원자 3개씩 → 원자 **6 mol**',
        key: ['몰 = 질량 ÷ 분자량', '원자의 몰 = 분자의 몰 × 분자 1개의 원자 수'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_amass(sol: true)],
        ask: '${chem(r'H_{2}O')} 36 g 에 들어 있는 **수소 원자**는 몇 mol 일까요?',
        askShort: '${chem(r'H_{2}O')} 36 g 속 수소 원자는 몇 mol?',
        opts: [
          q('2 mol', '2 mol 은 ${chem(r'H_{2}O')} **분자**의 양이에요. 분자 1개에 수소 원자가 2개씩 들어 있으니 한 번 더 곱해야 해요.', s: '2 mol 은 **분자**의 양이에요'),
          q('4 mol', '정답! 36 ÷ 18 = 2 mol 의 분자, 수소는 2개씩이니 2 × 2 = 4 mol. 먼저 **분자의 몰**, 그다음 **원자 수를 곱하기** — 이 순서가 핵심이에요.', ok: true, s: '정답! 2 mol × 2 = **4 mol**'),
          q('6 mol', '6 mol 은 수소와 산소를 합친 **전체 원자**의 양이에요. 질문은 수소 원자만이에요.', s: '6 mol 은 **전체 원자**예요'),
          q('36 mol', '36 은 질량(g)이에요. 질량을 그대로 몰로 쓰면 안 되고, 먼저 분자량 18 로 나눠야 해요.', s: '질량 ÷ 분자량부터!'),
        ],
      ),
    ], rule: rule([R('i', 0, 7), R('n', 1, 4)], {'i': 1, 'n': 2}, (p) {
      final (f, mw, at) = _mols[p['i']!];
      final n = p['n']!, g = mw * n, ans = n * at;
      return pi(
        stem: '${chem(f)} **$g g** 에 들어 있는 **전체 원자**의 양(mol)은? (원자량은 표와 같다.)',
        q: [_amass()],
        sol: [_amass(sol: true)],
        correct: ans,
        wrong: [n, at, ans + n, ans - n],
        fill: 1,
        unit: 'mol',
        bubble: '분자량 → 분자의 몰 → **원자 수 곱하기** 순서로 가요.',
        steps: ['${chem(f)} 의 분자량 = $mw', '분자의 양 = $g ÷ $mw = $n mol', '원자의 양 = $n × $at = **$ans mol**  → 정답'],
        trap: '$n mol 은 **분자**의 양이에요. 분자 1개에 원자가 $at개 들어 있어요.',
      );
    })),
    StepSpec(title: '같은 온도 · 압력의 기체 부피', kind: '기체 측정 표', icon: Icons.science_rounded, hint: '기체의 부피로 몰을 구하고, 질량 ÷ 몰로 미지 기체의 분자량을 구해요.', dialogue: [
      dataExplain(
        [_gas(r'O_{2}', 24, 32, 48, 128, sol: true)],
        explain: '풍선 여러 개에 서로 다른 기체를 같은 온도 · 압력으로 채웠다고 해 볼게요. **아보가드로 법칙**에 따르면 같은 부피 안에는 기체 종류와 관계없이 **같은 수의 분자**가 들어 있어요. 기체 분자 사이 거리가 분자 크기보다 훨씬 커서, 부피를 정하는 것은 분자 "크기" 가 아니라 분자 "개수" 이기 때문이에요. 이 조건에서 1 mol 이 24 L 이면, B 48 L 은 48 ÷ 24 = **2 mol** 이에요. 2 mol 이 128 g 이니 B 1 mol 은 128 ÷ 2 = 64 g, 즉 **분자량 64** 예요. 표에서는 부피 → 몰, 질량 ÷ 몰 → 분자량 순서로 읽어요.',
        explainShort: '같은 T · P, 같은 부피 → 같은 분자 수. B 48 L = **2 mol**, 128 ÷ 2 = **64**',
        key: ['몰 = 부피 ÷ 24 L', '분자량 = 질량 ÷ 몰', '밀도 비 = 분자량 비 (같은 T · P)'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_gas(r'O_{2}', 24, 32, 48, 128, sol: true)],
        ask: '같은 부피(1 L)의 질량을 비교하면, B 는 ${chem(r'O_{2}')} 의 몇 배일까요?',
        askShort: '같은 부피일 때 B 는 ${chem(r'O_{2}')} 의 몇 배 무거울까?',
        opts: [
          q('0.5배', '0.5배는 비를 거꾸로 나눈 값(32 ÷ 64)이에요. B 의 분자량이 더 크니 B 가 더 **무거워야** 해요.', s: '거꾸로 나눴어요. B 가 더 무거워요'),
          q('1배', '같은 부피에 분자 **수**가 같다는 것이지 질량이 같다는 뜻은 아니에요. 분자 1개의 질량이 다르면 전체 질량도 달라요.', s: '같은 것은 분자 **수**, 질량은 달라요'),
          q('2배', '정답! 같은 부피 = 같은 분자 수라서 질량 비는 분자 1개 질량 비, 즉 **밀도 비 = 분자량 비** = 64 : 32 = 2 예요.', ok: true, s: '정답! 64 : 32 = **2배**'),
          q('4배', '4배는 B 전체 128 g 을 ${chem(r'O_{2}')} 32 g 과 바로 비교한 값이에요. B 는 48 L 로 부피가 달라서 같은 부피로 맞춰 비교해야 해요.', s: '부피를 맞춰 비교해야 해요'),
        ],
      ),
    ], rule: rule([R('a', 0, 2), R('b', 0, 4), R('na', 1, 2), R('nb', 1, 3)], {'a': 2, 'b': 2, 'na': 1, 'nb': 2}, (p) {
      final (fa, ma) = _gasA[p['a']!];
      final mb = _gasB[p['b']!], na = p['na']!, nb = p['nb']!;
      final va = 24 * na, vb = 24 * nb, ga = ma * na, gb = mb * nb;
      return pi(
        stem: '표는 같은 온도와 압력에서 기체 ${chem(fa)} 와 기체 B 의 부피와 질량이다. 이 조건에서 기체 1 mol 의 부피는 24 L 이다. **B 의 분자량**은?',
        q: [_gas(fa, va, ga, vb, gb)],
        sol: [_gas(fa, va, ga, vb, gb, sol: true)],
        correct: mb,
        wrong: [gb, ma, if (nb != na) mb * nb ~/ na, mb + 2],
        fill: 2,
        unit: '',
        bubble: 'B 의 **부피로 몰**을 먼저 구한 뒤 질량을 몰로 나눠요.',
        steps: ['B 의 양 = $vb ÷ 24 = $nb mol', 'B 1 mol 의 질량 = $gb ÷ $nb = $mb g', 'B 의 분자량 = **$mb**  → 정답'],
        trap: '$gb 는 B **전체의 질량**이에요. 1 mol 당 질량으로 바꿔야 분자량이에요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '한계 반응물과 반응 전후 전체 몰수',
  deepHint: '화학 반응식의 계수 비 = 몰 비. 먼저 바닥나는 반응물이 생성물의 양을 정해요 — 화학Ⅰ 다음 단원 미리보기.',
  deep: [
    deepScreen(
      [TableSpec([
        ['물질', chem(r'N_{2}'), chem(r'H_{2}'), chem(r'NH_{3}'), '전체'],
        ['반응 전 (mol)', '2', '3', '0', '5'],
        ['반응 (mol)', '−1', '−3', '+2', ''],
        ['반응 후 (mol)', '1', '0', '2', '3'],
      ], hiRows: const {3: kPurple}, caption: r'$\text{N}_{2} + 3\text{H}_{2} \rightarrow 2\text{NH}_{3}$')],
      say: '반응식의 **계수 비 = 반응하는 몰 비**예요. ${chem(r'H_{2}')} 3 mol 은 ${chem(r'N_{2}')} 1 mol 과만 반응하니, 먼저 바닥나는 ${chem(r'H_{2}')} 가 **한계 반응물**이에요.',
      formula: [ln('계수 비 = 몰 비', size: 19, color: kGrey, bold: true), ln(r'$\text{N}_{2} : \text{H}_{2} : \text{NH}_{3} = 1 : 3 : 2$', size: 28, bold: true, center: true, color: dPurple)],
      check: [ln('확인  전체 몰수 5 mol → 3 mol', size: 19), ln('기체 부피도 같은 비율로 줄어요 (같은 T · P)', size: 20)],
      subject: '화학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '실린더 기체 표 · 분자 수 · 밀도 · 원자 수',
    stem: '표는 같은 온도와 압력에서 실린더 (가), (나)에 들어 있는 기체에 대한 자료이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은? (H, C, O 의 원자량은 각각 1, 12, 16 이다.)',
    q: [
      TableSpec([
        ['실린더', '(가)', '(나)'],
        ['기체', chem(r'CH_{4}'), chem(r'O_{2}')],
        ['질량 (g)', '16', '64'],
        ['부피 (L)', '24', '48'],
      ]),
    ],
    sol: [
      TableSpec([
        ['실린더', '(가)', '(나)'],
        ['기체', chem(r'CH_{4}'), chem(r'O_{2}')],
        ['양 (mol)', '1', '2'],
        ['원자 (mol)', '5', '4'],
      ], hiRows: const {2: kPurple, 3: kRed}),
    ],
    boxes: [
      bx('분자 수는 (나)가 (가)의 2배이다.', true, '(가) 16 ÷ 16 = 1 mol, (나) 64 ÷ 32 = 2 mol 이에요.'),
      bx('기체의 밀도는 (가)가 (나)보다 크다.', false, '같은 T · P 에서 밀도 비 = 분자량 비 = 16 : 32 → (나)가 더 커요.'),
      bx('전체 원자 수는 (가)가 (나)보다 많다.', true, '(가) 1 × 5 = 5 mol, (나) 2 × 2 = 4 mol 이에요.'),
    ],
    bubble: '질량 → **분자의 몰** → **원자의 몰** 순서로 두 실린더를 비교해요.',
    trap: '분자 수가 적어도 분자 1개의 원자 수가 많으면 **원자 수는 더 많을 수 있어요**.',
  ),
  multi(
    title: '막대 + 표 · 한계 반응물과 생성물의 질량',
    stem: '그래프는 반응 전 기체의 양이고, 표는 분자량이다. 반응 ${chem(r'2H_{2}')} + ${chem(r'O_{2}')} → ${chem(r'2H_{2}O')} 이 완결되었을 때 생성된 ${chem(r'H_{2}O')} 의 **질량**은?',
    q: [
      BarSpec([BarItem(chem(r'H_{2}'), 4, color: kPurple), BarItem(chem(r'O_{2}'), 1, color: kOrange)], yMax: 5, yStep: 1, yTitle: '반응 전 양 (mol)'),
      TableSpec([['물질', chem(r'H_{2}'), chem(r'O_{2}'), chem(r'H_{2}O')], ['분자량', '2', '32', '18']]),
    ],
    sol: [
      BarSpec([BarItem(chem(r'H_{2}'), 4, color: kPurple), BarItem(chem(r'O_{2}'), 1, color: kOrange)], yMax: 5, yStep: 1, yTitle: '반응 전 양 (mol)', hi: const {1}, caption: '한계 반응물 = ${chem(r"O_{2}")} 1 mol'),
      TableSpec([['물질', chem(r'H_{2}'), chem(r'O_{2}'), chem(r'H_{2}O')], ['분자량', '2', '32', '18']], hiRows: const {1: kPurple}),
    ],
    choices: const ['18 g', '36 g', '54 g', '72 g', '90 g'],
    answer: 1,
    bubble: '계수 비 2 : 1 로 **먼저 바닥나는 반응물**부터 찾아요.',
    steps: ['${chem(r"O_{2}")} 1 mol 은 ${chem(r"H_{2}")} 2 mol 과 반응 → ${chem(r"O_{2}")} 가 한계 반응물', '생성된 ${chem(r"H_{2}O")} = ${chem(r"O_{2}")} × 2 = 2 mol', '2 × 18 = **36 g**  → 정답'],
    trap: '72 g 은 ${chem(r"H_{2}")} 4 mol 이 모두 반응한다고 본 값이에요. ${chem(r"O_{2}")} 가 1 mol 밖에 없어요.',
  ),
];
