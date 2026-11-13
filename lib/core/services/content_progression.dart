import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 학습 맵(연산·단어·문법·과학 등) 순차 해금 / 관리자 전체 해금.
///
/// 관리자([AdminConfig.isAdminEmail]): 전 노드 개방.
/// 비관리자·미로그인: 1단계부터 순서대로 — 이전 클리어 후에만 다음 해금.
abstract final class ContentProgression {
  /// 잠긴 노드 탭 시 스낵바/다이얼로그 문구.
  static const lockedMessageKo = '이전 단계를 먼저 클리어하세요.';

  /// prefs의 구글 이메일 + [AdminConfig] (미로그인이면 false → 순차).
  static bool unlockAll(SharedPreferences prefs) =>
      AdminConfig.isAdminFromPrefs(prefs);

  /// 숙제 진입으로 연 스테이지인지 (맵 영구 해금 아님).
  static bool homeworkAllows(String stageId) =>
      HomeworkPlaySession.allowsStage(stageId);

  /// 순차 해금을 건너뛰고 별로 직접 연 콘텐츠 id다.
  static Set<String> directUnlockIds(SharedPreferences prefs) =>
      (prefs.getStringList(StorageKeys.directContentUnlocksV1) ?? const [])
          .where((id) => id.isNotEmpty)
          .toSet();

  static bool isDirectlyUnlocked(SharedPreferences prefs, String contentId) =>
      directUnlockIds(prefs).contains(contentId);

  static Future<void> addDirectUnlock(
    SharedPreferences prefs,
    String contentId,
  ) async {
    final ids = directUnlockIds(prefs)..add(contentId);
    await prefs.setStringList(
      StorageKeys.directContentUnlocksV1,
      ids.toList(growable: false),
    );
  }

  /// 여러 콘텐츠 id를 한 번에 직접 해금 목록에 더한다. 별은 쓰지 않는다.
  static Future<void> addDirectUnlocks(
    SharedPreferences prefs,
    Iterable<String> contentIds,
  ) async {
    final ids = directUnlockIds(prefs)
      ..addAll(contentIds.where((id) => id.isNotEmpty));
    await prefs.setStringList(
      StorageKeys.directContentUnlocksV1,
      ids.toList(growable: false),
    );
  }

  /// 전체 트리 이용권 가격(만능별)을 기준으로 한 개별 해금 가격(만능별).
  ///
  /// 한 단계의 기준 몫을 전체 가격/활성 콘텐츠 수로 보고, 순차 진행의
  /// 이점을 포기하는 대신 약 2배를 받는다. 나눗셈 결과는 올림한다.
  static int directUnlockCost({
    required int wholeTreeCost,
    required int activeContentCount,
  }) {
    if (wholeTreeCost <= 0) return 1;
    if (activeContentCount <= 0) return wholeTreeCost * 2;
    return ((wholeTreeCost * 2) / activeContentCount).ceil().clamp(1, 999999);
  }

  /// 순서 목록에서 [index] 해금 여부.
  /// [isPrerequisiteCleared]는 바로 이전 인덱스(또는 스킵 후) 클리어 여부.
  static bool isSequentialIndexUnlocked({
    required int index,
    required bool unlockAll,
    required bool Function(int previousIndex) isPrerequisiteCleared,
  }) {
    if (unlockAll) return true;
    if (index <= 0) return true;
    return isPrerequisiteCleared(index - 1);
  }

  /// 구현된(또는 playable) 노드만 선행으로 본다 — 스텁은 건너뜀.
  static bool isUnlockedSkippingInactive({
    required int index,
    required int length,
    required bool unlockAll,
    required bool Function(int i) isActive,
    required bool Function(int i) isCleared,
  }) {
    if (unlockAll) return true;
    if (index <= 0 || index >= length) return index == 0;
    for (var j = index - 1; j >= 0; j--) {
      if (!isActive(j)) continue;
      return isCleared(j);
    }
    return true;
  }
}
