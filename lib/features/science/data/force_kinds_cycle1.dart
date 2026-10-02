import 'package:morpheusmath/features/science/data/force_mechanics_cycle2.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 힘역학 첫 층 — 중1 「힘의 종류」 장면.
/// 학년 칸막이가 아니라 입구 섬. F=ma 는 쓰지 않는다.
class ForceKindsCycle1 {
  ForceKindsCycle1._();

  static const zoneTitle = '힘역학 · 힘의 종류';
  static const zoneSubtitle = '밀고 당기는 느낌부터';

  static const feelTheoryId = 'P-ME-C1-01-T';
  static const feelPracticeId = 'P-ME-C1-01-P';
  static const gravityTheoryId = 'P-ME-C1-02-T';
  static const gravityPracticeId = 'P-ME-C1-02-P';
  static const elasticTheoryId = 'P-ME-C1-03-T';
  static const elasticPracticeId = 'P-ME-C1-03-P';
  static const frictionTheoryId = 'P-ME-C1-04-T';
  static const frictionPracticeId = 'P-ME-C1-04-P';
  static const arrowTheoryId = 'P-ME-C1-05-T';
  static const arrowPracticeId = 'P-ME-C1-05-P';
  static const netTheoryId = 'P-ME-C1-06-T';
  static const netPracticeId = 'P-ME-C1-06-P';
  static const composeTheoryId = 'P-ME-C1-07-T';
  static const composePracticeId = 'P-ME-C1-07-P';

