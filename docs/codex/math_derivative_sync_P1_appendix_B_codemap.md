# 부록 B — 기존 미분 앱 코드 구조와 연결 지점 · math_derivative_sync_P1

조사: 2026-11-10 Asia/Seoul. PC 프로젝트 `C:\Users\janghwi\StudioProjects\morpheusmath`에서 **읽기 전용**으로 확인했다(파일 수정 없음). 줄 번호는 조사 시점 기준이니 착수 전에 `Select-String`으로 다시 확인한다. 경로는 `lib\features\math_training` 기준 상대 경로다(따로 적은 것 제외).
개정: 2026-11-10 밤 (Asia/Seoul) — B-7에 이미 구현된 삼차·사차 그래프 연구소 경로와 단원 화면 연결 지침을 추가. 이 개정에서 앱 코드는 바꾸지 않았다.
개정: 2026-11-12 (Asia/Seoul) — 삼차·사차 Word는 기준 폴더에 배치 완료(신 12·13). 연구소 연결은 레벨 ID 확정·이식 때 한다. 이 개정에서 앱 코드는 바꾸지 않았다.

## B-1. 레벨 정의와 지도 위치

| 항목 | 위치 | 현재 상태 |
|---|---|---|
| 미분 레벨 정의 | `data\high_calculus_levels.dart` 366~568줄 | `_calc(id:'H-DER-01' …)` 21개(H-DER-01~19 + `H-DER-06-H3`, `H-DER-07-H3`). `category: OperationCategory.derivative`, 기본 `highCourseScope: high2` |
| 미분 지도 순서 | 같은 파일 `_orderHighCalculusLevels` 안 `derivativeOrder` (84~104줄) | `01,02,03,17,18,04,05,06,07,08,13,14,09,19,10,15,16,11,12,06-H3,07-H3` |
| 번호 매김 | 같은 파일 `_renumberHighCalculusLevel` (41~63줄) | `levelNumber`를 순서대로 1,2,3… 다시 매긴다. **`isAdvanced`·`advancedOf`·`kind`를 복사하지 않는다(함정).** 이 함수를 그대로 두고 심화 칸을 만들면 심화 표시가 사라진다 |
| 탭에 합치는 곳 | `data\skill_levels.dart` 62줄 `...highCalculusSkillLevels` | 미적분 탭: 극한 → 연속 → 미분 → 적분 |
| 해금 계산 | `domain\math_level_progression.dart` `isMathLevelUnlocked` | 심화(`isAdvanced`)는 `advancedOf` 부모 클리어 시 열리고, 기본 칸은 앞쪽 *기본·구현* 칸만 본다 |
| 클리어 판정 | `presentation\skill_tree\skill_tree_map.dart` `_mathLevelCleared` | `bestScores[levelId] != null` (기록이 있으면 클리어) |
| 심화 표시 | 같은 파일 741줄 | `Lv{levelNumber} 심화` |
| 완료율 | `domain\math_completion_rate.dart` | `implemented && !isAdvanced`만 기본 완료율 분모 |
| 레벨 모델 | `domain\grading_calculator.dart` `SkillLevelDefinition` | `isAdvanced`, `advancedOf`, `kind`(normal/exam/mock), 생성자 assert `isAdvanced == (advancedOf != null)` |
| 대결 범위 | `features\duel\data\duel_stage_trees.dart` 72~74줄 | `DuelMathScope.basic => !isAdvanced` 등. 미분 칸을 심화로 바꾸면 대결 '기본'에서 빠진다(보고만) |
| 진도 트리 | `domain\curriculum_progress_tree.dart` 120~123줄 | `highCourseScope == scope`(또는 null이면 high2)로 고2·고3 갈래 분류 |
| 미적분 탭 패널 | `presentation\skill_tree\skill_tree_tab_panel.dart` 255줄 | 미적분 전용 분기 있음. 재배열 뒤 화면 확인 |
| 교육과정 배치 | `domain\curriculum_placement.dart` 488~503줄 | `H-DER-06-H3`·`H-DER-07-H3`·`H-DER-19`를 '미적분Ⅰ · 미분 · 고3 확장', 나머지는 '미적분Ⅰ · 미분' |
| 학습지 내보내기 정책 | `services\math_worksheet_export_policy.dart` 11·31줄 | `H-DER-*` 접두사 판정 |

기존 `highCourseScope`: `H-DER-06`(몫) high2, `H-DER-07`(합성) high2, `H-DER-19`(변화율 비교 심화) **high3**, `06-H3`·`07-H3` high3, 나머지 high2(`_calc` 기본값).

## B-2. 문항 생성

