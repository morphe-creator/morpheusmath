/// 중사1-10 도시화와 도시 문제, 자원의 분포와 갈등 — 공통 인과 장치(원인 사슬 · 대비 · 만약 ~라면?) 데이터.
/// 원고에서 `그림: ext:ur_chain:이름,보일칸수` · `ext:ur_contrast:이름` · `ext:ur_whatif:이름` 으로 쓴다.
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';

const ms110Chains = <String, CausalChainSpec>{
  'pull': CausalChainSpec(title: '사람들이 도시로 모이는 까닭', nodes: [
    CausalNode(CausalRole.cause, '공업의 발달', detail: '1960년대부터 공장과 회사가 도시에 많이 세워졌어요.'),
    CausalNode(CausalRole.process, '도시에 일자리', detail: '일할 곳이 도시에 모이니 일자리를 찾는 사람도 도시로 가요.'),
    CausalNode(CausalRole.process, '이촌향도', detail: '촌락의 젊은이들이 도시로 옮겨 가요. 학교 · 병원 · 상점도 따라 늘어요.'),
    CausalNode(CausalRole.result, '빠른 도시화', detail: '짧은 기간에 인구의 90% 넘게가 도시 지역에 살게 되었어요.'),
  ]),
  'problem': CausalChainSpec(title: '도시 문제가 생기는 까닭', nodes: [
    CausalNode(CausalRole.cause, '사람이 빨리 몰림', detail: '짧은 시간에 많은 사람과 자동차가 도시에 모여요.'),
    CausalNode(CausalRole.process, '집 · 길 · 시설이 모자람', detail: '집과 도로, 상하수도를 짓는 속도가 사람이 느는 속도를 따라가지 못해요.'),
    CausalNode(CausalRole.process, '주택 · 교통 · 환경 문제', detail: '집값이 오르고, 길이 막히고, 공기가 탁해지고, 열섬이 생겨요.'),
    CausalNode(CausalRole.result, '해결 노력', detail: '주택 공급 · 대중교통 · 녹지 늘리기 · 도시 재생'),
  ]),
  'climate': CausalChainSpec(title: '도시와 기후 위기', nodes: [
    CausalNode(CausalRole.cause, '사람 · 건물 · 자동차가 모임', detail: '도시는 에너지를 아주 많이 쓰는 곳이에요.'),
    CausalNode(CausalRole.process, '화석 연료를 태움', detail: '전기와 연료 대부분을 석탄 · 석유 · 천연가스에서 얻어요.'),
    CausalNode(CausalRole.process, '온실가스가 늘어남', detail: '태울 때 나온 이산화 탄소가 지구를 덥게 해요.'),
    CausalNode(CausalRole.result, '기후 위기', detail: '폭염과 집중 호우 같은 극한 날씨가 잦아져요.'),
  ]),
  'import': CausalChainSpec(title: '자원을 사 오는 까닭과 걱정', nodes: [
    CausalNode(CausalRole.cause, '자원은 고르게 없음', detail: '석유는 페르시아만 둘레처럼 일부 지역에 몰려 있어요.'),
    CausalNode(CausalRole.process, '우리 땅엔 적고 많이 씀', detail: '우리나라는 자원이 적은데 공업과 생활에 많이 써요.'),
    CausalNode(CausalRole.process, '대부분 수입', detail: '에너지의 90% 넘게, 곡물의 다섯에 넷쯤을 사 와요.'),
    CausalNode(CausalRole.result, '바깥 사정에 흔들림', detail: '사 오는 나라의 전쟁 · 사고 · 흉년에 값과 공급이 흔들려요.'),
  ]),
  'decide': CausalChainSpec(title: '개발과 보존이 부딪칠 때', nodes: [
    CausalNode(CausalRole.cause, '개발 계획', detail: '케이블카 · 간척처럼 일자리와 편리함을 주는 계획이 나와요.'),
    CausalNode(CausalRole.process, '환경 영향 평가', detail: '자연과 주민에게 어떤 영향이 있을지 미리 조사해요.'),
    CausalNode(CausalRole.process, '함께 따지고 대화', detail: '주민 · 전문가 · 환경 단체가 이익과 피해를 함께 따져요.'),
    CausalNode(CausalRole.result, '지속 가능한 결정', detail: '지금 세대와 미래 세대 모두를 생각한 길을 골라요.'),
  ]),
  'regen': CausalChainSpec(title: '도시 재생이 지역을 살리는 까닭', nodes: [
    CausalNode(CausalRole.cause, '쇠퇴', detail: '공장이 닫고 빈집 · 빈 가게가 늘어 사람이 떠나요.'),
    CausalNode(CausalRole.process, '주민이 함께 계획', detail: '주민 · 예술가 · 지방 자치 단체가 함께 무엇을 살릴지 정해요.'),
    CausalNode(CausalRole.process, '지역 특색 살리기', detail: '골목 · 강 · 옛 공장에 문화와 새 쓰임을 더해요.'),
    CausalNode(CausalRole.result, '다시 찾는 지역', detail: '사람이 찾아오고 일자리가 생겨 주민의 삶이 나아져요.'),
  ]),
  'local': CausalChainSpec(title: '우리 동네 문제 해결 순서', nodes: [
    CausalNode(CausalRole.cause, '문제 찾기', detail: '불편하거나 위험한 곳을 찾아요.'),
    CausalNode(CausalRole.process, '까닭 조사', detail: '언제 · 어디서 · 얼마나 · 왜 그런지 살펴보고 기록해요.'),
    CausalNode(CausalRole.process, '방안 찾기', detail: '까닭을 막는 방법을 찾고, 관공서에 요청할 것도 정리해요.'),
    CausalNode(CausalRole.process, '실천 · 알리기', detail: '요청하고, 캠페인으로 이웃과 함께 실천해요.'),
    CausalNode(CausalRole.result, '돌아보기', detail: '정말 나아졌는지 확인하고 다음 방법을 고쳐요.'),
  ]),
};

