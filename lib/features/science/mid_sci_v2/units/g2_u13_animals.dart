// 과학 2 · (13) 동물과 에너지 (9과13-01~05) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g2u13_math/g2u13_math.dart';

const _bod = StudyImage('assets/images/mid_science/v2/msci_g2u13_body.webp', '사람 몸속 소화 · 순환 · 호흡 · 배설 기관');
const _fod = StudyImage('assets/images/mid_science/v2/msci_g2u13_food.webp', '밥 · 고기 · 채소 등 음식과 영양소');
const _hi = Color(0xFF229B64);

// Step 1: 심장 박동과 1분 동안 내보내는 혈액량
List<List<String>> _heartRows(int beats, int vol, {bool answer = false}) => [
      ['상태', '1분 동안 박동 수 (회)', '1회 내보내는 혈액 (mL)', '1분 동안 혈액 (mL)'],
      ['휴식', '70', '70', '4900'],
      ['운동 직후', '$beats', '$vol', answer ? '${beats * vol}' : '?'],
    ];

// Step 2: 녹말 분해 (침 속 아밀레이스, 35 °C와 20 °C)
List<P> _starch(int r) => [(0, 100), (20, (100 - r * 10).toDouble())];
GraphSpec _starchGraph(int r, {double? atT, bool half = false}) {
  final pts35 = [(0.0, 100.0), (100 / r, 0.0), if (100 / r < 20) (20.0, 0.0)];
  return GraphSpec(
    tMax: 20,
    vMax: 100,
    tStep: 2,
    vStep: 10,
    xTitle: '시간 (분)',
    yTitle: '남아 있는 녹말 (%)',
    shapes: [
      GLine(pts35, const Color(0xFFD9822B)),
      GLine(_starch(r), const Color(0xFF2F6FDE)),
      GDots([for (var t = 0; t <= 20; t += 4) if (100 - r * t >= 0) (t.toDouble(), (100 - r * t).toDouble())], const Color(0xFFA85E14)),
      GDots([for (var t = 0; t <= 20; t += 4) if (200 - r * t >= 0) (t.toDouble(), (100 - r * t / 2).toDouble())], const Color(0xFF1D4FA8)),
      if (atT != null) GLine([(atT, 0), (atT, 100)], const Color(0xFFD9262B), w: 2, dashed: true),
      if (half) GLine([(0, 50), (20, 50)], const Color(0xFFD9262B), w: 2, dashed: true),
    ],
    labels: atT != null || half ? [GLabel(atT ?? 14, half ? 50 : 90, half ? '절반 (50 %)' : '${atT!.round()}분', color: const Color(0xFFD9262B), anchor: Alignment.bottomRight)] : const [],
    caption: '주황색 선: 35 °C · 파란색 선: 20 °C (같은 양의 녹말 용액과 침)',
  );
}

// Step 3: 들숨과 날숨의 기체 비율
BarSpec _airBars({Set<int> hi = const {}}) => BarSpec(
      const [BarItem('들숨 산소', 21), BarItem('날숨 산소', 16), BarItem('날숨 CO₂', 4)],
      yMax: 24,
      yStep: 4,
      yTitle: '공기 중 비율 (%)',
      hi: hi,
      caption: '들숨과 날숨에 들어 있는 기체의 비율 (어림값)',
    );

