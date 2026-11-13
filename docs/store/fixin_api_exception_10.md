# Google 로그인 ApiException: 10 해결

## 증상

```
PlatformException(sign_in_failed, com.google.android.gms.common.api.ApiException: 10: , null, null)
```

네트워크 안내가 나와도, **대부분 SHA-1 / OAuth 설정 문제**입니다. (코드 10 = `DEVELOPER_ERROR`)

## 원인 (이 프로젝트에서 확인됨)

`android/app/google-services.json` 의

```json
"oauth_client": []
```

가 **비어 있음** → Firebase/Google Cloud에 **Android SHA-1이 등록되지 않아** OAuth 클라이언트가 생성되지 않은 상태.

패키지: `com.morpheus_academy.app`  
Firebase 프로젝트: `morphetrainning`

## 해결 순서

### 1) Firebase에 SHA 등록

1. [Firebase Console](https://console.firebase.google.com/) → `morphetrainning`
2. ⚙️ 프로젝트 설정 → **일반** → Android 앱 `com.morpheus_academy.app`
3. **디지털 지문 추가**에 아래를 **둘 다** 넣기

| 용도 | SHA-1 |
|------|--------|
| Debug (`flutter run`) | `DE:1B:DB:DE:38:B8:75:9A:A4:DC:0C:4F:AF:AB:4C:D2:78:22:58:6F` |
| Upload/릴리스 서명 | `7A:A9:64:88:F3:E5:54:1C:A0:C4:4C:E5:28:9D:7F:67:77:FA:00:65` |

Play App Signing 사용 시 → Play Console → 앱 서명 → **앱 서명 키 인증서 SHA-1**도 추가.

### 2) google-services.json 다시 받기

1. 같은 화면에서 **google-services.json 다운로드**
2. `android/app/google-services.json` **덮어쓰기**
3. 파일 안에 `"oauth_client": [ { ... } ]` 처럼 **비어 있지 않은지** 확인

### 3) (권장) Google Cloud OAuth 동의 화면

1. [Google Cloud](https://console.cloud.google.com/) → 같은 프로젝트
2. **API 및 서비스 → OAuth 동의 화면** → 테스트 사용자에 본인 Gmail 추가 (외부/테스트 모드일 때)
3. **사용자 인증 정보**에 Android OAuth 클라이언트가 생겼는지 확인  
   (Firebase에 SHA 넣으면 보통 자동 생성)

### 4) 앱 재설치

```powershell
flutter clean
flutter run
```

설정이 캐시되면 예전 오류가 남을 수 있어 **앱 삭제 후 재설치**가 안전합니다.

## 확인

로그인 성공 시 Logcat에 `GoogleAuthService.signIn: google ok` 비슷한 로그가 보입니다.
