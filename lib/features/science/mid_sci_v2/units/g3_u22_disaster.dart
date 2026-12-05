// 과학 3 · (22) 재해·재난과 안전 (9과22-01~02) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g3u22_math/g3u22_math.dart';

const _qua = StudyImage('assets/images/mid_science/v2/msci_g3u22_quake.webp', '면진 받침 건물, 지진계 기록, 책상 아래 대피, 해안 마을의 고지대 대피로');
const _sto = StudyImage('assets/images/mid_science/v2/msci_g3u22_storm.webp', '바다 위 태풍 구름과 모래주머니 옆에서 비상 가방을 챙기는 가족');
const _hi = Color(0xFF7A55C7);

// Step 1: 지진파 도착 시간 (P파 초속 6 km, S파 초속 3 km)
List<List<String>> _quakeRows(int d, int q, {bool answer = false}) => [
      ['관측소', 'A', 'B', 'C', 'X'],
      ['진앙 거리 (km)', '30', '60', '90', q == 0 && !answer ? '?' : '$d'],
      ['P파 도착 (초)', '5', '10', '15', answer ? '${d ~/ 6}' : '–'],
      ['S파 도착 (초)', '10', '20', '30', q == 1 ? (answer ? '${d ~/ 3}' : '?') : (answer ? '${d ~/ 3}' : '–')],
      ['PS시 (초)', '5', '10', '15', q == 0 ? '${d ~/ 6}' : (answer ? '${d ~/ 6}' : '–')],
    ];

