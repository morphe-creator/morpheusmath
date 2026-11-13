import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/ad_config.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/admob_service.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/iap_service.dart';
import 'package:morpheusmath/core/services/network_check.dart';
import 'package:morpheusmath/core/services/purchase_recorder.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/shop/data/shop_catalog.dart';
import 'package:morpheusmath/features/shop/domain/star_pack.dart';
import 'package:shared_preferences/shared_preferences.dart';

final shopServiceProvider = Provider<ShopService>((ref) {
  final iap = ref.watch(iapServiceProvider);
  final gamification = ref.watch(gamificationRepositoryProvider);
  final service = ShopService(
    ref.watch(sharedPreferencesProvider),
    gamification,
    ref.watch(adMobServiceProvider),
    ref.watch(googleAuthServiceProvider),
    iap,
  );
  // IAP 성공 시 서버가 확정한 잔액만 로컬 화면에 반영
  iap.onServerStarsBalance = (serverBalance, starsGranted) async {
    if (serverBalance == null) {
      // 로그아웃 구매 또는 서버 잔액이 아직 없으면 기기에만 더한다. 시드로 계정에 몰래 합치지 않는다.
      await gamification.addPurchasedStars(starsGranted, labelKo: '별 충전');
      await ref.read(cloudSyncServiceProvider).flushPushNow(reason: 'iap');
      return;
    }
    // 보내지 않은 사용이 있으면 덮지 않는다. 아래 동기화가 서버 잔액으로 맞춘다.
    await gamification.applyServerBalances(red: serverBalance);
    debugPrint('ShopService: applied server red-star balance $serverBalance');
    await ref.read(cloudSyncServiceProvider).flushPushNow(reason: 'iap');
  };
  service.onAfterAdReward = () async {
    final sync = ref.read(cloudSyncServiceProvider);
    // 광고 보상으로 만능별이 늘었으니 잔액·진도를 즉시 올리고, 주간 사용 통계도  Cond션 시 전송.
    await sync.flushPushNow(reason: 'ad-reward');
    await sync.maybeFlushStarSpendWeekly();
  };
  return service;
});

/// 통합 별 구매(IAP)·테스트 충전·AdMob 리워드 (수학·영어 공용).
class ShopService {
  ShopService(
    this._prefs,
    this._gamification,
    this._ads,
    this._googleAuth,
    this._iap,
  );

  final SharedPreferences _prefs;
  final GamificationRepository _gamification;
  final AdMobService _ads;
  final GoogleAuthService _googleAuth;
  final IapService _iap;

  /// 광고 보상 직후(네트워크 가능 시점). 주간 별사용 요약 플러시용.
  Future<void> Function()? onAfterAdReward;

  /// 만능(공용 충전) 잔액.
  int get walletStars => _gamification.redStars;
  int get redStars => _gamification.redStars;
  int get blueStars => _gamification.blueStars;
  int get yellowStars => _gamification.yellowStars;

  GoogleAccountSnapshot? get googleAccount => _googleAuth.currentAccount;

  bool get isGoogleSignedIn => _googleAuth.isSignedIn;

  bool get isIapAvailable => _iap.isAvailable;

  bool get showTestStarCharge =>
      IapConfig.showTestStarCharge &&
      (_googleAuth.currentAccount?.isAdmin ?? false);

  /// 스토어 표시 가격 (없으면 null → 카탈로그 KRW 표시).
  String? storePriceFor(StarPack pack) => _iap.storePriceLabel(pack.id);

  Future<void> ensureIapReady() async {
    if (!_iap.isInitialized) {
      await _iap.initialize();
    }
  }

