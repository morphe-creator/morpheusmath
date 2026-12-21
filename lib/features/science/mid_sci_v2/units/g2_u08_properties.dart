// 과학 2 · (8) 물질의 특성 (9과08-01~03) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g2u08_math/g2u08_math.dart';

const _den = StudyImage('assets/images/mid_science/v2/msci_g2u8_density.webp', '꿀 · 물 · 식용유가 층을 이룬 컵, 물에 뜬 얼음, 나무토막과 볼트');
const _sep = StudyImage('assets/images/mid_science/v2/msci_g2u8_separate.webp', '거름 · 크로마토그래피 · 자석 · 증발로 혼합물 분리하기');
const _hi = Color(0xFF7B4FD1);

// Step 1: 질량 · 부피 → 밀도 (1 mL당 g)
List<List<String>> _denRows(int d, int v, int q, {bool answer = false}) => [
      ['', '질량 (g)', '부피 (mL)', '1 mL당 질량 (g)'],
      ['금속 조각 X', '${d * v}', '$v', answer ? '$d' : '?'],
      if (q == 1) ['같은 금속 X', answer ? '${d * 15}' : '?', '15', answer ? '$d' : ''],
    ];

// Step 2: 물질 A의 용해도 곡선 (물 100 g)
const _sol = {0: 20, 20: 30, 40: 50, 60: 80, 80: 120};
GraphSpec _solGraph({int? hiT, int? loT}) => GraphSpec(
      tMax: 80,
      vMax: 130,
      tStep: 20,
      vStep: 10,
      xTitle: '온도 (°C)',
      yTitle: '물 100 g에 녹는 최대 양 (g)',
      shapes: [
        GLine([for (final e in _sol.entries) (e.key.toDouble(), e.value.toDouble())], const Color(0xFF7B4FD1), smooth: true),
        GDots([for (final e in _sol.entries) (e.key.toDouble(), e.value.toDouble())], const Color(0xFF4E2E94)),
        if (hiT != null && loT != null) GLine([(hiT.toDouble(), _sol[hiT]!.toDouble()), (loT.toDouble(), _sol[hiT]!.toDouble()), (loT.toDouble(), _sol[loT]!.toDouble())], const Color(0xFFD9262B), w: 2.2, dashed: true),
      ],
      labels: hiT == null || loT == null
          ? const []
          : [
              GLabel(hiT.toDouble(), _sol[hiT]!.toDouble(), '${_sol[hiT]} g', color: const Color(0xFFD9262B), anchor: Alignment.bottomRight),
              GLabel(loT.toDouble(), _sol[loT]!.toDouble(), '${_sol[loT]} g', color: const Color(0xFFD9262B), anchor: Alignment.topLeft),
            ],
      caption: '고체 물질 A의 용해도 곡선',
    );

// Step 3: 20 °C 물 100 g에 녹는 최대 양
const _subs = ['설탕', '소금', '질산 칼륨', '붕산'];
const _s20 = [200, 36, 32, 5];
BarSpec _solBars({Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem(_subs[i], _s20[i].toDouble())],
      yMax: 220,
      yStep: 40,
      yTitle: '20 °C 물 100 g에 녹는 양 (g)',
      hi: hi,
      caption: '20 °C에서의 용해도 (어림값)',
    );

