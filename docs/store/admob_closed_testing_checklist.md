# 비공개테스트 · Google 계정 · AdMob 체크리스트

MorpheusMath (`com.morpheus_academy.app`) 기준.

## 가능 여부 (결론)

| 질문 | 답 |
|------|----|
| Play **비공개테스트** 중 AdMob 연동 가능? | **가능** |
| 지금 실광고로 수익 정산? | 유닛 등록·앱 연결 후 가능하나, **테스터가 광고를 “테스트용으로” 클릭하면 계정 위험** |
| 권장 | **실 광고 유닛 등록 + 테스터 기기를 Test device로 등록** → 광고는 “테스트 라벨”로 표시 |

앱 코드는 Google 로그인·AdMob 보상형(별 충전)을 사용합니다.  
출시 설정은 **실광고 유닛**입니다 (`AdConfig.useTestAds = false`). `testDeviceIds`에 등록된 개발 기기만 테스트 광고가 나옵니다.

---

## 1) Google 계정(로그인) 연동

### 이미 있는 것
- `google_sign_in` + (선택) Firebase Auth 연동
- `lib/core/services/google_auth_service.dart`
- 패키지명: `com.morpheus_academy.app`

### 콘솔에서 할 일

1. [Google Cloud Console](https://console.cloud.google.com/) → 프로젝트 선택(또는 Firebase와 동일 프로젝트)
2. **API 및 서비스 → 사용자 인증 정보 → OAuth 2.0 클라이언트 ID**
3. **Android** 클라이언트 추가
   - 패키지 이름: `com.morpheus_academy.app`
   - **SHA-1 (debug)**  
     `DE:1B:DB:DE:38:B8:75:9A:A4:DC:0C:4F:AF:AB:4C:D2:78:22:58:6F`
   - **SHA-256 (debug)**  
     `6E:AF:CA:43:17:84:22:36:73:0C:C1:0B:65:37:38:F2:6A:17:F6:0C:CE:1A:40:C7:2A:71:99:1F:5F:2A:C0:28`
4. Play에 올리는 **릴리스 키스토어 SHA-1**도 반드시 추가  
   (Play App Signing 사용 시 Play Console → 앱 서명에서 SHA-1 복사)
5. Firebase 사용 중이면 Firebase 콘솔 → 프로젝트 설정 → Android 앱에 동일 SHA 등록 후 `google-services.json` 갱신

### 앱에서 확인
- 설정/상점 → Google 로그인 → 계정 선택 → 이메일·표시명 저장되는지

---

## 2) AdMob 연동 (비공개테스트)

### 콘솔

1. [AdMob](https://apps.admob.com/) 가입(결제 프로필·약관 동의)
2. **앱 추가**
   - Android · 패키지 `com.morpheus_academy.app`
   - Play에 아직 미게시여도 **수동 추가** 가능 (스토어 링크는 나중에 연결)
3. **광고 단위 → 보상형(Rewarded)** 생성 → Unit ID 복사
4. **설정 → 테스트 기기**에 테스터 휴대폰/태블릿 추가  
   또는 앱 Logcat의 `setTestDeviceIds(Arrays.asList("XXXX"))` 값을 코드에 넣기

### 코드에 넣을 값 (`lib/core/constants/ad_config.dart`) — 반영됨

```dart
static const useTestAds = false;

static const productionAndroidAppId =
    'ca-app-pub-3812507967094744~8655971326';
static const productionAndroidRewardedUnitId =
    'ca-app-pub-3812507967094744/3730947709';

static const testDeviceIds = <String>[
  'FC449CC9700068FA016A22F15009A789', // 반영됨
];

// useTestAds = false 가 현재 출시 값
```

### Manifest

`APPLICATION_ID` = `ca-app-pub-3812507967094744~8655971326` (**반영됨**)

### Ad failed to load : 3 / Account not approved yet

결제 프로필·계정 검토가 끝나기 전에는 **실유닛으로 광고가 안 나올 수 있습니다.**  
코드의 `useTestAds` 는 false 로 둡니다. 등록된 테스트 기기에서 상점 UI를 확인하세요.

### 테스터에게 안내할 말

- `testDeviceIds`에 등록된 기기만 **Test Ad / 테스트 광고** 표시가 납니다. 그 밖 테스터 기기에는 실광고가 나옵니다.
- 광고를 “얼마나 잘 뜨는지” 확인용으로 **반복 클릭·강제 클릭 금지** (실광고일 때 특히)

---

## 3) 작업 순서 요약

1. Google Cloud/Firebase에 SHA-1 등록 → 로그인 동작 확인  
2. AdMob 앱·Rewarded 유닛 생성  
3. `ad_config.dart` + Manifest에 ID 기입, `testDeviceIds` 등록  
4. `useTestAds = false`  
5. 비공개테스트 AAB 업로드 → 테스터 기기에서 상점 「광고 시청」 확인  
6. **프로덕션 출시 직전**: Test device 목록 정리(본인 기기만 유지하거나 비움)

---

## 4) 코드 위치

| 파일 | 역할 |
|------|------|
| `lib/core/constants/ad_config.dart` | 테스트/실 ID, testDeviceIds |
| `lib/core/services/admob_service.dart` | 초기화·리워드 표시 |
| `lib/core/services/google_auth_service.dart` | Google 로그인 |
| `docs/store/admob_google_setup.md` | 전체 설정 가이드 |

---

## 참고

- 비공개테스트 ≠ AdMob 사용 금지
- 위험한 것: **실유닛 + 테스터에게 광고 클릭 유도** (invalid traffic)
- 안전한 것: **실유닛 + Test device** 또는 **공식 테스트 유닛 ID**
