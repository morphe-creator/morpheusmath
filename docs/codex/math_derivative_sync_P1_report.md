# 미분 단원 개정 동기화 작업 보고서

## 번호 대응 메모 (2026-11-12, Asia/Seoul)

Word 진도에 삼차·사차(12·13)를 넣으면서, **옛 신판 12~21이 14~23으로 두 칸 밀렸다.** 이 보고서에 이미 적힌 **이식 완료 단원 번호 1~7은 그대로**다(밀리지 않음). 이후 단계에서 옛 신판 12 이후를 말할 때는 아래를 따른다. 앱 코드는 이 메모에서 바꾸지 않았다.

| 옛 신판(21단원, 메타 unitNN) | 지금 Word(23단원) | 레벨 ID |
|---:|---:|---|
| 12 그래프와 실근의 개수 | 14 | H-DER-16 |
| 13 최대·최소와 방정식·부등식 활용 | 15 | H-DER-11 |
| 14 속도·가속도와 미분 종합 | 16 | H-DER-12 |
| 15 곡선 밖 점에서의 접선 [심화] | 17 | H-DER-13 |
| 16 접선의 개수와 기울기 조건 [심화] | 18 | H-DER-14 |
| 17 삼차함수 조건과 그래프 종합 [심화] | 19 | H-DER-15 |
| 18 변화율 비교 종합 [심화] | 20 | H-DER-19 |
| 19 몫의 미분법 [심화·미적분Ⅰ 선행] | 21 | H-DER-06 |
| 20 미분 기본 통합 모의 | 22 | H-DER-20 (유지) |
| 21 미분 심화 통합 모의 | 23 | H-DER-21 (유지) |
| (없음) | 12 삼차함수의 그래프와 계수 | H-DER-22 (확정·이식 완료) |
| (없음) | 13 사차함수의 그래프와 계수 | H-DER-23 (확정·이식 완료) |