| 항목 | 위치 | 현재 상태 |
|---|---|---|
| 상위 라우팅 | `data\math_problem_generator.dart` 312~317줄 | `H-LIM-`·`H-CONT-`·`H-DER-`·`H-INT-`를 `_highCalculus.generate(levelId, count)`로 보낸다. **`typeId`를 넘기지 않는다.** |
| 전역 후처리(함정) | 같은 파일 `generate` 200~224줄 | 함수 23·24·25는 `_generateRaw` 결과를 그대로 반환한다. **그 밖의 모든 레벨은 `_shuffleMultipleChoiceAnswers`와 `HighGeometryExplanation.applyWhereAppropriate`를 거쳐** 정답 슬롯 규칙이 깨지고 해설이 바뀐다. 미분 칸을 이식하면 이 예외 목록에 추가해야 한다 |
| 미분 생성기 | `data\high_calculus_problem_generator.dart` (11,157줄) 103~123줄 | 고3 확장은 ID로 먼저 분기, 그 뒤 `levelId.startsWith('H-DER-')` → `int.tryParse(levelId.substring(…))` → `switch (n)`으로 `_der1At`, `_pickDerivativeFindBank`, … `_der19RateCompareStatementsAt` 호출. **ID를 문자열로 파싱한다**(함수 지침서 §0-6 위반 방식). 새 코드에서 쓰지 않는다 |
| 개별 생성 함수 | 같은 파일 6405~8700줄 `_der1At … _der19RateCompareStatementsAt`, 7383줄 해설 도우미, 11135줄 H-DER-17 문항 유형 | 인덱스 기반 `List.generate(count, (i) => _derNAt(i))`. 시드 `_derSeed(level, index)=3000+level*10007+index*97`. 인덱스가 시드에 묶여 있어 회차 간 문항이 반복될 가능성이 큼(실측 안 함) |
| 도함수 구하기 은행 | `data\high_calculus_derivative_find_bank.dart` (1,416줄) | `der02·der04·der05·der06·der06High3·der07·der07High3`. `_pickDerivativeFindBank`(생성기 6411줄)가 종류(concept/compute/eval/reverse)를 순환하며 비복원 추출 |
| 그래프 도식 | `presentation\quiz\widgets\geometry_diagram_panel.dart` 10539줄 | H-DER-10 극대·극소 참고 그래프. H-DER-17 예제 그래프는 `quiz_screen.dart` 4063·8503줄 |
| 문제 모델 | `domain\math_problem.dart` | `MathProblem(question, answer, explanation, …, functionExtras, geometryExtras, practiceTypeId)`. 유형 id는 `practiceTypeId`로 싣는다 |
| 수식 표기 | `core\widgets\math_expression_display.dart` / `box_aware_math_text.dart` | 평문 마크업을 조판한다. 위첨자 `x^2`·`x^{n+1}`, 극한 `lim_{h→0}`, 분수 `(분자)/(분모)`(정규식), 루트 `√(…)`는 가로선 포함 조판. 표기 회귀 테스트 `test\math_caret_superscript_test.dart` 가 있다 |

## B-3. 개념 화면(이론)

| 항목 | 위치 | 현재 상태 |
|---|---|---|
| 미분 개념 | `data\high_calculus_derivative_theory_pages.dart` (3,040줄) | `hasTheory`(21줄)는 `n>=1 && n<=19`, `pagesFor`/`_basePagesFor`(31~66줄)는 `int.tryParse` + `switch(n)`. 제목 `titleFor`는 '미분N ? …(개념 정리)' 형식이고 번호가 구판 ID 번호다. 예제 쪽 `_examplePages(levelId)`(1503줄)는 ID별 `_examplesHDERnn()` |
| 쪽 형식 | `domain\dual_pane_text.dart`, `domain\theory_mc_page.dart`, `domain\theory_chat_page.dart` | 기존 미분은 `DualPaneText.encode(left, right)`(좌우 분할)와 `TheoryMcPage.encode(badge, stem, options, correctIndex, left, right)`. **`TheoryChatPage`(학생 왼쪽 말풍선·선생님 오른쪽 말풍선, 기억할 것 `key`, 이유 `why`, 그림 `figure`)가 Word 대화와 1:1로 맞는다** |
| 개념 문제 | `presentation\quiz\quiz_screen.dart` `_buildTheoryMcPage`(9921줄), PageView `itemBuilder`(10555~10575줄) | `TheoryMcPage`는 PageView의 *한 쪽*으로 그려진다. `_blockTheoryAdvance()`는 항상 false(오답이어도 다음으로 넘어감) |
| 제목 | `quiz_screen.dart` 9685~9688줄 | `HighCalculusDerivativeTheoryPages.titleFor(levelId) ?? '미분 ? 개념 정리'` |
| 도해 | `CalculusTheoryDiagrams.extrasFor(ref)` | 개념 도해 이름으로 그리는 방식 |

