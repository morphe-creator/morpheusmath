import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/shop/data/shop_catalog.dart';
import 'package:morpheusmath/features/shop/domain/star_pack.dart';

/// 하늘·노랑 부족분을 채우기 위해 필요한 만능 별 개수.
/// 하늘은 만능 1 = 3이므로 부족분을 [StarEconomy.redToBlueRate]로 나눈 뒤 올린다.
int redNeededToCover({
  required StarKind kind,
  required int shortfall,
}) {
  if (shortfall <= 0) return 0;
  return switch (kind) {
    StarKind.red => shortfall,
    StarKind.blue =>
      (shortfall + StarEconomy.redToBlueRate - 1) ~/ StarEconomy.redToBlueRate,
    StarKind.yellow =>
      (shortfall + StarEconomy.redToYellowRate - 1) ~/
          StarEconomy.redToYellowRate,
  };
}

/// [redAmount]개 이상을 채우는 가장 작은 만능 별 팩. 600개로도 모자르면 가장 큰 팩.
StarPack? smallestPackCovering(int redAmount) {
  if (redAmount <= 0) return null;
  for (final pack in ShopCatalog.starPacks) {
    if (pack.starAmount >= redAmount) return pack;
  }
  return ShopCatalog.starPacks.isEmpty ? null : ShopCatalog.starPacks.last;
}

/// 별 부족을 어떻게 메울지 계산한 결과. UI·결제와 분리된 순수 값.
class StarShortagePlan {
  const StarShortagePlan({
    required this.kind,
    required this.needed,
    required this.owned,
    required this.redOwned,
    required this.shortfall,
    required this.redNeeded,
    required this.canExchangeNow,
    required this.redStillShort,
    this.recommendedPack,
  });

  /// 지금 쓰려는 별 종류.
  final StarKind kind;

  /// 필요한 개수.
  final int needed;

  /// 해당 종류 보유량.
  final int owned;

  /// 만능 별 보유량.
  final int redOwned;

  /// 모자란 개수 (0 이상).
  final int shortfall;

  /// 부족분을 채우려면 써야 하는 만능 개수 (이미 가진 만능과 무관).
  final int redNeeded;

  /// 하늘/노랑 부족이고, 가진 만능만으로 필요한 만큼 바꿀 수 있는지.
  final bool canExchangeNow;

  /// 교환하려면 지금 더 사야 하는 만능 개수. [canExchangeNow]이면 0.
  final int redStillShort;

  /// [redStillShort]를 채우는 가장 작은 팩. 살 필요가 없으면 null.
  final StarPack? recommendedPack;

  bool get needsPurchase => redStillShort > 0 && recommendedPack != null;

  /// 교환하면 받게 되는 개수 (필요량보다 조금 많을 수 있음, 하늘 올림).
  int get exchangeYield =>
      kind == StarKind.red ? 0 : StarEconomy.redExchangeYield(kind, redNeeded);
}

/// [needed]/[owned]/[redOwned]로 부족 해결 계획을 만든다.
StarShortagePlan planStarShortage({
  required StarKind kind,
  required int needed,
  required int owned,
  required int redOwned,
}) {
  final safeNeeded = needed < 0 ? 0 : needed;
  final safeOwned = owned < 0 ? 0 : owned;
  final safeRed = redOwned < 0 ? 0 : redOwned;
  final shortfall = safeNeeded > safeOwned ? safeNeeded - safeOwned : 0;
  final redNeeded = redNeededToCover(kind: kind, shortfall: shortfall);
  final canExchangeNow =
      kind != StarKind.red && shortfall > 0 && redNeeded > 0 && safeRed >= redNeeded;
  // 만능 자체의 부족은 이미 [shortfall]에 보유량이 반영되어 있다.
  // 하늘/노랑은 가진 만능을 빼고 남은 구매량만 잡는다.
  final redStillShort = canExchangeNow
      ? 0
      : kind == StarKind.red
          ? shortfall
          : (redNeeded > safeRed ? redNeeded - safeRed : 0);
  return StarShortagePlan(
    kind: kind,
    needed: safeNeeded,
    owned: safeOwned,
    redOwned: safeRed,
    shortfall: shortfall,
    redNeeded: redNeeded,
    canExchangeNow: canExchangeNow,
    redStillShort: redStillShort,
    recommendedPack: smallestPackCovering(redStillShort),
  );
}
