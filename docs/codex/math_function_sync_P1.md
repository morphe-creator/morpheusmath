# 함수 단원(H-FN) 개정 동기화 지시서 — math_function_sync_P1

작성: 2026-11-04 (Asia/Seoul, KST) / 대상: Codex / 프로젝트: `C:\Users\janghwi\StudioProjects\morpheusmath`
이 문서는 **지시서**다. 작성 시점에 코드는 한 줄도 바뀌지 않았다(읽기 전용 조사 결과를 담았다).

---

## 0. 작업 규칙 (먼저 읽을 것)

1. **Word가 기준(canonical)이다.** `docs\math\revised\개정_H-FN-*.docx`가 문항·정답·해설·개념 문장의 원본이다. PDF는 보조, 설계 md는 구조/결정 참고용이다. 충돌하면 Word > 이 문서 > 설계 md 순으로 따른다.
2. **수정 전 백업:** 고치는 모든 파일은 같은 폴더에 `파일명.bak_YYYYMMDDx`로 먼저 복사한다. `x`는 그날 **아직 안 쓴 다음 글자**다(작업 시점에 `Get-ChildItem 파일명.bak_YYYYMMDD*`로 확인). 참고: 이미 있는 백업 — `high_function_theory_pages.dart.bak_20261103a`(및 20261101a/b…), `high_function_problem_generator.dart.bak_20261103a`, `high_function_levels.dart.bak_20261023a`·`bak_20261101a`. 백업 파일은 삭제·수정하지 않는다.
3. **테스트:** `flutter test <파일 하나>`를 **한 파일씩** 돌린다. `dart test`는 쓰지 않는다. 폴더 통째/여러 파일 한 번에 실행 금지. 코드를 고친 뒤에는 `flutter analyze`(에러 0 확인)를 돌린다.
4. **import는 실제로 존재하는 파일만.** 새 파일을 만들면 만든 뒤에 import 한다. 존재 여부를 `Test-Path`/`rg`로 확인한다.
5. **하지 말 것:** git 명령, 서버/배포, 파일 삭제, `ColorBurst`/`colorburstV2` 접근, `secrets\`·`key.properties` 열기. UTF-8(BOM 없음)으로 저장한다.
6. **ID는 문자열로 파싱하지 않는다.** 새 코드에서 `substring`/`split`/`int.tryParse`/정규식으로 `H-FN-…`의 번호·부모를 뽑아내지 말고, `SkillLevelDefinition`의 명시 필드(§3)를 쓴다. (테스트에서 ID 형태를 검증하는 것은 허용.)
7. **기존 ID는 절대 바꾸지 않는다. 추가만 한다.** 저장된 점수/숙제/대결 기록이 모두 `levelId` 문자열 키다.
8. 단계마다 끝내고 결과(수정 파일·백업 이름·실행한 테스트·analyze 결과)를 `docs\codex\math_function_sync_P1_report.md`에 누적 기록한다(새 파일).
9. 확신 없는 항목은 §10(열린 항목)에 적고 **임의로 정하지 말고** 보고한다.

### 0-1. 자료 위치
- Word/PDF: `docs\math\revised\` (함수 단원 17개, 아래 §6 표). 백업 `*.bak_20261103b..i`는 건드리지 않는다.
- 설계 md 최신본은 **작업 상자(box) `/workspace/mathreview/함수_유리함수_개정설계.md`** 이다. 노트북의 `docs\math\revised\함수_유리함수_개정설계.md`(79720 B)는 box의 `bak_20261103h`와 같아 **H-FN-23/23-1 재점검 부록이 빠진 구판**이다. 이 문서의 §2·§3에 필요한 결정을 모두 옮겨 놓았으므로 구판 md는 참고만 한다. (부모 에이전트가 최신본을 노트북으로 복사해 둘 것 — §10 참조)

---

## 1. 범위와 단계

| 단계 | 내용 |
|---|---|
| **P1-A 인프라** | 심화 플래그 필드, ID-파싱 가정 제거, 잠금(심화가 기본을 막지 않음), 라벨/이름, 완료율(전체·기본 분리), 대결실 필터(기본/심화/혼합), 테스트 |
| **P1-B 내용 동기화** | 함수 일반 트랙 23~30 기본 8칸 갱신 + 심화 8칸 + H-FN-53 신규(Word 존재분) |
| **이번 범위 밖** | 유리함수/무리함수 심화(03-1 … 22-1), H-FN-52·54·73, 풀이 전략 전용 화면, 문제 풀 파라미터화(60문항 풀), H-FN-12 무리식의 뜻, M-ABS-01 — §9/§10에 목록만 둔다 |

---

## 2. 확정된 결정 (사용자)

1. 함수 단원은 **기본 칸**과 **[심화] 칸**으로 나눈다. **기본만으로 끝까지 갈 수 있어야** 한다. 심화는 선택이며 **다음 기본 단원을 절대 막지 않는다**.
2. 심화 칸 ID = **부모 기본 ID + `-n`** (예: `H-FN-23-1`, `H-FN-24-1`, `H-FN-24-2`, `H-FN-25-1`, `H-FN-25-2`). 임시 번호 55~73은 폐기(대체).
3. 이름에 접미사 **` [심화]`** + 데이터 플래그(`isAdvanced`)를 둔다. 대결실이 기본/심화/혼합을 걸러낼 수 있어야 한다.
4. **완료율에는 심화도 포함**하고, **기본 완료율을 따로** 보여 준다.
5. **통합 모의 = 기본(H-FN-54) + 별도 심화 모의.** 4점 초반 내용은 심화 칸에만 둔다.
6. **함수의 정의 규칙**: 정의역의 어떤 x에 y가 없거나, 한 x에 y가 2개 이상일 때만 함수가 아니다. **불연속(점프)이어도 함수**다. 이차 조각 문항은 23-1로 옮긴다.
7. 해설은 앞 단원을 **이름으로** 참조한다(“함수의 정의에서”, “일대일함수에서는”). **내부 코드(H-FN-xx)를 해설에 쓰지 않는다.**
8. **개념 화면은 항상 좌우 대화 레이아웃**을 유지한다. **문제 화면에서는 필수가 아닌 인포그래픽을 제거**한다. 수식은 진짜 조판(typeset)으로.
9. 그 외 Word 규칙: 5지선다·정답 위치 균형, 용어는 ‘y값’, 풀이 전략 3장(27-1은 4장) 기준.

---

## 3. ID 계획과 트리

### 3-1. 이번에 추가하는 ID (기존 ID는 변경 없음)

| 새 ID | 이름(앱 titleKo 제안) | 부모(`advancedOf`) | 종류 | Word 파일 |
|---|---|---|---|---|
| H-FN-23-1 | 함수의 정의 [심화] | H-FN-23 | 심화 | 개정_H-FN-23-1_함수의_정의_심화 |
| H-FN-24-1 | 일대일함수와 일차함수의 관계 [심화] | H-FN-24 | 심화 | 개정_H-FN-24-1_일대일함수와_일차함수의_관계_심화 |
| H-FN-24-2 | 일대일함수와 이차함수의 관계 [심화] | H-FN-24 | 심화 | 개정_H-FN-24-2_일대일함수와_이차함수의_관계_심화 |
| H-FN-25-1 | 일대일대응과 일차함수의 관계 [심화] | H-FN-25 | 심화 | 개정_H-FN-25-1_일대일대응과_일차함수의_관계_심화 |
| H-FN-25-2 | 일대일대응과 이차함수의 관계 [심화] | H-FN-25 | 심화 | 개정_H-FN-25-2_일대일대응과_이차함수의_관계_심화 |
| H-FN-27-1 | 상수함수와 항등함수 [심화] | H-FN-27 | 심화 | 개정_H-FN-27-1_상수함수와_항등함수_심화 |
| H-FN-28-1 | 합성함수 [심화] | H-FN-28 | 심화 | 개정_H-FN-28-1_합성함수_심화 |
| H-FN-29-1 | 역함수 [심화] | H-FN-29 | 심화 | 개정_H-FN-29-1_역함수_심화 |
| H-FN-53 | 함수일반 실전(4점 초반) [심화] | H-FN-30 | 심화 실전(`kind: exam`) | 개정_H-FN-53_함수일반_실전_심화 |

→ 함수 일반(`functionGeneral`)은 **8칸 → 17칸**, `highFunctionSkillLevels` 전체는 51 → **60칸**(기본 51 불변 + 심화 9).
- 설계 md 번호 대응(참고): 55→24-1, 56→24-2, 57→25-1, 58→25-2, 59→28-1, 60→29-1, 61→23-1, 62→27-1, 63→03-1, 64→05-1, 65→07-1, 66→08-1, 67→09-1, 68→50-1, 69→13-1, 70→17-1, 71→21-1, 72→22-1. 유리/무리 쪽(03-1 … 22-1)은 이번 범위 밖이지만 **인프라(P1-A)는 그대로 쓸 수 있게** 만든다.

### 3-2. 트리 순서(함수 일반)와 선수 관계
`H-FN-23 → 23-1 → 24 → 24-1 → 24-2 → 25 → 25-1 → 25-2 → 26 → 27 → 27-1 → 28 → 28-1 → 29 → 29-1 → 30 → 53`

| 칸 | 선수(해금 조건) |
|---|---|
| 23-1 | 23 |
| 24-1, 24-2 | 24 |
| 25-1, 25-2 | 25 (권장: 24-1/24-2 — **강제하지 않음**) |
| 27-1 | 26, 27 (전부 기본) |
| 28-1 / 29-1 | 28 / 29 |
| 53 | 30 |
| 기본 칸 | **기본 칸끼리만** 직전 기본 칸 클리어(심화는 선수 사슬에서 제외) |

---

## 4. 읽기 전용 조사 결과 — 현재 코드 구조 (`lib\features\math_training` 기준 상대 경로)

- `data\high_function_levels.dart`(992행): `_highFn(...)` 헬퍼 508행, `highRationalDuelHoldIds` 534행, 함수 일반 8칸 선언 557~625행(이름 ‘함수1 (함수의 정의)’ … ‘함수8 (일반 종합)’, `conceptRevised`는 23/24/25, sTime 10/11/12/10/10/12/13/14). `highFunctionSkillLevels`는 `data\skill_levels.dart:55`에서 `allSkillLevels`로 펼쳐지고, `findSkillLevel`은 같은 파일 82행.
- `domain\grading_calculator.dart`의 `SkillLevelDefinition`에는 **`isAdvanced`/`advancedOf`/`kind` 필드가 없다**(신설 필요).
- `domain\curriculum_progress_tree.dart` ~537~545: ‘함수와 그래프’ 레인은 카테고리 순서대로 레벨을 **하나의 평면 리스트로 이어 붙인다**(함수 일반 → 유리 → 무리 …).
- **잠금(핵심 함정):** `presentation\skill_tree\skill_tree_map.dart:36` `_mathRowUnlocked`(호출 ~1185/1392/1584, 탭 처리 ~71)가 `core\services\content_progression.dart`의 `isUnlockedSkippingInactive`를 쓴다 = “같은 리스트에서 **직전 implemented 칸**을 클리어해야 열림”. 심화 칸을 리스트에 끼우면 **다음 기본 칸이 심화에 막힌다**. 또 레인 리스트에서는 함수 일반의 **마지막 칸(53)이 다음 카테고리 첫 칸(H-FN-01)의 선수**가 되어 버린다. 이 함수는 역사/단어/과학 화면도 공유하므로 **의미를 바꾸지 말고** 선택 인자 또는 수학 전용 함수를 쓴다.
- 표시: 노드 라벨 `skill_tree_map.dart` ~735~739(`Lv${levelNumber}` 형태), 직접 해금 비용 ~100~110(`ContentProgression.directUnlockCost` ← `treeContentCount`).
- **완료율:** 하나의 “완료율 함수”는 없다. 후보 위치: `lib\features\intro\data\player_stats_provider.dart`(allSkillLevels 루프), `lib\features\social\presentation\progress_friends_screen.dart:1826`(allSkillLevels 분모). 완료 판정은 `bestScores[levelId] != null` 계열(`skill_tree_map`의 클리어 판정).
- **대결실:** `lib\features\duel\data\duel_stage_trees.dart` `mathTree`(60행) = `allSkillLevels`에서 implemented이고 `highRationalDuelHoldIds`가 아닌 레벨을 리프(id=레벨 id)로 구성, `_mathFamily` ~121. `duel_create_screen.dart`가 `createRoom(stageIds…)` 호출, 출제는 `duel_question_factory.dart:174` → `duel_math_question_factory.dart` `build(stageId)` → `MathProblemGenerator.generate(stageId)`. 숙제: `lib\features\social\presentation\homework_stage_tree_picker.dart:47`, `assign_homework_sheet.dart`.
- **개념:** `data\high_function_theory_pages.dart`(3429행): `hasTheory/titleFor/pagesFor` 256~290, `exampleTypes` 317, `_exampleHeader` 388(맵 조회 뒤 `!`), `_examplePages` 399, `_titles` 1211, 단원별 `gen23Revised`(1253) `gen24`(1463) `gen25`(1622) `gen26`(1787) `gen27`(1868) `gen28`(1944) `gen29`(2014) `gen30`(2094).
- **연습/출제:** `data\high_function_problem_generator.dart`(7567행): `fnGeneralLevelIds` 140, `generate` 182, `_slotBalancedLevelIds` 264~266, `_one` switch 385~, `_fnDef` 등 ~460~. 23/24/25는 별도 연습 클래스(`domain\function_definition_practice.dart` levelId `'H-FN-23'`, `one_to_one_practice.dart` `'H-FN-24'`, `correspondence_practice.dart` `'H-FN-25'`)와 은행/드릴(`data\function_definition_bank/drill`, `one_to_one_bank/drill`, `correspondence_bank/drill`), UI 훅 `presentation\quiz\quiz_screen.dart`, `presentation\quiz\widgets\function_definition_type_sheet.dart`. 유형당 10문항, 통과 9개(`perTypeCount=10`, `passCorrect=9`).
- 외부 규칙: `firestore.rules`에 levelId 형태 검사 없음(확인: `matches/levelId/H-FN` 패턴 없음). `functions\src`에도 `H-FN` 없음.

---

## 5. ID 형태 가정 점검표 (심화 ID `H-FN-23-1` 등을 넣었을 때 깨지는 곳)

| # | 위치 | 현재 동작 | 심화 ID를 넣으면 | 조치 |
|---|---|---|---|---|
| 1 | `data\high_function_theory_pages.dart` 257~258 `hasTheory`, 264 `titleFor`, 272 `pagesFor` | ID에서 숫자(23~30)를 뽑아 `switch` | `int.tryParse('23-1')` → null/0 → **개념 없음 처리** | ID 문자열 → 페이지 맵을 **먼저** 조회(`_pagesById`), 정수 경로는 기본 칸 전용으로 유지 |
| 2 | 같은 파일 317 `exampleTypes`, 388 `_exampleHeader` | 맵 조회 뒤 `!` | 새 키가 없으면 **null 오류(크래시)** | 새 ID를 맵에 등록하거나 null-safe로. 테스트로 보호 |
| 3 | `domain\curriculum_placement.dart` ~509~511 (`int.tryParse(id.substring(5)) ?? 0`), `_idNum` 126 | 번호로 교과 위치 판정 | 0이 되어 **교과/단원 위치 라벨 누락**(`level_detail_dialog.dart`, `math_homework_catalog.dart` 95/143 등에 영향) | 위치 조회를 `findSkillLevel(id)?.advancedOf ?? id` 기준으로(부모 위치 상속). 숫자 파싱 제거 |
| 4 | `data\math_problem_generator.dart` ~299 (`H-FN-` 분기), 312 (`H-` → `_generateMiddle`), 406 (`generateAsync`) | 접두 분기 후 `HighFunctionProblemGenerator.generate` | `_one`이 모르는 ID면 **null → 빈 리스트**(count×160회 헛시도) → `H-` 폴백으로 **엉뚱한 중등 문제**가 조용히 출제됨 | `_one`에 심화 case 추가, 알 수 없는 H-FN은 **테스트에서 실패**하도록(§8 테스트 f) |
| 5 | `data\high_function_problem_generator.dart` 118 `rationalLevelIds`, 140 `fnGeneralLevelIds`, 264 `_slotBalancedLevelIds`, `_fnTidy` 관련 집합 | **정확 문자열 매칭** | 새 ID가 집합에 없으면 정답 위치 균형/표기 정리 **미적용** | 새 ID를 해당 집합에 추가(53 포함) |
| 6 | `domain\function_definition_practice.dart`, `one_to_one_practice.dart`, `correspondence_practice.dart` (`levelId` 고정) | 23/24/25만 | 심화 칸은 이 클래스에 안 걸림 | 심화는 별도 은행/클래스(또는 일반 경로) — 기존 클래스 `levelId` 불변 |
| 7 | `presentation\skill_tree\skill_tree_map.dart` ~735~739 | `Lv${levelNumber}` | 심화가 부모와 같은 번호로 보임 | `isAdvanced`면 `Lv2 심화` 형태 등(§7 A2) |
| 8 | `lib\features\duel\data\duel_stage_trees.dart` `_mathFamily` ~121 (`split('-').take(2)`) | 계열 키 | `H-FN`으로 동일 → 무해 | 변경 불필요(복사해서 쓰지 말 것) |
| 9 | `test\high_function_tree_test.dart` | 총 51칸, 카테고리별 8/16/11/16, `levelNumber 1..8`, ID 목록, 로컬 잠금 시뮬레이션, 대결 제외 검사 | 함수 일반이 17칸이 되면 **실패** | 기본 칸만 걸러서 검사 + 심화 별도 검사로 갱신(§8) |
| 10 | `test\export_s_time_examples_test.dart:31` `RegExp(r'-\d+$')` | 시리즈 병합 | `H-FN-23-1`→`H-FN-23`, `H-FN-23`→`H-FN`로 병합 키가 어긋남 | 정규식/병합 규칙을 명시 필드(`advancedOf`) 기준으로 |
| 11 | `tool\rewrite_theory_level_labels.dart:113`, `tool\redual_and_notation_phase2.dart:200` | `'H-…-\d{2}'`(닫는 따옴표 포함) 정규식으로 switch 키 보호 | `'H-FN-23-1'` 키가 **보호되지 않음** → 재실행 시 키가 훼손될 수 있음 | **심화 추가 후에는 이 도구를 돌리지 않는다.** 필요하면 정규식을 `-\d{2}(?:-\d+)?'`로 수정 후 사용 |
| 12 | `quiz_screen.dart`의 `startsWith('H-FN-')` 계열, `split('-').last`/`substring(5)`(M-POLY·E-* 전용) | 접두 비교/타 단원 | 영향 없음 | 변경 불필요 |
| 13 | 저장소(점수/숙제/대결) | `levelId` 문자열 키 | 안전 | 변경 불필요 |

