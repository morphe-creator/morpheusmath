/// 중과 (11) 물질의 구성 — 공통 인과 장치(원인 사슬 · 대비) 데이터.
/// 원고에서 `그림: ext:u11_chain:이름` · `ext:u11_contrast:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const g2u11Chains = <String, CausalChainSpec>{
  'water': CausalChainSpec(title: '물이 원소가 아닌 까닭', nodes: [
    CausalNode(CausalRole.cause, '물에 전류를 흘림', detail: '물을 전기 분해해요.'),
    CausalNode(CausalRole.process, '수소와 산소로 나뉨', detail: '(−)극에 수소, (+)극에 산소가 2 : 1로 모여요.'),
    CausalNode(CausalRole.process, '더 간단한 물질로 나뉨', detail: '수소와 산소는 더는 나뉘지 않아요.'),
    CausalNode(CausalRole.result, '물은 화합물, 수소 · 산소는 원소', detail: '분해되지 않는 기본 성분이 원소예요.'),
  ]),
  'neutral': CausalChainSpec(title: '원자가 전기적으로 중성인 까닭', nodes: [
    CausalNode(CausalRole.cause, '원자핵에 양성자 6개', detail: '탄소 원자의 (+)전하는 +6이에요.'),
    CausalNode(CausalRole.process, '둘레에 전자 6개', detail: '(−)전하는 −6이에요.'),
    CausalNode(CausalRole.process, '(+6) + (−6) = 0', detail: '양성자 수와 전자 수가 같아요.'),
    CausalNode(CausalRole.result, '원자는 중성', detail: '그래서 원자는 전하를 띠지 않아요.'),
  ]),
  'element': CausalChainSpec(title: '양성자 수가 원소를 정하는 흐름', nodes: [
    CausalNode(CausalRole.cause, '양성자 수를 바꿈', detail: '수소(1개)에 양성자를 하나 더 넣어요.'),
    CausalNode(CausalRole.process, '원자 번호가 바뀜', detail: '원자 번호 = 양성자 수 = 2'),
    CausalNode(CausalRole.process, '전자도 같은 수로', detail: '중성 원자라 전자도 2개예요.'),
    CausalNode(CausalRole.result, '헬륨, 다른 원소', detail: '양성자 수 하나로 원소의 종류가 정해져요.'),
  ]),
  'group': CausalChainSpec(title: '18족 원소를 안전한 곳에 쓰는 까닭', nodes: [
    CausalNode(CausalRole.cause, '같은 18족', detail: '헬륨 · 네온 · 아르곤은 같은 세로줄이에요.'),
    CausalNode(CausalRole.process, '성질이 비슷함', detail: '같은 족은 화학적 성질이 닮아요.'),
    CausalNode(CausalRole.process, '거의 반응하지 않음', detail: '불이 붙거나 다른 물질과 잘 결합하지 않아요.'),
    CausalNode(CausalRole.result, '풍선 · 네온사인 · 전구', detail: '반응하지 않아 안전하게 써요.'),
  ]),
  'ozone': CausalChainSpec(title: '산소와 오존의 성질이 다른 까닭', nodes: [
    CausalNode(CausalRole.cause, '같은 산소 원자', detail: '둘 다 산소 원자로만 되어 있어요.'),
    CausalNode(CausalRole.process, '결합한 수가 다름', detail: '산소는 2개(O₂), 오존은 3개(O₃)예요.'),
    CausalNode(CausalRole.process, '다른 분자', detail: '분자가 다르면 다른 물질이에요.'),
    CausalNode(CausalRole.result, '성질이 달라요', detail: '숨 쉬는 산소, 자외선을 막는 오존'),
  ]),
  'cation': CausalChainSpec(title: '나트륨이 양이온이 되는 흐름', nodes: [
    CausalNode(CausalRole.cause, '전자 1개를 잃음', detail: '바깥의 전자 하나가 떠나요.'),
    CausalNode(CausalRole.process, '양성자 11 · 전자 10', detail: '원자핵은 그대로예요.'),
    CausalNode(CausalRole.process, '(+11) + (−10) = +1', detail: '(+)가 하나 남아요.'),
    CausalNode(CausalRole.result, '나트륨 이온 Na⁺', detail: '전자를 잃으면 양이온이에요.'),
  ]),
  'conduct': CausalChainSpec(title: '소금물에 전류가 흐르는 까닭', nodes: [
    CausalNode(CausalRole.cause, '소금을 물에 녹임', detail: '염화 나트륨이 물에 녹아요.'),
    CausalNode(CausalRole.process, 'Na⁺과 Cl⁻으로 나뉨', detail: '전하를 띤 이온이 물속에 흩어져요.'),
    CausalNode(CausalRole.process, '이온이 전극으로 움직임', detail: '전하를 띤 입자가 움직이는 것이 전류예요.'),
    CausalNode(CausalRole.result, '전구가 켜져요', detail: '설탕은 분자 그대로 녹아 전구가 꺼져 있어요.'),
  ]),
  'migrate': CausalChainSpec(title: '색이 반대 방향으로 번지는 까닭', nodes: [
    CausalNode(CausalRole.cause, '전원을 켬', detail: '종이 양 끝이 (−)극과 (+)극이 돼요.'),
    CausalNode(CausalRole.process, '다른 전하끼리 당김', detail: '전기력이 이온을 끌어당겨요.'),
    CausalNode(CausalRole.process, 'Cu²⁺ → (−)극 · MnO₄⁻ → (+)극', detail: '양이온과 음이온은 전하가 반대예요.'),
    CausalNode(CausalRole.result, '파랑과 보라가 갈라져요', detail: '이온이 전하를 띤다는 증거예요.'),
  ]),
  'answer': CausalChainSpec(title: '물과 수소 · 산소의 성질이 다른 까닭', nodes: [
    CausalNode(CausalRole.cause, '수소 · 산소는 원소', detail: '수소는 타고, 산소는 불을 세게 해요.'),
    CausalNode(CausalRole.process, '2 : 1로 결합', detail: '수소 원자 2개와 산소 원자 1개가 결합해요.'),
    CausalNode(CausalRole.process, '화합물 물 분자', detail: '섞인 것이 아니라 결합한 새 물질이에요.'),
    CausalNode(CausalRole.result, '새 성질: 불을 꺼요', detail: '화합물은 성분 원소와 성질이 달라요.'),
  ]),
};

