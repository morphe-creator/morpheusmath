# Firebase 연동 상세 절차 (모페 학습훈련소)

앱 코드(친구·진도·별 동기화)는 이미 들어 있습니다.  
**예전에 만든 Firebase/Firestore 프로젝트에 이 앱을 연결**하면 됩니다.

- 패키지명: `com.morpheus_academy.app`
- 현재 상태: `google-services.json` 없음 · `firebase_options.dart` 는 플레이스홀더

---

## 바로가기 링크

| 용도 | URL |
|------|-----|
| **Firebase 콘솔 (메인)** | https://console.firebase.google.com/ |
| 프로젝트 선택 후 개요 | https://console.firebase.google.com/project/_/overview |
| Authentication | https://console.firebase.google.com/project/_/authentication |
| Firestore | https://console.firebase.google.com/project/_/firestore |
| 프로젝트 설정 (일반) | 콘솔 왼쪽 톱니바퀴 → **프로젝트 설정** |
| Google Cloud 콘솔 | https://console.cloud.google.com/ |
| FlutterFire 문서 | https://firebase.google.com/docs/flutter/setup |
| SHA 지문 안내 | https://developers.google.com/android/guides/client-auth |

`_` 부분은 프로젝트를 고르면 실제 프로젝트 ID로 바뀝니다.

---

## 0단계 — 예전에 만든 프로젝트 찾기

1. https://console.firebase.google.com/ 접속  
2. **예전에 쓰던 Google 계정**으로 로그인 (다른 계정이면 프로젝트가 안 보임)  
3. 프로젝트 카드 목록에서 기억나는 이름 선택  
4. 없다면 **프로젝트 추가** 로 새로 만들어도 됨 (무료 Spark 플랜으로 시작 가능)

프로젝트 ID 확인: 왼쪽 위 톱니바퀴 → **프로젝트 설정** → **일반** 탭 → **프로젝트 ID**

---

## 1단계 — Firestore 확인/생성

1. 왼쪽 메뉴 **Build** → **Firestore Database**  
   또는 https://console.firebase.google.com/project/_/firestore  
2. 이미 만들어 둔 적이 있으면 데이터/규칙 화면이 바로 열림 → **2단계로**  
3. 없으면 **데이터베이스 만들기**  
   - 위치: 가까운 리전 (예: `asia-northeast3` 서울 등, 한번 정하면 변경 어려움)  
   - 모드: 일단 **프로덕션 모드** 권장  
4. 상단 **규칙** 탭 → 저장소의 `firestore.rules` 내용을 붙여 넣고 **게시**

로컬 규칙 파일 경로:

`C:\Users\janghwi\StudioProjects\morpheusmath\firestore.rules`

만능 별 선물은 `morpheschool@gmail.com` 으로 로그인한 관리자 창에서만 보낼 수 있습니다. 규칙은 `request.auth.token.email` 을 검사하므로, 콘솔에 `admins` 문서를 따로 만들 필요는 없습니다.

---

## 2단계 — Google 로그인 켜기 (Authentication)

1. 왼쪽 **Build** → **Authentication**  
   또는 https://console.firebase.google.com/project/_/authentication  
2. **시작하기** (처음인 경우)  
3. **Sign-in method** 탭  
4. **Google** → **사용 설정** → 지원 이메일 선택 → 저장  

---

## 3단계 — Android 앱 등록 + google-services.json

1. 프로젝트 개요 왼쪽 위 **프로젝트 설정**(톱니) → **일반**  
2. **내 앱** 에서 Android 아이콘 선택 (이미 있으면 해당 앱 클릭)  
3. 새로 등록 시 입력:
   - **Android 패키지 이름** (정확히):  
     `com.morpheus_academy.app`  
   - 앱 닉네임: `모페 학습훈련소` (아무 이름 가능)  
   - **디버그 서명 인증서 SHA-1** (Google 로그인에 필요, 아래 4단계)  
4. **google-services.json 다운로드**  
5. 파일을 여기로 복사:

```
C:\Users\janghwi\StudioProjects\morpheusmath\android\app\google-services.json
```

⚠️ `android/app/` 바로 아래여야 합니다. (`src` 안이 아님)

---

## 4단계 — SHA-1 등록 (Google 로그인 오류 방지)

PowerShell:

```powershell
keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

출력에서 **SHA1:** 한 줄을 복사.

1. Firebase → 프로젝트 설정 → 일반 → Android 앱  
2. **디지털 지문 추가** → SHA-1 붙여넣기 → 저장  
3. (선택) 다시 **google-services.json** 다운로드해 덮어쓰기  

Play 스토어 업로드용은 나중에 업로드 키스토어 SHA-1도 추가:

```powershell
cd C:\Users\janghwi\StudioProjects\morpheusmath\android
keytool -list -v -keystore upload-keystore.jks -alias upload
```

(`key.properties` 의 alias와 맞는지 확인)

---

## 5단계 — Flutter 옵션 파일 생성 (권장)

프로젝트 폴더에서:

```powershell
cd C:\Users\janghwi\StudioProjects\morpheusmath

# 한 번만
dart pub global activate flutterfire_cli

# PATH에 pub cache bin 이 있어야 함. 안 되면:
# $env:Path += ";$env:LOCALAPPDATA\Pub\Cache\bin"

flutterfire configure --project=여기에_프로젝트_ID
```

- 플랫폼: 최소한 **android** 선택  
- 완료되면 `lib/firebase_options.dart` 가 실제 키로 바뀜  
- `REPLACE_ME` / `YOUR_PROJECT_ID` 가 없어야 앱이 클라우드를 켭니다  

수동 방법: Firebase 콘솔 웹 앱 설정의 config 값을 `firebase_options.dart` 에 넣어도 되지만, CLI가 안전합니다.

---

## 6단계 — 앱 실행 확인

```powershell
cd C:\Users\janghwi\StudioProjects\morpheusmath
flutter pub get
flutter run
```

1. 메인 허브 → **친구 · 진도**  
2. **Google 로그인**  
3. **내 초대 코드** 가 보이면 연동 성공  
4. Firestore 콘솔 → `users` 컬렉션에 문서가 생기면 성공  

---

## 문제 해결

| 증상 | 확인 |
|------|------|
| 「Firebase가 아직 연결되지 않았습니다」 | `firebase_options.dart` 에 아직 REPLACE_ME / google-services.json 없음 |
| Google 로그인 취소/실패 | SHA-1 미등록, 패키지명 오타, Authentication Google 미활성 |
| permission-denied | Firestore 규칙 미게시 또는 rules 오류 |
| 프로젝트가 목록에 없음 | 다른 Google 계정으로 콘솔 접속 중 |

---

## 체크리스트

- [ ] Firebase 콘솔에서 예전/새 프로젝트 열기  
- [ ] Firestore 생성·규칙 게시  
- [ ] Authentication → Google 사용  
- [ ] Android 앱 `com.morpheus_academy.app` + SHA-1  
- [ ] `android/app/google-services.json` 배치  
- [ ] `flutterfire configure` → `firebase_options.dart` 갱신  
- [ ] 앱에서 Google 로그인 → 초대 코드 확인  

파일 두 개(`google-services.json`, 갱신된 `firebase_options.dart`)만 준비되면 코드 쪽은 추가 구현 없이 연동이 됩니다.
