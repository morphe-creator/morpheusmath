# Google 계정 · AdMob 연동 설정 가이드

앱에 **Google 로그인**과 **AdMob 리워드 광고 → 별 충전**이 연동되어 있습니다.

> **비공개테스트 중이면** 먼저  
> [`admob_closed_testing_checklist.md`](./admob_closed_testing_checklist.md)  
> 를 보세요. (실유닛 + 테스트 기기 권장)

## 동작 요약

| 기능 | 설명 |
|------|------|
| Google 로그인 | 별 상점 / 설정에서 연동. 로컬에 id·이메일·표시명 저장 |
| 광고 시청 | AdMob Rewarded Ad 시청 완료 시 별 지급 (하루 최대 10회) |
| 보상 별 | `ShopCatalog.adRewardStars` (현재 5×1.5 ≈ 8개) |
| 데스크톱 | AdMob 미지원 → 개발용 시뮬레이션 지급 |

## 1. AdMob 출시 설정

1. [AdMob 콘솔](https://apps.admob.com/)에서 앱 등록
2. **보상형 광고(Rewarded)** 유닛 생성
3. `lib/core/constants/ad_config.dart` 수정:
   - `productionAndroidAppId` / `productionIosAppId`
   - `productionAndroidRewardedUnitId` / `productionIosRewardedUnitId`
   - **`useTestAds = false`** (출시 빌드)
4. Android `AndroidManifest.xml` 의  
   `com.google.android.gms.ads.APPLICATION_ID` 를 실제 App ID로 교체
5. iOS `Info.plist` 의 `GADApplicationIdentifier` 를 실제 App ID로 교체

현재 기본값은 **Google 공식 테스트 ID**입니다. 실기기 테스트 시 테스트 광고가 표시됩니다.

## 2. Google 로그인 설정 (Android)

1. [Google Cloud Console](https://console.cloud.google.com/) → OAuth 클라이언트
2. Android 클라이언트:
   - 패키지명: `com.morpheus_academy.app`
   - SHA-1: debug / release keystore 지문 등록
3. (선택) Firebase 프로젝트에 앱을 연결하면 설정이 더 쉽습니다.

```bash
# debug SHA-1 예시
keytool -list -v -alias androiddebugkey \
  -keystore %USERPROFILE%\.android\debug.keystore -storepass android
```

## 3. Google 로그인 설정 (iOS)

1. Xcode에서 `REVERSED_CLIENT_ID` URL scheme 추가 (GoogleService-Info.plist 사용 시)
2. 또는 Google Cloud iOS OAuth 클라이언트 ID 등록

## 4. 코드 위치

- `lib/core/services/admob_service.dart` — 광고 로드/표시
- `lib/core/services/google_auth_service.dart` — Google 연동
- `lib/features/shop/data/shop_service.dart` — 광고 성공 시 별 지급
- `lib/features/shop/presentation/shop_screen.dart` — UI
- `lib/main.dart` — 기동 시 AdMob·Google 세션 초기화

## 5. 인앱 결제 (IAP)

패키지: `in_app_purchase` · 소모성 별 패키지.

| 상품 ID | 별 | 참고 가격(KRW) |
|---------|-----|----------------|
| `stars_75` | 75 | 1,500 |
| `stars_150` | 150 | 3,000 |
| `stars_300` | 300 | 6,000 |
| `stars_600` | 600 | 10,000 |

### Play Console

1. 앱 `com.morpheus_academy.app` 등록
2. **수익 창출 → 상품 → 인앱 상품** 에서 위 ID를 **소모품(consumable)** 으로 생성
3. 라이선스 테스터 계정 추가 (무료 테스트 결제)
4. 내부 테스트 트랙에 서명 APK/AAB 업로드 후 실기기에서 결제 테스트

### App Store Connect

1. 동일 product ID로 Consumable IAP 등록
2. Sandbox 테스터로 결제 확인

### 테스트 별 충전 (결제 없음)

- 상점 화면 **「테스트 별 충전」** 섹션 (+10 / +50 / +100 / +500)
- 코드: `ShopService.grantTestStars` · 플래그 `IapConfig.allowTestStarChargeInRelease`
- **관리자 계정에서만** 표시·지급. 일반 계정은 디버그 빌드에서도 숨김.
- **스토어 출시 전** `allowTestStarChargeInRelease = false` 권장 (디버그 빌드만 테스트 충전)

### 코드

- `lib/core/services/iap_service.dart`
- `lib/core/constants/iap_config.dart`
- `lib/features/shop/data/shop_service.dart` — `purchaseStarPack` (실결제) / `grantTestStars` (테스트)

## 6. 정책 참고

- 광고를 끝까지 시청한 경우에만 별 지급 (`onUserEarnedReward`)
- 일일 시청 횟수 제한으로 남용 완화
- 개인정보처리방침에 AdMob·Google 로그인·인앱 결제 수집 항목 명시 권장
- 출시 전 서버 영수증 검증 권장 (현재는 클라이언트 지급)
