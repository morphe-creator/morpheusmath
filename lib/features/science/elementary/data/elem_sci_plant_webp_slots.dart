// 생성 파일: plant_mission/tool/gen_plant_webp.py — 손으로 고치지 마세요(Ready 집합만 PC에서 관리).
// 「매일 화분 키우기」 WebP 슬롯 맵. 파일을 넣은 id를 [kElemSciPlantWebpReady]에 추가하면 그림이 바뀌어요.
library;

const String kElemSciPlantWebpBase = 'assets/images/science/elementary/plant_mission';

/// 슬롯 72개: id → 경로.
const Map<String, String> kElemSciPlantWebpSlots = {
  'plant-bean-seed': 'assets/images/science/elementary/plant_mission/stage/bean_seed.webp',
  'plant-bean-cotyledon': 'assets/images/science/elementary/plant_mission/stage/bean_cotyledon.webp',
  'plant-bean-trueLeaf': 'assets/images/science/elementary/plant_mission/stage/bean_trueLeaf.webp',
  'plant-bean-stem': 'assets/images/science/elementary/plant_mission/stage/bean_stem.webp',
  'plant-bean-flower': 'assets/images/science/elementary/plant_mission/stage/bean_flower.webp',
  'plant-bean-fruit': 'assets/images/science/elementary/plant_mission/stage/bean_fruit.webp',
  'plant-balsam-seed': 'assets/images/science/elementary/plant_mission/stage/balsam_seed.webp',
  'plant-balsam-cotyledon': 'assets/images/science/elementary/plant_mission/stage/balsam_cotyledon.webp',
  'plant-balsam-trueLeaf': 'assets/images/science/elementary/plant_mission/stage/balsam_trueLeaf.webp',
  'plant-balsam-stem': 'assets/images/science/elementary/plant_mission/stage/balsam_stem.webp',
  'plant-balsam-flower': 'assets/images/science/elementary/plant_mission/stage/balsam_flower.webp',
  'plant-balsam-fruit': 'assets/images/science/elementary/plant_mission/stage/balsam_fruit.webp',
  'plant-sunflower-seed': 'assets/images/science/elementary/plant_mission/stage/sunflower_seed.webp',
  'plant-sunflower-cotyledon': 'assets/images/science/elementary/plant_mission/stage/sunflower_cotyledon.webp',
  'plant-sunflower-trueLeaf': 'assets/images/science/elementary/plant_mission/stage/sunflower_trueLeaf.webp',
  'plant-sunflower-stem': 'assets/images/science/elementary/plant_mission/stage/sunflower_stem.webp',
  'plant-sunflower-flower': 'assets/images/science/elementary/plant_mission/stage/sunflower_flower.webp',
  'plant-sunflower-fruit': 'assets/images/science/elementary/plant_mission/stage/sunflower_fruit.webp',
  'plant-prop-watering_can': 'assets/images/science/elementary/plant_mission/prop/watering_can.webp',
  'plant-prop-window_sun': 'assets/images/science/elementary/plant_mission/prop/window_sun.webp',
  'plant-prop-shade': 'assets/images/science/elementary/plant_mission/prop/shade.webp',
  'plant-prop-saucer_drain': 'assets/images/science/elementary/plant_mission/prop/saucer_drain.webp',
  'plant-prop-journal': 'assets/images/science/elementary/plant_mission/prop/journal.webp',
  'plant-prop-magnifier': 'assets/images/science/elementary/plant_mission/prop/magnifier.webp',
  'plant-prop-ruler_blocks': 'assets/images/science/elementary/plant_mission/prop/ruler_blocks.webp',
  'plant-prop-badge_frame': 'assets/images/science/elementary/plant_mission/prop/badge_frame.webp',
  'plant-cover-bean': 'assets/images/science/elementary/plant_mission/cover/bean.webp',
  'plant-cover-balsam': 'assets/images/science/elementary/plant_mission/cover/balsam.webp',
  'plant-cover-sunflower': 'assets/images/science/elementary/plant_mission/cover/sunflower.webp',
  'plant-badge-stage-seed': 'assets/images/science/elementary/plant_mission/badge/stage-seed.webp',
  'plant-badge-stage-cotyledon': 'assets/images/science/elementary/plant_mission/badge/stage-cotyledon.webp',
  'plant-badge-stage-trueLeaf': 'assets/images/science/elementary/plant_mission/badge/stage-trueLeaf.webp',
  'plant-badge-stage-stem': 'assets/images/science/elementary/plant_mission/badge/stage-stem.webp',
  'plant-badge-stage-flower': 'assets/images/science/elementary/plant_mission/badge/stage-flower.webp',
  'plant-badge-stage-fruit': 'assets/images/science/elementary/plant_mission/badge/stage-fruit.webp',
  'plant-badge-streak-3': 'assets/images/science/elementary/plant_mission/badge/streak-3.webp',
  'plant-badge-streak-7': 'assets/images/science/elementary/plant_mission/badge/streak-7.webp',
  'plant-badge-rescue': 'assets/images/science/elementary/plant_mission/badge/rescue.webp',
  'plant-badge-quiz-5': 'assets/images/science/elementary/plant_mission/badge/quiz-5.webp',
  'plant-card-pc-seed-q1': 'assets/images/science/elementary/plant_mission/card/pc-seed-q1.webp',
  'plant-card-pc-seed-q2': 'assets/images/science/elementary/plant_mission/card/pc-seed-q2.webp',
  'plant-card-pc-seed-d1': 'assets/images/science/elementary/plant_mission/card/pc-seed-d1.webp',
  'plant-card-pc-seed-d2': 'assets/images/science/elementary/plant_mission/card/pc-seed-d2.webp',
  'plant-card-pc-seed-q3': 'assets/images/science/elementary/plant_mission/card/pc-seed-q3.webp',
  'plant-card-pc-root-q1': 'assets/images/science/elementary/plant_mission/card/pc-root-q1.webp',
  'plant-card-pc-root-q2': 'assets/images/science/elementary/plant_mission/card/pc-root-q2.webp',
  'plant-card-pc-root-d1': 'assets/images/science/elementary/plant_mission/card/pc-root-d1.webp',
  'plant-card-pc-root-d2': 'assets/images/science/elementary/plant_mission/card/pc-root-d2.webp',
  'plant-card-pc-root-q3': 'assets/images/science/elementary/plant_mission/card/pc-root-q3.webp',
  'plant-card-pc-stem-q1': 'assets/images/science/elementary/plant_mission/card/pc-stem-q1.webp',
  'plant-card-pc-stem-d1': 'assets/images/science/elementary/plant_mission/card/pc-stem-d1.webp',
  'plant-card-pc-stem-q2': 'assets/images/science/elementary/plant_mission/card/pc-stem-q2.webp',
  'plant-card-pc-stem-d2': 'assets/images/science/elementary/plant_mission/card/pc-stem-d2.webp',
  'plant-card-pc-leaf-q1': 'assets/images/science/elementary/plant_mission/card/pc-leaf-q1.webp',
  'plant-card-pc-leaf-d1': 'assets/images/science/elementary/plant_mission/card/pc-leaf-d1.webp',
  'plant-card-pc-leaf-q2': 'assets/images/science/elementary/plant_mission/card/pc-leaf-q2.webp',
  'plant-card-pc-leaf-d2': 'assets/images/science/elementary/plant_mission/card/pc-leaf-d2.webp',
  'plant-card-pc-photo-q1': 'assets/images/science/elementary/plant_mission/card/pc-photo-q1.webp',
  'plant-card-pc-photo-d1': 'assets/images/science/elementary/plant_mission/card/pc-photo-d1.webp',
  'plant-card-pc-photo-q2': 'assets/images/science/elementary/plant_mission/card/pc-photo-q2.webp',
  'plant-card-pc-photo-d2': 'assets/images/science/elementary/plant_mission/card/pc-photo-d2.webp',
  'plant-card-pc-photo-q3': 'assets/images/science/elementary/plant_mission/card/pc-photo-q3.webp',
  'plant-card-pc-trans-d1': 'assets/images/science/elementary/plant_mission/card/pc-trans-d1.webp',
  'plant-card-pc-trans-q1': 'assets/images/science/elementary/plant_mission/card/pc-trans-q1.webp',
  'plant-card-pc-trans-q2': 'assets/images/science/elementary/plant_mission/card/pc-trans-q2.webp',
  'plant-card-pc-fruit-d1': 'assets/images/science/elementary/plant_mission/card/pc-fruit-d1.webp',
  'plant-card-pc-fruit-q1': 'assets/images/science/elementary/plant_mission/card/pc-fruit-q1.webp',
  'plant-retro-root': 'assets/images/science/elementary/plant_mission/retro/retro-root.webp',
  'plant-retro-stem': 'assets/images/science/elementary/plant_mission/retro/retro-stem.webp',
  'plant-retro-leaf': 'assets/images/science/elementary/plant_mission/retro/retro-leaf.webp',
  'plant-retro-vapor': 'assets/images/science/elementary/plant_mission/retro/retro-vapor.webp',
  'plant-retro-seed': 'assets/images/science/elementary/plant_mission/retro/retro-seed.webp',
};

/// 실제로 파일을 넣은 슬롯 id. 비어 있으면 모든 그림이 CustomPaint 폴백이에요.
const Set<String> kElemSciPlantWebpReady = <String>{};

/// Ready에 있는 슬롯만 경로를 돌려줘요(없으면 null → 폴백).
String? elemSciPlantWebpFor(String slotId) =>
    kElemSciPlantWebpReady.contains(slotId) ? kElemSciPlantWebpSlots[slotId] : null;

String plantStageSlot(String speciesId, String stageName) => 'plant-$speciesId-$stageName';
String plantPropSlot(String prop) => 'plant-prop-$prop';
String plantCardSlot(String cardId) => 'plant-card-$cardId';
String plantBadgeSlot(String badgeId) => 'plant-badge-$badgeId';
String plantRetroSlot(String retroId) => 'plant-$retroId';
String plantCoverSlot(String speciesId) => 'plant-cover-$speciesId';