---

## 6. 단원별 변경표 (Word → 앱 파일)

공통(모든 칸): 개념 `data\high_function_theory_pages.dart`, 문항 `data\high_function_problem_generator.dart`, 레벨 정의 `data\high_function_levels.dart`, 필요 시 `domain\…_practice.dart`/`data\…_bank/drill`. Word 경로는 모두 `docs\math\revised\`. 아래 “B유형·문항수”는 Word에서 센 값이다(Word가 최종).

| ID | Word 파일(docx/pdf) | 앱 현황 | B 유형 수 / 문항 | 풀이 전략 | 앱에서 고칠 파일 |
|---|---|---|---|---|---|
| H-FN-23 | 개정_H-FN-23_함수의 정의 (docx 381123 B) | 기존, `conceptRevised`, 전용 연습/은행 | 3유형 / 12 | **Word에 풀이 전략 장 없음(확인 필요)** | `high_function_theory_pages.dart`(gen23Revised 1253), `function_definition_bank/drill.dart`, `function_definition_practice.dart`, `function_definition_type_sheet.dart`, `high_function_problem_generator.dart`(_fnDef). §2-6 규칙 반영(불연속도 함수, 이차 조각은 23-1로) |
| H-FN-23-1 | 개정_H-FN-23-1_함수의_정의_심화 | **신규** | 12 | 3장 | levels 추가, theory `_pagesById`, generator `_one` case, 이차 조각 문항 이동분 포함 |
| H-FN-24 | 개정_H-FN-24_일대일함수 | 기존, `conceptRevised`, 전용 | **4유형 / 16** | 3장 | `gen24`(1463), `one_to_one_bank/drill.dart`, `one_to_one_practice.dart` |
| H-FN-24-1 | 개정_H-FN-24-1_일대일함수와_일차함수의_관계_심화 | **신규** | 12 | 3장 | 신규 일괄 |
| H-FN-24-2 | 개정_H-FN-24-2_일대일함수와_이차함수의_관계_심화 | **신규** | 12 | 3장 | 신규 일괄 |
| H-FN-25 | 개정_H-FN-25_일대일대응 | 기존, `conceptRevised`, 전용 | **4유형 / 16** | 3장 | `gen25`(1622), `correspondence_bank/drill.dart`, `correspondence_practice.dart` |
| H-FN-25-1 | 개정_H-FN-25-1_일대일대응과_일차함수의_관계_심화 | **신규** | 12 | 3장 | 신규 일괄 |
| H-FN-25-2 | 개정_H-FN-25-2_일대일대응과_이차함수의_관계_심화 | **신규** | 12 | 3장 | 신규 일괄 |
| H-FN-26 | 개정_H-FN-26_상수함수 | 기존(`conceptRevised` 없음) | 3유형 / 12 | 3장 | `gen26`(1787), generator 상수함수 case |
| H-FN-27 | 개정_H-FN-27_항등함수 | 기존 | 3유형 / 12 | 3장 | `gen27`(1868), generator 항등함수 case |
| H-FN-27-1 | 개정_H-FN-27-1_상수함수와_항등함수_심화 | **신규**(선수 26·27) | 12 | **4장** | 신규 일괄 |
| H-FN-28 | 개정_H-FN-28_합성함수 | 기존 | 3유형 / 12 | 3장 | `gen28`(1944), generator 합성 case |
| H-FN-28-1 | 개정_H-FN-28-1_합성함수_심화 | **신규** | 12 | 3장 | 신규 일괄 |
| H-FN-29 | 개정_H-FN-29_역함수 | 기존 | 3유형 / 12 | 3장 | `gen29`(2014), generator 역함수 case |
| H-FN-29-1 | 개정_H-FN-29-1_역함수_심화 | **신규** | 12 | 3장 | 신규 일괄 |
| H-FN-30 | 개정_H-FN-30_함수_일반_종합 (**47673 B로 유독 작음 — 내용 누락 여부 먼저 확인**) | 기존 | Word에서 직접 센다 | 확인 | `gen30`(2094), generator 종합 case |
| H-FN-53 | 개정_H-FN-53_함수일반_실전_심화 | **신규**(`kind: exam`, 선수 30) | 12 | 3장 | 신규 일괄 |

“신규 일괄” = 레벨 정의(`high_function_levels.dart`) + 개념(`high_function_theory_pages.dart`) + 출제(`high_function_problem_generator.dart`의 `_one`/세트 추가) + `exampleTypes`/`_titles` 등록 + 테스트.

**내용 반영 요령(칸마다 동일):**
1. Word에서 개념 화면 문장·예시, 개념이해 문항, B 유형별 문항(정답·해설 포함)을 옮긴다. 숫자·정답 위치·선지 순서를 바꾸지 않는다(5지선다, 정답 위치 균형은 Word 그대로).
2. 해설 안의 앞 단원 참조는 이름 문장 그대로(내부 코드 없음). 앱 코드/해설에 `H-FN-xx`가 새로 들어가지 않았는지 `rg "H-FN-" 해설 데이터`로 확인한다.
3. 개념 화면은 기존 좌우 대화 레이아웃 위젯을 그대로 쓴다(새 레이아웃 만들지 않음).
4. 문제 화면에서 선택사항 인포그래픽(장식/보조 도형)은 제거하고, 문제 풀이에 필수인 그래프/대응도만 남긴다. 어느 코드가 그리는지 목록을 보고서에 남긴다.
5. 문항 방식은 **Word의 고정 문항을 그대로 은행에 넣는 것**이 P1 기본이다. 기존 파라미터 생성기를 대체할지(문제 풀 확대)는 §10 결정 전까지 하지 않는다.
6. 개념·문항이 모두 들어간 칸만 `implemented: true`. 아직이면 `false`로 등록(트리에서 비활성).

---

## 7. P1-A 인프라 지시

### A1. 모델 필드 (`domain\grading_calculator.dart`)
`SkillLevelDefinition`에 추가(기본값으로 기존 호출부 불변):
- `final bool isAdvanced;` (기본 `false`)
- `final String? advancedOf;` (부모 기본 칸 ID, 기본 `null`)
- `final SkillLevelKind kind;` (`normal`/`exam`/`mock`, 기본 `normal`)
`_highFn(...)`에 같은 선택 인자를 추가. 규칙: `isAdvanced == true` ⇔ `advancedOf != null`.

### A2. 레벨 등록 (`data\high_function_levels.dart`)
- §3-2 트리 순서대로 `highFunctionSkillLevels`에 심화 8 + 53을 끼워 넣는다(기존 8칸의 순서/ID/이름 불변).
- 이름은 §3-1 titleKo(접미사 ` [심화]`), `isAdvanced: true`, `advancedOf: 부모 ID`. 53은 `kind: exam`.
- `levelNumber`: 기본 1..8 유지, 심화는 **부모와 같은 번호**(새 번호열을 만들지 않음) — 라벨로 구분. `conceptRevised`는 개념 문장을 교체한 칸부터 `true`.
- `sTime` 등 점수/시간 값은 부모값 기준 제안(칸마다 +0~2초)이며 §10에서 확정. 변경 전 부모값을 보고서에 적는다.
- `highRationalDuelHoldIds`는 유지.

### A3. 잠금 (`core\services\content_progression.dart`, `presentation\skill_tree\skill_tree_map.dart`)
수학 전용 규칙으로 구현(다른 과목 동작 불변):
- 기본 칸: 같은 리스트에서 **뒤로 훑으며 `!implemented` 또는 `isAdvanced`인 칸을 건너뛰고** 처음 만나는 기본 칸이 클리어되어야 열림.
- 심화 칸: 리스트에서 `id == advancedOf`인 부모(없으면 전체 레벨에서 조회)가 클리어되어야 열림(27-1은 26·27 둘 다, 25-x는 25 — 24-x 클리어는 권장일 뿐 강제 아님).
- 53은 `advancedOf: H-FN-30`. 레인(공통수학2 ‘함수와 그래프’) 평면 리스트에서도 H-FN-01 등 다음 카테고리 첫 칸이 53/심화에 막히지 않음을 테스트로 고정.
- 직접 해금 비용(`treeContentCount`/`directUnlockCost`)은 **심화를 개수에서 제외**해 기존 가격이 변하지 않게 하는 것을 기본으로 한다(§10에서 확정).

### A4. 라벨/이름 (`skill_tree_map.dart` ~735)
`isAdvanced`면 노드 라벨에 ‘심화’ 표기(예: `Lv2 심화`). 이름의 ` [심화]`와 중복되지 않게 한쪽만 화면에 노출. 라벨 계산에 ID 파싱 금지.

### A5. 완료율
- 순수 함수 신설(예: `domain\` 아래 새 파일): `completionAll(levels, cleared)`(심화 포함), `completionBasic(levels, cleared)`(`!isAdvanced`만).
- 현재 완료율이 표시되는 화면(§4 후보)에서 **전체와 기본을 나란히** 표시. 해당 트리/영역에 현재 표시 위치가 없으면 UI를 발명하지 말고 함수+테스트만 만들고 보고서에 적는다.

### A6. 대결실 필터 (`lib\features\duel\...`)
- `enum DuelMathScope { basic, advanced, mixed }` 추가(기본값 `basic`).
- `DuelStageTrees.mathTree({DuelMathScope scope = basic})`: basic → `!isAdvanced`, advanced → `isAdvanced`, mixed → 전체. `highRationalDuelHoldIds` 제외는 모든 scope에서 유지. `forSubject`에 수학일 때만 전달.
- `duel_create_screen.dart`: 수학 과목일 때만 ‘기본 / 심화 / 혼합’ 선택(SegmentedButton/ChoiceChip). 바꾸면 트리를 다시 만들고 이미 고른 `stageIds` 중 범위 밖인 것을 해제.
- 방 생성/출제 경로(`createRoom` → `DuelMathQuestionFactory.build`)는 ID만 받으므로 변경 불필요하나, **심화 ID로 출제가 성공하는지 테스트**한다. 대결은 `choiceCount=4`라 Word의 5지선다를 4개로 줄이는 기존 로직(`_choicesFor`)이 심화 문항에서도 정답을 유지하는지 확인(§10).
- 숙제(`homework_stage_tree_picker.dart:47`, `assign_homework_sheet.dart`)는 P1에서는 필터 없이 전체 노출 가능. 필터 적용 여부는 §10.

### A7. ID-안전화 (§5 #1~#5, #10, #11)
§5 조치를 이 순서로 적용. 모두 “명시 필드/맵 조회”로, 문자열 파싱을 늘리지 않는다.

---

## 8. 추가·갱신할 테스트 (파일 하나씩 실행)

신규:
1. `test\high_function_advanced_ids_test.dart`
   - (a) `highFunctionSkillLevels`의 모든 ID가 `^H-FN-\d{2}(-\d+)?$` 또는 기존 유리/무리 ID 형태, ID 중복 없음 — 이 형태 검사는 **테스트에서만** 허용
   - (b) 기존 51개 ID가 그대로 존재(스냅샷 목록)
   - (c) `isAdvanced ⇔ advancedOf != null`, 부모가 실제로 존재하는 **기본** 칸, 부모가 ID 접두와 일치
   - (d) 개념/연습: implemented 심화 칸마다 `hasTheory`·`titleFor`·`pagesFor`·`exampleTypes` 정상(크래시 없음)
   - (e) implemented 칸마다 `MathProblemGenerator().generate(id, 6)`이 4문항 이상, 정답·해설 존재, **중등 폴백 문제가 아님**
   - (f) 해설/개념 문자열에 `H-FN-` 내부 코드 없음
   - (g) 교과 위치 조회가 심화 칸에서 null이 아니고 부모와 같음
2. `test\high_function_advanced_unlock_test.dart` — **심화가 기본을 막지 않음**
   - 기본 칸만 순서대로 클리어해도 모든 기본 칸이 순서대로 열린다(심화 미클리어 상태)
   - 심화는 부모 클리어 전엔 잠김, 후엔 열림. 27-1은 26·27 모두 필요
   - 카테고리 행 리스트와 ‘함수와 그래프’ 평면 레인 리스트 **두 경우 모두**에서 53 뒤 첫 칸(H-FN-01 등)이 53에 막히지 않음
   - 실제 잠금 함수를 호출해 검증(테스트용 재구현 금지)
3. `test\duel_math_scope_test.dart` — basic은 `isAdvanced` 리프 없음, advanced는 심화만, mixed는 둘 다, 세 경우 모두 `highRationalDuelHoldIds` 제외
4. `test\math_completion_rate_test.dart` — 전체/기본 완료율 계산(심화 포함/제외)

갱신:
5. `test\high_function_tree_test.dart` — 기본 칸만 걸러 51/8/16/11/16, `levelNumber 1..8`, 기존 ID 목록 유지, 로컬 잠금 시뮬레이션은 A3 규칙 반영; 전체 60칸과 심화 9칸을 별도 단언
6. `test\export_s_time_examples_test.dart:31` 병합 규칙(§5 #10)
7. 기존 관련 테스트(`content_progression_direct_unlock_test.dart` 등 잠금/비용, 대결 트리 테스트, 숙제 트리 테스트)가 그대로 통과하는지 **각각 한 파일씩** 확인

각 단계 끝: `flutter test <해당 파일>` → `flutter analyze`.

---

## 9. 권장 작업 순서

1. 읽기 전용 확인: §5 점검표를 실제 코드와 대조(틀린 줄 번호는 보고서에 정정). 이 단계에서 편집 없음.
2. A1(필드) → 기본값 때문에 기존 테스트 전부 통과 확인.
3. A7 ID-안전화 중 #1·#2·#3·#4·#5 (가짜 심화 ID로 단위 테스트 작성 후).
4. A3 잠금 + 테스트 2번(심화 미등록 상태에서도 기본 흐름이 기존과 동일한지부터).
5. A2 심화 8 + 53 **`implemented:false`로 등록**, 테스트 5번 갱신 → 트리가 깨지지 않음 확인.
6. 단원별 내용(P1-B), 아래 순서로 한 칸씩 “백업 → 편집 → 테스트 → analyze → `implemented:true`”:
   `23 → 23-1 → 24 → 24-1 → 24-2 → 25 → 25-1 → 25-2 → 26 → 27 → 27-1 → 28 → 28-1 → 29 → 29-1 → 30 → 53`
   (23·24·25는 기존 연습 클래스와 은행이 있어 가장 손이 많이 간다. 30은 Word 크기가 작아 내용 확인 후 진행.)
7. A4 라벨, A5 완료율, A6 대결실 필터 + 테스트 3·4번.
8. 최종 `flutter analyze`와 위 테스트 파일 전부를 하나씩 재실행, 보고서 정리.

---

## 10. 열린 항목 (확인하지 못했거나 사용자 결정이 필요한 것)

1. **심화 모의 ID 충돌:** 사용자 결정은 “임시 55~73 폐기”인데 설계 md는 심화 모의를 `H-FN-73`(선수 54)으로 두었다. `H-FN-54-1` 같은 `-n` 형태로 갈지 미정. **이번 P1에서는 54/73을 만들지 않는다.**
2. **노트북의 설계 md가 구판**(§0-1). 최신본은 box에만 있음 → 부모가 노트북으로 복사해야 함.
3. **H-FN-23 Word에 ‘풀이 전략’ 장이 없다**(다른 칸은 3장, 27-1은 4장). 의도적 제외인지 누락인지 확인 필요. **풀이 전략을 보여 줄 앱 화면은 아직 설계/구현이 없다**(설계 md §1-2는 규칙만 있음). P1에서는 전략 텍스트를 화면에 올리지 않는다.
4. **H-FN-30 Word(47673 B)가 다른 칸의 1/4 이하** — 내용이 완전한지 확인 필요(§6).
5. **문항 방식:** Word는 고정 문항(칸당 12~16), 앱의 26~30은 파라미터 생성기. “고정 은행을 병행/대체/풀 확대” 중 무엇인지 미정(§6 요령 5의 기본값은 고정 은행 병행).
6. 23/24/25의 **현재 앱 연습 유형(유형당 10문항, 통과 9)** 과 Word의 3~4 B유형(칸당 12~16문항) 구조 차이: 기존 연습 UI를 Word 구조에 맞춰 바꿀지.
7. **5지선다:** 앱 일반 연습 화면의 선지 수, 대결(`choiceCount=4`)에서의 축소 처리 — 심화 문항에서 정답이 유지되는지 실측 필요.
8. **sTime/점수 기준, `levelNumber` 표기, 직접 해금 비용(`treeContentCount`)**: A2/A3의 기본안(부모값 기준·번호 상속·심화 제외)을 확정할지.
9. **완료율 표시 위치**(어느 화면에서 ‘전체’와 ‘기본’을 나란히 보여 줄지) — 현재 함수 트리 전용 완료율 UI를 찾지 못했다.
10. **숙제 선택 화면**의 기본/심화 필터 여부.
11. 문제 화면의 ‘필수가 아닌 인포그래픽’을 그리는 코드 위치는 확정하지 못했다(보고서에 목록화 요망).
12. **유리/무리 심화(03-1 … 22-1), 52, 54, 73, H-FN-12, M-ABS-01**은 이번 범위 밖. (H-FN-12 Word는 노트북 125111 B vs zip 124518 B로 크기가 달라 어느 쪽이 최신인지 확인 필요.)
13. 나는 `flutter test`/`flutter analyze`를 **실행하지 않았다**(읽기 전용). 줄 번호는 2026-11-04 시점 스냅샷이므로 편집 전에 재확인할 것.
14. 완료율/직접 해금 비용 등 사용자 결정 전에 Codex가 임의로 정하지 말고, 기본안으로 구현했다면 보고서에 “기본안 적용”이라고 명시.

---
(끝) 최종 산출 보고서는 `docs\codex\math_function_sync_P1_report.md`에 쓴다.
