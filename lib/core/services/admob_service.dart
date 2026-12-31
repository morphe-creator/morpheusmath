import 'dart:async';
import 'package:morpheusmath/core/services/family_access_policy.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/ad_config.dart';

// google_mobile_ads 는 모바일 전용. Windows/Web 빌드 시 import 는 유지하되
// 호출부는 [AdConfig.isMobileAdsSupported]로 가드한다.
import 'package:google_mobile_ads/google_mobile_ads.dart';

final adMobServiceProvider = Provider<AdMobService>((ref) {
  final service = AdMobService();
  ref.onDispose(service.dispose);
  return service;
});

/// Small SDK boundary: injected only by tests; production uses the same SDK.
abstract interface class AdMobClient {
  bool get isSupported;
  Future<void> configure(RequestConfiguration config);
  Future<void> initialize();
  Future<void> loadRewarded(
    String adUnitId,
    AdRequest request,
    RewardedAdLoadCallback callback,
  );
}

class _GoogleAdMobClient implements AdMobClient {
  const _GoogleAdMobClient();

  @override
  bool get isSupported => FamilyAccessPolicy.commerceAndAdsAllowed && AdConfig.isMobileAdsSupported;

  @override
  Future<void> configure(RequestConfiguration config) =>
      MobileAds.instance.updateRequestConfiguration(config);

  @override
  Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  @override
  Future<void> loadRewarded(
    String adUnitId,
    AdRequest request,
    RewardedAdLoadCallback callback,
  ) => RewardedAd.load(
    adUnitId: adUnitId,
    request: request,
    rewardedAdLoadCallback: callback,
  );
}

/// AdMob 리워드 광고 로드·표시.
class AdMobService {
  AdMobService({AdMobClient? client})
      : _client = client ?? const _GoogleAdMobClient();

  final AdMobClient _client;
  RewardedAd? _rewardedAd;
  bool _initialized = false;
  bool _loading = false;
  bool _disposed = false;
  Future<void>? _initializing;

  bool get isSupported => _client.isSupported;

  bool get isReady => !_disposed && _initialized && _rewardedAd != null;

  Future<void> initialize() {
    if (_disposed || _initialized || !isSupported) {
      return Future<void>.value();
    }
    return _initializing ??= _initializeOnce().whenComplete(() {
      _initializing = null;
    });
  }

  Future<void> _initializeOnce() async {
    try {
      // 비공개테스트: 실유닛을 쓰더라도 테스트 기기로 등록해
      // 무효 클릭·계정 제한을 피한다.
      //
      // 전연령(아동 포함) 대응: 모든 사용자를 아동 기준으로 처리한다.
      // 테스트 기기 목록이 비어 있어도 아동 기준·G 등급 설정은 항상 넣는다.
      // (지원 중단된 tagForChildDirectedTreatment / tagForUnderAgeOfConsent 는 쓰지 않음)
      await _client.configure(
        RequestConfiguration(
          testDeviceIds: AdConfig.testDeviceIds,
          ageRestrictedTreatment: AdConfig.ageRestrictedTreatment,
          maxAdContentRating: AdConfig.maxAdContentRating,
        ),
      );
      debugPrint(
        'AdMob: child-safe request config applied '
        '(ageRestrictedTreatment=child, maxAdContentRating=G) · '
        'testDeviceIds=${AdConfig.testDeviceIds.length} registered',
      );
      if (AdConfig.testDeviceIds.isEmpty && !AdConfig.preferTestAds) {
        debugPrint(
          'AdMob WARNING: 실유닛 빌드인데 testDeviceIds 가 비어 있습니다. '
          'Logcat에서 setTestDeviceIds("…") 값을 AdConfig.testDeviceIds 에 넣으세요.',
        );
      }
      if (_disposed) return;
      await _client.initialize();
      if (_disposed) return;
      _initialized = true;
      debugPrint(
        'AdMob initialized · preferTestAds=${AdConfig.preferTestAds} '
        'useTestAds=${AdConfig.useTestAds} '
        'unit=${AdConfig.rewardedUnitId}',
      );
      // 비동기 프리로드 (실패해도 앱 기동은 계속)
      unawaited(preloadRewarded());
    } catch (e, st) {
      _initialized = false;
      debugPrint('AdMobService.initialize failed: $e\n$st');
    }
  }

  Future<void> preloadRewarded() async {
    if (_disposed || !_initialized || !isSupported || _loading || _rewardedAd != null) return;
    _loading = true;
    try {
      final completer = Completer<void>();
      await _client.loadRewarded(
        AdConfig.rewardedUnitId,
        AdConfig.adRequest,
        RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (_disposed || !_initialized) {
              ad.dispose();
              _loading = false;
              if (!completer.isCompleted) completer.complete();
              return;
            }
            _rewardedAd = ad;
            _loading = false;
            if (!completer.isCompleted) completer.complete();
          },
          onAdFailedToLoad: (error) {
            debugPrint(
              'AdMob rewarded load failed: ${error.code} ${error.message}',
            );
            _rewardedAd = null;
            _loading = false;
            if (!completer.isCompleted) completer.complete();
          },
        ),
      );
      await completer.future.timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          _loading = false;
        },
      );
    } catch (e, st) {
      _loading = false;
      debugPrint('AdMobService.preloadRewarded: $e\n$st');
    }
  }

  /// 리워드 광고를 보여 주고, 사용자가 보상을 획득하면 true.
  ///
  /// - 미지원 플랫폼: [AdShowResult.notSupported]
  /// - 로드 실패: [AdShowResult.loadFailed]
  /// - 닫힘(보상 없음): [AdShowResult.dismissedWithoutReward]
  /// - 보상 획득: [AdShowResult.rewarded]
  Future<AdShowResult> showRewardedAd() async {
    if (_disposed || !isSupported) {
      return AdShowResult.notSupported;
    }

    if (!_initialized) {
      await initialize();
    }
    if (_disposed || !_initialized) return AdShowResult.loadFailed;

    if (_rewardedAd == null) {
      await preloadRewarded();
    }

    final ad = _rewardedAd;
    if (_disposed || !_initialized || ad == null) {
      return AdShowResult.loadFailed;
    }

    // 한 번 쓴 광고는 재사용 불가 → 즉시 비우고 다음 프리로드
    _rewardedAd = null;

    final completer = Completer<AdShowResult>();
    var earned = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!completer.isCompleted) {
          completer.complete(
            earned
                ? AdShowResult.rewarded
                : AdShowResult.dismissedWithoutReward,
          );
        }
        unawaited(preloadRewarded());
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('AdMob show failed: ${error.code} ${error.message}');
        ad.dispose();
        if (!completer.isCompleted) {
          completer.complete(AdShowResult.showFailed);
        }
        unawaited(preloadRewarded());
      },
    );

    await ad.show(
      onUserEarnedReward: (ad, reward) {
        earned = true;
        debugPrint(
          'AdMob reward earned: ${reward.amount} ${reward.type}',
        );
      },
    );

    return completer.future.timeout(
      const Duration(minutes: 5),
      onTimeout: () =>
          earned ? AdShowResult.rewarded : AdShowResult.showFailed,
    );
  }

  void dispose() {
    _disposed = true;
    _initialized = false;
    _rewardedAd?.dispose();
    _rewardedAd = null;
  }
}

enum AdShowResult {
  rewarded,
  dismissedWithoutReward,
  loadFailed,
  showFailed,
  notSupported,
}
