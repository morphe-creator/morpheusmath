/// 「우리 고장 배치하기」 판 데이터. 새 단원 판은 여기에 [ElemSocTownPlanSpec] 하나를 더하면 된다.
///
/// 초3 1단원 판: 배경 `assets/images/social/elementary/town_map_g3u1.webp` (글자 없는 조감 지도 16:10).
/// ```
///   ▲북서: 뒷산·숲              ┃ 강(동쪽, 위→아래)
///   가운데: 평탄한 마을 구역    ┃ 다리 ← 큰길이 강을 건넘
///   ━━━━━━━ 큰길(외곽 간선도로) ━━━━━━━━┫
///   남쪽·남동쪽: 넓은 빈터(공장 적합)
/// ```
/// 부지 10곳의 좌표는 정규화(0~1, 왼쪽 위가 0,0)이고 그림에서 눈으로 맞췄다. 그림을 바꾸면 좌표도 같이 본다.
/// S 등급 예: 학교 산 아래 양지 · 집 조용한 마을 안쪽 · 공원 숲 옆 · 시장 마을 중심 · 병원 큰길 교차로 · 공장 남쪽 빈터(총점 100).
library;

import 'package:morpheusmath/features/social/elementary/domain/elem_soc_town_plan.dart';

/// 땅 성격 표시.
abstract final class ElemSocZone {
  static const quiet = 'quiet';
  static const center = 'center';
  static const roadside = 'roadside';
  static const outskirts = 'outskirts';
  static const riverside = 'riverside';
  static const downstream = 'downstream';
  static const upstream = 'upstream';
  static const scenic = 'scenic';
}

const _house = 'house';
const _school = 'school';
const _park = 'park';
const _market = 'market';
const _factory = 'factory';
const _hospital = 'hospital';

/// 가까움 기본 거리(지도 높이 = 1). 공장의 소음·연기는 더 멀리 퍼지므로 [_noiseReach]로 따로 적는다.
const _nearHome = 0.30;
const _noiseReach = 0.33;