참고: 조사한 콘솔 출력에서 이 저장소 일부 파일의 한글이 `?`나 깨진 글자로 보인 곳이 있다(출력 인코딩 때문일 가능성이 크다). 읽을 때는 `-Encoding UTF8`을 쓰고, 저장은 UTF-8(BOM 없음)로 한다. 기존 줄에 실제 `?` 문자가 박혀 있는지(과거 깨짐) 확인되면 보고하고 새 코드에 옮기지 않는다.

## B-4. 유형 선택·해금(함수 23의 검증된 구현)

| 항목 | 위치 | 내용 |
|---|---|---|
| 유형 목록·해금 | `domain\function_definition_practice.dart` (145줄) | `FunctionDefinitionType{id, labelKo}`, `FunctionTypeScore{correct,total,passed}`, `FunctionDefinitionPractice`: `perTypeCount=10`, `passCorrect=9`, `sessionCount=20`, `sessionMin=10`, `sessionMax=40`, `sessionStep=5`, `isFullSelection`, **`recordsLevelUnlock({typeId, questionCount, grade})`**(typeId 비어야 하고 count≥20이고 A/S), `countsForGate`, `parseTypeIds`, `roundPassed`(total==10 && correct≥9), `allPassed` |
| 선택 시트 | `presentation\quiz\widgets\function_definition_type_sheet.dart` (328줄) | `FunctionDefinitionTypeSheet({scores, types, drillSourceIds, groupLabel, perTypeCount, passCorrect, drillNote, fixedSessionCount, sessionMin, sessionMax, initialSessionCount, unlockHint})`. −/+ 스테퍼(키 `fn23-count-down`·`fn23-count-up`·`fn23-count-label`), 전체 선택(`fn23-select-all`), 시작(`fn23-start`), 유형 칸 `fn23-type-{id}`. `_subtitle`은 '아직 없음' 또는 '최근 c/t · 통과/다시 풀기'. 반환 `FunctionTypeSelection{typeIds, count}` |
| 통과 기록 저장 | `data\function_definition_progress.dart` | 레벨 ID를 키로 `{typeId: {correct,total,passed}}`를 SharedPreferences에 저장(`StorageKeys.mathTypeRounds`). 레벨에 무관하게 쓸 수 있다 |
| 문항 은행 | `data\function_definition_bank.dart` (1,758줄) | `round({count, typeId, random})`: 유형 큐(전체는 유형을 고르게·한 유형은 묻는 방식 분산) → 유형마다 고정 풀(`_items`) + 생성기 16개를 섞어 stem 중복·묻는 방식 중복을 피해 뽑고 → `arrange`로 정답 슬롯 배치(`_answerSlots`: 개수 차≤1·3연속 금지·2연속≤2곳·주기 금지) |
| 생성기 | `data\function_definition_generators.dart` (1,460줄) | `supportedTypeIds`, `generate({typeId,count,random})`(stem 정규화 키로 중복 제거), `askModeOf`(숫자·집합·괄호를 지운 발문 = 묻는 방식), 유형별 `_one` 분기 |
| 테스트 | `test\function_definition_diversity_test.dart` (296줄), `test\function_definition_unlock_test.dart` (81줄) | 정답 슬롯 규칙, 한 회차 stem 중복 0, 유형별 고유 stem ≥30, 그래프 모양 포함, Word 수치 스냅샷, 안내문 금지, 기본 20·10~40·유형 분산 테스트. 해금: 20문항 A·S 가능, 15·19문항 불가, 유형 선택(`'def'`, `'def,graph,expr'`) 불가, B 불가 |
| 호출 지점 | `data\high_function_problem_generator.dart` 200줄 | `FunctionDefinitionBank.round(count, typeId, random: _random)` |
| 화면 연결 | `presentation\quiz\quiz_screen.dart` | 3805줄 `_usesFunctionTypeSheet(levelId)`(레벨 3개 하드코딩) · 3892줄 `_openFunctionDefinitionPicker`(시트 띄우고 `_startTheoryProblems(typeId, roundCount)`) · 3965줄 `_openTypeFocusPicker` · 10401·10485줄(개념 화면의 '유형' 버튼과 '연산시작' 버튼이 시트를 호출) · 1410~1425줄(결과 처리: 통과 기록 저장 + `recordLevelScore`) · 3836줄 `_typeTallies`의 `countsForGate` 선택 |
| 시트 문구 | `quiz_screen.dart` 3947줄 부근 | 함수 23: `unlockHint: '전체 풀이에서 20문항 이상 A 또는 S 등급을 받으면 다음 칸이 열려.'` |

