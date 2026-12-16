import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/features/shop/data/shop_catalog.dart';

void main() {
  test('만능별 카탈로그는 기존 4종과 신규 3종을 포함한다', () {
    expect(ShopCatalog.starPacks.map((p) => p.id).toList(), [
      'stars_75',
      'stars_150',
      'stars_300',
      'stars_600',
      'stars_2200',
      'stars_4000',
      'stars_8500',
    ]);
    expect(ShopCatalog.packById('stars_2200')?.starAmount, 2200);
    expect(ShopCatalog.packById('stars_2200')?.priceKrw, 33000);
    expect(ShopCatalog.packById('stars_4000')?.starAmount, 4000);
    expect(ShopCatalog.packById('stars_4000')?.priceKrw, 55000);
    expect(ShopCatalog.packById('stars_8500')?.starAmount, 8500);
    expect(ShopCatalog.packById('stars_8500')?.priceKrw, 110000);
    expect(ShopCatalog.packById('stars_600')?.badge, 'BEST');
    expect(ShopCatalog.packById('stars_8500')?.badge, 'MAX');
    expect(ShopCatalog.packById('stars_2200')?.badge, isNull);
    expect(ShopCatalog.packById('stars_4000')?.badge, isNull);
  });

  test('IapConfig.productIds는 카탈로그 별 팩을 자동 참조한다', () {
    for (final pack in ShopCatalog.starPacks) {
      expect(IapConfig.productIds, contains(pack.id));
    }
    expect(IapConfig.productIds, contains(IapConfig.teacherMonthlyProductId));
    expect(IapConfig.productIds, contains(IapConfig.teacherSeats10ProductId));
    expect(IapConfig.productIds.length, ShopCatalog.starPacks.length + 2);
  });
}