const ms110Contrasts = <String, CausalContrastSpec>{
  'dev': CausalContrastSpec(
    situation: '같은 「도시 문제」라도 나라마다 다를 때',
    a: CausalContrastSide(title: '개발도상국 도시', rows: [
      ('도시화 속도', '짧은 기간에 아주 빠르게'),
      ('먼저 생긴 것', '시설보다 사람이 먼저 늘어남'),
      ('대표 문제', '주택 부족 · 불량 주거 지역 · 교통 혼잡'),
      ('필요한 노력', '집 · 상하수도 · 도로 늘리기'),
    ]),
    b: CausalContrastSide(title: '선진국 도시', rows: [
      ('도시화 속도', '오랜 기간에 걸쳐 천천히'),
      ('먼저 생긴 것', '오래전에 지은 시설이 낡음'),
      ('대표 문제', '시설 노후 · 옛 도심 쇠퇴'),
      ('필요한 노력', '도시 재생 · 시설 고치기'),
    ]),
    punch: '도시화가 얼마나 빨랐는지를 보면 그 도시의 문제와 필요한 노력이 보여요.',
  ),
  'tidal': CausalContrastSpec(
    situation: '서해안의 넓은 갯벌 앞에서',
    a: CausalContrastSide(title: '메워서 개발할 때', rows: [
      ('얻는 것', '농경지 · 산업 단지 · 일자리'),
      ('잃는 것', '갯벌 생물 · 철새 쉼터 · 바닷물 정화'),
      ('영향이 닿는 곳', '우리 지역 · 철새가 오가는 먼 나라'),
      ('되돌리기', '한 번 메우면 되돌리기 어려움'),
    ]),
    b: CausalContrastSide(title: '그대로 지킬 때', rows: [
      ('얻는 것', '생태 관광 · 갯벌 어업 · 깨끗한 바다'),
      ('잃는 것', '새 땅과 공장에서 얻을 이익'),
      ('영향이 닿는 곳', '우리 지역 · 세계의 철새와 생태계'),
      ('되돌리기', '나중에 다시 고를 수 있음'),
    ]),
    punch: '정답은 하나가 아니에요. 얻는 것과 잃는 것을 함께 따지고, 미래 세대의 몫도 생각해요.',
  ),
};

/// 자동차 출근 비율 [car](0~100)과 버스 전용 차로 · 자전거 도로 켬([lanes])에 따라 실제로 자동차를 타는 비율(경향).
/// 길이 생기면 자동차를 타던 사람 열에 셋이 버스와 자전거로 옮겨 간다고 본다.
int ms110CarShare(double car, bool lanes) => lanes ? car.round() - (car * .3).round() : car.round();

