/// 「매일 화분 키우기」 원고: 오늘의 식물 한 컷(퀴즈·발견), 관찰 일지 칩, 배지, 초3→초6 회고 카드.
///
/// 글은 모두 해요체, 한 줄 34자 이하예요. 퀴즈 그림은 정답 단서가 없는 중립 장면
/// ([PlantScene.wholePlant] · [PlantScene.magnifier])만 써요.
library;

import 'package:morpheusmath/features/science/elementary/domain/elem_sci_plant_models.dart';

enum PlantTopic {
  photosynthesis('광합성'),
  transpiration('증산'),
  root('뿌리'),
  stem('줄기'),
  leaf('잎'),
  seed('씨앗의 조건');

  const PlantTopic(this.label);
  final String label;
}

/// 한 컷 그림 장면. 퀴즈에는 [neutral] 장면만 써요.
enum PlantScene {
  wholePlant,
  magnifier,
  sunLeaf,
  rootSoil,
  stemPipe,
  leafVapor,
  seedSprout,
  flowerFruit;

  bool get neutral => this == wholePlant || this == magnifier;
}

class PlantCard {
  const PlantCard({
    required this.id,
    required this.topic,
    required this.minStage,
    required this.prompt,
    this.choices = const [],
    this.answer = 0,
    required this.explain,
    required this.scene,
  });

  final String id;
  final PlantTopic topic;
  final PlantStage minStage;

  /// 퀴즈 질문 또는 발견 제목.
  final String prompt;

  /// 비어 있으면 「발견」 카드예요.
  final List<String> choices;
  final int answer;
  final String explain;
  final PlantScene scene;

  bool get isQuiz => choices.isNotEmpty;
}

const _seed = PlantStage.seed;
const _coty = PlantStage.cotyledon;
const _leaf = PlantStage.trueLeaf;
const _stem = PlantStage.stem;
const _flower = PlantStage.flower;
const _fruit = PlantStage.fruit;