final g2u08 = UnitSpec(
  area: SciArea.chemistry,
  badge: '중과 (8)',
  book: '과학 2',
  title: '물질의 특성',
  standards: const ['9과08-01', '9과08-02', '9과08-03'],
  study: const [
    StudyScreen(image: _den, tag: StudyTag.example, headline: '한 컵에 꿀 · 물 · 식용유를 부으면?', steps: [
      '꿀은 바닥에, 물은 가운데, 식용유는 맨 위에 층을 이뤄요.',
      '얼음은 물에 뜨고, 쇠볼트는 가라앉아요.',
      '물질마다 무엇이 달라서 그런 걸까요?',
    ]),
    StudyScreen(image: _den, tag: StudyTag.term, headline: '**물질의 특성**이란?', steps: [
      '**물질의 특성**: 그 물질만 가지는 고유한 성질 — 양에 관계없이 일정해요.',
      '밀도 · 용해도 · 녹는점 · 끓는점이 대표적이에요.',
      '질량 · 부피 · 온도처럼 양에 따라 변하는 값은 물질의 특성이 아니에요.',
    ], terms: ['물질의 특성']),
    StudyScreen(image: _den, tag: StudyTag.principle, headline: '**밀도** = 질량 ÷ 부피', steps: [
      '**밀도**: 1 mL(1 cm³)당 질량 — 같은 부피일 때 얼마나 무거운지를 나타내요.',
      '밀도가 큰 물질은 아래로 가라앉고, 작은 물질은 위로 떠요.',
      '같은 물질이면 양이 달라도 밀도는 같아요.',
    ], terms: ['밀도']),
    StudyScreen(image: _sep, tag: StudyTag.principle, headline: '**용해도**와 녹는점 · 끓는점', steps: [
      '**용해도**: 일정 온도에서 용매 100 g에 최대로 녹는 용질의 양(g)',
      '대부분의 고체는 온도가 높을수록 용해도가 커요. 식히면 넘친 만큼 결정으로 나와요.',
      '압력이 같을 때 순물질마다 녹는점과 끓는점이 일정해요. 밀도 등 다른 특성과 함께 비교하면 물질을 구별하는 데 도움이 돼요.',
    ], terms: ['용해도', '포화 용액', '석출']),
    StudyScreen(image: _sep, tag: StudyTag.term, headline: '순물질 · 혼합물과 **분리**', steps: [
      '**순물질**: 한 가지 물질 (물, 금) · **혼합물**: 두 가지 이상 섞인 것 (바닷물, 공기)',
      '거름: 녹지 않는 고체 분리 · **증류**: 끓는점 차이 · **크로마토그래피**: 이동 속도 차이',
      '밀도 차이(키질, 분별 깔때기), 자석, 재결정으로도 분리해요.',
    ], terms: ['순물질', '혼합물', '증류', '크로마토그래피']),
  ],
  dialogue: const [
    DialogueTurn(image: _den, ask: '식용유가 물 위에 뜨는 까닭은?', choices: ['식용유의 밀도가 더 작아서', '식용유의 질량이 더 커서', '식용유가 더 따뜻해서'], correct: 0,
        hints: {1: '양이 많아도 뜨는 건 그대로예요. 같은 부피끼리 비교해요.', 2: '온도와는 관계없이 떠요.'}, right: '맞아요! 밀도가 **작은** 물질이 위로 떠요.'),
    DialogueTurn(image: _den, ask: '물 10 mL와 물 100 mL의 밀도는?', choices: ['10 mL가 더 커요', '같아요', '100 mL가 더 커요'], correct: 1,
        hints: {0: '밀도는 양에 따라 변하지 않아요.', 2: '질량도 부피도 함께 10배가 돼요.'}, right: '정답! 밀도는 **물질의 특성**이라 양과 관계없이 같아요.'),
    DialogueTurn(image: _sep, ask: '바닷물에서 소금을 얻는 방법은?', choices: ['물을 증발시켜요', '자석을 대요', '거름종이로 걸러요'], correct: 0,
        hints: {1: '소금은 자석에 붙지 않아요.', 2: '녹아 있는 소금은 거름종이를 통과해요.'}, right: '맞아요! 물만 증발시키면 소금 결정이 남아요 — 염전의 원리!'),
    DialogueTurn(image: _sep, ask: '소금물(혼합물)이 끓는 동안 온도는?', choices: ['일정하게 유지돼요', '조금씩 계속 올라가요', '내려가요'], correct: 1,
        hints: {0: '일정한 끓는점은 순물질의 특징이에요.', 2: '가열하고 있으니 내려가지는 않아요.'}, right: '정답! 혼합물은 끓는 동안에도 온도가 **조금씩 올라가요**.'),
    DialogueTurn(image: _sep, ask: '사인펜 잉크 속 여러 색소를 나누는 방법은?', choices: ['증류', '크로마토그래피', '거름'], correct: 1,
        hints: {0: '증류는 끓는점 차이로 액체를 나눠요.', 2: '색소는 물에 녹아 거름종이를 통과해요.'}, right: '맞아요! 색소마다 이동 속도가 달라 **크로마토그래피**로 나뉘어요.'),
  ],
  steps: [
    StepSpec(
      title: '질량과 부피로 밀도 구하기',
      kind: '표 자료 · 밀도 계산',
      icon: Icons.table_chart_rounded,
      hint: '밀도 = 질량 ÷ 부피로 계산하고, 같은 물질은 밀도가 같다는 것을 이용해요.',
      talks: [
        DataTalk(
          lead: '**밀도**는 물질 1 mL의 질량이에요. 질량을 부피로 나누어 구하고, 물질마다 고유한 값이라 물질을 구별하는 특성이 돼요.',
          materials: [TableSpec(_denRows(2, 20, 0))],
          ask: '질량 40 g, 부피 20 mL인 금속 X의 밀도(1 mL당 질량)는?',
          choices: const ['2 g', '20 g', '60 g'],
          correct: 0,
          hints: const {1: '20은 부피예요. 질량을 부피로 나눠요.', 2: '질량과 부피를 더하면 안 돼요.'},
          explain: '40 ÷ 20 = 1 mL당 **2 g**. 밀도는 질량을 부피로 나눈 값이에요.',
          keyPoint: '밀도 = 질량 ÷ 부피',
        ),
        DataTalk(
          lead: '밀도는 물질의 **종류**로 정해지는 값이에요. 양이 달라져도 질량과 부피가 같은 비율로 변해요.',
          materials: [TableSpec(_denRows(2, 20, 0, answer: true), hiRows: {1: _hi})],
          ask: '금속 X를 반으로 자르면 밀도는?',
          choices: const ['반으로 줄어요', '그대로예요', '2배가 돼요'],
          correct: 1,
          hints: const {0: '질량과 부피가 함께 반이 돼요.', 2: '잘라도 같은 물질이에요.'},
          explain: '질량 20 g, 부피 10 mL → 여전히 1 mL당 2 g. 밀도는 양에 관계없는 **물질의 특성**!',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('d', [2, 3, 4, 5, 8]), ParamRange('v', [10, 20]), ParamRange('q', [0, 1])],
        defaults: const {'d': 3, 'v': 20, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final d = p['d']!, v = p['v']!, q = p['q']!, m = d * v;
          return PracticeInstance(
            stem: q == 0 ? '표는 금속 조각 X의 질량과 부피이다. X의 밀도는 1 mL당 몇 g인가?' : '표는 금속 조각 X의 질량과 부피이다. 같은 금속 X **15 mL**의 질량은 몇 g인가?',
            questionMaterials: [TableSpec(_denRows(d, v, q))],
            solutionMaterials: [TableSpec(_denRows(d, v, q, answer: true), hiRows: {1: _hi}, caption: '해설: 같은 물질은 밀도가 같음')],
            correct: q == 0 ? d : 15 * d,
            distractors: q == 0 ? [v, m, d + 1] : [m, 15 + d, 15 * d + d, 15 * d - d],
            fillStep: q == 0 ? 1 : d,
            unit: 'g',
            solution: [
              SolStep('밀도 = $m ÷ $v = 1 mL당 **$d g**'),
              if (q == 1) SolStep('같은 물질이므로 밀도도 같아요 → 15 × $d = **${15 * d} g**'),
            ],
            trap: q == 0 ? '부피를 질량으로 나누지 않기 — 질량 ÷ 부피예요.' : '처음 조각의 질량($m g)을 그대로 쓰지 않기 — 부피가 달라요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '용해도 곡선과 석출량',
      kind: '선그래프 · 용해도',
      icon: Icons.show_chart_rounded,
      hint: '높은 온도에서 최대로 녹인 뒤 식힐 때 넘친 만큼이 결정으로 나와요.',
      talks: [
        DataTalk(
          lead: '**용해도 곡선**은 온도별로 물 100 g에 최대로 녹는 양이에요. 곡선이 오른쪽 위로 올라가는지 살펴봐요.',
          materials: [_solGraph()],
          ask: '온도가 높을수록 A의 용해도는?',
          choices: const ['커져요', '작아져요', '같아요'],
          correct: 0,
          hints: const {1: '곡선이 오른쪽으로 갈수록 올라가요.', 2: '온도마다 값이 달라요.'},
          explain: '대부분의 고체처럼 A도 온도가 높을수록 **더 많이** 녹아요.',
        ),
        DataTalk(
          lead: '높은 온도에서 최대로 녹인 용액을 식히면 낮은 온도의 용해도를 **넘는 만큼**이 결정으로 나와요.',
          materials: [_solGraph(hiT: 60, loT: 20)],
          ask: '60 °C 물 100 g에 A를 최대로 녹인 뒤 20 °C로 식히면 몇 g이 결정으로 나올까요?',
          choices: const ['30 g', '50 g', '80 g'],
          correct: 1,
          hints: const {0: '30 g은 20 °C에서 녹아 있을 수 있는 양이에요.', 2: '80 g은 처음에 녹인 양이에요.'},
          explain: '80 g 녹아 있었는데 20 °C에선 30 g까지만 → 80 − 30 = **50 g** 석출',
          keyPoint: '석출량 = 처음 녹은 양 − 식힌 온도의 용해도',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 그래프 해석',
        params: const [ParamRange('hi', [40, 60, 80]), ParamRange('lo', [0, 20, 40, 60]), ParamRange('w', [100, 200])],
        defaults: const {'hi': 60, 'lo': 20, 'w': 100},
        valid: (p) => p['lo']! < p['hi']!,
        build: (p) {
          final hi = p['hi']!, lo = p['lo']!, w = p['w']!, k = w ~/ 100;
          final ans = (_sol[hi]! - _sol[lo]!) * k;
          return PracticeInstance(
            stem: '그래프는 고체 A의 용해도 곡선이다. **$hi °C 물 $w g**에 A를 최대로 녹인 뒤 **$lo °C**로 식히면 석출되는 A는 몇 g인가?',
            questionMaterials: [_solGraph()],
            solutionMaterials: [_solGraph(hiT: hi, loT: lo)],
            correct: ans,
            distractors: [_sol[hi]! * k, _sol[lo]! * k, if (k == 2) ans ~/ 2 else ans * 2, ans + 10],
            fillStep: 10,
            unit: 'g',
            solution: [
              SolStep('물 100 g 기준: $hi °C에서 ${_sol[hi]} g, $lo °C에서 ${_sol[lo]} g'),
              SolStep('100 g당 석출량: ${_sol[hi]} − ${_sol[lo]} = ${_sol[hi]! - _sol[lo]!} g'),
              if (k == 2) SolStep('물이 200 g이므로 2배 → **$ans g**') else SolStep('물이 100 g이므로 그대로 **$ans g**'),
            ],
            trap: k == 2 ? '그래프는 물 100 g 기준! 물의 양에 맞춰 2배 하는 것을 잊지 않기.' : '처음 녹인 양이나 식힌 뒤 남아 있는 양을 답하지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '물질별 용해도 막대그래프',
      kind: '막대그래프 · 용해도 비교',
      icon: Icons.bar_chart_rounded,
      hint: '물 100 g 기준인 용해도를 실제 물의 양에 맞게 늘려요.',
      talks: [
        DataTalk(
          lead: '막대는 20 °C 물 100 g에 각 물질이 최대로 녹는 양(용해도)이에요. 막대가 높을수록 **잘 녹는** 물질이에요.',
          materials: [_solBars()],
          ask: '20 °C 물 100 g에 가장 많이 녹는 물질은?',
          choices: const ['설탕', '소금', '붕산'],
          correct: 0,
          hints: const {1: '소금 막대는 36 g이에요.', 2: '붕산 막대가 가장 낮아요.'},
          explain: '설탕은 물 100 g에 약 **200 g**이나 녹아요. 용해도는 물질마다 달라 물질의 특성이 돼요.',
        ),
        DataTalk(
          lead: '용해도는 물 100 g 기준이에요. 물의 양이 몇 배가 되면 녹을 수 있는 양도 **같은 배수**로 늘어나요.',
          materials: [_solBars(hi: {1})],
          ask: '소금은 20 °C 물 200 g에 최대 몇 g까지 녹을까요?',
          choices: const ['36 g', '72 g', '136 g'],
          correct: 1,
          hints: const {0: '36 g은 물 100 g일 때예요.', 2: '100을 더하지 말고, 물의 양만큼 배로 늘려요.'},
          explain: '물이 2배 → 녹는 양도 2배, 36 × 2 = **72 g**',
          keyPoint: '녹는 최대 양 = 용해도 × (물의 양 ÷ 100)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('s', [0, 1, 2, 3]), ParamRange('w', [200, 300, 500])],
        defaults: const {'s': 2, 'w': 300},
        valid: (p) => true,
        build: (p) {
          final s = p['s']!, w = p['w']!, k = w ~/ 100, ans = _s20[s] * k;
          return PracticeInstance(
            stem: '그래프는 20 °C 물 100 g에 녹는 여러 물질의 최대 양이다. 20 °C 물 **$w g**에 **${_subs[s]}**은(는) 최대 몇 g까지 녹는가?',
            questionMaterials: [_solBars()],
            solutionMaterials: [_solBars(hi: {s})],
            correct: ans,
            distractors: [_s20[s], _s20[s] + w, ans + _s20[s], ans - _s20[s]],
            fillStep: _s20[s] >= 30 ? 10 : 5,
            unit: 'g',
            solution: [
              SolStep('${_subs[s]} 막대: 물 100 g에 **${_s20[s]} g**'),
              SolStep('물 $w g은 100 g의 $k배 → ${_s20[s]} × $k = **$ans g**'),
            ],
            trap: '막대 값(${_s20[s]} g)은 물 100 g 기준이에요. 물의 양을 반영해요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '밀도 탑 실험',
      guide: '꿀(밀도 1.4) · 물(1.0) · 식용유(0.9)가 층을 이룬 컵에 물체를 넣어요. 물체의 밀도를 바꾸면 어디에 머물까요?',
      varLabel: '물체의 밀도 (1 mL당 g)',
      unit: 'g',
      min: 0.5,
      max: 2.0,
      step: 0.1,
      zones: const [
        LabZone('식용유 위', 0.5, 0.9, Color(0xFFF5E6A8), '식용유보다 밀도가 작아 맨 위에 떠요. (예: 스티로폼, 나무)'),
        LabZone('식용유와 물 사이', 0.9, 1.0, Color(0xFFE8C96B), '식용유보다는 크고 물보다는 작아 경계에 머물러요. (예: 얼음)'),
        LabZone('물과 꿀 사이', 1.0, 1.4, Color(0xFF8FC1E3), '물보다 크고 꿀보다 작아요. (예: 방울토마토, 포도)'),
        LabZone('바닥', 1.4, 2.01, Color(0xFFC9925A), '꿀보다도 밀도가 커서 바닥까지 가라앉아요. (예: 쇠볼트)'),
      ],
      readouts: [LabReadout('같은 부피 10 mL의 질량', 'g', (x) => 10 * x, 20)],
      missions: [
        LabMission('물과 식용유 사이에 머무는 밀도 찾기', (x, s) => s.contains('식용유와 물 사이')),
        LabMission('네 위치 모두 확인하기', (x, s) => s.length >= 4),
      ],
    ),
    const SortSpec(
      title: '순물질 · 혼합물 분류 놀이',
      guide: '물질 카드를 골라 순물질인지 혼합물인지 나눠 봐요!',
      bins: ['순물질', '혼합물'],
      items: [
        SortItem('증류수', 0, '물 한 가지로만 이루어져 있어요.'),
        SortItem('금', 0, '한 가지 원소로 된 순물질이에요.'),
        SortItem('산소', 0, '한 가지 물질이에요.'),
        SortItem('염화 나트륨', 0, '소금의 성분, 한 가지 물질이에요.'),
        SortItem('바닷물', 1, '물에 소금 등 여러 물질이 섞여 있어요.'),
        SortItem('공기', 1, '질소 · 산소 · 아르곤 등이 섞여 있어요.'),
        SortItem('우유', 1, '물 · 단백질 · 지방 등이 섞여 있어요.'),
        SortItem('탄산음료', 1, '물 · 설탕 · 이산화 탄소 등이 섞여 있어요.'),
      ],
    ),
  ],
  mathStyle: g2u08MathStyle,
  deepTitle: '화학 맛보기 · 원유의 분별 증류',
  deep: const [
    DeepScreen(
      image: _sep,
      headline: '고등 **화학**과 산업 현장에서는 끓는점 차이를 이용해 원유를 여러 물질로 나눠요.',
      cards: [
        ('분별 증류', '원유를 가열해 증류탑에서 끓는점 순서대로 LPG · 휘발유 · 등유 · 경유 · 중유로 나눠요.'),
        ('용액의 농도', '고등 화학에서는 용액 속 용질의 양을 몰 농도로 정확히 나타내요.'),
      ],
      ask: '증류탑에서 원유를 여러 물질로 나누는 데 이용하는 특성은?',
      choices: ['끓는점', '색깔', '모양'],
      correct: 0,
      answerNote: '맞아요! 끓는점이 낮은 물질일수록 탑의 위쪽에서 나와요.',
    ),
  ],
);