const kElemSocTownPlanG3U1 = ElemSocTownPlanSpec(
  id: 'g3-soc-1-plan',
  unitId: 'g3-soc-1',
  title: '우리 고장 배치하기',
  intro: '넓은 지도에 건물 6개를 끌어다 놓아 보세요. 산·강·큰길을 살펴서 알맞은 곳을 고르면 주민들이 바로 말해 줘요. S 등급에 도전!',
  mapAsset: 'assets/images/social/elementary/town_map_g3u1.webp',
  mapAspect: 1.6,
  nearDist: _nearHome,
  labels: [
    ElemSocMapLabel('뒷산', 0.11, 0.30),
    ElemSocMapLabel('강', 0.87, 0.14),
    ElemSocMapLabel('큰길', 0.30, 0.67),
    ElemSocMapLabel('다리', 0.835, 0.455),
  ],
  lots: [
    ElemSocLot('foothill', 0.22, 0.38, '산 아래 양지', {ElemSocZone.quiet, ElemSocZone.scenic}),
    ElemSocLot('quiet', 0.35, 0.47, '조용한 마을 안쪽', {ElemSocZone.quiet}),
    ElemSocLot('woodside', 0.33, 0.24, '숲 옆 공원 터', {ElemSocZone.quiet, ElemSocZone.scenic}),
    ElemSocLot('center', 0.50, 0.40, '마을 중심', {ElemSocZone.center}),
    ElemSocLot('schoolsite', 0.50, 0.20, '학교 예정지', {ElemSocZone.quiet}),
    ElemSocLot('riverwalk', 0.72, 0.40, '강변 산책로',
        {ElemSocZone.riverside, ElemSocZone.scenic, ElemSocZone.upstream}),
    ElemSocLot('crossroad', 0.62, 0.48, '큰길 교차로', {ElemSocZone.roadside, ElemSocZone.center}),
    ElemSocLot('farside', 0.935, 0.38, '강 건너 도로변', {ElemSocZone.roadside, ElemSocZone.outskirts}),
    ElemSocLot('clearing', 0.55, 0.74, '남쪽 큰 빈터', {ElemSocZone.roadside, ElemSocZone.outskirts}),
    ElemSocLot('seclearing', 0.74, 0.86, '남동쪽 빈터', {ElemSocZone.outskirts, ElemSocZone.downstream}),
  ],
  buildings: [
    ElemSocBuilding(_house, '집', '🏠'),
    ElemSocBuilding(_school, '학교', '🏫'),
    ElemSocBuilding(_park, '공원', '🌳'),
    ElemSocBuilding(_market, '시장', '🛒'),
    ElemSocBuilding(_factory, '공장', '🏭'),
    ElemSocBuilding(_hospital, '병원', '🏥'),
  ],
  categories: [
    ElemSocPlanCategory('living', '주거 쾌적도', '🏡', base: 50),
    ElemSocPlanCategory('school', '통학 안전', '🎒', base: 40),
    ElemSocPlanCategory('economy', '교통·산업 효율', '🚚', base: 40),
  ],
  rules: [
    ElemSocPlanRule(
      id: 'house-factory',
      when: [ElemSocCond.near(_house, _factory, within: _noiseReach)],
      category: 'living',
      delta: -35,
      speaker: '주민',
      speakerEmoji: '🙍',
      say: '공장 연기와 소음 때문에 창문을 못 열겠어요!',
    ),
    ElemSocPlanRule(
      id: 'house-quiet',
      when: [ElemSocCond.inZone(_house, ElemSocZone.quiet)],
      category: 'living',
      delta: 15,
      speaker: '주민',
      speakerEmoji: '🙂',
      say: '조용하고 공기가 맑아서 살기 좋아요!',
    ),
    ElemSocPlanRule(
      id: 'school-near-house',
      when: [
        ElemSocCond.near(_school, _house),
        ElemSocCond.notInZone(_school, ElemSocZone.roadside),
        ElemSocCond.notNear(_school, _factory, within: _noiseReach),
      ],
      category: 'school',
      delta: 40,
      speaker: '학부모',
      speakerEmoji: '👩',
      say: '등하교 길이 가까워서 안심돼요!',
    ),
    ElemSocPlanRule(
      id: 'school-quiet',
      when: [ElemSocCond.inZone(_school, ElemSocZone.quiet)],
      category: 'school',
      delta: 20,
      speaker: '선생님',
      speakerEmoji: '🧑‍🏫',
      say: '조용해서 공부가 잘 돼요!',
    ),
    ElemSocPlanRule(
      id: 'school-factory',
      when: [ElemSocCond.near(_school, _factory, within: _noiseReach)],
      category: 'school',
      delta: -30,
      speaker: '선생님',
      speakerEmoji: '🧑‍🏫',
      say: '공장 소리가 커서 수업이 잘 안 들려요.',
    ),
    ElemSocPlanRule(
      id: 'school-roadside',
      when: [ElemSocCond.inZone(_school, ElemSocZone.roadside)],
      category: 'school',
      delta: -20,
      speaker: '학부모',
      speakerEmoji: '👩',
      say: '큰길에 차가 많아서 등굣길이 걱정돼요.',
    ),
    ElemSocPlanRule(
      id: 'park-school-house',
      when: [ElemSocCond.near(_park, _school), ElemSocCond.near(_park, _house)],
      category: 'living',
      delta: 25,
      speaker: '어린이',
      speakerEmoji: '🧒',
      say: '학교 끝나고 공원에서 놀 수 있어 좋아요!',
    ),
    ElemSocPlanRule(
      id: 'park-scenic',
      when: [ElemSocCond.inZone(_park, ElemSocZone.scenic)],
      category: 'living',
      delta: 10,
      speaker: '할아버지',
      speakerEmoji: '👴',
      say: '산이나 강이 보이는 곳이라 산책하기 좋아요!',
    ),
    ElemSocPlanRule(
      id: 'factory-outer-road',
      when: [ElemSocCond.inZone(_factory, ElemSocZone.roadside), ElemSocCond.inZone(_factory, ElemSocZone.outskirts)],
      category: 'economy',
      delta: 30,
      speaker: '상인',
      speakerEmoji: '🧑‍💼',
      say: '큰길 옆이라 물건 나르기가 편하고 마을 공기도 맑아요!',
    ),
    ElemSocPlanRule(
      id: 'factory-inner',
      when: [ElemSocCond.notInZone(_factory, ElemSocZone.outskirts)],
      category: 'economy',
      delta: -20,
      speaker: '상인',
      speakerEmoji: '🧑‍💼',
      say: '공장 트럭이 마을 안길로 다녀서 불편해요.',
    ),
    ElemSocPlanRule(
      id: 'factory-far-road',
      when: [ElemSocCond.inZone(_factory, ElemSocZone.outskirts), ElemSocCond.notInZone(_factory, ElemSocZone.roadside)],
      category: 'economy',
      delta: -10,
      speaker: '상인',
      speakerEmoji: '🧑‍💼',
      say: '큰길에서 멀어서 트럭이 한참 돌아가야 해요.',
    ),
    ElemSocPlanRule(
      id: 'factory-upstream',
      when: [ElemSocCond.inZone(_factory, ElemSocZone.upstream)],
      category: 'living',
      delta: -25,
      speaker: '할아버지',
      speakerEmoji: '👴',
      say: '강 위쪽에 공장이 있으면 강물이 더러워져요!',
    ),
    ElemSocPlanRule(
      id: 'market-center',
      when: [ElemSocCond.inZone(_market, ElemSocZone.center)],
      category: 'economy',
      delta: 30,
      speaker: '주민',
      speakerEmoji: '🙋',
      say: '시장이 마을 가운데 있어서 장 보러 가기 편해요!',
    ),
    ElemSocPlanRule(
      id: 'market-road',
      when: [ElemSocCond.inZone(_market, ElemSocZone.roadside)],
      category: 'economy',
      delta: 10,
      speaker: '상인',
      speakerEmoji: '🧑‍💼',
      say: '큰길 가까이라 물건을 싣고 오기 편해요.',
    ),
    ElemSocPlanRule(
      id: 'market-far',
      when: [ElemSocCond.notInZone(_market, ElemSocZone.center)],
      category: 'economy',
      delta: -10,
      speaker: '주민',
      speakerEmoji: '🙋',
      say: '시장이 한쪽 끝에 있어서 멀어요.',
    ),
    ElemSocPlanRule(
      id: 'hospital-center',
      when: [ElemSocCond.inZone(_hospital, ElemSocZone.center)],
      category: 'living',
      delta: 25,
      speaker: '할머니',
      speakerEmoji: '👵',
      say: '병원이 가까워서 아플 때 금방 갈 수 있어요!',
    ),
    ElemSocPlanRule(
      id: 'hospital-road',
      when: [ElemSocCond.inZone(_hospital, ElemSocZone.roadside)],
      category: 'living',
      delta: 10,
      speaker: '구급대원',
      speakerEmoji: '🚑',
      say: '큰길 옆이라 구급차가 빨리 올 수 있어요!',
    ),
    ElemSocPlanRule(
      id: 'hospital-far',
      when: [ElemSocCond.notInZone(_hospital, ElemSocZone.center)],
      category: 'living',
      delta: -10,
      speaker: '할머니',
      speakerEmoji: '👵',
      say: '병원이 멀어서 다니기 힘들어요.',
    ),
  ],
  wrapUp: '고장의 장소는 산·강·길 같은 땅의 모습을 살펴서, 사람들이 생활하기 편하고 안전하도록 알맞은 곳에 자리 잡아요.',
);

/// 단원 id → 마을 계획 판.
const kElemSocTownPlans = <String, ElemSocTownPlanSpec>{
  'g3-soc-1': kElemSocTownPlanG3U1,
};
