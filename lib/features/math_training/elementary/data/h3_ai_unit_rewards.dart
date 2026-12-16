/// 고3 「인공지능 수학」 단원 완료 보상 어댑터(호롱의 구슬 + 공용 플레이 아이템 드랍 훅).
///
/// - 대상: 인공지능과 수학(h3-ai-intro) · 자료의 표현(h3-ai-data) · 분류와 예측(h3-ai-pred) · 최적화와 의사결정(h3-ai-opt)의 대단원 평가.
/// - 시점: 그 단원의 대단원 평가를 중 · 상으로 처음 통과했을 때(단원마다 한 번). 다시 통과해도 [dedupeKeyOf]로 지갑이 중복을 거른다.
/// - 연결: 이 파일은 Riverpod · SharedPreferences를 모른다. 화면이
///   `ref.read(horongOrbControllerProvider.notifier).earn`(시그니처 `Future<bool> Function(int, {required String reason, String? dedupeKey})`)과
///   공용 플레이 아이템 지급 함수(있으면)를 넘긴다. 공용 인벤토리가 아직 없으면 [dropItem]을 null로 두면 된다.
/// - 미적분Ⅱ(ElemUnitCompleteRewards) · 기하(H3GeoUnitRewards) 훅과 트리 접두가 겹치지 않아 함께 써도 이중 지급이 없다.
/// - 학년 제한: 호출하는 쪽이 `GradeRewardPolicy.eligible(prefs, GradeRewardPolicy.contentGradeOfId(treeId))`를 [eligible]로 넘긴다.
library;

/// 호롱의 구슬 지급(= HorongOrbController.earn).
typedef H3AiOrbEarn = Future<bool> Function(int amount, {required String reason, String? dedupeKey});

/// 공용 플레이 아이템 지급(아이템 id, 중복 방지 키). 새로 받았으면 true.
typedef H3AiItemDrop = Future<bool> Function(String itemId, {required String dedupeKey});

abstract final class H3AiUnitRewards {
  /// 단원 하나를 끝냈을 때 주는 호롱의 구슬 수(기하 단원과 같음).
  static const int orbAmount = 3;

  /// 지갑 기록 사유.
  static const String reason = 'h3_ai_unit_clear';

  /// 트리 id 접두 → 단원 id.
  static const Map<String, String> _prefixUnit = {
    '고3-AI기초-': 'h3-ai-intro',
    '고3-AI자료-': 'h3-ai-data',
    '고3-AI예측-': 'h3-ai-pred',
    '고3-AI최적-': 'h3-ai-opt',
  };

  /// 단원마다 떨어지는 공용 플레이 아이템 id.
  static const Map<String, String> playItemOf = {
    'h3-ai-intro': 'play_item.ai_perceptron_badge',
    'h3-ai-data': 'play_item.ai_pixel_lens',
    'h3-ai-pred': 'play_item.ai_bayes_scroll',
    'h3-ai-opt': 'play_item.ai_descent_sled',
  };

  /// 아이템 이름(결과 화면 안내용).
  static const Map<String, String> playItemLabel = {
    'h3-ai-intro': '퍼셉트론 배지',
    'h3-ai-data': '픽셀 돋보기',
    'h3-ai-pred': '베이즈 두루마리',
    'h3-ai-opt': '경사 썰매',
  };

  static const Map<String, String> _unitTitle = {
    'h3-ai-intro': '인공지능과 수학',
    'h3-ai-data': '자료의 표현',
    'h3-ai-pred': '분류와 예측',
    'h3-ai-opt': '최적화와 의사결정',
  };

  static List<String> get unitIds => _prefixUnit.values.toList();

  /// [treeId]가 인공지능 수학 단원의 트리면 단원 id, 아니면 null.
  static String? unitOf(String treeId) {
    for (final e in _prefixUnit.entries) {
      if (treeId.startsWith(e.key)) return e.value;
    }
    return null;
  }

  static bool covers(String treeId) => unitOf(treeId) != null;

  static String dedupeKeyOf(String unitId) => 'h3ai_unit_clear:$unitId';

  static String itemDedupeKeyOf(String unitId) => 'h3ai_unit_item:$unitId';

  /// 대단원 평가 결과로 보상을 준다. 받은 게 있으면 안내 문구, 없으면 null.
  static Future<String?> claimUnitClear({
    required String treeId,
    required bool passed,
    required H3AiOrbEarn earnOrb,
    H3AiItemDrop? dropItem,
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
      if (gotItem) '플레이 아이템 「${playItemLabel[unit]}」',
    ];
    return '「${_unitTitle[unit]}」 단원 완료! ${parts.join(' · ')}를 받았어요.';
  }

  /// 기존 안내와 단원 완료 안내를 한 줄로 잇는다(둘 다 없으면 null).
  static String? join(String? a, String? b) {
    final xs = [a, b].whereType<String>().where((s) => s.isNotEmpty).toList();
    return xs.isEmpty ? null : xs.join('\n');
  }
}
