// 과학 3 · (17) 날씨와 기후변화 (9과17-01~04) — 순수 데이터
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g3u17_math/g3u17_math.dart';

const _atm = StudyImage('assets/images/mid_science/v2/msci_g3u17_atmos.webp', '땅 위 구름과 비행기, 높이 올라간 기구, 유성과 오로라가 보이는 높은 하늘');
const _cld = StudyImage('assets/images/mid_science/v2/msci_g3u17_cloud.webp', '물방울 맺힌 차가운 컵, 산비탈을 오르며 생기는 구름, 비구름');
const _hi = Color(0xFF0E96A3);

// Step 1: 기온에 따른 포화 수증기량 (공기 1 kg, 어림값)
const _temps = [10, 15, 20, 25, 30];
const _sat = [8, 10, 15, 20, 27];
TableSpec _satTable({bool hi = false}) => TableSpec([
      ['기온 (°C)', for (final t in _temps) '$t'],
      ['포화 수증기량 (g)', for (final s in _sat) '$s'],
    ], hiRows: hi ? {1: _hi} : const {}, caption: '공기 1 kg이 최대로 품을 수 있는 수증기량 (어림값)');

// Step 2: 상승하는 공기 덩어리의 온도 (구름 생기기 전 100 m마다 1 °C, 생긴 뒤 100 m마다 0.5 °C 하강)
GraphSpec _riseGraph(int t0, int td, {bool mark = false}) {
  final base = (t0 - td) * 100;
  final top = td - (2000 - base) ~/ 200;
  return GraphSpec(
    tMax: 2000,
    vMax: 30,
    tStep: 200,
    vStep: 2,
    xTitle: '높이 (m)',
    yTitle: '온도 (°C)',
    shapes: [
      GLine([(0, t0.toDouble()), (base.toDouble(), td.toDouble()), (2000, top.toDouble())], const Color(0xFF0E96A3)),
      GLine([(0, td.toDouble()), (base.toDouble(), td.toDouble())], const Color(0xFF2F6FDE)),
      GDots([(0, t0.toDouble()), (base.toDouble(), td.toDouble()), (2000, top.toDouble())], const Color(0xFF086A73)),
      if (mark) GLine([(base.toDouble(), 0), (base.toDouble(), td.toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
    ],
    labels: mark ? [GLabel(base.toDouble(), td.toDouble(), '구름 시작 $base m', color: const Color(0xFFD9262B), anchor: Alignment.bottomLeft)] : const [],
    caption: '청록색 선: 공기 덩어리의 온도 · 파란색 선: 이슬점 (구름 생기기 전 일정하다고 가정)',
  );
}

// Step 3: 지구에 들어온 태양 복사 에너지 100의 행방 (복사 평형)
BarSpec _radBars({Set<int> hi = const {}}) => BarSpec(
      const [BarItem('우주로 반사', 30), BarItem('대기가 흡수', 20), BarItem('지표가 흡수', 50)],
      yMax: 60,
      yStep: 10,
      yTitle: '태양 복사 에너지 100 중 (%)',
      hi: hi,
      caption: '지구에 들어오는 태양 복사 에너지의 행방 (어림값)',
    );

double _satAt(double t) => 3.8 * math.exp(0.067 * t);

final g3u17 = UnitSpec(
  area: SciArea.earth,
  badge: '중과 (17)',
  book: '과학 3',
  title: '날씨와 기후변화',
  standards: const ['9과17-01', '9과17-02', '9과17-03', '9과17-04'],
  study: const [
    StudyScreen(image: _cld, tag: StudyTag.example, headline: '차가운 컵 표면에 물방울이 맺혀요', steps: [
      '여름에 얼음물 컵을 꺼내 두면 컵 바깥쪽에 물방울이 송골송골 맺혀요.',
      '산비탈을 따라 공기가 올라가면 산꼭대기에 구름이 생겨요.',
      '공기 속 보이지 않는 수증기에 무슨 일이 생긴 걸까요?',
    ]),
    StudyScreen(image: _atm, tag: StudyTag.term, headline: '**대기권**의 4개 층과 **복사 평형**', steps: [
      '높이에 따른 기온 변화로 **대류권 · 성층권 · 중간권 · 열권**으로 나눠요.',
      '대류권은 기상 현상이 일어나고, 성층권의 오존층은 자외선을 흡수해요.',
      '**복사 평형**: 지구가 흡수한 태양 에너지만큼 지구 복사로 방출해 평균 기온이 일정해요.',
      '온실 기체가 늘면 지표로 되돌아오는 에너지가 많아져 **지구 온난화**가 일어나요.',
    ], terms: ['대기권', '복사 평형', '온실 효과', '지구 온난화']),
    StudyScreen(image: _atm, tag: StudyTag.principle, headline: '**대기 대순환**과 위도별 바람', steps: [
      '적도는 에너지가 남고 극은 모자라 대기가 순환하며 열을 고르게 나눠요.',
      '북반구 지상 바람: 적도 ~ 30° **무역풍**, 30° ~ 60° **편서풍**, 60° ~ 극 **극동풍**',
      '우리나라는 편서풍 지역이라 날씨가 대체로 서쪽에서 동쪽으로 옮겨 가요.',
    ], terms: ['대기 대순환', '무역풍', '편서풍', '극동풍']),
    StudyScreen(image: _cld, tag: StudyTag.principle, headline: '**상대습도**와 구름의 생성', steps: [
      '**포화 수증기량**: 공기가 최대로 품을 수 있는 수증기량 — 기온이 높을수록 커요.',
      '**상대습도**(%) = 실제 수증기량 ÷ 포화 수증기량 × 100, **이슬점**은 포화되는 온도',
      '공기가 상승하면 **단열 팽창**으로 온도가 내려가고, 이슬점에 이르면 응결해 구름이 생겨요.',
      '구름 속 물방울 · 얼음 알갱이가 커져 떨어지면 비나 눈이 돼요 (빙정설 · 병합설).',
    ], terms: ['포화 수증기량', '상대습도', '이슬점', '단열 팽창']),
    StudyScreen(image: _cld, tag: StudyTag.term, headline: '**기압**, **기단**, **전선**과 일기도', steps: [
      '**고기압**: 하강 기류로 맑음 · **저기압**: 상승 기류로 구름 · 비',
      '**기단**: 성질이 비슷한 큰 공기 덩어리 · **전선**: 성질이 다른 기단의 경계',
      '한랭 전선은 좁은 지역에 소나기, 온난 전선은 넓은 지역에 이슬비가 내려요.',
    ], terms: ['고기압', '저기압', '기단', '전선']),
  ],
  dialogue: const [
    DialogueTurn(image: _cld, ask: '차가운 컵 표면에 물방울이 맺히는 까닭은?', choices: ['공기 중 수증기가 응결해서', '컵 속 물이 새어 나와서', '얼음이 녹아 넘쳐서'], correct: 0,
        hints: {1: '컵은 새지 않아요. 바깥쪽에만 맺혀요.', 2: '컵 안쪽이 아니라 바깥쪽에 맺혔어요.'}, right: '맞아요! 컵 주변 공기가 이슬점 아래로 식어 수증기가 **응결**했어요.'),
    DialogueTurn(image: _atm, ask: '오존층이 있어 자외선을 흡수하는 층은?', choices: ['대류권', '성층권', '열권'], correct: 1,
        hints: {0: '대류권은 기상 현상이 일어나는 층이에요.', 2: '열권은 오로라가 나타나는 층이에요.'}, right: '정답! **성층권**의 오존층이 자외선을 흡수해 위로 갈수록 기온이 올라가요.'),
    DialogueTurn(image: _atm, ask: '우리나라 상공에서 부는 대기 대순환 바람은?', choices: ['무역풍', '편서풍', '극동풍'], correct: 1,
        hints: {0: '무역풍은 적도 ~ 30° 사이에서 불어요.', 2: '극동풍은 60° ~ 극 사이에서 불어요.'}, right: '맞아요! 위도 30° ~ 60°인 우리나라는 **편서풍**이 불어요.'),
    DialogueTurn(image: _cld, ask: '상승하는 공기의 온도가 내려가는 까닭은?', choices: ['단열 팽창', '단열 압축', '복사 평형'], correct: 0,
        hints: {1: '압축되면 오히려 온도가 올라가요.', 2: '복사 평형은 지구 전체의 에너지 균형이에요.'}, right: '정답! 위로 갈수록 기압이 낮아 공기가 **팽창**하며 식어요.'),
    DialogueTurn(image: _cld, ask: '저기압 중심의 날씨는?', choices: ['맑아요', '흐리거나 비가 와요'], correct: 1,
        hints: {0: '저기압 중심에서는 공기가 올라가요.'}, right: '맞아요! **상승 기류**로 구름이 생겨 흐리거나 비가 와요.'),
  ],
  steps: [
    StepSpec(
      title: '포화 수증기량과 상대습도',
      kind: '표 자료 · 상대습도 · 이슬점',
      icon: Icons.table_chart_rounded,
      hint: '상대습도 = 실제 수증기량 ÷ 포화 수증기량 × 100, 이슬점은 실제 수증기량이 포화 수증기량과 같아지는 온도',
      talks: [
        DataTalk(
          lead: '표는 기온마다 공기 1 kg이 최대로 품을 수 있는 수증기량이에요. 기온이 오를수록 커지니, 같은 수증기를 품어도 **따뜻한 공기일수록 덜 축축하게** 느껴져요.',
          materials: [_satTable()],
          ask: '기온 25 °C인 공기 1 kg에 수증기가 10 g 있다면 상대습도는?',
          choices: const ['10 %', '50 %', '100 %'],
          correct: 1,
          hints: const {0: '10은 수증기량(g)이에요. 비율로 바꿔요.', 2: '25 °C에서는 20 g까지 품을 수 있어요.'},
          explain: '10 ÷ 20 × 100 = **50 %**',
          keyPoint: '상대습도 = 실제 수증기량 ÷ 포화 수증기량 × 100',
        ),
        DataTalk(
          lead: '공기를 식히면 포화 수증기량이 줄어요. 실제 수증기량과 같아지는 온도가 **이슬점**이고, 더 식으면 넘친 만큼 물방울로 응결해요.',
          materials: [_satTable(hi: true)],
          ask: '이 공기(수증기 10 g)의 이슬점은?',
          choices: const ['10 °C', '15 °C', '25 °C'],
          correct: 1,
          hints: const {0: '10 °C에서는 8 g까지만 품을 수 있어 이미 응결이 일어나요.', 2: '25 °C는 지금 기온이에요.'},
          explain: '포화 수증기량이 10 g인 **15 °C**에서 포화 — 컵 표면 온도가 이보다 낮으면 물방울이 맺혀요.',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('t', [0, 1, 2, 3, 4]), ParamRange('v', [6, 8, 10, 12, 15]), ParamRange('q', [0, 1, 2])],
        defaults: const {'t': 3, 'v': 10, 'q': 0},
        valid: (p) {
          final s = _sat[p['t']!], v = p['v']!;
          return switch (p['q']!) {
            0 => v < s && v * 100 % s == 0,
            1 => v < s && _sat.contains(v),
            _ => v > 8 && v < s,
          };
        },
        build: (p) {
          final t = p['t']!, v = p['v']!, q = p['q']!, s = _sat[t];
          final rh = v * 100 ~/ s;
          final dew = _temps[_sat.indexOf(v).clamp(0, 4)];
          final num ans = switch (q) { 0 => rh, 1 => dew, _ => v - 8 };
          return PracticeInstance(
            stem: switch (q) {
              0 => '표는 기온에 따른 포화 수증기량이다. 기온 **${_temps[t]} °C**인 공기 1 kg에 수증기가 **$v g** 들어 있을 때 상대습도는 몇 %인가?',
              1 => '표는 기온에 따른 포화 수증기량이다. 기온 **${_temps[t]} °C**인 공기 1 kg에 수증기가 **$v g** 들어 있을 때 이 공기의 이슬점은 몇 °C인가?',
              _ => '표는 기온에 따른 포화 수증기량이다. 기온 **${_temps[t]} °C**, 수증기 **$v g**인 공기 1 kg을 **10 °C**로 식히면 몇 g의 수증기가 응결하는가?',
            },
            questionMaterials: [_satTable()],
            solutionMaterials: [_satTable(hi: true)],
            correct: ans,
            distractors: switch (q) {
              0 => [100 - rh, v, rh + 10, rh - 10].where((x) => x > 0 && x <= 100).toList(),
              1 => [_temps[t], 30, 10],
              _ => [v, 8, s - v],
            },
            fillStep: q == 0 ? 5 : (q == 1 ? 5 : 1),
            unit: switch (q) { 0 => '%', 1 => '°C', _ => 'g' },
            solution: switch (q) {
              0 => [SolStep('${_temps[t]} °C의 포화 수증기량: **$s g**'), SolStep('$v ÷ $s × 100 = **$rh %**')],
              1 => [SolStep('실제 수증기량 $v g = 포화 수증기량이 되는 기온을 찾아요.'), SolStep('표에서 포화 수증기량이 $v g인 기온 → **$dew °C**')],
              _ => [const SolStep('10 °C의 포화 수증기량: 8 g'), SolStep('넘치는 양: $v − 8 = **${v - 8} g** 응결')],
            },
            trap: switch (q) {
              0 => '수증기량(g)을 그대로 %로 쓰지 말고, 포화 수증기량으로 나눠요.',
              1 => '이슬점은 지금 기온이 아니에요. 수증기량이 포화 수증기량과 **같아지는** 온도예요.',
              _ => '식힌 뒤 남을 수 있는 양(8 g)이 아니라 **넘친 양**을 물었어요.',
            },
          );
        },
      ),
    ),
    StepSpec(
      title: '상승하는 공기와 구름',
      kind: '선그래프 · 단열 팽창',
      icon: Icons.show_chart_rounded,
      hint: '공기 덩어리의 온도가 이슬점과 만나는 높이에서 구름이 생기기 시작해요.',
      talks: [
        DataTalk(
          lead: '공기 덩어리가 올라가면 주위 기압이 낮아져 부풀며(단열 팽창) 식어요. 구름이 생기기 전에는 100 m마다 약 1 °C씩 내려가요. 청록색 선의 기울기가 바로 그 모습이에요.',
          materials: [_riseGraph(24, 16)],
          ask: '지표에서 24 °C인 공기가 400 m 올라가면 온도는?',
          choices: const ['16 °C', '20 °C', '24 °C'],
          correct: 1,
          hints: const {0: '16 °C는 800 m 높이에서의 온도예요.', 2: '올라가면 식어요.'},
          explain: '400 m ÷ 100 m = 4 → 24 − 4 = **20 °C**',
        ),
        DataTalk(
          lead: '공기 덩어리의 온도가 이슬점까지 내려가면 수증기가 응결해 **구름**이 생겨요. 이때부터는 응결하며 열이 나와 100 m마다 약 0.5 °C로 천천히 식어요.',
          materials: [_riseGraph(24, 16, mark: true)],
          ask: '구름이 생기기 시작하는 높이는?',
          choices: const ['400 m', '800 m', '2000 m'],
          correct: 1,
          hints: const {0: '400 m에서는 아직 이슬점(16 °C)보다 따뜻해요.', 2: '그래프의 끝 높이예요.'},
          explain: '24 − 16 = 8 °C를 식으려면 8 × 100 = **800 m** — 선이 꺾이는 곳이에요.',
          keyPoint: '구름 생기는 높이 = (기온 − 이슬점) × 100 m',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('t0', [20, 24, 28]), ParamRange('td', [8, 12, 16, 20, 24]), ParamRange('q', [0, 1])],
        defaults: const {'t0': 24, 'td': 16, 'q': 0},
        valid: (p) {
          final d = p['t0']! - p['td']!;
          return d >= 4 && d <= 16;
        },
        build: (p) {
          final t0 = p['t0']!, td = p['td']!, q = p['q']!;
          final base = (t0 - td) * 100, top = td - (2000 - base) ~/ 200;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 지표에서 기온 $t0 °C, 이슬점 $td °C인 공기 덩어리가 상승할 때의 온도이다. 구름이 생기기 시작하는 높이는 몇 m인가?'
                : '그래프는 지표에서 기온 $t0 °C, 이슬점 $td °C인 공기 덩어리가 상승할 때의 온도이다. 이 공기 덩어리가 **2000 m**까지 올라갔을 때의 온도는 몇 °C인가?',
            questionMaterials: [_riseGraph(t0, td)],
            solutionMaterials: [_riseGraph(t0, td, mark: true)],
            correct: q == 0 ? base : top,
            distractors: q == 0 ? [base + 200, base - 200, 2000] : [t0 - 20, td, top + 2, top - 2],
            fillStep: q == 0 ? 200 : 1,
            unit: q == 0 ? 'm' : '°C',
            solution: [
              SolStep('구름 전: 100 m마다 1 °C ↓ → ($t0 − $td) × 100 = **$base m**에서 구름 시작'),
              if (q == 1) SolStep('그 위 ${2000 - base} m는 100 m마다 0.5 °C ↓ → $td − ${(2000 - base) ~/ 200} = **$top °C**'),
            ],
            trap: q == 0 ? '이슬점 값을 높이로 착각하지 않기 — 온도 차를 100 m 단위로 바꿔요.' : '구름이 생긴 뒤에는 천천히 식어요. 끝까지 100 m마다 1 °C로 계산하지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '복사 평형과 지구의 에너지',
      kind: '막대그래프 · 복사 평형',
      icon: Icons.bar_chart_rounded,
      hint: '지구가 흡수한 에너지 = 지구가 방출하는 에너지 (복사 평형)',
      talks: [
        DataTalk(
          lead: '지구에 들어온 태양 복사 에너지를 100으로 보면, 일부는 구름 · 지표에서 우주로 반사되고 나머지는 대기와 지표가 흡수해요. 막대 셋을 더하면 100이에요.',
          materials: [_radBars()],
          ask: '지구(대기 + 지표)가 흡수하는 에너지는 100 중 얼마일까요?',
          choices: const ['30 %', '50 %', '70 %'],
          correct: 2,
          hints: const {0: '30은 반사되어 우주로 돌아가는 양이에요.', 1: '대기가 흡수한 20도 더해요.'},
          explain: '20 + 50 = **70 %** — 나머지 30 %는 반사돼요.',
        ),
        DataTalk(
          lead: '지구는 흡수한 만큼 지구 복사 에너지로 우주에 내보내 **복사 평형**을 이뤄요. 그래서 지구 평균 기온이 거의 일정하게 유지돼요.',
          materials: [_radBars(hi: {1, 2})],
          ask: '복사 평형 상태라면 지구가 우주로 방출하는 지구 복사 에너지는 100 중 얼마일까요?',
          choices: const ['30 %', '70 %', '100 %'],
          correct: 1,
          hints: const {0: '반사된 양이 아니라 흡수한 양만큼 방출해요.', 2: '반사된 30 %는 흡수되지 않았어요.'},
          explain: '흡수 70 % = 방출 **70 %**. 온실 기체가 늘면 이 균형이 깨지며 기온이 올라가요.',
          keyPoint: '복사 평형: 흡수한 에너지 = 방출하는 에너지',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 그래프 해석',
        params: const [ParamRange('e', [200, 300, 400, 500, 600]), ParamRange('q', [0, 1, 2])],
        defaults: const {'e': 400, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final e = p['e']!, q = p['q']!;
          final ab = e * 7 ~/ 10, re = e * 3 ~/ 10, gr = e ~/ 2;
          return PracticeInstance(
            stem: switch (q) {
              0 => '그래프는 태양 복사 에너지의 행방이다. 지구에 태양 복사 에너지가 **$e**만큼 들어올 때 대기와 지표가 흡수하는 에너지는 모두 얼마인가?',
              1 => '그래프는 태양 복사 에너지의 행방이다. 태양 복사 에너지가 **$e**만큼 들어오고 지구가 복사 평형 상태일 때, 지구가 우주로 방출하는 지구 복사 에너지는 얼마인가?',
              _ => '그래프는 태양 복사 에너지의 행방이다. 지구에 태양 복사 에너지가 **$e**만큼 들어올 때 우주로 반사되는 에너지는 얼마인가?',
            },
            questionMaterials: [_radBars()],
            solutionMaterials: [_radBars(hi: q == 2 ? {0} : {1, 2})],
            correct: q == 2 ? re : ab,
            distractors: q == 2 ? [ab, gr, e] : [gr, re, e],
            fillStep: e ~/ 10,
            unit: '',
            solution: [
              if (q == 2) SolStep('반사 30 % → $e × 30 ÷ 100 = **$re**') else SolStep('흡수 = 대기 20 % + 지표 50 % = 70 % → $e × 70 ÷ 100 = **$ab**'),
              if (q == 1) const SolStep('복사 평형이면 흡수한 만큼 방출 → 흡수량과 같아요.'),
            ],
            trap: q == 1 ? '들어온 에너지 전체를 방출하는 게 아니에요 — 반사된 양은 처음부터 흡수되지 않았어요.' : '막대 하나만 읽지 말고 필요한 막대를 모두 더해요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '상대습도 실험실',
      guide: '수증기 10 g을 품은 공기 1 kg의 기온을 바꿔 봐요. 기온이 내려가면 상대습도는 어떻게 될까요?',
      varLabel: '기온',
      unit: '°C',
      min: 5,
      max: 35,
      step: 1,
      zones: const [
        LabZone('포화 · 응결', 5, 15, Color(0xFF8FB8F0), '포화 수증기량이 10 g보다 작아 넘친 수증기가 물방울로 응결해요 (이슬 · 안개).'),
        LabZone('습함', 15, 20, Color(0xFFB4D3F2), '이슬점 바로 위 — 상대습도가 높아 눅눅해요.'),
        LabZone('쾌적', 20, 28, Color(0xFFCFE6D8), '상대습도 40 ~ 70 %로 쾌적해요.'),
        LabZone('건조', 28, 35.01, Color(0xFFF2DDB0), '포화 수증기량이 커서 상대습도가 낮아요. 빨래가 잘 말라요.'),
      ],
      readouts: [
        LabReadout('상대습도', '%', (x) => math.min(100, 1000 / _satAt(x)), 100),
        LabReadout('포화 수증기량', 'g', _satAt, 40),
      ],
      missions: [
        LabMission('상대습도 100 %가 되는 가장 높은 기온 찾기', (x, s) => x.round() == 14),
        LabMission('상대습도 약 50 % 만들기', (x, s) => x.round() == 25),
        LabMission('네 구간 모두 확인하기', (x, s) => s.length >= 4),
      ],
    ),
    const SortSpec(
      title: '고기압 · 저기압 분류 놀이',
      guide: '날씨 특징 카드를 골라 고기압과 저기압 중 어디에 해당하는지 나눠 봐요!',
      bins: ['고기압', '저기압'],
      items: [
        SortItem('하강 기류', 0, '중심에서 공기가 내려와요.'),
        SortItem('맑은 날씨', 0, '구름이 생기기 어려워요.'),
        SortItem('바람이 불어 나감', 0, '중심에서 바깥으로 불어 나가요.'),
        SortItem('건조함', 0, '내려오는 공기는 데워져 건조해요.'),
        SortItem('상승 기류', 1, '중심에서 공기가 올라가요.'),
        SortItem('구름 · 비', 1, '올라간 공기가 식어 구름이 생겨요.'),
        SortItem('바람이 불어 듦', 1, '바깥에서 중심으로 불어 들어와요.'),
        SortItem('태풍', 1, '열대 바다에서 생긴 강한 저기압이에요.'),
      ],
    ),
  ],
  deepTitle: '지구과학 맛보기 · 태풍의 에너지',
  deep: const [
    DeepScreen(
      image: _cld,
      headline: '고등 **지구과학**에서는 대기와 해양의 상호작용으로 태풍과 기후변화를 배워요.',
      cards: [
        ('태풍의 에너지원', '따뜻한 바다에서 증발한 수증기가 응결하며 내놓는 **숨은열**이 태풍을 키워요.'),
        ('기후변화', '해수면 온도가 오르면 더 강한 태풍이 생길 수 있어 기후 감시가 중요해요.'),
      ],
      ask: '태풍이 육지에 상륙하면 약해지는 까닭은?',
      choices: ['수증기 공급이 줄어서', '햇빛이 강해져서', '기압이 높아져서'],
      correct: 0,
      answerNote: '맞아요! 에너지원인 **수증기**가 줄고 지면 마찰도 커져 약해져요.',
    ),
  ],
  mathStyle: g3u17MathStyle,
);