/// 오늘의 식물 한 컷 풀(28장). 단계에 맞는 카드만 나와요.
const List<PlantCard> kPlantCards = [
  // 씨앗의 조건
  PlantCard(id: 'pc-seed-q1', topic: PlantTopic.seed, minStage: _seed, prompt: '씨가 싹 트려면 꼭 있어야 하는 것은?',
      choices: ['알맞은 물', '밝은 전등 불빛', '큰 소리 음악'], answer: 0,
      explain: '씨는 물을 머금어야 싹이 터요.', scene: PlantScene.magnifier),
  PlantCard(id: 'pc-seed-q2', topic: PlantTopic.seed, minStage: _seed, prompt: '아주 추운 냉장고 속 씨는 어떻게 될까요?',
      choices: ['잘 싹 트지 않아요', '더 빨리 싹 터요'], answer: 0,
      explain: '씨가 싹 트려면 알맞은 온도가 필요해요.', scene: PlantScene.magnifier),
  PlantCard(id: 'pc-seed-d1', topic: PlantTopic.seed, minStage: _seed, prompt: '씨가 통통하게 부풀어요',
      explain: '물을 머금은 씨는 껍질이 부드러워져요.', scene: PlantScene.seedSprout),
  PlantCard(id: 'pc-seed-d2', topic: PlantTopic.seed, minStage: _seed, prompt: '싹 틀 때는 빛이 없어도 돼요',
      explain: '씨 속 양분으로 처음 싹을 틔워요.', scene: PlantScene.seedSprout),
  PlantCard(id: 'pc-seed-q3', topic: PlantTopic.seed, minStage: _fruit, prompt: '거둔 씨를 내년에 심으려면?',
      choices: ['잘 말려서 보관해요', '물에 계속 담가 둬요'], answer: 0,
      explain: '마른 씨는 쉬면서 봄을 기다려요.', scene: PlantScene.magnifier),
  // 뿌리
  PlantCard(id: 'pc-root-q1', topic: PlantTopic.root, minStage: _seed, prompt: '씨에서 가장 먼저 나오는 것은?',
      choices: ['뿌리', '꽃', '열매'], answer: 0,
      explain: '뿌리가 먼저 나와 물을 찾아 내려가요.', scene: PlantScene.magnifier),
  PlantCard(id: 'pc-root-q2', topic: PlantTopic.root, minStage: _coty, prompt: '흙 속 물을 빨아들이는 곳은 어디일까요?',
      choices: ['잎', '뿌리', '꽃'], answer: 1,
      explain: '뿌리털이 흙 속 물을 빨아들여요.', scene: PlantScene.wholePlant),
  PlantCard(id: 'pc-root-d1', topic: PlantTopic.root, minStage: _coty, prompt: '뿌리도 숨을 쉬어요',
      explain: '물이 너무 많으면 뿌리가 숨이 차요.', scene: PlantScene.rootSoil),
  PlantCard(id: 'pc-root-d2', topic: PlantTopic.root, minStage: _leaf, prompt: '뿌리는 식물을 꽉 붙잡아요',
      explain: '바람이 불어도 쓰러지지 않게 받쳐요.', scene: PlantScene.rootSoil),
  PlantCard(id: 'pc-root-q3', topic: PlantTopic.root, minStage: _stem, prompt: '화분 받침에 물이 고이면 어떻게 할까요?',
      choices: ['그대로 둬요', '고인 물을 버려요'], answer: 1,
      explain: '고인 물을 버려야 뿌리가 숨을 쉬어요.', scene: PlantScene.wholePlant),
  // 줄기
  PlantCard(id: 'pc-stem-q1', topic: PlantTopic.stem, minStage: _leaf, prompt: '뿌리가 빨아들인 물은 어디로 올라갈까요?',
      choices: ['줄기를 따라 잎으로', '흙 밖으로 바로'], answer: 0,
      explain: '줄기는 물이 지나가는 길이에요.', scene: PlantScene.wholePlant),
  PlantCard(id: 'pc-stem-d1', topic: PlantTopic.stem, minStage: _leaf, prompt: '줄기 속에는 물길이 있어요',
      explain: '물은 가는 관을 따라 위로 올라가요.', scene: PlantScene.stemPipe),
  PlantCard(id: 'pc-stem-q2', topic: PlantTopic.stem, minStage: _stem, prompt: '강낭콩 덩굴이 막대를 감는 까닭은?',
      choices: ['몸을 받쳐 위로 자라려고', '물을 마시려고'], answer: 0,
      explain: '줄기는 식물을 받쳐 높이 자라게 해요.', scene: PlantScene.magnifier),
  PlantCard(id: 'pc-stem-d2', topic: PlantTopic.stem, minStage: _stem, prompt: '줄기는 햇빛 쪽으로 기울어요',
      explain: '잎이 햇빛을 더 많이 받으려는 거예요.', scene: PlantScene.sunLeaf),
  // 잎
  PlantCard(id: 'pc-leaf-q1', topic: PlantTopic.leaf, minStage: _coty, prompt: '떡잎은 몇 장 나왔을까요?',
      choices: ['한 장', '두 장', '다섯 장'], answer: 1,
      explain: '강낭콩 떡잎은 두 장이에요.', scene: PlantScene.magnifier),
  PlantCard(id: 'pc-leaf-d1', topic: PlantTopic.leaf, minStage: _coty, prompt: '떡잎은 도시락이에요',
      explain: '떡잎 속 양분으로 본잎이 나와요.', scene: PlantScene.seedSprout),
  PlantCard(id: 'pc-leaf-q2', topic: PlantTopic.leaf, minStage: _leaf, prompt: '본잎이 나면 떡잎은 어떻게 될까요?',
      choices: ['점점 시들어요', '더 커져서 꽃이 돼요'], answer: 0,
      explain: '양분을 다 쓴 떡잎은 시들어 떨어져요.', scene: PlantScene.wholePlant),
  PlantCard(id: 'pc-leaf-d2', topic: PlantTopic.leaf, minStage: _stem, prompt: '잎은 서로 겹치지 않게 나요',
      explain: '잎마다 햇빛을 골고루 받으려는 거예요.', scene: PlantScene.sunLeaf),
  // 광합성
  PlantCard(id: 'pc-photo-q1', topic: PlantTopic.photosynthesis, minStage: _coty, prompt: '잎이 양분을 만들 때 꼭 필요한 것은?',
      choices: ['햇빛', '어둠', '소금'], answer: 0,
      explain: '잎은 햇빛을 받아 양분을 만들어요.', scene: PlantScene.wholePlant),
  PlantCard(id: 'pc-photo-d1', topic: PlantTopic.photosynthesis, minStage: _leaf, prompt: '잎은 작은 양분 공장이에요',
      explain: '빛·물·공기로 양분을 만드는 일을 해요.', scene: PlantScene.sunLeaf),
  PlantCard(id: 'pc-photo-q2', topic: PlantTopic.photosynthesis, minStage: _leaf, prompt: '그늘에만 둔 식물은 어떻게 될까요?',
      choices: ['잎이 연하고 가늘게 자라요', '더 진한 초록이 돼요'], answer: 0,
      explain: '빛이 모자라면 양분을 잘 못 만들어요.', scene: PlantScene.magnifier),
  PlantCard(id: 'pc-photo-d2', topic: PlantTopic.photosynthesis, minStage: _stem, prompt: '잎이 만든 양분은 온몸으로 가요',
      explain: '양분은 줄기를 지나 뿌리·꽃·열매로 가요.', scene: PlantScene.stemPipe),
  PlantCard(id: 'pc-photo-q3', topic: PlantTopic.photosynthesis, minStage: _flower, prompt: '꽃과 열매를 키우는 양분은 어디서 왔을까요?',
      choices: ['잎이 만든 양분', '화분 받침의 물'], answer: 0,
      explain: '잎에서 만든 양분이 열매를 키워요.', scene: PlantScene.wholePlant),
  // 증산
  PlantCard(id: 'pc-trans-d1', topic: PlantTopic.transpiration, minStage: _leaf, prompt: '잎에서 물이 날아가요',
      explain: '잎의 작은 구멍으로 물이 빠져나가요.', scene: PlantScene.leafVapor),
  PlantCard(id: 'pc-trans-q1', topic: PlantTopic.transpiration, minStage: _stem, prompt: '잎에 비닐봉지를 씌우면 무엇이 생길까요?',
      choices: ['작은 물방울', '모래알', '아무것도 없어요'], answer: 0,
      explain: '잎에서 나온 물이 물방울로 맺혀요.', scene: PlantScene.magnifier),
  PlantCard(id: 'pc-trans-q2', topic: PlantTopic.transpiration, minStage: _stem, prompt: '햇볕 좋은 날 흙이 빨리 마르는 까닭은?',
      choices: ['잎으로 물이 많이 빠져나가서', '흙이 물을 먹어 버려서'], answer: 0,
      explain: '해가 좋으면 증산이 활발해져요.', scene: PlantScene.wholePlant),
  // 꽃·열매
  PlantCard(id: 'pc-fruit-d1', topic: PlantTopic.seed, minStage: _flower, prompt: '꽃이 진 자리에 열매가 생겨요',
      explain: '꽃은 씨를 만들려고 피어요.', scene: PlantScene.flowerFruit),
  PlantCard(id: 'pc-fruit-q1', topic: PlantTopic.seed, minStage: _fruit, prompt: '강낭콩 꼬투리 속에는 무엇이 있을까요?',
      choices: ['새 씨', '뿌리', '흙'], answer: 0,
      explain: '꼬투리 속 씨가 다시 한살이를 시작해요.', scene: PlantScene.magnifier),
];

