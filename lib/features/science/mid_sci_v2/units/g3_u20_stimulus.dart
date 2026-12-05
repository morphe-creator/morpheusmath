// 과학 3 · (20) 자극과 반응 (9과20-01~03) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g3u20_math/g3u20_math.dart';

const _sen = StudyImage('assets/images/mid_science/v2/msci_g3u20_sense.webp', '꽃향기를 맡는 학생과 눈 · 귀 · 코 · 혀 · 피부 감각 기관');
const _ner = StudyImage('assets/images/mid_science/v2/msci_g3u20_nerve.webp', '날아오는 공을 보고 손을 뻗는 학생과 뉴런');
const _hi = Color(0xFF2F8A4A);

// Step 1: 떨어지는 자 잡기 — 잡은 위치까지의 거리 (cm), 평균이 정수가 되도록 구성
const _sets = [
  [24, 27, 25, 23, 26], // 평균 25
  [21, 19, 22, 18, 20], // 평균 20
  [17, 15, 16, 18, 14], // 평균 16
  [12, 14, 13, 15, 11], // 평균 13
  [11, 9, 10, 12, 8], // 평균 10
];
int _avg(int i) => _sets[i].reduce((a, b) => a + b) ~/ 5;
List<List<String>> _rulerRows(int b, int a, {bool answer = false}) => [
      ['회차', '1', '2', '3', '4', '5', '평균'],
      ['연습 전 (cm)', for (final v in _sets[b]) '$v', answer ? '${_avg(b)}' : '?'],
      ['연습 후 (cm)', for (final v in _sets[a]) '$v', answer ? '${_avg(a)}' : '?'],
    ];

