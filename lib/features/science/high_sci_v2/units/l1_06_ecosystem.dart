// 단원 원고: 생명과학Ⅰ · 생태계와 상호 작용 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(개체군 생장 · 생존 곡선 · 천이 · 물질 순환) → ② Step(표지 재포획 표 · 에너지 흐름 표) → ③ 실전 → ④ 확장(탄소 · 질소 순환)
import 'dart:math' as math;

import 'kit.dart';

/// 표지 재포획 : 표지 mk, 2차 포획 c, 그중 표지 r
TableSpec _mr(int mk, int c, int r, {bool sol = false}) => TableSpec([
      const ['조사 단계', '개체 수 (마리)'],
      ['1차 포획 후 표지', '$mk'],
      ['2차 포획', '$c'],
      ['2차 포획 중 표지된 개체', '$r'],
      if (sol) ['전체 개체 수 (추정)', '${mk * c ~/ r}'],
    ], colFlex: const [7, 4], hiRows: sol ? const {4: kGreen} : const {}, caption: '표지는 생존 · 행동에 영향 없음, 개체군은 고립');

BarSpec _mrBar(int c, int r) => BarSpec([
      BarItem('표지됨', r.toDouble(), color: kOrange),
      BarItem('표지 안 됨', (c - r).toDouble(), color: kGreen),
    ], yMax: ((c / 10).ceil() * 10 + 10).toDouble(), yStep: 10, yTitle: '2차 포획 (마리)', hi: const {0}, caption: '표지 비율 = 전체 중 표지 비율');

/// 에너지 흐름 : 생산자 p, 효율 e1, e2 (%), 3차 소비자는 2차의 10 %
List<int> _levels(int p, int e1, int e2) {
  final c1 = p * e1 ~/ 100, c2 = c1 * e2 ~/ 100;
  return [p, c1, c2];
}

TableSpec _energy(int p, int e1, int e2, {bool sol = false}) {
  final l = _levels(p, e1, e2);
  return TableSpec([
    ['영양 단계', '에너지양', if (sol) '에너지 효율'],
    ['생산자', '${l[0]}', if (sol) '−'],
    ['1차 소비자', '${l[1]}', if (sol) '$e1 %'],
    ['2차 소비자', '${l[2]}', if (sol) '$e2 %'],
  ], colFlex: sol ? const [5, 4, 4] : const [5, 4], hiRows: sol ? const {2: kGreen, 3: kGreen} : const {}, caption: '에너지양은 상댓값');
}

const _chain = FlowSpec([
  FlowNode('생산자', sub: '광합성', icon: Icons.grass_rounded),
  FlowNode('1차 소비자', sub: '초식 동물', icon: Icons.pest_control_rodent_rounded),
  FlowNode('2차 소비자', sub: '육식 동물', icon: Icons.pets_rounded),
], edges: ['먹힘', '먹힘'], title: '먹이 사슬');

GraphSpec _logi({bool sol = false}) => GraphSpec(
      tMax: 20,
      vMax: 600,
      tStep: 2,
      vStep: 100,
      grid: sol,
      tTicks: const [4, 8, 12, 16],
      vTicks: const [250, 500],
      vTitle: '개체 수',
      tTitle: '시간 (일)',
      shapes: [
        GLine(logisticCurve(500, 10, 0.55, 20), kGreen, w: 3.6),
        GLine([for (var i = 0; i <= 40; i++) (i * 0.2, math.min(600.0, 10 * math.exp(0.55 * i * 0.2)))].where((e) => e.$2 < 600).toList(), kOrange, w: 3),
        if (sol) GLine(const [(0, 500), (20, 500)], kRed, w: 1.8, dashed: true),
      ],
      labels: sol ? [GLabel(15, 545, '환경 수용력 K', color: kRed, boxed: true, size: 13), GLabel(5.2, 420, '이론 (J자)', color: kOrange, boxed: true, size: 13)] : const [],
      caption: '주황 = 이론적 생장, 초록 = 실제 생장',
    );