PlantCard? plantCardById(String? id) {
  for (final c in kPlantCards) {
    if (c.id == id) return c;
  }
  return null;
}

/// 단계에 맞는 카드 가운데 아직 안 본 것을 날짜에 따라 골라요(같은 날은 늘 같은 카드).
PlantCard pickPlantCard({required PlantStage stage, required int day, required List<String> seen, int salt = 0}) {
  final pool = [for (final c in kPlantCards) if (c.minStage.index <= stage.index) c];
  // 지금 단계에 새로 열린 카드를 먼저 보여 줘요.
  pool.sort((a, b) => b.minStage.index.compareTo(a.minStage.index));
  final fresh = [for (final c in pool) if (!seen.contains(c.id)) c];
  final list = fresh.isNotEmpty ? fresh : pool;
  if (fresh.isNotEmpty) {
    // 새 카드 중 가장 높은 단계 묶음에서 날마다 돌려 가며 골라요.
    final top = list.first.minStage;
    final group = [for (final c in list) if (c.minStage == top) c];
    return group[(day + salt) % group.length];
  }
  return list[(day + salt) % list.length];
}

// ───────────────────────── 관찰 일지 ─────────────────────────

class PlantMoodChip {
  const PlantMoodChip(this.emoji, this.label);
  final String emoji;
  final String label;
}

