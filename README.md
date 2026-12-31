# 모페스쿨 (Morpheschool)

Flutter 학습 앱. 패키지 `com.morpheus_academy.app`.  
스토어 표기명 **모페스쿨 / Morpheschool**. 경로 `C:\Users\janghwi\StudioProjects\morpheusmath`.

루트는 Flutter 프로젝트다. Android Studio가 루트를 네이티브 Gradle 앱으로 열면 USB 연결과 스토어 AAB가 서로 다른 파일을 건드린다. Gradle 모듈은 `android/` 만 쓴다.

## 살아 있는 코드

| 위치 | 역할 |
|------|------|
| `lib/` | 앱 Dart. 진입 `lib/main.dart` |
| `test/` | `flutter test` 전용 |
| `android/` | 유일한 Android 모듈. applicationId `com.morpheus_academy.app` |
| `ios/` | iOS 러너 |
| `assets/` | 앱에 실리는 그림·단어 JSON·사운드 |
| `pubspec.yaml` | 버전·의존성·번들 에셋. 현재 `1.2.0+45` (버전 정본) |
| `lib/core/constants/app_launch_config.dart` | 패키지 ID·스토어명·빌드번호 동기화 |

교실 허브는 `lib/features/main/presentation/classroom_hub_screen.dart`.  
대결 과목은 `lib/features/duel/data/duel_stage_trees.dart` (`math`, `korean`, `grammar`, `science`, `history`).

## 작성용 (앱 번들에 안 실림)

| 위치 | 역할 |
|------|------|
| `docs/history/levels/` | 역사 Word. 정본은 `lib/features/history/data/` Dart |
| `docs/math_operations/levels/` | 초등 연산 Word |
| `docs/science/levels/` | 과학 Word |
| `docs/korean_grammar/` | 국어 문법 원고 |
| `docs/english_grammar/` | 영어 문법. `applied_manuscripts/` 만 pubspec에 실림 |
| `docs/store/` | Play 등록·개인정보·약관 |
| `tool/` | 일회 생성·감사 스크립트. 출시 재포장은 `tool/repack_aab_native.js` |
| `functions/` | Cloud Functions |

배치 상세: [docs/dev/코드_배치.md](docs/dev/코드_배치.md)  
USB 디버그와 스토어 AAB: [docs/dev/USB와_스토어_AAB.md](docs/dev/USB와_스토어_AAB.md)

## 검사

```powershell
Set-Location C:\Users\janghwi\StudioProjects\morpheusmath
flutter analyze lib test
flutter test
```

루트에서 `flutter analyze` 만 돌리면 `docs/`·`tool/`·bak 가 섞인다. `analysis_options.yaml` 이 그 경로를 제외한다.

## USB 실행

1. 이 폴더를 **Flutter 프로젝트**로 연다. Gradle 링크는 `android/` 이다.
2. Run configuration 은 `main.dart` 또는 `morpheusmath_android`.
3. `flutter run` 이 `android/local.properties` 에 debug 모드를 쓴다. 이 파일은 gitignore 다.

## 스토어 AAB

사용자 요청이 있을 때만 버전을 올리고 빌드한다.

```powershell
flutter build appbundle --release
node tool/repack_aab_native.js build\app\outputs\bundle\release\app-release.aab 모페스쿨_1.2.0+45.aab
```

업로드 파일은 재포장본이다. Gradle `app-release.aab` 를 그대로 올리지 않는다.
