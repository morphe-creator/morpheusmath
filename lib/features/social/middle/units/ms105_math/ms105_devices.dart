/// 중사1-05 우리나라의 자연환경과 지역 특성 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:kr_chain:이름,보일칸수` · `ext:kr_contrast:이름` · `ext:kr_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms105Chains = <String, CausalChainSpec>{
  'tilt': CausalChainSpec(title: '기울기가 하천과 평야를 정해요', nodes: [
    CausalNode(CausalRole.cause, '높은 산지가 동쪽에', detail: '태백산맥이 동해안 가까이 남북으로 뻗어 있어요.'),
    CausalNode(CausalRole.process, '땅이 서쪽으로 기울어짐', detail: '동쪽은 높고 서쪽은 낮은 동고서저 지형이에요.'),
    CausalNode(CausalRole.process, '큰 하천은 서해 · 남해로', detail: '한강 · 금강은 서해로, 낙동강은 남해로 길고 완만하게 흘러요.'),
    CausalNode(CausalRole.result, '하류에 넓은 평야', detail: '하천이 날라 온 흙이 쌓여 김포 · 논산 · 나주 · 김해 평야가 생겼어요.'),
  ]),
  'rain': CausalChainSpec(title: '비가 여름에 몰리는 길', nodes: [
    CausalNode(CausalRole.cause, '여름 계절풍', detail: '덥고 습한 바다 공기가 남동 · 남서쪽에서 몰려와요.'),
    CausalNode(CausalRole.process, '장마 전선', detail: '북쪽의 차고 습한 공기와 만나 경계가 생기고, 힘이 비슷해 오래 머물러요.'),
    CausalNode(CausalRole.process, '늦여름 태풍', detail: '열대 바다에서 생긴 태풍이 많은 비와 강한 바람을 몰고 와요.'),
    CausalNode(CausalRole.result, '비의 절반 넘게 여름에', detail: '연 강수량은 평균 약 1,300mm이지만 여름에 몰려 홍수와 봄 가뭄이 생기기도 해요.'),
  ]),
  'jeju': CausalChainSpec(title: '돌과 물이 정한 제주의 생활', nodes: [
    CausalNode(CausalRole.cause, '현무암 땅', detail: '용암이 식은 구멍 많은 돌이라 물이 잘 빠져요.'),
    CausalNode(CausalRole.process, '빗물이 땅속으로', detail: '비가 와도 물이 고이지 않고 스며들어요.'),
    CausalNode(CausalRole.process, '바닷가에서 용천수', detail: '스며든 물이 바닷가에서 다시 솟아나요.'),
    CausalNode(CausalRole.result, '밭농사 · 해안 마을', detail: '논 대신 밭을 일구고, 물을 구하기 쉬운 바닷가에 마을을 이루었어요.'),
  ]),
  'warm': CausalChainSpec(title: '변하는 기후에 맞서는 길', nodes: [
    CausalNode(CausalRole.cause, '평균 기온 상승', detail: '기후 변화로 우리나라의 평균 기온이 오르고 있어요.'),
    CausalNode(CausalRole.process, '폭염 · 열대야 증가', detail: '여름이 길어지고 더운 날과 더운 밤이 늘었어요.'),
    CausalNode(CausalRole.process, '재배지가 북쪽으로', detail: '사과는 강원도로, 남쪽에서는 아열대 작물을 기르기도 해요.'),
    CausalNode(CausalRole.result, '지역마다 대응', detail: '그늘막 · 무더위 쉼터, 알맞은 작물로 바꾸기, 해안 시설 손보기로 대비해요.'),
  ]),
};

const ms105Contrasts = <String, CausalContrastSpec>{
  'coast': CausalContrastSpec(
    situation: '같은 바닷가인데 모습이 다를 때',
    a: CausalContrastSide(title: '동해안', rows: [
      ('땅 모양', '높은 산지가 바다 가까이'),
      ('해안선', '단조로움 · 섬이 적음'),
      ('바다', '깊음'),
      ('대표 지형', '사빈 · 석호(경포호)'),
    ]),
    b: CausalContrastSide(title: '서 · 남해안', rows: [
      ('땅 모양', '낮은 산지와 골짜기가 바다에 잠김'),
      ('해안선', '복잡함 · 섬이 많음(리아스 해안)'),
      ('바다', '얕음 · 서해는 조차가 큼'),
      ('대표 지형', '갯벌 · 다도해'),
    ]),
    punch: '산이 바다 앞에서 곧게 끝나면 단조롭고, 골짜기가 잠기면 복잡해요.',
  ),
  'rock': CausalContrastSpec(
    situation: '둘 다 「굴」이 있는데 만든 힘이 다를 때',
    a: CausalContrastSide(title: '화산 지형', rows: [
      ('만든 힘', '땅속 마그마의 분출'),
      ('돌', '현무암'),
      ('어디', '제주도 · 울릉도 · 독도 · 백두산'),
      ('예', '오름 · 용암동굴 · 주상 절리 · 천지'),
    ]),
    b: CausalContrastSide(title: '석회암 지형', rows: [
      ('만든 힘', '빗물과 지하수가 돌을 녹임'),
      ('돌', '석회암'),
      ('어디', '강원 남부 · 충북 북부'),
      ('예', '단양 고수동굴 · 삼척 환선굴'),
    ]),
    punch: '불이 만든 굴은 용암동굴, 물이 녹인 굴은 석회 동굴이에요.',
  ),
};

