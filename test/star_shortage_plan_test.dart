import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/star_shortage_plan.dart';

void main() {
  test('하늘 별 부족분은 만능을 올림한다', () {
    expect(redNeededToCover(kind: StarKind.blue, shortfall: 0), 0);
    expect(redNeededToCover(kind: StarKind.blue, shortfall: 1), 1);
    expect(redNeededToCover(kind: StarKind.blue, shortfall: 3), 1);
    expect(redNeededToCover(kind: StarKind.blue, shortfall: 4), 2);
    expect(redNeededToCover(kind: StarKind.blue, shortfall: 7), 3);
  });

  test('노랑·만능 부족분은 1:1이다', () {
    expect(redNeededToCover(kind: StarKind.yellow, shortfall: 5), 5);
    expect(redNeededToCover(kind: StarKind.red, shortfall: 80), 80);
    expect(redNeededToCover(kind: StarKind.yellow, shortfall: 0), 0);
  });

  test('가장 작은 만능 별 팩을 고른다', () {
    expect(smallestPackCovering(0), isNull);
    expect(smallestPackCovering(1)?.id, 'stars_75');
    expect(smallestPackCovering(75)?.id, 'stars_75');
    expect(smallestPackCovering(76)?.id, 'stars_150');
    expect(smallestPackCovering(150)?.id, 'stars_150');
    expect(smallestPackCovering(151)?.id, 'stars_300');
    expect(smallestPackCovering(300)?.id, 'stars_300');
    expect(smallestPackCovering(301)?.id, 'stars_600');
    expect(smallestPackCovering(600)?.id, 'stars_600');
    expect(smallestPackCovering(601)?.id, 'stars_2200');
    expect(smallestPackCovering(2200)?.id, 'stars_2200');
    expect(smallestPackCovering(2201)?.id, 'stars_4000');
    expect(smallestPackCovering(4000)?.id, 'stars_4000');
    expect(smallestPackCovering(4001)?.id, 'stars_8500');
    expect(smallestPackCovering(8500)?.id, 'stars_8500');
    expect(smallestPackCovering(8501)?.id, 'stars_8500');
  });

  test('만능이 충분하면 필요한 만큼만 교환한다', () {
    final p = planStarShortage(
      kind: StarKind.blue,
      needed: 9,
      owned: 2,
      redOwned: 3,
    );
    expect(p.shortfall, 7);
    expect(p.redNeeded, 3);
    expect(p.canExchangeNow, isTrue);
    expect(p.redStillShort, 0);
    expect(p.needsPurchase, isFalse);
    expect(p.recommendedPack, isNull);
    expect(p.exchangeYield, 9);
  });

  test('만능이 모자라면 부족한 만능만 사는 팩을 추천한다', () {
    final p = planStarShortage(
      kind: StarKind.yellow,
      needed: 10,
      owned: 2,
      redOwned: 3,
    );
    expect(p.shortfall, 8);
    expect(p.redNeeded, 8);
    expect(p.canExchangeNow, isFalse);
    expect(p.redStillShort, 5);
    expect(p.needsPurchase, isTrue);
    expect(p.recommendedPack?.id, 'stars_75');
  });

  test('만능 별 자체 부족도 가장 작은 팩을 추천한다', () {
    final p = planStarShortage(
      kind: StarKind.red,
      needed: 80,
      owned: 10,
      redOwned: 10,
    );
    expect(p.shortfall, 70);
    expect(p.redNeeded, 70);
    expect(p.canExchangeNow, isFalse);
    expect(p.redStillShort, 70);
    expect(p.recommendedPack?.starAmount, 75);
  });
}
