import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/shop/data/shop_ad_orb_quota.dart';

void main() {
  // 2026-12-02 00:00 서울 = 2026-12-01 15:00 UTC
  final dayStart = DateTime.utc(2026, 12, 1, 15);
  final almostNext = DateTime.utc(2026, 12, 2, 14, 59, 59);
  final nextDay = DateTime.utc(2026, 12, 2, 15);

  test('서울 날짜는 UTC+9 자정에 바뀐다', () {
    expect(ShopAdOrbQuota.seoulDateString(dayStart), '2026-12-02');
    expect(ShopAdOrbQuota.seoulDateString(almostNext), '2026-12-02');
    expect(ShopAdOrbQuota.seoulDateString(nextDay), '2026-12-03');
  });

  test('처음에는 오늘 3/3 남음이고 부제에 한 편당 1개가 보인다', () {
    const wallet = HorongOrbWallet();
    expect(ShopAdOrbQuota.dailyLimit, 3);
    expect(ShopAdOrbQuota.orbsPerWatch, 1);
    expect(ShopAdOrbQuota.usedToday(wallet, now: dayStart), 0);
    expect(ShopAdOrbQuota.remainingToday(wallet, now: dayStart), 3);
    expect(
      ShopAdOrbQuota.remainingLabel(wallet, now: dayStart),
      '오늘 3/3 남음',
    );
    expect(
      ShopAdOrbQuota.subtitle(wallet, now: dayStart),
      '한 편당 1개 · 오늘 3/3 남음',
    );
    expect(ShopAdOrbQuota.isExhausted(wallet, now: dayStart), isFalse);
  });

  test('광고를 볼 때마다 구슬 1개가 쌓이고 3회면 한도에 닿는다', () {
    var wallet = const HorongOrbWallet();
    for (var i = 1; i <= 3; i++) {
      final next = ShopAdOrbQuota.claim(wallet, now: dayStart);
      expect(identical(next, wallet), isFalse);
      expect(next.balance, i);
      expect(next.totalEarned, i);
      expect(ShopAdOrbQuota.usedToday(next, now: dayStart), i);
      expect(ShopAdOrbQuota.remainingToday(next, now: dayStart), 3 - i);
      expect(
        ShopAdOrbQuota.remainingLabel(next, now: dayStart),
        '오늘 ${3 - i}/3 남음',
      );
      wallet = next;
    }
    expect(wallet.history.first.reason, HorongOrbRewards.shopAdWatchReason);
    expect(ShopAdOrbQuota.isExhausted(wallet, now: dayStart), isTrue);
    expect(
      ShopAdOrbQuota.subtitle(wallet, now: dayStart),
      ShopAdOrbQuota.exhaustedMessage,
    );

    final blocked = ShopAdOrbQuota.claim(wallet, now: dayStart);
    expect(identical(blocked, wallet), isTrue);
    expect(blocked.balance, 3);
  });

  test('같은 회차 키는 두 번 지급하지 않는다', () {
    final once = ShopAdOrbQuota.claim(const HorongOrbWallet(), now: dayStart);
    final again = once.earn(
      ShopAdOrbQuota.orbsPerWatch,
      reason: ShopAdOrbQuota.reason,
      dedupeKey: ShopAdOrbQuota.dedupeKey(1, now: dayStart),
      now: dayStart,
    );
    expect(identical(again, once), isTrue);
    expect(once.balance, 1);
  });

  test('서울 날짜가 바뀌면 한도가 다시 3회가 된다', () {
    var wallet = const HorongOrbWallet();
    for (var i = 0; i < 3; i++) {
      wallet = ShopAdOrbQuota.claim(wallet, now: almostNext);
    }
    expect(ShopAdOrbQuota.remainingToday(wallet, now: almostNext), 0);
    expect(ShopAdOrbQuota.remainingToday(wallet, now: nextDay), 3);
    expect(
      ShopAdOrbQuota.remainingLabel(wallet, now: nextDay),
      '오늘 3/3 남음',
    );

    final next = ShopAdOrbQuota.claim(wallet, now: nextDay);
    expect(next.balance, 4);
    expect(ShopAdOrbQuota.usedToday(next, now: nextDay), 1);
    expect(ShopAdOrbQuota.remainingToday(next, now: nextDay), 2);
  });
}
