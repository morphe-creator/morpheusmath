/// 중사2-04 경제생활과 합리적 선택 — 공통 인과 장치(원인 사슬) 데이터.
/// 원고에서 `그림: ext:ec_chain:이름,보일칸수` 로 쓴다. 대비 · 만약 장치는 이 단원에서 쓰지 않아 비어 있다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms204Chains = <String, CausalChainSpec>{
  'circ': CausalChainSpec(title: '경제 주체가 서로 기대는 길', nodes: [
    CausalNode(CausalRole.cause, '가계가 생산 요소를 내놓아요', detail: '노동 · 토지 · 자본을 기업에 제공해요.'),
    CausalNode(CausalRole.process, '기업이 생산하고 대가를 줘요', detail: '재화와 서비스를 만들고 임금 · 지대 · 이자를 줘요.'),
    CausalNode(CausalRole.process, '가계가 소득으로 소비해요', detail: '받은 소득으로 재화와 서비스를 사요.'),
    CausalNode(CausalRole.result, '기업이 판매로 이윤을 얻어요', detail: '이윤으로 다시 생산해요. 정부는 세금으로 이 흐름을 돕고 보완해요.'),
  ]),
  'scarce': CausalChainSpec(title: '희소성에서 선택으로 가는 길', nodes: [
    CausalNode(CausalRole.cause, '욕구는 끝이 없어요', detail: '사고 싶고 하고 싶은 것은 계속 생겨요.'),
    CausalNode(CausalRole.process, '자원은 한정되어 있어요', detail: '돈 · 시간 · 물건은 한정되어 있어요.'),
    CausalNode(CausalRole.process, '희소성이 생겨요', detail: '욕구에 비해 자원이 부족한 현상이에요.'),
    CausalNode(CausalRole.result, '무엇을 쓸지 선택해요', detail: '모든 것을 가질 수 없어 선택이 필요해요.'),
  ]),
  'rational': CausalChainSpec(title: '합리적 선택의 길', nodes: [
    CausalNode(CausalRole.cause, '선택할 수 있는 대안을 늘어놓아요', detail: '아르바이트 · 영화 · 낮잠처럼 고를 수 있는 것을 모아요.'),
    CausalNode(CausalRole.process, '편익을 따져요', detail: '선택해서 얻는 이득을 대안마다 적어요.'),
    CausalNode(CausalRole.process, '기회비용을 따져요', detail: '포기한 것 가운데 가장 큰 가치를 찾아요.'),
    CausalNode(CausalRole.result, '가장 이득인 것을 골라요', detail: '편익이 기회비용보다 가장 크게 남는 것이 합리적 선택이에요.'),
  ]),
  'mixed': CausalChainSpec(title: '시장의 문제를 정부가 보완하는 길', nodes: [
    CausalNode(CausalRole.cause, '시장에 맡겨 두어요', detail: '가격에 따라 개인과 기업이 자유롭게 활동해요.'),
    CausalNode(CausalRole.process, '빈부 격차 같은 문제가 생겨요', detail: '효율성은 높지만 격차가 커질 수 있어요.'),
    CausalNode(CausalRole.process, '정부가 일부 개입해요', detail: '최저 임금과 사회 보장 제도로 보완해요.'),
    CausalNode(CausalRole.result, '혼합 경제 체제가 돼요', detail: '시장 경제를 바탕으로 정부가 일부 개입해요.'),
  ]),
  'diversify': CausalChainSpec(title: '분산 투자가 위험을 줄이는 길', nodes: [
    CausalNode(CausalRole.cause, '한 자산에 모두 넣어요', detail: '그 자산이 떨어지면 큰 손해를 봐요.'),
    CausalNode(CausalRole.process, '여러 자산에 나누어 넣어요', detail: '예금 · 채권 · 주식에 나누어 투자해요.'),
    CausalNode(CausalRole.result, '위험이 줄어들어요', detail: '하나가 떨어져도 전체의 손해는 작아져요.'),
  ]),
  'sunk': CausalChainSpec(title: '매몰 비용을 대하는 길', nodes: [
    CausalNode(CausalRole.cause, '이미 쓴 비용이 있어요', detail: '환불이 안 되는 영화표값이에요.'),
    CausalNode(CausalRole.process, '되돌릴 수 없어요', detail: '선택을 바꿔도 돌아오지 않아요.'),
    CausalNode(CausalRole.result, '앞으로의 이득만 따져요', detail: '편익과 기회비용을 비교해 합리적으로 골라요.'),
  ]),
  'factor': CausalChainSpec(title: '가계가 소득을 얻는 길', nodes: [
    CausalNode(CausalRole.cause, '가계가 생산 요소를 제공해요', detail: '노동 · 토지 · 자본을 기업에 내놓아요.'),
    CausalNode(CausalRole.process, '기업이 대가를 지급해요', detail: '노동은 임금, 토지는 지대, 자본은 이자예요.'),
    CausalNode(CausalRole.result, '가계가 소득을 얻어요', detail: '이 소득으로 소비해요.'),
  ]),
  'free': CausalChainSpec(title: '자유재가 경제재로 바뀌는 길', nodes: [
    CausalNode(CausalRole.cause, '깨끗한 자원이 풍부해요', detail: '맑은 공기와 물은 대가 없이 써요.'),
    CausalNode(CausalRole.process, '오염으로 깨끗한 것이 부족해져요', detail: '희소성이 생겨요.'),
    CausalNode(CausalRole.result, '경제재가 돼요', detail: '공기 청정기와 생수처럼 값을 내고 얻어요.'),
  ]),
};

const ms204Contrasts = <String, CausalContrastSpec>{};

const ms204WhatIfs = <String, CausalWhatIfSpec>{};
