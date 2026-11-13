# 함수 단원(H-FN) 개정 동기화 지시서 — math_function_sync_P2

작성: 2026-11-06 (Asia/Seoul, KST) / 대상: Codex / 프로젝트: `C:\Users\janghwi\StudioProjects\morpheusmath`
선행: `docs\codex\math_function_sync_P1.md` + `docs\codex\math_function_sync_P1_report.md` (P1-A 인프라 완료, P1-B Word→앱 이식은 미착수).

> **개정 기록 (2026-11-10 KST):** 후보안·Word 보강 반영(§12·§13). **같은 날 추가:** §12-11 **유형 다양성 기준**(H-FN-23 보강 실측 예시). 단독 사본: `/workspace/codex/_diversity_standard.md`. 이후 칸 이식 시 §12-11을 필수 검수한다.

이 문서는 **지시서**다. 작성 시점에 P2 코드는 한 줄도 바꾸지 않았다. **갭(미적용 항목)을 메우는 작업만** 한다.

---

## 0. 작업 규칙 (먼저 읽을 것)

1. **Word가 기준(canonical)이다.** `docs\math\revised\개정_H-FN-*.docx`가 문항·정답·해설·개념 문장의 원본이다. PDF는 보조, 설계 md는 구조/결정 참고용이다. 충돌하면 **Word > 이 문서 > `docs\codex\math_function_sync_P1.md` > `docs\math\revised\함수_유리함수_개정설계.md`** 순으로 따른다.
2. **수정 전 백업:** 고치는 모든 파일은 같은 폴더에 `파일명.bak_YYYYMMDDx`로 먼저 복사한다. `x`는 그날 **아직 안 쓴 다음 글자**다(`Get-ChildItem 파일명.bak_YYYYMMDD*`로 확인). 이미 있는 백업은 덮어쓰지 않는다. 참고(P1): `*.bak_20261104a` 등이 있다. 백업 파일은 삭제·수정하지 않는다.
3. **테스트:** `flutter test <파일 하나>`를 **한 파일씩** 돌린다. **`dart test`는 쓰지 않는다.** 폴더 통째/여러 파일 한 번에 실행 금지. 코드를 고친 뒤에는 `flutter analyze`(에러 0 확인)를 돌린다.
4. **import는 실제로 존재하는 파일만.** 새 파일을 만들면 만든 뒤에 import 한다. 존재 여부를 `Test-Path`/`Select-String`으로 확인한다.
5. **하지 말 것:** git 명령(commit/checkout/stash/reset 등), 서버/배포, 파일 삭제, `ColorBurst`/`colorburstV2` 접근, `secrets\`·`key.properties` 열기. UTF-8(BOM 없음)으로 저장한다.
6. **ID는 문자열로 파싱하지 않는다.** `substring`/`split`/`int.tryParse`/정규식으로 `H-FN-…`의 번호·부모를 뽑지 말고, `SkillLevelDefinition`의 `isAdvanced`/`advancedOf`/`kind`를 쓴다. (테스트에서 ID 형태 검증은 허용.)
7. **기존 ID는 절대 바꾸지 않는다. 추가만 한다.** 점수/숙제/대결 기록은 `levelId` 문자열 키다. P1에서 등록한 심화 9칸 ID도 변경·삭제하지 않는다.
8. 단계(P2-A~D)마다 끝내고 결과(수정 파일·백업 이름·실행한 테스트·analyze 결과·Word 대조 메모)를 **`docs\codex\math_function_sync_P2_report.md`**에 누적 기록한다(없으면 새로 만든다).
9. 확신 없는 항목은 §10에 적고 **임의로 정하지 말고** 보고한다.
10. **학생 노출 문장에 내부 코드(`H-FN-xx`)를 쓰지 않는다.** 앞 단원은 이름으로만 참조한다(예: “함수의 정의에서”, “일대일함수에서는”).
11. **수식은 진짜 조판(typeset)** 으로 둔다(위첨자·제곱근·분수 등). Word OMML을 일반 텍스트만 읽으면 기호가 빠지므로, 이식 시 OMML 포함 원문을 기준으로 한다.
12. **개념 화면**은 기존 좌우 대화(은설/흑설) 레이아웃·**반말**을 유지한다. **문제 화면**에서는 필수가 아닌 인포그래픽을 넣지 않는다.
13. **숫자는 깔끔한 정수·정리된 분수**만. 정답은 sympy/완전탐색 또는 기존 검증 방식과 맞춰 재확인한다. 5지선다·정답 위치 균형은 Word 그대로.
14. **`implemented: true`는 개념·문항이 모두 들어간 칸만.** 미완이면 `false`로 두고 트리에서 비활성.

### 0-1. 자료 위치

- Word/PDF: `docs\math\revised\`  
  - 기본: `개정_H-FN-23_함수의 정의.docx` … `개정_H-FN-30_함수_일반_종합.docx`  
  - 심화: `개정_H-FN-23-1_…` … `개정_H-FN-29-1_…`, `개정_H-FN-53_함수일반_실전_심화.docx`  
  - 백업 `*.bak_20261103*` 는 건드리지 않는다.
- 설계: `docs\math\revised\함수_유리함수_개정설계.md`(노트북 구판 가능 — P1 §0-1 참고). 구조 결정은 이 지시서 §2·§3이 우선.
- P1 조사·인프라 보고: `docs\codex\math_function_sync_P1.md`, `math_function_sync_P1_report.md`.
- **통합 모의 Word(`개정_H-FN-54_*`, 심화 모의)는 2026-11-06 기준 폴더에 없다.** P2-C는 Word가 생길 때까지 내용 이식 금지(§10).

### 0-2. P1에서 이미 끝난 것 (다시 만들지 말 것)

- `SkillLevelDefinition`: `isAdvanced`, `advancedOf`, `kind` (`normal`/`exam`/`mock`)
- 심화 9칸 ID 등록 + `implemented: false` 스텁 (`high_function_levels.dart`)
- `isMathLevelUnlocked` (`math_level_progression.dart`) — 심화가 기본 경로를 막지 않음; `skill_tree_map.dart` 연결
- `completionAll` / `completionBasic` (`math_completion_rate.dart`) — **계산만**, UI 미연결
- 대결실 `DuelMathScope` 기본/심화/혼합
- ID 안전화(이론 맵 선조회, 모르는 H-FN 폴백 금지, `advancedOf` 위치 상속 등)

P2는 위 인프라를 **사용**하고, 아래 갭만 채운다.

---

## 1. 범위와 단계

| 단계 | 내용 |
|---|---|
| **P2-A** | 기본 칸 H-FN-23~30: Word 개정본을 theory + generator(+ bank/drill/practice 해당 시)에 이식하고 **칸마다 Word와 대조 검증**. 이식 시 **§12 유형 다양성 구조**를 함께 적용한다. |
| **P2-B** | 심화 9칸(23-1, 24-1, 24-2, 25-1, 25-2, 27-1, 28-1, 29-1, exam 53): Word 내용, `_one` case, 완료 시만 `implemented: true`. **H-FN-23-1 불연속=함수 원칙 필수**. 이식 시 **§12** 적용. |
| **P2-C** | 기본 통합 모의 **H-FN-54** + 심화 모의 **H-FN-54-1**(아래 §2·§3). 4점 초반은 심화에만. Word 없으면 스텁만·내용 금지. 모의는 **유형 선택창 없이 전체만**(§12-5). |
| **P2-D** | 완료율 UI(전체+기본) 연결; 숙제 보내기 필터 기본/심화/혼합 |
| **P2-E** | **문제 유형 다양성 구조**(§12): 유형 카탈로그·유형별 maker·세트 분배·유형 선택창·정답 슬롯·검증 테스트. P2-A/B와 병행하되, 내용 이식만 하고 유형이 한두 갈래로 뭉치면 **완료로 치지 않는다**. |

**이번 범위 밖:** 유리·무리 심화(`03-1`…`22-1`), `H-FN-52`(유리 실전), 풀이 전략 전용 화면, 60문항 풀 파라미터화, H-FN-12 무리식의 뜻 Word 이식(12는 개정 Word·앱 bank가 이미 있음 — 이 P2의 함수일반 트랙과 별개). 목록만 §10에 남긴다.

**권장 순서:** P2-A(+E) → P2-B(+E) → P2-C → P2-D. 앞 단계 미완으로 뒤 단계를 “대충” 열지 않는다. **유형 다양성(§12)은 A/B 칸마다 필수 검수 항목**이다.

---

## 2. 확정된 결정 (사용자 · P1 승계)

1. 함수 단원 = **기본 칸** + **[심화] 칸**. 기본만으로 끝까지 갈 수 있어야 한다. 심화는 선택이며 **다음 기본을 막지 않는다**(P1-A3 유지).
2. 심화 ID = **부모 기본 ID + `-n`**. 임시 55~73은 폐기. **통합 심화 모의도 `-n` 규칙을 따른다.**
3. 이름 접미사 ` [심화]` + `isAdvanced` / `advancedOf`.
4. **완료율:** 전체에 심화 포함 + **기본 완료율을 따로** 표시(P2-D에서 UI 연결).
5. **통합 모의 분리:** 기본 **H-FN-54**(기본~모의 3점만) + 심화 **H-FN-54-1**(4점 초반). 설계 md의 `H-FN-73`은 임시번호 폐기·`-n` 결정과 충돌하므로 **쓰지 않는다.** `advancedOf: 'H-FN-54'`, `kind: mock`(또는 설계상 exam에 가깝면 report에 근거를 남기고 `exam` — 기본 제안은 **`mock`**).
6. **함수의 정의 [심화] H-FN-23-1 원칙:** 그래프가 **불연속(끊어져 있어도) 함수일 수 있다.** 함수가 아닌 경우 = 정의역의 어떤 x에 **값이 없거나**, 한 x에 **y값이 2개 이상**.
7. 해설·대화에 내부 코드 금지. 단원 **이름**으로만 참조.
8. 개념 = 좌우 대화·반말 유지. 문제 화면 장식 인포그래픽 금지. 수식 typeset.
9. 기존 ID 불변, **append only**.

---

## 3. ID 계획과 트리

### 3-1. 이미 있는 심화 ID (변경 금지 · P2-B에서 내용만)

| ID | titleKo(유지) | advancedOf | kind |
|---|---|---|---|
| H-FN-23-1 | 함수의 정의 [심화] | H-FN-23 | normal |
| H-FN-24-1 | 일대일함수와 일차함수의 관계 [심화] | H-FN-24 | normal |
| H-FN-24-2 | 일대일함수와 이차함수의 관계 [심화] | H-FN-24 | normal |
| H-FN-25-1 | 일대일대응과 일차함수의 관계 [심화] | H-FN-25 | normal |
| H-FN-25-2 | 일대일대응과 이차함수의 관계 [심화] | H-FN-25 | normal |
| H-FN-27-1 | 상수함수와 항등함수 [심화] | H-FN-27 | normal |
| H-FN-28-1 | 합성함수 [심화] | H-FN-28 | normal |
| H-FN-29-1 | 역함수 [심화] | H-FN-29 | normal |
| H-FN-53 | 함수일반 실전(4점 초반) [심화] | H-FN-30 | exam |

### 3-2. P2-C에서 **추가만** 하는 ID

| 새 ID | titleKo 제안 | advancedOf | kind | 난이도 | Word |
|---|---|---|---|---|---|
| H-FN-54 | 통합 모의 (함수일반·유리·무리) | null | mock | 기본~모의 3점만 | 아직 없음 → 작성 후 이식 |
| H-FN-54-1 | 통합 모의 [심화] | H-FN-54 | mock | 4점 초반만 | 아직 없음 → 작성 후 이식 |

- **쓰지 말 것:** `H-FN-73`(설계 구호칭), 임시 55~72.
- `H-FN-52`(유리 실전)는 이번 범위 밖.

### 3-3. 트리 순서(함수 일반 + 모의)와 선수

기존(P1):  
`23 → 23-1 → 24 → 24-1 → 24-2 → 25 → 25-1 → 25-2 → 26 → 27 → 27-1 → 28 → 28-1 → 29 → 29-1 → 30 → 53`

P2-C 추가 위치(기본 경로를 막지 않게):

- **H-FN-54**: 함수·유리·무리 **기본** 트랙이 끝난 뒤(레인/맵에서 유리·무리 기본 클리어 조건은 설계 5-1·기존 `isMathLevelUnlocked`와 맞게 구현; 심화는 선수에서 제외). 확정 불가하면 §10에 적고 보고.
- **H-FN-54-1**: 선수 = `H-FN-54` 클리어만(`advancedOf`).

기본 칸 해금: 직전 **기본**만. 심화·미구현은 건너뛴다(기존 `isMathLevelUnlocked`).

---

## 4. 읽기 전용 조사 결과 — P2 착수 시점 갭 (2026-11-06)

경로: `lib\features\math_training` 기준 상대 경로. 증거는 P1 보고 + 2026-11-06 재확인.

| 갭 | 상태 | 증거 |
|---|---|---|
| 기본 23~30 Word 개정 이식 | **미적용** | P1-B “앱 콘텐츠 이식은 다음 단계”. theory/generator는 2026-11-04 인프라 위주 수정 |
| 심화 9칸 | **스텁만** | `high_function_levels.dart` 전부 `implemented: false`. `_one`에 23-1…53 **case 없음**(집합 등록만) |
| 23-1 불연속 원칙 | **Word만** | `개정_H-FN-23-1_*.docx`: “끊어져 있어도 함수… 값 없음/두 값이면 비함수”. 앱 theory/bank/generator에 해당 문장 없음 |
| H-FN-54 / 54-1 | **없음** | lib에 ID 없음. `docs\math\revised`에 54·통합 모의 Word 없음 |
| 완료율 UI | **함수만** | `domain\math_completion_rate.dart`에 `completionAll`/`completionBasic`. 호출부 없음. 후보: `progress_friends_screen.dart`(~1826·1907), `player_stats_provider.dart` |
| 숙제 기본/심화 필터 | **없음** | `homework_stage_tree_picker.dart:53`은 `implemented`만 필터. 대결실 `DuelMathScope`와 동등 UI 없음. P1 열린 항목 |
| 임시 ID 55~73 | **정리됨** | lib에 잔존 없음 |

주요 파일(수정 후보):

- `data\high_function_levels.dart`
- `data\high_function_theory_pages.dart`
- `data\high_function_problem_generator.dart` (`fnGeneralLevelIds`, `_slotBalancedLevelIds`, `_one`)
- 23/24/25: `data\function_definition_bank.dart` / `one_to_one_bank.dart` / `correspondence_bank.dart` + drill + `domain\*practice.dart`
- `domain\math_completion_rate.dart` (유지) + UI 연결부
- `presentation\skill_tree\skill_tree_map.dart`
- `features\social\presentation\homework_stage_tree_picker.dart`, `assign_homework_sheet.dart`, 필요 시 `math_homework_catalog.dart`
- 대결 필터 참고: `features\duel\data\duel_stage_trees.dart`의 `DuelMathScope`

---

## 5. ID·구현 점검표 (P2에서 깨지지 않게)

| # | 위치 | 할 일 |
|---|---|---|
| 1 | `high_function_theory_pages.dart` | 심화·신규 ID를 `_pagesById`/`_titles`/`exampleTypes`에 **명시 키**로 등록. 숫자 파싱에 의존하지 말 것 |
| 2 | `high_function_problem_generator.dart` `_one` | 심화·54·54-1 각각 case. 모르면 빈 결과(중등 폴백 금지 — P1 유지) |
| 3 | `fnGeneralLevelIds` / `_slotBalancedLevelIds` | 새 ID 추가 |
| 4 | `high_function_levels.dart` | 54·54-1 **append**. 기존 51+9 순서·ID 불변 |
| 5 | `isMathLevelUnlocked` | 54가 심화/미구현에 막히지 않는지, 54-1은 54만 보는지 테스트 |
| 6 | `test\high_function_tree_test.dart` 등 | 칸 수·카테고리 단언을 기본/심화/모의 구분에 맞게 갱신 |
| 7 | 학생 문자열 | `rg`/`Select-String`으로 새 해설에 `H-FN-` 노출 없는지 확인 |

---

## 6. 단원별 Word → 앱 파일

공통: 개념 `high_function_theory_pages.dart`, 문항 `high_function_problem_generator.dart`(또는 bank), 레벨 `high_function_levels.dart`. Word는 `docs\math\revised\`.

### 6-1. P2-A 기본 (기존 ID · 내용 교체)

| ID | Word | 앱에서 손댈 곳 |
|---|---|---|
| H-FN-23 | 개정_H-FN-23_함수의 정의 | `gen23Revised`, `function_definition_bank/drill`, `function_definition_practice`, `_fnDef`. 이차 조각·4점초반은 23-1로 두고 기본에는 두지 않음 |
| H-FN-24 | 개정_H-FN-24_일대일함수 | `gen24`, `one_to_one_*`, `_fnInjective` |
| H-FN-25 | 개정_H-FN-25_일대일대응 | `gen25`, `correspondence_*`, `_fnBijective` |
| H-FN-26 | 개정_H-FN-26_상수함수 | `gen26`, `_fnConstant` |
| H-FN-27 | 개정_H-FN-27_항등함수 | `gen27`, `_fnIdentity` |
| H-FN-28 | 개정_H-FN-28_합성함수 | `gen28`, `_fnCompose` |
| H-FN-29 | 개정_H-FN-29_역함수 | `gen29`, `_fnInverse` |
| H-FN-30 | 개정_H-FN-30_함수_일반_종합 | `gen30`, `_fnGeneralReview`. 분량 작음 — 구조 누락 여부 Word로 재확인(P1 메모) |

**칸마다 필수 검증(보고서 표로):**

1. 개념 대화 수·요점·개념이해 문항 수가 Word와 일치(또는 의도적 차이 기록)
2. B 유형 수·문항 수·정답·해설 일치
3. 기본 칸에 **모의 4점 초반이 없는지**
4. 해설에 `H-FN-` 코드 없음; 단원 이름 참조
5. 수식 typeset·정답 재검증
6. `flutter test` 해당 파일 1개 + analyze 에러 0

### 6-2. P2-B 심화 (스텁 → 내용 · implemented)

| ID | Word | 필수 |
|---|---|---|
| H-FN-23-1 | 개정_H-FN-23-1_함수의_정의_심화 | **불연속(끊긴) 그래프도 함수** / 비함수 = 값 없음 또는 y 2개 이상. theory + `_one` case + (필요 시) bank |
| H-FN-24-1 | 개정_H-FN-24-1_… | `_one` + theory |
| H-FN-24-2 | 개정_H-FN-24-2_… | 동일 |
| H-FN-25-1 | 개정_H-FN-25-1_… | 동일 |
| H-FN-25-2 | 개정_H-FN-25-2_… | 동일 |
| H-FN-27-1 | 개정_H-FN-27-1_… | 선수 26+27 유지 |
| H-FN-28-1 | 개정_H-FN-28-1_합성함수_심화 | 동일 |
| H-FN-29-1 | 개정_H-FN-29-1_역함수_심화 | 동일 |
| H-FN-53 | 개정_H-FN-53_함수일반_실전_심화 | `kind: exam` 유지, 4점 초반 |

완료 조건: 개념·B(또는 실전) 문항이 Word와 대조 통과 → 그때만 `implemented: true`.

### 6-3. P2-C 모의

| ID | Word | 비고 |
|---|---|---|
| H-FN-54 | (작성 필요) 개정_H-FN-54_… | 기본~3점만. `kind: mock` |
| H-FN-54-1 | (작성 필요) 개정_H-FN-54-1_… [심화] | 4점 초반만. `isAdvanced`, `advancedOf: H-FN-54` |

Word가 없으면: levels에 **스텁만**(`implemented: false`) 추가할지 §10에 묻고, **문항·개념을 지어내지 않는다.** Word 작성은 별도 승인 없이는 이 지시서 범위에서 “필요”로만 보고한다.

---

## 7. 단계별 지시

### P2-A — 기본 23~30 Word 이식

1. 백업 후 Word(OMML 포함)에서 개념·CU·B·해설을 읽는다.
2. theory → generator/bank 순으로 이식. 숫자·선지·정답 위치 변경 금지.
3. 4점 초반·이차 조각 등 심화 전용은 기본에서 제거·이동(23-1 등).
4. 칸 하나 끝날 때마다 Word 대조표를 `math_function_sync_P2_report.md`에 적고, `flutter test` 한 파일 + analyze.

### P2-B — 심화 9칸

1. levels 스텁 ID·이름·`advancedOf`는 유지. 내용만 채운다.
2. `_one`에 9개 case 추가. theory 맵 등록.
3. **H-FN-23-1:** 대화/요점에 불연속=함수, 비함수=값없음·이중값 원칙이 **학생 문장으로** 들어가게 한다(Word 문구 우선).
4. 칸별 완료 시에만 `implemented: true`.
5. unlock 테스트: 심화 미클리어여도 다음 기본 열림; 23-1은 23 후에만.

### P2-C — H-FN-54 / H-FN-54-1

1. **ID 확정:** `H-FN-54`, `H-FN-54-1`(≠73). append only.
2. Word 없으면 내용 이식 중단·보고. 있으면 A/B와 같은 검증.
3. 잠금: 54는 기본 경로 규칙; 54-1은 54만. 유리·무리 심화가 54를 막지 않게.
4. 대결/숙제 기본 필터에서 54-1은 심화로 분류.

### P2-D — 완료율 UI · 숙제 필터

1. **완료율:** `completionAll` / `completionBasic`을 실제 화면에 표시.  
   - 후보: `progress_friends_screen.dart`의 ‘전체 진도’, 함수 트리/통계(`player_stats_provider.dart`).  
   - 표시 예: `전체 완료율` = all(구현 칸, 심화 포함), `기본 완료율` = basic만.  
   - 분모는 **implemented** 칸만(기존 헬퍼와 동일). 심화 미구현이면 전체에 아직 안 셈.
2. **숙제:** `homework_stage_tree_picker.dart` / `assign_homework_sheet.dart`에 대결실과 같은 **기본 / 심화 / 혼합** 필터(기본값: 기본). `isAdvanced` 필드 사용, ID 파싱 금지. `highRationalDuelHoldIds` 등 기존 제외 규칙 유지 여부는 대결과 맞추고 report에 적는다.
3. 테스트: 완료율 계산(기존 `math_completion_rate_test.dart` 확장), 숙제 필터 단위 테스트 신규.

---

## 8. 추가·갱신할 테스트 (파일 하나씩)

권장(이름은 존재 확인 후 조정):

- `test/high_function_tree_test.dart` — 칸 수·기본/심화 구분
- `test/high_function_advanced_unlock_test.dart` — 54/54-1·심화 비해금
- `test/high_function_advanced_ids_test.dart` / `high_function_id_safety_test.dart` — 신규 ID
- `test/math_completion_rate_test.dart` — UI 연결 후에도 헬퍼 계약
- 숙제 필터용 신규 테스트 1파일
- 내용 스모크: 심화 `_one`이 null/중등 폴백이 아닌지(기존 ID safety 패턴)

실행: `flutter test test\<한파일>.dart`만. 마지막에 `flutter analyze` 에러 0.

---

## 9. 권장 작업 순서

1. P2-A(+E): 23 → 24 → 25 → 26 → 27 → 28 → 29 → 30 (각 Word 대조 + §12 유형 구조 + test + report)
2. P2-B(+E): 23-1(원칙 필수) → 24-1 → 24-2 → 25-1 → 25-2 → 27-1 → 28-1 → 29-1 → 53 (§12 포함)
3. P2-C: Word 유무 확인 → 54 → 54-1 (없으면 중단·§10)
4. P2-D: 완료율 UI → 숙제 필터 → 테스트
5. `docs\codex\math_function_sync_P2_report.md` 최종 요약

---

## 10. 열린 항목 (임의 확정 금지)

1. **H-FN-54 / H-FN-54-1 Word·PDF가 아직 없음.** 원고 작성 범위·담당·앱 스텁만 둘지 사용자 확인.
2. 설계 md의 `H-FN-73` 표기: 이 지시서는 **`H-FN-54-1`로 확정**. 설계 md 문구 수정은 별도 작업(원하면 보고만).
3. H-FN-54의 **레인 위치·선수**(유리·무리 기본 전부인지, 함수일반만인지) — 설계 5-1과 앱 레인 구조를 대조해 확정 전 보고.
4. `kind: mock` vs `exam` for 54/54-1 — 제안은 `mock`; 충돌 시 보고.
5. 완료율을 **어느 화면**에 나란히 둘지(친구 진도 / 트리 헤더 / 둘 다) — 후보는 §7 P2-D. 한곳 이상에 전체+기본을 넣되, 위치 미확정이면 최소 1곳 + report.
6. 숙제 필터 기본값을 대결(`basic`)과 동일하게 할지 확인(제안: 동일).
7. 범위 밖: `H-FN-52`, 유리·무리 `-n` 심화, 풀이 전략 전용 화면, H-FN-12 Word 이식.
8. 노트북 `함수_유리함수_개정설계.md` 구판 여부(P1) — 필요 시 box 최신본 복사 후 참고.
9. **23~25 FunctionDefinitionTypeSheet와 Word B(3~4유형) 세분도 차이:** 선택창은 시트 유지(§12-4). bank 세분을 Word B로 묶을지, 시트에 Word B만 노출할지는 이식 시 report에 대조표를 남기고 사용자 확인.
10. **§12 정답 슬롯 규칙과 기존 _balanceAnswerSlots/5지선다 축소(대결 4지)의 충돌** — 연습 화면 기준으로 §12-6을 적용하고, 대결 축소는 정답 유지 실측(P1 열린 항목).

---

## 11. 보고서 경로

누적 작업 기록: **`docs\codex\math_function_sync_P2_report.md`**  
(지시서 본문: `docs\codex\math_function_sync_P2.md`)

---

## 12. 문제 유형 다양성 구조 (P2-E) — 2026-11-10 확정

후보안 `/workspace/codex/fn_general_type_candidates_20261110.md`의 **상+중·기존 비중복**을 반영해 칸별 최종 카탈로그를 §13에 고정했다. Word 보강본(2026-11-10)과 유형 id를 맞춘다.

### 12-4 보강 (23~25 유형 선택창)

- **H-FN-23·24·25:** 기존 `FunctionDefinitionTypeSheet`를 **유지**하고, §13의 `sheet_add: true`인 **신규 유형 id·titleKo를 시트 카탈로그에도 추가**한다(실질 중복 제외).
- 시트에 이미 있는 유형(예: 24의 가로선 `hline`)과 겹치는 후보는 시트에 다시 넣지 않고 생성 다양화만 한다.
- **H-FN-26~30·심화:** `quadratic_problem_types.dart` + `showQuadraticProblemTypeDialog`.
- **H-FN-54·54-1:** 선택창 없음, 전체만. 문항 수 **20 / 15**.

### 12-10. Word 보강본과 유형 id 대응

- 개정 Word 경로: `docs/math/revised/개정_H-FN-*.docx` (2026-11-10 보강, 백업 `*.bak_20261110b`).
- 개념 본문·기존 개념연산 B는 유지. 문서 말미 **「유형과 풀이 (보강 2026-11-10)」**에 `kind=new` 유형만 추가.
- 각 신규 유형 제목 옆 `〔id: …〕`가 §13 id와 동일하다.
- 박스 묶음: `/workspace/fn_general_word_20261110/함수일반_Word_보강_20261110.zip`.


### 12-11. 유형 다양성 기준 (공통, 2026-11-10)

다음 칸 이식·보강에도 동일 적용. 상세 단독본: `docs/codex/_diversity_standard.md` (박스 `/workspace/codex/_diversity_standard.md`).

1. 고정 문항만 쓰는 유형 금지 → **생성기 + 고정 문항 혼합**.
2. 묻는 방식 **3~4가지 이상**(숫자만 바꾼 동일 발문은 1가지).
3. 다회차 고유 stem **유형당 ≥30** (태그·라벨만 다른 stem은 같은 꼴).
4. 한 회차 stem 중복 **0**. 기본 20, 범위 10~40, 5 단위 선택.
5. 그래프 모양 다양화(직선·꺾은선·포물선·원·세로선·끊긴 점 등) + 함수 판정 **정답 유일** 검증.
6. 숫자는 정수·간단 분수, 문제/보기는 **문어체**. 대화 해설은 해요체.
7. 정답 슬롯: 번호별 개수차 ≤1, 3연속 금지, 2연속 ≤2, 주기 금지.
8. 회귀 테스트 필수(고유 stem·회차 중복 0·슬롯·Word 스냅샷·정답 유일성).
9. TypeSheet **통과 표시 UI 유지**(유형별 9/10·최근 점수).

10. **전체 풀이 기본 20, 10~40, 5 단위 선택.** 문항 수는 count 파라미터(기본 20). TypeSheet에서 학생이 고른다.
11. **유형 최대 분산:** 전체 모드(11유형)를 고르게 배분(20문항이면 유형당 1~2개). 같은 유형 안·단일 유형 회차에서는 묻는 방식을 분산한다.
12. **H-FN-23 해금은 전체 풀이 20문항 이상 A/S**(`typeId == null`, count≥20)일 때만 `recordIfBest`. 유형 선택·19문항 이하 점수는 해금에 쓰지 않는다. 유형별 9/10 표시는 학습용. 이미 해금된 bestScores는 유지. (H-FN-24·25는 이번 변경 범위 밖, 기존 allPassed 유지.)


**H-FN-23 실측 예시(태그 정규화):** map_table 258, codomain 446, model 34, def 32, names 189, expr 365, graph 45(스케치 11), yesGraph 53(스케치 13), rational 112, piece 93, value 668. 회차 중복 0·슬롯·게이트·analyze 0. 상세표: `docs/codex/_diversity_standard.md`.


---

## 13. 부록 — 확정 유형 카탈로그 (2026-11-10)

출처: 개정 Word B 제목 + 후보안의 **확인된** 모의·내신 근거(상문·신목·잠신 내신 분석, intomath, EBSi 학평 PDF). 일반적빈출(미확인)만으로 넣은 유형 없음.

필드: id / titleKo / goal / kind(`word_b`|`new`) / weight(최소 등장) / params(깔끔한 수·범위) / mis(대표 오개념). 23~25의 `sheet_add`는 TypeSheet 추가 여부.

### H-FN-23 · 함수의 정의 (확정 5유형)

> FunctionDefinitionTypeSheet 기존 9유형 유지 + map_table_fn, codomain_range_myth 추가.

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `fn_identify` | 함수 알아보기 (대응 · 식 · 구간식) | 개념판정 | word_b | ≥2 | 유한집합·일차·구간식 | 대응만 있으면 함수 | — |
| `domain_codomain_range` | 정의역 · 공역 · 치역 (함숫값 · 정의역 조건) | 계산·미지수조건 | word_b | ≥2 | 정수 함숫값 | 공역=치역 | — |
| `condition_count` | 조건으로 정하기 · 함수의 개수 세기 | 역구성·개수세기 | word_b | ≥1 | 집합 크기≤5 | 조건 무시 | — |
| `map_table_fn` | 대응표로 함수 여부 판정 | 개념판정 | new | ≥1 | 원소 3~4 | 한 x에 두 y | Y |
| `codomain_range_myth` | 공역과 치역 구분 | 개념판단·반례 | new | ≥1 | 유한 공역 | 공역=치역 | Y |

### H-FN-24 · 일대일함수 (확정 6유형)

> 시트 6유형 유지 + oto_mono, oto_slope 추가. 가로선은 기존 hline과 중복이라 시트 추가 없음.

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `oto_judge` | 일대일함수 판정 (대응 · 〈보기〉 · 식) | 개념판정 | word_b | ≥2 | 대응·식 | 대응과 혼동 | — |
| `oto_two_lines` | 두 직선으로 이루어진 함수의 일대일 조건 | 미지수조건 | word_b | ≥1 | 기울기 정수 | 경계 미검산 | — |
| `oto_quad_domain` | 이차함수의 정의역을 제한해 일대일함수 만들기 | 역구성 | word_b | ≥1 | 꼭짓점 정수 | 축 양쪽 | — |
| `oto_count` | 일대일함수의 개수 세기 | 개수세기 | word_b | ≥1 | n≤4 | 순열 혼동 | — |
| `oto_mono` | 증가·감소와 일대일 | 개념판정 | new | ≥1 | 일차 a≠0 | 감소면 비일대일 | Y |
| `oto_slope` | 일차함수가 일대일이 되는 기울기 조건 | 미지수조건 | new | ≥1 | a 정수 | a=0 허용 | Y |

### H-FN-25 · 일대일대응 (확정 6유형)

> 시트 6유형 유지 + bij_range_eq, bij_shrink_codomain 추가.

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `bij_judge` | 일대일대응 판정 (대응 · 〈보기〉 · 식) | 개념판정 | word_b | ≥2 | 유한·일차 | 일대일만 확인 | — |
| `bij_linear_quad_const` | 일차함수와 이차함수의 상수 결정 | 역구성 | word_b | ≥1 | 정수 | 치역 미확인 | — |
| `bij_piece` | 구간식의 일대일대응 | 미지수조건 | word_b | ≥1 | 경계 정수 | 경계 중복 | — |
| `bij_count` | 일대일대응의 개수 | 개수세기 | word_b | ≥1 | n≤4 | 일대일 개수와 혼동 | — |
| `bij_range_eq` | 치역과 공역이 같은지 확인 | 개념판정 | new | ≥1 | 일차 a≠0 | 일대일=대응 | Y |
| `bij_shrink_codomain` | 공역을 줄여 일대일대응 만들기 | 역구성 | new | ≥1 | x², x≥0 | 공역을 실수로 둠 | Y |

### H-FN-26 · 상수함수 (확정 6유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `const_judge_coeff` | 상수함수 판정과 계수 결정 | 개념판정·역구성 | word_b | ≥2 | 다항 | 한 점만 확인 |  |
| `const_count` | 상수함수의 개수 | 개수세기 | word_b | ≥1 | |Y|≤5 | 전체 개수 |  |
| `const_compose` | 상수함수와 합성 | 합성역함수 | word_b | ≥1 | 상수 c | 순서 |  |
| `const_vs_oto` | 상수함수와 일대일 관계 | 개념판정 | new | ≥1 | 보기 | 상수를 일대일로 |  |
| `const_coeff_all` | 모든 x에서 함숫값이 같게 하는 계수 | 역구성 | new | ≥1 | 이차 | 한 점 대입 |  |
| `const_compose_value` | 합성 결과가 상수인 값 구하기 | 계산 | new | ≥1 | 정수 | 안쪽만 계산 |  |

### H-FN-27 · 항등함수 (확정 5유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `id_judge_coeff` | 항등함수 판정과 계수 결정 | 개념판정·역구성 | word_b | ≥2 | 일차 | −x를 항등 |  |
| `id_count` | 항등함수와 함수의 개수 | 개수세기 | word_b | ≥1 | 유한 | 상수 혼동 |  |
| `id_compose` | 항등함수와 합성 | 합성역함수 | word_b | ≥1 | I | 교환 |  |
| `id_compose_property` | 항등함수와 합성 성질 | 개념판정 | new | ≥1 | 보기 | I∘f≠f |  |
| `id_ff_identity` | 두 번 합성하면 항등인 함수 | 역구성·계산 | new | ≥1 | c−x | f∘f=f |  |

### H-FN-28 · 합성함수 (확정 7유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `comp_value` | 합성한 함숫값 구하기 | 계산 | word_b | ≥2 | 정수 | 순서 반대 |  |
| `comp_expr` | 합성함수의 식 구하기 | 역구성 | word_b | ≥1 | 일차 | 괄호 |  |
| `comp_domain_count` | 정의역 조건과 개수 | 미지수조건·개수세기 | word_b | ≥1 | 일차 조건 | 포함관계 |  |
| `comp_order_compare` | 합성 순서 비교 | 계산·반례 | new | ≥2 | 일차 | 왼쪽부터 |  |
| `comp_commute_const` | f∘g=g∘f가 되는 상수 | 미지수조건 | new | ≥1 | 일차 | 상수항 무시 |  |
| `comp_table` | 대응표로 합성값 추적 | 계산 | new | ≥1 | 표 | 바깥부터 |  |
| `comp_repeat_basic` | 간단한 반복 합성 | 계산 | new | ≥1 | x+k | 한 번만 |  |

### H-FN-29 · 역함수 (확정 6유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `inv_value_expr` | 역함수의 값과 식 | 계산·역구성 | word_b | ≥2 | 일차 | 1/f |  |
| `inv_compose` | 합성과 역함수 | 합성역함수 | word_b | ≥1 | I | 순서 |  |
| `inv_graph_yx` | 그래프와 직선 y=x | 그래프읽기 | word_b | ≥1 | 점 | x축 대칭 |  |
| `inv_restrict_domain` | 역함수가 존재하도록 정의역 정하기 | 역구성 | new | ≥1 | x²,x≥0 | 정의역 미제한 |  |
| `inv_of_compose` | 합성함수의 역함수 | 합성·계산 | new | ≥1 | 일차 | 순서 유지 |  |
| `inv_swap` | 함숫값과 역함숫값의 관계 | 개념판정·계산 | new | ≥1 | 정수 | f와 f⁻¹ 혼동 |  |

### H-FN-30 · 함수 일반 종합 (확정 6유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `rev_judge_view` | 개념 판정과 〈보기〉 종합 | 개념판정 | word_b | ≥2 | 보기 | 용어 혼동 |  |
| `rev_comp_inv` | 합성과 역함수 종합 | 합성역함수 | word_b | ≥1 | 일차 | 순서 |  |
| `rev_cond_count` | 조건에서 함수 결정과 개수 | 역구성·개수세기 | word_b | ≥1 | 유한 | 조건 누락 |  |
| `rev_inv_of_comp` | 합성의 역함수 성질 적용 | 합성 | new | ≥1 | 일차 | 순서 |  |
| `rev_unknown` | 조건으로 함숫값 구하기 | 미지수조건 | new | ≥1 | 역함수 존재 | 존재 조건 무시 |  |
| `rev_meet_yx` | 함수와 직선 y=x의 교점 | 그래프읽기·계산 | new | ≥1 | 일차 | y절편만 봄 |  |

### H-FN-23-1 · 함수의 정의 [심화] (확정 5유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `adv_piece_fn` | 구간식이 함수가 될 조건 | 미지수조건 | word_b | ≥2 | 경계 | 경계 미일치 |  |
| `adv_dom_range_coeff` | 정의역·치역으로 계수 결정 | 역구성 | word_b | ≥1 | 정수 | 치역 방향 |  |
| `adv_cond_fn_count` | 조건부 함수의 개수 | 개수세기 | word_b | ≥1 | 유한 | 중복 |  |
| `adv_disc_still_fn` | 불연속이어도 함수인 경우 | 개념판단·반례 | new | ≥1 | 구간식 | 끊기면 비함수 |  |
| `adv_boundary_include` | 경계 포함에 따른 함수 여부 | 미지수조건 | new | ≥1 | 등호 | 등호 무시 |  |

### H-FN-24-1 · 일대일함수와 일차함수의 관계 [심화] (확정 5유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `adv_oto_boundary` | 일대일함수 판정 (경계 · 등호 · 방향 · 유한 정의역) | 개념판정 | word_b | ≥2 | 경계 | 등호 |  |
| `adv_oto_coeff_range` | 계수·상수 범위 구하기 | 미지수조건 | word_b | ≥1 | 정수 | 부등식 방향 |  |
| `adv_oto_abs_finite` | 절댓값 · 유한 정의역 · 세 구간 | 미지수조건 | word_b | ≥1 | 절댓값 | 기울기 부호 |  |
| `adv_oto_finite_count` | 유한 정의역에서 일대일 개수 | 개수세기 | new | ≥1 | n≤5 | 전체 함수 |  |
| `adv_oto_eq_break` | 등호 때문에 일대일이 깨지는 경우 | 미지수조건·반례 | new | ≥1 | 구간 | 열린구간만 봄 |  |

### H-FN-24-2 · 일대일함수와 이차함수의 관계 [심화] (확정 5유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `adv_oto_restrict` | 정의역을 제한해서 일대일함수 만들기 | 역구성 | word_b | ≥2 | 축 | 양쪽 |  |
| `adv_oto_quad_line` | 이차함수와 직선이 만나는 일대일함수의 상수 구하기 | 역구성 | word_b | ≥1 | 정수 | 교점 |  |
| `adv_oto_disjoint` | 이어지지 않는 경우의 범위 구하기 | 미지수조건 | word_b | ≥1 | 구간 | 연결 필수 |  |
| `adv_oto_half_axis` | 축의 한쪽만 남겨 일대일 만들기 | 역구성 | new | ≥1 | x≥p | 꼭짓점 포함 혼동 |  |
| `adv_oto_gap_ok` | 조각이 만나지 않아도 일대일인 경우 | 개념판정 | new | ≥1 | 구간 | 연결 필수 오해 |  |

### H-FN-25-1 · 일대일대응과 일차함수의 관계 [심화] (확정 5유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `adv_bij_judge` | 일대일대응인지 판정하기 | 개념판정 | word_b | ≥1 | 조각 | 단사만 |  |
| `adv_bij_const_R` | 일대일대응이 되도록 하는 상수 구하기 (실수 전체) | 역구성 | word_b | ≥2 | 경계 | 공백·겹침 |  |
| `adv_bij_interval` | 정의역과 공역이 구간인 일대일대응 | 미지수조건 | word_b | ≥1 | 끝점 | 끝점 대응 |  |
| `adv_bij_boundary_owner` | 경계를 어느 조각이 갖는지 | 미지수조건 | new | ≥1 | 등호 | 양쪽에 등호 |  |
| `adv_bij_two_piece_const` | 실수 전체 두 조각의 상수 결정 | 역구성 | new | ≥1 | 정수 | 기울기만 맞춤 |  |

### H-FN-25-2 · 일대일대응과 이차함수의 관계 [심화] (확정 5유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `adv_bij_quad_ends` | 이차함수의 정의역·공역 상수 구하기 (반직선·양 끝) | 역구성 | word_b | ≥2 | 끝점 | 양 끝 |  |
| `adv_bij_letter_dom` | 문자가 들어 있는 정의역과 공역 | 미지수조건 | word_b | ≥1 | 문자 | 포함 |  |
| `adv_bij_quad_line` | 이차함수 조각과 직선 조각 (실수 전체) | 역구성 | word_b | ≥1 | 이음 | 겹침 |  |
| `adv_bij_half_line` | 반직선 정의역에서 공역 맞추기 | 역구성 | new | ≥1 | x≥p | 공역을 실수로 |  |
| `adv_bij_convex` | 위로 볼록·아래로 볼록과 공역 | 개념판정 | new | ≥1 | ±(x−p)²+q | 볼록 방향 |  |

### H-FN-27-1 · 상수함수와 항등함수 [심화] (확정 5유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `adv_ci_coeff` | 상수·항등이 되는 계수 조건 | 역구성 | word_b | ≥2 | 유리식 계수 | 약분 전 정의역 |  |
| `adv_ci_compose` | 합성과 상수·항등 | 합성역함수 | word_b | ≥1 | 합성 | 순서 |  |
| `adv_ci_count_intersect` | 개수와 교집합 | 개수세기 | word_b | ≥1 | 유한 | 교집합 |  |
| `adv_ci_rational_const` | 분수꼴이 상수함수가 될 조건 | 역구성 | new | ≥1 | 일차/일차 | 약분 무시 |  |
| `adv_ci_comp_id` | 합성이 항등함수가 되게 하기 | 합성·역구성 | new | ≥1 | 일차 | f∘f=f |  |

### H-FN-28-1 · 합성함수 [심화] (확정 5유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `adv_comp_table_graph` | 표·그래프로 합성 읽기와 반복 합성 | 그래프읽기·계산 | word_b | ≥2 | 표·그래프 | 순서 |  |
| `adv_comp_piece_coeff` | 구간식의 합성과 계수 결정 | 역구성 | word_b | ≥1 | 구간 | 구간 밖 |  |
| `adv_comp_eq_count` | 합성한 방정식의 해와 함수의 개수 | 계산·개수세기 | word_b | ≥1 | 방정식 | 중근 |  |
| `adv_comp_fn` | 반복 합성의 규칙 | 계산 | new | ≥1 | 일차 | 지수와 혼동 |  |
| `adv_comp_graph_read` | 두 그래프로 합성값 읽기 | 그래프읽기 | new | ≥1 | 격자점 | y값을 x로 안 옮김 |  |

### H-FN-29-1 · 역함수 [심화] (확정 5유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `adv_inv_exists` | 역함수가 존재할 조건 | 미지수조건 | word_b | ≥2 | 구간·이차 | 존재 가정 |  |
| `adv_inv_yx_meet` | 직선 y=x 대칭과 교점 | 그래프읽기 | word_b | ≥1 | 교점 | 대칭축 |  |
| `adv_inv_compose` | 역함수와 합성 | 합성역함수 | word_b | ≥1 | 합성 | 순서 |  |
| `adv_inv_self` | 자신과 역함수가 같은 함수 | 역구성 | new | ≥1 | 일차 | 모든 일대일 |  |
| `adv_inv_meet_area` | 함수와 역함수의 교점 | 그래프읽기·계산 | new | ≥1 | 일차 | 두 식 연립만 |  |

### H-FN-53 · 함수일반 실전 [심화] (확정 5유형)

| id | titleKo | goal | kind | weight | params | mis | sheet_add |
|---|---|---|---|---|---|---|---|
| `exam_comp_inv` | 합성·역함수의 값과 식 | 합성역함수·계산 | word_b | ≥2 | 혼합 | 순서 |  |
| `exam_oto_count` | 일대일(대응)과 개수 | 개수세기 | word_b | ≥1 | 구간·유한 | 조건 |  |
| `exam_graph_yx` | 그래프와 직선 y=x | 그래프읽기 | word_b | ≥1 | 대칭 | 교점 |  |
| `exam_multi_cond` | 합성·역함수 다조건 추론 | 합성·미지수조건 | new | ≥1 | 유한 대응 | 일대일 누락 |  |
| `exam_inv_comp_val` | 합성의 역함수 함숫값 | 합성·계산 | new | ≥1 | 일차 | 순서 |  |

### H-FN-54 / H-FN-54-1 배분표 (확정)

| ID | 문항 수 | 선택창 | 배분 |
|---|---:|---|---|
| H-FN-54 | 20 | 없음 | H-FN-23×2, H-FN-24×2, H-FN-25×2, H-FN-26×2, H-FN-27×2, H-FN-28×4, H-FN-29×4, H-FN-30×2 |
| H-FN-54-1 | 15 | 없음 | H-FN-23-1×1, H-FN-24-1×2, H-FN-24-2×1, H-FN-25-1×2, H-FN-25-2×1, H-FN-27-1×1, H-FN-28-1×3, H-FN-29-1×2, H-FN-53×2 |

기본 모의는 23~30의 확정 유형만, 심화 모의는 심화 칸·53의 확정 유형만 섞는다. 4점 초반은 54-1에만.

### Word 보강본 ↔ 유형 id 대응표

| Word 파일 | 신규 id (유형과 풀이 보강 절) |
|---|---|
| `개정_H-FN-23_함수의 정의.docx` | map_table_fn, codomain_range_myth |
| `개정_H-FN-23-1_함수의_정의_심화.docx` | adv_disc_still_fn, adv_boundary_include |
| `개정_H-FN-24_일대일함수.docx` | oto_mono, oto_slope |
| `개정_H-FN-24-1_일대일함수와_일차함수의_관계_심화.docx` | adv_oto_finite_count, adv_oto_eq_break |
| `개정_H-FN-24-2_일대일함수와_이차함수의_관계_심화.docx` | adv_oto_half_axis, adv_oto_gap_ok |
| `개정_H-FN-25_일대일대응.docx` | bij_range_eq, bij_shrink_codomain |
| `개정_H-FN-25-1_일대일대응과_일차함수의_관계_심화.docx` | adv_bij_boundary_owner, adv_bij_two_piece_const |
| `개정_H-FN-25-2_일대일대응과_이차함수의_관계_심화.docx` | adv_bij_half_line, adv_bij_convex |
| `개정_H-FN-26_상수함수.docx` | const_vs_oto, const_coeff_all, const_compose_value |
| `개정_H-FN-27_항등함수.docx` | id_compose_property, id_ff_identity |
| `개정_H-FN-27-1_상수함수와_항등함수_심화.docx` | adv_ci_rational_const, adv_ci_comp_id |
| `개정_H-FN-28_합성함수.docx` | comp_order_compare, comp_commute_const, comp_table, comp_repeat_basic |
| `개정_H-FN-28-1_합성함수_심화.docx` | adv_comp_fn, adv_comp_graph_read |
| `개정_H-FN-29_역함수.docx` | inv_restrict_domain, inv_of_compose, inv_swap |
| `개정_H-FN-29-1_역함수_심화.docx` | adv_inv_self, adv_inv_meet_area |
| `개정_H-FN-30_함수_일반_종합.docx` | rev_inv_of_comp, rev_unknown, rev_meet_yx |
| `개정_H-FN-53_함수일반_실전_심화.docx` | exam_multi_cond, exam_inv_comp_val |

