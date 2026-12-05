// 과학 1 · (1) 과학과 인류의 지속가능한 삶 (9과01-01~03) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g1u01_math/g1u01_math.dart';

const _inq = StudyImage('assets/images/mid_science/v2/msci_g1u1_inquiry.webp', '물의 양을 달리한 콩나물 화분과 측정 도구');
const _sus = StudyImage('assets/images/mid_science/v2/msci_g1u1_sustain.webp', '태양광 지붕 · 풍력 발전기 · 분리배출함 · 자전거 길');
const _hi = Color(0xFFD9822B);

// Step 1: 반복 측정 평균 (데이터 세트 2개 × 조건 4개)
const _waters = [10, 20, 30, 40];
const _sets = [
  [[4, 5, 6], [7, 8, 9], [10, 12, 11], [9, 10, 11]],
  [[3, 5, 4], [8, 6, 7], [12, 10, 14], [11, 9, 10]],
];
List<List<String>> _sproutRows(int set) => [
      ['물의 양', '1회 (cm)', '2회 (cm)', '3회 (cm)'],
      for (var i = 0; i < 4; i++) ['${_waters[i]} mL', for (final v in _sets[set][i]) '$v'],
    ];

// Step 2: 물 온도와 각설탕이 다 녹는 시간 (직선 규칙)
GraphSpec _sugarGraph(int a, int b, {int? ask}) => GraphSpec(
      tMax: 60,
      vMax: 200,
      tStep: 10,
      vStep: 20,
      xTitle: '물의 온도 (°C)',
      yTitle: '다 녹는 시간 (초)',
      shapes: [
        GLine([(10, (a - 10 * b).toDouble()), (40, (a - 40 * b).toDouble())], const Color(0xFFD9822B)),
        GDots([for (var t = 10; t <= 40; t += 10) (t.toDouble(), (a - t * b).toDouble())], const Color(0xFF9A5512)),
        if (ask != null) GLine([(40, (a - 40 * b).toDouble()), (ask.toDouble(), (a - ask * b).toDouble())], const Color(0xFFD9262B), w: 2.2, dashed: true),
      ],
      labels: ask == null ? const [] : [GLabel(ask.toDouble(), (a - ask * b).toDouble(), '${a - ask * b}초', color: const Color(0xFFD9262B), anchor: Alignment.bottomCenter)],
      caption: '같은 양의 물에 각설탕 1개를 넣고 잰 시간',
    );

// Step 3: 주별 플라스틱 컵 배출량
BarSpec _cupBars(List<int> v, {Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem('${i + 1}주', v[i].toDouble())],
      yMax: 60,
      yStep: 10,
      yTitle: '버린 플라스틱 컵 (개)',
      hi: hi,
      caption: '우리 반이 일주일 동안 버린 일회용 플라스틱 컵 수',
    );
List<int> _cups(int w1, int p) {
  final w4 = w1 * (100 - p) ~/ 100;
  final d = w1 - w4;
  return [w1, w1 - d ~/ 3, w1 - (2 * d) ~/ 3, w4];
}