  /// **실제 인앱 결제**로 별 패키지 구매.
  ///
  /// Play/App Store 상품이 등록·조회되어야 성공합니다.
  /// 테스트 충전은 [grantTestStars] 를 사용하세요.
  Future<ShopPurchaseResult> purchaseStarPack(StarPack pack) async {
    await ensureIapReady();

    final outcome = await _iap.buyStarPack(pack);
    switch (outcome.status) {
      case IapPurchaseStatus.success:
        return ShopPurchaseResult(
          success: true,
          starsGranted: outcome.starsGranted > 0
              ? outcome.starsGranted
              : pack.starAmount,
          newBalance: _gamification.walletStars,
          source: ShopPurchaseSource.iap,
        );
      case IapPurchaseStatus.canceled:
        return const ShopPurchaseResult(
          success: false,
          failure: ShopPurchaseFailure.canceled,
          source: ShopPurchaseSource.iap,
        );
      case IapPurchaseStatus.storeUnavailable:
        return const ShopPurchaseResult(
          success: false,
          failure: ShopPurchaseFailure.storeUnavailable,
          source: ShopPurchaseSource.iap,
        );
      case IapPurchaseStatus.productNotFound:
        return ShopPurchaseResult(
          success: false,
          failure: ShopPurchaseFailure.productNotFound,
          errorMessage: pack.id,
          source: ShopPurchaseSource.iap,
        );
      case IapPurchaseStatus.failed:
        return ShopPurchaseResult(
          success: false,
          failure: ShopPurchaseFailure.failed,
          errorMessage: outcome.message,
          source: ShopPurchaseSource.iap,
        );
    }
  }

  /// **테스트 전용** 별 충전 (결제 없음).
  ///
  /// 관리자 + [IapConfig.showTestStarCharge] 일 때만 지급.
  Future<ShopPurchaseResult> grantTestStars(int amount) async {
    if (!showTestStarCharge) {
      return const ShopPurchaseResult(
        success: false,
        failure: ShopPurchaseFailure.testDisabled,
        source: ShopPurchaseSource.test,
      );
    }
    if (amount <= 0) {
      return const ShopPurchaseResult(
        success: false,
        failure: ShopPurchaseFailure.failed,
        source: ShopPurchaseSource.test,
      );
    }
    await _gamification.addStars(
      StarKind.red,
      amount,
      category: StarLedgerCategory.other,
      labelKo: '테스트 충전',
      serverReason: 'admin-test',
    );
    debugPrint('ShopService: TEST grant +$amount red stars (no payment)');
    return ShopPurchaseResult(
      success: true,
      starsGranted: amount,
      newBalance: _gamification.redStars,
      source: ShopPurchaseSource.test,
    );
  }

  /// 만능 → 하늘 교환.
  Future<bool> exchangeToBlue(int redAmount) async {
    final ok = await _gamification.exchangeRedToBlue(redAmount);
    return ok;
  }

  /// 만능 → 노랑 교환.
  Future<bool> exchangeToYellow(int redAmount) async {
    final ok = await _gamification.exchangeRedToYellow(redAmount);
    return ok;
  }

  /// 테스트: 카탈로그 패키지 분량만큼 무료 충전.
  Future<ShopPurchaseResult> grantTestStarPack(StarPack pack) =>
      grantTestStars(pack.starAmount);

  /// 서버가 'too-fast'(최소 간격 미달)로 돌려줬을 때 다시 확인하기까지 기다리는 시간.
  @visibleForTesting
  static Duration adClaimRetryDelay = const Duration(seconds: 21);

