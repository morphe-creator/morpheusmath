/// 중등 과학 보상 훅(어댑터): 호롱의 구슬 + 공용 플레이 아이템.
///
/// - 단원 중간 인터랙션을 별 2개 이상으로 처음 끝내면 구슬 +1 (dedupe `mid-sci-game:<단원 id>`).
/// - 단원 4칸(개념 · 연습 1 · 인터랙션 · 연습 2)을 모두 끝내면 구슬 +2 (dedupe `mid-sci-unit-complete:<단원 id>`)
///   + 블록깨기·「대항해 모페 거상」과 같은 공용 플레이 아이템 1개(dedupe `mid-sci-unit-drop:<단원 id>`).
/// - 구슬은 앱의 기존 지갑 `HorongOrbController.earn(amount, reason:, dedupeKey:)`에 그대로 넘긴다
///   (같은 dedupeKey는 지갑이 두 번 주지 않는다).
/// - 공용 인벤토리는 아직 없어서 [MidSciPlayItemSink] 인터페이스로만 연다. 기본값은 [MidSciPlayItemSink.none].
///   인벤토리가 생기면 sink 하나만 구현해 [midSciRewardHookProvider]를 덮어쓰면 된다.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/science/middle/domain/mid_science_models.dart';

/// `HorongOrbController.earn`과 같은 모양.
typedef MidSciOrbEarn = Future<bool> Function(int amount, {required String reason, String? dedupeKey});

class MidSciPlayItemDrop {
  const MidSciPlayItemDrop({required this.itemId, required this.labelKo, required this.unitId, required this.dedupeKey});

  /// 공용 아이템 id(블록깨기·거상과 같은 `play_item.*`).
  final String itemId;
  final String labelKo;
  final String unitId;
  final String dedupeKey;
}

abstract interface class MidSciPlayItemSink {
  Future<bool> grant(MidSciPlayItemDrop drop);

  static const MidSciPlayItemSink none = _NoSink();
}

class _NoSink implements MidSciPlayItemSink {
  const _NoSink();
  @override
  Future<bool> grant(MidSciPlayItemDrop drop) async => false;
}

abstract final class MidSciRewards {
  static const int gameOrbs = 1;
  static const int unitOrbs = 2;
  static const int gameMinStars = 2;
  static const String gameReason = 'mid_sci_game';
  static const String unitReason = 'mid_sci_unit_complete';

  /// 블록깨기 공용 아이템(「대항해 모페 거상」 `SailItemKind`와 같은 id).
  static const List<(String, String)> sharedItems = [
    ('play_item.voyage_shield', '항해 보호막'),
    ('play_item.tailwind_boost', '순풍 부스트'),
    ('play_item.lucky_compass', '행운의 나침반'),
  ];

  static String gameKey(String unitId) => 'mid-sci-game:$unitId';
  static String unitKey(String unitId) => 'mid-sci-unit-complete:$unitId';
  static String dropKey(String unitId) => 'mid-sci-unit-drop:$unitId';

  static MidSciPlayItemDrop dropFor(MidSciUnit u) {
    final it = sharedItems[(u.grade + u.number) % sharedItems.length];
    return MidSciPlayItemDrop(itemId: it.$1, labelKo: it.$2, unitId: u.id, dedupeKey: dropKey(u.id));
  }
}

class MidSciRewardHook {
  const MidSciRewardHook({required this.earnOrb, this.items = MidSciPlayItemSink.none});

  final MidSciOrbEarn earnOrb;
  final MidSciPlayItemSink items;

  /// 인터랙션이 끝났을 때. 받은 보상 글(없으면 null).
  Future<String?> onGameFinished(MidSciUnit unit, int stars) async {
    if (stars < MidSciRewards.gameMinStars) return null;
    final ok = await earnOrb(MidSciRewards.gameOrbs, reason: MidSciRewards.gameReason, dedupeKey: MidSciRewards.gameKey(unit.id));
    return ok ? '호롱의 구슬 +${MidSciRewards.gameOrbs}' : null;
  }

  /// 단원 4칸을 모두 끝냈을 때. 받은 보상 글(없으면 null).
  Future<String?> onUnitCompleted(MidSciUnit unit) async {
    final gotOrb = await earnOrb(MidSciRewards.unitOrbs, reason: MidSciRewards.unitReason, dedupeKey: MidSciRewards.unitKey(unit.id));
    final drop = MidSciRewards.dropFor(unit);
    final gotItem = await items.grant(drop);
    if (!gotOrb && !gotItem) return null;
    return [
      if (gotOrb) '호롱의 구슬 +${MidSciRewards.unitOrbs}',
      if (gotItem) '${drop.labelKo} 획득',
    ].join(' · ');
  }
}

/// 기본: 앱 지갑에 연결. 시험·미리보기에서는 덮어쓴다.
final midSciRewardHookProvider = Provider<MidSciRewardHook>((ref) {
  return MidSciRewardHook(
    earnOrb: (amount, {required reason, dedupeKey}) =>
        ref.read(horongOrbControllerProvider.notifier).earn(amount, reason: reason, dedupeKey: dedupeKey),
  );
});