// Step 2: 집중 호우 때 하천 수위 (관측 4시간)
GraphSpec _river(int r, {int? until, int? mark}) => GraphSpec(
      tMax: 12,
      vMax: 20,
      tStep: 1,
      vStep: 2,
      xTitle: '관측 시작 후 시간 (시간)',
      yTitle: '하천 수위 (m)',
      shapes: [
        GLine([(0, 2), (4, (2 + 4 * r).toDouble())], const Color(0xFF7A55C7)),
        GDots([for (var t = 0; t <= 4; t++) (t.toDouble(), (2 + r * t).toDouble())], const Color(0xFF5A3A9E)),
        if (until != null) GLine([(4, (2 + 4 * r).toDouble()), (until.toDouble(), (2 + r * until).toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: mark == null ? const [] : [GLabel(until!.toDouble(), mark.toDouble(), '$until시간 · $mark m', color: const Color(0xFFD9262B), anchor: Alignment.bottomLeft)],
      caption: '집중 호우 때 하천 수위 관측 (처음 4시간)',
    );

// Step 3: 수심에 따른 쓰나미 속력 (어림값)
const _dep = ['4000 m', '1000 m', '100 m', '10 m'];
const _spd = [200, 100, 30, 10];
BarSpec _tsunami({Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem(_dep[i], _spd[i].toDouble())],
      yMax: 240,
      yStep: 40,
      yTitle: '쓰나미 속력 (초속 m)',
      hi: hi,
      caption: '바다의 수심에 따른 쓰나미 속력 (어림값)',
    );

final g3u22 = UnitSpec(
  area: SciArea.integrated,
  badge: '중과 (22)',
  book: '과학 3',
  title: '재해·재난과 안전',
  standards: const ['9과22-01', '9과22-02'],
  study: const [
    StudyScreen(image: _qua, tag: StudyTag.example, headline: '교실이 갑자기 흔들린다면?', steps: [
      '지진이 나면 먼저 **책상 아래**로 들어가 머리를 보호해요.',
      '흔들림이 멈추면 계단으로 넓은 곳에 대피해요 (승강기 X).',
      '이런 행동 요령은 재해의 **과학적 원리**에서 나왔어요.',
    ]),
    StudyScreen(image: _qua, tag: StudyTag.term, headline: '**재해**와 **재난**', steps: [
      '**자연 재해**: 지진 · 화산 · 태풍 · 홍수 · 가뭄 · 폭염 등 자연 현상이 원인',
      '**사회 재난**: 화재 · 붕괴 · 감염병 확산 · 교통사고 등 사람의 활동이 원인',
      '재해 · 재난은 원인과 피해를 알고 대비하면 피해를 줄일 수 있어요.',
    ], terms: ['자연 재해', '사회 재난']),
    StudyScreen(image: _qua, tag: StudyTag.principle, headline: '**지진**과 **쓰나미**', steps: [
      '지진파: **P파**(빠름, 초속 약 6 km)가 먼저, **S파**(느림, 초속 약 3 km)가 나중에 도착 — S파가 더 크게 흔들어요.',
      '두 파의 도착 시간 차(**PS시**)가 길수록 진앙이 멀어요.',
      '해저 지진 → **쓰나미**: 얕은 해안에서 느려지며 높아져요 → 높은 곳으로 대피!',
    ], terms: ['P파', 'S파', 'PS시', '쓰나미']),
    StudyScreen(image: _sto, tag: StudyTag.principle, headline: '**태풍**과 **집중 호우**', steps: [
      '태풍: 수온이 높은 열대 바다에서 수증기가 응결하며 내놓는 열로 발달해요.',
      '집중 호우: 짧은 시간에 많은 비 → 하천 범람 · 산사태',
      '대비: 비상 가방 준비, 재난 문자 · 기상 특보 확인, 저지대 · 하천변 피하기',
    ], terms: ['태풍', '집중 호우', '기상 특보']),
  ],
  dialogue: const [
    DialogueTurn(image: _qua, ask: '지진으로 교실이 흔들릴 때 가장 먼저 할 일은?', choices: ['승강기로 대피', '책상 아래로 대피', '창문 열기'], correct: 1,
        hints: {0: '승강기는 멈출 수 있어 위험해요.', 2: '유리가 깨질 수 있어요.'}, right: '맞아요! 흔들릴 때는 **책상 아래**에서 머리를 보호해요.'),
    DialogueTurn(image: _qua, ask: '관측소에 먼저 도착하는 지진파는?', choices: ['P파', 'S파'], correct: 0,
        hints: {1: 'S파는 느리지만 더 크게 흔들어요.'}, right: '정답! 더 빠른 **P파**가 먼저 도착해요.'),
    DialogueTurn(image: _qua, ask: '쓰나미 경보가 울리면 어디로 대피할까요?', choices: ['해안가', '높은 곳', '지하 주차장'], correct: 1,
        hints: {0: '바닷물이 밀려와요.', 2: '물이 차오를 수 있어요.'}, right: '맞아요! 최대한 **높은 곳**으로 대피해요.'),
    DialogueTurn(image: _sto, ask: '태풍이 발생하는 곳은?', choices: ['극지방 바다', '수온이 높은 열대 바다', '사막'], correct: 1,
        hints: {0: '차가운 바다에서는 수증기가 적어요.', 2: '수증기가 공급되어야 해요.'}, right: '정답! 수증기가 많은 **열대 바다**에서 발생해요.'),
    DialogueTurn(image: _sto, ask: '다음 중 사회 재난은?', choices: ['태풍', '대형 화재', '지진'], correct: 1,
        hints: {0: '태풍은 자연 현상이에요.', 2: '지진은 자연 재해예요.'}, right: '맞아요! **대형 화재**는 사람의 활동이 원인인 사회 재난이에요.'),
  ],
  steps: [
    StepSpec(
      title: '지진파 도착 시간과 진앙 거리',
      kind: '표 자료 · 지진',
      icon: Icons.table_chart_rounded,
      hint: 'PS시 1초마다 진앙 거리 6 km — 진앙 거리 = 6 × PS시',
      talks: [
        DataTalk(
          lead: 'P파는 1초에 6 km, S파는 1초에 3 km를 가요. 그래서 30 km 떨어진 A에 P파는 5초, S파는 10초 뒤에 도착하고, 그 차이가 **PS시**예요.',
          materials: [TableSpec(_quakeRows(120, 1))],
          ask: '관측소 B의 PS시는 몇 초일까요?',
          choices: const ['5초', '10초', '20초'],
          correct: 1,
          hints: const {0: '5초는 A의 PS시예요.', 2: '20초는 B에 S파가 도착한 시각이에요.'},
          explain: '20 − 10 = **10초**',
        ),
        DataTalk(
          lead: '표를 보면 진앙 거리가 2배, 3배가 되면 PS시도 2배, 3배 — **비례**해요. PS시 1초마다 거리가 6 km씩 멀어져요.',
          materials: [TableSpec(_quakeRows(120, 1), hiRows: {4: _hi})],
          ask: 'PS시가 30초인 관측소의 진앙 거리는?',
          choices: const ['90 km', '180 km', '270 km'],
          correct: 1,
          hints: const {0: '90 km는 PS시 15초예요.', 2: '6을 곱해요.'},
          explain: '6 × 30 = **180 km**',
          keyPoint: '진앙 거리 = 6 × PS시 (PS시 길수록 멀다)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('d', [120, 150, 180, 240, 300]), ParamRange('q', [0, 1])],
        defaults: const {'d': 180, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final d = p['d']!, q = p['q']!, ps = d ~/ 6, s = d ~/ 3;
          return PracticeInstance(
            stem: q == 0
                ? '표는 어느 지진의 지진파를 관측소에서 기록한 결과이다. 관측소 X에서 PS시가 **$ps초**일 때 X의 진앙 거리는 몇 km인가?'
                : '표는 어느 지진의 지진파를 관측소에서 기록한 결과이다. 진앙 거리가 **$d km**인 관측소 X에 S파는 지진 발생 몇 초 뒤에 도착하는가?',
            questionMaterials: [TableSpec(_quakeRows(d, q))],
            solutionMaterials: [TableSpec(_quakeRows(d, q, answer: true), hiRows: {q == 0 ? 1 : 3: _hi}, caption: '해설: P파 초속 6 km, S파 초속 3 km')],
            correct: q == 0 ? d : s,
            distractors: q == 0 ? [ps * 3, ps * 9, ps * 12] : [ps, d ~/ 2, s * 2],
            fillStep: q == 0 ? 30 : 10,
            unit: q == 0 ? 'km' : '초',
            solution: q == 0
                ? [const SolStep('PS시 1초 ↔ 진앙 거리 6 km'), SolStep('6 × $ps = **$d km**')]
                : [const SolStep('S파는 1초에 3 km'), SolStep('$d ÷ 3 = **$s초**')],
            trap: q == 0 ? 'S파 속력(초속 3 km)을 곱하면 안 돼요 — PS시에는 6을 곱해요.' : 'P파 도착 시각(${d ~/ 6}초)과 헷갈리지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '집중 호우와 하천 수위',
      kind: '선그래프 · 기상 재해',
      icon: Icons.show_chart_rounded,
      hint: '1시간마다 오르는 수위가 일정하면 그래프를 그대로 연장해 예측해요.',
      talks: [
        DataTalk(
          lead: '비가 계속 오면 하천으로 물이 모여 수위가 올라가요. 그래프가 직선이면 1시간마다 **같은 높이씩** 오르는 거예요.',
          materials: [_river(2)],
          ask: '수위는 1시간마다 몇 m씩 올라갈까요?',
          choices: const ['1 m', '2 m', '4 m'],
          correct: 1,
          hints: const {0: '1시간 뒤 수위가 4 m예요.', 2: '4 m는 2시간 동안 오른 높이예요.'},
          explain: '2 m → 4 m → 6 m: 1시간마다 **2 m**',
        ),
        DataTalk(
          lead: '같은 빠르기로 계속 오른다고 보고 직선을 **연장**하면 언제 위험 수위에 닿을지 미리 알 수 있어요. 그 전에 대피해야 해요.',
          materials: [_river(2, until: 5, mark: 12)],
          ask: '수위가 12 m에 이르는 때는 관측 시작 몇 시간 후일까요?',
          choices: const ['4시간', '5시간', '6시간'],
          correct: 1,
          hints: const {0: '4시간 뒤에는 10 m예요.', 2: '6시간 뒤에는 14 m예요.'},
          explain: '(12 − 2) ÷ 2 = **5시간**',
          keyPoint: '추세를 연장해 위험 시각을 예측 → 미리 대피',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프 예측',
        params: const [ParamRange('r', [1, 2]), ParamRange('w', [10, 12, 14]), ParamRange('t', [6, 8]), ParamRange('q', [0, 1])],
        defaults: const {'r': 1, 'w': 12, 't': 6, 'q': 0},
        valid: (p) => p['q'] == 0 ? p['t'] == 6 : p['w'] == 10,
        build: (p) {
          final r = p['r']!, w = p['w']!, t = p['t']!, q = p['q']!;
          final tw = (w - 2) ~/ r, lv = 2 + r * t;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 집중 호우 때 하천 수위를 4시간 동안 관측한 결과이다. 같은 빠르기로 계속 오른다면, 수위가 대피 기준인 **$w m**에 이르는 때는 관측 시작 몇 시간 후인가?'
                : '그래프는 집중 호우 때 하천 수위를 4시간 동안 관측한 결과이다. 같은 빠르기로 계속 오른다면, 관측 시작 **$t시간** 후의 수위는 몇 m인가?',
            questionMaterials: [_river(r)],
            solutionMaterials: [q == 0 ? _river(r, until: tw, mark: w) : _river(r, until: t, mark: lv)],
            correct: q == 0 ? tw : lv,
            distractors: q == 0 ? [w ~/ r, w - 2, tw + 2] : [r * t, 2 + 4 * r, lv + 2],
            fillStep: q == 0 ? 1 : 2,
            unit: q == 0 ? '시간' : 'm',
            solution: q == 0
                ? [SolStep('처음 2 m, 1시간마다 $r m 상승'), SolStep('($w − 2) ÷ $r = **$tw시간**')]
                : [SolStep('처음 2 m, 1시간마다 $r m 상승'), SolStep('2 + $r × $t = **$lv m**')],
            trap: '처음 수위 2 m를 빠뜨리지 않기 — 그래프는 0이 아니라 2 m에서 시작해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '쓰나미의 속력',
      kind: '막대그래프 · 해저 지진',
      icon: Icons.bar_chart_rounded,
      hint: '초속 200 m = 1분에 12 km, 초속 100 m = 1분에 6 km',
      talks: [
        DataTalk(
          lead: '쓰나미는 바다가 **깊을수록 빨라요**. 깊은 바다에서는 비행기만큼 빠르다가, 얕은 해안에 오면 느려지면서 물이 쌓여 매우 높아져요.',
          materials: [_tsunami()],
          ask: '수심 1000 m에서 쓰나미의 속력은?',
          choices: const ['초속 30 m', '초속 100 m', '초속 200 m'],
          correct: 1,
          hints: const {0: '초속 30 m는 수심 100 m예요.', 2: '초속 200 m는 수심 4000 m예요.'},
          explain: '막대를 읽으면 **초속 100 m**',
        ),
        DataTalk(
          lead: '초속 200 m는 1분(60초)에 200 × 60 = 12000 m, 즉 **12 km**를 가는 빠르기예요. 거리를 이 값으로 나누면 도착까지 걸리는 시간을 알 수 있어요.',
          materials: [_tsunami(hi: {0})],
          ask: '수심 4000 m 바다를 건너 120 km를 오는 데 걸리는 시간은?',
          choices: const ['6분', '10분', '20분'],
          correct: 1,
          hints: const {0: '6 km는 수심 1000 m에서 1분 거리예요.', 2: '20분이면 240 km를 가요.'},
          explain: '120 ÷ 12 = **10분**',
          keyPoint: '깊은 바다에서 빠르고, 해안에서 느려지며 높아짐',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 응용형 · 그래프 해석',
        params: const [ParamRange('k', [0, 1]), ParamRange('m', [1, 2, 3, 6])],
        defaults: const {'k': 0, 'm': 3},
        valid: (p) => true,
        build: (p) {
          final k = p['k']!, m = p['m']!;
          final perMin = _spd[k] * 60 ~/ 1000; // 12 or 6 km
          final mins = k == 0 ? m * 30 : m * 10;
          final dist = perMin * mins;
          return PracticeInstance(
            stem: '그래프는 수심에 따른 쓰나미 속력이다. 해저 지진으로 생긴 쓰나미가 수심 **${_dep[k]}**인 바다를 **$dist km** 이동하는 데 걸리는 시간은 몇 분인가?',
            questionMaterials: [_tsunami()],
            solutionMaterials: [_tsunami(hi: {k})],
            correct: mins,
            distractors: [mins * 2, mins ~/ 2, mins + 30],
            fillStep: 10,
            unit: '분',
            solution: [SolStep('초속 ${_spd[k]} m = 1분에 ${_spd[k]} × 60 m = $perMin km'), SolStep('$dist ÷ $perMin = **$mins분**')],
            trap: '초속 m를 분당 km로 바꾸지 않고 바로 나누면 안 돼요 (60을 곱하고 1000으로 나눠요).',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '지진 조기 경보',
      guide: '진앙에서의 거리를 바꿔 보며 P파 · S파가 도착하는 시각과 대피할 수 있는 시간(PS시)을 비교해 봐요.',
      varLabel: '진앙 거리',
      unit: 'km',
      min: 0,
      max: 300,
      step: 10,
      zones: const [
        LabZone('진앙 근처', 0, 60, Color(0xFFE5715A), 'PS시가 10초도 안 돼요 — 즉시 몸을 보호해요.'),
        LabZone('가까운 지역', 60, 150, Color(0xFFF3D98A), 'P파를 감지한 경보 뒤 수십 초 안에 큰 흔들림(S파)이 와요.'),
        LabZone('먼 지역', 150, 300.01, Color(0xFFA8C8F0), 'PS시가 길어 조기 경보로 대피할 시간이 생겨요.'),
      ],
      readouts: [
        LabReadout('P파 도착', '초', (x) => x / 6, 50),
        LabReadout('S파 도착', '초', (x) => x / 3, 100),
        LabReadout('PS시', '초', (x) => x / 6, 50),
      ],
      missions: [
        LabMission('PS시가 20초인 거리 찾기', (x, s) => x.round() == 120),
        LabMission('세 구간 모두 확인하기', (x, s) => s.length >= 3),
      ],
    ),
    const SortSpec(
      title: '재해 · 재난 분류 놀이',
      guide: '카드를 골라 자연 재해와 사회 재난으로 나눠 봐요!',
      bins: ['자연 재해', '사회 재난'],
      items: [
        SortItem('지진', 0, '판의 움직임으로 땅이 흔들려요.'),
        SortItem('태풍', 0, '열대 바다에서 발달한 저기압이에요.'),
        SortItem('홍수', 0, '집중 호우로 하천이 넘쳐요.'),
        SortItem('화산 분출', 0, '마그마가 지표로 분출해요.'),
        SortItem('대형 화재', 1, '사람의 부주의 · 시설 문제로 일어나요.'),
        SortItem('건물 붕괴', 1, '부실 시공 · 관리 부족이 원인이에요.'),
        SortItem('감염병 확산', 1, '사람 사이의 접촉으로 퍼지는 사회 재난이에요.'),
        SortItem('교통사고', 1, '사람의 활동에서 생기는 사고예요.'),
      ],
    ),
  ],
  deepTitle: '통합과학 맛보기 · 내진과 면진',
  deep: const [
    DeepScreen(
      image: _qua,
      headline: '고등 **통합과학**에서는 과학 원리로 재해 피해를 줄이는 기술을 배워요.',
      cards: [
        ('내진 설계', '기둥 · 벽을 튼튼하게 만들어 흔들림을 견뎌요.'),
        ('면진 설계', '건물과 땅 사이에 고무 받침을 넣어 땅의 흔들림이 건물에 덜 전달되게 해요.'),
      ],
      ask: '건물 아래 고무 받침(면진 장치)의 역할은?',
      choices: ['건물을 무겁게 하기', '흔들림 전달 줄이기'],
      correct: 1,
      answerNote: '맞아요! 고무 받침이 흔들림을 흡수해 건물에 **덜 전달**되게 해요.',
    ),
  ],
  mathStyle: g3u22MathStyle,
);
