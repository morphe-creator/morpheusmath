import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';

export 'package:morpheusmath/features/social/data/social_integrated1_catalog.dart';
export 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';

/// 사회학습소에서 고르는 통합사회 책.
enum SocialBook {
  int1,
  int2;

  String get labelKo => switch (this) {
    SocialBook.int1 => '통합사회1',
    SocialBook.int2 => '통합사회2',
  };

  String get mapSubtitle => switch (this) {
    SocialBook.int1 => '통합사회1 · 인간, 행복, 자연, 문화, 공간',
    SocialBook.int2 => '통합사회2 · 인권, 정의, 경제, 평화, 미래',
  };

  List<SocialIntegratedArea> get areas => switch (this) {
    SocialBook.int1 => socialIntegrated1Areas,
    SocialBook.int2 => socialIntegrated2Areas,
  };
}

/// 단원 아이디로 노랑 별 트랙을 고른다.
LessonTrack socialTrackOf(String unitId) {
  if (unitId.startsWith(historyWorldIdPrefix)) return LessonTrack.historyWorld;
  return unitId.startsWith('INT1-')
      ? LessonTrack.socialInt1
      : LessonTrack.socialInt2;
}

/// 중등 세계사(HST3-) 단원인지. 통합사회 화면을 재사용할 때 갈라지는 기준.
bool isHistoryWorldUnitId(String? unitId) =>
    unitId != null && unitId.startsWith(historyWorldIdPrefix);

/// 이 단원의 학습 지도/개념/문제 경로 접두사.
String socialRouteBaseOf(String? unitId) => isHistoryWorldUnitId(unitId)
    ? AppRoutes.historyWorld
    : AppRoutes.socialIntegrated;

/// 이 단원의 별 장부 분류. 세계사는 역사 분류를 쓴다.
StarLedgerCategory socialLedgerCategoryOf(String? unitId) =>
    isHistoryWorldUnitId(unitId)
    ? StarLedgerCategory.historyLesson
    : StarLedgerCategory.socialLesson;

/// 그 단원이 속한 책의 트리자유이용권을 연 경우.
bool socialTreeOwned(LessonMasteryStore? store, String unitId) {
  if (store == null) return false;
  return store.ownsSocialTree(socialTrackOf(unitId));
}

SocialIntegratedUnit? socialIntegratedById(String id) =>
    socialIntegrated1ById(id) ??
    socialIntegrated2ById(id) ??
    historyWorldById(id);

SocialIntegratedUnit? socialIntegratedNext(String id) {
  if (id.startsWith(historyWorldIdPrefix)) return historyWorldNext(id);
  if (id.startsWith('INT1-')) return socialIntegrated1Next(id);
  return socialIntegrated2Next(id);
}
