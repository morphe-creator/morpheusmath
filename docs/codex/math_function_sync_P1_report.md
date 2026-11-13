# 함수 단원 개정 동기화 작업 보고서

작성일: 2026-11-04 KST

## 범위

- 기준 지시서: `docs/codex/math_function_sync_P1.md`
- 기준 콘텐츠: `docs/math/revised/개정_H-FN-*.docx`
- 제외 항목: 지시서 1절의 이번 범위 밖 항목 및 첨부된 `int2.zip`

## 사전 점검

- `SkillLevelDefinition`에는 `isAdvanced`, `advancedOf`, `kind`가 없었다.
- 함수 개념 페이지와 교과 위치 조회는 `H-FN-23-1` 같은 심화 ID를 숫자로 변환하려 해 정상 조회할 수 없는 구조였다.
- 함수 문제 생성기가 모르는 `H-FN-*` ID는 중등 공용 생성 경로로 떨어질 수 있었다.
- 수학 트리 잠금은 직전 구현 칸을 그대로 선수로 삼아, 심화 칸을 끼우면 다음 기본 칸이 막힐 구조였다.
- 대결실에는 기본·심화·혼합 범위 구분이 없었다.

## P1-A1 모델 필드

상태: 적용 및 검증 완료

- `SkillLevelKind { normal, exam, mock }`를 추가했다.
- `SkillLevelDefinition`에 `isAdvanced`, `advancedOf`, `kind`를 기본값과 함께 추가했다.
- `isAdvanced == (advancedOf != null)` 규칙을 생성자 assertion으로 고정했다.
- `_highFn` 헬퍼가 세 필드와 `implemented`를 전달하도록 확장했다.

수정 파일:

- `lib/features/math_training/domain/grading_calculator.dart`
- `lib/features/math_training/data/high_function_levels.dart`

백업:

- `lib/features/math_training/domain/grading_calculator.dart.bak_20261104a`
- `lib/features/math_training/data/high_function_levels.dart.bak_20261104a`

검증:

- `flutter test test/high_function_tree_test.dart`: 19개 통과
- `flutter analyze`: 오류 0, 기존 경고·정보 998건

## P1-A7 ID 안전화

상태: 적용 및 검증 완료

- 심화 ID 개념 페이지는 숫자로 파싱하기 전에 명시 ID 맵을 조회한다.
- 유형별 예제 제목 조회에서 누락 키가 크래시를 내지 않게 했다.
- 교과 위치는 `advancedOf` 부모의 위치를 상속한다.
- 모르는 `H-FN-*` ID는 중등 공용 생성기로 폴백하지 않고 빈 결과를 반환한다.
- 함수 일반 정리·정답 위치 균형 대상 집합에 심화 9개 ID를 등록했다.
- S등급 예시 내보내기의 시리즈 묶음을 `advancedOf` 명시 필드 기준으로 바꿨다.
- 이론 보수 도구 2개의 ID 보호 정규식이 `H-FN-23-1` 형태를 보호하도록 확장됐다. 해당 도구는 이번 작업에서 실행하지 않았다.

수정 파일 및 백업:

- `lib/features/math_training/data/high_function_theory_pages.dart` → `.bak_20261104a`
- `lib/features/math_training/domain/curriculum_placement.dart` → `.bak_20261104a`
- `lib/features/math_training/data/math_problem_generator.dart` → `.bak_20261104a`
- `lib/features/math_training/data/high_function_problem_generator.dart` → `.bak_20261104a`
- `test/export_s_time_examples_test.dart` → `.bak_20261104a`
- `tool/rewrite_theory_level_labels.dart` → `.bak_20261104a`
- `tool/redual_and_notation_phase2.dart` → `.bak_20261104a`

검증:

- `flutter test test/high_function_id_safety_test.dart`: 1개 통과
- `flutter test test/high_function_advanced_ids_test.dart`: 3개 통과
- `flutter test test/export_s_time_examples_test.dart`: 1개 통과. 생성 파일은 백업 원본으로 복원했다.

## P1-A2 레벨 등록

상태: 구조 등록 완료, 콘텐츠 동기화 전이므로 심화 9칸은 비활성

- 기존 기본 51칸의 ID·순서·번호는 유지했다.
- 함수 일반 행에 심화 8칸과 H-FN-53을 지정 순서로 추가했다.
- 이름, `advancedOf`, 부모와 같은 `levelNumber`, H-FN-53의 `kind: exam`을 반영했다.
- `sTime`은 열린 항목이므로 임의 가산하지 않고 부모값을 그대로 사용했다.
- Word 개념·문항 반영이 끝나기 전까지 모두 `implemented:false`다.

## P1-A3 잠금과 직접 해금 비용

상태: 적용 및 검증 완료

