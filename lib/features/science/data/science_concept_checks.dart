import 'package:morpheusmath/features/science/data/science_buoyancy_check_sources.dart';
import 'package:morpheusmath/features/science/data/science_density_check_sources.dart';
import 'package:morpheusmath/features/science/data/science_item_registry.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 이론 노드의 「개념 문제」용 문항 모음.
///
/// 연습 문항 목록과 따로 두는 등록부다. 연습·대결의 문항 목록과 id가 겹치지 않으며
/// `ScienceItemSources.all`에도 넣지 않는다. 지금은 밀도(P-FL-01)와 부력(P-FL-03)에 쓴다.
class ScienceConceptChecks {
  ScienceConceptChecks._();

  /// 개념 문제 소스를 따로 모은 등록부.
  static final ScienceItemRegistry registry =
      ScienceItemRegistry([
        ...ScienceDensityCheckSources.all,
        ...ScienceBuoyancyCheckSources.all,
      ]);

  /// 새 별 흐름(개념 선소모·합산 정산)을 쓰는 단원.
  static const Set<String> pilotTopicIds = {'P-FL-01', 'P-FL-03'};

  /// 개념 문제 id인지.
  static bool isCheckId(String id) => registry.sourceFor(id) != null;

  /// 개념 문제를 이번 세션 값으로 만든다. 모르는 id면 null.
  static SciencePredictItem? itemFor(String id) =>
      registry.materialize(id)?.item;

  /// 한 단원의 개념 문제 id 전부(쪽 순서).
  static List<String> idsOfTopic(String topicId) => [
        for (final id in registry.slotIds)
          if (id.startsWith('$topicId-K-')) id,
      ];

  /// 시범 단원 노드인지: 이론 노드·연습 노드의 레벨 id로 판정한다.
  static bool isPilotConceptLevel(String levelId) =>
      pilotTopicIds.any((t) => levelId == '$t-T');

  static bool isPilotPracticeLevel(String levelId) =>
      pilotTopicIds.any((t) => levelId == '$t-P');

  /// 레벨 id에서 단원 id를 얻는다(`P-FL-01-T` → `P-FL-01`). 시범 단원이 아니면 null.
  static String? pilotTopicOf(String levelId) {
    for (final t in pilotTopicIds) {
      if (levelId == '$t-T' || levelId == '$t-P') return t;
    }
    return null;
  }

  /// 개념 문제 개수(밀도·부력 모두 13개).
  static int countOf(String topicId) => idsOfTopic(topicId).length;
}
