// 과학 1 · (6) 기체의 성질 (9과06-01~03) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g1u06_math/g1u06_math.dart';

const _gas = StudyImage('assets/images/mid_science/v2/msci_g1u6_gas.webp', '뜨거운 물과 얼음물 속 플라스크 풍선, 주사기, 찌그러진 탁구공');
const _mtn = StudyImage('assets/images/mid_science/v2/msci_g1u6_mountain.webp', '산 정상에서 부푼 과자 봉지와 물병, 하늘의 열기구');
const _hi = Color(0xFF7B4FD1);

// Step 1: 주사기 속 기체의 압력과 부피 (보일 법칙)
List<List<String>> _boyleRows(int v, int p, {bool answer = false}) => [
      ['압력 (기압)', '1', '2', '4', '$p'],
      ['부피 (mL)', '$v', '${v ~/ 2}', '${v ~/ 4}', answer ? '${v ~/ p}' : '?'],
      if (answer) ['압력 × 부피', '$v', '$v', '$v', '$v'],
    ];

// Step 2: 온도에 따른 기체의 부피 (샤를 법칙, 압력 일정)
GraphSpec _charlesGraph(int v0, {int? at}) => GraphSpec(
      tMax: 60,
      vMax: 200,
      tStep: 10,
      vStep: 20,
      xTitle: '온도 (°C)',
      yTitle: '기체의 부피 (mL)',
      shapes: [
        GLine([(0, v0.toDouble()), (60, (v0 + 60).toDouble())], const Color(0xFF7B4FD1)),
        GDots([for (var t = 0; t <= 60; t += 20) (t.toDouble(), (v0 + t).toDouble())], const Color(0xFF4E2E94)),
        if (at != null && at <= 60) GLine([(at.toDouble(), 0), (at.toDouble(), (v0 + at).toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: at == null
          ? const []
          : [GLabel(at <= 60 ? at.toDouble() : 60, (v0 + (at <= 60 ? at : 60)).toDouble(), at <= 60 ? '${v0 + at} mL' : '20 °C마다 20 mL', color: const Color(0xFFD9262B), anchor: Alignment.bottomRight)],
      caption: '압력을 일정하게 유지하며 측정',
    );

// Step 3: 입자 수와 압력 (같은 용기 · 같은 온도)
BarSpec _particleBars(int p, {Set<int> hi = const {}}) => BarSpec(
      [for (var n = 1; n <= 3; n++) BarItem('입자 ${n * 10}개', (p * n).toDouble())],
      yMax: 140,
      yStep: 20,
      yTitle: '기체의 압력 (kPa)',
      hi: hi,
      caption: '같은 부피의 용기, 같은 온도에서 입자 수만 바꾼 모형 실험',
    );

final g1u06 = UnitSpec(
  area: SciArea.chemistry,
  badge: '중과 (6)',
  book: '과학 1',
  title: '기체의 성질',
  standards: const ['9과06-01', '9과06-02', '9과06-03'],
  study: const [
    StudyScreen(image: _mtn, tag: StudyTag.example, headline: '산꼭대기에서 부푼 과자 봉지', steps: [
      '산 아래에서 정상으로 올라가면 과자 봉지가 빵빵하게 부풀어요.',
      '산 정상에서 마신 빈 물병을 닫고 내려오면 찌그러져요.',
      '봉지와 병 속 기체에 무슨 일이 생긴 걸까요?',
    ]),
    StudyScreen(image: _gas, tag: StudyTag.term, headline: '**기체의 압력**은 입자의 충돌!', steps: [
      '기체 입자는 끊임없이 움직이며 용기 벽에 **충돌**해요.',
      '이 충돌로 일정한 넓이에 작용하는 힘이 **기체의 압력**이에요.',
      '입자 수가 많거나 충돌이 잦을수록 압력이 커요.',
    ], terms: ['기체의 압력', '충돌']),
    StudyScreen(image: _gas, tag: StudyTag.principle, headline: '압력과 부피: **보일 법칙**', steps: [
      '온도가 일정할 때 기체에 압력을 높이면 부피가 줄어요.',
      '압력이 2배 → 부피는 2분의 1, 압력이 3배 → 부피는 3분의 1.',
      '즉 **압력 × 부피 = 일정** — 이것이 보일 법칙이에요.',
      '산 위는 기압이 낮아 봉지 속 기체의 부피가 커져요.',
    ], terms: ['보일 법칙']),
    StudyScreen(image: _gas, tag: StudyTag.principle, headline: '온도와 부피: **샤를 법칙**', steps: [
      '압력이 일정할 때 온도를 높이면 입자 운동이 활발해져 부피가 커져요.',
      '온도가 일정하게 오르면 부피도 **일정하게** 늘어나요 — 샤를 법칙.',
      '뜨거운 물 속 플라스크의 풍선은 부풀고, 얼음물 속 풍선은 쪼그라들어요.',
    ], terms: ['샤를 법칙']),
    StudyScreen(image: _mtn, tag: StudyTag.term, headline: '생활 속 기체 법칙', steps: [
      '찌그러진 탁구공을 뜨거운 물에 넣으면 펴져요 (샤를).',
      '열기구는 공기를 데워 부피를 키워 떠올라요 (샤를).',
      '잠수부가 내뱉은 공기 방울은 올라올수록 커져요 (보일).',
    ]),
  ],
  dialogue: const [
    DialogueTurn(image: _gas, ask: '기체의 압력은 무엇 때문에 생길까요?', choices: ['입자가 벽에 충돌해서', '입자가 멈춰 있어서', '입자가 사라져서'], correct: 0,
        hints: {1: '기체 입자는 쉬지 않고 움직여요.', 2: '입자는 사라지지 않아요.'}, right: '맞아요! 입자가 벽에 부딪히는 **충돌**이 압력을 만들어요.'),
    DialogueTurn(image: _gas, ask: '온도가 일정할 때 압력을 2배로 하면 부피는?', choices: ['2분의 1', '그대로', '2배'], correct: 0,
        hints: {1: '주사기를 세게 누르면 피스톤이 들어가요.', 2: '압력이 커지면 기체가 눌려요.'}, right: '정답! 압력과 부피는 **반비례** — 보일 법칙이에요.'),
    DialogueTurn(image: _mtn, ask: '산 정상에서 과자 봉지가 부푼 까닭은?', choices: ['바깥 압력이 낮아져서', '봉지 속 기체가 늘어나서', '온도가 높아져서'], correct: 0,
        hints: {1: '봉지는 밀봉돼 있어 기체 입자 수는 그대로예요.', 2: '산 위는 오히려 더 추워요.'}, right: '맞아요! 높은 곳은 기압이 **낮아** 봉지 속 기체의 부피가 커져요.'),
    DialogueTurn(image: _gas, ask: '얼음물 속 플라스크의 풍선이 쪼그라드는 까닭은?', choices: ['온도가 낮아져 부피가 줄어서', '압력이 낮아져서', '기체가 액체가 돼서'], correct: 0,
        hints: {1: '압력이 아니라 온도를 바꾼 실험이에요.', 2: '공기는 얼음물 정도로는 액체가 되지 않아요.'}, right: '정답! 온도가 낮아지면 입자 운동이 둔해져 **부피가 줄어요** (샤를 법칙).'),
    DialogueTurn(image: _mtn, ask: '열기구가 떠오를 수 있는 것은 어떤 법칙과 관련 있을까요?', choices: ['보일 법칙', '샤를 법칙', '관성 법칙'], correct: 1,
        hints: {0: '열기구는 압력이 아니라 온도를 바꿔요.', 2: '관성은 운동 상태를 유지하려는 성질이에요.'}, right: '맞아요! 공기를 데워 부피를 키우는 **샤를 법칙**이에요.'),
  ],
  steps: [
    StepSpec(
      title: '주사기 속 기체의 압력과 부피',
      kind: '표 자료 · 보일 법칙',
      icon: Icons.table_chart_rounded,
      hint: '압력 × 부피가 일정하다는 규칙으로 빈칸의 부피를 구해요.',
      talks: [
        DataTalk(
          lead: '주사기를 누르면 기체 입자 사이 공간이 줄어 부피가 작아지고 압력은 커져요. 표에서 압력과 부피가 **반대로** 변하는지 봐요.',
          materials: [TableSpec(_boyleRows(120, 3))],
          ask: '압력이 2배가 될 때 부피는?',
          choices: const ['2배', '그대로', '반으로'],
          correct: 2,
          hints: const {0: '1기압 120 mL → 2기압일 때를 봐요.', 1: '부피 값이 바뀌었어요.'},
          explain: '120 mL → 60 mL, 압력이 2배가 되면 부피는 **반**으로 줄어요.',
        ),
        DataTalk(
          lead: '온도가 일정할 때 기체의 **압력 × 부피는 일정**해요. 이것이 보일 법칙이에요. 각 칸을 곱해 확인해 봐요.',
          materials: [TableSpec(_boyleRows(120, 3), hiRows: {1: _hi})],
          ask: '각 칸의 압력 × 부피를 계산하면?',
          choices: const ['모두 같아요', '점점 커져요', '점점 작아져요'],
          correct: 0,
          hints: const {1: '1 × 120, 2 × 60, 4 × 30을 계산해 봐요.', 2: '세 곱이 모두 120이에요.'},
          explain: '1 × 120 = 2 × 60 = 4 × 30 = **120**. 압력 × 부피가 일정한 것이 **보일 법칙**!',
          keyPoint: '압력 × 부피 = 일정 (온도 일정)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('v', [120, 240]), ParamRange('p', [3, 5, 6, 8])],
        defaults: const {'v': 240, 'p': 3},
        valid: (p) => p['v']! % p['p']! == 0,
        build: (p) {
          final v = p['v']!, pr = p['p']!, ans = v ~/ pr;
          return PracticeInstance(
            stem: '표는 온도가 일정할 때 주사기 속 기체에 가한 압력과 부피를 나타낸 것이다. 압력이 **$pr기압**일 때 기체의 부피는 몇 mL인가?',
            questionMaterials: [TableSpec(_boyleRows(v, pr))],
            solutionMaterials: [TableSpec(_boyleRows(v, pr, answer: true), hiRows: {2: _hi}, caption: '해설: 압력 × 부피가 일정')],
            correct: ans,
            distractors: [v ~/ 4 - (pr - 4) * 5, v - pr * 10, ans * 2, if (ans % 2 == 0) ans ~/ 2],
            fillStep: 5,
            unit: 'mL',
            solution: [
              SolStep('표에서 압력 × 부피 = 1 × $v = **$v** (일정)'),
              SolStep('$pr × 부피 = $v → 부피 = $v ÷ $pr = **$ans mL**'),
            ],
            trap: '압력이 늘 때 부피가 일정한 양씩 줄어든다고(빼기로) 생각하지 않기 — 곱이 일정해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '온도에 따른 기체의 부피',
      kind: '선그래프 · 샤를 법칙',
      icon: Icons.show_chart_rounded,
      hint: '온도가 오를 때 부피가 일정하게 늘어나는 규칙으로 부피를 예측해요.',
      talks: [
        DataTalk(
          lead: '기체를 데우면 입자 운동이 활발해져 부피가 늘어나요. 그래프에서 온도가 같은 만큼 오를 때 부피 변화를 읽어 봐요.',
          materials: [_charlesGraph(100)],
          ask: '온도가 20 °C 오를 때마다 부피는?',
          choices: const ['10 mL씩 늘어요', '20 mL씩 늘어요', '20 mL씩 줄어요'],
          correct: 1,
          hints: const {0: '세로축 한 칸이 20 mL예요.', 2: '그래프가 오른쪽 위로 올라가요.'},
          explain: '100 → 120 → 140 → 160 mL, 20 °C마다 **20 mL씩** 늘어요.',
        ),
        DataTalk(
          lead: '부피가 **일정하게** 늘어나는 규칙이면 그래프를 연장해 다음 온도의 부피를 예측할 수 있어요.',
          materials: [_charlesGraph(100, at: 80)],
          ask: '이 규칙대로면 80 °C에서 부피는?',
          choices: const ['160 mL', '180 mL', '200 mL'],
          correct: 1,
          hints: const {0: '160 mL는 60 °C일 때예요.', 2: '20 °C 더 오르면 20 mL만 늘어요.'},
          explain: '60 °C에서 160 mL + 20 mL = **180 mL**',
          keyPoint: '온도 ↑ → 부피 일정하게 ↑ (압력 일정)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('v0', [100, 120, 140]), ParamRange('t', [10, 30, 50, 80, 100])],
        defaults: const {'v0': 100, 't': 50},
        valid: (p) => true,
        build: (p) {
          final v0 = p['v0']!, t = p['t']!, ans = v0 + t;
          return PracticeInstance(
            stem: '그래프는 압력이 일정할 때 온도에 따른 기체의 부피를 나타낸 것이다. 같은 규칙이 이어진다면 **$t °C**에서 기체의 부피는 몇 mL인가?',
            questionMaterials: [_charlesGraph(v0)],
            solutionMaterials: [_charlesGraph(v0, at: t)],
            correct: ans,
            distractors: [v0, ans + 20, ans - 20, v0 + 2 * t],
            fillStep: 10,
            unit: 'mL',
            solution: [
              SolStep('0 °C에서 **$v0 mL**, 20 °C마다 20 mL → 1 °C마다 **1 mL**씩 늘어요.'),
              SolStep('$t °C: $v0 + $t = **$ans mL**'),
            ],
            trap: '부피가 온도에 정비례(2배 온도 → 2배 부피)한다고 착각하지 않기 — 일정한 양씩 늘어요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '입자 수와 기체의 압력',
      kind: '막대그래프 · 비례',
      icon: Icons.bar_chart_rounded,
      hint: '같은 용기 · 같은 온도에서 입자 수와 압력이 비례하는 것을 이용해요.',
      talks: [
        DataTalk(
          lead: '기체의 압력은 입자가 용기 벽에 **부딪치는 횟수**가 많을수록 커져요. 막대는 입자 수에 따른 압력이에요.',
          materials: [_particleBars(20)],
          ask: '같은 용기에 입자 수가 많아지면 압력은?',
          choices: const ['커져요', '작아져요', '같아요'],
          correct: 0,
          hints: const {1: '입자가 많으면 벽에 더 자주 부딪혀요.', 2: '막대 높이가 서로 달라요.'},
          explain: '입자가 많을수록 벽에 **더 자주 충돌**해 압력이 커져요.',
        ),
        DataTalk(
          lead: '같은 용기 · 같은 온도에서 압력은 입자 수에 **비례**해요. 입자 수가 몇 배가 되었는지 먼저 찾아요.',
          materials: [_particleBars(20, hi: {0, 2})],
          ask: '입자 10개일 때 20 kPa이면 30개일 때는?',
          choices: const ['40 kPa', '60 kPa', '90 kPa'],
          correct: 1,
          hints: const {0: '40 kPa는 20개일 때예요.', 2: '입자 수가 3배면 압력도 3배예요.'},
          explain: '입자 수 3배 → 압력 3배, 20 × 3 = **60 kPa**',
          keyPoint: '입자 수 ∝ 압력 (부피 · 온도 일정)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 심화형 · 그래프 해석',
        params: const [ParamRange('p', [20, 30, 40]), ParamRange('n', [50, 60, 80])],
        defaults: const {'p': 30, 'n': 50},
        valid: (p) => true,
        build: (p) {
          final pp = p['p']!, n = p['n']!, ans = pp * n ~/ 10;
          return PracticeInstance(
            stem: '그래프는 같은 용기, 같은 온도에서 입자 수에 따른 기체의 압력이다. 입자 수를 **$n개**로 하면 압력은 몇 kPa인가?',
            questionMaterials: [_particleBars(pp)],
            solutionMaterials: [_particleBars(pp, hi: {0})],
            correct: ans,
            distractors: [pp * 3, pp + n, ans + pp, ans - pp],
            fillStep: 10,
            unit: 'kPa',
            solution: [
              SolStep('입자 10개일 때 **$pp kPa** → 입자 수와 압력은 비례'),
              SolStep('$n개는 10개의 ${n ~/ 10}배 → $pp × ${n ~/ 10} = **$ans kPa**'),
            ],
            trap: '그래프의 마지막 막대(30개) 값에서 멈추거나, 입자 수와 압력을 더하지 않기.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '주사기 누르기 (보일 법칙)',
      guide: '입구를 막은 주사기에 120 mL의 공기가 있어요. 압력을 높이면 부피는? 압력 × 부피 막대도 함께 봐요!',
      varLabel: '가한 압력',
      unit: '기압',
      min: 1,
      max: 4,
      step: 0.5,
      zones: const [
        LabZone('살짝 누름', 1, 2, Color(0xFFCFE6D8), '입자 사이 공간이 조금 줄었어요.'),
        LabZone('꾹 누름', 2, 3, Color(0xFFF2D49B), '부피가 처음의 절반 이하예요. 충돌이 잦아졌어요.'),
        LabZone('힘껏 누름', 3, 4.01, Color(0xFFEBA58F), '입자가 빽빽해져 벽에 아주 자주 부딪혀요.'),
      ],
      readouts: [LabReadout('부피', 'mL', (x) => 120 / x, 120), LabReadout('압력 × 부피', '', (x) => 120, 150)],
      missions: [
        LabMission('부피를 절반(60 mL)으로 만들기', (x, s) => (x - 2).abs() < 0.01),
        LabMission('부피를 30 mL로 만들기', (x, s) => (x - 4).abs() < 0.01),
      ],
    ),
    const SortSpec(
      title: '보일 · 샤를 분류 놀이',
      guide: '생활 장면 카드를 골라 압력이 바뀐 경우(보일)인지, 온도가 바뀐 경우(샤를)인지 나눠 봐요!',
      bins: ['보일 법칙 (압력 ↔ 부피)', '샤를 법칙 (온도 ↔ 부피)'],
      items: [
        SortItem('산 위에서 과자 봉지가 부푼다', 0, '높은 곳은 기압이 낮아요.'),
        SortItem('잠수부의 공기 방울이 올라올수록 커진다', 0, '얕을수록 물의 압력이 작아요.'),
        SortItem('입구 막은 주사기를 누르면 피스톤이 들어간다', 0, '압력을 높여 부피가 줄어요.'),
        SortItem('비행기에서 귀가 먹먹하다', 0, '바깥 압력이 바뀌어 귓속 공기의 부피가 변해요.'),
        SortItem('찌그러진 탁구공을 뜨거운 물에 넣으면 펴진다', 1, '온도가 올라 공 속 기체의 부피가 커져요.'),
        SortItem('열기구가 떠오른다', 1, '공기를 데워 부피를 키워요.'),
        SortItem('여름에 자동차 타이어가 팽팽해진다', 1, '더운 날 타이어 속 공기의 부피가 커지려 해요.'),
        SortItem('냉장고 속 페트병이 살짝 찌그러진다', 1, '온도가 낮아져 기체의 부피가 줄어요.'),
      ],
    ),
  ],
  deepTitle: '화학 맛보기 · 기체의 양과 몰',
  deep: const [
    DeepScreen(
      image: _gas,
      headline: '고등 **화학**에서는 아주 많은 입자를 묶어 세는 단위 **몰(mol)**로 기체의 양을 다뤄요.',
      cards: [
        ('몰(mol)', '연필 12자루를 1다스라 부르듯, 매우 많은 입자를 한 묶음으로 세는 단위예요.'),
        ('아보가드로 법칙', '온도와 압력이 같으면 같은 부피 속 기체의 입자 수는 같아요.'),
        ('이상 기체', '압력 · 부피 · 온도 · 입자 수를 하나의 관계로 묶어 다뤄요.'),
      ],
      ask: '같은 온도 · 압력에서 입자 수가 2배인 기체의 부피는?',
      choices: ['2분의 1', '같아요', '2배'],
      correct: 2,
      answerNote: '맞아요! 같은 조건이면 입자 수가 2배일 때 부피도 **2배**예요.',
    ),
  ],
  mathStyle: g1u06MathStyle,
);
