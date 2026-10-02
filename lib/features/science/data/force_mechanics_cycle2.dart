import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 힘역학 순환2 — 「등가속 · 가로수」 실험 섬.
/// 그래프 섬 x-t/v-t 는 PhysicsForest._motion 의 P-ME-C2-05/06.
class ForceMechanicsCycle2 {
  ForceMechanicsCycle2._();

  static const topicTitle = '등가속 · 가로수';
  static const zoneTitle = '힘역학 · 움직임';
  static const zoneSubtitle = '등가속 · 가로수';

  static const theoryId = 'P-ME-C2-03-T';
  static const labId = 'P-ME-C2-03-L';
  static const practiceId = 'P-ME-C2-03-P';
  static const advancedId = 'P-ME-C2-03-A';

  static const List<ScienceLevel> levels = [
    ScienceLevel(
      id: theoryId,
      unitIndex: 2,
      kind: ScienceNodeKind.theory,
      titleKo: topicTitle,
      subtitleKo: '창밖으로 가로수가 같은 간격으로 스친다',
      goalKo: '이미 달릴 때의 초기속도와, 힘이 일정하면 속도가 매 초 같은 크기로 불어난다는 뜻을 이야기로 읽는다.',
      playable: true,
    ),
    ScienceLevel(
      id: labId,
      unitIndex: 2,
      kind: ScienceNodeKind.lab,
      titleKo: topicTitle,
      subtitleKo: '자동차는 화면에 고정, 가로수가 속도만큼 흘러간다',
      goalKo: '힘·질량·마찰·초기속도를 바꾸며 가로수가 스치는 박자를 본다.',
      playable: true,
    ),
    ScienceLevel(
      id: practiceId,
      unitIndex: 2,
      kind: ScienceNodeKind.practice,
      titleKo: topicTitle,
      subtitleKo: '질량을 두 배로, 등속과 정지',
      goalKo: '실험에서 본 것으로 가속도·등속·정지를 예측한다.',
      playable: true,
    ),
    ScienceLevel(
      id: advancedId,
      unitIndex: 2,
      kind: ScienceNodeKind.advanced,
      titleKo: topicTitle,
      subtitleKo: '심화 1',
      goalKo: 'v-t 넓이와 s=t² 자리를 등속과 가른다.',
      playable: true,
    ),
  ];

  static ScienceLevel? byId(String id) {
    for (final level in levels) {
      if (level.id == id) return level;
    }
    return null;
  }

  static CartLabPane paneForId(String id) {
    return switch (id) {
      practiceId => CartLabPane.practice,
      theoryId => CartLabPane.concept,
      _ => CartLabPane.experiment,
    };
  }
}
