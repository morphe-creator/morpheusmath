import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/features/shop/data/shop_catalog.dart';

void main() {
  test('스토어 상품 미등록 상태는 학습실 진입 조건이 아니다', () {
    expect(IapConfig.learningGateProductIds, isEmpty);
    for (final productId in IapConfig.productIds) {
      expect(
        IapConfig.learningGateProductIds.contains(productId),
        isFalse,
        reason: productId,
      );
    }
    for (final pack in ShopCatalog.starPacks) {
      expect(
        IapConfig.learningGateProductIds.contains(pack.id),
        isFalse,
        reason: pack.id,
      );
    }
  });
}
