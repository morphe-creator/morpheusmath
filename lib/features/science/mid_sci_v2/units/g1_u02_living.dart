// 과학 1 · (2) 생물의 구성과 다양성 (9과02-01~05) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g1u02_math/g1u02_math.dart';

const _cel = StudyImage('assets/images/mid_science/v2/msci_g1u2_cells.webp', '현미경과 식물 세포 · 동물 세포 모형');
const _wet = StudyImage('assets/images/mid_science/v2/msci_g1u2_wetland.webp', '다양한 생물이 함께 사는 봄 습지');
const _hi = Color(0xFF229B64);

// Step 1: 배율과 시야 속 세포 수
List<List<String>> _scopeRows(int n, int o, {bool answer = false}) => [
      ['', '접안 렌즈', '대물 렌즈', '총배율', '지름 방향 세포 수'],
      ['처음', '10배', '4배', '40배', '$n개'],
      ['바꾼 뒤', '10배', '$o배', answer ? '${10 * o}배' : '?', answer ? '${n * 40 ~/ (10 * o)}개' : '?'],
    ];

// Step 2: 습지 복원 뒤 새의 종 수
GraphSpec _birdGraph(int s0, int d, {(int, int)? span}) => GraphSpec(
      tMax: 10,
      vMax: 110,
      tStep: 2,
      vStep: 10,
      xTitle: '복원 후 지난 기간 (년)',
      yTitle: '새의 종 수 (종)',
      shapes: [
        GLine([for (var t = 0; t <= 8; t += 2) (t.toDouble(), (s0 + d * t).toDouble())], const Color(0xFF229B64)),
        GDots([for (var t = 0; t <= 8; t += 2) (t.toDouble(), (s0 + d * t).toDouble())], const Color(0xFF13643F)),
        if (span != null && span.$2 > 8) GLine([(8, (s0 + 8 * d).toDouble()), (span.$2.toDouble(), (s0 + span.$2 * d).toDouble())], const Color(0xFFD9262B), w: 2.2, dashed: true),
      ],
      labels: span == null
          ? const []
          : [
              for (final t in {span.$1, span.$2}) GLabel(t.toDouble(), (s0 + d * t).toDouble(), '${s0 + d * t}종', color: const Color(0xFFD9262B), anchor: Alignment.bottomCenter),
            ],
      caption: '해마다 같은 계절에 같은 구역에서 조사',
    );

// Step 3: 조사 구역의 생물 개체 수 (합 50)
const _names = ['참개구리', '청둥오리', '왜가리', '소금쟁이'];
const _counts = [
  [10, 15, 5, 20],
  [20, 10, 5, 15],
  [5, 20, 15, 10],
];
BarSpec _countBars(int set, {Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem(_names[i], _counts[set][i].toDouble())],
      yMax: 25,
      yStep: 5,
      yTitle: '개체 수 (마리)',
      hi: hi,
      caption: '습지 조사 구역에서 관찰한 동물 (모두 50마리)',
    );