const g2u11Contrasts = <String, CausalContrastSpec>{
  'elem_comp': CausalContrastSpec(
    situation: '수소 · 산소와 물을 비교하면',
    a: CausalContrastSide(title: '원소로 된 물질', rows: [('성분', '한 가지 원소'), ('더 나누면', '나뉘지 않아요'), ('예', '수소 H₂ · 산소 O₂ · 철 Fe · 금 Au')]),
    b: CausalContrastSide(title: '화합물', rows: [('성분', '두 가지 이상의 원소가 결합'), ('더 나누면', '성분 원소로 나뉘어요'), ('예', '물 H₂O · 이산화 탄소 CO₂ · 소금 NaCl')]),
    punch: '화합물은 성분 원소와 전혀 다른 새 성질을 가져요.',
  ),
  'metal': CausalContrastSpec(
    situation: '냄비 바닥과 연필심 · 황 가루를 비교하면',
    a: CausalContrastSide(title: '금속', rows: [('겉모습', '반짝이는 광택'), ('전기 · 열', '잘 통해요'), ('예', '나트륨 · 마그네슘 · 알루미늄 · 철')]),
    b: CausalContrastSide(title: '비금속', rows: [('겉모습', '대부분 광택이 없음'), ('전기 · 열', '대부분 잘 안 통해요'), ('예', '수소 · 탄소 · 산소 · 황 · 염소')]),
    punch: '주기율표의 자리만 봐도 금속인지 비금속인지 짐작할 수 있어요.',
  ),
  'g1g18': CausalContrastSpec(
    situation: '같은 족끼리 묶어 보면',
    a: CausalContrastSide(title: '1족 알칼리 금속', rows: [('원소', '리튬 · 나트륨 · 칼륨'), ('물에 넣으면', '반응해 수소가 나와요'), ('보관', '석유 속에')]),
    b: CausalContrastSide(title: '18족 비활성 기체', rows: [('원소', '헬륨 · 네온 · 아르곤'), ('다른 물질과', '거의 반응하지 않아요'), ('쓰임', '풍선 · 네온사인 · 전구')]),
    punch: '같은 세로줄 안에서는 성질이 닮고, 족이 다르면 성질도 달라요.',
  ),
  'atom_mol': CausalContrastSpec(
    situation: '물 한 방울을 끝까지 나누면',
    a: CausalContrastSide(title: '원자', rows: [('뜻', '원소를 이루는 기본 입자'), ('물의 성질', '없어요'), ('예', '수소 원자 H · 산소 원자 O')]),
    b: CausalContrastSide(title: '분자', rows: [('뜻', '원자가 결합한, 성질을 나타내는 가장 작은 입자'), ('물의 성질', '있어요'), ('예', '물 분자 H₂O')]),
    punch: '물의 성질은 물 분자까지만 있어요.',
  ),
  'cat_an': CausalContrastSpec(
    situation: '나트륨과 염소가 이온이 되면',
    a: CausalContrastSide(title: '양이온', rows: [('전자', '잃음'), ('전하', '(+)'), ('이름', '원소 이름 + 이온'), ('예', 'Na⁺ 나트륨 이온 · Mg²⁺')]),
    b: CausalContrastSide(title: '음이온', rows: [('전자', '얻음'), ('전하', '(−)'), ('이름', '원소 이름 + 화 이온'), ('예', 'Cl⁻ 염화 이온 · O²⁻')]),
    punch: '양성자 수는 그대로, 전자 수만 바뀌어 전하가 생겨요.',
  ),
};
