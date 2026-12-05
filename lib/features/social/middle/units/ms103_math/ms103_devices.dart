/// 중사1-03 온대·냉대·한대·고산 기후와 주민 생활 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:tm_chain:이름,보일칸수` · `ext:tm_contrast:이름` · `ext:tm_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms103Chains = <String, CausalChainSpec>{
  'west': CausalChainSpec(title: '서부 유럽 겨울이 온화한 길', nodes: [
    CausalNode(CausalRole.cause, '난류가 데운 대서양', detail: '따뜻한 해류가 흘러 겨울에도 바다가 쉽게 식지 않아요.'),
    CausalNode(CausalRole.process, '편서풍이 바다 열을 실어 옴', detail: '일 년 내내 서쪽 바다에서 바람이 불어와요.'),
    CausalNode(CausalRole.process, '겨울 온화 · 여름 서늘', detail: '바다는 천천히 데워지고 식어 기온 변화가 작아요. 연교차가 작아요.'),
    CausalNode(CausalRole.result, '혼합 농업 · 낙농업', detail: '비가 고르고 서늘해 풀과 곡물이 잘 자라 가축을 함께 길러요.'),
  ]),
  'med': CausalChainSpec(title: '지중해의 여름이 메마른 길', nodes: [
    CausalNode(CausalRole.cause, '해가 북쪽으로 올라감', detail: '여름에는 해가 머리 위에 오는 곳이 북쪽으로 옮겨 가요.'),
    CausalNode(CausalRole.process, '메마른 고기압이 올라와 덮음', detail: '공기가 내려오는 아열대 고압대가 지중해까지 올라와요.'),
    CausalNode(CausalRole.process, '여름 내내 맑고 비가 없음', detail: '겨울에는 고기압이 물러나 편서풍이 비를 가져와요.'),
    CausalNode(CausalRole.result, '올리브 · 포도 · 흰 벽', detail: '여름 가뭄을 견디는 나무 작물과 햇빛을 튕기는 흰 벽이 생겼어요.'),
  ]),
  'arctic': CausalChainSpec(title: '북극 얼음이 줄면 생기는 일', nodes: [
    CausalNode(CausalRole.cause, '지구 온난화', detail: '온실가스가 늘어 북극의 기온이 빠르게 올라요.'),
    CausalNode(CausalRole.process, '여름 바다 얼음 감소', detail: '여름에 바다를 덮던 얼음이 줄어들어요.'),
    CausalNode(CausalRole.process, '북극 항로 · 자원 개발', detail: '아시아와 유럽 사이 뱃길이 짧아지고 석유 · 천연가스 개발이 쉬워져요.'),
    CausalNode(CausalRole.result, '개발과 보호가 부딪침', detail: '생태계와 원주민의 생활을 지키려는 쪽과 의견이 맞서요.'),
  ]),
  'westwhy': CausalChainSpec(title: '편서풍이 서쪽에서 부는 까닭', nodes: [
    CausalNode(CausalRole.cause, '적도는 따뜻 · 극은 차가움', detail: '햇빛을 받는 양이 위도마다 달라 공기의 온도가 달라요.'),
    CausalNode(CausalRole.process, '공기가 움직여 바람이 생김', detail: '따뜻한 공기와 찬 공기 사이에서 공기가 움직여요.'),
    CausalNode(CausalRole.process, '지구가 서 → 동으로 돎', detail: '돌고 있는 땅 위에서 움직이는 공기는 옆으로 휘어요.'),
    CausalNode(CausalRole.result, '중위도에 서쪽에서 부는 바람', detail: '위도 30~60도에서 일 년 내내 서쪽에서 동쪽으로 불어요.'),
  ]),
};

const ms103Contrasts = <String, CausalContrastSpec>{
  'house': CausalContrastSpec(
    situation: '둘 다 바닥을 띄운 집',
    a: CausalContrastSide(title: '열대 우림 고상 가옥', rows: [
      ('땅', '늘 축축하고 벌레가 많음'),
      ('띄운 까닭', '습기와 해충을 피하고 바람이 통하게'),
      ('막는 것', '땅에서 올라오는 습기'),
    ]),
    b: CausalContrastSide(title: '시베리아 기둥 위 건물', rows: [
      ('땅', '일 년 내내 얼어 있음'),
      ('띄운 까닭', '건물의 열이 언 땅을 녹이지 않게'),
      ('막는 것', '건물에서 내려가는 열'),
    ]),
    punch: '모양은 같아도 막는 방향이 반대예요. 집 모양보다 그 땅의 까닭을 봐요.',
  ),
  'eu': CausalContrastSpec(
    situation: '프랑스에서 독일로 넘어갈 때',
    a: CausalContrastSide(title: '통합 전', rows: [
      ('국경', '여권 검사 · 짐 검사'),
      ('돈', '프랑과 마르크를 바꿔야 함'),
      ('일자리', '다른 나라에서 일하기 어려움'),
    ]),
    b: CausalContrastSide(title: '유럽 연합 뒤', rows: [
      ('국경', '검사 없이 지나감'),
      ('돈', '같은 유로를 씀'),
      ('일자리', '회원국 어디서나 일할 수 있음'),
    ]),
    punch: '하나로 묶이면 오가기 쉬워지지만, 나라 사이 갈등이 생기면 브렉시트처럼 떠나기도 해요.',
  ),
};

/// 적도 바닷가(해발 0m) 27도에서 [h]m 올라갔을 때의 어림 기온(100m마다 0.6도). 500m 단위면 깔끔한 정수.
double ms103TempAt(double h) => 27 - h * 6 / 1000;

final ms103WhatIfs = <String, CausalWhatIfSpec>{
  'alt': CausalWhatIfSpec(
    title: '만약 적도에서 산을 오르면?',
    knobs: const [
      CausalKnob(label: '해발 고도', min: 0, max: 4000, divisions: 8, unit: 'm'),
    ],
    gauges: [
      CausalGauge(label: '어림 기온', value: (v) => ms103TempAt(v[0]).clamp(0, 30).toDouble(), max: 30, format: (d) => '${d.round()}도'),
    ],
    caption: (v) {
      final h = v[0].round(), t = ms103TempAt(v[0]).round();
      if (h == 0) return '적도 바닷가는 $t도로 덥고 습해요. 손잡이로 산을 올라가 보세요.';
      if (t >= 12 && t <= 18) return '해발 ${h}m는 $t도예요. 일 년 내내 봄 같은 고산 기후라 도시가 생겨요.';
      if (t > 18) return '해발 ${h}m는 $t도예요. 아직 더워요. 조금 더 올라가 봐요.';
      return '해발 ${h}m는 $t도예요. 너무 추워 사람이 살기 어려워져요.';
    },
    note: '100m마다 0.6도 내려가는 어림 규칙이에요. 실제 기온은 날씨에 따라 조금씩 달라요.',
    goal: (v) {
      final t = ms103TempAt(v[0]);
      return t >= 12 && t <= 18;
    },
  ),
};
