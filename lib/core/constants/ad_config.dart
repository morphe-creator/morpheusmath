import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob 앱·유닛 ID.
///
/// ## 출시·Play 제출 (권장)
/// 1. AdMob에 실 App ID / Rewarded 유닛이 있고 [production*]과 일치하는지 확인.
/// 2. [useTestAds] = false (강제 데모 끄기).
/// 3. **디버그 빌드**는 아래 로직으로 Google 데모 유닛을 쓰고,
///    **릴리스/프로필(스토어) 빌드**는 production 유닛을 씁니다.
/// 4. [testDeviceIds]에 본인 기기를 넣거나 AdMob → 설정 → 테스트 기기에 등록
///    → 실유닛이라도 해당 기기에는 테스트 광고 (무효 클릭 방지).
///
/// ## 개발만 강제 데모
/// [useTestAds] = true 이면 빌드 종류와 무관하게 Google 공식 데모 ID만 사용.
abstract final class AdConfig {
  /// true면 Google 공식 데모 ID만 사용 (빌드 무관).
  /// false = 디버그는 데모, 릴리스·프로필은 production* (모패스쿨 AdMob).
  ///
  /// AdMob 계정 미승인 때만 true로 되돌리세요.
  static const useTestAds = false;

  /// 전연령(아동 포함) 대응: 모든 사용자를 아동 기준으로 처리한다.
  /// [MobileAds] 초기화 전에 적용한다.
  static const ageRestrictedTreatment = AgeRestrictedTreatment.child;

  /// 광고 콘텐츠 등급 상한: 전체이용가(G).
  static final String maxAdContentRating = MaxAdContentRating.g;

  /// 모든 광고 요청은 개인 맞춤이 아닌 광고로 보낸다.
  static const adRequest = AdRequest(nonPersonalizedAds: true);

  /// AdMob 테스트 기기 ID 목록 (로그/콘솔에서 확인).
  ///
  /// Android Logcat 예:
  /// `Use RequestConfiguration.Builder.setTestDeviceIds(Arrays.asList("XXXXXXXX"))`
  ///
  /// AdMob UI: 설정 → 테스트 기기 에도 동일 등록 권장.
  static const testDeviceIds = <String>[
    // SM 실기기 (Logcat 2026-08)
    'FC449CC9700068FA016A22F15009A789',
  ];

  // --- Google 공식 테스트 App ID ---
  static const testAndroidAppId = 'ca-app-pub-3940256099942544~3347511713';
  static const testIosAppId = 'ca-app-pub-3940256099942544~1458002511';

  // --- Google 공식 테스트 Rewarded unit ---
  static const testAndroidRewardedUnitId =
      'ca-app-pub-3940256099942544/5224354917';
  static const testIosRewardedUnitId = 'ca-app-pub-3940256099942544/1712485313';

  // --- 프로덕션 · 모패스쿨 AdMob (Android) ---
  static const productionAndroidAppId =
      'ca-app-pub-3812507967094744~8655971326';

  /// iOS 앱을 AdMob에 추가하면 교체
  static const productionIosAppId = 'ca-app-pub-3812507967094744~6122715209';

  /// Rewarded 유닛 (콘솔에서 SDK/광고 단위 ID로 표시)
  static const productionAndroidRewardedUnitId =
      'ca-app-pub-3812507967094744/3730947709';
  static const productionIosRewardedUnitId =
      'ca-app-pub-3812507967094744/7096197161';

  static bool get isMobileAdsSupported {
    if (kIsWeb) return false;
    try {
      return Platform.isAndroid || Platform.isIOS;
    } catch (_) {
      return false;
    }
  }

  /// 현재 플랫폼의 production ID가 아직 플레이스홀더인지 확인한다.
  static bool get productionIdsConfigured {
    if (kIsWeb) return false;
    final appId = Platform.isIOS ? productionIosAppId : productionAndroidAppId;
    final unitId = Platform.isIOS
        ? productionIosRewardedUnitId
        : productionAndroidRewardedUnitId;
    return _isConfiguredAdMobId(appId) && _isConfiguredAdMobId(unitId);
  }

  static bool _isConfiguredAdMobId(String value) {
    return value.startsWith('ca-app-pub-') &&
        !value.contains('XXXX') &&
        !value.contains('YYYY') &&
        !value.contains('ZZZZ');
  }

  /// 데모 유닛을 쓸지.
  ///
  /// - [useTestAds] true → 항상 데모
  /// - 디버그 빌드 → 데모 (실클릭·무효 트래픽 방지)
  /// - 릴리스/프로필 + production 설정됨 → 실유닛
  /// - production 미설정 → 데모
  static bool get preferTestAds {
    if (useTestAds) return true;
    if (!productionIdsConfigured) return true;
    if (kDebugMode) return true;
    return false;
  }

  /// 실제 요청에 쓸 App ID.
  static String get appId {
    if (preferTestAds) {
      return Platform.isIOS ? testIosAppId : testAndroidAppId;
    }
    return Platform.isIOS ? productionIosAppId : productionAndroidAppId;
  }

  static String get rewardedUnitId {
    if (preferTestAds) {
      return Platform.isIOS ? testIosRewardedUnitId : testAndroidRewardedUnitId;
    }
    return Platform.isIOS
        ? productionIosRewardedUnitId
        : productionAndroidRewardedUnitId;
  }

  /// Manifest / Info.plist 와 동일해야 하는 값 (빌드 타임 메타데이터용 참고).
  /// Android Manifest는 항상 production App ID를 씁니다.
  static String get manifestAndroidAppId => productionAndroidAppId;
}
