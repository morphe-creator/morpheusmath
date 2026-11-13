import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/shop/data/shop_service.dart';

/// 광고로 하늘별을 채울 때 필요한 것만 모은 창구. 실제 앱은 매점의 광고·교환 함수를 쓰고,
/// 테스트는 가짜 구현으로 바꾼다.
abstract class ScienceStarAdSource {
  int get blueStars;
  int get redStars;

  /// 광고를 한 번 보여 주고 보상(만능별)을 받으면 success.
  Future<AdRewardResult> watchAd();

  /// 만능별 [redAmount]개를 하늘별로 바꾼다(1개 → [StarEconomy.redToBlueRate]개).
  Future<bool> exchangeRedToBlue(int redAmount);
}

/// 매점이 쓰는 광고 시청([ShopService.watchRewardedAd])과 만능→하늘 교환을 그대로 쓴다.
class ShopScienceStarAdSource implements ScienceStarAdSource {
  ShopScienceStarAdSource(this._ref);

  final Ref _ref;

  GamificationRepository get _gamification =>
      _ref.read(gamificationRepositoryProvider);

  @override
  int get blueStars => _gamification.blueStars;

  @override
  int get redStars => _gamification.redStars;

  @override
  Future<AdRewardResult> watchAd() =>
      _ref.read(shopServiceProvider).watchRewardedAd();

  @override
  Future<bool> exchangeRedToBlue(int redAmount) =>
      _gamification.exchangeRedToBlue(redAmount);
}

final scienceStarAdSourceProvider = Provider<ScienceStarAdSource>(
  (ref) => ShopScienceStarAdSource(ref),
);

enum ScienceAdRefillStatus {
  /// 이미 충분해서 광고 없이 진입할 수 있다.
  alreadyEnough,

  /// 광고를 보고 필요한 하늘별을 채웠다.
  filled,

  /// 광고를 끝까지 보지 않고 닫았다.
  dismissed,

  /// 광고를 불러오거나 보여 주지 못했다.
  adFailed,

  /// 오늘 볼 수 있는 광고를 다 썼다.
  dailyLimit,

  /// 이 기기에서는 광고를 볼 수 없다.
  notSupported,

  /// 만능별을 하늘별로 바꾸지 못했다.
  exchangeFailed,
}

class ScienceAdRefillResult {
  const ScienceAdRefillResult({
    required this.status,
    this.adsWatched = 0,
    this.redExchanged = 0,
    this.blueBefore = 0,
    this.blueAfter = 0,
  });

  final ScienceAdRefillStatus status;
  final int adsWatched;
  final int redExchanged;
  final int blueBefore;
  final int blueAfter;

  /// 진입해도 되는 결과인지.
  bool get canEnter =>
      status == ScienceAdRefillStatus.alreadyEnough ||
      status == ScienceAdRefillStatus.filled;

  /// 실패했을 때 학생에게 보여 줄 안내.
  String get message {
    switch (status) {
      case ScienceAdRefillStatus.alreadyEnough:
        return '하늘 별이 충분해요.';
      case ScienceAdRefillStatus.filled:
        return '광고 $adsWatched번을 보고 하늘 별을 채웠어요.';
      case ScienceAdRefillStatus.dismissed:
        return '광고를 끝까지 보지 않아서 하늘 별을 받지 못했어요.';
      case ScienceAdRefillStatus.adFailed:
        return '광고를 불러오지 못했어요. 잠시 뒤에 다시 해 보세요.';
      case ScienceAdRefillStatus.dailyLimit:
        return '오늘 볼 수 있는 광고를 모두 봤어요.';
      case ScienceAdRefillStatus.notSupported:
        return '이 기기에서는 광고를 볼 수 없어요.';
      case ScienceAdRefillStatus.exchangeFailed:
        return '만능 별을 하늘 별로 바꾸지 못했어요.';
    }
  }
}

/// 하늘별이 [needed]개가 될 때까지 광고를 이어서 보게 한다(매점의 연속 시청과 같은 방식).
///
/// - 광고 한 번에 만능별을 받고, 필요한 만큼만 하늘별로 바꾼다(1개 → 3개).
/// - 중간에 광고가 실패하거나 닫히면 바꾸기를 하지 않는다. 하늘별은 그대로이고,
///   이미 받은 만능별은 그대로 남는다.
class ScienceStarAdRefill {
  ScienceStarAdRefill(this.source, {this.maxWatches = 20});

  final ScienceStarAdSource source;

  /// 안전 상한(무한 반복 방지).
  final int maxWatches;

  Future<ScienceAdRefillResult> fill(
    int needed, {
    void Function(int watched)? onWatched,
  }) async {
    final before = source.blueStars;
    if (before >= needed) {
      return ScienceAdRefillResult(
        status: ScienceAdRefillStatus.alreadyEnough,
        blueBefore: before,
        blueAfter: before,
      );
    }
    final deficit = needed - before;
    const rate = StarEconomy.redToBlueRate;
    final redNeeded = (deficit + rate - 1) ~/ rate;
    var watched = 0;
    ScienceAdRefillResult fail(ScienceAdRefillStatus s) => ScienceAdRefillResult(
          status: s,
          adsWatched: watched,
          blueBefore: before,
          blueAfter: source.blueStars,
        );

    while (source.redStars < redNeeded) {
      if (watched >= maxWatches) {
        return fail(ScienceAdRefillStatus.dailyLimit);
      }
      final result = await source.watchAd();
      if (!result.success) {
        switch (result.reason) {
          case AdRewardFailure.dailyLimitReached:
            return fail(ScienceAdRefillStatus.dailyLimit);
          case AdRewardFailure.dismissedWithoutReward:
            return fail(ScienceAdRefillStatus.dismissed);
          case AdRewardFailure.notSupported:
            return fail(ScienceAdRefillStatus.notSupported);
          case AdRewardFailure.adFailed:
          case null:
            return fail(ScienceAdRefillStatus.adFailed);
        }
      }
      watched++;
      onWatched?.call(watched);
    }

    if (!await source.exchangeRedToBlue(redNeeded)) {
      return fail(ScienceAdRefillStatus.exchangeFailed);
    }
    return ScienceAdRefillResult(
      status: ScienceAdRefillStatus.filled,
      adsWatched: watched,
      redExchanged: redNeeded,
      blueBefore: before,
      blueAfter: source.blueStars,
    );
  }
}