시트 문구와 `_subtitle`은 반말이다. 이 파일들은 함수 단원과 공용이다.

## B-5. 기존 미분 테스트(이식 때 영향받는 것)

`test\` 아래에서 `H-DER`를 직접 쓰는 파일:

`curriculum_placement_test.dart`, `export_all_theory_dump_test.dart`, `high_calculus_continuity_test.dart`, `high_calculus_derivative_examples_test.dart`, `high_calculus_derivative_test.dart`, `high_calculus_generator_tone_test.dart`, `high_calculus_notation_regression_test.dart`, `high_calculus_rate_graph_test.dart`, `high_calculus_scope_test.dart`, `high_calculus_theory_dual_test.dart`, `high_calculus_theory_tone_test.dart`, `high_calculus_wrong_answer_regression_test.dart`, `high_der_find_bank_test.dart`, `math_caret_superscript_test.dart`.

이 테스트들은 *구판 문항·개념·번호*를 단언한다. 단원 하나를 새 구조로 바꿀 때 그 단원을 단언하는 테스트를 같은 단계에서 새 구조에 맞게 고친다. 삭제는 하지 않는다(필요하면 보고).

## B-6. 이식 시 반드시 알아야 할 함정 요약

1. `_renumberHighCalculusLevel`이 `isAdvanced`·`advancedOf`·`kind`를 버린다.
2. `MathProblemGenerator.generate`가 함수 23·24·25 외에는 정답 칸을 다시 섞는다.
3. 미분 라우팅이 `typeId`를 넘기지 않는다(312~317줄).
4. 미분 생성·개념 분기가 레벨 ID를 `int.tryParse`로 파싱하고, `n>19`이면 빈 목록이다(`H-DER-20`, `H-DER-21`을 그대로 추가하면 문제 0개).
5. 인덱스 기반 `_derNAt(i)`는 시드가 인덱스에 묶여 회차 다양성이 보장되지 않는다(실측 전).
6. 시트의 `unlockHint` 기본 문구는 '유형 전부 통과' 방식이다. 미분은 반드시 `unlockHint`를 넘긴다.
7. `quiz_screen.dart`의 결과 처리(1410줄 부근)는 `_usesFunctionTypeSheet`가 true인 레벨에서 `allPassed`(함수 24·25) 또는 `recordsLevelUnlock`(함수 23)으로 해금을 가른다. 미분은 `recordsLevelUnlock` 방식만 쓴다.
8. 구판 `high_calculus_derivative_find_bank.dart`의 항목에는 구판 어휘('높이' 등)와 4지선다·반말이 있을 수 있다. 재사용 전에 본문 §4 규칙 통과를 확인한다.

## B-7. 그래프 연구소 (이미 구현됨 — 단원 이식 때 연결만)

삼차·사차 연구소 기능은 2026-11-10에 앱에 들어가 있다. 상세 기록: `docs\codex\worklog_graph_lab_derivative_20261110.md`. 이식 단계에서 **새로 만들지 않고 연결만** 한다(본문 §5-5). 삼차·사차 Word는 2026-11-12에 기준 폴더(신 12·13)로 **배치 완료**됐다. 연결은 레벨 ID 확정 뒤 그 단원을 이식하는 단계에서 한다.

| 항목 | 위치 |
|---|---|
| 경로 상수 | `lib\core\router\app_router.dart` — `AppRoutes.mathGraphLabCubic` = `/math-graph-lab/cubic`, `mathGraphLabQuartic` = `/math-graph-lab/quartic`, 허브 `/math-graph-lab` |
| 허브 카드 | `presentation\graph_lab\graph_lab_hub_screen.dart` (삼차·사차 카드가 위 경로로 연결) |
| 탐구 화면 | `presentation\graph_lab\function_graph_lab_screen.dart` — 계수 직접 입력, **도함수 추가**로 y=f′(x) 겹쳐 표시 |
| 계수 입력 | `presentation\graph_lab\widgets\polynomial_coefficient_inputs.dart` |
| 모델 | `domain\graph_lab_models.dart` (`GraphLabKind.cubic`·`quartic`) |

단원 화면(개념 쪽 또는 유형 시트 근처)에 연구소 바로가기 칩을 둘 때는 위 경로 상수를 쓴다. 연구소 기능 코드와 다른 과목 실험소는 건드리지 않는다.
