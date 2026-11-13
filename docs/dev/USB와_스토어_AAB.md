# USB 디버그와 스토어 AAB

케이블로 기기를 붙이는 경로와 Play 에 올리는 경로는 파일이 다르다. 루트를 네이티브 Android 앱으로 열면 두 경로가 같은 작업 트리를 고친다.

## 두 경로

| | USB (`flutter run`) | 스토어 AAB |
|--|---------------------|------------|
| 여는 프로젝트 | Flutter, Run = `main.dart` / `morpheusmath_android` | 동일 저장소 |
| Gradle 루트 | `android/` | `android/` |
| 패키지 | `com.morpheus_academy.app` | 동일 |
| 서명 | debug 키스토어 | `android/key.properties` + `upload-keystore.jks` |
| SHA-1 | USB debug `DE:1B:DB:DE:38:B8:75:9A:A4:DC:0C:4F:AF:AB:4C:D2:78:22:58:6F` | 업로드 `7A:A9:64:88:F3:E5:54:1C:A0:C4:4C:E5:28:9D:7F:67:77:FA:00:65` · Play 앱서명 `84:50:98:9D:AB:9F:77:68:9D:B8:C6:65:98:D1:45:5E:4F:50:55:C9` |
| native `.so` | 기기에 풀어서 실행 | Play 는 mmap. `extractNativeLibs=false`, STORE+16KB |
| 산출 | 설치 APK | `flutter build appbundle --release` 뒤 `node tool/repack_aab_native.js` |
| git | `android/local.properties` 만 바뀐다 (무시) | 버전을 올렸을 때만 `pubspec.yaml` · `AppLaunchConfig` |

## USB 가 건드리던 것 (정리 후 무시)

Android Studio 가 저장소 루트를 Gradle 앱으로 링크하면 아래가 생긴다.

- 루트 `settings.gradle.kts` · `build.gradle.kts` · `gradle/` · `app/`  
  패키지 껍데기 `com.example.morpheusmath`. Flutter SDK 없음. **삭제 대상.**
- `.idea/gradle.xml` 이 `$PROJECT_DIR$` 와 `$PROJECT_DIR$/app` 을 모듈로 잡음.  
  올바른 값: `externalProjectPath` = `$PROJECT_DIR$/android`.
- `.idea/deploymentTargetSelector.xml` 에 Run config `app` (더미) 와 `morpheusmath_android` 가 같이 남음.  
  USB 플러그만으로 이 파일이 바뀐다.
- `.idea/misc.xml` `ProjectType` = `Android` 이면 루트를 네이티브로 다시 연다.  
  Flutter 프로젝트 타입은 `io.flutter`.
- `android/local.properties` 에 `flutter.buildMode=debug`, 현재 `versionCode` 기록.

이 파일들은 `.gitignore` 에 있다. USB 를 꽂아도 `git status` 에 더미 Gradle 이 올라오지 않아야 한다.

## Studio 에서 여는 방법

1. `C:\Users\janghwi\StudioProjects\morpheusmath` 를 Flutter 프로젝트로 연다.
2. Gradle 연결은 `android/` 한 곳.
3. Run 은 `main.dart` 또는 `morpheusmath_android`. 루트 모듈 이름 `app` 은 쓰지 않는다.
4. 루트에 `settings.gradle.kts` 나 `app/` 이 다시 생기면 지운다. gitignore 가 재추가를 막는다.

## 스토어 AAB 순서

사용자 요청이 있을 때만 버전을 올린다. `pubspec.yaml` 과 `lib/core/constants/app_launch_config.dart` 의 `buildNumber` 를 맞춘다.

```powershell
Set-Location C:\Users\janghwi\StudioProjects\morpheusmath
C:\flutter\bin\flutter.bat build appbundle --release
node tool/repack_aab_native.js `
  build\app\outputs\bundle\release\app-release.aab `
  "C:\Users\janghwi\OneDrive\바탕 화면\모페스쿨_0.1.4+N.aab"
```

Play 에는 재포장본만 올린다. Gradle `app-release.aab` 는 `.so` 가 DEFLATE 일 수 있어 설치 즉시 종료가 난다. USB 디버그는 라이브러리를 풀기 때문에 같은 원본이 기기에서는 살아 보일 수 있다.

서명 절차는 `android/RELEASE_SIGNING.md`. 스토어 문구는 `docs/store/`.
