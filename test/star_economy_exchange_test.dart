import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';

void main() {
  test('상점 만능 교환 단위는 1·5·10·100', () {
    expect(StarEconomy.exchangeRedAmounts, [1, 5, 10, 100]);
  });

  test('만능→하늘·노랑 비율과 확인 문구', () {
    expect(StarEconomy.redExchangeYield(StarKind.blue, 1), 3);
    expect(StarEconomy.redExchangeYield(StarKind.blue, 5), 15);
    expect(StarEconomy.redExchangeYield(StarKind.blue, 10), 30);
    expect(StarEconomy.redExchangeYield(StarKind.blue, 100), 300);
    expect(StarEconomy.redExchangeYield(StarKind.yellow, 1), 1);
    expect(StarEconomy.redExchangeYield(StarKind.yellow, 100), 100);

    expect(
      StarEconomy.exchangeRatioShort(StarKind.blue, 5),
      '만능 5 → 하늘 15',
    );
    expect(
      StarEconomy.exchangeConfirmBody(StarKind.blue, 5),
      '이 비율로 교환할까?\n만능 5개 → 하늘 별 15개',
    );
    expect(
      StarEconomy.exchangeConfirmBody(StarKind.yellow, 10),
      '이 비율로 교환할까?\n만능 10개 → 노랑 별 10개',
    );
  });
}