/// 출퇴근 혼잡(0~100, 경향).
int ms110Jam(double car, bool lanes) => ms110CarShare(car, lanes);

/// 출퇴근 온실가스(0~100, 경향). 버스도 연료를 쓰므로 바닥은 10.
int ms110Co2(double car, bool lanes) => 10 + (ms110CarShare(car, lanes) * .9).round();

/// 한 지역에서 사 오는 비율 [share](0~100)과 비축 켬([stock])에 따라, 그 지역의 배가 끊긴 첫 달에 모자라는 양(%, 경향).
int ms110Shortage(double share, bool stock) => stock ? (share * .4).round() : share.round();

String _level(double d) => d >= 60 ? '큼' : (d >= 30 ? '보통' : '작음');

final ms110WhatIfs = <String, CausalWhatIfSpec>{
  'commute': CausalWhatIfSpec(
    title: '만약 자동차 출근이 줄어들면?',
    knobs: const [
      CausalKnob(label: '자동차로 출근하는 사람의 비율', min: 0, max: 100, divisions: 10, initial: 70, unit: '%'),
      CausalKnob(label: '버스 전용 차로 · 자전거 도로', toggle: true),
    ],
    gauges: [
      CausalGauge(label: '출퇴근 혼잡', value: (v) => ms110Jam(v[0], v[1] >= .5).toDouble(), max: 100, format: _level),
      CausalGauge(label: '온실가스', value: (v) => ms110Co2(v[0], v[1] >= .5).toDouble(), max: 100, format: _level),
    ],
    caption: (v) {
      final car = v[0].round();
      final lanes = v[1] >= .5;
      final real = ms110CarShare(v[0], lanes);
      if (lanes && real < car) return '길이 생기자 자동차를 타던 사람 일부가 버스와 자전거로 옮겨 실제 자동차는 $real%예요. 혼잡과 온실가스가 함께 줄었어요.';
      if (car >= 60) return '자동차 $car% → 같은 시간에 차가 몰려 길이 막히고, 태우는 연료도 많아요.';
      if (car <= 30) return '자동차 $car% → 길이 한산하고 온실가스도 적어요. 그 많은 사람을 버스와 자전거가 실어 나를 길이 있어야 해요.';
      return '자동차 $car% → 손잡이를 더 낮추거나, 버스 전용 차로와 자전거 도로를 켜 보세요.';
    },
    note: '경향을 보여 주는 그림이에요. 실제 값은 도시의 크기와 길에 따라 달라요.',
    goal: (v) => v[0] <= 40 && v[1] >= .5,
  ),
  'supply': CausalWhatIfSpec(
    title: '만약 한 지역의 배가 갑자기 끊기면?',
    knobs: const [
      CausalKnob(label: '한 지역에서 사 오는 비율', min: 0, max: 100, divisions: 10, initial: 70, unit: '%'),
      CausalKnob(label: '미리 쌓아 둔 비축', toggle: true),
    ],
    gauges: [
      CausalGauge(label: '첫 달에 모자라는 양', value: (v) => ms110Shortage(v[0], v[1] >= .5).toDouble(), max: 100, format: (d) => '${d.round()}%'),
      CausalGauge(label: '흔들림', value: (v) => ms110Shortage(v[0], v[1] >= .5).toDouble(), max: 100, format: _level),
    ],
    caption: (v) {
      final share = v[0].round();
      final stock = v[1] >= .5;
      final short = ms110Shortage(v[0], stock);
      if (stock) return '한 지역 $share%라도 비축을 꺼내 쓰니 첫 달에 모자라는 양이 $short%로 줄었어요.';
      if (share >= 50) return '한 지역 $share% → 그곳이 끊기면 $short%가 한꺼번에 모자라요. 공장과 자동차가 멈출 수 있어요.';
      return '한 지역 $share% → 여러 나라에서 나누어 사 오니, 한 곳이 끊겨도 모자라는 양이 $short%에 그쳐요.';
    },
    note: '경향을 보여 주는 그림이에요. 실제 비축량과 수입국은 해마다 달라요.',
    goal: (v) => v[0] <= 40 && v[1] >= .5,
  ),
};
