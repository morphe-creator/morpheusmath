/// 고3 「기하」 단원 완료 보상 어댑터(호롱의 구슬 + 공용 플레이 아이템 드랍 훅).
///
/// - 대상: 이차곡선(h3-conic) · 평면벡터(h3-vec) · 공간도형과 공간좌표(h3-space) 세 단원의 대단원 평가.
/// - 시점: 그 단원의 대단원 평가를 처음 통과했을 때(난이도 무관, 단원마다 한 번). 같은 단원을 다시 통과해도
///   [dedupeKeyOf]로 지갑이 중복을 거른다.
/// - 연결: 이 파일은 Riverpod · SharedPreferences를 모른다. 호출하는 화면이
///   `ref.read(horongOrbControllerProvider.notifier).earn`(시그니처 `Future<bool> Function(int, {required String reason, String? dedupeKey})`)과
///   공용 플레이 아이템 지급 함수(있으면)를 넘긴다. 플레이 아이템 지갑이 아직 없으면 [dropItem]을 null로 두면 된다.
/// - 학년 제한: 호출하는 쪽이 `GradeRewardPolicy.eligible(prefs, GradeRewardPolicy.contentGradeOfId(treeId))`를 [eligible]로 넘긴다.
library;

/// 호롱의 구슬 지급(= HorongOrbController.earn).
typedef H3GeoOrbEarn = Future<bool> Function(int amount, {required String reason, String? dedupeKey});

/// 공용 플레이 아이템 지급(아이템 id, 중복 방지 키). 새로 받았으면 true.
typedef H3GeoItemDrop = Future<bool> Function(String itemId, {required String dedupeKey});

abstract final class H3GeoUnitRewards {
  /// 단원 하나를 끝냈을 때 주는 호롱의 구슬 수(매일학습 완료 2개보다 조금 큰 보상).
  static const int orbAmount = 3;

  /// 지갑 기록 사유.
  static const String reason = 'h3_geo_unit_clear';

  /// 사다리 · 평가의 트리 id 접두 → 단원 id.
  static const Map<String, String> _prefixUnit = {
    '고3-이차곡선-': 'h3-conic',
    '고3-벡터-': 'h3-vec',
    '고3-공간-': 'h3-space',
  };

  /// 단원마다 떨어지는 공용 플레이 아이템 id(휴게실 · 이야기에서 쓰는 공용 아이템 지갑의 키로 맞춘다).
  static const Map<String, String> playItemOf = {
    'h3-conic': 'play_item_geo_conic_lens',
    'h3-vec': 'play_item_geo_vector_compass',
    'h3-space': 'play_item_geo_space_cube',
  };

  static const Map<String, String> _unitTitle = {
    'h3-conic': '이차곡선',
    'h3-vec': '평면벡터',
    'h3-space': '공간도형과 공간좌표',
  };

  /// [treeId]가 기하 단원의 트리면 단원 id, 아니면 null.
  static String? unitOf(String treeId) {
    for (final e in _prefixUnit.entries) {
      if (treeId.startsWith(e.key)) return e.value;
    }
    return null;
  }

  static bool covers(String treeId) => unitOf(treeId) != null;

  static String dedupeKeyOf(String unitId) => 'h3geo_unit_clear:$unitId';

  static String itemDedupeKeyOf(String unitId) => 'h3geo_unit_item:$unitId';

  /// 대단원 평가 결과로 보상을 준다. 받은 게 있으면 안내 문구, 없으면 null.
  /// [passed]가 false이거나, 기하 단원이 아니거나, [eligible]이 false이면 아무것도 하지 않는다.
  static Future<String?> claimUnitClear({
    required String treeId,
    required bool passed,
    required H3GeoOrbEarn earnOrb,
    H3GeoItemDrop? dropItem,
    bool eligible = true,
  }) async {
    final unit = unitOf(treeId);
    if (unit == null || !passed || !eligible) return null;
    final gotOrb = await earnOrb(orbAmount, reason: reason, dedupeKey: dedupeKeyOf(unit));
    var gotItem = false;
    final item = playItemOf[unit];
    if (dropItem != null && item != null) {
      gotItem = await dropItem(item, dedupeKey: itemDedupeKeyOf(unit));
    }
    if (!gotOrb && !gotItem) return null;
    final parts = <String>[
      if (gotOrb) '호롱의 구슬 $orbAmount개',
      if (gotItem) '플레이 아이템 1개',
    ];
    return '「${_unitTitle[unit]}」 단원 완료! ${parts.join(' · ')}를 받았어요.';
  }

  /// 별빛 결정 안내와 단원 완료 안내를 한 줄로 잇는다(둘 다 없으면 null).
  static String? join(String? a, String? b) {
    final xs = [a, b].whereType<String>().where((s) => s.isNotEmpty).toList();
    return xs.isEmpty ? null : xs.join('\n');
  }
}
