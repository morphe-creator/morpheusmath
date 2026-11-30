import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/shop/presentation/shop_sizing.dart';

void main() {
  test('폰(360)에서는 최소값이 적용되고 터치는 48 이상이다', () {
    final s = ShopSizing.fromShortest(360);
    expect(s.title, 20);
    expect(s.cardName, 18);
    expect(s.cardHero, 22);
    expect(s.body, 14);
    expect(s.caption, 12);
    expect(s.previewNum, 28);
    expect(s.ctaLabel, 16);
    expect(s.unitSize, 48);
    expect(s.ctaHeight, 52);
    expect(s.targetCardH, 140);
    expect(s.previewH, 120);
    expect(s.amountRowH, greaterThanOrEqualTo(s.unitSize + 20));
  });

  test('태블릿(800)에서는 시안 비율이 살아난다', () {
    final s = ShopSizing.fromShortest(800);
    expect(s.title, closeTo(27.2, 0.05));
    expect(s.cardHero, closeTo(33.6, 0.05));
    expect(s.previewNum, closeTo(44.8, 0.05));
    expect(s.unitSize, closeTo(65.6, 0.05));
    expect(s.ctaHeight, closeTo(59.2, 0.05));
    expect(s.targetCardH, closeTo(206.4, 0.05));
  });

  test('아주 큰 짧은 변에서도 최댓값을 넘지 않는다', () {
    final s = ShopSizing.fromShortest(1080);
    expect(s.cardHero, 40);
    expect(s.previewNum, 48);
    expect(s.unitSize, 72);
    expect(s.ctaHeight, 72);
    expect(s.targetCardH, 240);
  });

  test('relativeShortest는 clamp를 적용한다', () {
    expect(
      ShopSizing.relativeShortest(360, 0.01, min: 12, max: 20),
      12,
    );
    expect(
      ShopSizing.relativeShortest(800, 0.02, min: 12, max: 20),
      16,
    );
    expect(
      ShopSizing.relativeShortest(2000, 0.02, min: 12, max: 20),
      20,
    );
  });
}
