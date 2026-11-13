# 자동학습추천 작업 기록 (2026-11-13)

## 시각 테마 (사용자 정정)

- 우주 테마(`StudyPlanTheme`, `showCosmicDialog` / `CosmicDialogShell`, `StarryBackground`)는 **이 기능의 새 화면에는 쓰지 않는다**.
- 국어학습실 학습지 톤: `KoreanVocabularyPaper`, `SocialStudyChrome`, `elementaryLightStudyTheme()`, `KoreanChildDialog`.
- 한국사 기존 모의시험 화면(`CurriculumExamTheme.ink`)은 그대로 두고, 새로 만든 코스 선택·로비 카드만 학습지 톤이다.

## 완료한 것

- 설계 백업: `docs/codex/math_diagnostic_design_20261113.md.bak_20261113c`.
- 설계 16장 + **16.8 역사·통합사회 일정 진도 계획**.
- 수학 (a)–(e), 이어서 역사·통합사회 일정 진도 계획 (f)–(h).

### 수학

- 진단 엔진·저장(`math_diagnostic_v1`)·자동 계획·문항 생성.
- QuizScreen 진단 모드(별·해금·XP 끔, 시도 목록 pop). 수정 전 `.bak_20261113auto`.
- 학습지 결과(레이더+막대), 마법사 사전채움(D9: 약한 단원은 기존 `selectedUnitIds`, 스키마 추가 없음).
- 수학교실 통합 카드(학습 계획 + 자동학습추천), 첫 실행 학년 안내, 「학년 없음」은 진단 생략. 프로필(학습 기록) 학년 아이콘.

### 역사·통합사회

- 과목 공용 `composeSteadyProgressionPlan`: 맵 순서, 하루 2~3단원, 5단원마다 `review:` 복습 과제. 복습이 열린 날에는 다음 묶음을 시작하지 않는다.
- 코스: 중등 세계사(`history.world` / HST3), 중등한국사(`history.foundation` / HST2), 고등한국사(`history.standard` / HST1), 통합사회1·2. 사회는 통합사회만.
- 세계사·통합사회 문항은 `SocialQuestion` → `SciencePredictItem`(`SocialIntegratedExam`). 한국사는 기존 `HistoryExam`.
- 저장소: `StorageKeys.studyPlansBySubject`. 역사·사회 계획이 수학 `study_plan_v1`을 덮어쓰지 않는다.
- 역사·사회 교실 로비 카드, 코스 선택 화면, 학습 계획 홈에서 단원/모의시험 열기.

### 수정 파일 백업 (이미 있는 `.bak_20261113auto`는 덮어쓰지 않음)

- 신규 백업: `app_router`, `classroom_hub_screen`, `player_info_panel`, `study_plan_gate/home/wizard`, `study_plan_repository`.
- 기존 백업 유지: `quiz_screen`, `storage_keys`, `progress_ownership`.

## 테스트·분석

- `flutter test` 진단 6파일 + 일정 진도 + 과목별 저장소: **32 passed**.
- `flutter analyze` 이번 변경 파일: **error 0, warning 0**. `classroom_hub_screen`의 기존 info 2건(child 순서, 이전부터 있던 `context.go` 비동기)은 손대지 않았다. QuizScreen 기존 info도 그대로.
- H-DER 테스트는 실행하지 않았다. 커밋하지 않았다.

## 재개 지점

수학 (b)–(e)와 역사·통합사회 일정 진도 계획의 기본 구현은 들어갔다. 이어서 손볼 것이 있으면:

- 실제 기기에서 로비 카드·학년 팝업·모의시험 범위 스코프를 한 번 눌러 보기.
- 학습 계획 홈은 아직 기존 수학 테마 화면이다. 역사·사회 홈만 학습지 톤으로 바꿀지는 다음 확인.
- 계정 역할 필드가 생기면 `shouldSkipDiagnosticOffer` 훅에 연결.

## 구현 때 확인한 일

- D9: `kUseSelectedUnitIdsForDiagnosticRemedial = true`.
- 역할 enum은 만들지 않았다. `LearnerGradeChoice.none`만 둔다.
