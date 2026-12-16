/// 대단원 완료 보상 훅(어댑터): 호롱의 구슬 + 공용 플레이 아이템 드랍.
///
/// - 「대단원 완료」 = 대단원 평가를 난이도 중 이상으로 처음 통과한 때(하는 연습용이라 제외).
/// - 구슬은 기존 지갑 `HorongOrbController.earn(amount, reason:, dedupeKey:)`에 그대로 넘긴다.
///   이 파일은 지갑 · 상점 코드를 import하지 않고 함수만 받아서, 지갑 구현이 바뀌어도 그대로 쓴다.
/// - 같은 단원은 한 번만 준다(dedupeKey `elem-unit-complete:<단원 id>` — 지갑이 중복을 막는다).
/// - 「내 학년 이상」 정책은 호출하는 쪽이 넘긴 [eligible]로 판정한다(`GradeRewardPolicy.eligibleForId`).
/// - 공용 플레이 아이템은 아직 앱에 공용 인벤토리가 없어서 [ElemPlayItemDropSink] 인터페이스로만 연다.
///   기본값 [ElemPlayItemDropSink.none]은 아무것도 하지 않는다. 인벤토리가 생기면 sink 하나만 구현해 넘기면 된다.
/// - 보상 대상 단원은 [enabledUnits]에 올린 것만(지금은 미적분Ⅱ 3단원). 기존 단원의 보상 경제는 바꾸지 않는다.
library;

/// `HorongOrbController.earn`과 같은 모양.
typedef ElemOrbEarn = Future<bool> Function(int amount, {required String reason, String? dedupeKey});

/// 드랍된 공용 플레이 아이템 한 개.
class ElemPlayItemDrop {
  const ElemPlayItemDrop({required this.itemId, required this.labelKo, required this.unitId, required this.dedupeKey});

  /// 공용 아이템 id(예: `play_item.calc_lantern_wick`).
  final String itemId;

  /// 결과 화면에 보일 이름.
  final String labelKo;

  /// 드랍한 단원 id.
  final String unitId;

  /// 같은 드랍을 두 번 주지 않기 위한 키.
  final String dedupeKey;
}

/// 공용 플레이 아이템을 실제로 지급하는 곳. 지급했으면 true.
abstract interface class ElemPlayItemDropSink {
  Future<bool> grant(ElemPlayItemDrop drop);

  /// 아무것도 하지 않는 기본 sink(공용 인벤토리가 연결되기 전).
  static const ElemPlayItemDropSink none = _NoDropSink();
}

class _NoDropSink implements ElemPlayItemDropSink {
  const _NoDropSink();
  @override
  Future<bool> grant(ElemPlayItemDrop drop) async => false;
}

abstract final class ElemUnitCompleteRewards {
  /// 대단원 완료 한 번에 주는 호롱의 구슬 수.
  static const int orbs = 1;

  /// 지갑 기록 사유.
  static const String reason = 'elem_unit_complete';

  /// 보상을 여는 난이도 id(하 = 'low'는 제외). `ElemExamDifficulty.id`와 같은 글.
  static const Set<String> difficulties = {'mid', 'high'};

  /// 보상 대상 단원 → (트리 id 접두, 드랍 아이템 id, 이름).
  static const Map<String, (String, String, String)> enabledUnits = {
    'h3-seqlim': ('고3-수열극한-', 'play_item.calc_infinity_marble', '무한 구슬 장식'),
    'h3-diff2': ('고3-미분법-', 'play_item.calc_tangent_compass', '접선 나침반'),
    'h3-integ2': ('고3-적분법-', 'play_item.calc_area_lantern', '넓이 등불'),
  };

  static String dedupeKey(String unitId) => 'elem-unit-complete:$unitId';
  static String dropKey(String unitId) => 'elem-unit-drop:$unitId';

  /// 트리 id(`고3-미분법-01`, `고3-미분법-01/adv3` …)로 보상 대상 단원 id를 찾는다. 대상이 아니면 null.
  static String? unitIdForTree(String treeId) {
    for (final e in enabledUnits.entries) {
      if (treeId.startsWith(e.value.$1)) return e.key;
    }
    return null;
  }

  /// 단원에서 떨어지는 공용 플레이 아이템. 대상이 아니면 null.
  static ElemPlayItemDrop? dropFor(String unitId) {
    final e = enabledUnits[unitId];
    if (e == null) return null;
    return ElemPlayItemDrop(itemId: e.$2, labelKo: e.$3, unitId: unitId, dedupeKey: dropKey(unitId));
  }

  /// 대단원 평가 한 회가 끝났을 때 부른다. 받은 보상 글(결과 화면 배지에 덧붙임), 없으면 null.
  static Future<String?> onExamFinished({
    required String treeId,
    required String difficultyId,
    required bool passed,
    required bool Function(String id) eligible,
    required ElemOrbEarn earnOrb,
    ElemPlayItemDropSink drops = ElemPlayItemDropSink.none,
  }) async {
    if (!passed || !difficulties.contains(difficultyId)) return null;
    final unitId = unitIdForTree(treeId);
    if (unitId == null || !eligible(treeId)) return null;
    final gotOrb = await earnOrb(orbs, reason: reason, dedupeKey: dedupeKey(unitId));
    final drop = dropFor(unitId);
    final gotItem = drop != null && await drops.grant(drop);
    if (!gotOrb && !gotItem) return null;
    return [
      if (gotOrb) '호롱의 구슬 +$orbs',
      if (gotItem) '${drop.labelKo} 획득',
    ].join(' · ');
  }

  /// 기존 배지 글과 단원 완료 보상 글을 한 줄로 잇는다.
  static String? merge(String? base, String? extra) {
    if (extra == null || extra.isEmpty) return base;
    if (base == null || base.isEmpty) return '대단원 완료! $extra';
    return '$base · 대단원 완료! $extra';
  }
}