final g2u13 = UnitSpec(
  area: SciArea.life,
  badge: '중과 (13)',
  book: '과학 2',
  title: '동물과 에너지',
  standards: const ['9과13-01', '9과13-02', '9과13-03', '9과13-04', '9과13-05'],
  study: const [
    StudyScreen(image: _fod, tag: StudyTag.example, headline: '달리기를 하면 숨이 차고 심장이 두근!', steps: [
      '운동을 하면 숨이 빨라지고 심장이 빨리 뛰어요.',
      '배가 고프면 힘이 나지 않아요.',
      '우리 몸은 에너지를 어떻게 얻을까요?',
    ]),
    StudyScreen(image: _fod, tag: StudyTag.term, headline: '영양소와 **소화**', steps: [
      '3대 영양소: **탄수화물 · 단백질 · 지방** — 에너지원, 몸의 구성',
      '**소화**: 큰 영양소를 작게 분해해 흡수할 수 있게 하는 과정',
      '녹말 → 포도당, 단백질 → 아미노산, 지방 → 지방산 + 모노글리세리드',
      '소장의 **융털**에서 흡수돼요.',
    ], terms: ['영양소', '소화', '소화 효소', '융털']),
    StudyScreen(image: _bod, tag: StudyTag.principle, headline: '**순환**: 혈액이 온몸을 돌아요', steps: [
      '심장이 수축해 혈액을 내보내고 동맥 → 모세 혈관 → 정맥으로 돌아와요.',
      '**온몸 순환**: 산소 · 영양소 전달 · **폐순환**: 폐에서 산소를 받아요.',
      '적혈구는 산소를, 백혈구는 세균을 막고, 혈소판은 피를 굳혀요.',
    ], terms: ['심장', '온몸 순환', '폐순환', '적혈구']),
    StudyScreen(image: _bod, tag: StudyTag.principle, headline: '**호흡**과 **배설**', steps: [
      '**호흡**: 폐의 폐포에서 산소를 받고 이산화 탄소를 내보내요.',
      '갈비뼈와 가로막의 움직임으로 숨을 들이쉬고 내쉬어요.',
      '**배설**: 콩팥이 혈액 속 요소 같은 노폐물을 걸러 오줌으로 내보내요.',
    ], terms: ['폐포', '가로막', '배설', '콩팥']),
    StudyScreen(image: _bod, tag: StudyTag.term, headline: '네 기관계가 함께 일해요', steps: [
      '**세포 호흡**: 세포에서 영양소를 산소로 분해해 에너지를 얻어요.',
      '소화계는 영양소를, 호흡계는 산소를, 순환계는 둘을 세포로 운반해요.',
      '세포 호흡으로 생긴 노폐물은 호흡계와 배설계로 내보내요.',
    ], terms: ['세포 호흡', '기관계']),
  ],
  dialogue: const [
    DialogueTurn(image: _fod, ask: '밥 속 녹말은 소화되면 무엇이 될까요?', choices: ['포도당', '아미노산', '지방산'], correct: 0,
        hints: {1: '아미노산은 단백질이 분해된 것이에요.', 2: '지방산은 지방이 분해된 것이에요.'}, right: '맞아요! 녹말은 **포도당**으로 분해돼요.'),
    DialogueTurn(image: _bod, ask: '폐에서 산소를 받은 혈액이 가장 먼저 가는 곳은?', choices: ['심장', '콩팥', '소장'], correct: 0,
        hints: {1: '폐순환은 폐와 심장 사이를 돌아요.', 2: '폐정맥은 심장으로 이어져요.'}, right: '정답! 폐정맥을 따라 **심장**(좌심방)으로 돌아와요.'),
    DialogueTurn(image: _bod, ask: '숨을 들이쉴 때 가로막은?', choices: ['내려가요', '올라가요', '움직이지 않아요'], correct: 0,
        hints: {1: '가로막이 올라가면 가슴 속이 좁아져요.', 2: '가로막의 움직임으로 숨을 쉬어요.'}, right: '맞아요! 가로막이 **내려가고** 갈비뼈가 올라가 폐가 넓어져요.'),
    DialogueTurn(image: _bod, ask: '혈액 속 요소를 걸러 내는 기관은?', choices: ['콩팥', '폐', '위'], correct: 0,
        hints: {1: '폐는 이산화 탄소를 내보내요.', 2: '위는 소화 기관이에요.'}, right: '정답! **콩팥**이 걸러 오줌으로 내보내요.'),
    DialogueTurn(image: _fod, ask: '운동할 때 심장 박동이 빨라지는 까닭은?', choices: ['세포에 산소와 영양소를 더 보내려고', '소화를 빨리 하려고', '오줌을 많이 만들려고'], correct: 0,
        hints: {1: '운동 중에는 오히려 소화가 줄어요.', 2: '오줌과는 관계가 적어요.'}, right: '맞아요! 세포 호흡이 활발해져 **산소와 영양소**가 더 필요해요.'),
  ],
  steps: [
    StepSpec(
      title: '심장 박동과 혈액량',
      kind: '표 자료 · 순환',
      icon: Icons.table_chart_rounded,
      hint: '1분 동안 혈액량 = 박동 수 × 1회 내보내는 혈액',
      talks: [
        DataTalk(
          lead: '심장은 한 번 뛸 때마다 일정한 양의 혈액을 내보내요. 1분 동안 내보내는 혈액은 **박동 수 × 1회 혈액량**이에요.',
          materials: [TableSpec(_heartRows(120, 100))],
          ask: '휴식할 때 1분 동안 심장이 내보내는 혈액이 4900 mL인 까닭은?',
          choices: const ['70 × 70', '70 + 70', '70 ÷ 70'],
          correct: 0,
          hints: const {1: '더하면 140이 돼요.', 2: '나누면 1이에요.'},
          explain: '1분에 70번 × 한 번에 70 mL = **4900 mL**',
          keyPoint: '1분 혈액량 = 박동 수 × 1회 혈액량',
        ),
        DataTalk(
          lead: '운동하면 근육에 산소가 더 필요해 심장이 **더 자주 · 더 많이** 혈액을 내보내요. 표의 운동 직후 값을 곱해 봐요.',
          materials: [TableSpec(_heartRows(120, 100), hiRows: {2: _hi})],
          ask: '운동 직후 1분 동안 내보내는 혈액은?',
          choices: const ['220 mL', '4900 mL', '12000 mL'],
          correct: 2,
          hints: const {0: '더하지 말고 곱해요.', 1: '4900 mL는 휴식할 때예요.'},
          explain: '120 × 100 = **12000 mL** — 휴식 때보다 2배 넘게 늘어요.',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('b', [100, 120, 150]), ParamRange('v', [80, 100]), ParamRange('q', [0, 1])],
        defaults: const {'b': 120, 'v': 80, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final b = p['b']!, v = p['v']!, q = p['q']!, tot = b * v;
          final ans = q == 0 ? tot : tot - 4900;
          return PracticeInstance(
            stem: q == 0
                ? '표는 휴식할 때와 운동 직후의 심장 박동을 나타낸 것이다. 운동 직후 1분 동안 심장이 내보내는 혈액은 몇 mL인가?'
                : '표는 휴식할 때와 운동 직후의 심장 박동을 나타낸 것이다. 운동 직후 1분 동안 내보내는 혈액은 휴식할 때보다 몇 mL 많은가?',
            questionMaterials: [TableSpec(_heartRows(b, v))],
            solutionMaterials: [TableSpec(_heartRows(b, v, answer: true), hiRows: {2: _hi}, caption: '해설: 박동 수 × 1회 혈액량')],
            correct: ans,
            distractors: q == 0 ? [tot - 4900, tot + 4900, b * 70] : [tot, b * v - 70 * v, tot - 4000],
            fillStep: 1000,
            unit: 'mL',
            solution: [
              SolStep('운동 직후: $b × $v = **$tot mL**'),
              if (q == 1) SolStep('$tot − 4900 = **$ans mL**'),
            ],
            trap: q == 0 ? '박동 수와 혈액량을 더하지 말고 곱해요.' : '운동 직후 값($tot mL)에서 휴식 값을 빼야 해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '온도에 따른 녹말 분해',
      kind: '선그래프 · 소화 효소',
      icon: Icons.show_chart_rounded,
      hint: '두 선의 색을 구분하고, 기울기가 클수록 녹말이 빨리 분해돼요.',
      talks: [
        DataTalk(
          lead: '침 속 아밀레이스는 녹말을 분해하는 **소화 효소**예요. 그래프에서 녹말이 더 빨리 줄어드는 선을 찾아봐요.',
          materials: [_starchGraph(10)],
          ask: '녹말이 더 빨리 분해되는 온도는?',
          choices: const ['20 °C', '35 °C'],
          correct: 1,
          hints: const {0: '파란색 선(20 °C)은 천천히 내려가요.'},
          explain: '아밀레이스는 체온(약 **35 °C**) 근처에서 가장 활발해요.',
        ),
        DataTalk(
          lead: '효소는 **체온 근처**에서 가장 활발해요. 녹말이 절반 남은 때는 선이 50 %를 지나는 곳에서 읽어요.',
          materials: [_starchGraph(10, half: true)],
          ask: '35 °C에서 녹말이 절반(50 %) 남는 때는?',
          choices: const ['5분', '10분', '20분'],
          correct: 0,
          hints: const {1: '10분이면 35 °C에서는 모두 분해돼요.', 2: '20분은 20 °C에서 모두 분해되는 때예요.'},
          explain: '주황색 선이 50 %를 지나는 곳 = **5분**',
          keyPoint: '소화 효소는 체온 근처에서 가장 잘 작용해요',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('r', [5, 10]), ParamRange('q', [0, 1, 2, 3]), ParamRange('t', [4, 8, 12])],
        defaults: const {'r': 5, 'q': 2, 't': 8},
        valid: (p) => switch (p['q']!) { 0 || 1 => p['t'] == 4, 3 => 100 - p['r']! * p['t']! > 0, _ => true },
        build: (p) {
          final r = p['r']!, q = p['q']!, t = p['t']!;
          final half = r * t ~/ 2;
          final num ans = switch (q) { 0 => 50 ~/ r, 1 => 100 ~/ r, 2 => 100 - half, _ => 100 - r * t };
          final cands = <int>[
            if (q == 0) ...[100 ~/ r, 100 ~/ r * 2, 50 ~/ r * 2],
            if (q == 1) ...[50 ~/ r, 200 ~/ r, 100 ~/ r + 4],
            if (q == 2) ...[half, 100 - r * t, 100 - half - 10, 100 - half + 10, 100 - half - 20, 100 - half - 30],
            if (q == 3) ...[r * t, 100 - half, 100 - r * t - 10, 100 - r * t + 10, 100 - r * t - 20, 100 - r * t + 20],
          ].where((x) => x > 0 && x <= 100).toList();
          return PracticeInstance(
            stem: switch (q) {
              0 => '그래프는 온도에 따른 녹말의 분해이다. **35 °C**에서 녹말이 절반 남는 때는 몇 분인가?',
              1 => '그래프는 온도에 따른 녹말의 분해이다. **35 °C**에서 녹말이 모두 분해되는 때는 몇 분인가?',
              2 => '그래프는 온도에 따른 녹말의 분해이다. **20 °C**에서 **$t분** 뒤 남아 있는 녹말은 몇 %인가?',
              _ => '그래프는 온도에 따른 녹말의 분해이다. **35 °C**에서 **$t분** 뒤 남아 있는 녹말은 몇 %인가?',
            },
            questionMaterials: [_starchGraph(r)],
            solutionMaterials: [q == 0 ? _starchGraph(r, half: true) : _starchGraph(r, atT: q == 1 ? 100 / r : t.toDouble())],
            correct: ans,
            distractors: cands,
            fillStep: q < 2 ? 1 : 10,
            unit: q < 2 ? '분' : '%',
            solution: switch (q) {
              0 => [SolStep('35 °C 선은 1분에 $r %씩 줄어요.'), SolStep('50 %가 되려면 50 ÷ $r = **$ans분**')],
              1 => [SolStep('35 °C 선은 1분에 $r %씩 줄어요.'), SolStep('0 %가 되려면 100 ÷ $r = **$ans분**')],
              2 => [SolStep('20 °C 선은 4분에 ${r * 2} %씩 줄어요.'), SolStep('$t분 동안 $half % 분해 → 100 − $half = **$ans %**')],
              _ => [SolStep('35 °C 선은 1분에 $r %씩 줄어요.'), SolStep('$t분 동안 ${r * t} % 분해 → 100 − ${r * t} = **$ans %**')],
            },
            trap: q >= 2 ? '분해된 양이 아니라 **남아 있는** 양을 물었어요. 선 색(온도)도 확인해요.' : '주황색(35 °C)과 파란색(20 °C) 선을 바꿔 읽지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '들숨과 날숨의 기체',
      kind: '막대그래프 · 호흡',
      icon: Icons.bar_chart_rounded,
      hint: '몸에 흡수된 산소 = 들숨 산소 − 날숨 산소 (공기의 5 %)',
      talks: [
        DataTalk(
          lead: '들숨은 바깥 공기, 날숨은 몸속을 다녀온 공기예요. 몸은 **산소를 흡수**하고 이산화 탄소를 내보내요.',
          materials: [_airBars()],
          ask: '들숨보다 날숨에 더 많은 기체는?',
          choices: const ['산소', '이산화 탄소'],
          correct: 1,
          hints: const {0: '산소는 21 %에서 16 %로 줄었어요.'},
          explain: '세포 호흡으로 생긴 **이산화 탄소**가 날숨으로 나가요.',
        ),
        DataTalk(
          lead: '몸에 흡수된 산소는 **들숨 산소 비율 − 날숨 산소 비율**이에요. 그 비율만큼 공기 부피에 곱해요.',
          materials: [_airBars(hi: {0, 1})],
          ask: '한 번 숨 쉴 때 500 mL의 공기에서 몸에 흡수되는 산소는?',
          choices: const ['25 mL', '80 mL', '105 mL'],
          correct: 0,
          hints: const {1: '80 mL는 날숨 속 산소(16 %)예요.', 2: '105 mL는 들숨 속 산소 전체(21 %)예요.'},
          explain: '21 % − 16 % = 5 %, 500 mL의 5 % = **25 mL**',
          keyPoint: '흡수된 산소 = 들숨 산소 비율 − 날숨 산소 비율',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 심화형 · 그래프 해석',
        params: const [ParamRange('v', [500, 600, 1000]), ParamRange('n', [12, 15, 20]), ParamRange('q', [0, 1])],
        defaults: const {'v': 500, 'n': 15, 'q': 1},
        valid: (p) => p['q'] == 1 || p['n'] == 12,
        build: (p) {
          final v = p['v']!, n = p['n']!, q = p['q']!, one = v * 5 ~/ 100;
          final ans = q == 0 ? one : one * n;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 들숨과 날숨의 기체 비율이다. 한 번 숨 쉴 때 **$v mL**의 공기를 들이쉰다면, 한 번에 몸에 흡수되는 산소는 몇 mL인가?'
                : '그래프는 들숨과 날숨의 기체 비율이다. 한 번에 **$v mL**씩 1분에 **$n번** 숨을 쉰다면, 1분 동안 몸에 흡수되는 산소는 몇 mL인가?',
            questionMaterials: [_airBars()],
            solutionMaterials: [_airBars(hi: {0, 1})],
            correct: ans,
            distractors: q == 0 ? [v * 21 ~/ 100, v * 16 ~/ 100, v * 4 ~/ 100] : [one, v * 21 ~/ 100 * n, one * (n - 2)],
            fillStep: q == 0 ? 5 : one,
            unit: 'mL',
            solution: [
              SolStep('흡수 비율: 21 % − 16 % = 5 %'),
              SolStep('한 번에: $v의 5 % = **$one mL**'),
              if (q == 1) SolStep('1분 동안: $one × $n = **$ans mL**'),
            ],
            trap: '들숨 속 산소 전체(21 %)가 흡수되는 게 아니에요 — 날숨에도 16 %가 남아요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '심장 박동 실험실',
      guide: '1분 동안 심장 박동 수를 바꿔 봐요. 한 번에 70 mL씩 내보낼 때 1분 혈액량은 얼마나 될까요?',
      varLabel: '1분 박동 수',
      unit: '회',
      min: 60,
      max: 180,
      step: 10,
      zones: const [
        LabZone('휴식', 60, 90, Color(0xFFBFE3CC), '편히 쉴 때예요. 세포가 쓰는 에너지가 적어요.'),
        LabZone('가벼운 운동', 90, 130, Color(0xFF8FD1A8), '걷기 · 가벼운 달리기 — 산소가 조금 더 필요해요.'),
        LabZone('격렬한 운동', 130, 180.01, Color(0xFF4DB37A), '숨이 차요! 세포 호흡이 활발해 산소와 영양소가 많이 필요해요.'),
      ],
      readouts: [LabReadout('1분 혈액량', 'mL', (x) => 70 * x, 12600)],
      missions: [
        LabMission('휴식 때 혈액량 4900 mL 만들기', (x, s) => x.round() == 70),
        LabMission('1분 혈액량 10500 mL 만들기', (x, s) => x.round() == 150),
        LabMission('세 상태 모두 확인하기', (x, s) => s.length >= 3),
      ],
    ),
    const SortSpec(
      title: '기관계 분류 놀이',
      guide: '기관 카드를 골라 소화계 · 순환계 · 호흡계 · 배설계로 나눠 봐요!',
      bins: ['소화계', '순환계', '호흡계', '배설계'],
      items: [
        SortItem('위', 0, '단백질 소화가 시작돼요.'),
        SortItem('소장', 0, '소화가 끝나고 영양소를 흡수해요.'),
        SortItem('심장', 1, '혈액을 온몸으로 내보내요.'),
        SortItem('혈관', 1, '혈액이 흐르는 길이에요.'),
        SortItem('폐', 2, '폐포에서 기체를 교환해요.'),
        SortItem('기관지', 2, '공기가 폐로 들어가는 길이에요.'),
        SortItem('콩팥', 3, '혈액 속 노폐물을 걸러요.'),
        SortItem('방광', 3, '오줌을 모아 두어요.'),
      ],
    ),
  ],
  deepTitle: '생명과학 맛보기 · 항상성',
  deep: const [
    DeepScreen(
      image: _bod,
      headline: '고등 **생명과학**에서는 몸이 체온 · 혈당을 일정하게 유지하는 **항상성**을 배워요.',
      cards: [
        ('혈당 조절', '밥을 먹어 혈당이 오르면 이자에서 **인슐린**이 나와 혈당을 낮춰요.'),
        ('체온 조절', '더우면 땀을 흘리고 피부 혈관을 넓혀 열을 내보내요.'),
      ],
      ask: '혈당이 높을 때 혈당을 낮추는 호르몬은?',
      choices: ['인슐린', '아밀레이스', '헤모글로빈'],
      correct: 0,
      answerNote: '맞아요! **인슐린**이 혈액 속 포도당을 세포로 들여보내 혈당을 낮춰요.',
    ),
  ],
  mathStyle: g2u13MathStyle,
);
