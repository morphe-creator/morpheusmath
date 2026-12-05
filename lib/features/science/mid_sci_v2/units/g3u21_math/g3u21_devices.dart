/// 중과 (21) 생식과 유전 — 공통 인과 장치(원인 사슬 · 대비) 데이터.
/// 원고에서 `그림: ext:u21_chain:이름` · `ext:u21_contrast:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const g3u21Chains = <String, CausalChainSpec>{
  'size': CausalChainSpec(title: '세포가 분열하는 까닭', nodes: [
    CausalNode(CausalRole.cause, '세포가 커짐', detail: '한 변이 1 cm → 2 cm → 3 cm로 커져요.'),
    CausalNode(CausalRole.process, '부피가 표면적보다 빨리 커짐', detail: '표면적은 2번, 부피는 3번 곱해요.'),
    CausalNode(CausalRole.process, '표면적 ÷ 부피 감소', detail: '6 → 3 → 2로 줄어 물질 교환이 불리해요.'),
    CausalNode(CausalRole.result, '일정 크기에서 분열', detail: '작은 세포 여러 개가 되어 몸이 자라요.'),
  ]),
  'mitosis': CausalChainSpec(title: '딸세포의 유전 정보가 같은 까닭', nodes: [
    CausalNode(CausalRole.cause, '간기에 DNA 복제', detail: '염색체 하나가 똑같은 염색 분체 두 가닥이 돼요.'),
    CausalNode(CausalRole.process, '중기에 가운데 한 줄', detail: '모든 염색체가 세포 가운데에 늘어서요.'),
    CausalNode(CausalRole.process, '후기에 염색 분체 분리', detail: '복사본이 양쪽으로 하나씩 가요.'),
    CausalNode(CausalRole.result, '같은 딸세포 2개', detail: '염색체 수와 유전 정보가 모세포와 같아요.'),
  ]),
  'meiosis': CausalChainSpec(title: '생식세포의 염색체 수가 절반인 까닭', nodes: [
    CausalNode(CausalRole.cause, '상동 염색체끼리 짝', detail: '1분열 전에 2가 염색체를 이뤄요.'),
    CausalNode(CausalRole.process, '1분열: 상동 염색체 분리', detail: '짝이 하나씩 나뉘어 4개 → 2개가 돼요.'),
    CausalNode(CausalRole.process, '2분열: 염색 분체 분리', detail: '복제 없이 나뉘어 수는 그대로예요.'),
    CausalNode(CausalRole.result, '절반인 딸세포 4개', detail: '수정하면 다시 원래 수가 돼요.'),
  ]),
  'cleave': CausalChainSpec(title: '난할에서 세포가 작아지는 까닭', nodes: [
    CausalNode(CausalRole.cause, '수정란이 빠르게 분열', detail: '분열과 분열 사이가 아주 짧아요.'),
    CausalNode(CausalRole.process, '세포가 자랄 틈이 없음', detail: '커지기 전에 다시 나뉘어요.'),
    CausalNode(CausalRole.process, '같은 크기를 나눠 가짐', detail: '전체 크기는 거의 그대로예요.'),
    CausalNode(CausalRole.result, '세포 수 증가 · 크기 감소', detail: '염색체 수는 46개 그대로예요.'),
  ]),
  'split': CausalChainSpec(title: '잡종 2대에서 주름진 완두가 다시 나타나는 까닭', nodes: [
    CausalNode(CausalRole.cause, '잡종 1대는 Rr', detail: 'r은 숨어 있을 뿐 사라지지 않았어요.'),
    CausalNode(CausalRole.process, 'R과 r이 나뉘어 들어감', detail: '생식세포의 반은 R, 반은 r이에요.'),
    CausalNode(CausalRole.process, '수정 때 아무렇게나 만남', detail: 'r과 r이 만나는 칸이 4칸 중 1칸이에요.'),
    CausalNode(CausalRole.result, '둥근 : 주름진 = 3 : 1', detail: 'rr만 주름진 모양으로 나타나요.'),
  ]),
  'pedigree': CausalChainSpec(title: '부착형 귓불이 열성인 까닭', nodes: [
    CausalNode(CausalRole.cause, '분리형 부모 3 · 4', detail: '두 사람 모두 부착형이 아니에요.'),
    CausalNode(CausalRole.process, '부착형 자녀 7', detail: '부모에게 없던 형질이 나타났어요.'),
    CausalNode(CausalRole.process, '부모가 a를 숨김', detail: '3과 4는 겉으로 분리형인 Aa예요.'),
    CausalNode(CausalRole.result, '부착형은 열성(aa)', detail: 'a끼리 만나야만 나타나요.'),
  ]),
  'answer': CausalChainSpec(title: '몸이 자라고 형질이 전해지는 까닭', nodes: [
    CausalNode(CausalRole.cause, '표면적 ÷ 부피의 한계', detail: '세포는 무작정 커질 수 없어요.'),
    CausalNode(CausalRole.process, '체세포 분열로 세포 수 증가', detail: '같은 정보를 가진 세포로 몸이 자라요.'),
    CausalNode(CausalRole.process, '생식세포 분열 + 수정', detail: '유전자 한 쌍을 하나씩 받아 다시 한 쌍이 돼요.'),
    CausalNode(CausalRole.result, '부모를 반씩 닮음', detail: '형제자매도 조금씩 달라요.'),
  ]),
};

const g3u21Contrasts = <String, CausalContrastSpec>{
  'homolog': CausalContrastSpec(
    situation: '분열을 앞둔 세포의 염색체를 보면',
    a: CausalContrastSide(title: '상동 염색체', rows: [('무엇', '모양 · 크기가 같은 한 쌍'), ('어디서 왔나', '아버지 하나 · 어머니 하나'), ('유전 정보', '다를 수 있음')]),
    b: CausalContrastSide(title: '염색 분체', rows: [('무엇', '한 염색체의 두 가닥'), ('어디서 왔나', '간기의 DNA 복제'), ('유전 정보', '같음')]),
    punch: '부모에게서 온 짝은 상동 염색체, 복사해서 생긴 짝은 염색 분체예요.',
  ),
  'cytokinesis': CausalContrastSpec(
    situation: '핵이 2개가 된 뒤 세포질이 나뉠 때',
    a: CausalContrastSide(title: '동물 세포', rows: [('나뉘는 방법', '세포막이 잘록하게 조여짐'), ('방향', '바깥 → 안쪽'), ('까닭', '세포벽이 없어 부드러움')]),
    b: CausalContrastSide(title: '식물 세포', rows: [('나뉘는 방법', '세포판이 생김'), ('방향', '안쪽 → 바깥'), ('까닭', '단단한 세포벽이 있음')]),
    punch: '세포벽이 있으면 조일 수 없어서 안에서부터 벽을 쌓아 나눠요.',
  ),
  'sex_link': CausalContrastSpec(
    situation: '유전자가 어느 염색체에 있느냐에 따라',
    a: CausalContrastSide(title: '상염색체 유전', rows: [('유전자 위치', '1 ~ 22번 염색체'), ('남녀 차이', '거의 없음'), ('예', '귓불 모양 · ABO 식 혈액형')]),
    b: CausalContrastSide(title: '반성 유전', rows: [('유전자 위치', 'X 염색체'), ('남녀 차이', '남자에게 더 많음'), ('예', '적록 색맹')]),
    punch: '남자는 X가 하나뿐이라 X에 있는 열성 형질이 그대로 드러나요.',
  ),
};