const List<PlantMoodChip> kPlantMoodChips = [
  PlantMoodChip('😊', '기뻐요'),
  PlantMoodChip('😮', '놀라워요'),
  PlantMoodChip('🤔', '궁금해요'),
  PlantMoodChip('🥰', '사랑스러워요'),
  PlantMoodChip('😟', '걱정돼요'),
];

/// 단계별 짧은 문장 칩(+ 언제나 쓸 수 있는 칩).
List<String> plantSentenceChips(PlantStage stage, PlantHealth health) {
  final byStage = switch (stage) {
    PlantStage.seed => ['흙이 조용해요', '씨가 부풀었을까?', '싹이 기다려져요'],
    PlantStage.cotyledon => ['떡잎 두 장이 나왔어요', '떡잎이 통통해요', '흙을 뚫고 나왔어요'],
    PlantStage.trueLeaf => ['본잎이 새로 났어요', '잎 모양이 달라요', '떡잎이 작아졌어요'],
    PlantStage.stem => ['줄기가 쑥 자랐어요', '잎이 많아졌어요', '햇빛 쪽으로 기울어요'],
    PlantStage.flower => ['꽃봉오리가 생겼어요', '꽃이 활짝 피었어요', '꽃 냄새를 맡았어요'],
    PlantStage.fruit => ['열매가 열렸어요', '열매 속 씨가 궁금해요', '씨를 거둘 거예요'],
  };
  final byHealth = switch (health) {
    PlantHealth.happy => '잎이 반짝반짝해요',
    PlantHealth.thirsty || PlantHealth.dry => '잎이 축 처졌어요',
    PlantHealth.soggy => '흙이 너무 축축해요',
    PlantHealth.pale => '잎 색이 연해요',
  };
  return [...byStage, byHealth];
}

const plantMemoMaxLength = 40;

// ───────────────────────── 배지 ─────────────────────────

class PlantBadge {
  const PlantBadge(this.id, this.name, this.line);
  final String id;
  final String name;
  final String line;
}

String plantStageBadgeId(PlantStage s) => 'stage-${s.name}';

const List<PlantBadge> kPlantBadges = [
  PlantBadge('stage-seed', '씨앗 심기', '화분에 씨를 심었어요.'),
  PlantBadge('stage-cotyledon', '떡잎 발견', '떡잎이 나온 날을 지켜봤어요.'),
  PlantBadge('stage-trueLeaf', '본잎 탐정', '떡잎과 다른 본잎을 찾았어요.'),
  PlantBadge('stage-stem', '쑥쑥 줄기', '줄기가 자라는 것을 기록했어요.'),
  PlantBadge('stage-flower', '꽃 피움', '꽃봉오리와 꽃을 만났어요.'),
  PlantBadge('stage-fruit', '씨앗 수확', '한살이를 끝까지 돌봤어요.'),
  PlantBadge('streak-3', '3일 연속 돌봄', '사흘 내리 화분을 돌봤어요.'),
  PlantBadge('streak-7', '7일 연속 돌봄', '일주일 내리 화분을 돌봤어요.'),
  PlantBadge('rescue', '다시 살린 손', '시든 식물을 다시 살렸어요.'),
  PlantBadge('quiz-5', '한 컷 박사', '한 컷 퀴즈를 5번 맞혔어요.'),
];

