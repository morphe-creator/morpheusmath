// 과학 1 · (4) 물질의 상태 변화 (9과04-01~04) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g1u04_math/g1u04_math.dart';

const _dif = StudyImage('assets/images/mid_science/v2/msci_g1u4_diffusion.webp', '물속에 퍼지는 잉크, 퍼지는 향수, 마르는 빨래');
const _sta = StudyImage('assets/images/mid_science/v2/msci_g1u4_states.webp', '녹는 얼음 · 물방울 맺힌 컵 · 김이 나는 주전자');
const _hi = Color(0xFF7B4FD1);

// Step 1: 고체 가열 곡선 (20 °C에서 시작)
GraphSpec _meltGraph(int mp, int t1, int dur, {bool mark = false}) {
  final t2 = t1 + dur;
  return GraphSpec(
    tMax: 14,
    vMax: 100,
    tStep: 2,
    vStep: 10,
    xTitle: '가열 시간 (분)',
    yTitle: '온도 (°C)',
    shapes: [
      GLine([(0, 20), (t1.toDouble(), mp.toDouble()), (t2.toDouble(), mp.toDouble()), ((t2 + 2).toDouble(), (mp + 20).toDouble())], const Color(0xFF7B4FD1)),
      if (mark) GLine([(t1.toDouble(), 0), (t1.toDouble(), mp.toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
      if (mark) GLine([(t2.toDouble(), 0), (t2.toDouble(), mp.toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
    ],
    labels: mark ? [GLabel((t1 + t2) / 2, mp.toDouble(), '녹는점 $mp °C', color: const Color(0xFFD9262B), anchor: Alignment.bottomCenter)] : const [],
    caption: '고체 물질을 약한 불로 일정하게 가열',
  );
}

// Step 2: 물 → 얼음 (질량 그대로, 부피 약 1.1배)
List<List<String>> _iceRows(int v, {bool answer = false}) => [
      ['', '물 (액체)', '얼음 (고체)'],
      ['예시 질량 (g)', '100', '100'],
      ['예시 부피 (mL)', '100', '110'],
      ['얼린 물의 부피 (mL)', '$v', answer ? '${v * 11 ~/ 10}' : '?'],
    ];

// Step 3: 온도별 1시간 증발량
const _temps = ['10 °C', '20 °C', '30 °C', '40 °C'];
const _rates = [
  [2, 3, 5, 8],
  [1, 2, 4, 6],
];
BarSpec _evapBars(int set, {Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem(_temps[i], _rates[set][i].toDouble())],
      yMax: 10,
      yStep: 2,
      yTitle: '1시간 증발량 (g)',
      hi: hi,
      caption: '같은 그릇 · 같은 바람에서 온도만 바꿔 측정',
    );

final g1u04 = UnitSpec(
  area: SciArea.chemistry,
  badge: '중과 (4)',
  book: '과학 1',
  title: '물질의 상태 변화',
  standards: const ['9과04-01', '9과04-02', '9과04-03', '9과04-04'],
  study: const [
    StudyScreen(image: _dif, tag: StudyTag.example, headline: '잉크 한 방울, 향수 한 번', steps: [
      '물에 떨어뜨린 잉크는 젓지 않아도 퍼져요.',
      '방 한쪽에서 뿌린 향수 냄새가 반대편까지 퍼져요.',
      '젖은 빨래는 시간이 지나면 말라요. 무엇이 움직이고 있는 걸까요?',
    ]),
    StudyScreen(image: _dif, tag: StudyTag.principle, headline: '입자는 스스로 움직여요.', steps: [
      '물질을 이루는 **입자**는 끊임없이 스스로 움직여요.',
      '**확산**: 입자가 스스로 움직여 퍼져 나가는 현상 (잉크, 향수)',
      '**증발**: 액체 표면의 입자가 기체가 되어 날아가는 현상 (빨래 마르기)',
      '온도가 높을수록 입자가 활발해 확산과 증발이 빨라요.',
    ], terms: ['입자', '확산', '증발']),
    StudyScreen(image: _sta, tag: StudyTag.term, headline: '물질의 세 가지 상태', steps: [
      '**고체**: 입자가 규칙적으로 빽빽하게 배열 — 모양과 부피가 일정해요.',
      '**액체**: 배열이 불규칙하고 조금 떨어져 있어요 — 모양이 그릇에 따라 변해요.',
      '**기체**: 입자 사이가 매우 멀고 자유롭게 움직여요 — 모양과 부피가 일정하지 않아요.',
    ], terms: ['고체', '액체', '기체']),
    StudyScreen(image: _sta, tag: StudyTag.term, headline: '상태 변화의 이름', steps: [
      '고체 → 액체 **융해**, 액체 → 고체 **응고**',
      '액체 → 기체 **기화**, 기체 → 액체 **액화**',
      '고체 → 기체, 기체 → 고체는 모두 **승화**',
      '상태가 변해도 입자의 종류와 수는 그대로 → **질량은 변하지 않아요**.',
    ], terms: ['융해', '응고', '기화', '액화', '승화']),
    StudyScreen(image: _sta, tag: StudyTag.principle, headline: '상태 변화와 **열에너지**', steps: [
      '융해 · 기화 · 승화(고체 → 기체)는 열을 **흡수** → 주변이 시원해져요.',
      '응고 · 액화 · 승화(기체 → 고체)는 열을 **방출** → 주변이 따뜻해져요.',
      '압력이 일정할 때 순물질이 녹거나 끓는 동안 두 상태가 공존하면 **온도가 일정**해요 (녹는점 · 끓는점). 이때 받은 열은 상태를 바꾸는 데 쓰여요.',
    ], terms: ['흡수', '방출', '녹는점', '끓는점']),
  ],
  dialogue: const [
    DialogueTurn(image: _dif, ask: '젓지 않은 물에서 잉크가 퍼지는 현상은?', choices: ['확산', '증발', '응고'], correct: 0,
        hints: {1: '증발은 액체가 기체로 날아가는 거예요.', 2: '응고는 액체가 고체로 굳는 거예요.'}, right: '맞아요! 입자가 스스로 움직여 퍼지는 **확산**이에요.'),
    DialogueTurn(image: _sta, ask: '입자 사이가 가장 멀고 자유롭게 움직이는 상태는?', choices: ['고체', '액체', '기체'], correct: 2,
        hints: {0: '고체는 입자가 빽빽하게 붙어 있어요.', 1: '액체는 입자들이 아직 가까이 모여 있어요.'}, right: '정답! **기체** 입자는 멀리 떨어져 자유롭게 날아다녀요.'),
    DialogueTurn(image: _sta, ask: '차가운 컵 바깥에 물방울이 맺히는 상태 변화는?', choices: ['기화', '액화', '융해'], correct: 1,
        hints: {0: '기화는 액체가 기체가 되는 거예요. 반대 방향이에요.', 2: '융해는 고체가 녹는 거예요.'}, right: '맞아요! 공기 중 수증기가 차가운 컵에 닿아 물이 되는 **액화**예요.'),
    DialogueTurn(image: _sta, ask: '여름날 마당에 물을 뿌리면 시원해지는 까닭은?', choices: ['물이 기화하며 열을 흡수해서', '물이 액화하며 열을 방출해서', '물이 응고해서'], correct: 0,
        hints: {1: '열을 방출하면 오히려 따뜻해져요.', 2: '여름에 물이 얼지는 않아요.'}, right: '정답! 물이 증발(기화)하며 주변의 열을 **흡수**해요.'),
    DialogueTurn(image: _sta, ask: '얼음이 녹는 동안 온도는 어떻게 될까요?', choices: ['계속 올라요', '일정해요', '내려가요'], correct: 1,
        hints: {0: '받은 열이 온도를 올리는 데 쓰이지 않아요.', 2: '가열하는데 내려가지는 않아요.'}, right: '맞아요! 받은 열이 상태 변화에 쓰여 **녹는점에서 일정**해요.'),
  ],
  steps: [
    StepSpec(
      title: '고체 가열 곡선 읽기',
      kind: '선그래프 · 녹는점',
      icon: Icons.show_chart_rounded,
      hint: '온도가 일정한 구간을 찾아 녹는점과 녹는 데 걸린 시간을 읽어요.',
      talks: [
        DataTalk(
          lead: '고체를 계속 가열하는데 온도가 잠시 **멈추는 구간**이 있어요. 이때 받은 열은 온도를 올리지 않고 상태를 바꾸는 데 쓰여요.',
          materials: [_meltGraph(50, 4, 6)],
          ask: '그래프에서 온도가 일정한 구간에서는 무슨 일이 일어날까요?',
          choices: const ['물질이 녹고 있어요', '가열을 멈췄어요', '물질이 끓어 없어졌어요'],
          correct: 0,
          hints: const {1: '가열은 계속하고 있어요.', 2: '평평한 구간 뒤에도 온도가 다시 올라가요.'},
          explain: '받은 열이 고체를 액체로 바꾸는 데 쓰여 온도가 **일정**해요. 이 온도가 **녹는점**!',
        ),
        DataTalk(
          lead: '녹는 동안 온도가 일정하게 유지되는 그 온도가 **녹는점**이에요. 그래프의 평평한 구간이 몇 °C인지 읽어 봐요.',
          materials: [_meltGraph(50, 4, 6, mark: true)],
          ask: '이 물질의 녹는점은?',
          choices: const ['20 °C', '50 °C', '70 °C'],
          correct: 1,
          hints: const {0: '20 °C는 가열을 시작한 온도예요.', 2: '70 °C는 다 녹은 뒤의 온도예요.'},
          explain: '평평한 구간의 온도 **50 °C**가 녹는점이에요. 녹는점은 물질마다 달라 물질을 구별하는 특성이 돼요.',
          keyPoint: '평평한 구간 = 상태 변화 중',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 그래프 해석',
        params: const [ParamRange('mp', [40, 50, 60]), ParamRange('t1', [2, 4]), ParamRange('dur', [4, 6]), ParamRange('k', [0, 1])],
        defaults: const {'mp': 50, 't1': 2, 'dur': 6, 'k': 0},
        valid: (p) => true,
        build: (p) {
          final mp = p['mp']!, t1 = p['t1']!, dur = p['dur']!, k = p['k']!, t2 = t1 + dur;
          return PracticeInstance(
            stem: k == 0
                ? '그래프는 어떤 고체 물질을 일정하게 가열할 때의 온도 변화이다. 이 물질이 **모두 녹는 데 걸린 시간**은 몇 분인가?'
                : '그래프는 어떤 고체 물질을 일정하게 가열할 때의 온도 변화이다. 이 물질의 **녹는점**은 몇 °C인가?',
            questionMaterials: [_meltGraph(mp, t1, dur)],
            solutionMaterials: [_meltGraph(mp, t1, dur, mark: true)],
            correct: k == 0 ? dur : mp,
            distractors: k == 0 ? [t2, t1, dur + 2] : [mp + 20, 20, mp - 10],
            fillStep: k == 0 ? 1 : 10,
            unit: k == 0 ? '분' : '°C',
            solution: [
              SolStep('온도가 일정한 구간: **$t1분 ~ $t2분**, 온도 **$mp °C**'),
              if (k == 0) SolStep('녹는 데 걸린 시간 = $t2 − $t1 = **$dur분**') else SolStep('상태 변화 중 일정한 온도 = 녹는점 **$mp °C**'),
            ],
            trap: k == 0 ? '구간이 끝나는 시각($t2분)이 아니라 구간의 **길이**를 구해요.' : '처음 온도(20 °C)나 마지막 온도를 녹는점으로 착각하지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '물이 얼 때 질량과 부피',
      kind: '표 자료 · 보존과 변화',
      icon: Icons.table_chart_rounded,
      hint: '상태가 변할 때 질량은 그대로, 물은 얼면 부피가 늘어나는 것을 표에서 확인해요.',
      talks: [
        DataTalk(
          lead: '표는 물이 얼기 전과 언 뒤의 질량 · 부피를 잰 결과예요. 상태가 변해도 **입자의 수**는 그대로예요.',
          materials: [TableSpec(_iceRows(200))],
          ask: '물이 얼어 얼음이 되면 질량은?',
          choices: const ['줄어요', '그대로예요', '늘어나요'],
          correct: 1,
          hints: const {0: '입자가 빠져나가지 않았어요.', 2: '입자가 새로 생기지 않았어요.'},
          explain: '입자의 종류와 수가 그대로라 **질량은 변하지 않아요**. 표의 예시도 100 g → 100 g!',
        ),
        DataTalk(
          lead: '입자 수는 같아도 **입자 배열**이 바뀌면 부피는 달라질 수 있어요. 물은 얼 때 특별한 배열을 만들어요.',
          materials: [TableSpec(_iceRows(200), hiRows: {2: _hi})],
          ask: '그렇다면 부피는?',
          choices: const ['줄어요', '그대로예요', '늘어나요'],
          correct: 2,
          hints: const {0: '대부분의 물질은 줄지만 물은 특별해요.', 1: '예시 줄의 부피 값을 비교해 봐요.'},
          explain: '물은 얼 때 입자 배열에 빈 공간이 생겨 부피가 약 **10 % 늘어요** (100 → 110 mL). 겨울철 수도관이 터지는 까닭이에요.',
          keyPoint: '질량 보존 · 물은 얼면 부피 증가(예외)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('v', [200, 300, 400, 500]), ParamRange('k', [0, 1])],
        defaults: const {'v': 300, 'k': 0},
        valid: (p) => true,
        build: (p) {
          final v = p['v']!, k = p['k']!, ice = v * 11 ~/ 10;
          return PracticeInstance(
            stem: k == 0
                ? '표의 예시를 참고할 때, 물 **$v mL**를 모두 얼리면 얼음의 부피는 약 몇 mL가 되는가?'
                : '표의 예시를 참고할 때, 물 **$v g**($v mL)을 모두 얼리면 얼음의 **질량**은 몇 g인가?',
            questionMaterials: [TableSpec(_iceRows(v))],
            solutionMaterials: [TableSpec(_iceRows(v, answer: k == 0), hiRows: {k == 0 ? 2 : 1: _hi}, caption: '해설: 필요한 예시 줄 강조')],
            correct: k == 0 ? ice : v,
            distractors: k == 0 ? [v, v + 10, v * 9 ~/ 10] : [ice, v * 9 ~/ 10, v + 10],
            fillStep: 10,
            unit: k == 0 ? 'mL' : 'g',
            solution: k == 0
                ? [SolStep('예시: 물 100 mL → 얼음 110 mL, 부피가 **1.1배**'), SolStep('$v × 1.1 = **$ice mL**')]
                : [SolStep('상태가 변해도 입자의 종류와 수는 그대로'), SolStep('질량은 변하지 않아 **$v g**')],
            trap: k == 0 ? '10 mL만 더하지 않기 — 부피는 처음 양에 비례해 늘어요.' : '부피가 늘었다고 질량까지 늘었다고 착각하지 않기!',
          );
        },
      ),
    ),
    StepSpec(
      title: '온도별 증발량 막대그래프',
      kind: '막대그래프 · 빠르기',
      icon: Icons.bar_chart_rounded,
      hint: '1시간 증발량으로 물이 모두 증발하는 데 걸리는 시간을 구해요.',
      talks: [
        DataTalk(
          lead: '막대는 온도별로 1시간 동안 증발한 물의 양이에요. 온도가 높을수록 입자 운동이 **활발**해져요.',
          materials: [_evapBars(0)],
          ask: '온도가 높을수록 1시간 증발량은?',
          choices: const ['많아요', '적어요', '같아요'],
          correct: 0,
          hints: const {1: '오른쪽(높은 온도) 막대가 더 높아요.', 2: '막대 높이가 서로 달라요.'},
          explain: '온도가 높을수록 입자 운동이 활발해 표면에서 **더 많이** 날아가요.',
        ),
        DataTalk(
          lead: '1시간 증발량이 일정하면, 전체 양을 1시간 증발량으로 **나누어** 모두 증발하는 시간을 구할 수 있어요.',
          materials: [_evapBars(0, hi: {2})],
          ask: '30 °C에서 1시간에 5 g씩 증발하면 15 g은 몇 시간 만에 모두 증발할까요?',
          choices: const ['3시간', '5시간', '10시간'],
          correct: 0,
          hints: const {1: '5는 1시간 증발량이에요.', 2: '15에서 5를 빼면 10이지만 그건 시간이 아니에요.'},
          explain: '15 ÷ 5 = **3시간**',
          keyPoint: '걸리는 시간 = 전체 양 ÷ 1시간 양',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('set', [0, 1]), ParamRange('j', [0, 1, 2, 3]), ParamRange('h', [3, 5])],
        defaults: const {'set': 0, 'j': 3, 'h': 3},
        valid: (p) => true,
        build: (p) {
          final r = _rates[p['set']!], j = p['j']!, h = p['h']!, m = r[j] * h;
          final other = r[(j + 1) % 4];
          return PracticeInstance(
            stem: '그래프는 같은 조건에서 온도만 달리하여 측정한 물의 1시간 증발량이다. **${_temps[j]}**에서 물 **$m g**이 모두 증발하는 데 걸리는 시간은 몇 시간인가?',
            questionMaterials: [_evapBars(p['set']!)],
            solutionMaterials: [_evapBars(p['set']!, hi: {j})],
            correct: h,
            distractors: [if (m % other == 0) m ~/ other, h + 1, h + 2, if (h > 1) h - 1, r[j]],
            fillStep: 1,
            unit: '시간',
            solution: [
              SolStep('${_temps[j]} 막대: 1시간에 **${r[j]} g**'),
              SolStep('$m ÷ ${r[j]} = **$h시간**'),
            ],
            trap: '다른 온도의 막대를 읽거나, 1시간 증발량(${r[j]} g)을 답으로 쓰지 않기.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '물의 상태 온도계',
      guide: '온도를 바꿔 물이 얼음 · 물 · 수증기 중 어떤 상태인지 확인해요. (1기압 기준)',
      varLabel: '물의 온도',
      unit: '°C',
      min: -20,
      max: 120,
      step: 5,
      zones: const [
        LabZone('얼음 (고체)', -20, 0, Color(0xFFBFE3F2), '입자가 규칙적으로 배열돼 제자리에서 떨고 있어요.'),
        LabZone('물 (액체)', 0, 100, Color(0xFF7FB2D9), '입자가 서로 미끄러지듯 자리를 바꿔요. 0 °C에서는 녹는 중!'),
        LabZone('수증기 (기체)', 100, 121, Color(0xFFE8D9F2), '입자가 멀리 떨어져 빠르게 날아다녀요. 100 °C에서는 끓는 중!'),
      ],
      readouts: [LabReadout('입자 운동 활발한 정도', '%', (x) => (x + 20) * 100 / 140, 100)],
      missions: [
        LabMission('세 가지 상태 모두 만나기', (x, s) => s.length >= 3),
        LabMission('물이 끓는 온도 찾기', (x, s) => x.round() == 100),
        LabMission('얼음이 녹는 온도 찾기', (x, s) => x.round() == 0),
      ],
    ),
    const SortSpec(
      title: '열 흡수 · 방출 분류 놀이',
      guide: '상태 변화 장면을 골라 열을 흡수하는지, 방출하는지 나눠 봐요!',
      bins: ['열 흡수 (주변이 시원)', '열 방출 (주변이 따뜻)'],
      items: [
        SortItem('아이스크림 상자에 드라이아이스를 넣는다', 0, '드라이아이스가 승화하며 열을 흡수해요.'),
        SortItem('여름에 마당에 물을 뿌린다', 0, '물이 기화하며 열을 흡수해요.'),
        SortItem('땀이 마르면 시원하다', 0, '땀이 증발하며 열을 흡수해요.'),
        SortItem('얼음 주머니로 열을 내린다', 0, '얼음이 융해하며 열을 흡수해요.'),
        SortItem('눈 오는 날 날씨가 포근하다', 1, '수증기가 눈으로 승화하며 열을 방출해요.'),
        SortItem('과일 나무에 물을 뿌려 냉해를 막는다', 1, '물이 얼며(응고) 열을 방출해요.'),
        SortItem('스팀 다리미의 김이 옷을 데운다', 1, '수증기가 액화하며 열을 방출해요.'),
      ],
    ),
  ],
  deepTitle: '화학 맛보기 · 분자 사이의 힘',
  deep: const [
    DeepScreen(
      image: _sta,
      headline: '고등 **화학**에서는 녹는점 · 끓는점이 다른 까닭을 **분자 사이의 힘**으로 설명해요.',
      cards: [
        ('분자 사이의 힘', '분자끼리 끌어당기는 힘이 클수록 떼어 놓기 어려워 녹는점 · 끓는점이 높아요.'),
        ('물의 특별함', '물 분자는 수소 결합으로 강하게 끌어당겨, 크기에 비해 끓는점이 높고 얼면 부피가 커져요.'),
      ],
      ask: '끓는점이 높은 물질은 분자 사이의 힘이 어떨까요?',
      choices: ['커요', '작아요', '상관없어요'],
      correct: 0,
      answerNote: '맞아요! 분자 사이의 힘이 **클수록** 기체로 떼어 내는 데 열이 많이 들어 끓는점이 높아요.',
    ),
  ],
  mathStyle: g1u04MathStyle,
);