final g1u01 = UnitSpec(
  area: SciArea.integrated,
  badge: '중과 (1)',
  book: '과학 1',
  title: '과학과 인류의 지속가능한 삶',
  standards: const ['9과01-01', '9과01-02', '9과01-03'],
  study: const [
    StudyScreen(image: _inq, tag: StudyTag.example, headline: '같은 콩나물인데 왜 키가 다를까요?', steps: [
      '창가 화분 네 개에 서로 다른 양의 물을 줬더니 싹의 키가 달라졌어요.',
      '「물을 많이 주면 더 잘 자랄까?」처럼 궁금증을 갖는 것이 **탐구의 시작**이에요.',
      '과학자는 이 궁금증을 어떻게 확인할까요? 함께 따라가 봐요!',
    ]),
    StudyScreen(image: _inq, tag: StudyTag.term, headline: '과학적 탐구에는 순서가 있어요.', steps: [
      '**문제 인식 → 가설 설정 → 탐구 설계·수행 → 자료 해석 → 결론 도출** 순서로 진행해요.',
      '**가설**은 문제에 대한 잠정적인 답 — 「물을 많이 줄수록 콩나물이 더 자랄 것이다.」',
      '결론이 가설과 다르면 가설을 고쳐 다시 탐구해요.',
    ], terms: ['문제 인식', '가설', '결론 도출']),
    StudyScreen(image: _inq, tag: StudyTag.principle, headline: '공정한 실험의 비밀, **변인 통제**', steps: [
      '**독립 변인**: 일부러 바꾸는 조건 (물의 양)',
      '**종속 변인**: 그 결과로 측정하는 값 (싹의 키)',
      '**통제 변인**: 같게 유지하는 조건 (화분 크기 · 햇빛 · 온도)',
      '바꾸는 조건을 **하나만** 두어야 결과의 원인을 알 수 있어요.',
    ], terms: ['독립 변인', '종속 변인', '통제 변인']),
    StudyScreen(image: _sus, tag: StudyTag.term, headline: '과학 기술은 우리 삶을 바꿔 왔어요.', steps: [
      '백신 · 냉장고 · 인터넷처럼 과학 기술은 생활을 편리하고 건강하게 만들었어요.',
      '하지만 화석 연료 사용으로 **기후 변화**, 플라스틱 쓰레기 같은 문제도 생겼어요.',
      '과학 기술을 쓸 때는 좋은 점과 문제점을 **함께** 따져 봐야 해요.',
    ], terms: ['과학 기술', '기후 변화']),
    StudyScreen(image: _sus, tag: StudyTag.principle, headline: '**지속가능한 삶**은 미래 세대까지 생각하는 삶이에요.', steps: [
      '**지속가능한 발전**: 지금 세대의 필요를 채우면서 미래 세대도 누릴 수 있게 하는 발전.',
      '태양광 · 풍력 같은 **재생 에너지**, 분리배출과 **자원 순환**, 자전거 · 대중교통 이용이 그 예예요.',
      '자료를 모아 문제를 찾고 해결 방안을 제안하는 것도 과학적 탐구예요.',
    ], terms: ['지속가능한 발전', '재생 에너지', '자원 순환']),
  ],
  dialogue: const [
    DialogueTurn(image: _inq, ask: '콩나물 실험에서 **물의 양**은 어떤 변인일까요?', choices: ['독립 변인', '종속 변인', '통제 변인'], correct: 0,
        hints: {1: '종속 변인은 결과로 재는 값 — 여기서는 싹의 키예요.', 2: '통제 변인은 같게 맞추는 조건이에요. 물의 양은 일부러 바꿨죠!'}, right: '맞아요! 일부러 바꾼 조건이 **독립 변인**이에요.'),
    DialogueTurn(image: _inq, ask: '네 화분의 **햇빛 양**까지 다르게 하면 어떤 문제가 생길까요?', choices: ['결과의 원인을 알 수 없어요', '실험이 더 정확해져요', '아무 문제 없어요'], correct: 0,
        hints: {1: '바꾼 조건이 두 개면 어느 쪽 때문인지 가릴 수 없어요.', 2: '키 차이가 물 때문인지 햇빛 때문인지 알 수 있을까요?'}, right: '정확해요! 그래서 햇빛은 **통제 변인**으로 똑같이 맞춰요.'),
    DialogueTurn(image: _inq, ask: '「물을 많이 줄수록 더 자랄 것이다」는 탐구 과정 중 무엇일까요?', choices: ['문제 인식', '가설 설정', '결론 도출'], correct: 1,
        hints: {0: '문제 인식은 「물의 양이 키에 영향을 줄까?」처럼 궁금증을 갖는 단계예요.', 2: '결론은 실험 결과를 본 뒤에 내려요.'}, right: '맞아요! 실험 전에 세우는 잠정적인 답이 **가설**이에요.'),
    DialogueTurn(image: _sus, ask: '다음 중 **재생 에너지**는 무엇일까요?', choices: ['석탄', '석유', '태양광'], correct: 2,
        hints: {0: '석탄은 한번 쓰면 다시 만들어지기 어려운 화석 연료예요.', 1: '석유도 화석 연료예요.'}, right: '정답! 햇빛 · 바람처럼 계속 다시 얻을 수 있는 에너지가 **재생 에너지**예요.'),
    DialogueTurn(image: _sus, ask: '플라스틱 쓰레기를 줄이는 실천으로 가장 알맞은 것은?', choices: ['일회용 컵을 더 자주 써요', '다회용 컵과 장바구니를 써요', '쓰레기를 섞어서 버려요'], correct: 1,
        hints: {0: '일회용 컵은 쓰레기를 늘려요.', 2: '섞어 버리면 재활용이 어려워져요.'}, right: '좋아요! 덜 쓰고 다시 쓰는 것이 **자원 순환**의 첫걸음이에요.'),
  ],
  steps: [
    StepSpec(
      title: '콩나물 키 측정 표 → 평균 구하기',
      kind: '표 자료 · 반복 측정',
      icon: Icons.table_chart_rounded,
      hint: '같은 조건을 세 번씩 잰 표에서 평균을 구하고, 가장 잘 자란 조건을 찾아요.',
      talks: [
        DataTalk(
          lead: '표는 물의 양만 다르게 하고 콩나물 키를 **세 번씩** 잰 결과예요. 같은 조건이라도 잴 때마다 값이 조금씩 달라질 수 있어요.',
          materials: [TableSpec(_sproutRows(0), caption: '물의 양에 따른 7일 뒤 콩나물 싹의 키')],
          ask: '같은 조건을 **세 번씩** 측정한 까닭은 무엇일까요?',
          choices: const ['측정 오차를 줄이려고', '시간을 채우려고', '결과를 바꾸려고'],
          correct: 0,
          hints: const {1: '반복 측정은 결과를 더 믿을 수 있게 하려는 거예요.', 2: '결과를 바꾸면 안 되겠죠!'},
          explain: '한 번만 재면 우연한 실수가 섞일 수 있어요. 여러 번 재서 **평균**을 내면 더 믿을 만한 값이 돼요.',
          keyPoint: '평균 = 측정값의 합 ÷ 측정 횟수',
        ),
        DataTalk(
          lead: '여러 번 잰 값은 모두 더한 뒤 **측정 횟수로 나누면** 평균이 돼요. 평균으로 비교해야 조건 사이의 차이를 믿을 수 있어요.',
          materials: [TableSpec(_sproutRows(0), hiRows: {1: _hi}, caption: '물의 양에 따른 7일 뒤 콩나물 싹의 키')],
          ask: '10 mL 줄의 평균 키는 몇 cm일까요?',
          choices: const ['4 cm', '5 cm', '15 cm'],
          correct: 1,
          hints: const {0: '가장 작은 값이 아니라 세 값의 가운데쯤이에요.', 2: '15는 세 값을 더한 값 — 3으로 나눠야 해요.'},
          explain: '(4 + 5 + 6) ÷ 3 = **5 cm**. 더한 뒤 측정 횟수로 나눠요!',
          keyPoint: '합을 구한 뒤 반드시 횟수로 나누기',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('set', [0, 1]), ParamRange('row', [0, 1, 2, 3])],
        defaults: const {'set': 0, 'row': 2},
        valid: (p) => true,
        build: (p) {
          final v = _sets[p['set']!][p['row']!];
          final sum = v.reduce((a, b) => a + b), ans = sum ~/ 3;
          final mx = v.reduce((a, b) => a > b ? a : b), mn = v.reduce((a, b) => a < b ? a : b);
          return PracticeInstance(
            stem: '표는 물의 양을 달리하여 키운 콩나물 싹의 키를 세 번씩 측정한 것이다. 물을 **${_waters[p['row']!]} mL**씩 준 콩나물 싹의 평균 키는 몇 cm인가?',
            questionMaterials: [TableSpec(_sproutRows(p['set']!))],
            solutionMaterials: [TableSpec(_sproutRows(p['set']!), hiRows: {p['row']! + 1: _hi}, caption: '해설: 필요한 줄만 강조')],
            correct: ans,
            distractors: [sum, mx, mn, ans + 1],
            fillStep: 1,
            unit: 'cm',
            solution: [
              SolStep('${_waters[p['row']!]} mL 줄의 세 값: ${v.join(', ')}'),
              SolStep('합: ${v.join(' + ')} = $sum'),
              SolStep('평균: $sum ÷ 3 = **$ans cm**'),
            ],
            trap: '합($sum)을 그대로 답하거나, 가장 큰 값만 고르지 않기 — 반드시 횟수 3으로 나눠요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '물 온도와 각설탕이 녹는 시간',
      kind: '선그래프 · 규칙성 예측',
      icon: Icons.show_chart_rounded,
      hint: '측정한 점들의 규칙을 찾고, 재지 않은 온도에서의 값을 예측해요.',
      talks: [
        DataTalk(
          lead: '그래프의 점들은 물의 온도에 따라 각설탕이 다 녹는 데 걸린 시간이에요. 점들이 일정한 간격으로 내려가는지 살펴봐요.',
          materials: [_sugarGraph(160, 2)],
          ask: '물의 온도가 10 °C 오를 때마다 녹는 시간은 어떻게 변하나요?',
          choices: const ['20초씩 줄어요', '20초씩 늘어요', '변하지 않아요'],
          correct: 0,
          hints: const {1: '점들이 오른쪽으로 갈수록 아래로 내려가요.', 2: '점들의 높이가 서로 달라요.'},
          explain: '140 → 120 → 100 → 80초, 10 °C마다 **20초씩** 줄어요. 온도가 높을수록 입자 운동이 활발해 빨리 녹아요.',
          keyPoint: '일정한 간격으로 변하면 직선 규칙 → 예측 가능',
        ),
        DataTalk(
          lead: '규칙이 일정하면 재지 않은 온도의 값도 **선을 따라 예측**할 수 있어요. 이웃한 두 점 사이 값을 생각해 봐요.',
          materials: [_sugarGraph(160, 2, ask: 50)],
          ask: '이 규칙대로라면 **50 °C**에서는 몇 초 걸릴까요?',
          choices: const ['40초', '60초', '80초'],
          correct: 1,
          hints: const {0: '40 °C가 80초예요. 10 °C 더 오르면 20초 줄어요.', 2: '80초는 40 °C의 값이에요.'},
          explain: '40 °C에서 80초 → 10 °C 더 오르면 20초 줄어 **60초**. 점선처럼 규칙을 이어서 예측해요.',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('a', [140, 160, 180]), ParamRange('b', [2, 4]), ParamRange('t', [0, 50, 60])],
        defaults: const {'a': 160, 'b': 2, 't': 50},
        valid: (p) => p['a']! - 60 * p['b']! > 0 || (p['t']! < 60 && p['a']! - 50 * p['b']! > 0),
        build: (p) {
          final a = p['a']!, b = p['b']!, t = p['t']!;
          final ans = a - t * b, v40 = a - 40 * b, step = 10 * b;
          return PracticeInstance(
            stem: '그래프는 같은 양의 물에 각설탕을 넣고 물의 온도에 따라 다 녹는 데 걸린 시간을 나타낸 것이다. 같은 규칙이 이어진다면 물의 온도가 **$t °C**일 때 걸리는 시간은 몇 초인가?',
            questionMaterials: [_sugarGraph(a, b)],
            solutionMaterials: [_sugarGraph(a, b, ask: t)],
            correct: ans,
            distractors: [v40, ans + step, ans - step, a - 10 * b],
            fillStep: step,
            unit: '초',
            solution: [
              SolStep('그래프에서 10 °C 오를 때마다 **$step초**씩 줄어요.'),
              SolStep(t == 0 ? '10 °C의 ${a - 10 * b}초에서 10 °C 거꾸로 가면 $step초 늘어요.' : '40 °C의 $v40초에서 ${t - 40} °C 더 → ${(t - 40) ~/ 10 * step}초 줄어요.'),
              SolStep('$t °C에서 **$ans초**'),
            ],
            trap: '그래프 끝(40 °C) 값을 그대로 쓰지 말고, 규칙을 끝까지 이어서 계산해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '플라스틱 컵 줄이기 막대그래프',
      kind: '막대그래프 · 감소율(%)',
      icon: Icons.bar_chart_rounded,
      hint: '주별 배출량에서 처음과 비교해 몇 % 줄었는지 계산해요.',
      talks: [
        DataTalk(
          lead: '막대는 한 주 동안 버린 플라스틱 컵 수예요. 막대의 **높이 변화**로 줄이기 실천이 효과가 있었는지 알 수 있어요.',
          materials: [_cupBars(_cups(40, 25))],
          ask: '막대가 주마다 낮아진다는 것은 무슨 뜻일까요?',
          choices: const ['배출량이 줄고 있어요', '배출량이 늘고 있어요', '변화가 없어요'],
          correct: 0,
          hints: const {1: '막대 높이가 버린 컵의 수예요. 높이가 낮아지고 있죠?', 2: '1주와 4주의 막대 높이가 달라요.'},
          explain: '맞아요, 다회용 컵 쓰기 실천으로 버린 컵이 **줄고 있어요**. 얼마나 줄었는지는 %로 나타내면 비교하기 쉬워요.',
        ),
        DataTalk(
          lead: '감소율(%)은 줄어든 양을 **처음 양**으로 나눈 뒤 100을 곱해 구해요. 기준이 처음 양이라는 것이 핵심이에요.',
          materials: [_cupBars(_cups(40, 25), hi: {0, 3})],
          ask: '40개에서 30개로 줄면 처음보다 몇 % 줄어든 걸까요?',
          choices: const ['10 %', '25 %', '75 %'],
          correct: 1,
          hints: const {0: '10은 줄어든 개수예요. 처음 40개에 대한 비율로 바꿔요.', 2: '75 %는 남은 양의 비율이에요.'},
          explain: '줄어든 양 10 ÷ 처음 양 40 × 100 = **25 %**. 기준은 언제나 **처음 양**!',
          keyPoint: '감소율(%) = 줄어든 양 ÷ 처음 양 × 100',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 그래프 해석',
        params: const [ParamRange('w', [40, 50]), ParamRange('p', [20, 30, 40, 50])],
        defaults: const {'w': 40, 'p': 30},
        valid: (p) => true,
        build: (p) {
          final w = p['w']!, pc = p['p']!;
          final c = _cups(w, pc), d = c[0] - c[3];
          return PracticeInstance(
            stem: '그래프는 우리 반이 다회용 컵 쓰기를 실천하며 4주 동안 버린 플라스틱 컵 수를 나타낸 것이다. 4주의 배출량은 1주보다 몇 % 줄었는가?',
            questionMaterials: [_cupBars(c)],
            solutionMaterials: [_cupBars(c, hi: {0, 3})],
            correct: pc,
            distractors: [d, 100 - pc, if ((d * 100) % c[3] == 0) d * 100 ~/ c[3], pc + 10],
            fillStep: 5,
            unit: '%',
            solution: [
              SolStep('1주 ${c[0]}개 → 4주 ${c[3]}개, 줄어든 양 = ${c[0]} − ${c[3]} = $d개'),
              SolStep('$d ÷ ${c[0]} × 100 = **$pc %**'),
            ],
            trap: '줄어든 개수($d)를 그대로 답하거나, 4주 값(${c[3]})을 기준으로 나누지 않기 — 기준은 처음 양이에요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '물의 양 실험실',
      guide: '물의 양을 바꿔 가며 콩나물 싹의 평균 키가 어떻게 변하는지 살펴봐요. 바꾸는 건 **물의 양 하나뿐**이에요!',
      varLabel: '하루에 주는 물의 양',
      unit: 'mL',
      min: 0,
      max: 50,
      step: 10,
      zones: const [
        LabZone('물 부족', 0, 15, Color(0xFFE8C07A), '물이 모자라 싹이 잘 자라지 못해요.'),
        LabZone('알맞음', 15, 35, Color(0xFF8CCB7A), '싹이 가장 잘 자라는 범위예요.'),
        LabZone('물이 너무 많음', 35, 51, Color(0xFF7FB2D9), '뿌리가 숨을 못 쉬어 오히려 덜 자라요.'),
      ],
      readouts: [LabReadout('평균 싹의 키', 'cm', (x) => const <double>[2, 5, 8, 11, 10, 8][(x / 10).round().clamp(0, 5)], 12)],
      missions: [
        LabMission('세 구간을 모두 확인하기', (x, s) => s.length >= 3),
        LabMission('싹이 가장 크게 자라는 물의 양 찾기', (x, s) => x.round() == 30),
      ],
    ),
    const SortSpec(
      title: '변인 분류 놀이',
      guide: '두 실험의 조건 카드를 골라 알맞은 변인 바구니에 넣어 봐요!',
      bins: ['독립 변인', '종속 변인', '통제 변인'],
      items: [
        SortItem('[콩나물] 물의 양', 0, '일부러 바꾼 조건이에요.'),
        SortItem('[콩나물] 싹의 키', 1, '결과로 잰 값이에요.'),
        SortItem('[콩나물] 화분 크기', 2, '모두 같게 맞춰요.'),
        SortItem('[콩나물] 햇빛의 양', 2, '모두 같게 맞춰요.'),
        SortItem('[각설탕] 물의 온도', 0, '일부러 바꾼 조건이에요.'),
        SortItem('[각설탕] 다 녹는 시간', 1, '결과로 잰 값이에요.'),
        SortItem('[각설탕] 물의 양', 2, '모두 같게 맞춰요.'),
        SortItem('[각설탕] 설탕 크기', 2, '모두 같게 맞춰요.'),
      ],
    ),
  ],
  deepTitle: '과학과 미래 사회 · 탄소 중립',
  deep: const [
    DeepScreen(
      image: _sus,
      headline: '고등 **통합과학**에서는 과학 기술로 기후 위기에 대응하는 방법을 더 깊이 다뤄요.',
      cards: [
        ('탄소 중립', '배출한 온실가스만큼 흡수 · 제거해 실제 배출량을 0으로 만드는 목표예요.'),
        ('빅데이터와 인공지능', '아주 많은 자료에서 규칙을 찾아 날씨 · 전력 사용량 · 질병을 예측해요.'),
        ('에너지 전환', '화석 연료 대신 재생 에너지로 전기를 만들고, 효율을 높여 낭비를 줄여요.'),
      ],
      ask: '탄소 중립에 직접 도움이 되는 것은?',
      choices: ['화력 발전소 늘리기', '재생 에너지 늘리기', '일회용품 늘리기'],
      correct: 1,
      answerNote: '맞아요! 재생 에너지는 전기를 만들 때 온실가스를 거의 내보내지 않아요.',
    ),
  ],
  mathStyle: g1u01MathStyle,
);