PlantBadge? plantBadgeById(String id) {
  for (final b in kPlantBadges) {
    if (b.id == id) return b;
  }
  return null;
}

// ───────────────────────── 초3 → 초6 회고 ─────────────────────────

/// 초6 「식물의 구조와 기능」 개념과 잇는 회고 카드.
class PlantRetroCard {
  const PlantRetroCard({
    required this.id,
    required this.g6ConceptId,
    required this.title,
    required this.then,
    required this.now,
    required this.scene,
  });

  final String id;

  /// 이어지는 초6 개념 id(화면에는 보이지 않아요).
  final String g6ConceptId;
  final String title;

  /// 초3 때 내가 한 일(화분 기록으로 채워요).
  final String then;

  /// 초6에서 배우는 원리.
  final String now;
  final PlantScene scene;
}

/// 화분 기록으로 회고 카드 5장을 만들어요.
List<PlantRetroCard> buildPlantRetroCards(PlantPot pot) {
  final name = pot.species.name;
  final watered = pot.careDays;
  final h = pot.height;
  final lv = pot.leaves;
  return [
    PlantRetroCard(
      id: 'retro-root',
      g6ConceptId: 'g6-plant-s1',
      title: '내가 준 물은 뿌리가 마셨어요',
      then: '초3 때 $name에게 $watered일 동안 물을 줬어요.',
      now: '뿌리는 물을 흡수하고 식물을 받쳐요.',
      scene: PlantScene.rootSoil,
    ),
    PlantRetroCard(
      id: 'retro-stem',
      g6ConceptId: 'g6-plant-s2',
      title: '키가 자란 건 줄기 덕분이에요',
      then: '$name 키가 $h칸까지 자랐어요.',
      now: '줄기는 물과 양분이 오가는 통로예요.',
      scene: PlantScene.stemPipe,
    ),
    PlantRetroCard(
      id: 'retro-leaf',
      g6ConceptId: 'g6-plant-s3',
      title: '초록 잎은 양분 공장이에요',
      then: '창가에서 잎이 $lv장까지 늘었어요.',
      now: '잎은 빛으로 양분을 만들어요(광합성).',
      scene: PlantScene.sunLeaf,
    ),
    PlantRetroCard(
      id: 'retro-vapor',
      g6ConceptId: 'g6-plant-s4',
      title: '흙이 마른 까닭을 찾았어요',
      then: '해가 좋은 날엔 흙이 금방 말랐어요.',
      now: '잎에서 물이 빠져나가요(증산 작용).',
      scene: PlantScene.leafVapor,
    ),
    PlantRetroCard(
      id: 'retro-seed',
      g6ConceptId: 'g6-plant-s5',
      title: '꽃은 씨를 만들려고 피었어요',
      then: pot.stage == PlantStage.fruit
          ? '${pot.species.fruitName} 속 새 씨를 거뒀어요.'
          : '꽃이 핀 뒤를 다시 지켜봐요.',
      now: '열매는 씨를 지키고 퍼뜨려요.',
      scene: PlantScene.flowerFruit,
    ),
  ];
}

/// 회고에 쓸 화분: 다 키운 화분 가운데 가장 먼저 키운 것(보관함 → 지금 화분 순),
/// 다 키운 화분이 없으면 가장 오래 돌본 화분.
PlantPot? pickRetroPot(List<PlantPot> archive, PlantPot? active) {
  final all = [...archive, ?active];
  for (final p in all) {
    if (p.finished) return p;
  }
  if (all.isEmpty) return null;
  var best = all.first;
  for (final p in all) {
    if (p.careDays > best.careDays) best = p;
  }
  return best;
}
