// 과학 1 · (7) 태양계 (9과07-01~04) — 순수 데이터
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g1u07_math/g1u07_math.dart';

const _sol = StudyImage('assets/images/mid_science/v2/msci_g1u7_solar.webp', '태양과 여덟 행성, 혜성');
const _ngt = StudyImage('assets/images/mid_science/v2/msci_g1u7_night.webp', '북극성 둘레를 도는 별의 궤적과 망원경');
const _hi = Color(0xFF0E96A3);

// Step 1: 일주 운동 (1시간에 15°)
List<List<String>> _starRows(int h, {bool answer = false}) => [
      ['관측 시각', '20시', '22시', '${20 + h}시'],
      ['북극성 둘레로 돈 각도', '0°', '30°', answer ? '${15 * h}°' : '?'],
    ];

// Step 2: 흑점 수 변화 (극대 간격 P년)
GraphSpec _spotGraph(int p1, int per, int hs, {bool mark = false}) {
  final peaks = [for (var i = 0; i < 3; i++) p1 + i * per];
  final hts = [hs, hs + 40, hs - 20];
  final pts = <P>[];
  for (var i = 0; i < 3; i++) {
    if (peaks[i] > 30) break;
    final lo = peaks[i] - per ~/ 2;
    if (lo >= 0) pts.add((lo.toDouble(), 10));
    pts.add((peaks[i].toDouble(), hts[i].toDouble()));
  }
  final last = peaks.lastWhere((x) => x <= 30) + per ~/ 2;
  if (last <= 30) pts.add((last.toDouble(), 10));
  if (pts.first.$1 > 0) pts.insert(0, (0, 60));
  return GraphSpec(
    tMax: 30,
    vMax: 200,
    tStep: 2,
    vStep: 50,
    xTitle: '관측 시작 후 지난 기간 (년)',
    yTitle: '흑점 수 (개)',
    shapes: [
      GLine(pts, const Color(0xFFD9822B), smooth: true),
      if (mark) for (final x in peaks.where((x) => x <= 30)) GLine([(x.toDouble(), 0), (x.toDouble(), 200)], const Color(0xFFD9262B), w: 2, dashed: true),
    ],
    labels: mark ? [for (final x in peaks.where((x) => x <= 30)) GLabel(x.toDouble(), 190, '$x년', color: const Color(0xFFD9262B), anchor: Alignment.centerRight)] : const [],
    caption: '해마다 관측한 흑점 수의 변화 (단순화한 자료)',
  );
}

// Step 3: 같은 시각 같은 별자리의 이동 각도 (하루 약 1°)
BarSpec _shiftBars({Set<int> hi = const {}}) => BarSpec(
      const [BarItem('10일 뒤', 10), BarItem('20일 뒤', 20), BarItem('30일 뒤', 30)],
      yMax: 40,
      yStep: 10,
      yTitle: '서쪽으로 이동한 각도 (°)',
      hi: hi,
      caption: '매일 밤 같은 시각에 관측한 별자리의 위치 변화',
    );

double _lit(double day) => 50 * (1 - math.cos(2 * math.pi * (day - 1) / 29.5));