- 실제 UI와 테스트가 함께 쓰는 `isMathLevelUnlocked` 순수 함수를 추가했다.
- 기본 칸은 미구현·심화 칸을 건너뛰고 직전 기본 칸만 선수로 본다.
- 심화 칸은 `advancedOf` 부모를 선수로 본다.
- H-FN-27-1은 H-FN-26과 H-FN-27을 모두 요구한다.
- 평면 함수 레인에서 H-FN-01은 H-FN-53이 아니라 H-FN-30의 완료 여부를 따른다.
- 직접 해금 비용 계산의 콘텐츠 수에서는 심화를 제외해 기존 가격을 유지했다.

수정 파일 및 백업:

- `lib/features/math_training/presentation/skill_tree/skill_tree_map.dart` → `.bak_20261104a`
- 신규 `lib/features/math_training/domain/math_level_progression.dart`
- 신규 `test/high_function_advanced_unlock_test.dart`

검증:

- `flutter test test/high_function_advanced_unlock_test.dart`: 4개 통과
- `flutter test test/content_progression_direct_unlock_test.dart`: 2개 통과

## P1-A4 라벨

상태: 적용

- 심화 노드는 ID를 파싱하지 않고 데이터 필드로 `LvN 심화`를 표시한다.
- 제목의 `[심화]`는 상세 제목에 남고 노드 라벨과 역할을 분리했다.

## P1-A5 완료율

상태: 계산 함수 적용, 표시 위치는 열린 항목

- `completionAll`은 구현된 심화 칸을 포함한다.
- `completionBasic`은 구현된 기본 칸만 계산한다.
- 현재 함수 트리 전용 완료율 표시 위치가 확정되지 않아 새 UI는 만들지 않았다.

신규 파일:

- `lib/features/math_training/domain/math_completion_rate.dart`
- `test/math_completion_rate_test.dart`

검증:

- `flutter test test/math_completion_rate_test.dart`: 2개 통과

## P1-A6 대결실 범위

상태: 적용 및 검증 완료

- `DuelMathScope { basic, advanced, mixed }`를 추가했고 기본값은 `basic`이다.
- 모든 범위에서 `highRationalDuelHoldIds` 제외 규칙을 유지한다.
- 수학 과목을 선택했을 때만 기본·심화·혼합 칩이 나타난다.
- 범위를 바꾸면 트리를 다시 불러오고 기존 선택을 초기화한다.

수정 파일 및 백업:

- `lib/features/duel/data/duel_stage_trees.dart` → `.bak_20261104a`
- `lib/features/duel/presentation/duel_create_screen.dart` → `.bak_20261104a`
- 신규 `test/duel_math_scope_test.dart`

검증:

- `flutter test test/duel_math_scope_test.dart`: 1개 통과
- `flutter test test/duel_question_factory_test.dart`: 31개 통과

## P1-B Word 원문 구조 점검

상태: 17개 원문 구조 확인 완료, 앱 콘텐츠 이식은 다음 단계

- 기준 Word 17개에서 개념 제목, B 유형, B 문항 수, 정답·해설 수, 풀이 전략 수를 직접 읽었다.
- H-FN-23은 개념 4개, B 유형 3개, B 문항·해설 각 12개이며 풀이 전략 장은 실제로 없다.
- H-FN-24와 H-FN-25는 각각 개념 4개, B 유형 4개, B 문항·해설 각 16개다.
- H-FN-26~29와 심화 8칸은 각 원고에 B 문항·해설 12개가 있다.
- H-FN-30은 파일 크기는 작지만 개념 3개, B 유형 3개, B 문항·해설 각 12개, 풀이 전략 2개가 있어 구조상 누락본은 아니다.
- H-FN-53은 개념 3개, B 유형 3개, B 문항·해설 각 12개, 풀이 전략 2개다.
- Word의 수식은 OMML 노드를 포함해 읽어야 하며, 일반 텍스트 노드만 읽으면 지수·분수·함수 기호가 누락되는 것을 확인했다. P1-B 이식에서는 OMML 포함 원문을 기준으로 해야 한다.
- 지시서 순서에 따라 다음 적용 대상은 H-FN-23이며, Word의 불연속 함수 규칙과 이차 조각의 23-1 이동을 먼저 대조한다.

## 최종 정적 분석 현황

- `flutter analyze --no-pub`: 오류 0
- 기존 경고·정보: 998건. 이번 수정으로 새 오류는 생기지 않았다.

## 열린 항목

- 지시서 10절의 결정 미확정 항목은 임의로 확정하지 않는다.
- H-FN-30 Word 원고의 분량이 다른 원고보다 작아 P1-B 반영 전에 완전성을 별도로 확인한다.
- 완료율을 어느 화면에 나란히 표시할지는 확정되지 않았다. 계산 함수와 테스트만 반영했다.
- 숙제 선택 화면의 기본·심화 필터는 이번 단계에서 추가하지 않았다.
