/// 중사2-07 국제 거래와 환율 — 공통 인과 장치(원인 사슬) 데이터.
/// 원고에서 `그림: ext:fx_chain:이름,보일칸수` 로 쓴다. 대비 · 만약 장치는 이 단원에서 쓰지 않아 비어 있다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms207Chains = <String, CausalChainSpec>{
  'trade': CausalChainSpec(
    title: '국제 거래가 일어나는 길',
    nodes: [
      CausalNode(
        CausalRole.cause,
        '나라마다 조건이 달라요',
        detail: '자원 · 기후 · 기술이 달라요.',
      ),
      CausalNode(
        CausalRole.process,
        '필요한 상품이 서로 달라요',
        detail: '부족한 것을 채워야 해요.',
      ),
      CausalNode(CausalRole.result, '국제 거래가 일어나요', detail: '상품을 사고팔아요.'),
    ],
  ),
  'rise': CausalChainSpec(
    title: '환율이 오르는 길',
    nodes: [
      CausalNode(CausalRole.cause, '외화 수요가 늘어요', detail: '해외여행 · 수입 · 유학이에요.'),
      CausalNode(CausalRole.process, '외화 값이 올라요', detail: '달러를 사려는 사람이 많아요.'),
      CausalNode(CausalRole.result, '환율이 상승해요', detail: '원화 가치는 떨어져요.'),
    ],
  ),
  'export': CausalChainSpec(
    title: '환율 상승이 수출을 늘리는 길',
    nodes: [
      CausalNode(CausalRole.cause, '환율이 올라요', detail: '1달러에 더 많은 원이에요.'),
      CausalNode(CausalRole.process, '수출품의 달러 값이 내려요', detail: '외국에서 싸게 보여요.'),
      CausalNode(CausalRole.process, '수출이 늘어요', detail: '더 많이 팔려요.'),
      CausalNode(CausalRole.result, '수출 기업이 유리해져요', detail: '원화를 더 받아요.'),
    ],
  ),
  'free': CausalChainSpec(
    title: '장벽이 낮아지는 길',
    nodes: [
      CausalNode(CausalRole.cause, '협정으로 관세를 낮춰요', detail: '나라끼리 약속해요.'),
      CausalNode(CausalRole.process, '수입품 값이 내려가요', detail: '거래 비용이 줄어요.'),
      CausalNode(CausalRole.result, '거래가 늘고 선택이 넓어져요', detail: '소비자가 이익을 얻어요.'),
    ],
  ),
  'gain': CausalChainSpec(
    title: '잘하는 나라도 거래하는 길',
    nodes: [
      CausalNode(CausalRole.cause, '잘하는 것에 집중해요', detail: '포기하는 양이 적어요.'),
      CausalNode(CausalRole.process, '생산이 늘어요', detail: '남는 것을 교환해요.'),
      CausalNode(CausalRole.result, '모두 이익을 얻어요', detail: '더 많이 쓸 수 있어요.'),
    ],
  ),
  'value': CausalChainSpec(
    title: '환율 상승과 원화 가치',
    nodes: [
      CausalNode(CausalRole.cause, '환율이 올라요', detail: '1달러에 더 많은 원이에요.'),
      CausalNode(CausalRole.process, '살 수 있는 달러가 줄어요', detail: '같은 돈으로 덜 사요.'),
      CausalNode(CausalRole.result, '원화 가치가 떨어져요', detail: '환율 상승과 같은 뜻이에요.'),
    ],
  ),
  'debt': CausalChainSpec(
    title: '달러 빚이 커지는 길',
    nodes: [
      CausalNode(CausalRole.cause, '환율이 크게 올라요', detail: '원화 가치가 떨어져요.'),
      CausalNode(
        CausalRole.process,
        '달러 빚을 갚을 원화가 늘어요',
        detail: '같은 달러에 더 많은 원이에요.',
      ),
      CausalNode(CausalRole.result, '기업의 부담이 커져요', detail: '갚기 어려워져요.'),
    ],
  ),
  'tariff': CausalChainSpec(
    title: '관세로 산업을 지키는 길',
    nodes: [
      CausalNode(CausalRole.cause, '수입품에 관세를 매겨요', detail: '세금이 붙어요.'),
      CausalNode(CausalRole.process, '수입품 값이 올라가요', detail: '수입이 줄어요.'),
      CausalNode(CausalRole.result, '국내 산업이 보호돼요', detail: '소비자는 비싸게 사요.'),
    ],
  ),
};

const ms207Contrasts = <String, CausalContrastSpec>{};

const ms207WhatIfs = <String, CausalWhatIfSpec>{};
