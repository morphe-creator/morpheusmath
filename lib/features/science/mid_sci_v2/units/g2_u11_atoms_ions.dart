// 과학 2 · (11) 물질의 구성 (9과11-01~04) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g2u11_math/g2u11_math.dart';

const _atm = StudyImage('assets/images/mid_science/v2/msci_g2u11_atoms.webp', '원자 모형(원자핵과 전자), 물 · 이산화 탄소 분자 모형');
const _ion = StudyImage('assets/images/mid_science/v2/msci_g2u11_ions.webp', '전기 분해 장치와 양이온 · 음이온의 이동');
const _hi = Color(0xFF7B4FD1);

// Step 1: 이온의 양성자 수 · 전자 수
const _ionList = [(11, 1), (12, 2), (13, 3), (19, 1), (20, 2), (8, -2), (9, -1), (16, -2), (17, -1)];
String _chg(int c) => c > 0 ? (c == 1 ? '+1' : '+$c') : '−${-c}';
List<List<String>> _ionRows(int i, int q, {bool answer = false}) {
  final (p, c) = _ionList[i];
  final e = p - c;
  return [
    ['입자', '양성자 수', '전자 수', '전하'],
    ['원자 A', '$p', '$p', '0'],
    ['A의 이온', q == 0 ? '$p' : (answer ? '$p' : '?'), q == 0 ? (answer ? '$e' : '?') : '$e', _chg(c)],
  ];
}