  /// AdMob 리워드 광고 한 편 시청 후 별 지급. 서버가 서울 날짜 기준 하루 50회와
  /// 최소 간격 20초를 확인한다. 연속 시청은 화면에서 한 편씩 사용자가 이어서 누른다.
  /// 서버가 남은 횟수(remaining)를 알려 주면 [AdRewardResult.remaining]에 담는다.
  Future<AdRewardResult> watchRewardedAd() async {
    // 게스트는 광고 보상을 받을 수 없다. 광고를 보여 주기 전에 막는다.
    if (GamificationRepository.isGuest) {
      return const AdRewardResult(
        success: false,
        reason: AdRewardFailure.notSupported,
      );
    }
    // 오프라인이면 광고를 보여 주지 않는다(보고 나서 보상을 못 받는 일 방지).
    if (!await NetworkCheck.isOnline()) {
      return const AdRewardResult(
        success: false,
        reason: AdRewardFailure.adFailed,
      );
    }

    if (AdConfig.isMobileAdsSupported) {
      final showResult = await _ads.showRewardedAd();
      switch (showResult) {
        case AdShowResult.rewarded:
          break;
        case AdShowResult.dismissedWithoutReward:
          return const AdRewardResult(
            success: false,
            reason: AdRewardFailure.dismissedWithoutReward,
          );
        case AdShowResult.loadFailed:
        case AdShowResult.showFailed:
          return const AdRewardResult(
            success: false,
            reason: AdRewardFailure.adFailed,
          );
        case AdShowResult.notSupported:
          return const AdRewardResult(
            success: false,
            reason: AdRewardFailure.notSupported,
          );
      }
    } else if (!kDebugMode) {
      // 웹·데스크톱 모의 보상은 디버그 빌드에서만.
      return const AdRewardResult(
        success: false,
        reason: AdRewardFailure.notSupported,
      );
    } else {
      debugPrint(
        'ShopService.watchRewardedAd: non-mobile → simulated reward',
      );
      await Future<void>.delayed(const Duration(seconds: 2));
    }

    // 로그인 상태면 서버가 지급·횟수 제한을 정한다. 서버 잔액이 있으면 그 값에 맞춘다.
    var granted = ShopCatalog.adRewardStars;
    Map<String, Object?>? server;
    try {
      server = await PurchaseRecorder(_prefs).claimAdReward();
      // 연속 시청: 서버 최소 간격보다 빨리 끝난 짧은 광고는 잠깐 기다렸다 한 번만 다시 확인.
      if (server?['status']?.toString() == 'too-fast') {
        await Future<void>.delayed(adClaimRetryDelay);
        server = await PurchaseRecorder(_prefs).claimAdReward();
      }
    } catch (e, st) {
      debugPrint('ShopService.claimAdReward: $e\n$st');
      return const AdRewardResult(
        success: false,
        reason: AdRewardFailure.adFailed,
      );
    }
    if (server == null) {
      // 로그인·Firebase 가 없으면 서버가 확인할 수 없으니 지급하지 않는다.
      return const AdRewardResult(
        success: false,
        reason: AdRewardFailure.adFailed,
      );
    }
    int? remaining;
    {
      final status = server['status']?.toString() ?? '';
      if (status == 'daily-limit') {
        // 서버의 하루 한도(50회)를 넘었을 때의 응답.
        return const AdRewardResult(
          success: false,
          reason: AdRewardFailure.dailyLimitReached,
        );
      }
      if (status != 'granted') {
        return const AdRewardResult(
          success: false,
          reason: AdRewardFailure.adFailed,
        );
      }
      final amount = server['amount'];
      if (amount is num && amount > 0) granted = amount.toInt();
      final left = server['remaining'];
      if (left is num) remaining = left.toInt();
      final serverRed = server['redStars'];
      if (server['redKnown'] == true && serverRed is num) {
        // 서버 잔액 - 지급분으로 맞춘 뒤 원장과 함께 더해 최종값이 서버와 같게 한다.
        await _gamification.applyServerBalances(red: serverRed.toInt() - granted);
      }
    }

    await _gamification.addStars(
      StarKind.red,
      granted,
      category: StarLedgerCategory.ad,
      labelKo: '광고 보상',
    );
    try {
      await onAfterAdReward?.call();
    } catch (e, st) {
      debugPrint('ShopService.onAfterAdReward: $e\n$st');
    }

    return AdRewardResult(
      success: true,
      starsGranted: granted,
      newBalance: _gamification.redStars,
      remaining: remaining,
    );
  }

  Future<GoogleSignInResult> signInWithGoogle() => _googleAuth.signIn();

  Future<void> signOutGoogle() => _googleAuth.signOut();
}

enum ShopPurchaseSource { iap, test }

enum ShopPurchaseFailure {
  canceled,
  failed,
  storeUnavailable,
  productNotFound,
  testDisabled,
}

class ShopPurchaseResult {
  const ShopPurchaseResult({
    required this.success,
    this.starsGranted = 0,
    this.newBalance = 0,
    this.errorMessage,
    this.failure,
    this.source = ShopPurchaseSource.iap,
  });

  final bool success;
  final int starsGranted;
  final int newBalance;
  final String? errorMessage;
  final ShopPurchaseFailure? failure;
  final ShopPurchaseSource source;
}

enum AdRewardFailure {
  dailyLimitReached,
  adFailed,
  dismissedWithoutReward,
  notSupported,
}

class AdRewardResult {
  const AdRewardResult({
    required this.success,
    this.starsGranted = 0,
    this.newBalance = 0,
    this.reason,
    this.remaining,
  });

  final bool success;
  final int starsGranted;
  final int newBalance;
  final AdRewardFailure? reason;

  /// 오늘 더 받을 수 있는 광고 보상 횟수. 서버가 알려 주지 않으면 null.
  final int? remaining;
}
