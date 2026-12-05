/// 중사2-05 시장 경제와 가격 결정 — 공통 인과 장치(원인 사슬) 데이터.
/// 원고에서 `그림: ext:pm_chain:이름,보일칸수` 로 쓴다. 대비 · 만약 장치는 이 단원에서 쓰지 않아 비어 있다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms205Chains = <String, CausalChainSpec>{
  'trade': CausalChainSpec(
    title: '시장이 생기면',
    nodes: [
      CausalNode(CausalRole.cause, '시장이 생겨요', detail: '거래 상대를 쉽게 찾아요.'),
      CausalNode(CausalRole.process, '거래 비용이 줄어요', detail: '찾는 시간과 비용이 줄어요.'),
      CausalNode(CausalRole.result, '특화와 분업이 쉬워져요', detail: '잘하는 일에 집중해요.'),
    ],
  ),
  'demand': CausalChainSpec(
    title: '가격이 오르면 수요량은',
    nodes: [
      CausalNode(CausalRole.cause, '가격이 올라요', detail: '떡볶이 값이 올라요.'),
      CausalNode(
        CausalRole.process,
        '살 수 있는 양이 줄어요',
        detail: '같은 돈으로 살 수 있는 양이 줄어요.',
      ),
      CausalNode(CausalRole.process, '다른 상품을 찾아요', detail: '순대나 김밥을 찾아요.'),
      CausalNode(CausalRole.result, '수요량이 줄어요', detail: '수요 법칙이에요.'),
    ],
  ),
  'supply': CausalChainSpec(
    title: '가격이 오르면 공급량은',
    nodes: [
      CausalNode(CausalRole.cause, '가격이 올라요', detail: '딸기 값이 올라요.'),
      CausalNode(CausalRole.process, '이윤이 커져요', detail: '팔면 이득이 커져요.'),
      CausalNode(CausalRole.result, '공급량이 늘어요', detail: '공급 법칙이에요.'),
    ],
  ),
  'excess': CausalChainSpec(
    title: '초과 공급이 생기면',
    nodes: [
      CausalNode(CausalRole.cause, '가격이 균형보다 높아요', detail: '팔려는 양이 더 많아요.'),
      CausalNode(CausalRole.process, '팔리지 않고 남아요', detail: '초과 공급이에요.'),
      CausalNode(CausalRole.process, '판매자끼리 경쟁해요', detail: '값을 내려서 팔려고 해요.'),
      CausalNode(CausalRole.result, '가격이 균형으로 내려가요', detail: '균형 가격에 가까워져요.'),
    ],
  ),
  'shift': CausalChainSpec(
    title: '소득이 늘면',
    nodes: [
      CausalNode(CausalRole.cause, '소득이 늘어요', detail: '외식을 더 원해요.'),
      CausalNode(CausalRole.process, '수요가 늘어요', detail: '수요 곡선 자체가 옮겨 가요.'),
      CausalNode(
        CausalRole.result,
        '가격과 거래량이 늘어요',
        detail: '균형 가격 상승 거래량 증가예요.',
      ),
    ],
  ),
  'signal': CausalChainSpec(
    title: '가격이 신호가 되는 길',
    nodes: [
      CausalNode(CausalRole.cause, '가격이 올라요', detail: '그 상품이 귀해졌다는 뜻이에요.'),
      CausalNode(CausalRole.process, '소비자는 아끼고 생산자는 늘려요', detail: '행동이 달라져요.'),
      CausalNode(CausalRole.result, '자원이 필요한 곳으로 가요', detail: '자원이 알맞게 나뉘어요.'),
    ],
  ),
  'qty': CausalChainSpec(
    title: '가격이 바뀌면',
    nodes: [
      CausalNode(CausalRole.cause, '그 상품의 가격이 바뀌어요', detail: '가격이 오르거나 내려요.'),
      CausalNode(CausalRole.process, '곡선 위의 점이 옮겨 가요', detail: '수요량만 달라져요.'),
      CausalNode(CausalRole.result, '곡선 자체는 그대로예요', detail: '곡선은 이동하지 않아요.'),
    ],
  ),
  'adjust': CausalChainSpec(
    title: '균형에서 가격이 멈추는 길',
    nodes: [
      CausalNode(CausalRole.cause, '수요량과 공급량이 같아요', detail: '균형이에요.'),
      CausalNode(CausalRole.process, '남거나 모자라지 않아요', detail: '경쟁이 생기지 않아요.'),
      CausalNode(CausalRole.result, '가격이 그대로 머물러요', detail: '균형 가격이에요.'),
    ],
  ),
  'cost': CausalChainSpec(
    title: '원자재 값이 오르면',
    nodes: [
      CausalNode(CausalRole.cause, '원자재 값이 올라요', detail: '재료가 비싸져요.'),
      CausalNode(CausalRole.process, '생산 비용이 늘어요', detail: '이윤이 줄어요.'),
      CausalNode(CausalRole.result, '공급이 줄어요', detail: '덜 만들어요.'),
    ],
  ),
};

const ms205Contrasts = <String, CausalContrastSpec>{};

const ms205WhatIfs = <String, CausalWhatIfSpec>{};
