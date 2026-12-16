import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/shop/domain/star_pack.dart';

/// 상점 별 패키지 카탈로그.
///
/// [StarPack.id] 는 Play Console / App Store 인앱 상품 ID 와 동일해야 합니다.
abstract final class ShopCatalog {
  static int _scaled(int base) =>
      (base * StarEconomy.shopStarMultiplier).round();

  static const starPacks = <StarPack>[
    StarPack(id: 'stars_75', starAmount: 75, priceKrw: 1500),
    StarPack(id: 'stars_150', starAmount: 150, priceKrw: 3000),
    StarPack(id: 'stars_300', starAmount: 300, priceKrw: 6000),
    StarPack(
      id: 'stars_600',
      starAmount: 600,
      priceKrw: 10000,
      badge: 'BEST',
    ),
    StarPack(id: 'stars_2200', starAmount: 2200, priceKrw: 33000),
    StarPack(id: 'stars_4000', starAmount: 4000, priceKrw: 55000),
    StarPack(
      id: 'stars_8500',
      starAmount: 8500,
      priceKrw: 110000,
      badge: 'MAX',
    ),
  ];

  static StarPack? packById(String id) {
    for (final p in starPacks) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// 광고 1회 시청 → 만능 별 (고정 2개).
  static const adRewardStars = StarEconomy.adRewardRedStars;

  /// 레거시 스케일 헬퍼 (패키지 표기용).
  static int scaled(int base) => _scaled(base);
}