final g1u02 = UnitSpec(
  area: SciArea.life,
  badge: '중과 (2)',
  book: '과학 1',
  title: '생물의 구성과 다양성',
  standards: const ['9과02-01', '9과02-02', '9과02-03', '9과02-04', '9과02-05'],
  study: const [
    StudyScreen(image: _cel, tag: StudyTag.example, headline: '양파 껍질과 입안 세포를 현미경으로 보면?', steps: [
      '양파 표피는 벽돌처럼 네모난 방들이 빽빽이 붙어 있어요.',
      '입안 상피 세포는 둥글고 말랑한 모양이에요.',
      '모양은 달라도 둘 다 생물을 이루는 기본 단위, **세포**예요.',
    ]),
    StudyScreen(image: _cel, tag: StudyTag.term, headline: '세포 속 구조와 하는 일', steps: [
      '**핵**: 유전 물질이 있어 생명 활동을 조절해요.',
      '**세포막**: 세포를 둘러싸고 물질 출입을 조절해요.',
      '**미토콘드리아**: 양분으로 생명 활동에 필요한 에너지를 만들어요.',
      '식물 세포에만 있는 **세포벽**(모양 유지)과 **엽록체**(광합성)!',
    ], terms: ['핵', '세포막', '미토콘드리아', '세포벽', '엽록체']),
    StudyScreen(image: _cel, tag: StudyTag.principle, headline: '세포가 모여 몸을 이뤄요.', steps: [
      '동물: **세포 → 조직 → 기관 → 기관계 → 개체**',
      '식물: **세포 → 조직 → 조직계 → 기관 → 개체**',
      '예: 근육 세포 → 근육 조직 → 위 → 소화계 → 사람',
    ], terms: ['조직', '기관', '기관계', '조직계']),
    StudyScreen(image: _wet, tag: StudyTag.term, headline: '봄 습지에서 만난 생물들', steps: [
      '한 지역에 다양한 생물이 어우러져 사는 것을 **생물다양성**이라고 해요.',
      '생물다양성은 **종 다양성 · 유전적 다양성 · 생태계 다양성**을 모두 포함해요.',
      '같은 종이라도 무늬나 색이 조금씩 다른 것은 **유전적 다양성**이에요.',
    ], terms: ['생물다양성', '종 다양성', '유전적 다양성', '생태계 다양성']),
    StudyScreen(image: _wet, tag: StudyTag.principle, headline: '생물을 무리 지어 **분류**해요.', steps: [
      '분류 단계: 종 · 속 · 과 · 목 · 강 · 문 · 계 — **종**이 가장 작은 단위예요.',
      '**종**: 자연에서 짝짓기하여 번식 능력이 있는 자손을 낳는 무리.',
      '5계: **원핵생물계 · 원생생물계 · 균계 · 식물계 · 동물계**',
      '서식지 보호, 외래종 관리, 멸종 위기종 보전으로 생물다양성을 지켜요.',
    ], terms: ['종', '5계', '생물다양성 보전']),
  ],
  dialogue: const [
    DialogueTurn(image: _cel, ask: '식물 세포에만 있고, **광합성**을 하는 구조는?', choices: ['핵', '엽록체', '미토콘드리아'], correct: 1,
        hints: {0: '핵은 식물 · 동물 세포 모두에 있어요.', 2: '미토콘드리아는 에너지를 만들어요. 두 세포 모두에 있어요.'}, right: '맞아요! 초록색 **엽록체**에서 빛을 받아 양분을 만들어요.'),
    DialogueTurn(image: _cel, ask: '세포에서 생명 활동에 필요한 **에너지**를 만드는 곳은?', choices: ['미토콘드리아', '세포벽', '세포막'], correct: 0,
        hints: {1: '세포벽은 식물 세포의 모양을 단단히 지켜요.', 2: '세포막은 물질 출입을 조절해요.'}, right: '정답! **미토콘드리아**는 세포의 발전소예요.'),
    DialogueTurn(image: _cel, ask: '위 · 심장처럼 여러 조직이 모여 일정한 일을 하는 단계는?', choices: ['조직', '기관', '개체'], correct: 1,
        hints: {0: '조직은 모양과 기능이 비슷한 세포의 모임이에요.', 2: '개체는 독립된 생물 하나 전체예요.'}, right: '맞아요! 위 · 심장 · 폐는 모두 **기관**이에요.'),
    DialogueTurn(image: _wet, ask: '말과 당나귀 사이에서 태어난 노새는 번식하지 못해요. 말과 당나귀는?', choices: ['같은 종', '다른 종', '같은 개체'], correct: 1,
        hints: {0: '같은 종이라면 번식 능력이 있는 자손이 태어나야 해요.', 2: '개체는 생물 한 마리를 뜻해요.'}, right: '정답! 자손이 번식하지 못하므로 말과 당나귀는 **다른 종**이에요.'),
    DialogueTurn(image: _wet, ask: '버섯과 곰팡이는 5계 중 어디에 속할까요?', choices: ['식물계', '균계', '원핵생물계'], correct: 1,
        hints: {0: '버섯은 광합성을 하지 못해요.', 2: '원핵생물은 핵막이 없는 세균 같은 생물이에요.'}, right: '맞아요! 포자로 번식하고 다른 생물을 분해해 양분을 얻는 **균계**예요.'),
  ],
  steps: [
    StepSpec(
      title: '현미경 배율과 보이는 세포 수',
      kind: '표 자료 · 배율 계산',
      icon: Icons.table_chart_rounded,
      hint: '총배율을 구하고, 배율이 커질 때 시야 속 세포 수가 어떻게 변하는지 계산해요.',
      talks: [
        DataTalk(
          lead: '현미경의 **총배율**은 눈 쪽 접안 렌즈와 물체 쪽 대물 렌즈의 배율을 **곱한 값**이에요. 표에서 두 렌즈의 배율을 찾아봐요.',
          materials: [TableSpec(_scopeRows(40, 10))],
          ask: '바꾼 뒤 접안 렌즈 10배, 대물 렌즈 10배일 때 **총배율**은?',
          choices: const ['20배', '100배', '1000배'],
          correct: 1,
          hints: const {0: '두 배율을 더하는 게 아니라 곱해요.', 2: '10 × 10을 다시 계산해 봐요.'},
          explain: '총배율 = 접안 렌즈 배율 × 대물 렌즈 배율 = 10 × 10 = **100배**',
          keyPoint: '총배율 = 접안 × 대물',
        ),
        DataTalk(
          lead: '배율을 높이면 물체가 크게 보이는 대신, 한 번에 보이는 범위(시야)는 **좁아져요**. 표의 세포 수 변화를 확인해 봐요.',
          materials: [TableSpec(_scopeRows(40, 10), hiRows: {2: _hi})],
          ask: '배율을 높이면 시야에 보이는 세포 수는?',
          choices: const ['많아져요', '적어져요', '그대로예요'],
          correct: 1,
          hints: const {0: '크게 확대하면 보이는 범위가 좁아져요.', 2: '확대하면 시야에 들어오는 범위가 바뀌어요.'},
          explain: '배율이 2배가 되면 시야 지름은 2분의 1 → 지름 방향으로 보이는 세포 수도 **2분의 1**이 돼요.',
          keyPoint: '배율 ↑ → 시야 좁아짐 → 세포 수 ↓ (크기는 커 보임)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('n', [20, 40, 60, 80, 100, 120]), ParamRange('o', [10, 40])],
        defaults: const {'n': 40, 'o': 10},
        valid: (p) => (p['n']! * 40) % (10 * p['o']!) == 0,
        build: (p) {
          final n = p['n']!, o = p['o']!, m = 10 * o, ans = n * 40 ~/ m;
          return PracticeInstance(
            stem: '처음 40배에서 시야의 지름 방향으로 세포가 $n개 보였다. 접안 렌즈는 그대로 두고 대물 렌즈만 **$o배**로 바꾸면 지름 방향으로 몇 개의 세포가 보이는가?',
            questionMaterials: [TableSpec(_scopeRows(n, o))],
            solutionMaterials: [TableSpec(_scopeRows(n, o, answer: true), hiRows: {2: _hi}, caption: '해설: 바꾼 뒤 줄 계산')],
            correct: ans,
            distractors: [n * m ~/ 40, n, ans * 2, if (ans % 2 == 0) ans ~/ 2],
            fillStep: ans >= 10 ? 2 : 1,
            unit: '개',
            solution: [
              SolStep('바꾼 뒤 총배율 = 10 × $o = $m배 → 처음의 ${m ~/ 40}배'),
              SolStep('배율이 ${m ~/ 40}배가 되면 지름 방향 세포 수는 ${m ~/ 40}분의 1'),
              SolStep('$n ÷ ${m ~/ 40} = **$ans개**'),
            ],
            trap: '배율이 커지면 세포 수가 늘어난다고 착각해 곱하지 않기 — 시야가 좁아져 수는 줄어요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '습지 복원 뒤 새의 종 수',
      kind: '선그래프 · 변화량',
      icon: Icons.show_chart_rounded,
      hint: '해마다 일정하게 늘어나는 규칙을 읽고, 증가량과 미래 값을 구해요.',
      talks: [
        DataTalk(
          lead: '그래프는 습지를 복원한 뒤 해마다 관찰한 새의 종 수예요. 직선이면 같은 기간마다 **같은 수만큼** 늘어난 거예요.',
          materials: [_birdGraph(20, 5)],
          ask: '그래프에서 2년마다 새의 종 수는 몇 종씩 늘었나요?',
          choices: const ['5종', '10종', '20종'],
          correct: 1,
          hints: const {0: '5종은 1년 동안 늘어난 수예요. 2년 간격을 봐요.', 2: '20종은 처음(0년)의 종 수예요.'},
          explain: '20 → 30 → 40 → 50 → 60종, 2년마다 **10종씩** 늘었어요. 서식지가 되살아나면 종 다양성이 커져요.',
        ),
        DataTalk(
          lead: '일정하게 늘어나는 규칙을 알면 **선을 연장**해 앞으로의 종 수를 예측할 수 있어요. 2년마다 늘어나는 양을 이용해요.',
          materials: [_birdGraph(20, 5, span: (8, 10))],
          ask: '같은 빠르기로 늘면 10년 뒤 새의 종 수는?',
          choices: const ['60종', '70종', '80종'],
          correct: 1,
          hints: const {0: '60종은 8년 뒤의 값이에요.', 2: '2년 동안 늘어나는 양은 10종이에요.'},
          explain: '8년 뒤 60종 + 2년 동안 10종 = **70종**',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('s', [10, 20, 30]), ParamRange('d', [5, 10]), ParamRange('k', [0, 1, 2])],
        defaults: const {'s': 20, 'd': 5, 'k': 0},
        valid: (p) => p['s']! + 8 * p['d']! <= 110,
        build: (p) {
          final s0 = p['s']!, d = p['d']!, k = p['k']!;
          final span = [(0, 10), (2, 6), (0, 8)][k];
          final ans = k == 0 ? s0 + 10 * d : (span.$2 - span.$1) * d;
          final ask = ['복원 후 **10년**이 되었을 때 관찰될 새의 종 수는 몇 종인가?', '복원 후 **2년부터 6년까지** 늘어난 새의 종 수는 몇 종인가?', '복원 후 **8년 동안** 늘어난 새의 종 수는 몇 종인가?'][k];
          return PracticeInstance(
            stem: '그래프는 습지를 복원한 뒤 같은 구역에서 관찰된 새의 종 수를 나타낸 것이다. 같은 규칙이 이어진다고 할 때, $ask',
            questionMaterials: [_birdGraph(s0, d)],
            solutionMaterials: [_birdGraph(s0, d, span: span)],
            correct: ans,
            distractors: k == 0 ? [s0 + 8 * d, 10 * d, ans + 2 * d] : [s0 + span.$2 * d, span.$2 - span.$1, ans + 2 * d, ans - 2 * d],
            fillStep: 5,
            unit: '종',
            solution: [
              SolStep('그래프에서 1년마다 **$d종**씩 늘어나요 (2년마다 ${2 * d}종).'),
              if (k == 0) SolStep('10년 뒤: $s0 + $d × 10 = **$ans종**') else SolStep('${span.$1}년: ${s0 + span.$1 * d}종 → ${span.$2}년: ${s0 + span.$2 * d}종, 차이 = **$ans종**'),
            ],
            trap: k == 0 ? '그래프 끝(8년)의 값에서 멈추지 말고 규칙을 이어요.' : '나중 값 자체가 아니라 두 값의 **차이**를 구해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '습지 동물 개체 수와 비율',
      kind: '막대그래프 · 비율(%)',
      icon: Icons.bar_chart_rounded,
      hint: '막대그래프에서 개체 수를 읽고 전체에 대한 비율(%)을 구해요.',
      talks: [
        DataTalk(
          lead: '막대는 습지에서 관찰한 동물별 개체 수예요. 막대가 높을수록 그 동물이 **많이** 관찰된 거예요.',
          materials: [_countBars(0)],
          ask: '가장 많이 관찰된 동물은?',
          choices: const ['참개구리', '왜가리', '소금쟁이'],
          correct: 2,
          hints: const {0: '참개구리 막대는 10마리예요.', 1: '왜가리 막대가 가장 낮아요.'},
          explain: '가장 높은 막대는 **소금쟁이 20마리**예요. 막대의 높이가 곧 개체 수예요.',
        ),
        DataTalk(
          lead: '비율(%)은 부분을 **전체로 나눈 뒤 100을 곱해** 구해요. 먼저 전체 개체 수를 확인해요.',
          materials: [_countBars(0, hi: {0})],
          ask: '전체 50마리 중 참개구리 10마리는 몇 %일까요?',
          choices: const ['10 %', '20 %', '50 %'],
          correct: 1,
          hints: const {0: '10은 마릿수예요. 전체 50마리로 나눠요.', 2: '50은 전체 마릿수예요.'},
          explain: '10 ÷ 50 × 100 = **20 %**',
          keyPoint: '비율(%) = 부분 ÷ 전체 × 100',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 그래프 해석',
        params: const [ParamRange('set', [0, 1, 2]), ParamRange('j', [0, 1, 2, 3])],
        defaults: const {'set': 0, 'j': 1},
        valid: (p) => true,
        build: (p) {
          final c = _counts[p['set']!], j = p['j']!, ans = c[j] * 2;
          return PracticeInstance(
            stem: '그래프는 습지 조사 구역에서 관찰한 동물 50마리의 개체 수를 나타낸 것이다. 전체 동물 중 **${_names[j]}**가 차지하는 비율은 몇 %인가?',
            questionMaterials: [_countBars(p['set']!)],
            solutionMaterials: [_countBars(p['set']!, hi: {j})],
            correct: ans,
            distractors: [c[j], 100 - ans, c[(j + 1) % 4] * 2, ans + 10],
            fillStep: 5,
            unit: '%',
            solution: [
              SolStep('${_names[j]} 막대: **${c[j]}마리**, 전체: ${c.join(' + ')} = 50마리'),
              SolStep('${c[j]} ÷ 50 × 100 = **$ans %**'),
            ],
            trap: '마릿수(${c[j]})를 그대로 %로 답하지 않기 — 전체 50마리에 대한 비율로 바꿔요.',
          );
        },
      ),
    ),
  ],
  interactions: const [
    SortSpec(
      title: '세포 구조 분류 놀이',
      guide: '세포 구조 카드를 골라 식물 세포에만 있는지, 두 세포 모두에 있는지 나눠 봐요!',
      bins: ['식물 세포에만', '식물 · 동물 세포 모두'],
      items: [
        SortItem('세포벽', 0, '식물 세포의 모양을 단단히 유지해요.'),
        SortItem('엽록체', 0, '광합성으로 양분을 만들어요.'),
        SortItem('핵', 1, '유전 물질로 생명 활동을 조절해요.'),
        SortItem('세포막', 1, '모든 세포를 둘러싸요.'),
        SortItem('미토콘드리아', 1, '두 세포 모두 에너지를 만들어야 해요.'),
        SortItem('세포질', 1, '세포 안을 채우는 부분이에요.'),
      ],
    ),
    SortSpec(
      title: '5계 분류 놀이',
      guide: '생물 카드를 골라 알맞은 계에 넣어 봐요. 핵막 · 광합성 · 몸의 구조를 떠올려요!',
      bins: ['원핵생물계', '원생생물계', '균계', '식물계', '동물계'],
      items: [
        SortItem('대장균', 0, '핵막이 없는 세균이에요.'),
        SortItem('아메바', 1, '핵막이 있는 단세포 생물이에요.'),
        SortItem('미역', 1, '광합성을 하지만 뿌리 · 줄기 · 잎이 구분되지 않아요.'),
        SortItem('버섯', 2, '포자로 번식하고 광합성을 못 해요.'),
        SortItem('곰팡이', 2, '균사로 이루어져 있어요.'),
        SortItem('고사리', 3, '광합성을 하고 뿌리 · 줄기 · 잎이 있어요.'),
        SortItem('소나무', 3, '광합성을 하는 육상 식물이에요.'),
        SortItem('참새', 4, '다른 생물을 먹어 양분을 얻고 스스로 움직여요.'),
      ],
    ),
  ],
  deepTitle: '생명과학 맛보기 · DNA로 보는 분류',
  deep: const [
    DeepScreen(
      image: _wet,
      headline: '고등 **생명과학**에서는 겉모습뿐 아니라 DNA를 비교해 생물의 관계를 밝혀요.',
      cards: [
        ('3역 체계', '생물을 세균역 · 고세균역 · 진핵생물역 셋으로 크게 나누기도 해요.'),
        ('DNA 비교', 'DNA 염기 서열이 비슷할수록 가까운 친척이에요.'),
        ('생물다양성 보전', '유전적 다양성이 큰 집단일수록 환경 변화에 살아남을 가능성이 커요.'),
      ],
      ask: '사람과 DNA가 가장 비슷한 생물은?',
      choices: ['침팬지', '표고버섯', '대장균'],
      correct: 0,
      answerNote: '맞아요! 사람과 침팬지는 같은 영장목으로, DNA가 매우 비슷해요.',
    ),
  ],
  mathStyle: g1u02MathStyle,
);
