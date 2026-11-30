# 초등 개념정리·연산 진행 메모

이 파일은 작업이 끊겨도 이어 갈 수 있게 단계마다 갱신한다. (시간은 한국 시간)

## 공통 규칙
- 백업: 학년마다 `_backup\20261124_초N\`, 문제 수 확장은 `_backup\20261124_문제수30\`.
- UTF-8(BOM 없음)으로 저장, flutter test만, commit·flutter run 금지, 기존 앱 문제 파일은 수정하지 않음.
- 고1 H-EQ-18·19 테스트는 원래 실패하던 것으로 건드리지 않음.
- 작업 원본(박스): `/workspace/elem2/out/` → zip → PC `%TEMP%\elemsync.zip` → `%TEMP%\elemsync.ps1`가 lib·test에 복사하고 초등 테스트와 analyze 실행.

## 초1 — 완료
- 11단원, `data\grade1_*.dart`, 테스트 통과, debug APK 빌드.

## 초2 — 완료 (2026-11-24 오전)
- 12단원(1학기 6 · 2학기 6, 경기 2024 순서), `data\grade2_*.dart` 5개.
- 공용 파일 수정: `elem_courses.dart`, `elem_gen_kit.dart`, `elem_figure.dart`, `elem_figure_view.dart`, `elem_practice_screen.dart`.
- 테스트: `test\elementary_grade2_course_test.dart`, `test\elementary_grade2_screens_test.dart`.
- `docs\codex\math_edit_map.md`에 초2 절 추가.

## 문제 수 10·20·30 (2026-11-24 오전 6~7시) — 완료
- 과정 화면 위쪽과 결과 화면에 [10문제][20문제][30문제] 한 줄 버튼(`ElemCountPicker`, 키 `elem-count-N`). 고른 값은 `elem_course_v1:count`에 저장.
- 통과 기준 90%: 10→9, 20→18, 30→27 (`ElemPassPolicy.needFor`). 한 단계 아래 권유는 60% 미만.
- 생성기: `ElemStage.buildSet(random, count:)`이 번호 % 10을 넘겨 10문항 안의 유형 비율을 20·30문항에서도 되풀이. 같은 문항(`ElemProblem.key` = 문제·답·보기·그림)은 넣지 않음.
- 30문항이 안 나오던 단계 44개를 숫자·장면 다양화로 넓힘(초1 30개, 초2 14개).
- 테스트: `test\elementary_question_count_test.dart` (모든 단계 10·20·30문항 중복 없음, 유형 비율, 화면 동작).
- 초등 테스트 41개 통과, 초등 폴더 analyze 이슈 0.

## 전체 flutter test (2026-11-24 오전 6시대)
- 결과 +5281 ~27 -113. 실패 113개는 초등과 무관한 51개 파일(history, high_geometry, social, korean, tools/export, entitlement 등)에서 남. 초등 코드나 연산 화면을 import하지 않아 이번 작업과 관계없는 기존 실패로 봄. H-EQ-18·19 포함, 손대지 않음.

## 초3 — 완료 (2026-11-24 오전 7시)
- 백업 `_backup\20261124_초3\` (38개 파일).
- 근거: 2025 경기도교육청 초3~4 수업·평가계획 예시(2022 개정) 성취기준-단원 연결표, 별책8 3~4학년군.
- 12단원: 1학기 덧셈과 뺄셈·평면도형·나눗셈·곱셈·길이와 시간·분수와 소수 / 2학기 곱셈·나눗셈·원·분수·들이와 무게·그림그래프. `data\grade3_term1.dart`, `data\grade3_term2.dart`.
- 공용: `data\elem_upper_kit.dart`(초3~6 공용 도우미), 새 그림 14종(`domain\elem_figure.dart`, `presentation\elem_figure_view_upper.dart`), 소수점·분수(/) 입력 키(`elem-key-dot`, `elem-key-slash`).
- 테스트: `test\elementary_upper_kit.dart`(도우미), `test\elementary_grade3_course_test.dart`, `test\elementary_grade3_screens_test.dart`. 초등 테스트 53개 통과, analyze 이슈 0.

## 초4 — 완료 (2026-11-24 오전 7시 30분쯤)
- 백업 `_backup\20261124_초4\` (46개 파일).
- `data\grade4_term1.dart`(큰 수·각도·곱셈과 나눗셈·평면도형의 이동·막대그래프·규칙과 관계), `data\grade4_term2.dart`(분수의 덧셈과 뺄셈·삼각형·소수의 덧셈과 뺄셈·사각형·꺾은선그래프·다각형), `grade4Course` 등록.
- 4-2 단원 순서: 같은 PDF 안에서 연결표(1 분수의 덧셈과 뺄셈 … 6 다각형)와 평가 계획(1 삼각형 … 6 꺾은선그래프)이 다름. 연결표 순서를 씀.
- 테스트: `test\elementary_grade4_course_test.dart`, `test\elementary_grade4_screens_test.dart`. 초등 테스트 64개 통과, analyze 이슈 0.

## 초5 — 완료 (2026-11-24 오전 8시쯤)
- 백업 `_backup\20261124_초5\` (49개 파일).
- `data\grade5_term1.dart`(자연수의 혼합 계산·약수와 배수·대응 관계·약분과 통분·분수의 덧셈과 뺄셈·다각형의 둘레와 넓이), `data\grade5_term2.dart`(수의 범위와 어림하기·분수의 곱셈·합동과 대칭·소수의 곱셈·직육면체와 정육면체·평균과 가능성), `grade5Course` 등록.
- 근거: 2026 경기도교육청 초5~6 수업·평가계획 예시 연결표. 5-2 5단원 이름은 연결표에 「5. 직육면체와」까지만 보여 성취기준으로 「직육면체와 정육면체」로 둠.
- 테스트: `test\elementary_grade5_course_test.dart`, `test\elementary_grade5_screens_test.dart`. 초등 테스트 75개 통과, analyze 이슈 0.

## 초6 — 완료 (2026-11-24)
- 백업 `_backup\20261124_초6\` (53개 파일, 초6 작업 전 상태).
- `data\grade6_term1.dart`(분수의 나눗셈·각기둥과 각뿔·소수의 나눗셈·비와 비율·여러 가지 그래프·직육면체의 부피와 겉넓이), `data\grade6_term2.dart`(분수의 나눗셈·공간과 입체·소수의 나눗셈·비례식과 비례배분·원의 둘레와 넓이·원기둥, 원뿔, 구), `grade6Course` 12단원 등록.
- 분수의 나눗셈·소수의 나눗셈은 6-1, 6-2에 모두 나와 단원 id를 g6-fracdiv1/2, g6-decdiv1/2로 나누고 응용 트리 제목에 (1학기)/(2학기)를 붙임(근거 자료에 없는 앱 설계).
- 「여러 가지 그래프」는 맞는 기존 레벨이 없어 기존 연산 칸 연결 없음.
- 원주율은 교과서대로 3.14. 분수 문제의 피연산자는 기약분수만 나오게 함.
- 과정 화면에서 긴 트리 제목이 4.4px 넘쳐 제목을 줄임(나눗셈의 몫을 분수로/소수로, 분모가 같은 분수의 나눗셈, 몫의 반올림과 나머지).
- 테스트: `test\elementary_grade6_course_test.dart`, `test\elementary_grade6_screens_test.dart`. 초등 테스트 86개 통과, analyze 이슈 0.

## 기존 연산학습소 레벨과 비교·보강 — 완료 (2026-11-24)
- 기존 파일은 읽기만 했다(`lib\features\math_training\data\elementary_foundation_levels.dart`, `elementary_curriculum_gap_levels.dart`, `elementary_geometry_measure_levels.dart`, `elementary_geometry_concept_levels.dart` 등). 기존 레벨·생성기 파일 수정 없음.
- 초등 레벨 E-* 와 초1~6 트리의 `legacyLevelIds`를 맞대어 본 결과, 연결되지 않은 레벨은 20개였다.
- 보강(새 초등 파일만 고침):
  - E-PCT-04(농도) → `초6-비율-02`에 연결(소금물 비율 문장제가 이미 있음).
  - E-PCT-09(할인율과 정가 역산) → `초6-비율-응용` 「기준량·정가 구하기」 단계에 정가 역산 문제를 새로 넣고 연결.
  - E-PCT-10(인상 후 할인) → `초6-비율-응용` 두 단계 문제(이익을 붙인 뒤 할인)에 연결.
  - `초6-원기둥-응용` 4단계를 원기둥 겉넓이(중학교 내용)에서 「전개도 옆면의 둘레」로 바꿈.
- 넣지 않은 것(2022 개정 초등 범위 밖, 중학교 준비 레벨): E-NUM-04 음수, E-NUM-05 절댓값, E-EQ-07~09 문자식, E-EX-08·10·11·13·15·18·19 문자식, E-PCT-07·08·12 퍼센트 오차·연속 변화, E-SOL-04 원기둥 부피, E-SOL-08 원기둥 겉넓이.
- 나머지 초등 레벨은 모두 하나 이상의 트리에서 「기존 연산 칸」 버튼으로 이어진다.


## 마무리 (2026-11-24 오전 8시 10분~8시 33분, 한국 시간)
- `flutter analyze`: error 0, warning 0, info 1004 (294.7초). `lib\features\math_training\elementary\` 이슈 0. 로그 `_logs\flutter_analyze_20261124.txt`.
- 전체 `flutter test --reporter expanded` (07:57 시작, 08:23 종료): +5328 ~27 -111 (Some tests failed). 로그 `_logs\flutter_test_20261124.txt` (원본 `%TEMP%\fulltest.txt`), 분류 `_logs\flutter_test_20261124_classify.txt`.
- 실패 111개 분류:
  - 초등 모듈(`test\elementary_*.dart` 또는 `lib\features\math_training\elementary\`)로 인한 실패: 0. 기존 파일·H-EQ 테스트는 건드리지 않음. 코드 수정·백업 없음.
  - 오전 7시 전체 테스트(+5281 ~27 -113)와 파일이 겹치는 기존 실패: 38개 파일. 포함 `high1_uniqueness_audit_test.dart` (H-EQ-18 unique=14/24, H-EQ-19 unique=12/24).
  - 이번 실행에만 보인 파일 10개(`advanced_function_diversity_test.dart`, `composite_function_diversity_test.dart`, `high_coordinate_division_test.dart`, `history_world_classroom_test.dart`, `integral_p2_port_test.dart`, `korean_dictation_layout_test.dart`, `korean_dictation_start_test.dart`, `korean_vocabulary_unlock_test.dart`, `physics_ey_screen_test.dart`, `review_function_diversity_test.dart`). 초등 모듈 import 없음. 오전에 실패했다가 이번엔 통과한 파일 13개와 맞바꿔 보는 기존 불안정 실패로 보고 손대지 않음.
- 전체 로그에 이름이 없던 초등 테스트 파일이 있어 `test\elementary_*_test.dart` 27개를 따로 실행: +145 All tests passed (2분 3초). 로그 `_logs\flutter_test_elementary_20261124.txt`.
- debug APK: `C:\Users\janghwi\StudioProjects\morpheusmath\build\app\outputs\flutter-apk\app-debug.apk` (같은 파일 `build\app\outputs\apk\debug\app-debug.apk`), 501,570,189바이트(478.3 MiB), 2026-11-24 오전 8:32:32(한국 시간). 로그 `_logs\flutter_build_apk_debug_20261124.txt`.
- `adb devices`: 연결된 기기 없음(`flutter devices`도 Windows·Chrome·Edge만). `adb install -r` 생략. commit 안 함.

## 다음
- [x] 전체 flutter test 결과 정리(기존 실패와 구분)
- [x] 초3
- [x] 초4
- [x] 초5
- [x] 초6
- [x] 기존 연산학습소 레벨과 비교·보강(기존 파일 수정 없음), 결과를 이 파일에 기록
- [x] math_edit_map.md 초3~6 절 추가
- [x] 전체 flutter test 다시 정리
- [x] 6학년까지 끝나면 debug APK 빌드(폰 연결 시 adb install -r)
