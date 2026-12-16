/// 매점 광고로 호롱의 구슬을 받는 하루 한도.
///
/// 만능별 광고와 달리 서버 지급이 아니라 기존 구슬 지갑에 적립한다.
/// 같은 날·같은 회차 키([dedupeKey])는 [HorongOrbWallet.earn]이 두 번 주지 않는다.
library;

import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';

abstract final class ShopAdOrbQuota {
  /// 하루 최대 시청(지급) 횟수이자, 하루에 받을 수 있는 구슬 개수.
  static const int dailyLimit = 3;

  /// 광고 1회를 끝까지 보면 받는 구슬 수.
  static const int orbsPerWatch = HorongOrbRewards.shopAdWatch;

  /// 지갑 기록 사유. [HorongOrbRewards.shopAdWatchReason]과 같다.
  static const String reason = HorongOrbRewards.shopAdWatchReason;

  /// 서울(UTC+9) 기준 `yyyy-MM-dd`.
  static String seoulDateString([DateTime? now]) {
    final seoul = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 9));
    final y = seoul.year.toString().padLeft(4, '0');
    final m = seoul.month.toString().padLeft(2, '0');
    final d = seoul.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// 오늘 n회차(1부터 [dailyLimit]) 보상의 중복 방지 키.
  static String dedupeKey(int index, {DateTime? now}) {
    return 'shop_ad_orb:${seoulDateString(now)}:$index';
  }

  static bool _isTodayKey(String key, String date) =>
      key.startsWith('shop_ad_orb:$date:');

  /// 오늘 이미 받은 횟수(0~[dailyLimit]).
  static int usedToday(HorongOrbWallet wallet, {DateTime? now}) {
    final date = seoulDateString(now);
    var used = 0;
    for (final key in wallet.claimedKeys) {
      if (_isTodayKey(key, date)) used++;
    }
    return used > dailyLimit ? dailyLimit : used;
  }

  /// 오늘 더 받을 수 있는 횟수.
  static int remainingToday(HorongOrbWallet wallet, {DateTime? now}) {
    final left = dailyLimit - usedToday(wallet, now: now);
    return left < 0 ? 0 : left;
  }

  static bool isExhausted(HorongOrbWallet wallet, {DateTime? now}) =>
      remainingToday(wallet, now: now) <= 0;

  /// 예: `오늘 3/3 남음`.
  static String remainingLabel(HorongOrbWallet wallet, {DateTime? now}) {
    final left = remainingToday(wallet, now: now);
    return '오늘 $left/$dailyLimit 남음';
  }

  /// 한도에 도달했을 때 버튼·안내에 쓴다.
  static const String exhaustedMessage = '오늘 받을 수 있는 구슬을 모두 받았어요.';

  /// 충전 탭 카드 부제. 남은 횟수가 있으면 한도와 함께, 없으면 완료 안내.
  static String subtitle(HorongOrbWallet wallet, {DateTime? now}) {
    if (isExhausted(wallet, now: now)) return exhaustedMessage;
    return '한 편당 $orbsPerWatch개 · ${remainingLabel(wallet, now: now)}';
  }

  /// 광고를 끝까지 본 뒤 지갑에 구슬을 넣는다. 한도를 넘기면 그대로 돌려준다.
  static HorongOrbWallet claim(HorongOrbWallet wallet, {DateTime? now}) {
    final clock = now ?? DateTime.now();
    final used = usedToday(wallet, now: clock);
    if (used >= dailyLimit) return wallet;
    return wallet.earn(
      orbsPerWatch,
      reason: reason,
      dedupeKey: dedupeKey(used + 1, now: clock),
      now: clock,
    );
  }
}
