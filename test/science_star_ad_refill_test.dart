import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/science/data/science_star_ad_refill.dart';
import 'package:morpheusmath/features/shop/data/shop_service.dart';

/// 광고를 보여 주는 대신 정해 둔 결과를 돌려주는 가짜 창구.
class _FakeAds implements ScienceStarAdSource {
  _FakeAds({
    this.blue = 0,
    this.red = 0,
    List<AdRewardFailure?> script = const [],
    this.exchangeOk = true,
  }) : _script = List.of(script);

  int blue;
  int red;
  bool exchangeOk;
  final List<AdRewardFailure?> _script;
  int watched = 0;
  int exchangeCalls = 0;

  @override
  int get blueStars => blue;
  @override
  int get redStars => red;

  @override
  Future<AdRewardResult> watchAd() async {
    watched++;
    final next = _script.isEmpty ? null : _script.removeAt(0);
    if (next != null) return AdRewardResult(success: false, reason: next);
    red += 2;
    return AdRewardResult(
      success: true,
      starsGranted: 2,
      newBalance: red,
    );
  }

  @override
  Future<bool> exchangeRedToBlue(int redAmount) async {
    exchangeCalls++;
    if (!exchangeOk || red < redAmount) return false;
    red -= redAmount;
    blue += redAmount * StarEconomy.redToBlueRate;
    return true;
  }
}

void main() {
  const concept = StarEconomy.conceptLessonCost;
  const practice = StarEconomy.lessonAttemptCost;

  test('필요량이 이미 있으면 광고를 보지 않는다', () async {
    final ads = _FakeAds(blue: 3);
    final r = await ScienceStarAdRefill(ads).fill(concept);
    expect(r.status, ScienceAdRefillStatus.alreadyEnough);
    expect(r.canEnter, isTrue);
    expect(ads.watched, 0);
    expect(ads.exchangeCalls, 0);
    expect(ads.blue, 3);
  });

  test('개념 3개: 하늘별 2개 + 광고 1번 → 만능 1개 교환으로 5개', () async {
    final ads = _FakeAds(blue: 2);
    final r = await ScienceStarAdRefill(ads).fill(concept);
    expect(r.status, ScienceAdRefillStatus.filled);
    expect(r.canEnter, isTrue);
    expect(r.adsWatched, 1);
    expect(r.redExchanged, 1);
    expect(r.blueBefore, 2);
    expect(r.blueAfter, 5);
    expect(ads.red, 1); // 광고로 받은 2개 중 1개만 바꾼다
  });

  test('연습 1개: 하늘별 0개 + 광고 1번 → 3개', () async {
    final ads = _FakeAds(blue: 0);
    final r = await ScienceStarAdRefill(ads).fill(practice);
    expect(r.canEnter, isTrue);
    expect(r.adsWatched, 1);
    expect(ads.blue, 3);
    expect(ads.red, 1);
  });

  test('많이 모자라면 필요한 만큼 이어서 본다(7개 필요, 하늘별 0)', () async {
    final ads = _FakeAds(blue: 0);
    final seen = <int>[];
    final r = await ScienceStarAdRefill(ads).fill(7, onWatched: seen.add);
    // 하늘 7개 = 만능 3개 → 광고 2번(만능 4개) 후 3개 교환
    expect(r.status, ScienceAdRefillStatus.filled);
    expect(r.adsWatched, 2);
    expect(seen, [1, 2]);
    expect(r.redExchanged, 3);
    expect(ads.blue, 9);
    expect(ads.red, 1);
  });

  test('이미 만능별이 있으면 광고 없이 바꿔서 채운다', () async {
    final ads = _FakeAds(blue: 0, red: 1);
    final r = await ScienceStarAdRefill(ads).fill(concept);
    expect(r.canEnter, isTrue);
    expect(r.adsWatched, 0);
    expect(ads.blue, 3);
    expect(ads.red, 0);
  });

  test('광고를 끝까지 보지 않으면 바꾸지 않고 하늘별은 그대로', () async {
    final ads = _FakeAds(
      blue: 2,
      script: [AdRewardFailure.dismissedWithoutReward],
    );
    final r = await ScienceStarAdRefill(ads).fill(concept);
    expect(r.status, ScienceAdRefillStatus.dismissed);
    expect(r.canEnter, isFalse);
    expect(ads.blue, 2);
    expect(ads.red, 0);
    expect(ads.exchangeCalls, 0);
    expect(r.message, contains('받지 못했어요'));
  });

  test('광고 불러오기 실패·미지원도 하늘별 그대로', () async {
    for (final reason in [AdRewardFailure.adFailed, AdRewardFailure.notSupported]) {
      final ads = _FakeAds(blue: 1, script: [reason]);
      final r = await ScienceStarAdRefill(ads).fill(concept);
      expect(r.canEnter, isFalse);
      expect(
        r.status,
        reason == AdRewardFailure.adFailed
            ? ScienceAdRefillStatus.adFailed
            : ScienceAdRefillStatus.notSupported,
      );
      expect(ads.blue, 1);
      expect(ads.exchangeCalls, 0);
    }
  });

  test('연속 시청 도중 실패하면 교환하지 않는다(받은 만능별은 남는다)', () async {
    final ads = _FakeAds(blue: 0, script: [null, AdRewardFailure.adFailed]);
    final r = await ScienceStarAdRefill(ads).fill(7);
    expect(r.status, ScienceAdRefillStatus.adFailed);
    expect(r.adsWatched, 1);
    expect(r.blueAfter, 0);
    expect(ads.blue, 0);
    expect(ads.red, 2);
    expect(ads.exchangeCalls, 0);
  });

  test('하루 횟수 제한 없이 필요한 만큼 이어서 본다', () async {
    final ads = _FakeAds(blue: 0);
    final r = await ScienceStarAdRefill(ads).fill(7);
    expect(r.status, ScienceAdRefillStatus.filled);
    expect(ads.watched, 2);
  });

  test('안전 상한에 닿으면 거기서 멈추고 바꾸지 않는다', () async {
    final ads = _FakeAds(blue: 0);
    final r = await ScienceStarAdRefill(ads, maxWatches: 1).fill(7);
    expect(r.status, ScienceAdRefillStatus.dailyLimit);
    expect(r.adsWatched, 1);
    expect(ads.blue, 0);
    expect(ads.exchangeCalls, 0);
  });

  test('서버가 한도 도달을 알려도 같은 결과', () async {
    final ads = _FakeAds(blue: 0, script: [AdRewardFailure.dailyLimitReached]);
    final r = await ScienceStarAdRefill(ads).fill(concept);
    expect(r.status, ScienceAdRefillStatus.dailyLimit);
    expect(ads.blue, 0);
  });

  test('교환이 실패하면 입장하지 않는다', () async {
    final ads = _FakeAds(blue: 2, exchangeOk: false);
    final r = await ScienceStarAdRefill(ads).fill(concept);
    expect(r.status, ScienceAdRefillStatus.exchangeFailed);
    expect(r.canEnter, isFalse);
    expect(ads.blue, 2);
  });

  test('안내 문구는 학생에게 보이는 말이다(금지어 없음)', () {
    for (final s in ScienceAdRefillStatus.values) {
      final m = ScienceAdRefillResult(status: s, adsWatched: 1).message;
      for (final bad in ['앱', 'TODO', '임시', '샘플', '숙제', '다음 별', '이웃']) {
        expect(m.contains(bad), isFalse, reason: '$s: $m');
      }
    }
  });
}