기준 Word 경로: `C:\Users\janghwi\OneDrive\바탕 화면\모페스쿨\Word_20261110\미분_23단원`. 보조 복사본은 `docs\math_operations\levels\고등\미분\`(기존 21단원 파일은 `docs\math_operations\levels\창고\20261112_미분_21단원_보조복사본\`). 상세는 `math_derivative_sync_P1.md` §1-2·§1-6, `derivative_word_meta\구판_신판_대응표.md`.

## P0 2026-11-10 (Asia/Seoul)

### 수정 파일·새 파일·백업

- 수정: `lib/features/math_training/domain/function_definition_practice.dart`
  - 백업: `function_definition_practice.dart.bak_20261110g`
- 수정: `lib/features/math_training/data/high_calculus_levels.dart`
  - 백업: `high_calculus_levels.dart.bak_20261110a`
- 수정: `lib/features/math_training/data/math_problem_generator.dart`
  - 백업: `math_problem_generator.dart.bak_20261110u`
- 수정: `lib/features/math_training/presentation/quiz/quiz_screen.dart`
  - 백업: `quiz_screen.dart.bak_20261110u`
- 수정: `test/high_calculus_continuity_test.dart`
  - 백업: `high_calculus_continuity_test.dart.bak_20261110a`
- 새 파일: `lib/features/math_training/domain/practice_unlock_policy.dart`
- 새 파일: `lib/features/math_training/domain/derivative_practice.dart`
- 새 파일: `lib/features/math_training/domain/derivative_math.dart`
- 새 파일: `lib/features/math_training/data/derivative_bank.dart`
- 새 파일: `test/derivative_map_order_test.dart`
- 새 파일: `test/derivative_unlock_test.dart`

### 반영 내용

- 미분 지도 순서를 신판 1~21 순서로 재배열하고, 고3 확장 두 칸을 뒤에 유지했다.
- `H-DER-13`, `14`, `15`, `19`, `06`, `21`에 지침의 심화 부모를 지정했다.
- 번호를 다시 매기는 과정에서 `isAdvanced`, `advancedOf`, `kind`가 사라지지 않도록 보존했다.
- `H-DER-20`, `H-DER-21`을 각각 기본·심화 모의 칸으로 추가하되 P5 전까지 `implemented: false`로 두었다.
- 함수 23의 해금 판단을 공용 `PracticeUnlockPolicy`에 위임했다. 공개 서명과 기존 동작은 유지했다.
- 신판 미분용 `DerivativePractice`, `DerivativeBank`, `Rational`, `Poly` 골격과 화면·생성기 연결 지점을 추가했다.
- P0에서는 `DerivativePractice.handles`를 비워 두어 기존 미분 문제·개념 생성 흐름을 그대로 사용한다.

### 테스트·분석

- `flutter test test/derivative_map_order_test.dart` — 4개 통과
- `flutter test test/derivative_unlock_test.dart` — 4개 통과
- `flutter test test/function_definition_unlock_test.dart` — 4개 통과
- `flutter test test/high_function_advanced_unlock_test.dart` — 4개 통과
- `flutter test test/high_calculus_continuity_test.dart` — 13개 통과
- `flutter test test/high_calculus_derivative_test.dart` — 17개 통과
- 수정 파일 대상 `flutter analyze` — 오류 0, 경고 0. 기존 정보 안내 149건이 표시됐으며 이번 변경 위치에서 새 오류·경고는 없었다.
- 프로젝트 전체 `flutter analyze` — 오류 0, 경고 0, 기존 정보 안내 1,014건. 정보 안내 때문에 종료 코드는 1이지만 이번 변경으로 추가된 오류·경고는 없다.

### Word 대조 메모

- 전제 확인: 신판 Word 1~21이 `docs/math_operations/levels/고등/미분/`에 모두 있다.
- 전제 확인: `unit01_items.json`~`unit21_items.json`과 `unit_manifest_20261110.json`이 `docs/codex/derivative_word_meta/`에 모두 있다.
- P0는 콘텐츠 이식 단계가 아니므로 Word 쪽 수·섹션 수·개념문제 수·고정 문항 수 대조는 P1부터 기록한다.
- Word와 메타 파일은 수정하지 않았다.

### 지도 재배열 영향 점검(보고만)

| 점검 위치 | 확인 결과 | 코드 수정 |
|---|---|---|
| 대결 범위 | 기본 대결은 `!isAdvanced`, 심화 대결은 `isAdvanced`를 사용한다. 새 심화 칸은 기본 대결에서 빠진다. | 없음 |
| 숙제 선택기 | `allSkillLevels` 중 `implemented`인 레벨을 사용한다. 신 20·21은 P5 전까지 숙제에 나오지 않고, 기존 칸은 새 순서·속성으로 나타난다. | 없음 |
| 미적분 탭 패널 | `calculusOperationCategories`를 그대로 사용한다. 재배열된 미분 목록이 같은 미적분 탭에 표시된다. | 없음 |
| 과목별 진도 | `highCourseScope`로 고2·고3을 나눈다. P0에서는 범위 값을 바꾸지 않았다. | 없음 |
| 교육과정 배치 | 현재 `H-DER-19`, `H-DER-06-H3`, `H-DER-07-H3`을 고3 확장으로 분류한다. 열린 문제 4 결정 전까지 유지했다. | 없음 |

### 구판 기록 영향

- 기존 기본 칸을 순서대로 진행한 사용자는 새 기본 순서에서도 새로 잠기는 칸이 없음을 진행 규칙과 테스트로 확인했다.
- `H-DER-15`는 이제 심화 칸이며 부모가 `H-DER-16`이다. 예전에 `H-DER-10`까지만 클리어하고 `H-DER-15`에 진입했던 사용자는 새 기준에서는 `H-DER-16`을 먼저 클리어해야 한다. 이는 지침의 확정 부모 규칙에 따른 변화다.
- `H-DER-14`는 `H-DER-13`이 아니라 `H-DER-08`만 클리어해도 열리므로 기존보다 조건이 완화된다.
- `H-DER-20`·`21`은 아직 미구현이라 기존 진도 해금에 영향을 주지 않는다.

### 수동 확인

- 자동 확인: 기존 `H-DER-01`~`19`와 고3 확장 은행이 계속 문제를 생성하고 해설을 제공함을 테스트로 확인했다.
- 못 한 것: 실제 기기에서 지도 배치, 유형 시트, 문제 진입을 눈으로 확인하지 않았다. P0에서는 이식 레벨이 없어 미분 유형 시트가 사용자에게 열리지 않는 것이 정상이다.

### 제거한 구판 코드

- 없음. P0는 연결 골격만 추가하며 구판 미분 생성기·개념·은행을 그대로 유지하는 단계다.

### 열린 문제·보류

- 고3 확장 `H-DER-06-H3`, `H-DER-07-H3`의 최종 위치·속성은 지침 §10-2의 제안대로 신 21 뒤 기본 칸으로 유지했다.
- 교육과정 범위 표시는 §10-4 결정 전이라 기존 값을 유지했다.
- Word 그림 처리, 말투, S등급 시간, 대결·숙제의 세부 정책은 각 이식 단계에서 다시 보고한다.
- P1의 유형별 실측 표는 콘텐츠·생성기가 이식된 뒤 작성한다. P0에는 측정할 미분 신판 유형이 없다.

## P1 진행 기록 2026-11-11 (1~2단원 완료)

### 완료 범위

- `H-DER-01` 미분계수: 5개 유형, Word 고정 문항 18개, 개념 대화 3개, 개념이해 8개를 이식했다.
- `H-DER-02` 도함수: 4개 유형, Word 고정 문항 10개, 개념 대화 3개, 개념이해 8개, 참고 그림 4개를 이식했다.
- 두 단원 모두 전체 선택과 개별 유형 선택에서 10·20·40문항 회차를 중복 없이 구성한다.
- 각 생성 유형은 서로 다른 문제 지문 30개 이상과 묻는 방식 3개 이상을 만든다.
- 2단원의 도함수 그래프 유형에는 화면이 실제 그래프를 그릴 수 있는 `FunctionProblemExtras`를 연결했다.
- 문항·보기·해설에 남아 있던 `x^2`, `x^3`, `h^2` 등의 표기를 `x²`, `x³`, `h²`로 바꿨다. 내부 정규식의 시작 기호 `^`만 남아 있다.
- Word 원고와 `docs/codex/derivative_word_meta`의 단원 메타는 읽기 전용으로 대조했으며 수정하지 않았다.

### 수정·추가 파일

- `lib/features/math_training/domain/derivative_practice.dart`
- `lib/features/math_training/data/derivative_bank.dart`
- `lib/features/math_training/data/derivative_generators_p1.dart`
- `lib/features/math_training/data/derivative_fixed_p1.dart`
- `lib/features/math_training/data/derivative_theory_p1.dart`
- `test/derivative_diversity_p1_test.dart`
- `test/derivative_unlock_test.dart`
- `test/high_calculus_derivative_test.dart`
- `test/high_calculus_derivative_examples_test.dart`
- `test/high_calculus_theory_dual_test.dart`

### 백업

- 1단원 시작 전: `derivative_practice.dart.bak_20261110a`, `derivative_bank.dart.bak_20261110a`, `high_calculus_derivative_theory_pages.dart.bak_20261110a`
- 2단원 시작 전: `derivative_practice.dart.bak_20261111a`, `derivative_generators_p1.dart.bak_20261111a`, `derivative_fixed_p1.dart.bak_20261111a`, `derivative_theory_p1.dart.bak_20261111a`, `derivative_diversity_p1_test.dart.bak_20261111a`
- 회귀 테스트 수정 전: `derivative_unlock_test.dart.bak_20261111b`, `high_calculus_derivative_test.dart.bak_20261111b`, `high_calculus_derivative_examples_test.dart.bak_20261111b`, `high_calculus_theory_dual_test.dart.bak_20261111b`
- 이 보고서 수정 전: `math_derivative_sync_P1_report.md.bak_20261111a`

### 검증 결과

- `flutter test test/derivative_diversity_p1_test.dart` — 26개 통과
- `flutter test test/derivative_unlock_test.dart` — 통과
- `flutter test test/high_calculus_derivative_test.dart` — 통과
- `flutter test test/high_calculus_derivative_examples_test.dart` — 통과
- `flutter test test/high_calculus_theory_dual_test.dart` — 통과
- `flutter test test/high_calculus_notation_regression_test.dart` — 통과
- `flutter test test/math_caret_superscript_test.dart` — 3개 통과
- 관련 코드·테스트 11개 대상 `flutter analyze` — 오류·경고 0건

### 아직 남은 작업

- P1의 3~6단원은 아직 이식하지 않았다.
- 1단원의 그래프 해석 유형은 현재 문장 중심이라 실제 그래프 정보를 추가할 필요가 있다.
- 2단원 그래프 유형은 실제 직선 그래프를 연결했지만, 지침이 요구하는 전체 그래프 모양 8종을 모두 시각적으로 구현한 상태는 아니다.
- 실제 휴대전화·태블릿 화면에서 그림 크기, 수식 줄바꿈, 유형 선택 팝업의 오버플로우를 눈으로 확인하는 작업이 남아 있다.
- 따라서 이 기록은 P1 전체 완료 보고가 아니라 1~2단원 완료 시점의 중간 보고다.

## P1 진행 기록 2026-11-11 (3단원 완료)

### 반영 범위

- `H-DER-03`의 제목을 `미분3 (미분가능과 연속)`으로 신판 개념 흐름에 연결했다.
- Word의 개념 구조를 따라 대화 페이지 3개, 개념이해 문제 8개, 참고 그림 4개를 이식했다.
- Word의 B 7문항과 T 6문항, 합계 13문항을 모두 5지선다 고정 풀로 옮겼다. 단답형 문항은 계산 오류를 반영한 오답 네 개를 추가했다.
- 다음 5개 연산 유형을 추가했다.
  - `d03_judge`: 실제 함수값·좌우 극한·좌우 기울기에 따른 연속·미분가능 판정
  - `d03_piece_const`: 구간별 함수의 연속·미분가능 조건으로 상수와 함숫값 계산
  - `d03_abs_point`: 절댓값을 포함한 함수의 한 점 미분가능성
  - `d03_combo_view`: 합·곱·절댓값 함수의 미분가능성 판단
  - `d03_fix_error`: 연속이면 미분가능하다는 오류, 좌미분계수에서 분모를 `−h`로 바꾸는 오류 등의 교정
- 각 유형은 묻는 방식을 3가지 이상 제공하며 시드 검사에서 고유 지문 30개 이상을 만들었다.
- 전체 선택 10·20·40문항과 유형 하나 선택 10문항이 중복 없이 구성되도록 확인했다.
- 화면에 보이는 거듭제곱은 `x²`, `x³`처럼 표준 위첨자로 유지했다.

### 수정 파일과 백업

- `lib/features/math_training/domain/derivative_practice.dart`
  - `derivative_practice.dart.bak_20261111b`
- `lib/features/math_training/data/derivative_generators_p1.dart`
  - `derivative_generators_p1.dart.bak_20261111b`
- `lib/features/math_training/data/derivative_fixed_p1.dart`
  - `derivative_fixed_p1.dart.bak_20261111b`
- `lib/features/math_training/data/derivative_theory_p1.dart`
  - `derivative_theory_p1.dart.bak_20261111b`
- `test/derivative_diversity_p1_test.dart`
  - `derivative_diversity_p1_test.dart.bak_20261111b`
- `test/derivative_unlock_test.dart`
  - `derivative_unlock_test.dart.bak_20261111c`
- `test/high_calculus_derivative_test.dart`
  - `high_calculus_derivative_test.dart.bak_20261111c`
- `test/high_calculus_derivative_examples_test.dart`
  - `high_calculus_derivative_examples_test.dart.bak_20261111c`
- `test/high_calculus_theory_dual_test.dart`
  - `high_calculus_theory_dual_test.dart.bak_20261111c`
- 이 보고서
  - `math_derivative_sync_P1_report.md.bak_20261111b`

### 검증 결과

- `flutter test test/derivative_diversity_p1_test.dart` — 39개 통과
- `flutter test test/math_caret_superscript_test.dart` — 3개 통과
- `flutter test test/derivative_unlock_test.dart` — 4개 통과
- `flutter test test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test test/high_calculus_derivative_examples_test.dart` — 21개 통과
- `flutter test test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test test/high_calculus_notation_regression_test.dart` — 통과
- 변경 코드·테스트 9개 대상 `flutter analyze` — 오류·경고 0건

### 남은 확인

- 3단원 개념 설명에는 구멍, 꺾임, 경계 점을 보여 주는 기존 앱 도식 4개를 연결했다.
- 연산문제 자체의 오른쪽 패널에는 아직 구멍+표시점, 꺾임, 매끄러운 이음의 전용 그래프 3종이 연결되지 않았다. 전용 구간별 그래프 자료형과 그리기 화면을 추가할 때 함께 처리한다.
- 실제 휴대전화·태블릿에서 긴 구간별 함수 발문과 5개 보기의 줄바꿈·오버플로우를 눈으로 확인하는 작업은 남아 있다.
- 다음 이식 대상은 P1의 4단원 `H-DER-17`이다. P1 전체 기준으로 4~6단원이 남았다.

## P1 진행 기록 2026-11-11 (4단원 완료)

### 반영 범위

- `H-DER-17`에 신판 4단원 `그래프에서 극한·연속·미분가능 판정`을 연결했다.
- Word의 개념 구조를 따라 대화 페이지 3개, 개념이해 문제 8개, 참고 그림 7개를 이식했다.
- Word의 B 8문항과 T 5문항, 합계 13문항을 모두 5지선다 고정 풀로 옮겼다.
- 다음 5개 연산 유형을 추가했다.
  - `d04_mark_approach`: 표시점과 주변 그래프를 보고 극한·연속·미분가능 판정
  - `d04_piece_flag`: 구간별 함수의 극한 존재·연속·미분가능 여부 판정
  - `d04_table_sufficiency`: 함수값·좌극한·우극한·좌우 기울기 표의 정보 충분성 판단
  - `d04_abs_poly_nd`: 절댓값 다항함수의 영점 중 미분가능하지 않은 점 판정
  - `d04_piece_nd_points`: 구간별 그래프에서 미분가능하지 않은 점과 그 합 계산
- 각 유형은 묻는 방식을 3가지 이상 제공하며 시드 검사에서 고유 지문 30개 이상을 만들었다.
- 전체 선택 10·20·40문항과 유형 하나 선택 10문항이 중복 없이 구성되도록 확인했다.
- 표시점 그래프 8종과 구간별 그래프 변형 5종 이상을 실제 오른쪽 도형 정보에 연결했다.
- 고정 문항의 구간별 그래프를 함수식과 다시 대조해 `x=0`의 불연속과 `x=2`의 연속인 꺾임이 정확히 나타나도록 수정했다.

### 수정 파일과 백업

- `lib/features/math_training/domain/derivative_practice.dart`
  - `derivative_practice.dart.bak_20261111c`
- `lib/features/math_training/data/derivative_generators_p1.dart`
  - `derivative_generators_p1.dart.bak_20261111c`, `derivative_generators_p1.dart.bak_20261111d`
- `lib/features/math_training/data/derivative_fixed_p1.dart`
  - `derivative_fixed_p1.dart.bak_20261111c`, `derivative_fixed_p1.dart.bak_20261111d`
- `lib/features/math_training/data/derivative_theory_p1.dart`
  - `derivative_theory_p1.dart.bak_20261111c`
- `lib/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart`
  - `geometry_diagram_panel.dart.bak_20261111a`, `geometry_diagram_panel.dart.bak_20261111b`
- `test/derivative_diversity_p1_test.dart`
  - `derivative_diversity_p1_test.dart.bak_20261111c`
- `test/derivative_unlock_test.dart`
  - `derivative_unlock_test.dart.bak_20261111d`
- `test/high_calculus_derivative_examples_test.dart`
  - `high_calculus_derivative_examples_test.dart.bak_20261111d`
- `test/high_calculus_theory_dual_test.dart`
  - `high_calculus_theory_dual_test.dart.bak_20261111d`
- 이 보고서
  - `math_derivative_sync_P1_report.md.bak_20261111c`

### 검증 결과

- `flutter test test/derivative_diversity_p1_test.dart` — 53개 통과
- `flutter test test/derivative_unlock_test.dart` — 4개 통과
- `flutter test test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test test/high_calculus_derivative_examples_test.dart` — 20개 통과
- `flutter test test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test test/high_calculus_notation_regression_test.dart` — 통과
- `flutter test test/math_caret_superscript_test.dart` — 3개 통과
- 변경 코드·테스트 9개 대상 `flutter analyze` — 오류·경고 0건

### 남은 확인

- 4단원의 생성·고정 문항, 도형 자료, 이론 구조는 자동 검사 기준을 모두 통과했다.
- 실제 휴대전화·태블릿 화면에서 8종 표시점 그래프의 라벨 크기와 긴 보기의 줄바꿈·오버플로우를 눈으로 확인하는 작업은 남아 있다.
- 다음 이식 대상은 P1의 5단원이다. P1 전체 기준으로 5~6단원이 남았다.

## P1 진행 기록 2026-11-11 (5단원 완료)

### 반영 범위

- `H-DER-18`에 신판 5단원 `그래프로 보는 변화율 비교`를 연결했다.
- Word의 개념 구조를 따라 대화 페이지 3개, 개념이해 문제 8개, 참고 그림 8개를 이식했다.
- Word의 B 고정 문항 7개를 모두 5지선다로 옮겼다. 단답형 B-04와 B-07은 원고의 정답을 유지하면서 대표 오개념을 오답 보기로 구성했다.
- 원고 B-06 해설에서 정답은 ⑤인데 본문이 `③에서는`이라고 적힌 번호 오타를 `⑤에서는`의 내용에 맞게 바로잡았다.
- 다음 4개 연산 유형을 추가했다.
  - `d05_secant_tangent`: 할선·접선·원점 연결선의 역할과 기울기 비교
  - `d05_shift_invariance`: 위아래 평행이동에서 접선·할선 기울기의 불변성과 원점 연결선의 변화
  - `d05_info_sufficiency`: 한 점의 미분계수를 결정하기에 충분한 자료 판정
  - `d05_rate_order`: 음수 기울기를 포함한 접선·할선 기울기의 대소 관계
- 아래로 볼록, 위로 볼록, 삼차, 증가 후 감소, 수평접선 포함, 음수 기울기 포함, 원점 통과, 구간 양끝 y값 동일의 8가지 곡선 모양을 실제 오른쪽 그래프에 연결했다.
- 공용 변화율 그래프가 할선, 접선, 원점 연결선, 이동 전후 점을 문제 조건에 맞게 선택적으로 표시하도록 확장했다. 기존 변화율 그래프의 동작은 유지했다.
- 각 유형은 묻는 방식을 3가지 이상 제공하며 시드 검사에서 고유 지문 30개 이상을 만들었다.
- 전체 선택 10·20·40문항과 유형 하나 선택 10문항이 중복 없이 구성되도록 확인했다.

### 수정 파일과 백업

- `lib/features/math_training/domain/derivative_practice.dart`
  - `derivative_practice.dart.bak_20261111d`
- `lib/features/math_training/data/derivative_generators_p1.dart`
  - `derivative_generators_p1.dart.bak_20261111e`
- `lib/features/math_training/data/derivative_fixed_p1.dart`
  - `derivative_fixed_p1.dart.bak_20261111e`
- `lib/features/math_training/data/derivative_theory_p1.dart`
  - `derivative_theory_p1.dart.bak_20261111d`
- `lib/features/math_training/data/calculus_theory_diagrams.dart`
  - `calculus_theory_diagrams.dart.bak_20261111a`
- `lib/features/math_training/data/high_calculus_levels.dart`
  - `high_calculus_levels.dart.bak_20261111a`
- `lib/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart`
  - `geometry_diagram_panel.dart.bak_20261111c`
- `test/derivative_diversity_p1_test.dart`
  - `derivative_diversity_p1_test.dart.bak_20261111d`
- `test/derivative_unlock_test.dart`
  - `derivative_unlock_test.dart.bak_20261111e`
- `test/high_calculus_derivative_test.dart`
  - `high_calculus_derivative_test.dart.bak_20261111d`
- `test/high_calculus_derivative_examples_test.dart`
  - `high_calculus_derivative_examples_test.dart.bak_20261111e`
- `test/high_calculus_theory_dual_test.dart`
  - `high_calculus_theory_dual_test.dart.bak_20261111e`
- 이 보고서
  - `math_derivative_sync_P1_report.md.bak_20261111d`

### 검증 결과

- `flutter test test/derivative_diversity_p1_test.dart` — 66개 통과
- `flutter test test/derivative_unlock_test.dart` — 4개 통과
- `flutter test test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test test/high_calculus_derivative_examples_test.dart` — 20개 통과
- `flutter test test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test test/high_calculus_notation_regression_test.dart` — 통과
- `flutter test test/math_caret_superscript_test.dart` — 3개 통과
- 변경 코드·테스트 12개 대상 `flutter analyze` — 문제 0건
- 프로젝트 전체 `flutter analyze` — 오류·경고 없이 기존 정보성 지적 1,019건만 확인

### 남은 확인

- 번들 문서 렌더러에 LibreOffice가 없어 Word 전체 페이지 이미지는 만들지 못했다. 대신 원문의 수식 포함 문단을 모두 추출하고 내장 그림 8개를 각각 열어 내용과 배치를 대조했다.
- 실제 휴대전화·태블릿 화면에서 접선과 할선이 그래프 밖으로 길게 나가는 경우의 잘림, 라벨 크기, 긴 5지선다 보기의 줄바꿈을 눈으로 확인하는 작업은 남아 있다.
- 다음 이식 대상은 P1의 6단원이다.

## P1 진행 기록 2026-11-12 (6단원 완료 · P1 완료)

### 반영 범위

- `H-DER-04`에 신판 6단원 `다항함수의 미분법`을 연결하고 지도 제목을 `미분6 (다항함수의 미분법)`으로 바로잡았다.
- Word의 개념 구조를 따라 대화 페이지 3개, 개념이해 문제 8개, 참고 그림 1개를 이식했다. OX 정답은 O 3개, X 3개로 구성되어 한쪽으로 쏠리지 않는다.
- Word의 B 8문항과 T 4문항, 합계 12문항을 모두 5지선다 고정 풀로 옮겼다. 단답형 문항에는 대표 계산 오류를 반영한 서로 다른 오답 네 개를 추가했다.
- 다음 5개 연산 유형을 추가했다.
  - `d06_power_rule`: 합·차·상수배의 도함수, 한 점의 미분계수, 도함수의 차수와 항 수
  - `d06_fix_error`: 상수항을 남김, 지수를 내리지 않음, 지수를 계수에 곱하지 않음 등의 오류 교정
  - `d06_const_cond`: 함숫값·미분계수 조건으로 계수와 함수식 결정
  - `d06_many_factors`: 4~6개 인수로 이루어진 다항함수에서 평균변화율의 정의로 근에서의 미분계수 계산
  - `d06_fraction_coeff`: 분수 계수와 전개·정리 후 도함수, 도함수의 근과 한 점의 값
- 각 유형은 묻는 방식을 3가지 이상 제공하며 시드 검사에서 고유 지문 30개 이상을 만들었다.
- 전체 선택 10·20·40문항과 유형 하나 선택 10문항이 중복 없이 구성되고, 유형별 출제 수 차이가 최대 1문항임을 확인했다.
- 인수가 많은 곱은 서로 다른 정수근을 사용하고 미분계수의 절댓값이 5,000 이하가 되도록 생성 범위를 제한했다.
- Word의 `비상수항의 계수`는 금지 용어 규칙에 따라 앱에서 `상수항이 아닌 항의 계수`로 고쳤다. Word 원본은 수정하지 않았다.
- 제곱의 변화량 `2xh+h²` 도해를 앱 도식으로 다시 그렸다. 넓은 화면에서는 범례를 오른쪽에, 좁은 화면에서는 아래에 두고 모든 길이와 글자 크기를 가용 영역에 상대적으로 맞춘다.
- 수식은 `x²`, `x³`, `x⁴`, `f′(x)`, `(분자)/(분모)` 형식을 사용하고 학생 화면에는 캐럿 거듭제곱과 내부 레벨 ID가 나오지 않게 했다.

### 수정 파일과 백업

- `lib/features/math_training/domain/derivative_practice.dart`
  - `derivative_practice.dart.bak_20261112a`
- `lib/features/math_training/data/derivative_generators_p1.dart`
  - `derivative_generators_p1.dart.bak_20261112a`
- `lib/features/math_training/data/derivative_fixed_p1.dart`
  - `derivative_fixed_p1.dart.bak_20261112a`
- `lib/features/math_training/data/derivative_theory_p1.dart`
  - `derivative_theory_p1.dart.bak_20261112a`
- `lib/features/math_training/data/high_calculus_levels.dart`
  - `high_calculus_levels.dart.bak_20261112a`
- `lib/features/math_training/data/calculus_theory_diagrams.dart`
  - `calculus_theory_diagrams.dart.bak_20261112a`
- `lib/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart`
  - `geometry_diagram_panel.dart.bak_20261112a`
- `test/derivative_diversity_p1_test.dart`
  - `derivative_diversity_p1_test.dart.bak_20261112a`
- `test/derivative_unlock_test.dart`
  - `derivative_unlock_test.dart.bak_20261112a`
- `test/high_calculus_derivative_test.dart`
  - `high_calculus_derivative_test.dart.bak_20261112a`
- `test/high_calculus_derivative_examples_test.dart`
  - `high_calculus_derivative_examples_test.dart.bak_20261112a`
- `test/high_calculus_theory_dual_test.dart`
  - `high_calculus_theory_dual_test.dart.bak_20261112a`
- 이 보고서
  - `math_derivative_sync_P1_report.md.bak_20261112a`

### 검증 결과

- `flutter test test/derivative_diversity_p1_test.dart` — P1 1~6단원 79개 통과
- 최종 수정 뒤 6단원 집중 검사 — 13개 통과
- `flutter test test/derivative_unlock_test.dart` — 4개 통과
- `flutter test test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test test/high_calculus_derivative_examples_test.dart` — 18개 통과
- `flutter test test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test test/high_calculus_notation_regression_test.dart` — 통과
- `flutter test test/math_caret_superscript_test.dart` — 4개 통과
- `flutter test test/geometry_notation_rendering_test.dart` — 5개 통과
- 변경 코드·테스트 12개 대상 `flutter analyze --no-pub` — 문제 0건

### 남은 확인

- 번들 문서 렌더러에 LibreOffice 실행 파일이 없어 Word 전체 페이지 이미지는 만들지 못했다. 대신 원문의 수식 포함 문단 233개를 모두 추출하고 내장 그림 1개를 원본 크기로 열어 내용과 배치를 대조했다.
- 실제 휴대전화·태블릿에서 가장 긴 조건식과 5지선다 보기의 줄바꿈을 눈으로 확인하는 실기기 검수는 배포 전 최종 화면 검사로 남긴다.
- 지침서의 P1 범위인 신판 1~6단원 이식은 완료했다. 다음 단계는 P2의 7단원 `곱의 미분법`부터다.

## P2 진행 기록 2026-11-12 (7단원 완료)

### 반영 범위

- `H-DER-05`를 신판 7단원 `곱의 미분법`에 연결하고 지도 번호와 제목을 `미분7 (곱의 미분법)`으로 정리했다.
- Word의 순서를 따라 대화형 개념 페이지 4개, 개념이해 문제 7개, 변화량 도식 1개를 이식했다. 공식의 증명과 공식이 유용한 상황을 서로 다른 페이지로 분리했다.
- 대화·요점·해설의 종결어미는 비격식 비존댓말로 통일했다. 개념 페이지 제목과 개념이해 문제 문장은 Word의 공식 문구를 유지했다.
- Word의 B 7문항과 T 4문항, 합계 11문항을 모두 5지선다 고정 풀로 옮겼다.
- 다음 7개 연산 유형을 추가했다.
  - `d07_product_basic`: 식·한 점의 값·표·개념 설명으로 곱의 미분법 적용
  - `d07_fix_error`: `f′g′` 등 대표적인 잘못된 풀이 교정
  - `d07_value_vs_rate`: 함수값 0과 변화율 0의 차이 판단
  - `d07_const_cond`: 함수값·미분계수 조건으로 미지 계수 결정
  - `d07_square_form`: 같은 인자 두 개의 곱과 제곱꼴 계산
  - `d07_expand_hard`: 전개가 긴 곱을 전개하지 않고 한 점에서 계산
  - `d07_limit_product`: 극한 조건으로 함수값·미분계수를 읽어 곱의 변화율 계산
- 각 유형은 묻는 방식을 3가지 이상 제공하고 시드 검사에서 고유 지문 30개 이상을 만들었다.
- 전체 선택 10·20·40문항과 유형 하나 선택 10문항이 중복 없이 구성되며, 전체 선택에서는 유형별 출제 수 차이가 최대 1문항임을 확인했다.
- 대표 예제 `(x²−x+1)(x³+2x−3)`의 `f′(1)=5`와 `(x²+1)(x−2)³`의 `f′(2)=0`을 개념 페이지에 유지했다.
- 곱의 변화량 도식은 원래 넓이 `fg`, 두 띠 `fΔg`, `gΔf`, 작은 모서리 `ΔfΔg`를 구분해 그린다. 넓은 화면에서는 범례를 오른쪽에, 좁은 화면에서는 아래에 배치하고 선·글자·여백은 가용 크기에 비례해 조절한다.
- 기존 DualPane 형식만 허용하던 회귀 테스트를 대화형 개념 페이지도 같은 말투·내용 기준으로 검사하도록 보완했다.

### 수정 파일과 백업

- `lib/features/math_training/domain/derivative_practice.dart`
  - `derivative_practice.dart.bak_20261112b`
- `lib/features/math_training/data/derivative_generators_p1.dart`
  - `derivative_generators_p1.dart.bak_20261112b`
- `lib/features/math_training/data/derivative_fixed_p1.dart`
  - `derivative_fixed_p1.dart.bak_20261112b`
- `lib/features/math_training/data/derivative_theory_p1.dart`
  - `derivative_theory_p1.dart.bak_20261112b`
- `lib/features/math_training/data/high_calculus_levels.dart`
  - `high_calculus_levels.dart.bak_20261112b`
- `lib/features/math_training/data/calculus_theory_diagrams.dart`
  - `calculus_theory_diagrams.dart.bak_20261112b`
- `lib/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart`
  - `geometry_diagram_panel.dart.bak_20261112b`
- `test/derivative_diversity_p1_test.dart`
  - `derivative_diversity_p1_test.dart.bak_20261112b`
- `test/derivative_unlock_test.dart`
  - `derivative_unlock_test.dart.bak_20261112b`
- `test/high_calculus_derivative_examples_test.dart`
  - `high_calculus_derivative_examples_test.dart.bak_20261112b`
- `test/high_calculus_derivative_test.dart`
  - `high_calculus_derivative_test.dart.bak_20261112b`
- `test/high_calculus_theory_dual_test.dart`
  - `high_calculus_theory_dual_test.dart.bak_20261112b`
- 이 보고서
  - `math_derivative_sync_P1_report.md.bak_20261112b`

### 검증 결과

- `flutter test --no-pub test/derivative_diversity_p1_test.dart` — P1·P2 1~7단원 94개 통과
- 7단원 집중 검사 — 15개 통과
- `flutter test --no-pub test/derivative_unlock_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test --no-pub test/high_calculus_derivative_examples_test.dart` — 17개 통과
- `flutter test --no-pub test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test --no-pub test/high_calculus_notation_regression_test.dart` — 통과
- `flutter test --no-pub test/math_caret_superscript_test.dart` — 3개 통과
- `flutter test --no-pub test/geometry_notation_rendering_test.dart` — 5개 통과
- `flutter test --no-pub test/derivative_map_order_test.dart` — 4개 통과
- 변경 코드·테스트 12개 대상 `flutter analyze --no-pub` — 문제 0건

### 남은 확인

- 번들 문서 렌더러에 LibreOffice 실행 파일이 없어 Word 전체 페이지 이미지는 만들지 못했다. 대신 OMML 수식을 포함한 원문 229줄을 추출하고 내장 그림 1개를 원본 크기로 열어 개념·수식·도식 구성을 대조했다.
- 실제 휴대전화·태블릿에서 긴 5지선다 보기의 줄바꿈과 좁은 화면에서 범례가 도식 아래로 이동하는 모습을 눈으로 확인하는 실기기 검수는 배포 전 최종 화면 검사로 남긴다.
- 다음 이식 대상은 P2의 8단원이다.

## P2 진행 기록 2026-11-12 (8단원 완료)

### 반영 범위

- 기존 레벨 ID `H-DER-07`은 유지하고 제목과 콘텐츠를 신판 8단원 `미분8 (다항식 합성의 미분)`으로 교체했다. `H-DER-07-H3`는 수정하지 않았다.
- Word 원본의 순서대로 대화형 개념 페이지 5개와 개념이해 문제 7개를 이식했다.
  - 공식의 증명(1): 바깥 함수가 받는 입력 추적
  - 공식의 증명(2): 안쪽 변화량이 0이어도 성립하는 유도
  - 사용 전에 구별할 조건과 표의 행
  - 곱의 미분법 반복으로 얻는 거듭제곱 꼴
  - 전개가 복잡한 식·한 점의 값·함수 항등식에서의 활용
- 개념 설명과 해설은 Word 원본의 해요체를 유지하고, 문제와 보기는 격식체로 구성했다.
- Word의 B 7문항과 T 4문항, 합계 11문항을 모두 5지선다 고정 풀로 옮겼다. 단답형 B-07과 T-02는 원래 정답과 풀이를 유지하면서 오답 보기를 추가했다.
- 다음 6개 연산 유형을 추가했다.
  - `d08_chain_value`: 합성함수의 함숫값·중간 입력·미분계수
  - `d08_power_form`: 일차·다항식 거듭제곱 꼴의 미분
  - `d08_table_chain`: 처음 입력 행과 중간 입력 행을 구별하는 표 문제
  - `d08_fix_error`: 바깥 평가점·안쪽 미분·지수 처리 오류 교정
  - `d08_power_product`: 거듭제곱 꼴과 곱의 미분법을 함께 적용
  - `d08_limit_identity`: 극한 조건과 함수 항등식으로 합성 미분계수 계산
- 각 유형은 시드 검사에서 고유 지문 30개 이상과 발문 방식 3개 이상을 만들었다.
- 전체 선택 10·20·40문항과 유형 하나 선택 10문항이 중복 없이 구성되고, 전체 선택에서는 유형별 출제 수 차이가 최대 1문항임을 확인했다.
- Word의 대표 결과 `f′(2)=0`, `f′(1)=−64`, 극한 조건에서 `g′(1)=60`, 항등식에서 `f′(3)=2`를 고정 문항과 개념 페이지에 반영했다.
- Word 내장 그림을 기준으로 `x → u=g(x) → F(x)=f(u)` 흐름과 두 입력값의 변화량·유한 변화율을 보여 주는 반응형 도식을 추가했다. 글자와 상자 크기는 가용 화면 크기에 비례하도록 구성했다.
- 교육과정 범위 표시는 지침서의 제안대로 기존 `high2` 값을 유지했다. 별도의 경고 문구는 추가하지 않았다.

### 수정 파일과 백업

- `lib/features/math_training/domain/derivative_practice.dart`
  - `derivative_practice.dart.bak_20261112c`
- `lib/features/math_training/data/derivative_generators_p1.dart`
  - `derivative_generators_p1.dart.bak_20261112c`
- `lib/features/math_training/data/derivative_fixed_p1.dart`
  - `derivative_fixed_p1.dart.bak_20261112c`
- `lib/features/math_training/data/derivative_theory_p1.dart`
  - `derivative_theory_p1.dart.bak_20261112c`
- `lib/features/math_training/data/high_calculus_levels.dart`
  - `high_calculus_levels.dart.bak_20261112c`
- `lib/features/math_training/data/calculus_theory_diagrams.dart`
  - `calculus_theory_diagrams.dart.bak_20261112c`
- `lib/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart`
  - `geometry_diagram_panel.dart.bak_20261112c`
- `test/derivative_diversity_p1_test.dart`
  - `derivative_diversity_p1_test.dart.bak_20261112c`
- `test/derivative_unlock_test.dart`
  - `derivative_unlock_test.dart.bak_20261112c`
- `test/high_calculus_derivative_examples_test.dart`
  - `high_calculus_derivative_examples_test.dart.bak_20261112c`
- `test/high_calculus_derivative_test.dart`
  - `high_calculus_derivative_test.dart.bak_20261112c`
- `test/high_calculus_theory_dual_test.dart`
  - `high_calculus_theory_dual_test.dart.bak_20261112c`
- 이 보고서
  - `math_derivative_sync_P1_report.md.bak_20261112e`

### 검증 결과

- 8단원 집중 검사 — 14개 통과
- `flutter test --no-pub test/derivative_diversity_p1_test.dart` — 신판 1~8단원 108개 통과
- `flutter test --no-pub test/derivative_unlock_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test --no-pub test/high_calculus_derivative_examples_test.dart` — 16개 통과
- `flutter test --no-pub test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test --no-pub test/high_calculus_notation_regression_test.dart` — 1개 통과
- `flutter test --no-pub test/math_caret_superscript_test.dart` — 3개 통과
- `flutter test --no-pub test/geometry_notation_rendering_test.dart` — 5개 통과
- `flutter test --no-pub test/derivative_map_order_test.dart` — 4개 통과
- 변경 코드·테스트 12개 대상 `flutter analyze --no-pub` — 오류·경고 0건

### 남은 확인

- 번들 문서 렌더러에 LibreOffice 실행 파일이 없어 Word 전체 페이지 이미지는 만들지 못했다. 대신 OMML 수식을 포함한 원문 223개 문단과 표 1개를 추출하고 내장 그림 1개를 원본 크기로 열어 개념·수식·도식 구성을 대조했다.
- 실제 휴대전화·태블릿에서 새 흐름 도식과 긴 5지선다 보기의 줄바꿈을 눈으로 확인하는 실기기 검수는 배포 전 최종 화면 검사로 남긴다.
- 다음 이식 대상은 P2의 9단원이다.

## P2 진행 기록 2026-11-13 (9단원 완료)

### 반영 범위

- 기존 레벨 ID `H-DER-08`을 유지하고 제목과 콘텐츠를 신판 9단원 `미분9 (접선의 방정식과 접하는 조건)`으로 교체했다.
- 기준 Word `9. 접선의 방정식과 접하는 조건.docx`의 흐름에 맞춰 대화형 개념 페이지 3개와 개념이해 문제 8개를 이식했다.
  - 한 점과 기울기가 직선 하나를 정한다.
  - 접함은 한 점을 함께 지나고 그 점에서 기울기가 같은 조건이다.
  - 교점 개수나 가로지름만으로 접한다고 판단하지 않는다.
- Word의 B 7문항과 T 10문항, 합계 17문항을 모두 5지선다 고정 풀로 옮겼다. 정답 식과 동치인 보기가 중복되지 않도록 구성했다.
- 다음 8개 연산 유형을 추가했다.
  - `d09_tangent_basic`: 접점과 미분계수로 접선의 방정식 구하기
  - `d09_given_slope`: 기울기가 주어진 접선과 접점 찾기
  - `d09_parallel_perp`: 평행·수직 조건을 이용한 접선
  - `d09_through_intercept`: 주어진 점 통과와 절편 조건
  - `d09_line_cond`: 직선이 곡선에 접할 조건
  - `d09_two_curves`: 두 그래프가 접할 조건
  - `d09_param_const`: 접하는 조건으로 매개변수·상수 정하기
  - `d09_cross_vs_tangent`: 교차·접함·다시 만남 구별하기
- 각 유형은 고유 지문 30개 이상, 발문 방식 3개 이상을 생성한다.
- 전체 선택 10·20·40문항과 유형 하나 선택 10문항이 중복 없이 구성되고, 전체 선택에서는 유형별 출제 수 차이가 최대 1문항임을 확인했다.
- 접선 조건 비교 도식과 교차·접함 구별 도식 2개를 추가했다. 기존 도식 패널의 가용 크기를 사용하므로 휴대전화와 태블릿에서 같은 콘텐츠가 비율에 맞게 그려진다.
- 생성 보기 검수 중 접선 위의 점을 고르는 문제에서 오답 후보가 실제 접선 위에 놓일 수 있던 경우를 제거했다.

### 수정 파일과 백업

- `lib/features/math_training/domain/derivative_practice.dart`
  - `derivative_practice.dart.bak_20261112d`
- `lib/features/math_training/data/derivative_generators_p1.dart`
  - `derivative_generators_p1.dart.bak_20261112d`
- `lib/features/math_training/data/derivative_fixed_p1.dart`
  - `derivative_fixed_p1.dart.bak_20261112d`
- `lib/features/math_training/data/derivative_theory_p1.dart`
  - `derivative_theory_p1.dart.bak_20261112d`
- `lib/features/math_training/data/high_calculus_levels.dart`
  - `high_calculus_levels.dart.bak_20261112d`
- `lib/features/math_training/data/calculus_theory_diagrams.dart`
  - `calculus_theory_diagrams.dart.bak_20261112d`
- `lib/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart`
  - `geometry_diagram_panel.dart.bak_20261112d`
- `test/derivative_diversity_p1_test.dart`
  - `derivative_diversity_p1_test.dart.bak_20261112d`
- `test/derivative_unlock_test.dart`
  - `derivative_unlock_test.dart.bak_20261112d`
- `test/high_calculus_derivative_examples_test.dart`
  - `high_calculus_derivative_examples_test.dart.bak_20261112d`
- `test/high_calculus_derivative_test.dart`
  - `high_calculus_derivative_test.dart.bak_20261112d`
- `test/high_calculus_theory_dual_test.dart`
  - `high_calculus_theory_dual_test.dart.bak_20261112d`
- 이 보고서
  - `math_derivative_sync_P1_report.md.bak_20261112f`

### 검증 결과

- `flutter test --no-pub test/derivative_diversity_p1_test.dart` — 신판 1~9단원 125개 통과
- `flutter test --no-pub test/derivative_unlock_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_derivative_examples_test.dart` — 16개 통과
- `flutter test --no-pub test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test --no-pub test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test --no-pub test/derivative_map_order_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_notation_regression_test.dart` — 1개 통과
- `flutter test --no-pub test/math_caret_superscript_test.dart` — 3개 통과
- `flutter test --no-pub test/geometry_notation_rendering_test.dart` — 5개 통과
- 변경 코드·테스트 12개 대상 `flutter analyze --no-pub` — 오류·경고 0건

### 남은 확인

- 실제 휴대전화·태블릿에서 새 접선 도식 2개와 긴 5지선다 보기의 줄바꿈을 눈으로 확인하는 실기기 검수는 배포 전 최종 화면 검사로 남긴다.
- 다음 이식 대상은 P2의 10단원이다.

## P2 진행 기록 2026-11-13 (10단원 완료)

### 반영 범위

- 기존 레벨 ID `H-DER-09`를 유지하고 제목을 신판 10단원 `미분10 (롤의 정리와 평균값 정리)`로 바꿨다.
- 기준 Word `10. 롤의 정리와 평균값 정리.docx`의 순서대로 대화형 개념 페이지 3개와 개념이해 문제 8개를 이식했다.
  - 같은 끝값 사이에 수평 접선이 있어요
  - 끝점 할선과 평행한 접선을 찾아요
  - 가정이 깨지면 보장과 실제 존재를 구별해요
- Word의 B 7문항을 모두 5지선다 고정 풀로 옮겼다. 단답형 B-06은 원래 계산 과정과 정답을 유지하면서 오답 보기를 추가했다.
- 다음 5개 연산 유형을 추가했다.
  - `d10_hypothesis`: 롤·평균값 정리의 가정 확인과 가정이 깨진 경우
  - `d10_find_c`: 롤·평균값 정리의 결론을 만족하는 내부점 c
  - `d10_fix_error`: 끝값 평균·중점 고정·전칭 해석 오류 교정
  - `d10_mvt_inequality`: 도함수의 상한·하한으로 함수값 차의 범위 판단
  - `d10_aux_function`: 끝점 할선 L과 보조함수 F=f−L
- 각 유형은 고유 지문 30개 이상과 발문 방식 3개 이상을 만든다.
- 전체 선택 10·20·40문항과 유형 하나 선택 10문항이 중복 없이 구성되고, 전체 선택에서는 유형별 출제 수 차이가 최대 1문항임을 확인했다.
- 끝값 일치와 수평 접선을 보여 주는 롤의 정리 도식, 끝점 할선과 평행한 내부 접선을 보여 주는 평균값 정리 도식 2개를 추가했다.
- 평균값 정리의 결론이 실제로 성립하더라도 정리의 가정을 거꾸로 확정할 수 없다는 Word의 핵심 구별을 개념 문제와 생성 문제에 모두 반영했다.
- 생성 문제를 검토하며 평균값 정리의 가정 문제에서 다항함수라는 정보 때문에 여러 보기가 맞아질 수 있던 표현을 일반 함수로 고쳤고, 평균값 정리 도식의 접선 절편을 실제 곡선과 일치하도록 바로잡았다.

### 수정 파일과 백업

- `lib/features/math_training/domain/derivative_practice.dart`
  - `derivative_practice.dart.bak_20261112e`
- `lib/features/math_training/data/derivative_generators_p1.dart`
  - `derivative_generators_p1.dart.bak_20261112e`
- `lib/features/math_training/data/derivative_fixed_p1.dart`
  - `derivative_fixed_p1.dart.bak_20261112e`
- `lib/features/math_training/data/derivative_theory_p1.dart`
  - `derivative_theory_p1.dart.bak_20261112e`
- `lib/features/math_training/data/high_calculus_levels.dart`
  - `high_calculus_levels.dart.bak_20261112e`
- `lib/features/math_training/data/calculus_theory_diagrams.dart`
  - `calculus_theory_diagrams.dart.bak_20261112e`
- `lib/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart`
  - `geometry_diagram_panel.dart.bak_20261112e`
- `test/derivative_diversity_p1_test.dart`
  - `derivative_diversity_p1_test.dart.bak_20261112e`
- `test/derivative_unlock_test.dart`
  - `derivative_unlock_test.dart.bak_20261112e`
- `test/high_calculus_derivative_examples_test.dart`
  - `high_calculus_derivative_examples_test.dart.bak_20261112e`
- `test/high_calculus_derivative_test.dart`
  - `high_calculus_derivative_test.dart.bak_20261112e`
- `test/high_calculus_theory_dual_test.dart`
  - `high_calculus_theory_dual_test.dart.bak_20261112e`
- 이 보고서
  - `math_derivative_sync_P1_report.md.bak_20261112g`

### 검증 결과

- `flutter test --no-pub test/derivative_diversity_p1_test.dart` — 신판 1~10단원 137개 통과
- `flutter test --no-pub test/derivative_unlock_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_derivative_examples_test.dart` — 14개 통과
- `flutter test --no-pub test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test --no-pub test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test --no-pub test/derivative_map_order_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_notation_regression_test.dart` — 1개 통과
- `flutter test --no-pub test/math_caret_superscript_test.dart` — 3개 통과
- `flutter test --no-pub test/geometry_notation_rendering_test.dart` — 5개 통과
- 변경 코드·테스트 12개 대상 `flutter analyze --no-pub` — 오류·경고 0건
- 수정 Dart 파일 12개 `dart format` — 표준 형식 적용 완료

### 남은 확인

- 실제 휴대전화·태블릿에서 롤·평균값 정리 도식과 긴 5지선다 보기의 줄바꿈을 눈으로 확인하는 실기기 검수는 배포 전 최종 화면 검사로 남긴다.
- 다음 이식 대상은 P2의 11단원이다.

## P2 진행 기록 2026-11-13 (11단원 완료)

### 반영 범위

- 기존 레벨 ID `H-DER-10`을 유지하고 제목을 신판 11단원 `미분11 (증가·감소와 극대·극소)`로 바꿨다.
- 기준 Word `11. 증가·감소와 극대·극소.docx`의 순서대로 대화형 개념 페이지 4개와 개념이해 문제 8개를 이식했다.
- Word의 B 6문항과 T 6문항, 합계 12문항을 모두 5지선다 고정 풀로 옮겼다.
- 다음 6개 연산 유형을 추가했다.
  - `d11_read_extremum`: 그래프·도함수 부호표로 극점과 극값 읽기
  - `d11_not_extremum`: 수평 접선이지만 극값이 아닌 경우
  - `d11_const_extremum`: 극값 조건으로 상수 정하기
  - `d11_monotone_cond`: 실수 전체 또는 구간의 증가·감소 조건
  - `d11_no_extremum`: 극값을 갖지 않을 조건과 경계값
  - `d11_product_extremum`: 곱의 미분법과 극값 조건을 함께 사용하는 심화 유형
- `d11_product_extremum`은 지침대로 전체 자동 출제에서 제외하고 사용자가 해당 유형을 직접 선택했을 때만 출제한다.
- 각 유형은 고유 지문 30개 이상과 발문 방식 3개 이상을 만든다. 최초 검사에서 부족했던 `d11_monotone_cond`와 `d11_no_extremum`은 계수 범위를 넓혀 기준을 충족했다.
- 전체 선택 10·20·40문항은 기본 5유형만 고르게 섞으며, 심화 유형 직접 선택 시 10문항을 중복 없이 만든다.
- Word의 역할에 맞춰 다음 6개 반응형 도식을 별도로 연결했다.
  - 도함수 부호와 원함수 증감
  - 한 점의 기울기와 구간 전체 증감의 구별
  - 극점 위치와 극값
  - 수평 접선이지만 극값이 아닌 경우
  - 도함수의 짝수 중근과 부호 불변
  - 서로 떨어진 극댓값·극솟값의 국소 비교

### 수정 파일과 백업

- `lib/features/math_training/domain/derivative_practice.dart`
- `lib/features/math_training/data/derivative_bank.dart`
- `lib/features/math_training/data/derivative_generators_p1.dart`
- `lib/features/math_training/data/derivative_fixed_p1.dart`
- `lib/features/math_training/data/derivative_theory_p1.dart`
- `lib/features/math_training/data/high_calculus_levels.dart`
- `lib/features/math_training/data/calculus_theory_diagrams.dart`
- `lib/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart`
- `test/derivative_diversity_p1_test.dart`
- `test/derivative_unlock_test.dart`
- `test/high_calculus_derivative_examples_test.dart`
- `test/high_calculus_derivative_test.dart`
- `test/high_calculus_theory_dual_test.dart`
- 이 보고서
- 위 파일은 모두 수정 전 같은 위치에 `.bak_20261113a`로 백업했다.

### 검증 결과

- `flutter test --no-pub test/derivative_diversity_p1_test.dart` — 신판 1~11단원 151개 통과
- `flutter test --no-pub test/derivative_unlock_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_derivative_examples_test.dart` — 13개 통과
- `flutter test --no-pub test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test --no-pub test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test --no-pub test/derivative_map_order_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_notation_regression_test.dart` — 1개 통과
- `flutter test --no-pub test/math_caret_superscript_test.dart` — 3개 통과
- `flutter test --no-pub test/geometry_notation_rendering_test.dart` — 5개 통과
- 변경 코드·테스트 13개 대상 `flutter analyze --no-pub` — 오류·경고 0건

### 남은 확인

- 실제 휴대전화·태블릿에서 도식 6개의 글자 겹침과 긴 5지선다 보기의 줄바꿈을 눈으로 확인하는 실기기 검수는 배포 전 최종 화면 검사로 남긴다.
- 다음 Word 단원은 12단원 `삼차함수의 그래프와 계수`이며, 아래 진행 기록에서 `H-DER-22`로 이식을 완료했다.

## P2 진행 기록 2026-11-13 (12단원 완료·13단원 ID 확정)

### 반영 범위

- 사용자가 12단원 `삼차함수의 그래프와 계수`를 `H-DER-22`, 13단원 `사차함수의 그래프와 계수`를 `H-DER-23`으로 확정했다.
- 이 단계에서는 `H-DER-22`를 신판 지도 12번째 기본 칸으로 구현하고 `H-DER-23`은 13번째 칸만 예약했다. `H-DER-23` 활성화는 아래 13단원 완료 기록에서 이어서 반영했다.
- 기준 Word 12단원에서 고정 문항 28개(B 12개·T 16개), 대화형 개념 설명 10개, 개념이해 12개, 도식 9개를 앱 구조에 맞게 옮겼다.
- 다음 5개 생성 유형을 추가했다.
  - `d12c_coeff_change`: 계수 변화와 그래프의 관계
  - `d12c_shape_discriminant`: 도함수 판별식과 삼차함수 개형
  - `d12c_derivative_graph`: 도함수 그래프에서 극대·극소 읽기
  - `d12c_inflection_symmetry`: 변곡점과 두 극점의 점대칭
  - `d12c_coefficient_sign`: 그래프에서 삼차·이차·일차·상수항 계수의 부호 읽기
- 각 생성 유형은 발문 4종과 고유 지문 30개 이상을 갖도록 검증했다.
- 도함수 판별식, 원함수·도함수 대응, 변곡점 대칭, 계수 변화와 그래프를 보여 주는 반응형 도식 9종을 연결했다.
- 전체 선택 10·20·40문항의 유형 균형과 중복 방지, 수학 표기, Word 고정 문항 구조를 자동 검사에 포함했다.

### 검증 결과

- `flutter test test/derivative_diversity_p1_test.dart` — 163개 통과
- `flutter test test/derivative_unlock_test.dart` — 4개 통과
- `flutter test test/derivative_map_order_test.dart` — 4개 통과
- `flutter test test/high_calculus_continuity_test.dart` — 13개 통과
- `flutter test test/high_calculus_theory_dual_test.dart` — 16개 통과
- 이 단계의 지도 테스트에서는 `H-DER-22` 학습 가능 여부와 `H-DER-23` 예약 위치를 확인했다. 후속 테스트에서는 두 단원 모두 학습 가능한 상태를 확인했다.
- 이번에 수정한 미분 관련 Dart·테스트 17개 대상 `flutter analyze` — 오류·경고 0건
- 프로젝트 전체 `flutter analyze`는 기존 다른 영역의 정보성 경고를 포함해 1,012건을 보고했다. 이번 변경 파일에는 해당 사항이 없다.

### 백업

- 기존 수정 파일은 같은 위치에 `.bak_20261113b`로 백업했다.
- `high_calculus_derivative_theory_pages.dart`와 이번에 갱신한 지도 테스트 3개는 다음 빈 이름인 `.bak_20261113a`로 백업했다.
- 새로 만든 Unit 12 생성기·고정 문항·이론 파일 3개는 기존 파일이 없으므로 별도 백업 대상이 아니다.

### 당시 다음 단계 (후속 완료)

- 기준 Word 13단원 `사차함수의 그래프와 계수`의 `H-DER-23` 이식은 아래 후속 기록에서 완료했다.
- 실제 휴대전화·태블릿에서 H-DER-22 도식 9종의 글자 겹침과 긴 5지선다 줄바꿈을 최종 확인한다.

## P2 진행 기록 2026-11-13 (13단원 완료)

### 반영 범위

- 기준 Word 13단원 `사차함수의 그래프와 계수`를 확정 ID `H-DER-23`으로 이식하고 신판 지도 13번째 기본 칸을 활성화했다.
- Word 고정 문항 28개(B 12개·T 16개), 대화형 개념 설명 11개, 개념이해 12개, 도식 9개를 연결했다.
- 생성 유형은 `d13q_coeff_change`, `d13q_shape_extrema`, `d13q_derivative_graph`, `d13q_symmetry`, `d13q_coefficient_sign`의 5개다.
- 각 생성 유형은 발문 4종과 고유 지문 30개 이상을 갖도록 검사했다. 전체 선택 10·20·40문항에서도 유형 균형과 지문 중복 방지를 확인했다.
- Word 알려진 정정 T-04를 앱에도 반영했다. `k=4`일 때 그래프가 x축에 두 점에서 접하므로 서로 다른 실근은 3개가 아니라 2개다.
- 사차함수 자체와 삼차 도함수의 대응, W·M 개형, y축 대칭, 계수 부호를 보여 주는 반응형 도식을 추가했다.

### 검증 결과

- `flutter test test/derivative_diversity_p1_test.dart` — 175개 통과
- `flutter test test/derivative_unlock_test.dart` — 4개 통과
- `flutter test test/derivative_map_order_test.dart` — 4개 통과
- `flutter test test/high_calculus_continuity_test.dart` — 13개 통과
- `flutter test test/high_calculus_theory_dual_test.dart` — 16개 통과
- 변경 Dart·테스트 15개 대상 `flutter analyze` — 오류·경고 0건

### 백업과 남은 확인

- 기존 수정 파일은 같은 위치의 `.bak_20261113c`로 백업했다. 새 Unit 13 생성기·고정 문항·이론 파일은 기존 파일이 없으므로 별도 백업 대상이 아니다.
- 실제 휴대전화·태블릿에서 H-DER-22·23 도식의 글자 겹침과 긴 5지선다 줄바꿈을 눈으로 확인하는 최종 화면 검수는 남아 있다.
- 신 14단원 `그래프와 실근의 개수` 이식은 아래 후속 기록에서 완료했다.

## P2 진행 기록 2026-11-13 (14단원 완료)

### 반영 범위

- 기준 Word 14단원 `그래프와 실근의 개수`를 기존 ID `H-DER-16`에 이식하고 지도 제목을 `미분14`로 맞췄다.
- Word 고정 문항 B 7개를 5지선다로 연결하고, 대화형 개념 설명 4개와 개념이해 8개를 반영했다.
- 생성 유형은 `d12_k_roots`, `d12_interval_roots`, `d12_fix_multiplicity`, `d12_line_intersect`, `d12_sign_interval`의 5개다.
- 각 유형은 발문 4종과 고유 지문 30개 이상을 확보했다. 전체 선택 10·20·40문항에서도 유형 균형과 지문 중복 방지를 확인했다.
- 수평선과의 교점, 삼차함수의 극값 높이, 수평 접선을 지나가는 단조 삼차함수, 곡선과 직선의 교점을 설명하는 반응형 도식 4개를 연결했다.
- 개념 설명과 해설은 비격식 대화체로 통일했고, 문제 발문은 격식체를 유지했다.

### 검증 결과

- `flutter test --no-pub test/derivative_diversity_p1_test.dart` — 187개 통과
- `flutter test --no-pub test/derivative_unlock_test.dart` — 4개 통과
- `flutter test --no-pub test/derivative_map_order_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_continuity_test.dart` — 13개 통과
- `flutter test --no-pub test/high_calculus_theory_dual_test.dart` — 16개 통과
- 변경 Dart·테스트 13개 대상 `flutter analyze` — 오류·경고 0건

### 백업과 남은 확인

- 기존 수정 파일은 같은 위치의 `.bak_20261113d`로 백업했다. 새 Unit 14 생성기·고정 문항·이론 파일은 기존 파일이 없으므로 별도 백업 대상이 아니다.
- 실제 휴대전화·태블릿에서 H-DER-16 도식의 글자 겹침, 축 범위, 긴 5지선다 줄바꿈을 눈으로 확인하는 최종 화면 검수는 남아 있다.
- 신 15단원 `최대·최소와 방정식·부등식 활용` 이식은 아래 후속 기록에서 완료했다.

## P2 진행 기록 2026-11-13 (15단원 완료)

### 반영 범위

- 기준 Word 15단원 `최대·최소와 방정식·부등식 활용`을 기존 ID `H-DER-11`에 이식하고 지도 제목을 `미분15`로 맞췄다.
- Word 고정 문항 B 7개와 T 4개, 합계 11개를 5지선다로 연결했다. 서술형 원문은 핵심 풀이 과정이 포함된 유일 정답 객관식으로 옮겼다.
- 생성 유형은 `d13_closed_interval`, `d13_all_x_ineq`, `d13_solution_exists`, `d13_application`, `d13_letter_interval`, `d13_half_range_ineq`의 6개다.
- 각 유형은 발문 4종과 고유 지문 30개 이상을 확보했다. 전체 선택 10·20·40문항에서도 유형 균형과 지문 중복 방지를 확인했다.
- 닫힌 구간의 끝점·내부 후보 비교, 열린 구간의 미달성 끝값, 치역과 해 존재 범위, 종이상자 최적화를 보여 주는 반응형 도식 4개를 연결했다.
- 개념 설명과 해설은 비격식 대화체로 통일하고, 개념이해 문제 발문은 격식체를 유지했다.

### 검증 결과

- `flutter test --no-pub test/derivative_diversity_p1_test.dart` — 200개 통과
- `flutter test --no-pub test/derivative_unlock_test.dart` — 4개 통과
- `flutter test --no-pub test/derivative_map_order_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_continuity_test.dart` — 13개 통과
- `flutter test --no-pub test/high_calculus_theory_dual_test.dart` — 16개 통과
- 변경 Dart·테스트 13개 대상 `flutter analyze --no-pub` — 오류·경고 0건

### 백업과 남은 확인

- 기존 수정 파일은 같은 위치의 `.bak_20261113e`로 백업했다. 새 Unit 15 생성기·고정 문항·이론 파일은 기존 파일이 없으므로 별도 백업 대상이 아니다.
- 실제 휴대전화·태블릿에서 H-DER-11 도식의 글자 겹침, 긴 조건식과 5지선다 줄바꿈을 눈으로 확인하는 최종 화면 검수는 남아 있다.
- 다음 이식 대상은 신 16단원 `속도·가속도와 미분 종합`이다.

## P2 진행 기록 2026-11-14 (16단원 완료)

### 반영 범위

- 기준 Word 16단원 `속도·가속도와 미분 종합`을 기존 ID `H-DER-12`에 이식하고 지도 제목을 `미분16`으로 맞췄다.
- Word 고정 문항 B 7개와 T 4개, 합계 11개를 5지선다로 연결했다.
- 생성 유형은 `d14_one_point_values`, `d14_direction_change`, `d14_displacement_distance`, `d14_table_motion`, `d14_two_points`, `d14_velocity_zero_cond`의 6개다.
- 각 유형은 발문 4종과 고유 지문 30개 이상을 확보했다. 전체 선택 10·20·40문항에서도 유형 균형과 지문 중복 방지를 확인했다.
- 위치·속도·가속도의 관계, 정지와 방향 전환, 속도·가속도의 부호와 속력 변화, 변위와 이동거리의 차이를 보여 주는 반응형 도식 4개를 연결했다.
- 수치형 오답은 정답과 값이 같은 소수 표기를 제거하고 서로 다른 정수값으로 구성했다.
- 개념 설명과 해설은 비격식 대화체로 통일하고, 개념이해 문제 발문은 격식체를 유지했다.

### 검증 결과

- `flutter test --no-pub test/derivative_diversity_p1_test.dart` — 213개 통과
- `flutter test --no-pub test/derivative_unlock_test.dart` — 4개 통과
- `flutter test --no-pub test/derivative_map_order_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_continuity_test.dart` — 13개 통과
- `flutter test --no-pub test/high_calculus_theory_dual_test.dart` — 16개 통과
- 변경 Dart·테스트 대상 `flutter analyze --no-pub` — 오류·경고 0건

### 백업과 남은 확인

- 기존 수정 파일은 같은 위치의 `.bak_20261114a`로 백업했다. 새 Unit 16 생성기·고정 문항·이론 파일은 기존 파일이 없으므로 별도 백업 대상이 아니다.
- 실제 휴대전화·태블릿에서 H-DER-12 도식의 글자 겹침, 축 범위, 긴 5지선다 줄바꿈을 눈으로 확인하는 최종 화면 검수는 남아 있다.
- 다음 이식 대상은 신 17단원 `곡선 밖 점에서의 접선 [심화]`이다.

## P2 진행 기록 2026-11-14 (17단원 완료)

### 반영 범위

- 기준 Word 17단원 `곡선 밖 점에서의 접선 [심화]`을 기존 ID `H-DER-13`에 이식하고 지도 제목을 `미분17`로 맞췄다.
- Word 고정 문항 B 6개를 5지선다로 연결했다. 서술형 원문은 접점·기울기·통과 조건을 검산할 수 있는 유일 정답 객관식으로 옮겼다.
- 생성 유형은 `d15_external_lines`, `d15_point_condition`, `d15_wrong_slope`, `d15_quadrant_cond`의 4개다.
- 각 유형은 발문 4종과 고유 지문 30개 이상을 확보했다. 전체 선택 10·20·40문항에서도 유형 균형과 지문 중복 방지를 확인했다.
- 통과점과 접점의 구별, 나누기 전 근 확인, 교점과 접점의 기울기 검산을 보여 주는 반응형 도식 3개를 연결했다.
- 개념 설명과 해설은 비격식 대화체로 구성하고, 문제 발문은 격식체를 유지했다.

### 수학 검산

- 포물선 유형은 접점 두 개를 먼저 정한 뒤 두 접선의 교점이 곡선 밖에 놓이도록 역구성했다.
- 근 누락 유형은 접점 조건을 `t×(실근이 없는 이차식)=0` 꼴로 구성해 t=0만 실제 후보가 되도록 확인했다.
- 잘못된 기울기 유형은 삼차함수와 접선의 차가 `(x−t)²(x+2t)` 꼴이 되는 성질을 사용하고, 통과점이 접점이나 다른 교점과 겹치지 않게 제한했다.
- 제3사분면 유형은 접점 후보 0과 음의 정수 중 원점을 제외한 후보의 두 좌표가 모두 음수인지 확인했다.

### 검증 결과

- `flutter test --no-pub test/derivative_diversity_p1_test.dart` — 224개 통과
- `flutter test --no-pub test/derivative_unlock_test.dart` — 4개 통과
- `flutter test --no-pub test/derivative_map_order_test.dart` — 4개 통과
- `flutter test --no-pub test/high_calculus_continuity_test.dart` — 13개 통과
- `flutter test --no-pub test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test --no-pub test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test --no-pub test/high_calculus_derivative_examples_test.dart` — 9개 통과
- 생성 해설 말투 검사와 수학 표기 회귀 검사 통과
- 변경 Dart·테스트 대상 `flutter analyze --no-pub` — 오류·경고 0건

### 백업과 남은 확인

- 기존 수정 파일은 같은 위치의 `.bak_20261114b`로 백업했다. 새 Unit 17 생성기·고정 문항·이론 파일은 기존 파일이 없으므로 별도 백업 대상이 아니다.
- 기존 예제 검사는 신판 대화형 개념 페이지로 이미 전환된 11·12·13·16단원을 구판 `유형별 예제` 꼬리 구조로 검사하고 있어 현재 구조에 맞게 갱신했다.
- 실제 휴대전화·태블릿에서 H-DER-13 도식의 글자 겹침, 긴 접선식과 5지선다 줄바꿈을 눈으로 확인하는 최종 화면 검수는 남아 있다.
- 다음 이식 대상은 신 18단원 `접선의 개수와 기울기 조건 [심화]`이다.

## P2 진행 기록 2026-11-15 (18단원 완료)

### 반영 범위

- 기준 Word 18단원 `접선의 개수와 기울기 조건 [심화]`을 기존 ID `H-DER-14`에 이식하고 지도 제목을 `미분18`로 맞췄다.
- Word 고정 문항 B 6개를 5지선다로 연결했다. 접점 수와 서로 다른 접선 수, 기울기 범위, 통과점 조건, 도함수 정보의 충분성을 유일 정답으로 검산했다.
- 생성 유형은 `d16_slope_count`, `d16_slope_through_point`, `d16_point_count`, `d16_derivative_only`의 4개다.
- 각 유형은 발문 4종과 고유 지문 30개 이상을 확보했다. 전체 선택 10·20·40문항에서도 유형 균형과 지문 중복 방지를 확인했다.
- 서로 다른 접점에서 같은 수평 접선이 나오는 경우, 도함수와 기울기 m의 교점 수, 접점 조건 함수 H(t)와 k의 교점 수를 보여 주는 반응형 도식 3개를 연결했다.
- 개념 설명과 해설은 비격식 대화체로 구성하고, 문제 발문은 격식체를 유지했다.

### 수학 검산

- `f′(t)=m`의 서로 다른 실근 수와 접선 수를 구별하고, 같은 기울기의 후보는 y절편까지 비교했다.
- `f(x)=x³−3h²x+c`의 두 수평 접선은 y절편이 서로 달라 두 직선임을 확인했다.
- `f(x)=x³+ax+c`, `P(p,k)`에서는 접점 조건 함수 `H(t)=−2t³+3pt²+ap+c`의 경곗값 `ap+c`, `p³+ap+c`로 접선 수를 판정했다.
- `f′(x)=3x²`만 주어진 경우 `f(x)=x³+C`의 상수 C가 필요하며, 일차함수는 접점이 무수히 많아도 접선은 함수 자신 하나임을 반영했다.

### 검증 결과

- `flutter test test/derivative_diversity_p1_test.dart` — 235개 통과
- `flutter test test/derivative_unlock_test.dart` — 4개 통과
- `flutter test test/derivative_map_order_test.dart` — 4개 통과
- `flutter test test/high_calculus_continuity_test.dart` — 13개 통과
- `flutter test test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test test/high_calculus_derivative_examples_test.dart` — 9개 통과
- 생성 해설 말투 검사와 수학 표기 회귀 검사 통과
- 변경 Dart·테스트 15개 대상 `flutter analyze` — 오류·경고 0건

### 백업과 남은 확인

- 기존 수정 파일 15개는 같은 위치의 `.bak_20261115a`로 백업했다. 새 Unit 18 생성기·고정 문항·이론 파일은 기존 파일이 없으므로 별도 백업 대상이 아니다.
- 실제 휴대전화·태블릿에서 H-DER-14 도식의 글자 겹침, 긴 부등식과 5지선다 줄바꿈을 눈으로 확인하는 최종 화면 검수는 남아 있다.
- 다음 이식 대상은 신 19단원 `삼차함수 조건과 그래프 종합 [심화]`이다.

## P2 진행 기록 2026-11-15 (19단원 완료)

### 반영 범위

- 기준 Word 19단원 `삼차함수 조건과 그래프 종합 [심화]`을 기존 ID `H-DER-15`에 이식하고 지도 제목을 `미분19`로 맞췄다.
- Word 고정 문항은 삼차함수 범위인 B 7개와 T 2개, 합계 9개를 5지선다로 연결했다. T-03·T-04의 사차함수 문항은 지침 §1-7에 따라 이 단원에서 제외하고 신 13단원에만 유지했다.
- 생성 유형은 `d17_system_restore`, `d17_factor_restore`, `d17_square_cond`, `d17_abs_root_count`, `d17_interval_extremum`, `d17_min_slope_tangent`의 6개다.
- 각 유형은 묻는 방식 3종 이상과 고유 지문 30개 이상을 확보했다. 전체 선택 10·20·40문항에서도 유형 균형과 지문 중복 방지를 확인했다.
- 조건을 계수로 옮기는 흐름, 극값의 실제 성립 확인, 절댓값 방정식의 수평선 해석을 보여 주는 반응형 도식 3개를 연결했다.
- 개념 설명과 해설은 비격식 대화체로 구성하고, 문제 발문은 격식체를 유지했다.

### 수학 검산

- 도함수의 두 근과 두 함숫값으로 삼차함수를 복원하고 원조건에 다시 대입했다.
- `f(r)²=M` 조건은 양수·음수 두 경우를 모두 나누어 계수와 극값 종류를 확인했다.
- `|f(x)|=k`는 `f(x)=k`, `f(x)=−k`의 교점 수를 각각 세고, k가 극값의 절댓값보다 작을 때·같을 때·클 때를 분리했다.
- 닫힌 구간의 최대·최소는 양 끝점과 구간 안의 모든 정지점을 함께 비교했다.
- 접선 기울기의 최솟값은 도함수 이차식의 꼭짓점으로 구하고, 해당 접선과 두 좌표축이 만드는 넓이까지 독립 계산했다.

### 검증 결과

- `flutter test test/derivative_diversity_p1_test.dart` — 248개 통과
- `flutter test test/derivative_unlock_test.dart` — 4개 통과
- `flutter test test/derivative_map_order_test.dart` — 4개 통과
- `flutter test test/high_calculus_continuity_test.dart` — 13개 통과
- `flutter test test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test test/high_calculus_derivative_test.dart` — 17개 통과
- `flutter test test/high_calculus_derivative_examples_test.dart` — 7개 통과
- 생성 해설 말투 검사와 수학 표기 회귀 검사 통과
- 변경 Dart·테스트 15개 대상 `flutter analyze` — 오류·경고 0건

### 백업과 남은 확인

- 기존 수정 파일 15개는 같은 위치의 `.bak_20261115b`로 백업했다. 새 Unit 19 생성기·고정 문항·이론 파일은 기존 파일이 없으므로 별도 백업 대상이 아니다.
- 실제 휴대전화·태블릿에서 H-DER-15 도식의 글자 겹침, 긴 함수 조건과 5지선다 줄바꿈을 눈으로 확인하는 최종 화면 검수는 남아 있다.
- 다음 이식 대상은 신 20단원 `변화율 비교 종합 [심화]`이다.

## P2 진행 기록 2026-11-16 (20단원 완료)

### 반영 범위

- 기준 Word 20단원 `변화율 비교 종합 [심화]`을 기존 ID `H-DER-19`에 이식하고 지도 제목을 `미분20 (변화율 비교 종합) [심화]`로 맞췄다.
- Word 고정 문항 B 8개를 5지선다로 연결했다. B-04는 Word 해설의 보기 번호가 실제 정답과 뒤바뀐 부분이 있어 수학적으로 유일한 정답인 ①로 앱 해설을 바로잡았고 Word 원문은 변경하지 않았다.
- 생성 유형은 `d18_claim_range`, `d18_guarantee`, `d18_sign_combo`, `d18_tangent_intercept`의 4개다.
- 원점 연결선·할선·접선, 평균값 정리의 보장 범위, 반례, 접선 절편을 보여 주는 반응형 도식 3개를 연결했다.
- 개념 대화 3개와 개념이해 6문항을 추가했고, 설명·해설은 비격식 대화체, 문제 발문은 격식체를 유지했다.

### 수학 검산

- 이차함수 `f(x)=x²−px+C`에서 할선·접선 기울기는 C와 무관하고, 원점 연결선 조건만 C의 범위를 제한함을 독립 계산했다.
- 도함수의 상·하한으로 얻는 구간 함수값 차의 범위는 평균값 정리로 다시 검산했다.
- `a<0<b`, `f(a)>0>f(b)`에서 할선 기울기의 부호는 보장되지만 0으로 나누는 비교는 정의되지 않음을 반영했다.
- 접선 `y=mx+r`의 접점을 t라 할 때 `f(t)/t=m+r/t`이므로 절편이 같아도 t의 부호에 따라 비교 결과가 달라짐을 확인했다.

### 검증 결과

- `flutter test test/derivative_diversity_p1_test.dart` — 259개 통과
- `flutter test test/derivative_unlock_test.dart` — 4개 통과
- `flutter test test/derivative_map_order_test.dart` — 4개 통과
- `flutter test test/high_calculus_continuity_test.dart` — 13개 통과
- `flutter test test/high_calculus_theory_dual_test.dart` — 16개 통과
- `flutter test test/high_calculus_derivative_test.dart` — 18개 통과
- `flutter test test/high_calculus_derivative_examples_test.dart` — 6개 통과
- `flutter test test/high_calculus_rate_graph_test.dart` — 4개 통과
- 생성 해설 말투 검사와 수학 표기 회귀 검사 통과

### 백업과 남은 확인

- 기존 수정 파일 16개는 같은 위치의 `.bak_20261116a`로 백업했다. 새 Unit 20 생성기·고정 문항·이론 파일은 기존 파일이 없어 별도 백업 대상이 아니다.
- 교육과정 범위 표시는 지침 §10-4의 결정이 남아 있어 기존 `high3`를 유지했다.
- 실제 휴대전화·태블릿에서 H-DER-19 도식 글자 겹침, 긴 비교식과 5지선다 줄바꿈을 눈으로 확인하는 최종 화면 검수는 남아 있다.
- 다음 이식 대상은 신 21단원 `몫의 미분법 [심화·미적분Ⅰ 선행]`이다.

## P2 진행 기록 2026-11-16 (21단원 완료)

### 반영 범위

- 기준 Word 21단원 `몫의 미분법 [심화·미적분Ⅰ 선행]`을 기존 ID `H-DER-06`에 이식하고 지도 제목을 `미분21 (몫의 미분법) [심화·미적분Ⅰ 선행]`으로 맞췄다.
- Word 고정 문항 B 7개와 T 3개, 합계 10개를 5지선다로 연결했다.
- 생성 유형은 `d19_fix_formula`, `d19_table_value`, `d19_domain_cancel`, `d19_const_cond`, `d19_reciprocal_special`, `d19_point_derivative`의 6개다.
- 각 유형은 묻는 방식 3종 이상과 고유 지문 30개 이상을 확보했다. 전체 유형 선택에서도 중복 없이 고르게 출제되도록 연결했다.
- 개념 대화 4개와 개념이해 7문항을 추가했고, 설명·해설은 비격식 대화체, 문제 발문은 격식체를 유지했다.
- Word에 그래프나 별도 도식이 없어서 임의의 그림은 만들지 않았다. 고3 확장 칸 `H-DER-06-H3`·`H-DER-07-H3`의 내용도 변경하지 않았다.

### 수학 검산

- 몫의 미분법을 `(f′g−fg′)/g²` 순서로 통일하고, 적용 조건은 `g(a)≠0`이지 `g′(a)≠0`이 아님을 개념과 문제에 함께 반영했다.
- 표로 주어진 B-02는 몫의 미분법으로 `−2`, B-04는 분모 함수의 미분값을 직접 제시하지 않아도 구할 수 있는 `−3/2`로 독립 계산했다.
- 상수 조건 B-06은 도함수 조건을 대입해 `a=2`임을 확인했다.
- 한 점 미분계수 T-01은 `1/2`, T-02는 `0`, T-03은 `1/2`로 각각 다시 계산했다.
- 약분 가능한 식도 원래 분모가 0인 점에서는 정의되지 않는다는 정의역 조건을 유지했다.

### 검증 결과

- `flutter test test/derivative_diversity_p1_test.dart` — 272개 통과
- `flutter test test/derivative_unlock_test.dart` — 4개 통과
- `flutter test test/derivative_map_order_test.dart` — 4개 통과
- `flutter test test/high_calculus_continuity_test.dart` — 13개 통과
- `flutter test test/high_calculus_derivative_test.dart` — 18개 통과
- `flutter test test/high_calculus_derivative_examples_test.dart` — 5개 통과
- `flutter test test/high_calculus_theory_dual_test.dart` — 16개 통과
- 생성 해설 말투 검사와 수학 표기 회귀 검사 통과
- 변경 Dart·테스트 13개 대상 `flutter analyze` — 오류·경고 0건

### 백업과 남은 확인

- 기존 수정 파일 13개는 같은 위치의 `.bak_20261116b`로 백업했고, 단원 지도는 `math_edit_map.md.bak_20261116a`로 백업했다. 새 Unit 21 생성기·고정 문항·이론 파일은 기존 파일이 없어 별도 백업 대상이 아니다.
- 실제 휴대전화·태블릿에서 긴 분수와 5지선다 줄바꿈을 눈으로 확인하는 최종 화면 검수는 남아 있다.
- 다음 이식 대상은 신 22단원 `미분 기본 통합 모의`이다.

## P2 진행 기록 2026-11-16 (기존 이식 점검 + 22·23단원 완료)

### 기존 21단원 점검과 수정

- 21개 레벨의 지도 번호·등록·유형 생성을 다시 확인했다. 빈 유형이나 중복 유형은 없었다.
- 정답 오류 1건: `d14_velocity_zero`에서 정지 시각이 중근이 되는 경우가 있어 c 범위를 고쳤다(`derivative_unit16_generators_p1.dart`).
- 표기·품질 수정: 새 `derivative_text_tidy.dart`를 생성 문항과 고정 풀에 공통 적용했다.
  - 부호를 정리한다: `+−`, `−−`, `×−N`.
  - `x−(3)` 같은 괄호, 계수 1, 0항을 지운다.
  - 조사(이/가, 을/를, 은/는, 이라는/라는)를 숫자 받침에 맞춘다.
  - 「해당 없음 n」 채움 보기는 정수 변형으로 바꾸고, 못 바꾸면 버린다.
  - 보기가 겹치거나 분모가 36을 넘는 문항도 버린다.
- 생성기 개별 수정:
  - d06 상수항이 빠지던 것
  - 합성 `f(u)` 표기
  - 구간함수 발문과 오른쪽 식
  - 절댓값 마지막 모드
  - 평균값 부등식 분수
  - 변화율 분수 분모 12 이하
  - `d17_quadrant_condition` 재작성
  - 제곱 조건 문구
  - d19 해설 `a2` 오타
- 독립 검산 테스트 `test/derivative_answer_check_p1_test.dart`를 추가했다. 테스트 안에 자체 다항식 파서와 Sturm 근 개수 계산을 두고 여러 시드로 정답을 다시 계산한다.

### 22·23단원 반영 범위

- `H-DER-20` 미분22 (미분 기본 통합 모의): 부록 A대로 유형은 단원 묶음 14개 `src_u01`~`src_u14`이다. Word 24문항은 5지선다 고정 풀 `m20-1`~`m20-24`로 옮겼다.
- `H-DER-21` 미분23 (미분 심화 통합 모의) [심화]: 묶음 7개 `src_u15`~`src_u19`, `src_adv_u11`, `src_adv_u13`이다. Word 15문항은 고정 풀 `m21-1`~`m21-15`이다.
- 모의 전용 생성기는 두지 않았다. 원천 유형 하나를 골라 생성한 뒤 유형 ID만 묶음 id로 바꾼다(`_mockFrom`).
- 안내 쪽은 대화 1개다. 첫 줄 요약에 출제 범위와 해금 조건을 적었다.
- 지도는 `implemented: true`이고 번호는 22·23이다. `sGradeSeconds`(20.0·22.0)와 `highCourseScope`(high2)는 바꾸지 않았다.

### 검증 결과

- 아래 13개 파일을 `flutter test`로 돌려 382개 모두 통과했다.
  - `derivative_mock_quality_p1`, `derivative_answer_check_p1`, `derivative_unlock`, `derivative_map_order`, `derivative_diversity_p1`
  - `high_calculus_derivative_examples`, `high_calculus_derivative`, `high_calculus_continuity`, `high_calculus_theory_dual`
  - `high_calculus_rate_graph`, `high_calculus_scope`, `high_calculus_generator_tone`, `high_calculus_theory_tone`
- 변경 파일 대상 `flutter analyze`는 문제 0건이다. 프로젝트 전체도 error 0건이다.
- sympy로 별도 검산했다. 2,197건 불일치 0건이다.

### 백업과 남은 확인

- 수정한 기존 파일은 같은 위치의 `.bak_20261116calc`로 백업했다. 문서 4개도 같은 이름으로 백업했다.
- 남은 확인:
  - 모의 `sGradeSeconds` 실측
  - `highCourseScope` 결정
  - 신 12·13 유형을 모의 묶음에 넣을지(부록 A는 넣지 않음)
  - 실기기 줄바꿈 검수

## P2 진행 기록 2026-11-16 (정답 크기 정리)

- 사용자 피드백 「2916은 너무 크다」를 반영했다. 생성 문항의 발문과 정답에 나오는 정수는 100 이하로 맞췄다.
  - 공통 거름: `DerivativeTextTidy.hasLargeNumber`를 `DerivativeGeneratorsP1.generate`에서 쓴다. 오답 보기는 검사하지 않는다.
  - 범위 축소는 아래 유형에 했다.
    - `d17_square_cond`: x=±1, 극값 ±2~±10이라 f(r)²≤100
    - `d11_monotone_cond`·`d11_no_extremum`: 경계 ±3~±30
    - `d13_application`: 담장 울타리 추가, 넓이 ≤100. 상자 부피가 100을 넘으면 자르는 길이와 밑면 한 변을 묻는다.
    - `d08_power_form`·`d08_power_product`·`d08_limit_identity`: 계수와 지수를 줄였다.
- 검사: `test/derivative_answer_check_p1_test.dart`에 「발문과 정답의 수는 절댓값 100 이하」를 추가했다. 모든 유형(모의 묶음 포함)을 40시드로 돌리며, 유형별 예외는 없다.
- Word 고정 문항은 바꾸지 않았다. 100을 넘는 수가 있는 문항은 2개다.
  - 미분6 `d06_many_factors` 고정 문항 f(x)=(x+1)(x−2)(x−5)(x−6)(x−7): 정답 −180, 오답 보기 −360
  - 미분8 `d08_power_product` 고정 문항 f(x)=(x²+1)⁵(x−2)³: 정답 −64, 오답 보기 −256
- 백업은 `.bak_20261116calc2`로 했다.
