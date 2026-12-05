// 과학 3 · (23) 과학과 나의 미래 (9과23-01~02) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g3u23_math/g3u23_math.dart';

const _job = StudyImage('assets/images/mid_science/v2/msci_g3u23_jobs.webp', '로봇 · 현미경 · 망원경 · 지구본으로 일하는 여러 과학 분야의 사람들');
const _fut = StudyImage('assets/images/mid_science/v2/msci_g3u23_future.webp', '태양광 · 풍력 · 드론 · 자율 주행 버스가 있는 미래 도시를 바라보는 두 학생');
const _hi = Color(0xFFC96A00);

// Step 1: 우리 반 관심 과학 분야 설문
const _fields = ['공학·기술', '생명·의료', '지구·환경', '기초 과학'];
const _pct = [40, 30, 20, 10];
List<List<String>> _surveyRows(int n, {int? hide, bool answer = false}) => [
      ['관심 분야', ..._fields, '합계'],
      ['학생 수 (명)', for (var i = 0; i < 4; i++) (i == hide && !answer) ? '?' : '${_pct[i] * n ~/ 100}', '$n'],
    ];

// Step 2: 어느 과학기술 분야의 일자리 지수 (가상 자료, 2020년 = 100)
GraphSpec _jobs(int r, {int? at, int? v}) => GraphSpec(
      tMax: 10,
      vMax: 360,
      tStep: 1,
      vStep: 40,
      xTitle: '2020년부터 지난 해 (년)',
      yTitle: '일자리 지수',
      shapes: [
        GLine([(0, 100), (10, (100 + 10 * r).toDouble())], const Color(0xFFC96A00)),
        GDots([for (var t = 0; t <= 10; t += 2) (t.toDouble(), (100 + r * t).toDouble())], const Color(0xFF8A4A00)),
        if (at != null) GLine([(at.toDouble(), 0), (at.toDouble(), v!.toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: at == null ? const [] : [GLabel(at.toDouble(), v!.toDouble(), '$at년 · $v', color: const Color(0xFFD9262B), anchor: Alignment.bottomRight)],
      caption: '가상 자료: 2020년을 100으로 둔 일자리 지수',
    );

// Step 3: 한 주의 과학 공부 계획 (분)
const _subj = ['물리', '화학', '생명과학', '지구과학'];
const _mins = [60, 40, 60, 40];
BarSpec _plan({Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem(_subj[i], _mins[i].toDouble())],
      yMax: 80,
      yStep: 20,
      yTitle: '한 주 공부 시간 (분)',
      hi: hi,
      caption: '한 주의 과학 공부 계획 (합계 200분)',
    );

final g3u23 = UnitSpec(
  area: SciArea.integrated,
  badge: '중과 (23)',
  book: '과학 3',
  title: '과학과 나의 미래',
  standards: const ['9과23-01', '9과23-02'],
  study: const [
    StudyScreen(image: _fut, tag: StudyTag.example, headline: '10년 뒤 우리 동네는 어떤 모습일까요?', steps: [
      '하늘에는 드론이 택배를 나르고, 도로에는 자율 주행 버스가 달려요.',
      '지붕마다 태양 전지, 언덕에는 풍력 발전기가 돌아가요.',
      '이 모든 것을 만드는 사람들은 지금 과학을 배우는 여러분이에요.',
    ]),
    StudyScreen(image: _job, tag: StudyTag.term, headline: '과학과 관련된 **직업**', steps: [
      '물리 · 공학: 로봇 공학자, 반도체 엔지니어 / 화학: 신소재 · 신약 연구원',
      '생명과학: 의사, 유전 상담 전문가 / 지구과학: 기상 예보관, 천문학자',
      '과학 지식은 과학자가 아닌 직업에서도 문제 해결의 바탕이 돼요.',
    ], terms: ['과학기술 직업', '진로']),
    StudyScreen(image: _fut, tag: StudyTag.principle, headline: '과학기술의 **발달**과 새로운 직업', steps: [
      '인공지능 · 빅데이터 · 로봇 등이 발달하며 새로운 직업이 생겨나요.',
      '여러 분야를 합친 **융합** 직업이 늘어요 (예: 인공지능 의료 전문가).',
      '자료를 해석하고 근거로 판단하는 **과학적 사고력**이 중요해져요.',
    ], terms: ['융합', '과학적 사고력']),
    StudyScreen(image: _job, tag: StudyTag.principle, headline: '나의 진로 **탐색**과 **윤리**', steps: [
      '관심 분야 찾기 → 관련 직업 조사 → 필요한 역량 알아보기 → 실천 계획 세우기',
      '과학기술은 편리함과 함께 문제도 만들 수 있어요 (개인 정보 · 환경).',
      '과학기술인은 연구 윤리를 지키고 사회에 미칠 영향을 생각해야 해요.',
    ], terms: ['진로 탐색', '과학기술 윤리']),
  ],
  dialogue: const [
    DialogueTurn(image: _job, ask: '날씨를 분석하고 예측하는 직업과 가장 관련 깊은 과목은?', choices: ['화학', '생명과학', '지구과학'], correct: 2,
        hints: {0: '물질의 변화보다 대기 현상을 다뤄요.', 1: '생물이 아니라 대기를 다뤄요.'}, right: '맞아요! 기상 예보관은 **지구과학**과 관련 깊어요.'),
    DialogueTurn(image: _job, ask: '새로운 약을 개발하는 연구원에게 특히 필요한 과목 지식은?', choices: ['물리', '화학', '지구과학'], correct: 1,
        hints: {0: '물질의 성질과 반응이 중요해요.', 2: '대기 · 지구가 아니라 물질을 다뤄요.'}, right: '정답! 물질의 반응을 다루는 **화학**이에요 (생명과학도 함께!).'),
    DialogueTurn(image: _fut, ask: '인공지능으로 질병을 진단하는 직업처럼 여러 분야를 합친 것을?', choices: ['융합', '분리', '복제'], correct: 0,
        hints: {1: '나누는 게 아니라 합쳐요.', 2: '똑같이 만드는 것이 아니에요.'}, right: '맞아요! 여러 분야가 만난 **융합** 직업이에요.'),
    DialogueTurn(image: _fut, ask: '진로 탐색의 첫 단계로 알맞은 것은?', choices: ['관심 분야 찾기', '바로 직업 결정하기'], correct: 0,
        hints: {1: '먼저 나를 알아야 해요.'}, right: '정답! 먼저 **관심 분야**를 찾아요.'),
    DialogueTurn(image: _job, ask: '연구 결과를 유리하게 바꿔 발표하는 것은?', choices: ['괜찮아요', '연구 윤리 위반이에요'], correct: 1,
        hints: {0: '과학은 정직한 자료에서 시작해요.'}, right: '맞아요! 자료 조작은 **연구 윤리 위반**이에요.'),
  ],
  steps: [
    StepSpec(
      title: '우리 반 관심 분야 설문',
      kind: '표 자료 · 백분율',
      icon: Icons.table_chart_rounded,
      hint: '비율(%) = 그 분야 학생 수 ÷ 전체 학생 수 × 100',
      talks: [
        DataTalk(
          lead: '설문 결과는 학생 수로 적지만, 반마다 인원이 다르니 비교할 때는 전체를 100으로 본 **백분율(%)**로 바꿔요.',
          materials: [TableSpec(_surveyRows(30))],
          ask: '공학·기술에 관심 있는 학생은 전체의 몇 %일까요?',
          choices: const ['12 %', '30 %', '40 %'],
          correct: 2,
          hints: const {0: '12는 학생 수예요.', 1: '30은 전체 학생 수예요.'},
          explain: '12 ÷ 30 × 100 = **40 %**',
        ),
        DataTalk(
          lead: '모든 분야의 백분율을 더하면 100 %가 돼요. 거꾸로, 백분율과 전체 인원을 알면 그 분야 학생 수를 구할 수 있어요.',
          materials: [TableSpec(_surveyRows(30, hide: 2), hiRows: {1: _hi})],
          ask: '지구·환경이 20 %라면 몇 명일까요?',
          choices: const ['3명', '6명', '20명'],
          correct: 1,
          hints: const {0: '3명은 기초 과학이에요.', 2: '20은 백분율이에요.'},
          explain: '30 × 20 ÷ 100 = **6명**',
          keyPoint: '백분율 = 부분 ÷ 전체 × 100',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('n', [20, 30, 40, 50]), ParamRange('k', [0, 1, 2, 3]), ParamRange('q', [0, 1])],
        defaults: const {'n': 40, 'k': 1, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final n = p['n']!, k = p['k']!, q = p['q']!;
          final c = _pct[k] * n ~/ 100, pc = _pct[k];
          return PracticeInstance(
            stem: q == 0
                ? '표는 우리 반 학생 $n명의 관심 과학 분야를 조사한 결과이다. **${_fields[k]}** 분야에 관심 있는 학생은 전체의 몇 %인가?'
                : '표는 우리 반 학생 $n명의 관심 과학 분야를 조사한 결과이다. **${_fields[k]}** 분야에 관심 있는 학생은 몇 명인가?',
            questionMaterials: [TableSpec(_surveyRows(n, hide: q == 1 ? k : null))],
            solutionMaterials: [TableSpec(_surveyRows(n, answer: true), hiRows: {1: _hi}, caption: '해설: 40 % + 30 % + 20 % + 10 % = 100 %')],
            correct: q == 0 ? pc : c,
            distractors: q == 0 ? [c, 100 - pc, pc * 2] : [n - c, c * 2, c + 1],
            fillStep: q == 0 ? 10 : 1,
            unit: q == 0 ? '%' : '명',
            solution: q == 0
                ? [SolStep('${_fields[k]} $c명, 전체 $n명'), SolStep('$c ÷ $n × 100 = **$pc %**')]
                : [SolStep('나머지 분야를 더해 전체 $n명에서 빼요'), SolStep('${_fields[k]} = **$c명** ($pc %)')],
            trap: q == 0 ? '학생 수($c명)를 그대로 %로 쓰면 안 돼요 — 전체로 나눠요.' : '합계 $n명을 빠뜨리지 말고 나머지를 더해 빼요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '과학기술 분야의 일자리 변화',
      kind: '선그래프 · 가상 자료',
      icon: Icons.show_chart_rounded,
      hint: '1년마다 늘어나는 양이 일정하면 지수 = 100 + 증가량 × 지난 해',
      talks: [
        DataTalk(
          lead: '지수는 기준 해(2020년)를 100으로 두고 비교한 값이에요. 이 가상 그래프는 직선이라 1년마다 **같은 크기씩** 늘어나요.',
          materials: [_jobs(20)],
          ask: '이 분야의 일자리 지수는 1년마다 얼마씩 늘어날까요?',
          choices: const ['10', '20', '40'],
          correct: 1,
          hints: const {0: '2년 뒤에 140이에요.', 2: '40은 2년 동안 늘어난 양이에요.'},
          explain: '100 → 140 (2년) → 1년마다 **20**',
        ),
        DataTalk(
          lead: '지수 200은 일자리가 기준 해의 **2배**가 되었다는 뜻이에요. 과학기술이 발달하는 분야에서는 이런 새로운 일자리가 빠르게 늘 수 있어요.',
          materials: [_jobs(20, at: 5, v: 200)],
          ask: '지수가 200이 되는 때는 2020년부터 몇 년 뒤일까요?',
          choices: const ['4년', '5년', '10년'],
          correct: 1,
          hints: const {0: '4년 뒤에는 180이에요.', 2: '10년 뒤에는 300이에요.'},
          explain: '(200 − 100) ÷ 20 = **5년**',
          keyPoint: '지수 = 기준 해를 100으로 둔 비교 값',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('r', [10, 20, 25]), ParamRange('t', [3, 5, 7]), ParamRange('x', [150, 200, 250]), ParamRange('q', [0, 1])],
        defaults: const {'r': 25, 't': 3, 'x': 200, 'q': 1},
        valid: (p) {
          final r = p['r']!, x = p['x']!;
          if (p['q'] == 0) return x == 150;
          return p['t'] == 3 && (x - 100) % r == 0 && (x - 100) ~/ r <= 10;
        },
        build: (p) {
          final r = p['r']!, t = p['t']!, x = p['x']!, q = p['q']!;
          final v = 100 + r * t, y = (x - 100) ~/ r;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 어느 과학기술 분야의 일자리 지수를 나타낸 가상 자료이다. 같은 빠르기로 늘어날 때 2020년부터 **$t년** 뒤의 지수는 얼마인가?'
                : '그래프는 어느 과학기술 분야의 일자리 지수를 나타낸 가상 자료이다. 지수가 처음으로 **$x**이 되는 때는 2020년부터 몇 년 뒤인가?',
            questionMaterials: [_jobs(r)],
            solutionMaterials: [q == 0 ? _jobs(r, at: t, v: v) : _jobs(r, at: y, v: x)],
            correct: q == 0 ? v : y,
            distractors: q == 0 ? [r * t, v + r, v - r] : [y * 2, y + 1, x ~/ r],
            fillStep: q == 0 ? r : 1,
            unit: q == 0 ? '' : '년',
            solution: q == 0
                ? [SolStep('처음 100, 1년마다 $r씩 증가'), SolStep('100 + $r × $t = **$v**')]
                : [SolStep('처음 100, 1년마다 $r씩 증가'), SolStep('($x − 100) ÷ $r = **$y년**')],
            trap: '기준 값 100을 빼거나 더하는 것을 잊지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '나의 과학 공부 계획',
      kind: '막대그래프 · 실천 계획',
      icon: Icons.bar_chart_rounded,
      hint: '분 ÷ 60 = 시간, 비율(%) = 과목 시간 ÷ 전체 시간 × 100',
      talks: [
        DataTalk(
          lead: '진로를 정했다면 **실천 계획**이 필요해요. 막대는 한 주 동안 과목별로 공부할 시간(분)이고, 모두 더하면 200분이에요.',
          materials: [_plan()],
          ask: '물리 공부 시간은 한 주 전체의 몇 %일까요?',
          choices: const ['20 %', '30 %', '60 %'],
          correct: 1,
          hints: const {0: '20 %는 화학 · 지구과학이에요.', 2: '60은 분이에요.'},
          explain: '60 ÷ 200 × 100 = **30 %**',
        ),
        DataTalk(
          lead: '계획을 꾸준히 지키면 시간이 쌓여요. 한 주 200분을 3주 동안 하면 600분 — 60분이 1시간이니 시간으로 바꿀 수 있어요.',
          materials: [_plan(hi: {0, 1, 2, 3})],
          ask: '3주 동안 공부한 시간은 모두 몇 시간일까요?',
          choices: const ['6시간', '10시간', '60시간'],
          correct: 1,
          hints: const {0: '600을 100으로 나누면 안 돼요.', 2: '60으로 나눠요.'},
          explain: '200 × 3 = 600분 → 600 ÷ 60 = **10시간**',
          keyPoint: '분 ÷ 60 = 시간',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 응용형 · 그래프 해석',
        params: const [ParamRange('w', [3, 6, 9, 12]), ParamRange('k', [0, 1, 2, 3]), ParamRange('q', [0, 1])],
        defaults: const {'w': 6, 'k': 0, 'q': 0},
        valid: (p) => p['q'] == 0 ? p['k'] == 0 : p['w'] == 3,
        build: (p) {
          final w = p['w']!, k = p['k']!, q = p['q']!;
          final h = 200 * w ~/ 60, pc = _mins[k] * 100 ~/ 200;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 한 주의 과학 공부 계획이다. 이 계획을 **$w주** 동안 지키면 공부한 시간은 모두 몇 시간인가?'
                : '그래프는 한 주의 과학 공부 계획이다. **${_subj[k]}** 공부 시간은 한 주 전체의 몇 %인가?',
            questionMaterials: [_plan()],
            solutionMaterials: [_plan(hi: q == 0 ? {0, 1, 2, 3} : {k})],
            correct: q == 0 ? h : pc,
            distractors: q == 0 ? [h ~/ 2, h * 2, h + 5] : [100 - pc, pc * 2, pc + 10],
            fillStep: q == 0 ? 5 : 10,
            unit: q == 0 ? '시간' : '%',
            solution: q == 0
                ? [SolStep('한 주 200분 × $w = ${200 * w}분'), SolStep('${200 * w} ÷ 60 = **$h시간**')]
                : [SolStep('${_subj[k]} ${_mins[k]}분, 전체 200분'), SolStep('${_mins[k]} ÷ 200 × 100 = **$pc %**')],
            trap: q == 0 ? '분을 100으로 나누지 않기 — 1시간은 60분이에요.' : '분(${_mins[k]})을 그대로 %로 쓰지 않기.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '꾸준함의 힘',
      guide: '하루 공부 시간을 바꿔 보며 한 달 · 1년 동안 쌓이는 시간을 확인해 봐요.',
      varLabel: '하루 공부 시간',
      unit: '분',
      min: 0,
      max: 120,
      step: 10,
      zones: const [
        LabZone('가볍게 시작', 0, 30, Color(0xFFF3E3C2), '하루 조금씩이라도 매일 하는 습관이 중요해요.'),
        LabZone('꾸준히', 30, 60, Color(0xFFF3C98A), '한 달이면 15시간 이상이 쌓여요.'),
        LabZone('집중 탐구', 60, 120.01, Color(0xFFE59A4A), '1년이면 수백 시간 — 전문가로 가는 첫걸음!'),
      ],
      readouts: [
        LabReadout('한 달 (30일)', '시간', (x) => x * 30 / 60, 60),
        LabReadout('1년 (360일)', '시간', (x) => x * 360 / 60, 720),
      ],
      missions: [
        LabMission('한 달에 20시간이 되는 하루 공부 시간 찾기', (x, s) => x.round() == 40),
        LabMission('세 구간 모두 확인하기', (x, s) => s.length >= 3),
      ],
    ),
    const SortSpec(
      title: '과학 직업 분류 놀이',
      guide: '직업 카드를 골라 가장 관련 깊은 과학 분야로 나눠 봐요!',
      bins: ['물리', '화학', '생명과학', '지구과학'],
      items: [
        SortItem('로봇 공학자', 0, '힘과 운동, 전기 회로를 다뤄요.'),
        SortItem('반도체 엔지니어', 0, '전자의 흐름과 전기를 다뤄요.'),
        SortItem('신약 연구원', 1, '물질의 반응으로 약을 만들어요.'),
        SortItem('배터리 소재 연구원', 1, '전지 속 화학 반응을 연구해요.'),
        SortItem('유전 상담 전문가', 2, '유전 원리로 가족의 형질을 상담해요.'),
        SortItem('수의사', 2, '동물의 몸과 질병을 다뤄요.'),
        SortItem('기상 예보관', 3, '대기와 날씨를 분석해요.'),
        SortItem('천문학자', 3, '별과 우주를 연구해요.'),
      ],
    ),
  ],
  deepTitle: '통합과학 맛보기 · 과학기술과 윤리',
  deep: const [
    DeepScreen(
      image: _fut,
      headline: '고등 **통합과학**에서는 과학기술이 사회에 미치는 영향과 **윤리**를 함께 생각해요.',
      cards: [
        ('빅데이터 · 인공지능', '편리하지만 개인 정보가 함부로 쓰이지 않도록 지켜야 해요.'),
        ('유전자 기술', '질병 치료에 쓰이지만 생명 윤리를 지키며 사용해야 해요.'),
      ],
      ask: '개인의 유전 정보를 이용한 연구에서 가장 먼저 지켜야 할 것은?',
      choices: ['본인의 동의', '빠른 결과 발표'],
      correct: 0,
      answerNote: '맞아요! 개인 정보는 **본인의 동의**를 받고 보호해야 해요.',
    ),
  ],
  mathStyle: g3u23MathStyle,
);
