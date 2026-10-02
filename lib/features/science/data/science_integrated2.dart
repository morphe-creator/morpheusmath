import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고1 통합과학2의 첫 진입 뼈대.
/// 영역별 내용을 한 번에 늘리지 않고, 단원 단위로 검수하며 확장한다.
class ScienceIntegrated2 {
  ScienceIntegrated2._();

  static const firstTopicId = 'IS2-CD-01';

  static List<ScienceLevel> get changeAndDiversity => [
        ScienceLevel(
          id: '$firstTopicId-T',
          unitIndex: 41,
          kind: ScienceNodeKind.theory,
          titleKo: '지질 시대 환경 변화와 생물다양성',
          subtitleKo: '시간의 기록에서 다양성 보전까지',
          goalKo: '지질 시대의 환경 변화와 생물다양성 자료를 연결하고, 다양성을 지켜야 하는 이유를 설명한다.',
          playable: true,
          schoolStage: ScienceSchoolStage.high,
          course: ScienceCourse.integratedScience2,
          domainKo: '변화와 다양성',
          unitTitleKo: '지질 시대 환경 변화와 생물다양성',
          achievementStandards: const ['지질 시대의 환경 변화와 생물다양성의 변화를 설명한다.'],
        ),
        ScienceLevel(
          id: '$firstTopicId-P',
          unitIndex: 41,
          kind: ScienceNodeKind.practice,
          titleKo: '지질 시대 환경 변화와 생물다양성',
          subtitleKo: '연대표·화석 자료·보전 판단',
          goalKo: '연대표와 자료를 읽고 환경 변화, 생물다양성, 보전 방법을 근거와 함께 고른다.',
          playable: true,
          schoolStage: ScienceSchoolStage.high,
          course: ScienceCourse.integratedScience2,
          domainKo: '변화와 다양성',
          unitTitleKo: '지질 시대 환경 변화와 생물다양성',
          achievementStandards: const ['지질 시대의 환경 변화와 생물다양성의 변화를 설명한다.'],
        ),
      ];

  static List<ScienceMapZone> get zones => [
        ScienceMapZone(
          id: 'integrated-science2-change',
          titleKo: '통합과학2 · 변화와 다양성',
          subtitleKo: '지질 시대의 기록에서 생물다양성 보전까지',
          accentValue: 0xFF8E7CC3,
          levels: changeAndDiversity,
        ),
      ];

  static ScienceLevel? byId(String id) {
    for (final level in changeAndDiversity) {
      if (level.id == id) return level;
    }
    return null;
  }
}
