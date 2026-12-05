/// 중사1-06 자연재해와 인간 생활 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:dz_chain:이름,보일칸수` · `ext:dz_contrast:이름` · `ext:dz_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms106Chains = <String, CausalChainSpec>{
  'summer': CausalChainSpec(title: '여름에 비가 몰리는 까닭', nodes: [
    CausalNode(CausalRole.cause, '덥고 습한 남동 계절풍', detail: '여름에는 바다에서 수증기를 잔뜩 머금은 바람이 불어와요.'),
    CausalNode(CausalRole.process, '장마 전선이 머묾', detail: '6월 말쯤 찬 공기와 더운 공기가 만나 오랫동안 비를 뿌려요.'),
    CausalNode(CausalRole.process, '집중 호우 · 태풍', detail: '장마 뒤에도 좁은 곳에 큰비가 쏟아지고, 7~9월에는 태풍이 와요.'),
    CausalNode(CausalRole.result, '여름 홍수 · 산사태', detail: '짧은 기간에 많은 비가 내려 하천이 넘치고 산비탈이 무너져요.'),
  ]),
  'city': CausalChainSpec(title: '도시 홍수가 생기는 까닭', nodes: [
    CausalNode(CausalRole.cause, '큰비가 내림', detail: '짧은 시간에 많은 비가 쏟아져요.'),
    CausalNode(CausalRole.process, '포장된 땅', detail: '아스팔트와 콘크리트가 땅을 덮고 있어요.'),
    CausalNode(CausalRole.process, '스며들지 못함', detail: '빗물이 땅속에 머물지 못하고 길과 하수도로 흘러요.'),
    CausalNode(CausalRole.result, '한꺼번에 하천으로', detail: '하천 물이 빠르게 불어나 넘쳐요(도시 홍수).'),
  ]),
  'typhoon': CausalChainSpec(title: '태풍의 탄생부터 피해까지', nodes: [
    CausalNode(CausalRole.cause, '뜨거운 열대 바다', detail: '바닷물이 뜨거워 수증기가 많이 올라가요.'),
    CausalNode(CausalRole.process, '수증기가 힘이 됨', detail: '수증기가 구름이 되며 내놓는 열이 소용돌이를 키워요.'),
    CausalNode(CausalRole.process, '북쪽으로 이동', detail: '북서쪽으로 오다가 편서풍을 만나 북동쪽으로 꺾여요.'),
    CausalNode(CausalRole.result, '강풍 · 호우 · 해일', detail: '7~9월에 우리나라에 바람 · 비 · 바닷물 피해를 줘요.'),
  ]),
  'climate': CausalChainSpec(title: '기후 변화와 극한 날씨', nodes: [
    CausalNode(CausalRole.cause, '지구의 기온 상승', detail: '온실가스가 늘어 지구가 점점 더워져요.'),
    CausalNode(CausalRole.process, '수증기를 더 머금음', detail: '따뜻한 공기는 수증기를 더 많이 담을 수 있어요.'),
    CausalNode(CausalRole.process, '폭염 · 집중 호우 증가', detail: '더운 날이 늘고, 한 번에 쏟아지는 비가 많아져요.'),
    CausalNode(CausalRole.result, '지역마다 대응', detail: '무더위 쉼터 · 그늘막 · 빗물 저류 시설을 늘려요.'),
  ]),
  'cold': CausalChainSpec(title: '한파가 찾아오는 길', nodes: [
    CausalNode(CausalRole.cause, '시베리아의 찬 공기', detail: '겨울에 대륙 북쪽에 아주 찬 공기 덩어리가 커져요.'),
    CausalNode(CausalRole.process, '세력을 넓힘', detail: '그 찬 공기가 남쪽으로 넓게 내려와요.'),
    CausalNode(CausalRole.process, '찬 북서 계절풍', detail: '찬 바람이 강하게 불어 기온이 뚝 떨어져요.'),
    CausalNode(CausalRole.result, '한파 피해', detail: '수도관 동파 · 한랭 질환 · 농작물과 양식장 피해'),
  ]),
  'snow': CausalChainSpec(title: '서해안 폭설의 원인 사슬', nodes: [
    CausalNode(CausalRole.cause, '찬 대륙 공기', detail: '시베리아의 메마르고 찬 공기예요.'),
    CausalNode(CausalRole.process, '북서풍이 서해를 건넘', detail: '상대적으로 따뜻한 바다 위를 지나요.'),
    CausalNode(CausalRole.process, '바다의 수증기 → 눈구름', detail: '바다에서 올라온 수증기가 찬 공기 속에서 눈구름이 돼요.'),
    CausalNode(CausalRole.result, '서해안 · 울릉도 폭설', detail: '바다를 건너 처음 닿는 해안에 많은 눈이 내려요.'),
  ]),
  'dust': CausalChainSpec(title: '황사가 봄에 많은 까닭', nodes: [
    CausalNode(CausalRole.cause, '중국 · 몽골의 메마른 땅', detail: '사막과 메마른 땅에 고운 흙먼지가 많아요.'),
    CausalNode(CausalRole.process, '봄: 녹은 땅 · 강한 바람', detail: '얼었던 땅이 녹아 부서지기 쉽고, 저기압이 센 바람을 일으켜요.'),
    CausalNode(CausalRole.process, '편서풍을 탐', detail: '높이 떠오른 먼지가 서쪽에서 동쪽으로 날아와요.'),
    CausalNode(CausalRole.result, '우리나라 황사', detail: '호흡기 · 눈 질환, 정밀 기계 고장, 비행기 결항'),
  ]),
  'warn': CausalChainSpec(title: '미리 알리면 피해가 줄어드는 까닭', nodes: [
    CausalNode(CausalRole.cause, '기상 특보 · 재난 문자', detail: '국가가 위험을 미리 널리 알려요.'),
    CausalNode(CausalRole.process, '대피할 시간이 생김', detail: '사람들이 위험한 곳을 떠날 시간을 벌어요.'),
    CausalNode(CausalRole.process, '행동 요령대로 움직임', detail: '훈련한 대로 높은 곳 · 넓은 곳 · 실내로 가요.'),
    CausalNode(CausalRole.result, '피해가 줄어듦', detail: '재해는 같아도 다치는 사람과 부서지는 것이 줄어요.'),
  ]),
};

