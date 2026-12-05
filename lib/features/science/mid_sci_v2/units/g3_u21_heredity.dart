// 과학 3 · (21) 생식과 유전 (9과21-01~05) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g3u21_math/g3u21_math.dart';

const _cel = StudyImage('assets/images/mid_science/v2/msci_g3u21_cell.webp', '양파 뿌리 끝 세포 관찰과 수정란의 난할 (1 → 2 → 4 → 8 …)');
const _pea = StudyImage('assets/images/mid_science/v2/msci_g3u21_pea.webp', '완두밭의 3대 가족과 노란색 · 초록색 완두');
const _hi = Color(0xFF2F8A4A);

int _p2(int n) => 1 << n;

// Step 1: 수정란의 난할 — 분열 횟수와 세포 수
List<List<String>> _cleaveRows(int n, int d, {bool answer = false}) => [
      ['분열 횟수', '1', '2', '3', '4', '$n'],
      ['세포 수 (개)', '2', '4', '8', '16', answer ? '${_p2(n)}' : '?'],
      ['걸린 시간 (분)', '$d', '${2 * d}', '${3 * d}', '${4 * d}', answer ? '${n * d}' : '?'],
    ];

// Step 2: 정육면체 세포 모형의 (표면적 ÷ 부피)
const _curve = [(1.0, 6.0), (1.5, 4.0), (2.0, 3.0), (2.5, 2.4), (3.0, 2.0), (4.0, 1.5), (5.0, 1.2), (6.0, 1.0)];
GraphSpec _ratio({List<int> at = const []}) => GraphSpec(
      tMax: 6,
      vMax: 7,
      tStep: 1,
      vStep: 1,
      xTitle: '정육면체 한 변 (cm)',
      yTitle: '표면적 ÷ 부피',
      shapes: [
        GLine(_curve, const Color(0xFF2F8A4A), smooth: true),
        GDots(const [(1, 6), (2, 3), (3, 2), (6, 1)], const Color(0xFF1E6B37)),
        for (final a in at) GLine([(a.toDouble(), 0), (a.toDouble(), 6 / a)], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: [for (final a in at) GLabel(a.toDouble(), 6 / a, '${6 ~/ a}', color: const Color(0xFFD9262B), anchor: Alignment.bottomLeft)],
      caption: '세포 모형이 커질 때 (표면적 ÷ 부피)의 변화',
    );

// Step 3: 멘델의 완두 교배 — 잡종 1대 자가 수분으로 얻은 잡종 2대
BarSpec _f2(int n, {Set<int> hi = const {}}) => BarSpec(
      [BarItem('둥근 완두', (3 * n ~/ 4).toDouble()), BarItem('주름진 완두', (n ~/ 4).toDouble())],
      yMax: n.toDouble(),
      yStep: n / 5,
      yTitle: '개체 수 (개)',
      hi: hi,
      caption: '잡종 1대(Rr)를 자가 수분해 얻은 잡종 2대 완두 $n개',
    );

final g3u21 = UnitSpec(
  area: SciArea.life,
  badge: '중과 (21)',
  book: '과학 3',
  title: '생식과 유전',
  standards: const ['9과21-01', '9과21-02', '9과21-03', '9과21-04', '9과21-05'],
  study: const [
    StudyScreen(image: _pea, tag: StudyTag.example, headline: '가족끼리 왜 닮았을까요?', steps: [
      '할아버지와 아버지, 아이의 얼굴이 어딘가 닮았어요.',
      '부모의 특징이 자손에게 전해지는 것을 **유전**이라고 해요.',
      '완두도 마찬가지 — 콩 색깔과 모양이 규칙에 따라 전해져요.',
    ]),
    StudyScreen(image: _cel, tag: StudyTag.principle, headline: '세포는 왜 **분열**할까요?', steps: [
      '세포가 커지면 부피에 비해 표면적이 작아져 물질 교환이 불리해져요.',
      '그래서 일정 크기가 되면 분열해 개수를 늘려요 — 이것이 **생장**이에요.',
      '**체세포 분열**: 염색체 수가 같은 딸세포 2개 (양파 뿌리 끝에서 관찰)',
    ], terms: ['체세포 분열', '염색체', '생장']),
    StudyScreen(image: _cel, tag: StudyTag.term, headline: '**생식세포 분열**과 **발생**', steps: [
      '**생식세포 분열**: 연속 2회 분열 → 염색체 수가 절반인 딸세포 4개 (정자 · 난자)',
      '정자 + 난자 → **수정란** (염색체 수가 원래대로)',
      '**난할**: 수정란의 초기 체세포 분열 — 세포 수는 늘고 크기는 작아져요.',
    ], terms: ['생식세포 분열', '수정', '난할', '발생']),
    StudyScreen(image: _pea, tag: StudyTag.principle, headline: '**멘델**의 유전 원리', steps: [
      '**우열의 원리**: 순종 둥근 × 순종 주름진 → 잡종 1대는 모두 둥근 (둥근이 **우성**)',
      '**분리의 법칙**: 잡종 1대(Rr)의 R과 r이 생식세포로 나뉘어 들어가요.',
      '잡종 2대 둥근 : 주름진 = **3 : 1** (RR : Rr : rr = 1 : 2 : 1)',
    ], terms: ['우성', '열성', '분리의 법칙', '유전자형']),
  ],
  dialogue: const [
    DialogueTurn(image: _cel, ask: '체세포 분열로 만들어진 딸세포의 염색체 수는?', choices: ['절반으로 줄어요', '모세포와 같아요', '2배로 늘어요'], correct: 1,
        hints: {0: '절반은 생식세포 분열이에요.', 2: '복제 후 나뉘니 그대로예요.'}, right: '맞아요! 체세포 분열은 염색체 수가 **같아요**.'),
    DialogueTurn(image: _cel, ask: '생식세포 분열 한 번으로 생기는 딸세포 수는?', choices: ['2개', '4개', '8개'], correct: 1,
        hints: {0: '연속 2회 분열해요.', 2: '분열은 2회뿐이에요.'}, right: '정답! 연속 2회 분열로 **4개**가 생겨요.'),
    DialogueTurn(image: _cel, ask: '난할이 진행될수록 세포 하나의 크기는?', choices: ['커져요', '작아져요', '그대로예요'], correct: 1,
        hints: {0: '자랄 틈 없이 빠르게 분열해요.', 2: '같은 크기를 나눠 가져요.'}, right: '맞아요! 세포 수는 늘고 크기는 **작아져요**.'),
    DialogueTurn(image: _pea, ask: '순종 둥근(RR) × 순종 주름진(rr)의 잡종 1대 모양은?', choices: ['모두 둥근', '모두 주름진', '반반'], correct: 0,
        hints: {1: '주름진은 열성이에요.', 2: '잡종 1대는 모두 Rr이에요.'}, right: '정답! 모두 Rr이라 우성인 **둥근** 모양이에요.'),
    DialogueTurn(image: _pea, ask: '잡종 2대에서 둥근 : 주름진의 비는?', choices: ['1 : 1', '2 : 1', '3 : 1'], correct: 2,
        hints: {0: '둥근 쪽이 훨씬 많아요.', 1: 'RR과 Rr을 모두 더해요.'}, right: '맞아요! RR 1 + Rr 2 = 둥근 3, rr 1 = 주름진 → **3 : 1**'),
  ],
  steps: [
    StepSpec(
      title: '수정란의 난할',
      kind: '표 자료 · 세포 분열',
      icon: Icons.table_chart_rounded,
      hint: '한 번 분열할 때마다 세포 수는 2배, 걸린 시간은 분열 횟수 × 한 번 분열 시간',
      talks: [
        DataTalk(
          lead: '수정란은 하나의 세포에서 시작해 한 번 분열할 때마다 모든 세포가 둘로 나뉘어요. 그래서 세포 수가 2 → 4 → 8 → 16처럼 **2배씩** 늘어요.',
          materials: [TableSpec(_cleaveRows(5, 20))],
          ask: '5번 분열하면 세포는 몇 개일까요?',
          choices: const ['10개', '20개', '32개'],
          correct: 2,
          hints: const {0: '2씩 더하는 게 아니라 2배씩이에요.', 1: '16의 2배를 구해요.'},
          explain: '16 × 2 = **32개**',
        ),
        DataTalk(
          lead: '난할은 세포가 자랄 틈 없이 빠르게 일어나요. 표에서 한 번 분열에 20분씩 걸리니 걸린 시간은 분열 횟수에 **비례**해요.',
          materials: [TableSpec(_cleaveRows(5, 20, answer: true), hiRows: {2: _hi})],
          ask: '5번 분열하는 데 걸린 시간은?',
          choices: const ['32분', '80분', '100분'],
          correct: 2,
          hints: const {0: '32는 세포 수예요.', 1: '80분은 4번 분열했을 때예요.'},
          explain: '20 × 5 = **100분**',
          keyPoint: '난할: 세포 수 2배씩 증가 · 세포 크기는 작아짐',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('n', [5, 6, 7, 8]), ParamRange('d', [20, 30, 40]), ParamRange('q', [0, 1])],
        defaults: const {'n': 6, 'd': 30, 'q': 1},
        valid: (p) => p['q'] == 1 || p['d'] == 20,
        build: (p) {
          final n = p['n']!, d = p['d']!, q = p['q']!;
          final c = _p2(n);
          return PracticeInstance(
            stem: q == 0
                ? '표는 수정란이 난할할 때 분열 횟수에 따른 세포 수이다. **$n번** 분열했을 때 세포 수는 몇 개인가?'
                : '표는 수정란의 난할 결과이다. 수정란이 난할을 시작해 세포가 **$c개**가 될 때까지 걸린 시간은 몇 분인가?',
            questionMaterials: [TableSpec(_cleaveRows(n, d))],
            solutionMaterials: [TableSpec(_cleaveRows(n, d, answer: true), hiRows: {q == 0 ? 1 : 2: _hi}, caption: '해설: 세포 수 2배씩, 시간은 같은 간격')],
            correct: q == 0 ? c : n * d,
            distractors: q == 0 ? [c ~/ 2, 2 * n, c * 2, n * n] : [(n - 1) * d, (n + 1) * d, c, d * 4],
            fillStep: q == 0 ? c ~/ 2 : d,
            unit: q == 0 ? '개' : '분',
            solution: q == 0
                ? [const SolStep('16(4번) → 한 번 더 분열할 때마다 2배'), SolStep('$n번 분열 → **$c개**')]
                : [SolStep('$c개 = $n번 분열 (2를 $n번 곱한 수)'), SolStep('$d × $n = **${n * d}분**')],
            trap: q == 0 ? '2씩 더하지 말고 **2배씩** 늘려요.' : '세포 수($c)와 분열 횟수($n)를 혼동하지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '세포 크기와 분열',
      kind: '선그래프 · 세포 모형',
      icon: Icons.show_chart_rounded,
      hint: '정육면체 한 변 a: 표면적 6 × a × a, 부피 a × a × a → 표면적 ÷ 부피 = 6 ÷ a',
      talks: [
        DataTalk(
          lead: '세포는 표면(세포막)으로 영양분과 산소를 받아요. 정육면체 모형에서 (표면적 ÷ 부피)가 클수록 세포 안쪽까지 물질이 잘 전달돼요.',
          materials: [_ratio()],
          ask: '한 변이 2 cm인 모형의 (표면적 ÷ 부피)는?',
          choices: const ['2', '3', '6'],
          correct: 1,
          hints: const {0: '2는 한 변이 3 cm일 때예요.', 2: '6은 한 변이 1 cm일 때예요.'},
          explain: '표면적 24 ÷ 부피 8 = **3**',
        ),
        DataTalk(
          lead: '그래프처럼 세포가 커질수록 (표면적 ÷ 부피)는 **작아져요**. 그래서 세포는 너무 커지기 전에 분열해 여러 개의 작은 세포가 돼요.',
          materials: [_ratio(at: const [1, 6])],
          ask: '한 변이 1 cm에서 6 cm로 커지면 (표면적 ÷ 부피)는 몇 분의 1이 될까요?',
          choices: const ['2분의 1', '3분의 1', '6분의 1'],
          correct: 2,
          hints: const {0: '6에서 1로 줄었어요.', 1: '6 ÷ 1을 계산해요.'},
          explain: '6 → 1 : **6분의 1**로 줄어 물질 교환이 불리해져요.',
          keyPoint: '세포가 클수록 표면적 ÷ 부피 감소 → 세포 분열',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('a', [1, 2, 3]), ParamRange('b', [2, 3, 6]), ParamRange('q', [0, 1])],
        defaults: const {'a': 1, 'b': 3, 'q': 1},
        valid: (p) => p['q'] == 0 ? (p['a'] == 1 || (p['b'] == 6 && p['a'] == 3)) : p['b']! > p['a']! && p['b']! % p['a']! == 0,
        build: (p) {
          final a = p['a']!, b = p['b']!, q = p['q']!;
          // q0: 한 변 x 에서의 값 (x = a==1 ? b : 6 → a=1: b=2,3,6 / a=3,b=6: x=1)
          final x = a == 1 ? b : 1;
          final r = 6 ~/ x, ratio = b ~/ a;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 정육면체 세포 모형의 한 변에 따른 (표면적 ÷ 부피)이다. 한 변이 **$x cm**인 모형의 (표면적 ÷ 부피)는 얼마인가?'
                : '그래프는 정육면체 세포 모형의 한 변에 따른 (표면적 ÷ 부피)이다. 한 변이 **$a cm**인 모형의 값은 한 변이 **$b cm**인 모형의 몇 배인가?',
            questionMaterials: [_ratio()],
            solutionMaterials: [_ratio(at: q == 0 ? [x] : [a, b])],
            correct: q == 0 ? r : ratio,
            distractors: q == 0 ? [x * 6, x, r * 2] : [b - a, ratio * 2, b],
            fillStep: 1,
            unit: q == 0 ? '' : '배',
            solution: q == 0
                ? [SolStep('표면적 ${6 * x * x}, 부피 ${x * x * x}'), SolStep('${6 * x * x} ÷ ${x * x * x} = **$r**')]
                : [SolStep('한 변 $a cm: ${6 ~/ a}, 한 변 $b cm: ${6 ~/ b}'), SolStep('${6 ~/ a} ÷ ${6 ~/ b} = **$ratio배**')],
            trap: q == 0 ? '표면적과 부피를 거꾸로 나누지 않기 — (표면적 ÷ 부피)예요.' : '몇 배는 빼기가 아니라 나누기 — 작은 세포 쪽이 커요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '멘델의 완두 교배',
      kind: '막대그래프 · 유전 원리',
      icon: Icons.bar_chart_rounded,
      hint: '잡종 2대 RR : Rr : rr = 1 : 2 : 1, 둥근 : 주름진 = 3 : 1',
      talks: [
        DataTalk(
          lead: '잡종 1대(Rr)를 자가 수분하면 R과 r이 생식세포로 나뉘었다가 다시 만나요. 그 결과 둥근 : 주름진이 약 **3 : 1**로 나타나요.',
          materials: [_f2(800)],
          ask: '주름진 완두가 200개일 때 둥근 완두는?',
          choices: const ['200개', '400개', '600개'],
          correct: 2,
          hints: const {0: '둥근 쪽이 3배 많아요.', 1: '2배가 아니라 3배예요.'},
          explain: '200 × 3 = **600개** (3 : 1)',
        ),
        DataTalk(
          lead: '둥근 완두 안에는 RR(순종)과 Rr(잡종)이 섞여 있어요. 전체를 4로 나누면 RR 1 · Rr 2 · rr 1 몫이에요.',
          materials: [_f2(800, hi: {0})],
          ask: '800개 중 순종 둥근 완두(RR)는 약 몇 개일까요?',
          choices: const ['200개', '400개', '600개'],
          correct: 0,
          hints: const {1: '400개는 잡종(Rr)이에요.', 2: '600개는 둥근 완두 전체예요.'},
          explain: '800 ÷ 4 × 1 = **200개**',
          keyPoint: 'RR : Rr : rr = 1 : 2 : 1',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 유전 비율',
        params: const [ParamRange('n', [400, 800, 1200, 1600, 2000]), ParamRange('q', [0, 1])],
        defaults: const {'n': 1200, 'q': 1},
        valid: (p) => true,
        build: (p) {
          final n = p['n']!, q = p['q']!;
          final ans = q == 0 ? n ~/ 4 : n ~/ 2;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 잡종 1대(Rr)를 자가 수분해 얻은 잡종 2대 완두 $n개의 결과이다. 이 중 유전자형이 **RR**인 완두는 이론상 몇 개인가?'
                : '그래프는 잡종 1대(Rr)를 자가 수분해 얻은 잡종 2대 완두 $n개의 결과이다. 이 중 유전자형이 **Rr**인 완두는 이론상 몇 개인가?',
            questionMaterials: [_f2(n)],
            solutionMaterials: [_f2(n, hi: {0})],
            correct: ans,
            distractors: [n ~/ 4, n ~/ 2, 3 * n ~/ 4, n ~/ 8, n],
            fillStep: n ~/ 8,
            unit: '개',
            solution: [const SolStep('RR : Rr : rr = 1 : 2 : 1 (전체 4몫)'), SolStep('$n ÷ 4 × ${q == 0 ? 1 : 2} = **$ans개**')],
            trap: '둥근 완두 전체(${3 * n ~/ 4}개)에는 RR과 Rr이 섞여 있어요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '세포 모형 키워 보기',
      guide: '정육면체 세포 모형의 한 변을 늘려 보며 표면적과 부피가 각각 어떻게 커지는지 비교해 봐요.',
      varLabel: '한 변의 길이',
      unit: 'cm',
      min: 1,
      max: 10,
      step: 1,
      zones: const [
        LabZone('작은 세포', 1, 3, Color(0xFFA8DDB5), '부피에 비해 표면이 넓어 물질 교환이 활발해요.'),
        LabZone('커지는 세포', 3, 6, Color(0xFFF3D98A), '부피가 표면적보다 훨씬 빨리 커져요.'),
        LabZone('분열이 필요해요', 6, 10.01, Color(0xFFF2A35E), '표면적 ÷ 부피가 1 이하 — 안쪽까지 물질이 잘 닿지 않아요.'),
      ],
      readouts: [
        LabReadout('표면적', 'cm²', (x) => 6 * x * x, 600),
        LabReadout('부피', 'cm³', (x) => x * x * x, 1000),
        LabReadout('표면적 ÷ 부피', '', (x) => 6 / x, 6),
      ],
      missions: [
        LabMission('표면적과 부피의 값이 같아지는 크기 찾기', (x, s) => x.round() == 6),
        LabMission('세 구간 모두 확인하기', (x, s) => s.length >= 3),
      ],
    ),
    const SortSpec(
      title: '세포 분열 분류 놀이',
      guide: '특징 카드를 골라 체세포 분열과 생식세포 분열로 나눠 봐요!',
      bins: ['체세포 분열', '생식세포 분열'],
      items: [
        SortItem('염색체 수 그대로', 0, '딸세포의 염색체 수가 모세포와 같아요.'),
        SortItem('딸세포 2개', 0, '한 번 분열해 2개가 돼요.'),
        SortItem('몸이 자라는 생장', 0, '세포 수를 늘려 몸이 자라요.'),
        SortItem('상처 회복', 0, '같은 세포를 만들어 상처를 메워요.'),
        SortItem('염색체 수 절반', 1, '수정 후 원래 수로 돌아가도록 절반이 돼요.'),
        SortItem('딸세포 4개', 1, '연속 2회 분열해요.'),
        SortItem('상동 염색체 짝짓기', 1, '1분열 때 상동 염색체가 짝을 지어요.'),
        SortItem('정자 · 난자 만들기', 1, '생식 기관에서 일어나요.'),
      ],
    ),
  ],
  deepTitle: '생명과학 맛보기 · 유전병 가계도',
  deep: const [
    DeepScreen(
      image: _pea,
      headline: '고등 **생명과학**에서는 여러 세대의 **유전병 가계도**를 분석해 유전 방식을 가려요.',
      cards: [
        ('가계도', '여러 세대에 걸친 형질 전달을 기호로 나타낸 그림이에요.'),
        ('열성 판단', '부모 모두 형질이 없는데 자녀에게 나타나면 그 형질은 열성이에요.'),
      ],
      ask: '정상인 부모 사이에서 유전병 자녀가 태어났다면 이 유전병은?',
      choices: ['우성 형질', '열성 형질'],
      correct: 1,
      answerNote: '맞아요! 부모가 열성 유전자를 숨기고 있었으니 **열성 형질**이에요.',
    ),
  ],
  mathStyle: g3u21MathStyle,
);