  static const List<ScienceLevel> levels = [
    ScienceLevel(
      id: feelTheoryId,
      unitIndex: 1,
      kind: ScienceNodeKind.theory,
      titleKo: '힘의 느낌',
      subtitleKo: '모양이나 움직임을 바꾸는 원인',
      goalKo: '힘은 밀거나 당기는 것이고, 모양·빠르기·방향을 바꿀 수 있다는 이유를 읽는다.',
      playable: true,
    ),
    ScienceLevel(
      id: feelPracticeId,
      unitIndex: 1,
      kind: ScienceNodeKind.practice,
      titleKo: '힘의 느낌',
      subtitleKo: '밀기·당기기, 움직임이 바뀌는 자리',
      goalKo: '힘이 하는 일을 짧은 문제로 가른다.',
      playable: true,
    ),
    ScienceLevel(
      id: arrowTheoryId,
      unitIndex: 1,
      kind: ScienceNodeKind.theory,
      titleKo: '힘의 표시',
      subtitleKo: '작용점·크기·방향을 화살표로',
      goalKo: '시작점은 작용점, 길이는 세기, 끝은 방향인 까닭을 읽는다.',
      playable: true,
    ),
    ScienceLevel(
      id: arrowPracticeId,
      unitIndex: 1,
      kind: ScienceNodeKind.practice,
      titleKo: '힘의 표시',
      subtitleKo: '길이와 끝',
      goalKo: '화살표가 말해 주는 것을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: composeTheoryId,
      unitIndex: 1,
      kind: ScienceNodeKind.theory,
      titleKo: '힘의 합성',
      subtitleKo: '같은 줄에서 더하고 빼면 남는 한 힘',
      goalKo: '같은 방향은 더하고 반대는 뺀다. 합력이 0이면 평형이다.',
      playable: true,
    ),
    ScienceLevel(
      id: composePracticeId,
      unitIndex: 1,
      kind: ScienceNodeKind.practice,
      titleKo: '힘의 합성',
      subtitleKo: '같은 방향, 반대 방향, 평형',
      goalKo: '합친 힘의 크기와 방향을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-C1-07-A',
      unitIndex: 1,
      kind: ScienceNodeKind.advanced,
      titleKo: '힘의 합성',
      subtitleKo: '심화 1',
      goalKo: '세 힘·반대 손을 한 줄로 합친다.',
      playable: true,
    ),
    ScienceLevel(
      id: gravityTheoryId,
      unitIndex: 1,
      kind: ScienceNodeKind.theory,
      titleKo: '중력',
      subtitleKo: '지구가 아래로 당긴다',
      goalKo: '질량은 얼마나 있는지, 무게는 당기는 힘이라는 말을 섞지 않는다.',
      playable: true,
    ),
    ScienceLevel(
      id: gravityPracticeId,
      unitIndex: 1,
      kind: ScienceNodeKind.practice,
      titleKo: '중력',
      subtitleKo: '얼마나 있는지와 당기는 힘',
      goalKo: '질량과 무게를 장면으로 가른다.',
      playable: true,
    ),
    ScienceLevel(
      id: elasticTheoryId,
      unitIndex: 1,
      kind: ScienceNodeKind.theory,
      titleKo: '탄성력',
      subtitleKo: '늘인 만큼 되돌리려 한다',
      goalKo: '방향은 변형의 반대, 세기는 늘어난 길이에 비례함을 읽는다. F=−kx 이름은 부르지 않는다.',
      playable: true,
    ),
    ScienceLevel(
      id: elasticPracticeId,
      unitIndex: 1,
      kind: ScienceNodeKind.practice,
      titleKo: '탄성력',
      subtitleKo: '되돌리는 방향과 세기',
      goalKo: '늘인 쪽과 미는 쪽, 길이가 배가 되면 힘도 배가 됨을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: frictionTheoryId,
      unitIndex: 1,
      kind: ScienceNodeKind.theory,
      titleKo: '마찰력',
      subtitleKo: '미끄러움을 막는 손',
      goalKo: '마찰은 반대 방향이고, 무게와 거칠기에 따라 세기가 달라짐을 읽는다.',
      playable: true,
    ),
    ScienceLevel(
      id: frictionPracticeId,
      unitIndex: 1,
      kind: ScienceNodeKind.practice,
      titleKo: '마찰력',
      subtitleKo: '멈추게도 걷게도',
      goalKo: '마찰이 멈추게도, 걷게도 한다는 장면을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: netTheoryId,
      unitIndex: 1,
      kind: ScienceNodeKind.theory,
      titleKo: '알짜힘과 운동',
      subtitleKo: '남는 힘이 속력·방향을 가르는 이유',
      goalKo: '알짜힘 0이면 정지 또는 등속. 나란하면 속력, 수직이면 방향, 비스듬하면 둘 다. F=ma는 쓰지 않는다.',
      playable: true,
    ),
    ScienceLevel(
      id: netPracticeId,
      unitIndex: 1,
      kind: ScienceNodeKind.practice,
      titleKo: '알짜힘과 운동',
      subtitleKo: '0일 때와 나란·수직·비스듬',
      goalKo: '알짜힘이 운동을 어떻게 바꾸는지 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-C1-06-A',
      unitIndex: 1,
      kind: ScienceNodeKind.advanced,
      titleKo: '알짜힘과 운동',
      subtitleKo: '심화 1',
      goalKo: '여러 힘이 남을 때와 평형이 깨지는 자리를 숫자로 가른다.',
      playable: true,
    ),
  ];

  static ScienceLevel? byId(String id) {
    for (final level in levels) {
      if (level.id == id) return level;
    }
    return null;
  }

  static String topicIdOf(String levelId) {
    if (levelId.endsWith('-T') ||
        levelId.endsWith('-P') ||
        levelId.endsWith('-L') ||
        levelId.endsWith('-A')) {
      return levelId.substring(0, levelId.length - 2);
    }
    return levelId;
  }
}

/// 맵에 심어 둔 힘역학 별. 왼쪽이 힘의 종류, 오른쪽이 등가속 가로수.
class ForceMechanicsPlanted {
  ForceMechanicsPlanted._();

  static List<ScienceLevel> get levels => [
        ...ForceKindsCycle1.levels,
        ...ForceMechanicsCycle2.levels,
      ];

  static ScienceLevel? byId(String id) {
    return ForceKindsCycle1.byId(id) ?? ForceMechanicsCycle2.byId(id);
  }
}