const ms106Contrasts = <String, CausalContrastSpec>{
  'heat_cold': CausalContrastSpec(
    situation: '기온이 평소와 크게 다를 때',
    a: CausalContrastSide(title: '폭염', rows: [
      ('계절', '한여름'),
      ('만드는 공기', '덥고 습한 공기가 오래 머묾'),
      ('몸에 생기는 일', '열사병 같은 온열 질환 · 열대야'),
      ('대처', '한낮 활동 줄이기 · 물 자주 · 무더위 쉼터'),
    ]),
    b: CausalContrastSide(title: '한파', rows: [
      ('계절', '한겨울'),
      ('만드는 공기', '시베리아의 찬 공기 · 찬 북서풍'),
      ('몸에 생기는 일', '저체온증 · 동상 같은 한랭 질환'),
      ('대처', '수도관 보온 · 모자와 장갑 · 외출 줄이기'),
    ]),
    punch: '어떤 공기가 오는지 알면, 몸과 집을 어떻게 지킬지도 보여요.',
  ),
  'escape': CausalContrastSpec(
    situation: '땅이 흔들렸거나 큰 물결이 온다고 할 때',
    a: CausalContrastSide(title: '지진', rows: [
      ('가장 위험한 것', '떨어지고 무너지는 물건'),
      ('흔들리는 동안', '책상 아래에서 머리 보호'),
      ('피할 곳', '건물과 담장에서 먼 넓은 곳'),
      ('가는 길', '엘리베이터 말고 계단'),
    ]),
    b: CausalContrastSide(title: '지진 해일', rows: [
      ('가장 위험한 것', '빠르게 밀려드는 바닷물'),
      ('흔들리는 동안', '경보를 들으면 곧바로 출발'),
      ('피할 곳', '언덕 · 높은 건물 위층(높은 곳)'),
      ('가는 길', '바닷가와 낮은 곳에서 멀리'),
    ]),
    punch: '지진은 「넓은 곳」으로, 지진 해일은 「높은 곳」으로 피해요.',
  ),
};