/// 갯벌 넓이(경향, 0~100): 바다 깊이([depth] 0 얕음 ~ 100 깊음) · 조차([tide] 0~10m).
int ms105FlatWidth(double depth, double tide) => ((100 - depth) * tide / 10).round().clamp(0, 100);

/// 연교차(어림, ℃): 위도([north] 0 남부 · 1 중부 · 2 북부) · 내륙([inland] 켜면 바다에서 멂).
int ms105Range(double north, bool inland) => 20 + north.round() * 8 + (inland ? 6 : 0);

/// 사과를 기르기 알맞은 곳(평균 기온 오름 [up] 0~3℃): 0 대구 둘레 · 1 충북 · 2 경북 북부 · 3 강원.
String ms105AppleAt(double up) => const ['대구 둘레', '경북 중부', '경북 북부', '강원 산간'][up.round().clamp(0, 3)];

String _flat(double d) => d >= 60 ? '넓음' : (d >= 25 ? '보통' : '좁음');

final ms105WhatIfs = <String, CausalWhatIfSpec>{
  'tide': CausalWhatIfSpec(
    title: '만약 바다 깊이와 조차를 바꾸면?',
    knobs: const [
      CausalKnob(label: '바다 깊이(100 = 아주 깊음)', min: 0, max: 100, divisions: 10, initial: 80),
      CausalKnob(label: '조차(밀물과 썰물의 높이 차)', min: 0, max: 10, divisions: 10, initial: 1, unit: 'm'),
    ],
    gauges: [
      CausalGauge(label: '썰물 때 드러나는 갯벌', value: (v) => ms105FlatWidth(v[0], v[1]).toDouble(), max: 100, format: _flat),
    ],
    caption: (v) {
      final w = ms105FlatWidth(v[0], v[1]);
      if (v[0] >= 60) return '바다가 깊으면 썰물이 되어도 바닥이 거의 드러나지 않아요. 동해가 이래요.';
      if (v[1] < 4) return '바다는 얕지만 조차가 작으면 드러나는 바닥이 좁아요. 조차를 키워 보세요.';
      if (w >= 60) return '얕은 바다 + 큰 조차 → 썰물 때 넓은 갯벌이 드러나요. 서해안이 바로 이래요.';
      return '갯벌이 조금 드러났어요. 바다를 더 얕게, 조차를 더 크게 해 보세요.';
    },
    note: '경향을 보여 주는 장치예요. 실제 갯벌은 하천이 날라 온 고운 흙도 함께 있어야 생겨요.',
    goal: (v) => ms105FlatWidth(v[0], v[1]) >= 60,
  ),
  'range': CausalWhatIfSpec(
    title: '만약 북쪽 · 내륙으로 옮기면?',
    knobs: const [
      CausalKnob(label: '위도(0 남부 · 1 중부 · 2 북부)', min: 0, max: 2, divisions: 2),
      CausalKnob(label: '바다에서 먼 내륙', toggle: true),
    ],
    gauges: [
      CausalGauge(label: '기온의 연교차(어림)', value: (v) => ms105Range(v[0], v[1] >= .5).toDouble(), max: 40, format: (d) => '약 ${d.round()}℃'),
    ],
    caption: (v) {
      final n = v[0].round(), inland = v[1] >= .5, r = ms105Range(v[0], inland);
      if (n == 2 && inland) return '북쪽 + 내륙 → 겨울이 매우 추워 연교차가 약 $r℃로 가장 커요. 중강진이 이래요.';
      if (n == 0 && !inland) return '남쪽 바닷가 → 바다가 겨울을 덜 춥게 해 연교차가 약 $r℃로 작아요.';
      if (inland) return '같은 위도라도 바다에서 멀어지면 겨울이 더 추워 연교차가 커져요(약 $r℃).';
      return '북쪽으로 갈수록 겨울이 추워져 연교차가 커져요(약 $r℃). 내륙으로도 옮겨 보세요.';
    },
    note: '경향을 보여 주는 장치예요. 숫자는 어림한 값이에요.',
    goal: (v) => v[0].round() == 2 && v[1] >= .5,
  ),
  'warm': CausalWhatIfSpec(
    title: '만약 평균 기온이 더 오르면?',
    knobs: const [
      CausalKnob(label: '평균 기온이 오른 만큼', min: 0, max: 3, divisions: 3, unit: '℃'),
    ],
    gauges: [
      CausalGauge(label: '폭염 일수(경향)', value: (v) => 10 + v[0] * 10, max: 40, format: (d) => '해마다 약 ${d.round()}일'),
    ],
    caption: (v) {
      final up = v[0].round();
      if (up == 0) return '지금 기준이에요. 사과는 서늘한 ${ms105AppleAt(v[0])}에서 잘 자라요.';
      return '평균 기온 +$up℃ → 사과가 잘 자라는 곳이 ${ms105AppleAt(v[0])} 쪽으로 올라가고, 폭염 날이 늘어요.';
    },
    note: '경향을 보여 주는 장치예요. 실제 재배지와 폭염 일수는 해마다 달라요.',
    goal: (v) => v[0].round() >= 2,
  ),
};
