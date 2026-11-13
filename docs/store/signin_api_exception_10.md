# 할일 1 · Google 로그인 ApiException 10 상세 해결

## 증상

```
PlatformException(sign_in_failed, ... ApiException: 10: , null, null)
```

화면에 “네트워크를 확인하라”고 나와도, **코드 10 = DEVELOPER_ERROR** 입니다.  
대부분 **SHA-1 미등록 → OAuth 클라이언트 없음**입니다.

## 현재 프로젝트 상태 (확인됨)

| 항목 | 값 |
|------|-----|
| Firebase 프로젝트 | `morphetrainning` |
| Android 패키지 | `com.morpheus_academy.app` |
| `google-services.json` 위치 | `android/app/google-services.json` |
| `oauth_client` | **비어 있음 `[]`** ← 문제의 직접 원인 |

---

## 준비물

- 브라우저에서 Google 계정으로 [Firebase Console](https://console.firebase.google.com/) 로그인
- 아래 SHA-1 두 줄 (복사해 두기)

**Debug (PC에서 `flutter run` 할 때)**

```text
DE:1B:DB:DE:38:B8:75:9A:A4:DC:0C:4F:AF:AB:4C:D2:78:22:58:6F
```

**Upload (릴리스/비공개테스트 AAB 서명)**

```text
7A:A9:64:88:F3:E5:54:1C:A0:C4:4C:E5:28:9D:7F:67:77:FA:00:65
```

> Play **앱 서명**을 쓰면 Play Console → 앱 서명에 나오는 **앱 서명 키 SHA-1**도 나중에 추가하세요.

직접 다시 뽑는 방법:

```powershell
# Debug
keytool -list -v -alias androiddebugkey `
  -keystore "$env:USERPROFILE\.android\debug.keystore" `
  -storepass android -keypass android
```

```powershell
# Upload
cd C:\Users\janghwi\StudioProjects\morpheusmath\android
# key.properties 의 storePassword / keyAlias 사용
keytool -list -v -alias upload -keystore upload-keystore.jks
```

---

## 단계 A — Firebase에 SHA-1 등록

1. 브라우저에서 https://console.firebase.google.com/ 접속  
2. 프로젝트 **`morphetrainning`** 선택  
3. 왼쪽 위 **톱니바퀴(프로젝트 설정)** 클릭  
4. **일반** 탭  
5. 아래로 스크롤 → **내 앱** → Android 앱  
   - 패키지 이름이 `com.morpheus_academy.app` 인 카드 선택  
6. **디지털 지문(SHA 인증서 지문)** 섹션  
7. **지문 추가** (또는 Add fingerprint)  
8. Debug SHA-1 붙여넣기 → 저장  
9. 다시 **지문 추가** → Upload SHA-1 붙여넣기 → 저장  

저장 후 몇 초~1분 기다립니다. (OAuth 클라이언트 생성에 시간이 조금 걸릴 수 있음)

---

## 단계 B — google-services.json 다시 받기·교체

1. 같은 Firebase Android 앱 카드에서  
   **google-services.json 다운로드**  
2. 내려받은 파일로 아래 경로를 **덮어쓰기**

```text
C:\Users\janghwi\StudioProjects\morpheusmath\android\app\google-services.json
```

⚠️ `android/` 루트가 아니라 **`android/app/`** 바로 아래여야 합니다.

3. 확인 (PowerShell):

```powershell
cd C:\Users\janghwi\StudioProjects\morpheusmath
node -e "const j=require('./android/app/google-services.json'); console.log('oauth_client.length=', j.client[0].oauth_client.length); console.log(JSON.stringify(j.client[0].oauth_client,null,2).slice(0,500));"
```

**성공 시:** `oauth_client.length` 가 **1 이상**, 안에 `client_id`, `client_type: 1`(Android) 등이 보입니다.  
**실패 시:** 여전히 `0` / `[]` → SHA 저장이 안 됐거나 다른 앱/프로젝트를 보고 있는 것. A단계부터 다시.

---

## 단계 C — (권장) OAuth 동의 화면 · 테스트 사용자

1. https://console.cloud.google.com/ → 같은 프로젝트 (`morphetrainning` / 번호 `440900790104`)  
2. **API 및 서비스 → OAuth 동의 화면**  
3. 게시 상태가 **테스트 중**이면  
   **테스트 사용자**에 **로그인에 쓸 Gmail** 추가  
4. **사용자 인증 정보**에서  
   Android용 OAuth 2.0 클라이언트 ID가 생겼는지 확인  
   - 애플리케이션 유형: Android  
   - 패키지: `com.morpheus_academy.app`

---

## 단계 D — 앱 깨끗이 다시 설치

설정이 기기에 캐시되면 예전 오류가 남을 수 있습니다.

```powershell
cd C:\Users\janghwi\StudioProjects\morpheusmath
adb uninstall com.morpheus_academy.app
flutter clean
flutter pub get
flutter run
```

그다음 앱에서 **설정/상점 → Google 로그인** 다시 시도.

---

## 성공 / 실패 판별

| 결과 | 의미 |
|------|------|
| 계정 선택 후 로그인 완료 | 성공 |
| Logcat `GoogleAuthService.signIn: google ok` | 성공 |
| 여전히 ApiException 10 | `google-services.json` 미교체, SHA 오타, 또는 Play 서명 SHA 누락 |
| ApiException 12500 등 | 동의 화면/테스트 사용자 문제일 수 있음 |

---

## 자주 하는 실수

1. SHA를 **Firebase가 아닌** 다른 Cloud 프로젝트에만 넣음  
2. `google-services.json`을 다운로드만 하고 **프로젝트에 덮어쓰지 않음**  
3. Debug로 실행하는데 Upload SHA만 등록 (또는 반대)  
4. 비공개테스트(Play 설치)인데 **Play 앱 서명 SHA**를 안 넣음  
5. 파일을 `android/google-services.json` 잘못된 경로에 둠  

---

## 다음

1. A~B 완료 후 `oauth_client.length` 결과(숫자만) 알려주시면 확인  
2. 로그인까지 되면 → AdMob은 계정 승인 후 `useTestAds = false` 로 전환

---

## 2026-08-19 적용 메모

- Downloads의 `google-services.json` → `android/app/` 반영 (당시 `oauth_client` 여전히 `[]`)
- OAuth 클라이언트 ID  
  `440900790104-pg8sfc8lorra9kn9kbpgaeqb3tuuioqb.apps.googleusercontent.com`  
  → `GoogleOAuthConfig.serverClientId` + `GoogleSignIn(serverClientId: …)` 반영
- 발급 JSON 유형이 **installed(데스크톱)** 이었음.  
  ApiException 10 해소를 위해 Cloud Console에서 **Android** 유형 클라이언트를  
  패키지 `com.morpheus_academy.app` + Debug SHA-1 으로 **추가 생성** 필요.  
  Firebase Auth idToken용으로는 **웹 애플리케이션** 클라이언트도 권장.