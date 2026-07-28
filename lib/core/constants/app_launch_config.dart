/// 스토어·결제·광고 계정 등록에 쓰는 공식 앱 정보 (Phase 0).
abstract final class AppLaunchConfig {
  /// Android applicationId / iOS Bundle Identifier (변경 시 스토어 재등록 필요).
  static const packageId = 'com.morpheus_academy.app';

  /// Play Console·App Store 스토어 표기명.
  static const storeDisplayNameKo = '모페 학습훈련소';
  static const storeDisplayNameEn = 'Morpheus Training Center';

  /// [pubspec.yaml] version 과 동기화.
  static const appVersion = '0.1.0';
  static const buildNumber = 1;

  static String get versionLabel => '$appVersion+$buildNumber';

  /// 스토어·Play Console·AdMob 고객지원 이메일.
  static const supportEmail = 'morpheschool@gmail.com';

  /// GitHub Pages 배포 시 docs/store/HOSTING.md 참고.
  /// 저장소: https://github.com/morphe-creator/morpheusmath
  static const _policyBaseUrl =
      'https://morphe-creator.github.io/morpheusmath'

  /// Phase 1 — 개인정보처리방침 공개 URL (Notion, GitHub Pages 등).
  static const privacyPolicyUrl = '$_policyBaseUrl/privacy-policy.html';

  /// Phase 1 — 이용약관 공개 URL.
  static const termsOfServiceUrl = '$_policyBaseUrl/terms-of-service.html';

  /// 출시 후 스토어 링크 (선택).
  static const playStoreUrl = '';
  static const appStoreUrl = '';

  static bool get hasSupportEmail => supportEmail.isNotEmpty;

  static bool get hasPrivacyPolicy => privacyPolicyUrl.isNotEmpty;

  static bool get hasTermsOfService => termsOfServiceUrl.isNotEmpty;

  /// 스토어 심사 전 최소 요건: 지원 이메일 + 개인정보처리방침 URL.
  static bool get isStoreListingReady =>
      hasSupportEmail && hasPrivacyPolicy;
}