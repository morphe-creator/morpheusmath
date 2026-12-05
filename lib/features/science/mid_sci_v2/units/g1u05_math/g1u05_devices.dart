/// 중과 (5) 힘의 작용 — 공통 인과 장치(원인 사슬 · 대비) 데이터.
/// 원고에서 `그림: ext:u05_chain:이름` · `ext:u05_contrast:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const g1u05Chains = <String, CausalChainSpec>{
  'tug': CausalChainSpec(title: '줄이 꼼짝하지 않는 까닭', nodes: [
    CausalNode(CausalRole.cause, '두 팀이 400 N씩 당김', detail: '왼쪽 팀은 왼쪽으로, 오른쪽 팀은 오른쪽으로 당겨요.'),
    CausalNode(CausalRole.process, '크기는 같고 방향은 반대', detail: '두 힘이 한 줄 위, 같은 작용선에 있어요.'),
    CausalNode(CausalRole.process, '합력 = 400 − 400 = 0', detail: '반대 방향 두 힘은 빼서 합쳐요.'),
    CausalNode(CausalRole.result, '힘의 평형, 줄은 그대로', detail: '합력이 0이면 운동 상태가 바뀌지 않아요.'),
  ]),
  'book': CausalChainSpec(title: '책상 위 책이 가만히 있는 까닭', nodes: [
    CausalNode(CausalRole.cause, '지구가 책을 당김', detail: '중력 10 N이 아래로 작용해요.'),
    CausalNode(CausalRole.process, '책상이 책을 떠받침', detail: '책상이 위로 10 N만큼 밀어 올려요.'),
    CausalNode(CausalRole.process, '두 힘의 합력 = 0', detail: '크기가 같고 방향이 반대예요.'),
    CausalNode(CausalRole.result, '책은 정지해 있어요', detail: '힘을 받고 있지만 평형이라 움직이지 않아요.'),
  ]),
  'speed': CausalChainSpec(title: '페달을 밟으면 빨라지는 까닭', nodes: [
    CausalNode(CausalRole.cause, '운동 방향으로 힘을 줌', detail: '페달을 밟아 자전거를 앞으로 밀어요.'),
    CausalNode(CausalRole.process, '알짜힘이 앞쪽', detail: '여러 힘을 합쳐도 앞쪽 힘이 남아요.'),
    CausalNode(CausalRole.process, '속력이 커짐', detail: '운동 방향과 같은 쪽 알짜힘은 물체를 빠르게 해요.'),
    CausalNode(CausalRole.result, '운동 상태가 바뀜', detail: '알짜힘이 0이 아니면 운동 상태가 변해요.'),
  ]),
  'stop': CausalChainSpec(title: '굴러가던 공이 멈추는 까닭', nodes: [
    CausalNode(CausalRole.cause, '바닥이 공의 운동을 방해', detail: '마찰력이 운동 반대 방향으로 작용해요.'),
    CausalNode(CausalRole.process, '알짜힘이 뒤쪽', detail: '공을 미는 힘은 없고 마찰력만 남아요.'),
    CausalNode(CausalRole.process, '속력이 점점 줄어듦', detail: '운동 반대 방향 알짜힘은 물체를 느리게 해요.'),
    CausalNode(CausalRole.result, '공이 멈춰요', detail: '힘이 없어서가 아니라 마찰력이 있어서 멈춰요.'),
  ]),
  'moon': CausalChainSpec(title: '달에서 무게가 줄어드는 까닭', nodes: [
    CausalNode(CausalRole.cause, '달은 지구보다 작음', detail: '달의 질량은 지구보다 훨씬 작아요.'),
    CausalNode(CausalRole.process, '당기는 힘이 약함', detail: '달의 중력은 지구의 약 6분의 1이에요.'),
    CausalNode(CausalRole.process, '무게 = 중력의 크기', detail: '그래서 무게도 약 6분의 1이 돼요.'),
    CausalNode(CausalRole.result, '질량은 그대로', detail: '물질의 양은 어디서나 같아요.'),
  ]),
  'spring': CausalChainSpec(title: '늘어난 용수철이 손을 당기는 까닭', nodes: [
    CausalNode(CausalRole.cause, '손으로 용수철을 당김', detail: '용수철이 늘어나 모양이 바뀌어요.'),
    CausalNode(CausalRole.process, '원래 모양으로 돌아가려 함', detail: '탄성이 있는 물체의 성질이에요.'),
    CausalNode(CausalRole.process, '변형과 반대 방향의 힘', detail: '늘린 쪽과 반대로, 손 쪽을 당겨요.'),
    CausalNode(CausalRole.result, '탄성력', detail: '많이 늘일수록 탄성력도 커요.'),
  ]),
  'static': CausalChainSpec(title: '상자를 밀어도 꼼짝하지 않는 까닭', nodes: [
    CausalNode(CausalRole.cause, '상자를 3 N으로 밂', detail: '상자가 움직이려 해요.'),
    CausalNode(CausalRole.process, '바닥이 반대로 3 N', detail: '움직이려는 방향과 반대로 정지 마찰력이 생겨요.'),
    CausalNode(CausalRole.process, '합력 = 3 − 3 = 0', detail: '미는 힘과 마찰력이 평형이에요.'),
    CausalNode(CausalRole.result, '상자는 그대로', detail: '최대 정지 마찰력보다 세게 밀면 움직여요.'),
  ]),
  'ship': CausalChainSpec(title: '쇠로 만든 배가 물에 뜨는 까닭', nodes: [
    CausalNode(CausalRole.cause, '속이 빈 넓은 모양', detail: '같은 쇠라도 넓게 펴서 속을 비웠어요.'),
    CausalNode(CausalRole.process, '물에 잠기는 부피가 큼', detail: '배가 물을 넓게 밀어내요.'),
    CausalNode(CausalRole.process, '부력이 커짐', detail: '잠긴 부피가 클수록 부력이 커요.'),
    CausalNode(CausalRole.result, '부력 = 중력, 떠 있어요', detail: '두 힘이 평형이라 가라앉지 않아요.'),
  ]),
  'answer': CausalChainSpec(title: '줄다리기 줄이 움직이지 않는 까닭', nodes: [
    CausalNode(CausalRole.cause, '한 줄에 두 힘', detail: '두 팀이 같은 크기로 반대 방향으로 당겨요.'),
    CausalNode(CausalRole.process, '알짜힘 = 0', detail: '크기 같고 · 방향 반대 · 같은 작용선 · 한 물체'),
    CausalNode(CausalRole.process, '힘의 평형', detail: '힘을 받아도 운동 상태가 바뀌지 않아요.'),
    CausalNode(CausalRole.result, '줄은 정지', detail: '한 팀이 더 세면 알짜힘이 생겨 줄이 끌려가요.'),
  ]),
};