int _on(List<double> v) => v.where((x) => x >= .5).length;

/// 포장 비율 [p](0~100)과 저류 시설 켬([store])에 따른 「하천으로 한꺼번에 가는 빗물」(%, 경향 그림).
int ms106Runoff(double p, bool store) {
  final r = 10 + (p * .8).round();
  return store ? r - (r * .4).round() : r;
}

final ms106WhatIfs = <String, CausalWhatIfSpec>{
  'pave': CausalWhatIfSpec(
    title: '만약 포장된 땅이 늘어나면?',
    knobs: const [
      CausalKnob(label: '포장된 땅의 비율', min: 0, max: 100, divisions: 10, initial: 20, unit: '%'),
      CausalKnob(label: '빗물 저류 시설', toggle: true),
    ],
    gauges: [
      CausalGauge(label: '하천으로 한꺼번에 가는 빗물', value: (v) => ms106Runoff(v[0], v[1] >= .5).toDouble(), max: 100, format: (d) => '${d.round()}%'),
      CausalGauge(label: '땅에 스며드는 빗물', value: (v) => (100 - ms106Runoff(v[0], false)).toDouble(), max: 100, format: (d) => '${d.round()}%'),
    ],
    caption: (v) {
      final p = v[0].round();
      final store = v[1] >= .5;
      final r = ms106Runoff(v[0], store);
      if (p <= 30) return '포장 $p% → 빗물 대부분이 땅에 스며들어요. 하천은 천천히 불어나요.';
      if (store) return '포장 $p%라도 저류 시설이 빗물을 잠시 모아 두어 하천으로 가는 빗물이 $r%로 줄었어요.';
      return '포장 $p% → 빗물 $r%가 한꺼번에 하천으로 몰려요. 도시 홍수 위험이 커져요.';
    },
    note: '경향을 보여 주는 그림이에요. 실제 값은 비의 세기와 땅에 따라 달라요.',
    goal: (v) => v[0] >= 70 && v[1] >= .5,
  ),
  'prepare': CausalWhatIfSpec(
    title: '만약 대비를 하나씩 갖추면?',
    knobs: const [
      CausalKnob(label: '기상 특보 · 재난 문자', toggle: true),
      CausalKnob(label: '내진 설계 · 튼튼한 시설', toggle: true),
      CausalKnob(label: '대피 훈련 · 행동 요령', toggle: true),
    ],
    gauges: [
      CausalGauge(label: '예상 피해', value: (v) => (3 - _on(v)).toDouble(), max: 3, format: (d) => const ['작음', '조금 큼', '큼', '매우 큼'][d.round()]),
      CausalGauge(label: '대피할 시간', value: (v) => v[0] >= .5 ? 1.0 : 0.0, max: 1, format: (d) => d >= .5 ? '있음' : '거의 없음'),
    ],
    caption: (v) => switch (_on(v)) {
      0 => '아무 대비가 없어요. 갑작스러운 재해에 많은 사람이 다칠 수 있어요.',
      1 => '한 겹의 대비가 생겼어요. 다른 두 겹도 켜 보세요.',
      2 => '두 겹이 생겨 피해가 많이 줄었어요. 남은 한 겹은 무엇일까요?',
      _ => '국가의 알림, 튼튼한 시설, 훈련된 사람이 모두 있어요. 피해가 가장 작아요.',
    },
    note: '경향을 보여 주는 그림이에요. 재해 자체는 막지 못해도 피해는 줄일 수 있어요.',
    goal: (v) => _on(v) == 3,
  ),
};
