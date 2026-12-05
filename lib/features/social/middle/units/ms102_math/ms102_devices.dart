/// 중사1-02 열대·건조 기후와 주민 생활 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:tr_chain:이름,보일칸수` · `ext:tr_contrast:이름` · `ext:tr_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms102Chains = <String, CausalChainSpec>{
  'rain': CausalChainSpec(title: '열대 우림에 스콜이 내리는 길', nodes: [
    CausalNode(CausalRole.cause, '적도의 강한 햇빛', detail: '햇빛을 거의 수직으로 받아 땅과 공기가 뜨겁게 데워져요.'),
    CausalNode(CausalRole.process, '데워진 공기가 올라감', detail: '데워진 습한 공기는 가벼워져 위로 올라가요.'),
    CausalNode(CausalRole.process, '식으며 구름 · 스콜', detail: '높이 올라간 공기가 식으면서 구름이 되고, 오후에 세찬 소나기가 쏟아져요.'),
    CausalNode(CausalRole.result, '일 년 내내 덥고 비가 많음', detail: '그래서 바닥을 띄운 고상 가옥과 가파른 지붕을 지어요.'),
  ]),
  'forest': CausalChainSpec(title: '열대림이 줄면 생기는 일', nodes: [
    CausalNode(CausalRole.cause, '목장 · 농경지 개발과 벌목', detail: '숲을 베고 태워 목장과 콩밭, 기름야자 농장을 만들어요.'),
    CausalNode(CausalRole.process, '숲이 줄어듦', detail: '숲에 살던 많은 생물이 살 곳을 잃어요.'),
    CausalNode(CausalRole.process, '이산화 탄소 흡수 감소', detail: '나무가 광합성으로 빨아들이던 이산화 탄소가 공기 중에 더 남고, 태울 때는 더 내뿜어요.'),
    CausalNode(CausalRole.result, '지구 온난화가 심해짐', detail: '먼 숲의 변화가 우리나라 날씨에도 이어져요.'),
  ]),
  'life': CausalChainSpec(title: '위치로 생활을 추론하는 길', nodes: [
    CausalNode(CausalRole.cause, '위도', detail: '적도에서 얼마나 떨어져 있는지예요.'),
    CausalNode(CausalRole.process, '비구름 띠가 머무는 기간', detail: '적도는 일 년 내내, 조금 떨어지면 반년, 더 떨어지면 거의 오지 않아요.'),
    CausalNode(CausalRole.process, '기후', detail: '열대 우림 → 사바나 → 사막 순서로 바뀌어요.'),
    CausalNode(CausalRole.result, '집 · 옷 · 농사', detail: '고상 가옥, 사파리 관광, 흙벽돌 집과 오아시스처럼 생활이 달라져요.'),
  ]),
};

const ms102Contrasts = <String, CausalContrastSpec>{
  'desert': CausalContrastSpec(
    situation: '사하라 사막의 하루',
    a: CausalContrastSide(title: '낮', rows: [
      ('햇빛', '구름 없이 그대로 들어옴'),
      ('기온', '40도가 넘게 뜨거움'),
      ('까닭', '구름이 햇빛을 가리지 않음'),
    ]),
    b: CausalContrastSide(title: '밤', rows: [
      ('열', '땅의 열이 그대로 빠져나감'),
      ('기온', '담요가 필요할 만큼 추움'),
      ('까닭', '구름 이불이 열을 붙잡지 않음'),
    ]),
    punch: '구름과 수증기가 적으니 낮에는 뜨겁고 밤에는 추워 일교차가 커요.',
  ),
  'wet': CausalContrastSpec(
    situation: '둘 다 비가 많은 열대 기후',
    a: CausalContrastSide(title: '열대 우림', rows: [
      ('비가 오는 때', '일 년 내내 · 오후 스콜'),
      ('비를 부르는 것', '머리 위 비구름 띠'),
      ('대표 생활', '고상 가옥 · 화전 · 플랜테이션'),
    ]),
    b: CausalContrastSide(title: '열대 몬순', rows: [
      ('비가 오는 때', '여름에 몰아서'),
      ('비를 부르는 것', '바다에서 오는 계절풍'),
      ('대표 생활', '벼농사 · 한 해 두세 번 수확'),
    ]),
    punch: '비를 부르는 것이 다르면 비가 오는 때가 다르고, 농사도 달라져요.',
  ),
  'evap': CausalContrastSpec(
    situation: '비가 똑같이 400mm 오는 두 곳',
    a: CausalContrastSide(title: '아주 더운 곳', rows: [
      ('증발', '빨라서 물이 금방 날아감'),
      ('땅', '쉽게 메마름'),
      ('결과', '건조 기후가 되기 쉬움'),
    ]),
    b: CausalContrastSide(title: '서늘한 곳', rows: [
      ('증발', '느려서 물이 오래 남음'),
      ('땅', '촉촉함이 오래감'),
      ('결과', '덜 건조함'),
    ]),
    punch: '비가 같아도 증발이 빠른 더운 곳이 더 메말라요. 그래서 건조는 비와 증발을 함께 봐요.',
  ),
};

/// 사헬 연습 초원의 풀 덮인 넓이(퍼센트). 가뭄 [drought] · 가축 늘리기 [cattle] · 나무 심기 [trees].
/// 둘이 겹치면(가뭄 + 가축) 풀이 다시 자랄 틈이 없어 10을 더 잃는다. 깔끔한 수만 나오게 한다.
int ms102Grass(bool drought, bool cattle, bool trees) =>
    (80 - (drought ? 30 : 0) - (cattle ? 20 : 0) - (drought && cattle ? 10 : 0) + (trees ? 15 : 0)).clamp(0, 95);

final ms102WhatIfs = <String, CausalWhatIfSpec>{
  'sahel': CausalWhatIfSpec(
    title: '만약 사헬의 초원에 가뭄이 들면?',
    knobs: const [
      CausalKnob(label: '가뭄', toggle: true),
      CausalKnob(label: '가축 늘리기', toggle: true),
      CausalKnob(label: '나무 심기', toggle: true),
    ],
    gauges: [
      CausalGauge(label: '풀이 덮인 땅', value: (v) => ms102Grass(v[0] >= .5, v[1] >= .5, v[2] >= .5).toDouble(), max: 100, format: (d) => '${d.round()}퍼센트'),
    ],
    caption: (v) {
      final d = v[0] >= .5, m = v[1] >= .5, t = v[2] >= .5, g = ms102Grass(d, m, t);
      if (d && m) return '가뭄에 가축까지 늘자 풀이 다시 자랄 틈이 없어 $g퍼센트만 남았어요. 흙이 바람에 날려 사막처럼 변해요.';
      if (d && t) return '가뭄이 들었지만 가축을 늘리지 않고 나무를 심었더니 $g퍼센트를 지켰어요.';
      if (d) return '가뭄으로 풀이 천천히 자라 $g퍼센트로 줄었어요. 여기서 무엇을 더하거나 빼면 좋을까요?';
      if (m) return '비가 넉넉해도 가축이 많으면 풀이 $g퍼센트로 줄어요.';
      return '지금 풀이 덮인 땅은 $g퍼센트예요. 「가뭄」부터 켜 보세요.';
    },
    note: '연습용 초원이에요. 실제 사막화는 여러 해에 걸쳐 천천히 일어나요.',
    goal: (v) => v[0] >= .5 && ms102Grass(v[0] >= .5, v[1] >= .5, v[2] >= .5) >= 60,
  ),
};