const g1u05Contrasts = <String, CausalContrastSpec>{
  'mass_weight': CausalContrastSpec(
    situation: '같은 사과를 지구와 달에서 재면',
    a: CausalContrastSide(title: '질량', rows: [('뜻', '물체가 가진 물질의 양'), ('단위', 'g · kg'), ('재는 도구', '윗접시저울 · 전자저울'), ('달에서', '그대로')]),
    b: CausalContrastSide(title: '무게', rows: [('뜻', '물체에 작용하는 중력의 크기'), ('단위', 'N(뉴턴)'), ('재는 도구', '용수철저울'), ('달에서', '약 6분의 1')]),
    punch: '장소가 바뀌면 무게만 달라지고, 질량은 그대로예요.',
  ),
  'balance_net': CausalContrastSpec(
    situation: '물체에 작용하는 힘을 모두 합하면',
    a: CausalContrastSide(title: '알짜힘 = 0 (평형)', rows: [('정지한 물체', '계속 정지'), ('움직이는 물체', '같은 빠르기로 똑바로'), ('예', '책상 위 책 · 팽팽한 줄다리기')]),
    b: CausalContrastSide(title: '알짜힘 ≠ 0', rows: [('정지한 물체', '움직이기 시작'), ('움직이는 물체', '속력이나 방향이 바뀜'), ('예', '페달 밟기 · 브레이크 · 핸들 꺾기')]),
    punch: '운동 상태를 바꾸는 것은 힘 하나하나가 아니라 알짜힘이에요.',
  ),
  'static_kinetic': CausalContrastSpec(
    situation: '무거운 상자를 점점 세게 밀면',
    a: CausalContrastSide(title: '정지 마찰력', rows: [('언제', '물체가 아직 움직이지 않을 때'), ('크기', '미는 힘과 같음(평형)'), ('밀면 밀수록', '최대 정지 마찰력까지 커짐')]),
    b: CausalContrastSide(title: '운동 마찰력', rows: [('언제', '물체가 미끄러지는 동안'), ('크기', '거의 일정'), ('밀면 밀수록', '더 커지지 않음')]),
    punch: '움직이기 직전의 마찰력이 가장 커서, 처음 밀 때가 제일 힘들어요.',
  ),
  'float_sink': CausalContrastSpec(
    situation: '물에 넣은 물체 두 개를 비교하면',
    a: CausalContrastSide(title: '물에 뜨는 나무토막', rows: [('부력과 중력', '부력 = 중력'), ('알짜힘', '0 (평형)'), ('예', '배 · 구명조끼 · 통나무')]),
    b: CausalContrastSide(title: '가라앉는 돌', rows: [('부력과 중력', '부력 < 중력'), ('알짜힘', '아래쪽'), ('예', '돌 · 쇠구슬 · 닻')]),
    punch: '물속 물체도 부력을 받아요. 중력보다 작으면 가라앉을 뿐이에요.',
  ),
};
