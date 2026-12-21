// 과학 3 · (18) 수권과 해수의 순환 (9과18-01~03) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g3u18_math/g3u18_math.dart';

const _wat = StudyImage('assets/images/mid_science/v2/msci_g3u18_water.webp', '바다 · 빙하 · 강과 호수, 땅속을 흐르는 지하수와 펌프 우물');
const _oce = StudyImage('assets/images/mid_science/v2/msci_g3u18_ocean.webp', '수온을 재는 관측선, 깊이에 따라 색이 다른 바닷물, 따뜻한 해류와 차가운 해류');
const _hi = Color(0xFF0E96A3);

// Step 1: 해수 1 kg에 녹아 있는 염류 (염분비 일정, 어림값)
List<List<String>> _saltRows(int s, int q, {bool answer = false}) => [
      ['해수 (1 kg)', '염류의 총질량 (g)', '염화 나트륨 (g)', '염화 마그네슘 · 기타 (g)'],
      ['해수 A', '35', '28', '7'],
      ['해수 B', '$s', q == 0 && !answer ? '?' : '${s * 4 ~/ 5}', q == 0 && !answer ? '?' : '${s ~/ 5}'],
    ];

// Step 2: 우리나라 주변 바다의 여름철 연직 수온 분포
GraphSpec _tempGraph(int ts, int d, {bool mark = false}) => GraphSpec(
      tMax: 500,
      vMax: 30,
      tStep: 50,
      vStep: 2,
      xTitle: '깊이 (m)',
      yTitle: '수온 (°C)',
      shapes: [
        GLine([(0, ts.toDouble()), (d.toDouble(), ts.toDouble()), (300, 4), (500, 4)], const Color(0xFF0E96A3), smooth: true),
        GDots([(0, ts.toDouble()), (d.toDouble(), ts.toDouble()), (300, 4), (500, 4)], const Color(0xFF086A73)),
        if (mark) GLine([(d.toDouble(), 0), (d.toDouble(), ts.toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
        if (mark) const GLine([(300, 0), (300, 4)], Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: mark ? [GLabel(d.toDouble(), ts.toDouble(), '혼합층 끝 $d m', color: const Color(0xFFD9262B), anchor: Alignment.bottomRight), const GLabel(300, 4, '심해층 시작', color: Color(0xFFD9262B), anchor: Alignment.bottomLeft)] : const [],
      caption: '어느 여름 바다에서 깊이에 따라 잰 수온',
    );

// Step 3: 지구의 물 분포 (어림값)
BarSpec _waterBars({Set<int> hi = const {}}) => BarSpec(
      const [BarItem('해수', 97), BarItem('빙하', 2), BarItem('지하수', 1)],
      yMax: 100,
      yStep: 20,
      yTitle: '지구 전체 물 중 (%)',
      hi: hi,
      caption: '수권의 물 분포 (어림값 · 하천과 호수는 아주 적음)',
    );

final g3u18 = UnitSpec(
  area: SciArea.earth,
  badge: '중과 (18)',
  book: '과학 3',
  title: '수권과 해수의 순환',
  standards: const ['9과18-01', '9과18-02', '9과18-03'],
  study: const [
    StudyScreen(image: _oce, tag: StudyTag.example, headline: '여름 바다, 깊이 들어가면 차가워요', steps: [
      '해수욕을 하다 발을 깊이 넣으면 물이 확 차가워져요.',
      '지구 표면의 70 % 정도가 바다인데, 정작 마실 수 있는 물은 아주 적어요.',
      '지구의 물은 어디에 어떻게 있고, 바닷물은 어떻게 움직일까요?',
    ]),
    StudyScreen(image: _wat, tag: StudyTag.term, headline: '**수권**과 물 자원', steps: [
      '**수권**: 지구의 물 전체 — 해수 약 97 %, 담수 약 3 %',
      '담수의 대부분은 빙하이고, 바로 쓰기 쉬운 물은 지하수 · 하천 · 호수예요.',
      '**지하수**는 땅속에 저장돼 가뭄에도 쓸 수 있는 소중한 수자원이에요.',
    ], terms: ['수권', '해수', '담수', '지하수']),
    StudyScreen(image: _oce, tag: StudyTag.principle, headline: '바닷물의 **염분**', steps: [
      '**염분**: 바닷물 1 kg에는 평균 약 35 g의 염류가 녹아 있어요. 이 예시에서는 바닷물 1 kg에 녹은 염류의 질량을 비교해요.',
      '**더 알아보기**: 바닷물이 전기를 얼마나 잘 통하는지로 구하는 실용염분은 단위 없는 값이에요. 자료에 35 psu라고 적혀 있어도 정확히 35 g/kg을 뜻하지는 않아요.',
      '염류 중 가장 많은 것은 염화 나트륨(짠맛), 다음은 염화 마그네슘(쓴맛)이에요.',
      '**염분비 일정 법칙**: 넓은 바다에서는 염분이 달라도 주요 염류가 차지하는 비율이 거의 일정해요. 강물이 많이 섞이는 하구에서는 이 비율이 달라질 수 있어요.',
      '증발이 많으면 염분이 높고, 강물 · 빙하가 녹은 물이 들어오면 낮아요.',
    ], terms: ['염분', '염류', '염분비 일정 법칙']),
    StudyScreen(image: _oce, tag: StudyTag.principle, headline: '깊이에 따른 **수온** 분포', steps: [
      '**혼합층**: 햇빛으로 데워지고 바람에 섞여 수온이 거의 일정한 층',
      '**수온 약층**: 깊어질수록 수온이 급격히 낮아지는 층 — 위아래 물이 잘 섞이지 않아요.',
      '**심해층**: 햇빛이 닿지 않아 수온이 낮고 일정한 층',
      '바람이 강할수록 혼합층이 두꺼워져요.',
    ], terms: ['혼합층', '수온 약층', '심해층']),
    StudyScreen(image: _oce, tag: StudyTag.term, headline: '**해류**와 기후', steps: [
      '대기 대순환의 바람(무역풍 · 편서풍)이 바다 표면을 밀어 **표층 해류**가 생겨요.',
      '**난류**와 **한류**는 주변 해수에 비해 따뜻한지 차가운지로 구분해요. 대기와 해류는 전체적으로 저위도에서 고위도로 열을 옮겨요.',
      '우리나라 주변: 쿠로시오 해류에서 갈라진 동한 난류 · 황해 난류, 북쪽의 북한 한류',
    ], terms: ['표층 해류', '난류', '한류']),
  ],
  dialogue: const [
    DialogueTurn(image: _wat, ask: '지구의 물 중 가장 많은 것은?', choices: ['해수', '빙하', '지하수'], correct: 0,
        hints: {1: '빙하는 담수 중에서 가장 많아요.', 2: '지하수는 전체의 1 % 정도예요.'}, right: '맞아요! **해수**가 약 97 %를 차지해요.'),
    DialogueTurn(image: _oce, ask: '바닷물에 든 염류의 질량이 35 g/kg이라는 말은 무슨 뜻일까요?', choices: ['바닷물 1 kg에 염류 35 g이 녹아 있어요.', '해수 1 L에 소금 3.5 g', '물 35 kg에 염류 1 g'], correct: 0,
        hints: {1: '기준은 바닷물 1 kg이에요. 1 kg을 1 L로 바꾸어 읽지 않아요.', 2: '기준은 바닷물 전체의 질량이에요.'}, right: '바닷물 **1 kg에 염류 35 g**이 녹아 있어요. 기준은 물만의 질량이 아니라 염류가 녹아 있는 바닷물 전체의 질량이에요. 1 kg을 1 L로 바꾸어 읽지 않아요.'),
    DialogueTurn(image: _oce, ask: '깊어질수록 수온이 급격히 낮아지는 층은?', choices: ['혼합층', '수온 약층', '심해층'], correct: 1,
        hints: {0: '혼합층은 수온이 거의 일정해요.', 2: '심해층은 낮은 수온으로 일정해요.'}, right: '맞아요! **수온 약층**이라 위아래 물이 잘 섞이지 않아요.'),
    DialogueTurn(image: _oce, ask: '표층 해류를 일으키는 주된 원인은?', choices: ['지속적으로 부는 바람', '달의 인력', '해저 화산'], correct: 0,
        hints: {1: '달의 인력은 밀물과 썰물을 일으켜요.', 2: '해저 화산은 해류의 원인이 아니에요.'}, right: '정답! 무역풍 · 편서풍 같은 **대기 대순환 바람**이 바다 표면을 밀어요.'),
    DialogueTurn(
      image: _oce,
      ask: '난류와 한류를 구분하는 기준은?',
      choices: ['해류가 흐르는 방향', '주변 해수와 비교한 온도', '해류가 흐르는 속도', '해류가 흐르는 깊이'],
      correct: 1,
      hints: {
        0: '같은 방향으로 흘러도 주변 해수와 비교한 온도는 다를 수 있어요.',
        2: '흐르는 빠르기가 달라도 따뜻한 물인지 차가운 물인지는 따로 비교해야 해요.',
        3: '어느 깊이에서 흐르는지와 난류·한류의 구분은 다른 기준이에요.',
      },
      right: '맞아요! **난류**는 주변 해수보다 따뜻하고 **한류**는 차가워요.',
    ),
  ],
  steps: [
    StepSpec(
      title: '염분과 염분비 일정 법칙',
      kind: '표 자료 · 해수의 염분',
      icon: Icons.table_chart_rounded,
      hint: '염분은 해수 1 kg당 염류(g), 넓은 바다에서 주요 염류끼리의 비율은 거의 일정해요.',
      talks: [
        DataTalk(
          lead: '가상 해수 A 1 kg에 녹은 염류 35 g 중 염화 나트륨이 28 g이에요. 나머지 염류는 7 g이에요.',
          materials: [TableSpec(_saltRows(30, 1, answer: true))],
          ask: '해수 A에서 염화 나트륨 : 나머지 염류의 비는?',
          choices: const ['1 : 4', '4 : 1', '5 : 1'],
          correct: 1,
          hints: const {0: '염화 나트륨이 더 많아요.', 2: '28 : 7을 간단히 해 봐요.'},
          explain: '28 : 7 = **4 : 1** — 두 가상 시료에서 염화 나트륨과 나머지 염류의 질량비를 4 대 1로 가정해요. 이 비는 이 문제의 계산 조건이에요.',
          keyPoint: '염분비 일정 법칙: 넓은 바다에서 주요 염류끼리의 비율은 거의 일정해요',
        ),
        DataTalk(
          lead: '두 가상 시료에서 염화 나트륨과 나머지 염류의 질량비를 4 대 1로 가정해요. 이 비는 이 문제의 계산 조건이에요.',
          materials: [TableSpec(_saltRows(30, 0), hiRows: {1: _hi})],
          ask: '해수 B 1 kg에 녹은 염류가 총 30 g이라면 그중 염화 나트륨은 몇 g일까요?',
          choices: const ['6 g', '24 g', '28 g'],
          correct: 1,
          hints: const {0: '6 g은 나머지 염류예요.', 2: '28 g은 해수 A의 값이에요.'},
          explain: '전체 5부분 중 4부분이므로 30 g × 4/5 = **24 g**이에요.',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('s', [20, 25, 30, 40]), ParamRange('m', [1, 2, 3, 5]), ParamRange('q', [0, 1])],
        defaults: const {'s': 30, 'm': 2, 'q': 1},
        valid: (p) => p['q'] == 1 || p['m'] == 1,
        build: (p) {
          final s = p['s']!, m = p['m']!, q = p['q']!, na = s * 4 ~/ 5;
          final ans = q == 0 ? na : s * m;
          return PracticeInstance(
            stem: q == 0
                ? '표는 두 가상 해수 A, B 1 kg에 녹아 있는 염류이다. 해수 B 1 kg에 녹은 염류의 총질량이 **$s g**이라면 그중 염화 나트륨은 몇 g인가?'
                : '표는 두 가상 해수 A, B 1 kg에 녹아 있는 염류이다. 해수 B **$m kg**을 모두 증발시키면 얻는 염류는 몇 g인가?',
            questionMaterials: [TableSpec(_saltRows(s, q))],
            solutionMaterials: [TableSpec(_saltRows(s, q, answer: true), hiRows: {2: _hi}, caption: '해설: 염화 나트륨 : 나머지 = 4 : 1 (이 문제의 계산 조건)')],
            correct: ans,
            distractors: q == 0 ? [s ~/ 5, 28, s] : [s, na * m, s * (m + 1)],
            fillStep: q == 0 ? 2 : 5,
            unit: 'g',
            solution: q == 0
                ? [const SolStep('가상 해수 A: 28 : 7 = 4 : 1 (이 문제의 계산 조건)'), SolStep('해수 B: $s × 4 ÷ 5 = **$na g**')]
                : [SolStep('해수 B 1 kg에 녹은 염류의 총질량 $s g'), SolStep('$m kg이면 $s × $m = **$ans g**')],
            trap: q == 0 ? '해수 A의 값(28 g)을 그대로 쓰지 않기 — 염분이 달라요.' : '염분은 1 kg 기준이에요. 해수의 양을 곱해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '해수의 연직 수온 분포',
      kind: '선그래프 · 혼합층과 수온 약층',
      icon: Icons.show_chart_rounded,
      hint: '수온이 일정한 구간 → 혼합층, 급격히 떨어지는 구간 → 수온 약층, 다시 일정한 구간 → 심해층',
      talks: [
        DataTalk(
          lead: '그래프의 가로축은 깊이, 세로축은 수온이에요. 처음에 평평한 구간은 바람에 섞여 수온이 일정한 **혼합층**, 급하게 내려가는 구간은 **수온 약층**이에요.',
          materials: [_tempGraph(24, 100)],
          ask: '이 바다의 혼합층 두께는?',
          choices: const ['50 m', '100 m', '300 m'],
          correct: 1,
          hints: const {0: '50 m에서도 수온이 수면과 같아요.', 2: '300 m는 심해층이 시작되는 깊이예요.'},
          explain: '수온 24 °C가 **100 m**까지 일정 — 그 아래부터 수온 약층이에요.',
        ),
        DataTalk(
          lead: '수온 약층에서는 위의 따뜻한 물과 아래의 찬물 밀도 차가 커서 물이 잘 섞이지 않아요. 수온 차가 클수록 더 안정한 층이에요.',
          materials: [_tempGraph(24, 100, mark: true)],
          ask: '수온 약층의 위아래 수온 차는?',
          choices: const ['4 °C', '20 °C', '24 °C'],
          correct: 1,
          hints: const {0: '4 °C는 심해층의 수온이에요.', 2: '24 °C는 수면의 수온이에요.'},
          explain: '24 °C − 4 °C = **20 °C**',
          keyPoint: '혼합층 → 수온 약층 → 심해층',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('ts', [20, 24, 28]), ParamRange('d', [50, 100, 150]), ParamRange('q', [0, 1])],
        defaults: const {'ts': 24, 'd': 100, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final ts = p['ts']!, d = p['d']!, q = p['q']!;
          return PracticeInstance(
            stem: q == 0 ? '그래프는 어느 여름 바다의 깊이에 따른 수온이다. 혼합층의 두께는 몇 m인가?' : '그래프는 어느 여름 바다의 깊이에 따른 수온이다. 수온 약층의 맨 위와 맨 아래의 수온 차는 몇 °C인가?',
            questionMaterials: [_tempGraph(ts, d)],
            solutionMaterials: [_tempGraph(ts, d, mark: true)],
            correct: q == 0 ? d : ts - 4,
            distractors: q == 0 ? [300, 300 - d, d + 50] : [ts, 4, ts - 8],
            fillStep: q == 0 ? 50 : 2,
            unit: q == 0 ? 'm' : '°C',
            solution: q == 0
                ? [SolStep('수온 $ts °C로 일정한 구간: 0 ~ $d m'), SolStep('혼합층 두께 = **$d m**')]
                : [SolStep('수온 약층: $d m($ts °C) ~ 300 m(4 °C)'), SolStep('$ts − 4 = **${ts - 4} °C**')],
            trap: q == 0 ? '수온 약층이 끝나는 깊이(300 m)와 혼동하지 않기.' : '수면 수온이나 심해 수온 하나만 답하지 말고 차를 구해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '수권의 물 분포와 물 자원',
      kind: '막대그래프 · 수권',
      icon: Icons.bar_chart_rounded,
      hint: '전체의 몇 %인지 비율로 계산해요. 담수 = 빙하 + 지하수 (+ 아주 적은 하천 · 호수)',
      talks: [
        DataTalk(
          lead: '막대를 보면 지구의 물은 거의 다 짠 해수예요. 담수는 빙하와 지하수를 합쳐도 약 3 %뿐이고, 그중 대부분은 얼어 있는 빙하예요.',
          materials: [_waterBars()],
          ask: '담수(빙하 + 지하수)는 지구 전체 물의 약 몇 %일까요?',
          choices: const ['1 %', '3 %', '97 %'],
          correct: 1,
          hints: const {0: '1 %는 지하수뿐이에요.', 2: '97 %는 해수예요.'},
          explain: '2 + 1 = **3 %** — 마실 수 있는 물은 정말 귀해요.',
        ),
        DataTalk(
          lead: '지구의 물 전체를 1000 L 물통이라고 생각하면 비율을 실감할 수 있어요. 1 %는 1000 L의 100분의 1이에요.',
          materials: [_waterBars(hi: {2})],
          ask: '지구의 물을 1000 L로 줄이면 지하수는 몇 L일까요?',
          choices: const ['1 L', '10 L', '100 L'],
          correct: 1,
          hints: const {0: '1은 비율(%)이에요.', 2: '1000의 1 %를 다시 계산해요.'},
          explain: '1000 × 1 ÷ 100 = **10 L** — 그래서 지하수를 아껴 써야 해요.',
          keyPoint: '바로 쓰기 쉬운 담수는 아주 적은 귀한 자원',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('n', [100, 200, 500, 1000, 2000]), ParamRange('q', [0, 1])],
        defaults: const {'n': 1000, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final n = p['n']!, q = p['q']!;
          final ans = q == 0 ? n * 3 ~/ 100 : n * 2 ~/ 100;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 지구의 물 분포이다. 지구 전체의 물을 **$n L**로 줄인다면 담수(빙하 + 지하수)는 몇 L인가?'
                : '그래프는 지구의 물 분포이다. 지구 전체의 물을 **$n L**로 줄인다면 빙하는 몇 L인가?',
            questionMaterials: [_waterBars()],
            solutionMaterials: [_waterBars(hi: q == 0 ? {1, 2} : {1})],
            correct: ans,
            distractors: q == 0 ? [n ~/ 100, n * 2 ~/ 100, n * 97 ~/ 100] : [n ~/ 100, n * 3 ~/ 100, n * 97 ~/ 100],
            fillStep: n ~/ 100,
            unit: 'L',
            solution: [
              SolStep(q == 0 ? '담수 = 빙하 2 % + 지하수 1 % = 3 %' : '빙하 = 2 %'),
              SolStep('$n × ${q == 0 ? 3 : 2} ÷ 100 = **$ans L**'),
            ],
            trap: '% 값을 그대로 L로 쓰지 말고 전체 양에 비율을 곱해요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '바람과 혼합층 실험실',
      guide: '수조 위 선풍기 바람의 세기를 바꿔 봐요. 바람이 강할수록 따뜻한 물이 섞이는 혼합층은 어떻게 될까요?',
      varLabel: '바람의 세기',
      unit: '단계',
      min: 0,
      max: 10,
      step: 1,
      zones: const [
        LabZone('잔잔함', 0, 3, Color(0xFFBFE3EA), '바람이 약해 표면의 얇은 층만 섞여요. 혼합층이 얇아요.'),
        LabZone('보통', 3, 7, Color(0xFF8FCFDA), '물이 더 깊이까지 섞여 혼합층이 두꺼워져요.'),
        LabZone('강한 바람', 7, 10.01, Color(0xFF4FB2C2), '깊은 곳까지 섞여 혼합층이 가장 두꺼워요.'),
      ],
      readouts: [LabReadout('혼합층 두께', 'cm', (x) => 2 + 1.5 * x, 17)],
      missions: [
        LabMission('혼합층 두께 8 cm 만들기', (x, s) => x.round() == 4),
        LabMission('세 구간 모두 확인하기', (x, s) => s.length >= 3),
      ],
    ),
    const SortSpec(
      title: '난류 · 한류 분류 놀이',
      guide: '해류 카드와 특징 카드를 골라 난류와 한류로 나눠 봐요!',
      bins: ['난류', '한류'],
      items: [
        SortItem('쿠로시오', 0, '북태평양 서쪽에서 북쪽으로 흐르는 따뜻한 해류예요.'),
        SortItem('동한 난류', 0, '동해로 올라가는 따뜻한 해류예요.'),
        SortItem('수온 높음', 0, '저위도에서 흘러와 따뜻해요.'),
        SortItem('저위도 → 고위도', 0, '열을 고위도로 옮겨요.'),
        SortItem('북한 한류', 1, '동해 북쪽에서 내려오는 찬 해류예요.'),
        SortItem('캘리포니아', 1, '북태평양 동쪽에서 남쪽으로 흐르는 찬 해류예요.'),
        SortItem('산소 많음', 1, '찬물에는 기체가 더 많이 녹아요.'),
        SortItem('고위도 → 저위도', 1, '찬물을 저위도로 옮겨요.'),
      ],
    ),
  ],
  deepTitle: '지구과학 맛보기 · 심층 순환',
  deep: const [
    DeepScreen(
      image: _oce,
      headline: '고등 **지구과학**에서는 바다 깊은 곳의 느린 흐름, **심층 순환**을 배워요.',
      cards: [
        ('심층 순환', '극지방의 차갑고 짠 물이 무거워 가라앉아 전 세계 바다 밑을 천천히 돌아요.'),
        ('기후 조절', '표층 해류와 심층 순환이 함께 지구의 열을 고르게 나눠 기후를 조절해요.'),
      ],
      ask: '극지방에서 해수가 가라앉는 까닭은?',
      choices: ['수온이 낮고 염분이 높아 밀도가 커서', '바람이 강해서', '햇빛이 강해서'],
      correct: 0,
      answerNote: '맞아요! 차갑고 짠 물은 **밀도**가 커서 가라앉아요.',
    ),
  ],
  mathStyle: g3u18MathStyle,
);
