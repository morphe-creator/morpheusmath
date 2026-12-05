/// 중사1-08 세계화와 지역화, 문화 변동 — 공통 인과 장치(원인 사슬) 데이터.
/// 원고에서 `그림: ext:gc_chain:이름,보일칸수` 로 쓴다. 대비 · 만약 장치는 이 단원에서 쓰지 않아 비어 있다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms108Chains = <String, CausalChainSpec>{
  'open': CausalChainSpec(
    title: '세계화가 진행된 길',
    nodes: [
      CausalNode(CausalRole.cause, '교통과 통신이 발달해요', detail: '인터넷과 비행기로 가까워져요.'),
      CausalNode(CausalRole.process, '무역 장벽이 낮아져요', detail: '거래를 막는 제한이 줄어요.'),
      CausalNode(
        CausalRole.process,
        '교류가 국경을 넘어요',
        detail: '사람 · 상품 · 돈 · 정보가 오가요.',
      ),
      CausalNode(CausalRole.result, '세계화가 진행돼요', detail: '세계가 하나로 가까워져요.'),
    ],
  ),
  'gi': CausalChainSpec(
    title: '지리적 표시제의 길',
    nodes: [
      CausalNode(CausalRole.cause, '품질이 지역에서 비롯돼요', detail: '자연환경과 전통 덕분이에요.'),
      CausalNode(CausalRole.process, '지역 이름을 표시해요', detail: '인정을 받아 표시해요.'),
      CausalNode(CausalRole.result, '소비자가 믿고 사요', detail: '지역 상품의 가치가 지켜져요.'),
    ],
  ),
  'mkt': CausalChainSpec(
    title: '장소 마케팅의 길',
    nodes: [
      CausalNode(CausalRole.cause, '장소와 이미지를 알려요', detail: '특별한 장소를 내세워요.'),
      CausalNode(CausalRole.process, '축제와 홍보를 열어요', detail: '지역을 널리 알려요.'),
      CausalNode(CausalRole.result, '관광객과 기업이 찾아와요', detail: '지역의 경쟁력이 높아져요.'),
    ],
  ),
  'mix': CausalChainSpec(
    title: '문화가 섞이면',
    nodes: [
      CausalNode(CausalRole.cause, '두 문화가 만나요', detail: '서로 다른 문화가 접촉해요.'),
      CausalNode(CausalRole.process, '서로 섞여요', detail: '특성이 어우러져요.'),
      CausalNode(CausalRole.result, '새로운 문화가 생겨요', detail: '문화 융합이에요.'),
    ],
  ),
  'uniform': CausalChainSpec(
    title: '문화 획일화가 생기는 길',
    nodes: [
      CausalNode(CausalRole.cause, '같은 상품과 문화가 퍼져요', detail: '어디서나 같은 것을 접해요.'),
      CausalNode(CausalRole.process, '지역 고유의 모습이 옅어져요', detail: '다른 점이 줄어요.'),
      CausalNode(CausalRole.result, '문화가 비슷해져요', detail: '문화 획일화예요.'),
    ],
  ),
  'brand': CausalChainSpec(
    title: '지역 브랜드가 필요한 길',
    nodes: [
      CausalNode(CausalRole.cause, '비슷한 상품이 들어와요', detail: '세계화로 경쟁이 커져요.'),
      CausalNode(CausalRole.process, '지역 상품이 묻히기 쉬워요', detail: '구별이 어려워요.'),
      CausalNode(
        CausalRole.result,
        '브랜드로 구별해 경쟁력을 높여요',
        detail: '다른 지역과 달라져요.',
      ),
    ],
  ),
  'idea': CausalChainSpec(
    title: '자극 전파가 일어나는 길',
    nodes: [
      CausalNode(CausalRole.cause, '다른 문화의 아이디어를 봐요', detail: '영어 알파벳을 보았어요.'),
      CausalNode(
        CausalRole.process,
        '그 아이디어로 새것을 만들어요',
        detail: '자기 문자를 만들었어요.',
      ),
      CausalNode(CausalRole.result, '외부 자극으로 변해요', detail: '외재적 요인이에요.'),
    ],
  ),
  'identity': CausalChainSpec(
    title: '정체성을 지켜야 하는 길',
    nodes: [
      CausalNode(CausalRole.cause, '문화 동화가 지나쳐요', detail: '한 문화가 흡수돼요.'),
      CausalNode(CausalRole.process, '고유한 특성을 잃어요', detail: '정체성이 흐려져요.'),
      CausalNode(
        CausalRole.result,
        '정체성을 지켜 고유문화를 남겨요',
        detail: '열린 마음은 함께 가져요.',
      ),
    ],
  ),
};

const ms108Contrasts = <String, CausalContrastSpec>{};

const ms108WhatIfs = <String, CausalWhatIfSpec>{};