// Step 2: 이온의 이동 (보라색 이온은 (−)극 쪽, 파란색 이온은 (+)극 쪽으로)
GraphSpec _migGraph(int a, int b, {int? at}) => GraphSpec(
      tMax: 12,
      vMax: 36,
      tStep: 2,
      vStep: 4,
      xTitle: '시간 (분)',
      yTitle: '처음 위치에서 이동한 거리 (mm)',
      shapes: [
        GLine([(0, 0), (12, (12 * a).toDouble())], const Color(0xFF7B4FD1)),
        GLine([(0, 0), (12, (12 * b).toDouble())], const Color(0xFF2F6FDE)),
        GDots([for (var t = 0; t <= 12; t += 4) (t.toDouble(), (a * t).toDouble())], const Color(0xFF4E2E94)),
        GDots([for (var t = 0; t <= 12; t += 4) (t.toDouble(), (b * t).toDouble())], const Color(0xFF1D4FA8)),
        if (at != null) GLine([(at.toDouble(), 0), (at.toDouble(), (a * at).toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: at == null
          ? const []
          : [
              GLabel(at.toDouble(), (a * at).toDouble(), '보라 ${a * at} mm', color: const Color(0xFF7B4FD1), anchor: Alignment.bottomRight),
              GLabel(at.toDouble(), (b * at).toDouble(), '파랑 ${b * at} mm', color: const Color(0xFF2F6FDE), anchor: Alignment.topLeft),
            ],
      caption: '보라색 선: 보라색 이온 · 파란색 선: 파란색 이온 (서로 반대 방향으로 이동)',
    );

// Step 3: 분자 1개를 이루는 원자 수
const _mol = ['물 H₂O', '이산화 탄소 CO₂', '암모니아 NH₃', '메테인 CH₄'];
const _fml = ['H₂O', 'CO₂', 'NH₃', 'CH₄'];
const _atoms = [3, 3, 4, 5];
const _hCount = [2, 0, 3, 4];
BarSpec _molBars({Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem(_fml[i], _atoms[i].toDouble())],
      yMax: 6,
      yStep: 1,
      yTitle: '분자 1개의 원자 수 (개)',
      hi: hi,
      caption: '분자 1개를 이루는 원자의 수',
    );

final g2u11 = UnitSpec(
  area: SciArea.chemistry,
  badge: '중과 (11)',
  book: '과학 2',
  title: '물질의 구성',
  standards: const ['9과11-01', '9과11-02', '9과11-03', '9과11-04'],
  study: const [
    StudyScreen(image: _ion, tag: StudyTag.example, headline: '물에 전기를 흘리면 기체가 나와요!', steps: [
      '물에 전류를 흘리면 (−)극에서는 수소, (+)극에서는 산소가 나와요.',
      '물은 더 간단한 물질로 나뉘는 거예요.',
      '물질을 이루는 기본 성분은 무엇일까요?',
    ]),
    StudyScreen(image: _atm, tag: StudyTag.term, headline: '**원소**와 원소 기호', steps: [
      '**원소**: 더 이상 다른 물질로 분해되지 않는 물질의 기본 성분',
      '수소 H · 산소 O · 탄소 C · 질소 N · 나트륨 Na · 철 Fe처럼 기호로 나타내요.',
      '두 가지 이상의 원소가 결합한 물질은 **화합물**이에요 (물, 소금).',
      '불꽃 반응 색과 선 스펙트럼으로 원소를 구별할 수 있어요.',
    ], terms: ['원소', '원소 기호', '화합물']),
    StudyScreen(image: _atm, tag: StudyTag.principle, headline: '**원자**의 구조', steps: [
      '**원자**: 물질을 이루는 기본 입자 — (+)전하의 **원자핵**과 (−)전하의 **전자**',
      '원자핵 속 양성자 수 = 전자 수 → 원자는 전기적으로 **중성**이에요.',
      '양성자 수(원자 번호)가 원소의 종류를 정해요.',
    ], terms: ['원자', '원자핵', '전자', '양성자']),
    StudyScreen(image: _atm, tag: StudyTag.principle, headline: '**분자**와 화학식, 주기율표', steps: [
      '**분자**: 물질의 성질을 나타내는 가장 작은 입자 — 원자들이 결합해 만들어요.',
      '화학식: 물 H₂O, 이산화 탄소 CO₂, 암모니아 NH₃ — 작은 숫자는 원자 수',
      '**주기율표**의 같은 세로줄(족) 원소는 화학적 성질이 비슷해요.',
    ], terms: ['분자', '화학식', '주기율표']),
    StudyScreen(image: _ion, tag: StudyTag.term, headline: '전자를 잃거나 얻으면 **이온**!', steps: [
      '**양이온**: 전자를 잃어 (+)전하 — Na⁺, Mg²⁺',
      '**음이온**: 전자를 얻어 (−)전하 — Cl⁻, O²⁻',
      '전류를 흘리면 양이온은 (−)극으로, 음이온은 (+)극으로 이동해요.',
      '앙금 생성 반응으로 특정 이온을 확인할 수 있어요 (Ag⁺ + Cl⁻ → 흰 앙금).',
    ], terms: ['이온', '양이온', '음이온', '앙금']),
  ],
  dialogue: const [
    DialogueTurn(image: _ion, ask: '물을 전기 분해할 때 (−)극에서 나오는 기체는?', choices: ['수소', '산소', '질소'], correct: 0,
        hints: {1: '산소는 (+)극에서 나와요.', 2: '물에는 질소가 들어 있지 않아요.'}, right: '맞아요! (−)극에서 **수소**, (+)극에서 산소가 나와요.'),
    DialogueTurn(image: _atm, ask: '원자가 전기적으로 중성인 까닭은?', choices: ['양성자 수와 전자 수가 같아서', '전자가 없어서', '원자핵이 없어서'], correct: 0,
        hints: {1: '원자에는 전자가 있어요.', 2: '원자 중심에는 원자핵이 있어요.'}, right: '정답! (+)전하와 (−)전하의 양이 **같아서** 중성이에요.'),
    DialogueTurn(image: _atm, ask: '이산화 탄소 CO₂ 분자 1개를 이루는 원자 수는?', choices: ['2개', '3개', '4개'], correct: 1,
        hints: {0: '탄소 1개와 산소 2개를 모두 세요.', 2: '산소는 2개예요.'}, right: '맞아요! C 1개 + O 2개 = **3개**'),
    DialogueTurn(image: _ion, ask: '전자 1개를 잃은 나트륨 원자는?', choices: ['Na⁺', 'Na⁻', 'Na'], correct: 0,
        hints: {1: '(−)전하인 전자를 잃으면 (+)가 남아요.', 2: '전자를 잃었으니 더는 중성이 아니에요.'}, right: '정답! (−)를 잃었으니 **양이온 Na⁺**이 돼요.'),
    DialogueTurn(image: _ion, ask: '전류를 흘리면 Cl⁻은 어느 극으로 갈까요?', choices: ['(+)극', '(−)극', '움직이지 않아요'], correct: 0,
        hints: {1: '같은 전하끼리는 밀어내요.', 2: '전하를 띤 이온은 전극으로 끌려가요.'}, right: '맞아요! 음이온은 반대 전하인 **(+)극**으로 이동해요.'),
  ],
  steps: [
    StepSpec(
      title: '이온의 양성자 수와 전자 수',
      kind: '표 자료 · 이온 형성',
      icon: Icons.table_chart_rounded,
      hint: '양성자 수는 변하지 않고, 전자를 잃거나 얻은 만큼 전하가 생겨요.',
      talks: [
        DataTalk(
          lead: '원자는 양성자 수와 전자 수가 같아 전기적으로 중성이에요. **전자를 잃으면 양이온**, 얻으면 음이온이 돼요.',
          materials: [TableSpec(_ionRows(0, 0))],
          ask: '원자 A(양성자 11개)가 +1인 이온이 되면 전자 수는?',
          choices: const ['10개', '11개', '12개'],
          correct: 0,
          hints: const {1: '전하가 생겼으니 전자 수가 변했어요.', 2: '전자를 얻으면 (−)전하가 돼요.'},
          explain: '+1 → 전자 1개를 잃음, 11 − 1 = **10개**',
          keyPoint: '전자 수 = 양성자 수 − 전하',
        ),
        DataTalk(
          lead: '이온이 될 때 이동하는 것은 **전자**뿐이에요. 원자핵 속 양성자는 그대로라서 원소의 종류는 바뀌지 않아요.',
          materials: [TableSpec(_ionRows(0, 0, answer: true), hiRows: {2: _hi})],
          ask: '이온이 될 때 변하지 않는 것은?',
          choices: const ['양성자 수', '전자 수', '전하'],
          correct: 0,
          hints: const {1: '전자는 잃거나 얻어요.', 2: '0에서 +1로 바뀌었어요.'},
          explain: '원자핵은 그대로! **양성자 수**는 변하지 않고 전자만 이동해요.',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('i', [0, 1, 2, 3, 4, 5, 6, 7, 8]), ParamRange('q', [0, 1])],
        defaults: const {'i': 6, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final i = p['i']!, q = p['q']!;
          final (pr, c) = _ionList[i];
          final e = pr - c;
          final kind = c > 0 ? '전자 $c개를 잃었으므로' : '전자 ${-c}개를 얻었으므로';
          return PracticeInstance(
            stem: q == 0 ? '표는 원자 A와 A의 이온을 나타낸 것이다. A의 이온의 **전자 수**는 몇 개인가?' : '표는 원자 A와 A의 이온을 나타낸 것이다. A의 이온의 **양성자 수**는 몇 개인가?',
            questionMaterials: [TableSpec(_ionRows(i, q))],
            solutionMaterials: [TableSpec(_ionRows(i, q, answer: true), hiRows: {2: _hi}, caption: '해설: 양성자 수는 그대로, 전자만 이동')],
            correct: q == 0 ? e : pr,
            distractors: q == 0 ? [pr + c, pr] : [e, e - c.abs(), pr + c.abs()],
            fillStep: 1,
            unit: '개',
            solution: q == 0
                ? [SolStep('전하 ${_chg(c)} → $kind'), SolStep('전자 수 = $pr − (${_chg(c)}) = **$e개**')]
                : [SolStep('이온이 되어도 원자핵은 변하지 않아요.'), SolStep('양성자 수 = 원자 A와 같은 **$pr개**')],
            trap: q == 0 ? (c > 0 ? '(+)이온은 전자를 **잃은** 것 — 더하지 않기.' : '(−)이온은 전자를 **얻은** 것 — 빼지 않기.') : '이온의 전자 수($e개)를 양성자 수로 착각하지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '이온의 이동 거리',
      kind: '선그래프 · 이온의 이동',
      icon: Icons.show_chart_rounded,
      hint: '두 이온은 서로 반대쪽 극으로 움직이므로 떨어진 거리는 두 거리의 합이에요.',
      talks: [
        DataTalk(
          lead: '전류를 흘리면 이온은 **반대 전하를 띤 극** 쪽으로 끌려가요. 양이온은 (−)극으로, 음이온은 (+)극으로 움직여요.',
          materials: [_migGraph(2, 1)],
          ask: '보라색 이온(MnO₄⁻)은 어느 극 쪽으로 이동할까요?',
          choices: const ['(+)극', '(−)극'],
          correct: 0,
          hints: const {1: 'MnO₄⁻은 (−)전하를 띤 음이온이에요.'},
          explain: '음이온은 **(+)극**으로, 파란색 Cu²⁺(양이온)는 (−)극으로 이동해요.',
        ),
        DataTalk(
          lead: '두 이온은 **서로 반대 방향**으로 움직여요. 그래서 둘 사이의 거리는 각자 이동한 거리를 더한 값이에요.',
          materials: [_migGraph(2, 1, at: 8)],
          ask: '8분 뒤 두 이온은 처음 위치에서 서로 몇 mm 떨어질까요?',
          choices: const ['8 mm', '16 mm', '24 mm'],
          correct: 2,
          hints: const {0: '8 mm는 파란색 이온 하나의 거리예요.', 1: '16 mm는 보라색 이온 하나의 거리예요.'},
          explain: '반대 방향이므로 16 + 8 = **24 mm**',
          keyPoint: '반대 방향 이동 → 두 거리를 더해요',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('a', [1, 2, 3]), ParamRange('b', [1, 2]), ParamRange('t', [4, 8, 12]), ParamRange('q', [0, 1])],
        defaults: const {'a': 2, 'b': 1, 't': 8, 'q': 1},
        valid: (p) => p['a'] != p['b'],
        build: (p) {
          final a = p['a']!, b = p['b']!, t = p['t']!, q = p['q']!;
          final ans = q == 0 ? a * t : (a + b) * t;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 전류를 흘린 뒤 보라색 이온과 파란색 이온이 이동한 거리이다. **$t분** 동안 보라색 이온이 이동한 거리는 몇 mm인가?'
                : '그래프는 전류를 흘린 뒤 반대 방향으로 이동하는 보라색 이온과 파란색 이온의 이동 거리이다. **$t분** 뒤 두 이온 사이의 거리는 몇 mm 늘어나는가?',
            questionMaterials: [_migGraph(a, b)],
            solutionMaterials: [_migGraph(a, b, at: t)],
            correct: ans,
            distractors: q == 0 ? [b * t, (a + b) * t, a * (t + 4)] : [a * t, b * t, (a - b).abs() * t],
            fillStep: 4,
            unit: 'mm',
            solution: [
              SolStep('$t분 동안 보라색 ${a * t} mm, 파란색 ${b * t} mm'),
              if (q == 0) SolStep('보라색 이온: **$ans mm**') else SolStep('반대 방향이므로 ${a * t} + ${b * t} = **$ans mm**'),
            ],
            trap: q == 0 ? '다른 색 이온의 선을 읽지 않기 — 선의 색을 확인해요.' : '두 이온은 반대 방향! 거리를 빼지 말고 더해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '분자 속 원자 수 세기',
      kind: '막대그래프 · 화학식',
      icon: Icons.bar_chart_rounded,
      hint: '분자 1개의 원자 수에 분자 수를 곱해요. 원소 기호 뒤의 작은 숫자가 원자 수예요.',
      talks: [
        DataTalk(
          lead: '분자는 원자가 결합해 만들어져요. 화학식에서 원소 기호 뒤의 **작은 숫자**가 그 원자의 개수예요(없으면 1개).',
          materials: [_molBars()],
          ask: '분자 1개를 이루는 원자 수가 가장 많은 것은?',
          choices: const ['물', '암모니아', '메테인'],
          correct: 2,
          hints: const {0: '물은 3개예요.', 1: '암모니아는 4개예요.'},
          explain: '메테인 CH₄ = C 1개 + H 4개 = **5개**',
        ),
        DataTalk(
          lead: '분자 여러 개의 원자 수는 **분자 1개의 원자 수 × 분자 수**로 구해요. 막대에서 물 분자 1개의 원자 수를 읽어요.',
          materials: [_molBars(hi: {0})],
          ask: '물 분자 3개를 이루는 원자는 모두 몇 개일까요?',
          choices: const ['3개', '6개', '9개'],
          correct: 2,
          hints: const {0: '3개는 분자 1개의 원자 수예요.', 1: '6개는 수소 원자만 센 값이에요.'},
          explain: '3개 × 분자 3개 = **9개** (수소 6개 + 산소 3개)',
          keyPoint: '전체 원자 수 = 분자 1개의 원자 수 × 분자 수',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 그래프 해석',
        params: const [ParamRange('m', [0, 1, 2, 3]), ParamRange('n', [2, 3, 5]), ParamRange('q', [0, 1])],
        defaults: const {'m': 2, 'n': 3, 'q': 0},
        valid: (p) => !(p['q'] == 1 && p['m'] == 1),
        build: (p) {
          final m = p['m']!, n = p['n']!, q = p['q']!;
          final ans = q == 0 ? _atoms[m] * n : _hCount[m] * n;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 분자 1개를 이루는 원자 수이다. **${_mol[m]}** 분자 **$n개**를 이루는 원자는 모두 몇 개인가?'
                : '그래프는 분자 1개를 이루는 원자 수이다. **${_mol[m]}** 분자 **$n개**에 들어 있는 **수소 원자**는 몇 개인가?',
            questionMaterials: [_molBars()],
            solutionMaterials: [_molBars(hi: {m})],
            correct: ans,
            distractors: q == 0 ? [_atoms[m], _atoms[m] + n, _hCount[m] * n] : [_atoms[m] * n, _hCount[m], _hCount[m] + n],
            fillStep: n,
            unit: '개',
            solution: [
              SolStep('${_mol[m]} 분자 1개: 원자 ${_atoms[m]}개 (수소 ${_hCount[m]}개)'),
              if (q == 0) SolStep('${_atoms[m]} × $n = **$ans개**') else SolStep('수소만: ${_hCount[m]} × $n = **$ans개**'),
            ],
            trap: q == 0 ? '분자 1개의 원자 수에서 멈추지 말고 분자 수를 곱해요.' : '수소 원자만 세요 — 다른 원자까지 세지 않기.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '전자 수 바꾸기 실험',
      guide: '양성자 11개인 나트륨(Na)의 전자 수를 바꿔 봐요. 언제 양이온, 중성 원자, 음이온이 될까요?',
      varLabel: '전자 수',
      unit: '개',
      min: 8,
      max: 13,
      step: 1,
      zones: const [
        LabZone('양이온', 8, 11, Color(0xFFF2B8B8), '전자가 양성자보다 적어 (+)전하를 띠어요. Na는 실제로 전자 1개를 잃어 Na⁺이 돼요.'),
        LabZone('중성 원자', 11, 12, Color(0xFFE6E2F2), '양성자 11개 = 전자 11개, 전하의 합이 0이에요.'),
        LabZone('음이온', 12, 13.01, Color(0xFFB8CCF2), '전자가 양성자보다 많아 (−)전하를 띠어요.'),
      ],
      readouts: [LabReadout('양성자 수', '개', (x) => 11, 13), LabReadout('전자 수', '개', (x) => x, 13)],
      missions: [
        LabMission('Na⁺ 만들기 (전자 10개)', (x, s) => x.round() == 10),
        LabMission('세 상태 모두 확인하기', (x, s) => s.length >= 3),
      ],
    ),
    const SortSpec(
      title: '원소 · 화합물 분류 놀이',
      guide: '물질 카드를 골라 한 가지 원소로 된 것과 두 가지 이상의 원소로 된 것으로 나눠 봐요!',
      bins: ['원소', '화합물'],
      items: [
        SortItem('산소 O₂', 0, '산소 원자로만 되어 있어요.'),
        SortItem('철 Fe', 0, '철 원소 한 가지예요.'),
        SortItem('수소 H₂', 0, '수소 원자로만 되어 있어요.'),
        SortItem('금 Au', 0, '금 원소 한 가지예요.'),
        SortItem('물 H₂O', 1, '수소와 산소가 결합했어요.'),
        SortItem('CO₂', 1, '탄소와 산소가 결합한 이산화 탄소예요.'),
        SortItem('소금 NaCl', 1, '나트륨과 염소가 결합했어요.'),
        SortItem('NH₃', 1, '질소와 수소가 결합한 암모니아예요.'),
      ],
    ),
  ],
  mathStyle: g2u11MathStyle,
  deepTitle: '화학 맛보기 · 화학 결합',
  deep: const [
    DeepScreen(
      image: _ion,
      headline: '고등 **화학**에서는 원자들이 어떻게 결합하는지 배워요.',
      cards: [
        ('이온 결합', '양이온과 음이온이 전기적 인력으로 결합 — 소금(NaCl) 결정'),
        ('공유 결합', '원자들이 전자를 함께 나눠 가지며 결합 — 물(H₂O), 이산화 탄소(CO₂) 분자'),
      ],
      ask: 'Na⁺과 Cl⁻이 끌어당겨 만드는 결합은?',
      choices: ['이온 결합', '공유 결합', '금속 결합'],
      correct: 0,
      answerNote: '맞아요! 반대 전하를 띤 이온 사이의 인력으로 생기는 **이온 결합**이에요.',
    ),
  ],
);
