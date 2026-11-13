# 학습 계획 1단계 작업 기록 (2026-11-12, Asia/Seoul)

로비 화면(`MainHubScreen`)은 사용자 확인 전까지 수정하지 않았다. 적분 파일은 건드리지 않았다. 커밋·삭제·빌드는 하지 않았다.

## 진입 흐름 (정한 것)

진입은 1층 로비에서 한다. 라우트는 `/study-plan` (`AppRoutes.studyPlan`)을 만들어 두었고, 로비 버튼은 아직 달지 않았다.

상태별 흐름:
- 첫 실행·계획 없음: 로비 CTA → 설정 마법사(학년 → 범위 자동추천·추가/제거 → 진단 또는 건너뛰기 → 기간·하루 학습량·쉬는 요일) → 오늘 할 일 화면
- 계획 진행 중: 로비에서 오늘 할 일 요약 → 오늘 카드 3개(새 단원·복습·오답). 시작은 기존 `QuizScreen`, 오답은 오답 풀이 모드
- 오늘 완료: 완료 안내. 계획 다시 설정 가능
- 밀림: 밀린 학습일 수를 보여 주고, 약한 단원 문항을 조금 늘린 오늘 카드 3개
- 쉬는 날: 쉬는 날 안내 (카드 없음)

은설·흑설 말풍선은 넣지 않았고, 화면은 우주 테마(남색 그라데이션, 금색 테두리, `CosmicDialogShell`과 같은 액센트)로 맞췄다.

## 로비 배치안 (화면은 아직 안 바꿈)

1층 로비 현재 배치:
- 상단 왼쪽: 프로필 배지. 상단 가운데: 게스트/오프라인 배너
- 배경 핫스팟: 문 3개(국어·수학·영어), 성적표 액자 3개, 오른쪽 벽 소품 3개(설정·매점·메시지)
- 하단 왼쪽 칩 3개(기숙사·대결실·별관, 개발자면 +스타트 테스트). 하단 오른쪽 칩 2개(2층·3층)
- 세로로 긴 전화면에서는 복도 그림이 좌우가 잘릴 수 있어, 오른쪽 벽 소품은 진입점으로 쓰기 어렵다. 하단 왼쪽은 이미 빽빽하다.

안 A (추천): 상단 오른쪽 SafeArea에 작은 '오늘 할 일' 카드. 프로필·배너와 겹치지 않고, 코너 칩을 더 넣지 않는다. 계획 없음은 짧은 CTA, 진행 중은 오늘 요약, 밀림은 강조.
안 B: 하단 중앙 얇은 바. 왼쪽 칩(기숙사·대결·별관)과 오른쪽 칩(2층·3층) 사이 바닥 여백을 쓴다. 항상 보이지만 문·걷기 연출과 겹칠 수 있다.
안 C: 하단 오른쪽 층 이동 칩 위에 '학습 계획' 칩을 하나 더 쌓거나, 설정 시트 항목으로 합친다. 밀도 부담은 적지만 오늘 할 일 정보량이 적고 발견성도 떨어진다.

추천은 안 A. 확인되면 `main_hub_screen.dart`만 `.bak_20261112plan` 백업 후 최소 수정으로 연결하면 된다.

## 만든 것

- 공유 단원 상태(`StudyUnitStatus`, 키 `subjectId|unitId`). 진단뿐 아니라 이후 매일 결과·오답노트·모의시험 점수용 갱신 함수를 같은 모델에 두었다.
- 과목 인터페이스 `StudyPlanSubjectAdapter`. 1단계는 수학 어댑터만 (`SkillLevelDefinition`, `levelsForTabAndBand`, `implemented`, `isMathLevelUnlocked`).
- 범위 자동추천, 진단 결과→강함/보통/약함(건너뛰면 보통), 계획 분배(약한 단원 문항 더, 강한 단원 짧은 확인), 오늘 할 일 3장 선택.
- 저장: `StorageKeys.studyPlan` + `ProgressOwnership.progressKeys`.
- 화면: 마법사, 진단(생성기 + 객관식/OX/필기 패드 `AnswerInkPad`), 오늘 할 일 홈. 보상 별·보호자 보기는 하지 않았다.

## 못 만든 것 / 다음

- 로비 진입 UI (위치 확인 대기)
- 퀴즈 종료·오답노트·모의시험 점수가 단원 상태를 자동으로 고치고 계획을 재분배하는 훅 (모델만 준비)
- 진단에서 그래프·전용 입력 유형은 단순 문답이라 약할 수 있음. 전체 `QuizScreen`을 다단원 진단에 그대로 넣지는 않았다
- 다른 과목 어댑터, 위젯 테스트, 보상 별·보호자 보기

## 바뀐 파일

신규:
- `lib/features/study_plan/domain/` (models, subject, recommender, diagnostic, scheduler, today, builder)
- `lib/features/study_plan/data/math_study_plan_adapter.dart`, `study_plan_repository.dart`
- `lib/features/study_plan/presentation/` (theme, gate, wizard, home, diagnostic)
- `test/study_plan_logic_test.dart`, `test/study_plan_math_adapter_test.dart`, `test/study_plan_repository_test.dart`

수정(백업 `.bak_20261112plan`):
- `lib/core/constants/storage_keys.dart`
- `lib/features/social/data/progress_ownership.dart`
- `lib/core/router/app_router.dart` (라우트만, 로비 UI 없음)

## 테스트·분석

- `flutter test test/study_plan_logic_test.dart test/study_plan_math_adapter_test.dart test/study_plan_repository_test.dart`: 15/15 통과
- `flutter analyze` (신규·수정 dart 20개): No issues found (error 0)

## 재개 지점

1. 로비 배치안 확인(추천 안 A) 후 `main_hub_screen.dart`만 최소 연결
2. 이후 단계: 매일 퀴즈 결과·오답노트·모의시험 → `StudyUnitStatus` 갱신 후 일정 재분배
3. 진단의 특수 문항 유형 보강, 필요하면 위젯 테스트