// Step 2: 식사 후 혈당량 변화
GraphSpec _sugar(int p, int tp, int tr, {bool mark = false}) => GraphSpec(
      tMax: 210,
      vMax: 180,
      tStep: 30,
      vStep: 20,
      xTitle: '식사 후 시간 (분)',
      yTitle: '혈당량 (혈액 100 mL당 mg)',
      shapes: [
        GLine([(0, 90), (tp.toDouble(), p.toDouble()), (tr.toDouble(), 90), (210, 90)], const Color(0xFF2F8A4A), smooth: true),
        GDots([(0, 90), (tp.toDouble(), p.toDouble()), (tr.toDouble(), 90)], const Color(0xFF1E6B37)),
        if (mark) GLine([(tp.toDouble(), 90), (tp.toDouble(), p.toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
        if (mark) GLine([(tp.toDouble(), 90), (tr.toDouble(), 90)], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: mark ? [GLabel(tp.toDouble(), p.toDouble(), '인슐린 분비 ↑', color: const Color(0xFFD9262B), anchor: Alignment.bottomLeft)] : const [],
      caption: '건강한 사람이 식사한 뒤의 혈당량 변화',
    );

// Step 3: 피부 1 cm²에 있는 감각점 수 (어림값)
const _pt = ['통점', '압점', '냉점', '온점'];
const _pv = [100, 25, 10, 2];
BarSpec _skin({Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem(_pt[i], _pv[i].toDouble())],
      yMax: 120,
      yStep: 20,
      yTitle: '1 cm²당 감각점 수 (개)',
      hi: hi,
      caption: '손등 피부의 감각점 수 (어림값)',
    );

final g3u20 = UnitSpec(
  area: SciArea.life,
  badge: '중과 (20)',
  book: '과학 3',
  title: '자극과 반응',
  standards: const ['9과20-01', '9과20-02', '9과20-03'],
  study: const [
    StudyScreen(image: _ner, tag: StudyTag.example, headline: '날아오는 공을 어떻게 잡을까요?', steps: [
      '공을 **눈**으로 보고, 그 정보가 **뇌**로 전달돼요.',
      '뇌가 "잡아!" 하고 명령하면 **팔 근육**이 움직여요.',
      '이 모든 일이 1초도 안 되는 사이에 일어나요.',
    ]),
    StudyScreen(image: _sen, tag: StudyTag.term, headline: '자극을 받아들이는 **감각 기관**', steps: [
      '눈(빛) · 귀(소리, 몸의 균형) · 코(기체 화학 물질) · 혀(액체 화학 물질) · 피부(접촉 · 온도 · 통증)',
      '눈: 빛이 수정체에서 굴절돼 **망막**에 상이 맺혀요. **홍채**가 동공 크기를 조절해요.',
      '피부: 통점이 가장 많고, 온점이 가장 적어요.',
    ], terms: ['감각 기관', '망막', '홍채', '감각점']),
    StudyScreen(image: _ner, tag: StudyTag.principle, headline: '자극 → **뉴런** → 반응', steps: [
      '**뉴런**: 신경계를 이루는 신경 세포 — 감각 뉴런 → 연합 뉴런 → 운동 뉴런 순으로 전달돼요.',
      '**의식적 반응**: 대뇌가 판단해서 일어나요 (공 잡기).',
      '**무조건 반사**: 척수 · 연수 · 중간뇌가 중추 — 대뇌를 거치지 않아 매우 빨라요 (뜨거운 것에서 손 떼기).',
    ], terms: ['뉴런', '중추 신경계', '무조건 반사']),
    StudyScreen(image: _sen, tag: StudyTag.principle, headline: '**호르몬**과 **항상성**', steps: [
      '**호르몬**: 내분비샘에서 혈액으로 분비돼 표적 기관에 작용해요.',
      '**항상성**: 몸 안의 상태를 일정하게 유지하려는 성질',
      '혈당량이 높으면 **인슐린**, 낮으면 **글루카곤**이 분비돼요 (이자).',
    ], terms: ['호르몬', '항상성', '인슐린', '글루카곤']),
  ],
  dialogue: const [
    DialogueTurn(image: _sen, ask: '상이 맺히는 눈의 구조는?', choices: ['수정체', '망막', '홍채'], correct: 1,
        hints: {0: '수정체는 빛을 굴절시켜요.', 2: '홍채는 동공 크기를 조절해요.'}, right: '맞아요! 상은 **망막**에 맺혀요.'),
    DialogueTurn(image: _sen, ask: '피부 감각점 중 가장 많은 것은?', choices: ['통점', '냉점', '온점'], correct: 0,
        hints: {1: '냉점은 온점보다는 많아요.', 2: '온점이 가장 적어요.'}, right: '정답! 위험을 알리는 **통점**이 가장 많아요.'),
    DialogueTurn(image: _ner, ask: '뜨거운 냄비에서 손을 재빨리 떼는 반응의 중추는?', choices: ['대뇌', '척수', '소뇌'], correct: 1,
        hints: {0: '생각하기 전에 이미 손을 뗐어요.', 2: '소뇌는 몸의 균형을 담당해요.'}, right: '맞아요! **척수**가 중추인 무조건 반사예요.'),
    DialogueTurn(image: _ner, ask: '자극이 전달되는 순서로 옳은 것은?', choices: ['감각 → 연합 → 운동 뉴런', '운동 → 연합 → 감각 뉴런'], correct: 0,
        hints: {1: '자극을 먼저 받아들이는 쪽은 감각 뉴런이에요.'}, right: '정답! **감각 → 연합 → 운동** 뉴런 순이에요.'),
    DialogueTurn(image: _sen, ask: '식사 후 혈당량이 높아지면 이자에서 분비되는 호르몬은?', choices: ['인슐린', '글루카곤', '티록신'], correct: 0,
        hints: {1: '글루카곤은 혈당량을 높여요.', 2: '티록신은 갑상샘 호르몬이에요.'}, right: '맞아요! **인슐린**이 혈당량을 낮춰요.'),
  ],
  steps: [
    StepSpec(
      title: '떨어지는 자 잡기 실험',
      kind: '표 자료 · 반응 시간',
      icon: Icons.table_chart_rounded,
      hint: '평균 = 다섯 번 값의 합 ÷ 5, 잡은 거리가 짧을수록 반응이 빨라요.',
      talks: [
        DataTalk(
          lead: '친구가 놓은 자를 보고 잡을 때 자가 떨어진 거리가 **짧을수록** 반응이 빠른 거예요. 한 번만 재면 우연이 섞이니 다섯 번 재서 **평균**을 내요.',
          materials: [TableSpec(_rulerRows(0, 2))],
          ask: '연습 전 평균 거리는?',
          choices: const ['23 cm', '25 cm', '27 cm'],
          correct: 1,
          hints: const {0: '23은 가장 짧은 값이에요.', 2: '27은 가장 긴 값이에요.'},
          explain: '(24 + 27 + 25 + 23 + 26) ÷ 5 = 125 ÷ 5 = **25 cm**',
        ),
        DataTalk(
          lead: '연습 후 평균은 16 cm로 줄었어요. 시각 → 대뇌 → 손 근육으로 이어지는 **의식적 반응**은 연습하면 빨라질 수 있어요.',
          materials: [TableSpec(_rulerRows(0, 2, answer: true), hiRows: {2: _hi})],
          ask: '이 실험의 반응 중추는?',
          choices: const ['대뇌', '척수', '연수'],
          correct: 0,
          hints: const {1: '척수는 무조건 반사의 중추예요.', 2: '연수는 기침 · 재채기 같은 반사의 중추예요.'},
          explain: '보고 판단해서 잡으니 **대뇌**가 중추인 의식적 반응이에요.',
          keyPoint: '자를 잡은 거리 짧을수록 반응 빠름 · 중추는 대뇌',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('b', [0, 1, 2]), ParamRange('a', [1, 2, 3, 4]), ParamRange('q', [0, 1])],
        defaults: const {'b': 0, 'a': 3, 'q': 1},
        valid: (p) => p['a']! > p['b']!,
        build: (p) {
          final b = p['b']!, a = p['a']!, q = p['q']!;
          final ab = _avg(b), aa = _avg(a), dec = ab - aa;
          final mx = _sets[a].reduce((x, y) => x > y ? x : y), mn = _sets[a].reduce((x, y) => x < y ? x : y);
          return PracticeInstance(
            stem: q == 0
                ? '표는 떨어지는 자를 잡은 거리를 연습 전후로 다섯 번씩 측정한 결과이다. **연습 후** 평균 거리는 몇 cm인가?'
                : '표는 떨어지는 자를 잡은 거리를 연습 전후로 다섯 번씩 측정한 결과이다. 연습 후 평균 거리는 연습 전보다 몇 cm **줄었는가**?',
            questionMaterials: [TableSpec(_rulerRows(b, a))],
            solutionMaterials: [TableSpec(_rulerRows(b, a, answer: true), hiRows: {q == 0 ? 2 : 1: _hi}, caption: '해설: 평균 = 합 ÷ 5')],
            correct: q == 0 ? aa : dec,
            distractors: q == 0 ? [mx, mn, ab] : [aa, ab, dec * 2],
            fillStep: 1,
            unit: 'cm',
            solution: q == 0
                ? [SolStep('연습 후 합: ${_sets[a].join(' + ')} = ${aa * 5}'), SolStep('${aa * 5} ÷ 5 = **$aa cm**')]
                : [SolStep('연습 전 평균 $ab cm, 연습 후 평균 $aa cm'), SolStep('$ab − $aa = **$dec cm** 줄었어요.')],
            trap: '한 회차 값이 아니라 다섯 번의 **평균**으로 비교해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '식사 후 혈당량 조절',
      kind: '선그래프 · 항상성',
      icon: Icons.show_chart_rounded,
      hint: '식사 후 혈당량 증가 → 인슐린 분비 → 원래 수준(90)으로 회복',
      talks: [
        DataTalk(
          lead: '음식 속 포도당이 흡수되면 혈당량이 올라가요. 그래프 꼭짓점이 혈당량이 **가장 높은** 때예요. 평소 혈당량은 90이에요.',
          materials: [_sugar(150, 60, 150)],
          ask: '혈당량이 가장 높은 때는 식사 후 몇 분일까요?',
          choices: const ['30분', '60분', '150분'],
          correct: 1,
          hints: const {0: '30분에는 아직 올라가는 중이에요.', 2: '150분에는 원래대로 돌아왔어요.'},
          explain: '꼭짓점은 **60분**, 혈당량 150이에요.',
        ),
        DataTalk(
          lead: '혈당량이 높아지면 이자에서 **인슐린**이 분비돼 간이 포도당을 글리코젠으로 저장하게 해요. 그래서 그래프가 다시 90으로 내려와요 — 이것이 **항상성**이에요.',
          materials: [_sugar(150, 60, 150, mark: true)],
          ask: '꼭짓점 이후 혈당량이 다시 낮아지는 까닭은?',
          choices: const ['인슐린 분비', '글루카곤 분비'],
          correct: 0,
          hints: const {1: '글루카곤은 혈당량을 높이는 호르몬이에요.'},
          explain: '**인슐린**이 혈당량을 낮춰 원래 수준으로 돌려놓아요.',
          keyPoint: '혈당량 ↑ → 인슐린 · 혈당량 ↓ → 글루카곤',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('p', [130, 150, 170]), ParamRange('tp', [30, 60]), ParamRange('tr', [120, 150, 180]), ParamRange('q', [0, 1])],
        defaults: const {'p': 150, 'tp': 30, 'tr': 150, 'q': 1},
        valid: (p) => true,
        build: (p) {
          final pk = p['p']!, tp = p['tp']!, tr = p['tr']!, q = p['q']!;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 건강한 사람이 식사한 뒤의 혈당량 변화이다. 혈당량은 식사 직전보다 최대 **얼마나 증가**했는가? (혈액 100 mL당 mg)'
                : '그래프는 건강한 사람이 식사한 뒤의 혈당량 변화이다. 혈당량이 가장 높은 때부터 **원래 수준으로 돌아올 때까지** 걸린 시간은 몇 분인가?',
            questionMaterials: [_sugar(pk, tp, tr)],
            solutionMaterials: [_sugar(pk, tp, tr, mark: true)],
            correct: q == 0 ? pk - 90 : tr - tp,
            distractors: q == 0 ? [pk, 90, (pk - 90) ~/ 2] : [tr, tp, tr - tp + 30],
            fillStep: q == 0 ? 10 : 30,
            unit: q == 0 ? 'mg' : '분',
            solution: q == 0
                ? [SolStep('식사 직전 90 → 최고 $pk'), SolStep('$pk − 90 = **${pk - 90} mg** 증가')]
                : [SolStep('최고점 $tp분 → 회복 $tr분 (인슐린 작용)'), SolStep('$tr − $tp = **${tr - tp}분**')],
            trap: q == 0 ? '최고 혈당량 $pk 자체가 아니라 **증가량**을 물었어요.' : '식사 직후(0분)가 아니라 **최고점부터** 재요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '피부의 감각점',
      kind: '막대그래프 · 감각 기관',
      icon: Icons.bar_chart_rounded,
      hint: '감각점 수 = 1 cm²당 수 × 넓이(cm²), 몇 배 = 큰 값 ÷ 작은 값',
      talks: [
        DataTalk(
          lead: '피부에는 통점 · 압점 · 냉점 · 온점이 점처럼 흩어져 있어요. 막대는 **1 cm²당** 개수예요. 아픔을 알리는 통점이 가장 많아 몸을 위험에서 지켜요.',
          materials: [_skin()],
          ask: '1 cm²에 가장 적은 감각점은?',
          choices: const ['통점', '냉점', '온점'],
          correct: 2,
          hints: const {0: '통점은 가장 많아요.', 1: '냉점은 10개예요.'},
          explain: '온점은 1 cm²당 약 **2개**로 가장 적어요.',
        ),
        DataTalk(
          lead: '감각점이 많을수록 그 감각에 **예민**해요. 냉점이 온점보다 많아서 피부는 따뜻함보다 차가움을 더 잘 느껴요.',
          materials: [_skin(hi: {2, 3})],
          ask: '냉점 수는 온점 수의 몇 배일까요?',
          choices: const ['2배', '5배', '8배'],
          correct: 1,
          hints: const {0: '2는 온점의 수예요.', 2: '빼지 말고 나눠요.'},
          explain: '10 ÷ 2 = **5배**',
          keyPoint: '통점 > 압점 > 냉점 > 온점',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 응용형 · 그래프 해석',
        params: const [ParamRange('k', [0, 1, 2, 3]), ParamRange('n', [2, 3, 4, 5, 10]), ParamRange('q', [0, 1])],
        defaults: const {'k': 2, 'n': 4, 'q': 0},
        valid: (p) => p['q'] == 0 || (p['n'] == 2 && p['k']! >= 1),
        build: (p) {
          final k = p['k']!, n = p['n']!, q = p['q']!;
          final cnt = _pv[k] * n, r = _pv[0] ~/ _pv[k];
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 손등 피부 1 cm²에 있는 감각점 수이다. 손등 피부 **$n cm²**에 있는 **${_pt[k]}**은 약 몇 개인가?'
                : '그래프는 손등 피부 1 cm²에 있는 감각점 수이다. 통점 수는 **${_pt[k]}** 수의 몇 배인가?',
            questionMaterials: [_skin()],
            solutionMaterials: [_skin(hi: q == 0 ? {k} : {0, k})],
            correct: q == 0 ? cnt : r,
            distractors: q == 0 ? [_pv[k], cnt * 2, _pv[k] + n] : [r ~/ 2, r * 2, _pv[k], 100 - _pv[k]],
            fillStep: q == 0 ? _pv[k] : (r == 4 ? 1 : 5),
            unit: q == 0 ? '개' : '배',
            solution: q == 0
                ? [SolStep('${_pt[k]}: 1 cm²당 ${_pv[k]}개'), SolStep('${_pv[k]} × $n = **$cnt개**')]
                : [SolStep('통점 100개, ${_pt[k]} ${_pv[k]}개'), SolStep('100 ÷ ${_pv[k]} = **$r배**')],
            trap: q == 0 ? '1 cm²당 개수에 넓이를 곱하는 것을 잊지 않기.' : '몇 배는 빼기가 아니라 **나누기**예요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '밝기에 따른 동공 크기',
      guide: '주변 밝기를 바꿔 보며 홍채가 동공 크기를 어떻게 조절하는지 관찰해 봐요.',
      varLabel: '주변 밝기 단계',
      unit: '단계',
      min: 0,
      max: 10,
      step: 1,
      zones: const [
        LabZone('어두운 곳', 0, 3, Color(0xFF5B6B8C), '홍채가 줄어들어 동공이 커져요 — 빛을 많이 받아들여요.'),
        LabZone('보통 밝기', 3, 7, Color(0xFF9FB4D6), '동공이 중간 크기예요.'),
        LabZone('밝은 곳', 7, 10.01, Color(0xFFF3D98A), '홍채가 늘어나 동공이 작아져요 — 눈부심을 막아요.'),
      ],
      readouts: [
        LabReadout('동공 지름', 'mm', (x) => 8 - 0.6 * x, 8),
        LabReadout('들어오는 빛 (어두울 때 대비)', '%', (x) => (8 - 0.6 * x) * (8 - 0.6 * x) * 100 / 64, 100),
      ],
      missions: [
        LabMission('동공 지름이 5 mm인 밝기 찾기', (x, s) => x.round() == 5),
        LabMission('세 구간 모두 확인하기', (x, s) => s.length >= 3),
      ],
    ),
    const SortSpec(
      title: '반응 분류 놀이',
      guide: '반응 카드를 골라 대뇌가 판단하는 반응과 무조건 반사로 나눠 봐요!',
      bins: ['의식적 반응', '무조건 반사'],
      items: [
        SortItem('공 받기', 0, '공을 보고 대뇌가 판단해 손을 뻗어요.'),
        SortItem('신호 보고 건너기', 0, '신호를 보고 판단해서 건너요.'),
        SortItem('알람 끄기', 0, '소리를 듣고 판단해 버튼을 눌러요.'),
        SortItem('문제 풀기', 0, '생각하고 판단하는 대뇌의 일이에요.'),
        SortItem('뜨거워 손 떼기', 1, '척수가 중추 — 생각보다 먼저 손을 떼요.'),
        SortItem('무릎 반사', 1, '척수가 중추인 반사예요.'),
        SortItem('재채기', 1, '연수가 중추인 반사예요.'),
        SortItem('동공 크기 변화', 1, '중간뇌가 중추인 반사예요.'),
      ],
    ),
  ],
  deepTitle: '생명과학 맛보기 · 시냅스',
  deep: const [
    DeepScreen(
      image: _ner,
      headline: '고등 **생명과학**에서는 뉴런과 뉴런 사이의 틈인 **시냅스**에서 신호가 어떻게 전달되는지 배워요.',
      cards: [
        ('흥분의 전도', '한 뉴런 안에서는 전기 신호로 빠르게 전달돼요.'),
        ('흥분의 전달', '시냅스에서는 신경 전달 물질이 한쪽 방향으로만 이동해 신호를 넘겨요.'),
      ],
      ask: '시냅스에서 신호가 전달되는 방향은?',
      choices: ['한쪽 방향', '양쪽 방향'],
      correct: 0,
      answerNote: '맞아요! 신경 전달 물질은 축삭 돌기 끝에서만 나와 **한쪽 방향**으로 전달돼요.',
    ),
  ],
  mathStyle: g3u20MathStyle,
);
