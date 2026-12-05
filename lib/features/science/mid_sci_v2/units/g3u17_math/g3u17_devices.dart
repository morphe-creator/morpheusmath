/// 중과 (17) 날씨와 기후변화 — 공통 인과 장치(원인 사슬 · 대비) 데이터.
/// 원고에서 `그림: ext:u17_chain:이름` · `ext:u17_contrast:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const g3u17Chains = <String, CausalChainSpec>{
  'balance': CausalChainSpec(title: '햇볕 아래 미끄럼틀의 온도가 더 오르지 않는 까닭', nodes: [
    CausalNode(CausalRole.cause, '햇빛을 흡수함', detail: '흡수하는 만큼 온도가 올라가요.'),
    CausalNode(CausalRole.process, '뜨거울수록 더 많이 방출', detail: '스스로 내보내는 에너지가 늘어요.'),
    CausalNode(CausalRole.process, '흡수량 = 방출량', detail: '들어오는 만큼 나가요.'),
    CausalNode(CausalRole.result, '온도가 일정(복사 평형)', detail: '지구의 평균 기온도 이렇게 유지돼요.'),
  ]),
  'greenhouse': CausalChainSpec(title: '온실 효과가 지구를 따뜻하게 하는 까닭', nodes: [
    CausalNode(CausalRole.cause, '지표가 지구 복사 에너지를 방출', detail: '데워진 땅과 바다가 에너지를 내보내요.'),
    CausalNode(CausalRole.process, '온실 기체가 흡수', detail: '수증기 · 이산화 탄소 · 메테인이 붙잡아요.'),
    CausalNode(CausalRole.process, '지표 쪽으로 다시 방출', detail: '일부가 땅으로 되돌아와요.'),
    CausalNode(CausalRole.result, '평균 기온 약 15 °C', detail: '온실 기체가 없으면 약 −18 °C예요.'),
  ]),
  'circ': CausalChainSpec(title: '대기 대순환이 생기는 까닭', nodes: [
    CausalNode(CausalRole.cause, '저위도는 에너지가 남음', detail: '햇빛을 똑바로 받아요.'),
    CausalNode(CausalRole.process, '고위도는 에너지가 모자람', detail: '햇빛이 비스듬히 넓게 퍼져요.'),
    CausalNode(CausalRole.process, '공기가 돌며 열을 옮김', detail: '세 순환이 이어달리기해요.'),
    CausalNode(CausalRole.result, '위도별 기온이 거의 일정', detail: '지상에는 무역풍 · 편서풍 · 극동풍이 불어요.'),
  ]),
  'cloud': CausalChainSpec(title: '공기가 올라가면 구름이 생기는 까닭', nodes: [
    CausalNode(CausalRole.cause, '공기 덩어리가 올라감', detail: '산비탈 · 데워진 땅 · 전선에서 올라가요.'),
    CausalNode(CausalRole.process, '단열 팽창', detail: '위로 갈수록 기압이 낮아 부풀어요.'),
    CausalNode(CausalRole.process, '온도가 내려가 이슬점에 이름', detail: '100 m마다 약 1 °C씩 내려가요.'),
    CausalNode(CausalRole.result, '응결해 구름이 생김', detail: '응결핵에 물방울이 맺혀요.'),
  ]),
  'breeze': CausalChainSpec(title: '맑은 낮에 해풍이 부는 까닭', nodes: [
    CausalNode(CausalRole.cause, '육지가 바다보다 빨리 데워짐', detail: '모래는 뜨겁고 바닷물은 시원해요.'),
    CausalNode(CausalRole.process, '육지 위 공기가 올라감', detail: '육지 쪽 기압이 낮아져요.'),
    CausalNode(CausalRole.process, '바다 쪽 기압이 상대적으로 높음', detail: '공기는 고기압에서 저기압으로 가요.'),
    CausalNode(CausalRole.result, '바다 → 육지 해풍', detail: '밤에는 반대로 육풍이 불어요.'),
  ]),
  'answer': CausalChainSpec(title: '지구의 기온이 유지되고 날씨가 생기는 까닭', nodes: [
    CausalNode(CausalRole.cause, '흡수 = 방출(복사 평형)', detail: '온실 효과로 평균 약 15 °C예요.'),
    CausalNode(CausalRole.process, '에너지가 곳마다 다름', detail: '위도 · 땅과 바다에 따라 달라요.'),
    CausalNode(CausalRole.process, '공기가 움직임', detail: '대기 대순환 · 바람 · 기단과 전선'),
    CausalNode(CausalRole.result, '구름 · 비 · 눈', detail: '올라간 공기가 식어 응결해요.'),
  ]),
};

const g3u17Contrasts = <String, CausalContrastSpec>{
  'effect': CausalContrastSpec(
    situation: '대기 속 온실 기체가 하는 일을 보면',
    a: CausalContrastSide(title: '온실 효과', rows: [('무엇', '지구 복사를 흡수 · 재방출'), ('결과', '평균 약 15 °C 유지'), ('좋고 나쁨', '생물이 살 수 있게 해 줌')]),
    b: CausalContrastSide(title: '지구 온난화', rows: [('무엇', '온실 기체가 늘어 온실 효과 강화'), ('결과', '평균 기온 상승'), ('좋고 나쁨', '해수면 상승 · 기상 이변')]),
    punch: '온실 효과는 지구의 담요이고, 지구 온난화는 그 담요가 너무 두꺼워진 거예요.',
  ),
  'front': CausalContrastSpec(
    situation: '찬 공기와 따뜻한 공기가 만날 때',
    a: CausalContrastSide(title: '한랭 전선', rows: [('누가 미나', '찬 공기가 파고듦'), ('구름 · 비', '적운형 · 좁은 곳 소나기'), ('지나간 뒤', '기온이 내려감')]),
    b: CausalContrastSide(title: '온난 전선', rows: [('누가 미나', '따뜻한 공기가 타고 오름'), ('구름 · 비', '층운형 · 넓은 곳 이슬비'), ('지나간 뒤', '기온이 올라감')]),
    punch: '경계면이 가파르면 소나기, 완만하면 이슬비예요.',
  ),
};
