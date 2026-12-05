/// 중사1-04 산지 · 하천 · 해안 · 카르스트 · 화산 지형과 인간 — 공통 인과 장치(원인 사슬) 데이터.
/// 원고에서 `그림: ext:lf_chain:이름,보일칸수` 로 쓴다. 대비 · 만약 장치는 이 단원에서 쓰지 않아 비어 있다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms104Chains = <String, CausalChainSpec>{
  'fold': CausalChainSpec(title: '산이 높아졌다 낮아지는 길', nodes: [
    CausalNode(CausalRole.cause, '판과 판이 부딪쳐요', detail: '두 판이 서로 밀며 부딪쳐요.'),
    CausalNode(CausalRole.process, '지각이 휘어지고 솟아올라요', detail: '미는 힘에 땅이 휘며 솟아 산지가 돼요.'),
    CausalNode(CausalRole.process, '오랜 세월 비바람에 깎여요', detail: '만들어진 뒤 시간이 오래 흘러요.'),
    CausalNode(CausalRole.result, '낮고 완만한 산지가 돼요', detail: '오래된 고기 습곡 산지는 낮고 완만해요.'),
  ]),
  'river': CausalChainSpec(title: '하천이 깎고 쌓는 길', nodes: [
    CausalNode(CausalRole.cause, '상류는 경사가 급해요', detail: '물살이 빨라 땅을 깊게 깎아 V자곡이 돼요.'),
    CausalNode(CausalRole.process, '중하류는 경사가 완만해요', detail: '물살이 느려져요.'),
    CausalNode(CausalRole.process, '운반한 흙과 모래를 쌓아요', detail: '범람원과 삼각주가 만들어져요.'),
    CausalNode(CausalRole.result, '비옥한 평야가 생겨요', detail: '일찍부터 농업과 문명이 발달해요.'),
  ]),
  'cape': CausalChainSpec(title: '곶이 깎이는 길', nodes: [
    CausalNode(CausalRole.cause, '파도가 곶에 모여요', detail: '튀어나온 곶에 파도의 힘이 모여요.'),
    CausalNode(CausalRole.process, '땅이 깎여 나가요', detail: '침식이 일어나요.'),
    CausalNode(CausalRole.result, '해식애와 해식 동굴이 생겨요', detail: '해안 절벽과 동굴이 만들어져요.'),
  ]),
  'karst': CausalChainSpec(title: '석회암이 녹는 길', nodes: [
    CausalNode(CausalRole.cause, '빗물과 지하수가 스며들어요', detail: '이산화 탄소가 녹은 물이에요.'),
    CausalNode(CausalRole.process, '석회암이 녹아요', detail: '땅속과 지표가 녹아요.'),
    CausalNode(CausalRole.result, '카르스트 지형이 생겨요', detail: '석회 동굴 · 돌리네 · 탑 카르스트가 생겨요.'),
  ]),
  'volc': CausalChainSpec(title: '화산 지역에 사람이 모이는 길', nodes: [
    CausalNode(CausalRole.cause, '마그마가 분출해요', detail: '화산 활동이 일어나요.'),
    CausalNode(CausalRole.process, '화산재가 쌓여요', detail: '땅에 영양분이 많아져요.'),
    CausalNode(CausalRole.process, '농사가 잘되고 열을 쓸 수 있어요', detail: '농업 · 온천 · 지열 발전 · 관광이 가능해요.'),
    CausalNode(CausalRole.result, '사람이 모여 살아요', detail: '자와섬처럼 인구가 많은 곳도 있어요.'),
  ]),
  'move': CausalChainSpec(title: '계절에 따라 가축을 옮기는 길', nodes: [
    CausalNode(CausalRole.cause, '여름에는 높은 곳에 풀이 자라요', detail: '높은 풀밭에서 가축을 키워요.'),
    CausalNode(CausalRole.process, '겨울에는 눈이 덮여요', detail: '높은 곳에서는 풀을 얻기 어려워요.'),
    CausalNode(CausalRole.result, '낮은 마을로 가축을 옮겨요', detail: '이것을 이목이라고 해요.'),
  ]),
  'flat': CausalChainSpec(title: '평야에서 문명이 발달한 길', nodes: [
    CausalNode(CausalRole.cause, '홍수 때마다 흙이 쌓여요', detail: '땅이 비옥해져요.'),
    CausalNode(CausalRole.process, '물을 얻기 쉬워요', detail: '농사에 알맞아요.'),
    CausalNode(CausalRole.result, '농업이 발달해 문명이 일어나요', detail: '많은 사람이 모여 살게 돼요.'),
  ]),
  'mud': CausalChainSpec(title: '갯벌이 환경을 지켜 주는 길', nodes: [
    CausalNode(CausalRole.cause, '조수 간만의 차가 커요', detail: '넓은 갯벌이 드러나요.'),
    CausalNode(CausalRole.process, '많은 생물이 살아요', detail: '조개 · 게 · 새의 보금자리예요.'),
    CausalNode(CausalRole.result, '오염 물질을 걸러 줘요', detail: '환경을 지켜 주는 소중한 곳이에요.'),
  ]),
  'heat': CausalChainSpec(title: '땅속의 열이 전기가 되는 길', nodes: [
    CausalNode(CausalRole.cause, '땅속의 열이 물을 데워요', detail: '지하수가 뜨거운 수증기로 바뀌어요.'),
    CausalNode(CausalRole.process, '수증기가 터빈을 돌려요', detail: '터빈이 돌아가요.'),
    CausalNode(CausalRole.result, '전기가 만들어져요', detail: '지열 발전이에요.'),
  ]),
};

const ms104Contrasts = <String, CausalContrastSpec>{};

const ms104WhatIfs = <String, CausalWhatIfSpec>{};