final ecosystemUnit = UnitSpec(
  area: SciArea.life,
  badge: '생명1-06',
  title: '생태계와 상호 작용',
  conceptTitle: '개념 · 생물과 환경의 관계',
  conceptHint: '개체군의 크기와 생장, 군집의 천이, 생태계의 물질 순환과 에너지 흐름을 자료로 읽어요.',
  deepLabel: '생명과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.set_meal_rounded, '연못의 물고기\n전부 셀 수 없음'), (Icons.label_rounded, '일부에 표시\n다시 잡아 비율 확인'), (Icons.forest_rounded, '맨땅 → 숲\n오랜 시간 천이')], caption: '생태계를 수로 읽기')],
      explain: '연못의 물고기를 모두 셀 수는 없어요. 몇 마리를 **표시해 놓아주고**, 다시 잡아 표시된 **비율**을 보면 전체 수를 추정할 수 있어요. 이것이 **표지 재포획법**이에요. 개체군은 처음에 빠르게 늘다가 먹이 · 공간이 부족해지는 **환경 저항** 때문에 일정한 크기(환경 수용력)에서 멈춰요. 에너지는 먹이 사슬을 따라 **한 방향으로** 흐르며 줄어들어요.',
      explainShort: '일부 표시 → 다시 잡은 비율로 전체 추정(**표지 재포획법**). 환경 저항 → S자 생장.',
      say: '다시 잡은 물고기 10마리 중 2마리에 표시가 있었다면, 연못 전체에서 표시된 물고기의 비율은 얼마쯤일까요?',
      sayShort: '다시 잡은 10마리 중 표시 2마리 → 전체 비율은?',
      reply: '약 1/5 이에요. 표본 비율이 전체 비율과 같다고 봐요',
      then: '바로 그 생각이 표지 재포획법의 핵심이에요!',
    ),
    learnScreen(
      more: true,
      [_logi(sol: true)],
      intro: '실제 개체군은 **S자형** 생장 곡선을 그려요.',
      points: ['이론적 생장 : 환경 저항 없음 → **J자형**', '실제 생장 : 환경 저항 → **S자형**, 환경 수용력(K)에서 일정', '두 곡선의 차이 = 환경 저항으로 줄어든 개체 수', '생존 곡선 : Ⅰ형(사람 · 대형 포유류) · Ⅲ형(굴 · 어류)'],
      tone: kGreen,
    ),
    learnScreen(
      [_energy(1000, 10, 20, sol: true), _chain],
      intro: '물질은 **순환**하지만 에너지는 **흐르기만** 해요.',
      points: ['에너지 효율 = 현 단계 에너지 ÷ 전 단계 에너지 × 100', '각 단계에서 호흡 · 사체로 에너지가 빠져나가요', '상위 단계로 갈수록 에너지양 감소 → **생태 피라미드**', '1차 천이 : 지의류 → 초원 → 관목 → 양수림 → 혼합림 → 음수림'],
      tone: kGreen,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.grass_rounded, '풀 1000'), (Icons.pets_rounded, '토끼 100')], caption: '에너지 효율은?')],
      ask: '풀의 에너지가 1000, 토끼의 에너지가 100 이라면 토끼 단계의 에너지 효율은 얼마일까요?',
      reply: '100 ÷ 1000 × 100 = 10 % 예요',
      confirm: '정답! 나머지 90 % 는 풀의 호흡, 먹히지 않은 부분, 토끼의 배설물 등으로 빠져나가요. 그래서 먹이 사슬은 **길게 이어지기 어려워요**.',
      summary: '표지 재포획 · S자 생장 · 에너지 효율 = 비율 × 100',
    ),
  ],
  steps: [
    StepSpec(title: '표지 재포획법', kind: '표지 재포획 표', icon: Icons.label_rounded, hint: '2차 포획의 표지 비율 = 전체의 표지 비율로 놓고 전체 수를 구해요.', dialogue: [
      dataExplain(
        [_mr(40, 50, 10, sol: true), _mrBar(50, 10)],
        explain: '국 한 숟가락으로 국 전체의 간을 보는 것처럼, 표지 재포획법은 **2차 포획이 전체를 대표한다**고 가정해요. 처음에 40마리를 잡아 표지하고 풀어 준 뒤, 다시 50마리를 잡았더니 그중 10마리가 표지되어 있었어요. 표본 속 표지 비율은 10 ÷ 50 = **1/5** 이니, 전체 개체군에서도 표지된 40마리가 1/5 을 차지해요. 따라서 전체는 40 × 5 = **200마리**예요. 식으로는 전체 = 표지 수 × 2차 포획 수 ÷ 그중 표지 수예요.',
        explainShort: '표본 표지 비율 10/50 = 1/5 = 전체 표지 비율 → 40 × 5 = **200마리**.',
        key: ['N = M × C ÷ R', '표본 비율 = 전체 비율'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_mr(40, 50, 10, sol: true), _mrBar(50, 10)],
        ask: '표지가 떨어져 나가 실제보다 **표지된 개체가 적게** 잡혔다면, 추정한 개체 수는 실제보다 어떻게 될까요?',
        askShort: '표지가 떨어지면 추정 개체 수는?',
        opts: [
          q('실제보다 크게 추정된다', '정답! 식에서 R(2차 포획 중 표지 수)이 **분모**라서, R 가 작아지면 계산 결과가 커져요. 그래서 표지는 떨어지지 않고 생존에도 영향이 없어야 해요.', ok: true),
          q('실제보다 작게 추정된다', '표지 수 R 는 나눗셈의 **분모**예요. 분모가 작아지면 결과는 오히려 커져요.', s: 'R 는 분모예요'),
          q('변하지 않는다', '표지된 개체 수 R 가 달라지면 비율이 달라지니 추정값도 **변해요**.', s: '비율이 달라져요'),
          q('알 수 없다', '식 N = M × C ÷ R 로 방향을 판단할 수 있어요. R 가 줄면 N 은 **커져요**.', s: '식으로 판단할 수 있어요'),
        ],
      ),
    ], rule: rule([R('mk', 20, 50, 10), R('k', 4, 6), R('r', 2, 5, 3)], {'mk': 40, 'k': 5, 'r': 2}, (p) {
      final mk = p['mk']!, k = p['k']!, r = p['r']!, c = r * k;
      final n = mk * k;
      return pi(
        stem: '표는 어떤 연못에서 표지 재포획법으로 붕어를 조사한 결과이다. 이 연못의 **붕어 개체군 크기(추정)** 는?',
        q: [_mr(mk, c, r)],
        sol: [_mr(mk, c, r, sol: true), _mrBar(c, r)],
        correct: n,
        wrong: [mk + c, mk * c, mk * r, n + mk],
        fill: 10,
        min: 10,
        unit: '마리',
        bubble: '2차 포획의 **표지 비율** $r/$c 이 전체에서 표지된 $mk 마리의 비율과 같아요.',
        steps: ['표지 비율 = $r ÷ $c = 1/$k', '전체 = $mk × $c ÷ $r', '개체군 크기 = **$n 마리**  → 정답'],
        trap: '1차 + 2차 포획 수를 더한 ${mk + c} 마리는 **중복**된 개체를 무시한 값이에요.',
      );
    })),
    StepSpec(title: '에너지 흐름과 에너지 효율', kind: '에너지양 표 + 먹이 사슬', icon: Icons.bolt_rounded, hint: '에너지 효율 = 이번 단계 ÷ 바로 앞 단계 × 100 (%)', dialogue: [
      dataExplain(
        [_energy(1000, 10, 20, sol: true), _chain],
        explain: '에너지 흐름은 **물 새는 양동이 릴레이**와 같아요. 생산자가 받은 1000 의 에너지 중 1차 소비자에게 전해지는 건 100 뿐이에요. 나머지는 생산자의 호흡, 먹히지 않은 잎, 배설물로 빠져나가요. 그래서 1차 소비자의 효율은 100 ÷ 1000 × 100 = **10 %** 예요. 2차 소비자는 20 을 받아 20 ÷ 100 × 100 = **20 %** 인데, 나누는 수는 항상 **바로 앞 단계**라는 점이 중요해요.',
        explainShort: '1차 : 100/1000 = **10 %**, 2차 : 20/100 = **20 %** (바로 앞 단계로 나누기).',
        key: ['효율 = 현 단계 ÷ 전 단계 × 100', '에너지는 순환하지 않음'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_energy(1000, 10, 20, sol: true), _chain],
        ask: '같은 생태계에서 **2차 소비자 에너지는 생산자 에너지의 몇 %** 일까요?',
        askShort: '2차 소비자 에너지 = 생산자의 몇 %?',
        opts: [
          q('2 %', '정답! 20 ÷ 1000 × 100 = **2 %** 예요. 효율 10 % 와 20 % 를 곱한 것과 같아요. 단계를 건널 때마다 비율이 **곱해져** 급격히 줄어요.', ok: true),
          q('10 %', '10 % 는 1차 소비자 단계의 효율이에요. 2차 소비자까지 가려면 한 번 더 줄어요.', s: '1차 소비자 효율이에요'),
          q('20 %', '20 % 는 1차 → 2차 소비자 효율이에요. 생산자와 비교하려면 생산자 에너지로 나눠야 해요.', s: '1차 → 2차 효율이에요'),
          q('30 %', '30 % 는 두 효율을 **더한** 값이에요. 단계마다 비율은 곱해져요.', s: '더하지 말고 곱해요'),
        ],
      ),
    ], rule: rule([R('p', 1000, 2000, 1000), R('e1', 10, 20, 10), R('e2', 10, 20, 5), R('a', 0, 1)], {'p': 1000, 'e1': 10, 'e2': 20, 'a': 1}, (p) {
      final pp = p['p']!, e1 = p['e1']!, e2 = p['e2']!, a = p['a']!;
      final l = _levels(pp, e1, e2);
      final ans = a == 0 ? e1 : e2;
      final name = a == 0 ? '1차 소비자' : '2차 소비자';
      return pi(
        stem: '표는 어떤 생태계의 영양 단계별 에너지양이다. **$name 의 에너지 효율**은?',
        q: [_energy(pp, e1, e2), _chain],
        sol: [_energy(pp, e1, e2, sol: true), _chain],
        correct: ans,
        wrong: [a == 0 ? e2 : e1, l[2] * 100 ~/ pp > 0 ? l[2] * 100 ~/ pp : ans + 10, ans + 5, e1 + e2],
        fill: 5,
        max: 100,
        unit: '%',
        bubble: '$name 에너지를 **바로 앞 단계** 에너지로 나눠 100 을 곱해요.',
        steps: [a == 0 ? '${l[1]} ÷ ${l[0]}' : '${l[2]} ÷ ${l[1]}', '× 100', '$name 효율 = **$ans %**  → 정답'],
        trap: a == 0 ? '에너지 효율은 생산자를 기준으로 하는 게 아니라 **바로 앞 단계** 기준이에요.' : '2차 소비자 에너지를 **생산자**로 나누면 안 돼요. 바로 앞 단계(1차 소비자)로 나눠요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '탄소 순환과 질소 순환',
  deepHint: '물질은 생물과 환경 사이를 돌고 돌며, 질소는 세균의 도움으로 순환해요.',
  deep: [
    deepScreen(
      const [FlowSpec([FlowNode('대기의 질소', sub: r'$\text{N}_{2}$', icon: Icons.cloud_rounded), FlowNode('암모늄 이온', sub: '질소 고정 세균', icon: Icons.biotech_rounded), FlowNode('질산 이온', sub: '질산화 세균', icon: Icons.science_rounded), FlowNode('식물 단백질', sub: '질소 동화 작용', icon: Icons.eco_rounded)], edges: ['질소 고정', '질산화', '흡수'], title: '질소 순환')],
      say: '식물은 공기 중의 질소를 직접 쓰지 못해요. **뿌리혹박테리아** 같은 질소 고정 세균이 질소를 암모늄 이온으로 바꾸고, 질산화 세균이 질산 이온으로 바꿔야 식물이 흡수해 단백질을 만들어요. 탈질산화 세균은 다시 질소를 대기로 돌려보내요.',
      formula: [ln('물질 vs 에너지', size: 19, color: kGrey, bold: true), ln('물질 : 순환한다', size: 24, bold: true, center: true, color: dGreen), ln('에너지 : 한 방향으로 흐른다', size: 24, bold: true, center: true, color: dGreen)],
      check: [ln('확인  콩과 식물을 심으면 땅이 비옥해지는 이유 = 질소 고정', size: 19)],
      tone: kGreen,
      subject: '생명과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '생장 곡선 · 환경 저항',
    stem: '그래프는 어떤 개체군의 이론적 생장(주황)과 실제 생장(초록)을 나타낸 것이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [_logi()],
    sol: [_logi(sol: true)],
    boxes: [
      bx('이 개체군의 환경 수용력은 500 이다.', true, '실제 생장 곡선이 **500** 에서 더 늘지 않아요.'),
      bx('환경 저항은 4일보다 16일에 크다.', true, '두 곡선의 차이가 커질수록 **환경 저항**이 커요.'),
      bx('16일 이후 출생률은 사망률보다 크다.', false, '개체 수가 일정하니 출생률 ≈ **사망률**이에요.'),
    ],
    bubble: '두 곡선 사이 **틈**이 환경 저항, 평평해진 높이가 환경 수용력이에요.',
    trap: '개체 수가 일정하다고 출생이 멈춘 건 아니에요. 출생과 사망이 **같아진** 거예요.',
  ),
  multi(
    title: '표 + 막대 · 중요치 구하기',
    stem: '표는 어떤 지역 식물 군집의 개체 수와 상대 피도, 막대는 상대 빈도이다. 종 A 의 **중요치**는? (중요치 = 상대 밀도 + 상대 빈도 + 상대 피도)',
    q: [
      const TableSpec([['종', '개체 수', '상대 피도 (%)'], ['A', '40', '45'], ['B', '30', '35'], ['C', '30', '20']], colFlex: [2, 3, 4]),
      const BarSpec([BarItem('A', 50, color: kGreen), BarItem('B', 30, color: kGreen), BarItem('C', 20, color: kGreen)], yMax: 60, yStep: 10, yTitle: '상대 빈도 (%)'),
    ],
    sol: [
      const TableSpec([['종', '상대 밀도', '상대 빈도', '상대 피도'], ['A', '40', '50', '45'], ['B', '30', '30', '35'], ['C', '30', '20', '20']], colFlex: [2, 3, 3, 3], hiRows: {1: kGreen}),
      const BarSpec([BarItem('A', 50, color: kOrange), BarItem('B', 30, color: kGreen), BarItem('C', 20, color: kGreen)], yMax: 60, yStep: 10, yTitle: '상대 빈도 (%)', hi: {0}),
    ],
    choices: const ['105', '115', '125', '135', '145'],
    answer: 3,
    bubble: '개체 수를 **상대 밀도(%)** 로 바꾼 뒤, 막대에서 상대 빈도를 읽어 세 값을 더해요.',
    steps: ['A 상대 밀도 = 40 ÷ 100 × 100 = 40', 'A 상대 빈도 = 50, 상대 피도 = 45', '중요치 = 40 + 50 + 45 = **135**  → 정답'],
    trap: '상대 빈도는 **막대**에만 있어요. 표만 보고 두 값만 더하면 85 가 돼요.',
  ),
];