final g1u07 = UnitSpec(
  area: SciArea.earth,
  badge: '중과 (7)',
  book: '과학 1',
  title: '태양계',
  standards: const ['9과07-01', '9과07-02', '9과07-03', '9과07-04'],
  study: const [
    StudyScreen(image: _ngt, tag: StudyTag.example, headline: '밤하늘을 오래 찍은 사진', steps: [
      '카메라를 오래 열어 두고 밤하늘을 찍으면 별들이 동그란 선을 그려요.',
      '그 가운데에는 거의 움직이지 않는 **북극성**이 있어요.',
      '별이 움직인 걸까요, 지구가 움직인 걸까요?',
    ]),
    StudyScreen(image: _sol, tag: StudyTag.term, headline: '**태양계**의 가족', steps: [
      '태양계: 태양과 그 둘레를 도는 행성 · 위성 · 소행성 · 혜성 등',
      '**지구형 행성**(수성 · 금성 · 지구 · 화성): 작고 단단한 표면, 밀도가 커요.',
      '**목성형 행성**(목성 · 토성 · 천왕성 · 해왕성): 크고 기체로 이루어져 고리와 위성이 많아요.',
    ], terms: ['태양계', '지구형 행성', '목성형 행성']),
    StudyScreen(image: _sol, tag: StudyTag.principle, headline: '태양 표면과 대기', steps: [
      '**흑점**: 주변보다 온도가 낮아 어둡게 보이는 부분 — 흑점이 움직여 태양의 **자전**을 알 수 있어요.',
      '**쌀알 무늬**: 태양 표면 아래의 대류로 생긴 작은 무늬',
      '**홍염 · 플레어**: 태양 대기의 활동 — 흑점 수가 많을 때 활발해요.',
      '태양 활동이 활발하면 오로라가 잦아지고 통신 장애가 생길 수 있어요.',
    ], terms: ['흑점', '쌀알 무늬', '홍염', '플레어']),
    StudyScreen(image: _ngt, tag: StudyTag.principle, headline: '지구의 **자전**과 **공전**', steps: [
      '지구는 하루에 한 바퀴 자전 → 별이 **1시간에 15°**씩 도는 일주 운동',
      '지구는 1년에 한 바퀴 공전 → 같은 시각 별자리가 **하루 약 1°**씩 서쪽으로 이동',
      '그래서 계절마다 밤하늘의 별자리가 달라져요.',
    ], terms: ['자전', '일주 운동', '공전']),
    StudyScreen(image: _ngt, tag: StudyTag.principle, headline: '달의 **위상**과 일식 · 월식', steps: [
      '달은 햇빛을 반사해 빛나요. 공전하며 **위상**이 변해요 (삭 → 초승달 → 상현달 → 보름달 → 하현달 → 그믐달).',
      '**일식**: 달이 태양을 가림 (태양 – 달 – 지구, 삭일 때)',
      '**월식**: 지구 그림자가 달을 가림 (태양 – 지구 – 달, 보름달일 때)',
    ], terms: ['위상', '일식', '월식']),
  ],
  dialogue: const [
    DialogueTurn(image: _ngt, ask: '별이 1시간에 약 15°씩 도는 까닭은?', choices: ['지구가 자전해서', '별이 스스로 움직여서', '달이 공전해서'], correct: 0,
        hints: {1: '모든 별이 똑같이 도는 건 우리가 움직이기 때문이에요.', 2: '달의 공전은 한 달 주기예요.'}, right: '맞아요! 지구가 하루(24시간)에 360° **자전**하니 1시간에 15°예요.'),
    DialogueTurn(image: _sol, ask: '목성형 행성의 특징으로 알맞은 것은?', choices: ['단단한 암석 표면', '고리와 위성이 많아요', '크기가 가장 작아요'], correct: 1,
        hints: {0: '단단한 표면은 지구형 행성의 특징이에요.', 2: '목성은 태양계에서 가장 큰 행성이에요.'}, right: '정답! 목성형 행성은 크고, **고리와 위성이 많아요**.'),
    DialogueTurn(image: _sol, ask: '흑점이 어둡게 보이는 까닭은?', choices: ['주변보다 온도가 낮아서', '구멍이 뚫려서', '달 그림자라서'], correct: 0,
        hints: {1: '태양은 기체 덩어리라 구멍이 뚫리지 않아요.', 2: '달 그림자는 일식 때만 생겨요.'}, right: '맞아요! 흑점은 주변보다 **온도가 낮아** 어둡게 보여요.'),
    DialogueTurn(image: _ngt, ask: '일식이 일어날 때의 위치 순서는?', choices: ['태양 – 달 – 지구', '태양 – 지구 – 달', '달 – 태양 – 지구'], correct: 0,
        hints: {1: '이 순서는 지구 그림자가 달을 가리는 월식이에요.', 2: '태양이 가운데 있으면 가릴 수 없어요.'}, right: '정답! 달이 태양과 지구 **사이**에서 태양을 가려요.'),
    DialogueTurn(image: _ngt, ask: '보름달이 뜬 날 일어날 수 있는 것은?', choices: ['일식', '월식', '둘 다 아니에요'], correct: 1,
        hints: {0: '일식은 달이 태양 쪽에 있는 삭일 때예요.', 2: '보름달일 때 세 천체가 일직선이 될 수 있어요.'}, right: '맞아요! 보름달일 때 지구 그림자가 달을 가리면 **월식**이에요.'),
  ],
  steps: [
    StepSpec(
      title: '별의 일주 운동 관측표',
      kind: '표 자료 · 각도 계산',
      icon: Icons.table_chart_rounded,
      hint: '1시간에 15°라는 규칙으로 돈 각도나 걸린 시간을 구해요.',
      talks: [
        DataTalk(
          lead: '지구는 하루(24시간)에 한 바퀴(360°) 자전해요. 그래서 별도 하루에 360°를 도는 것처럼 보여요. 1시간 동안 도는 각을 생각해 봐요.',
          materials: [TableSpec(_starRows(4))],
          ask: '2시간 동안 30° 돌았다면 1시간에는 몇 ° 돌까요?',
          choices: const ['10°', '15°', '30°'],
          correct: 1,
          hints: const {0: '30을 2로 나눠 봐요.', 2: '30°는 2시간 동안 돈 각도예요.'},
          explain: '30° ÷ 2시간 = **15°**. 지구가 24시간에 360° 자전하기 때문이에요.',
        ),
        DataTalk(
          lead: '별의 일주 운동은 **지구 자전** 때문에 생기는 겉보기 운동이에요. 지구는 서쪽에서 동쪽으로 자전해요.',
          materials: [TableSpec(_starRows(4), hiRows: {1: _hi})],
          ask: '북쪽 하늘의 별은 북극성을 중심으로 어느 방향으로 돌까요?',
          choices: const ['시계 반대 방향', '시계 방향', '움직이지 않아요'],
          correct: 0,
          hints: const {1: '지구는 서쪽에서 동쪽으로 자전해요. 별은 그 반대로 보여요.', 2: '표에서 각도가 바뀌고 있어요.'},
          explain: '지구가 서 → 동으로 자전하니 별은 동 → 서, 북쪽 하늘에서는 **시계 반대 방향**으로 돌아요.',
          keyPoint: '일주 운동: 1시간에 15°, 북쪽 하늘은 시계 반대 방향',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('h', [3, 4, 5, 6, 8]), ParamRange('q', [0, 1])],
        defaults: const {'h': 4, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final h = p['h']!, q = p['q']!, a = 15 * h;
          return PracticeInstance(
            stem: q == 0
                ? '표는 북쪽 하늘의 별을 관측한 결과이다. 20시에서 **${20 + h}시**까지 별이 북극성 둘레로 돈 각도는 몇 °인가?'
                : '표는 북쪽 하늘의 별을 관측한 결과이다. 20시에 관측한 별이 북극성 둘레로 **$a°** 돌려면 몇 시간이 걸리는가?',
            questionMaterials: [TableSpec(_starRows(h))],
            solutionMaterials: [TableSpec(_starRows(h, answer: true), hiRows: {1: _hi}, caption: '해설: 1시간에 15°')],
            correct: q == 0 ? a : h,
            distractors: q == 0 ? [30 * h, 15 * (h - 1), a + 30] : [a ~/ 30 == 0 ? h + 2 : (a % 30 == 0 ? a ~/ 30 : h + 2), h + 1, h - 1],
            fillStep: q == 0 ? 15 : 1,
            unit: q == 0 ? '°' : '시간',
            solution: [
              SolStep('표: 2시간에 30° → 1시간에 **15°**'),
              if (q == 0) SolStep('$h시간 × 15° = **$a°**') else SolStep('$a° ÷ 15° = **$h시간**'),
            ],
            trap: '2시간 동안의 30°를 1시간 값으로 착각하지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '흑점 수 변화 그래프',
      kind: '선그래프 · 주기 읽기',
      icon: Icons.show_chart_rounded,
      hint: '흑점 수가 가장 많은 때(극대) 사이의 간격으로 주기를 구해요.',
      talks: [
        DataTalk(
          lead: '그래프는 해마다 관측한 흑점 수예요. 흑점 수는 늘었다 줄었다를 **주기적으로** 반복해요. 꼭대기(극대)를 찾아봐요.',
          materials: [_spotGraph(3, 11, 140)],
          ask: '흑점 수가 극대인 때와 다음 극대 사이는 몇 년일까요?',
          choices: const ['5년', '약 11년', '30년'],
          correct: 1,
          hints: const {0: '5년은 극대에서 극소까지에 가까워요.', 2: '30년은 그래프 전체 구간에 가깝고, 극대와 극대 사이가 아니에요.'},
          explain: '3년 → 14년 → 25년, 극대가 **약 11년마다** 돌아와요. 실제 태양의 흑점 주기는 약 9~14년이며, 평균 약 11년이에요.',
        ),
        DataTalk(
          lead: '흑점이 많은 때는 **태양 활동이 활발**한 시기예요. 이때 태양에서 나오는 입자가 지구에 많이 도달해요.',
          materials: [_spotGraph(3, 11, 140, mark: true)],
          ask: '흑점 수가 많을 때 지구에서 늘어나는 현상은?',
          choices: const ['오로라', '일식', '월식'],
          correct: 0,
          hints: const {1: '일식은 달의 위치 때문에 일어나요.', 2: '월식은 지구 그림자 때문이에요.'},
          explain: '흑점이 많을 때 태양 활동이 활발해 **오로라**가 잦아지고 통신 장애가 생기기도 해요.',
          keyPoint: '흑점 수 많음 = 태양 활동 활발',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('p1', [2, 4]), ParamRange('per', [11, 13]), ParamRange('hs', [120, 140]), ParamRange('k', [0, 1])],
        defaults: const {'p1': 2, 'per': 11, 'hs': 140, 'k': 0},
        valid: (p) => true,
        build: (p) {
          final p1 = p['p1']!, per = p['per']!, hs = p['hs']!, k = p['k']!;
          final ans = k == 0 ? per : 2 * per;
          return PracticeInstance(
            stem: k == 0
                ? '그래프는 관측 시작 후 해마다 관측한 흑점 수이다. 흑점 수가 많아지는 **주기**는 몇 년인가?'
                : '그래프는 관측 시작 후 해마다 관측한 흑점 수이다. **첫째 극대에서 셋째 극대까지** 걸린 기간은 몇 년인가?',
            questionMaterials: [_spotGraph(p1, per, hs)],
            solutionMaterials: [_spotGraph(p1, per, hs, mark: true)],
            correct: ans,
            distractors: k == 0 ? [per ~/ 2, 2 * per, per + 2, p1 + per] : [per, 3 * per, ans + 2, p1 + 2 * per],
            fillStep: 2,
            unit: '년',
            solution: [
              SolStep('극대: **$p1년, ${p1 + per}년, ${p1 + 2 * per}년**'),
              if (k == 0) SolStep('간격: ${p1 + per} − $p1 = **$per년**') else SolStep('${p1 + 2 * per} − $p1 = **$ans년**'),
            ],
            trap: k == 0 ? '극대에서 극소까지(${per ~/ 2}년)를 주기로 착각하지 않기 — 극대와 극대 사이예요.' : '극대 시각(${p1 + 2 * per}년)을 그대로 쓰지 말고 처음 극대를 빼요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '별자리의 위치 변화와 시각',
      kind: '막대그래프 · 공전',
      icon: Icons.bar_chart_rounded,
      hint: '하루 약 1°씩 이동 → 1°는 4분이라는 것을 이용해 같은 위치에 오는 시각 차이를 구해요.',
      talks: [
        DataTalk(
          lead: '지구가 1년(약 365일)에 태양을 한 바퀴 공전해서, 같은 시각에 본 별자리는 하루에 약 **1°**씩 서쪽으로 옮겨 가요.',
          materials: [_shiftBars()],
          ask: '같은 시각에 본 별자리는 하루에 약 몇 °씩 이동할까요?',
          choices: const ['1°', '15°', '30°'],
          correct: 0,
          hints: const {1: '15°는 1시간 동안의 일주 운동이에요.', 2: '30°는 30일 동안의 이동이에요.'},
          explain: '10일에 10° → 하루 약 **1°**. 지구가 1년(약 365일)에 360° 공전하기 때문이에요.',
        ),
        DataTalk(
          lead: '별은 1시간(60분)에 15°를 돌아요. 그러면 **1° 도는 데 걸리는 시간**은 60분을 15로 나눠 구할 수 있어요.',
          materials: [_shiftBars(hi: {0})],
          ask: '별이 1° 도는 데 걸리는 시간은? (1시간 = 60분에 15°)',
          choices: const ['1분', '4분', '15분'],
          correct: 1,
          hints: const {0: '60분 동안 15°예요. 60을 15로 나눠 봐요.', 2: '15분이면 3.75°… 너무 커요.'},
          explain: '60분 ÷ 15 = **4분**. 그래서 같은 별은 하루에 약 4분씩 일찍 같은 자리에 와요.',
          keyPoint: '하루 1° 이동 = 하루 4분 일찍',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 심화형 · 그래프 해석',
        params: const [ParamRange('n', [5, 10, 15, 20, 30, 45])],
        defaults: const {'n': 15},
        valid: (p) => true,
        build: (p) {
          final n = p['n']!, ans = 4 * n;
          return PracticeInstance(
            stem: '그래프는 같은 시각에 관측한 별자리가 서쪽으로 이동한 각도이다. 오늘 밤 22시에 남쪽 하늘 한가운데 있던 별이 **$n일 뒤** 같은 위치에 오는 시각은 22시보다 몇 분 빠른가?',
            questionMaterials: [_shiftBars()],
            solutionMaterials: [_shiftBars(hi: {0})],
            correct: ans,
            distractors: [n, 15 * n, ans + 4, ans - 4],
            fillStep: 4,
            unit: '분',
            solution: [
              SolStep('그래프: 10일에 10° → 하루 약 **1°**, $n일이면 $n°'),
              SolStep('일주 운동 1° = 60분 ÷ 15 = **4분**'),
              SolStep('$n° × 4분 = **$ans분** 빨라져요.'),
            ],
            trap: '이동한 각도($n°)를 그대로 분으로 쓰지 않기 — 1°는 4분이에요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '달의 위상 달력',
      guide: '음력 날짜를 바꿔 가며 달의 모양이 어떻게 변하는지 살펴봐요. 밝게 보이는 부분 막대도 함께 봐요!',
      varLabel: '음력 날짜',
      unit: '일',
      min: 1,
      max: 29,
      step: 1,
      zones: const [
        LabZone('삭', 1, 3, Color(0xFF55607A), '달이 태양 쪽에 있어 보이지 않아요. 일식은 이때 일어나요.'),
        LabZone('초승달', 3, 7, Color(0xFF8C9BC4), '해 진 뒤 서쪽 하늘에 오른쪽이 가늘게 빛나요.'),
        LabZone('상현달', 7, 12, Color(0xFFB8C4E6), '오른쪽 반이 밝은 반달이에요.'),
        LabZone('보름달', 12, 18, Color(0xFFF3E3A1), '둥근 달 전체가 밝아요. 월식은 이때 일어나요.'),
        LabZone('하현달', 18, 25, Color(0xFFB8C4E6), '왼쪽 반이 밝은 반달이에요.'),
        LabZone('그믐달', 25, 30, Color(0xFF8C9BC4), '새벽 동쪽 하늘에 왼쪽이 가늘게 빛나요.'),
      ],
      readouts: [LabReadout('밝게 보이는 부분', '%', _lit, 100)],
      missions: [
        LabMission('보름달 찾기', (x, s) => x.round() == 15),
        LabMission('여섯 가지 모양 모두 보기', (x, s) => s.length >= 6),
      ],
    ),
    const SortSpec(
      title: '행성 분류 놀이',
      guide: '행성 카드를 골라 지구형 행성과 목성형 행성으로 나눠 봐요!',
      bins: ['지구형 행성', '목성형 행성'],
      items: [
        SortItem('수성', 0, '작고 단단한 표면, 위성이 없어요.'),
        SortItem('금성', 0, '두꺼운 대기를 가진 암석 행성이에요.'),
        SortItem('지구', 0, '단단한 표면과 위성 1개(달)가 있어요.'),
        SortItem('화성', 0, '붉은 암석 표면, 작은 위성 2개가 있어요.'),
        SortItem('목성', 1, '가장 큰 기체 행성, 위성이 아주 많아요.'),
        SortItem('토성', 1, '뚜렷한 고리가 있는 기체 행성이에요.'),
        SortItem('천왕성', 1, '청록색의 크고 차가운 행성이에요.'),
        SortItem('해왕성', 1, '태양에서 가장 먼 크고 푸른 행성이에요.'),
      ],
    ),
  ],
  deepTitle: '지구과학 맛보기 · 행성의 운동',
  deep: const [
    DeepScreen(
      image: _sol,
      headline: '고등 **지구과학**에서는 행성이 태양 둘레를 도는 규칙(케플러 법칙)을 배워요.',
      cards: [
        ('타원 궤도', '행성은 태양 둘레를 살짝 찌그러진 원(타원)으로 돌아요.'),
        ('가까울수록 빠르게', '태양에 가까운 행성일수록 공전 주기가 짧아요 — 수성 약 88일, 해왕성 약 165년.'),
      ],
      ask: '공전 주기가 가장 짧은 행성은?',
      choices: ['수성', '지구', '해왕성'],
      correct: 0,
      answerNote: '맞아요! 태양에 가장 가까운 **수성**이 가장 빨리 한 바퀴를 돌아요.',
    ),
  ],
  mathStyle: g1u07MathStyle,
);
