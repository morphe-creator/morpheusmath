# 적분 지도 진도순 재배치 계획 (2026-11-13)

상태: **실행함 (2026-11-13).** 사용자 확인(구버전 행 없음, 제목 번호 맞춤, 심화는 「적분N [심화]」, 기록 있는 칸 재잠금 방지, 구판 정리 검토 2026-12-13)을 반영해 재배치했다. 커밋·삭제는 하지 않았다.  
근거: `docs/codex/integral26_port_plan_20261112.md`, `docs/codex/worklog_integral26_port_20261112.md`, `docs/codex/math_edit_map.md`, `lib/features/math_training/data/high_calculus_levels.dart`.  
선례: 미분은 `_orderHighCalculusLevels`의 `derivativeOrder`로 ID를 유지한 채 지도 위치·번호만 다시 매겼다(`test/derivative_map_order_test.dart`).

## 0. 핵심 결론 (구버전 묶음)

사용자 요청은 「새 내용을 진도순으로 앞에 두고, Word 대응이 없는 옛 내용만 뒤쪽 구버전 묶음으로 빼 두었다가 1~2개월 뒤 정리」였다. 코드를 보면 **구버전 지도 칸으로 둘 옛 단원 ID는 없다.**

- 옛 앱 단원 `H-INT-01`~`12`는 모두 신판 Word에 주제가 대응되어, **같은 ID로 내용이 교체**되었다. 구판 Word는 이미 `docs/math_operations/levels/창고/20261112_H-INT_적분_구판_01` … `_12`에 있다.
- 새 주제만 새 ID(`H-INT-13`, `14`, `14-1`, `15`, `15-1`, `16`, `17`, `17-1`, `18`, `18-1`, `19`, `19-1`, `20`, `20-1`)를 받아, 지금 지도 임시 번호 13~26(행 끝)에 있다.
- 따라서 `H-INT-01`을 구버전 칸으로 옮기면, 옮기는 것은 옛 내용이 아니라 **이미 교체된 신판 「부정적분의 뜻」**이다. ID를 바꾸지 않는다는 원칙과도 어긋난다.
- 구판 생성기·이론 본문(`high_calculus_problem_generator.dart`의 `_int1At`~`_int12At`, `high_calculus_integral_theory_pages.dart`의 `_int01()`~`_int12()`)은 앱 학습 경로가 아니라 구판 테스트용으로 파일에 남아 있다. 지도 칸이 아니다.

**권장안:** 26개 신판 단원만 Word 01~26 순으로 재배치한다. 구버전 행은 만들지 않는다. 구판 코드와 창고 Word는 1~2개월 동안 그대로 두고, 기한이 되면 확인을 받은 뒤 창고로 정리한다. 「곧 정리될 예전 단원」 안내는 구버전 칸을 만들 때에만 붙인다.

구버전 행을 꼭 지도에 두려면 옛 생성기를 가리키는 **새 ID**가 필요하다. 진도는 이어지지 않고, ID 유지 원칙과도 겹친다. 권장하지 않는다.

---

## 1. 정의 위치 (파일·줄)

### 1.1 지도 순서와 표시 번호 (`levelNumber`)

| 위치 | 역할 |
|---|---|
| `lib/features/math_training/data/high_calculus_levels.dart` 71~127행 `_orderHighCalculusLevels` | 극한·미분은 `limitOrder`·`derivativeOrder`로 다시 매기고 1부터 번호를 붙인다. **적분 `integralOrder`는 아직 없다.** 117~126행에서 `H-LIM`/`H-CONT`/`H-DER`가 아닌 나머지(적분 전부)를 `_calc` 리스트 순서 그대로 붙이고, `n`도 다시 매기지 않는다. |
| 같은 파일 141행 `highCalculusSkillLevels` | 위 함수의 결과. 현재 적분은 01~12 다음 13, 14, 14-1, …, 20-1. |
| 같은 파일 5~39행 `_calc`, 적분 블록 약 610~878행 | ID, 제목, `n`(현재 임시 번호), `isAdvanced`/`advancedOf`, `kind`(모의만 `mock`). |
| 같은 파일 42~68행 `_renumberHighCalculusLevel` | ID·심화·모의 속성은 그대로 두고 `levelNumber`만 바꾼다. 미분과 동일. |
| `lib/features/math_training/data/skill_levels.dart` 37~64행, 269~272행 | `allSkillLevels`에 `highCalculusSkillLevels`가 들어 있다. `levelsForTabAndBand`도 이 순서를 따른다. |
| `lib/features/math_training/domain/curriculum_progress_tree.dart` 106~115행 `_byCategory`, 632~636행 적분 레인 | 미적분Ⅰ 탭 「적분」 줄은 `OperationCategory.integral`을 `allSkillLevels` 등장 순으로 모은다. 적분만 다시 매기면 이 줄 순서도 따라온다. 레인 분리를 바꾸지 않으면 이 파일은 수정하지 않아도 된다. |
| `lib/features/math_training/presentation/skill_tree/skill_tree_map.dart` 742~745행 `_nodeLabel` | 칸 라벨은 `Lv${level.levelNumber}`(심화면 `LvN 심화`). 번호는 `_orderHighCalculusLevels`가 붙인 값이다. |

### 1.2 해금(잠금) 순서

해금은 **저장된 해금 집합이 아니라**, 앞 칸 클리어(최고 점수 존재)로 **그때그때 계산**한다.

| 위치 | 역할 |
|---|---|
| `lib/features/math_training/domain/math_level_progression.dart` 4~31행 `isMathLevelUnlocked` | 기본 칸: 목록에서 바로 앞의 `implemented && !isAdvanced` 칸이 클리어되어야 연다. 심화 칸: 체인에 들어가지 않고 `advancedOf` 부모만 본다(`H-FN-27-1` 예외는 적분과 무관). **이미 클리어한 칸을 다시 잠그지 않는 보호는 없다.** |
| `skill_tree_map.dart` 35~64행 `_mathRowUnlocked` / `_mathLevelCleared` | 클리어 = `bestScores[levelId] != null`. `directUnlocks`·숙제 세션이면 통과. 그다음 `isMathLevelUnlocked`. |
| `skill_tree_map.dart` 1022~1026행 `_ProgressLaneColumn` | 진도 트리 해금 범위는 **레인(「적분」 줄) 안**이다. 첫 적분 칸(`H-INT-01`)은 미분이 끝나지 않아도 줄 안에서는 열린다. |
| `lib/features/study_plan/data/math_study_plan_adapter.dart` 26~36행 | 학습 계획은 **미적분 탭 전체**(`levelsForTabAndBand`)로 해금을 본다. 첫 적분의 선수는 탭에서 적분 앞에 있는 마지막 기본 칸(현재 고3 확장 `H-DER-07-H3`)이다. 적분의 첫 칸이 `H-INT-01`로 남으면 이 관계는 그대로다. |
| `lib/features/math_training/domain/practice_unlock_policy.dart`, `integral_practice.dart` 290행 근처 | 지도 체인이 아니라, 유형을 고르지 않은 채 20문항 이상 A/S일 때만 클리어 기록을 남긴다. 재배치와 무관. |

### 1.3 별 표식·심화·모의

| 위치 | 역할 |
|---|---|
| `_calc(..., isAdvanced, advancedOf, kind)` | 심화: `14-1`→14, `15-1`→15, `17-1`→17, `18-1`→18, `19-1`→19, `20-1`→20. 모의: `H-INT-20`, `H-INT-20-1`만 `SkillLevelKind.mock`. |
| `lib/features/math_training/data/concept_revised_ids.dart` 10~36행 `integralPorted` | 신판 별 표식. **ID 기준**이라 재배치만으로는 고칠 필요 없다. |
| `lib/features/math_training/domain/grading_calculator.dart` | `SkillLevelKind { normal, exam, mock }`, `isAdvanced`, `conceptRevised`. 구버전/은퇴 플래그는 **아직 없다.** |
| `lib/features/math_training/domain/math_completion_rate.dart` 12행 | 완료율은 `implemented && !isAdvanced`. 모의 `H-INT-20`(기본)은 포함. 재배치 후에도 기본(+모의) 20칸. |
| `lib/features/math_training/services/math_worksheet_export_policy.dart` 11~32행 | `H-INT-*`는 Word 학습지 내보내기 제외. ID 접두어 기준이라 수정 없음. |
| `lib/features/math_training/domain/curriculum_placement.dart` 503~507행 근처 | `H-INT-` → 미적분Ⅰ·적분. ID 접두어 기준이라 수정 없음. |

### 1.4 진단·추천 풀

앱에 수학 진단 풀 구현은 아직 없고, 설계만 `math_diagnostic_design_20261113.md`에 있다. 설계의 자격 조건:

`implemented && !isAdvanced && kind == SkillLevelKind.normal`

심화·모의·시험은 v1에서 빠진다. 구버전 칸을 나중에 만들면 같은 필터에 `!isLegacy`(가칭)를 더하거나, `implemented: false`로 두면 된다. **지금 26개 신판 ID를 풀에서 빼면 안 된다.** 빠지는 것은 심화 6칸과 모의 2칸뿐이다.

---

## 2. 대응표 (Word → 앱 ID → 현재 번호 → 제안 번호)

「현재」는 `_calc`의 `n`이자 지금 적분 줄의 표시 번호다. 「제안」은 Word 진도순으로 1부터 다시 매긴 번호다. ID는 바꾸지 않는다.

| Word | 단원 | 앱 ID | 현재 | 제안 | 속성 | 비고 |
|---:|---|---|---:|---:|---|---|
| 01 | 부정적분의 뜻 | H-INT-01 | 1 | 1 | 기본 | 옛 ID 재사용, 내용 교체 |
| 02 | 다항함수의 부정적분 | H-INT-02 | 2 | 2 | 기본 | 동일 |
| 03 | 부정적분의 성질 | H-INT-03 | 3 | 3 | 기본 | 동일 |
| 04 | 도함수로 함수 구하기 | H-INT-13 | 13 | 4 | 기본 | 새 ID, 지금 행 끝 |
| 05 | 관계식·구간식으로 함수 구하기 | H-INT-14 | 14 | 5 | 기본 | 새 ID |
| 06 | 부정적분과 함수 결정 [심화] | H-INT-14-1 | 15 | 6 | 심화(`advancedOf: H-INT-14`) | 새 ID |
| 07 | 정적분의 뜻 | H-INT-04 | 4 | 7 | 기본 | 옛 ID 재사용, 내용 교체 |
| 08 | 다항함수의 정적분 | H-INT-05 | 5 | 8 | 기본 | 동일 |
| 09 | 미적분학의 기본정리 | H-INT-06 | 6 | 9 | 기본 | 동일 |
| 10 | 정적분의 성질 | H-INT-07 | 7 | 10 | 기본 | 동일 |
| 11 | 구간별·절댓값·대칭·주기 함수의 정적분 | H-INT-15 | 16 | 11 | 기본 | 새 ID |
| 12 | 정적분 계산 종합 [심화] | H-INT-15-1 | 17 | 12 | 심화(`H-INT-15`) | 새 ID |
| 13 | 정적분으로 정의된 함수 | H-INT-08 | 8 | 13 | 기본 | 옛 ID 재사용 |
| 14 | 정적분을 포함한 등식 | H-INT-16 | 18 | 14 | 기본 | 새 ID |
| 15 | 정의된 함수의 극값·최대최소·극한 | H-INT-17 | 19 | 15 | 기본 | 새 ID |
| 16 | 정적분으로 정의된 함수 [심화] | H-INT-17-1 | 20 | 16 | 심화(`H-INT-17`) | 새 ID |
| 17 | 곡선과 x축 사이의 넓이 | H-INT-09 | 9 | 17 | 기본 | 옛 ID 재사용 |
| 18 | 두 곡선 사이의 넓이 | H-INT-10 | 10 | 18 | 기본 | 동일 |
| 19 | 접선과 넓이·넓이가 같은 경우 | H-INT-18 | 21 | 19 | 기본 | 새 ID |
| 20 | 넓이 활용 [심화] | H-INT-18-1 | 22 | 20 | 심화(`H-INT-18`) | 새 ID |
| 21 | 속도와 거리 | H-INT-11 | 11 | 21 | 기본 | 옛 ID 재사용 |
| 22 | 방향 전환·되돌아옴·속도 그래프·던진 물체 | H-INT-19 | 23 | 22 | 기본 | 새 ID |
| 23 | 속도와 거리 [심화] | H-INT-19-1 | 24 | 23 | 심화(`H-INT-19`) | 새 ID |
| 24 | 적분 종합 | H-INT-12 | 12 | 24 | 기본 | 옛 ID 재사용 |
| 25 | 적분 통합 모의 (기본 20문항) | H-INT-20 | 25 | 25 | 모의(`kind: mock`) | 새 ID, 번호는 우연히 동일 |
| 26 | 적분 통합 모의 [심화 15문항] | H-INT-20-1 | 26 | 26 | 심화 모의(`H-INT-20`) | 새 ID, 번호 동일 |

**Word 대응이 없는 옛 전용 ID (구버전 후보): 없음.**  
구판 내용은 창고 Word와 구판 생성기·이론 경로에만 남아 있다.

제목의 「적분N」은 지금 ID 번호를 따른다. 예: `H-INT-04` = 「적분4 (정적분의 뜻)」, 재배치 후 표시는 `Lv7`. 번호를 그대로 두면 `Lv7 적분4`가 되어 헷갈린다. **제목 숫자도 Word/지도 번호에 맞추는 것을 권장한다.**  
예: `H-INT-13` → 「적분4 (도함수로 함수 구하기)」, `H-INT-04` → 「적분7 (정적분의 뜻)」, `H-INT-14-1` → 「적분6 (부정적분과 함수 결정) [심화]」.

---

## 3. 제안 지도 순서와 코드 변경 계획

### 3.1 새 적분 줄 순서 (ID, 바꾸지 않음)

```
H-INT-01, H-INT-02, H-INT-03,
H-INT-13, H-INT-14, H-INT-14-1,
H-INT-04, H-INT-05, H-INT-06, H-INT-07,
H-INT-15, H-INT-15-1,
H-INT-08, H-INT-16, H-INT-17, H-INT-17-1,
H-INT-09, H-INT-10, H-INT-18, H-INT-18-1,
H-INT-11, H-INT-19, H-INT-19-1,
H-INT-12, H-INT-20, H-INT-20-1
```

`levelNumber`는 위 순서대로 1~26. 심화는 체인에서 건너뛰므로 **기본 해금 체인**은 다음과 같다.

```
01 → 02 → 03 → 13 → 14 → 04 → 05 → 06 → 07 → 15
 → 08 → 16 → 17 → 09 → 10 → 18 → 11 → 19 → 12 → 20
```

심화는 부모만 클리어하면 열린다(예: 14가 열리면 14-1). 모의 기본(`H-INT-20`)의 선수는 `H-INT-12`(적분 종합)이다.

### 3.2 손댈 파일과 내용

실제 작업 시 앱 코드는 `.bak_20261113` 백업 후 수정한다. 이번 계획 단계에서는 코드를 고치지 않는다. ColorBurst·미분 파일·커밋·삭제는 하지 않는다.

1. **`high_calculus_levels.dart` (주 변경)**  
   - `derivativeOrder` 아래에 `integralOrder`를 위 3.1 순서로 추가한다. 미분 목록은 읽기만 하고 고치지 않는다.  
   - `_orderHighCalculusLevels`의 「나머지 그대로 붙이기」(117~126행)를, 적분은 `integralOrder`로 `_renumberHighCalculusLevel(..., i+1)` 하게 바꾼다. 적분 외 나머지가 있으면 그 뒤에 둔다(지금은 적분뿐이다).  
   - `_calc`의 `n`은 함수가 덮어쓰므로 필수는 아니지만, 읽기 쉽게 제안 번호로 맞춰 둔다.  
   - **권장:** `titleKo`/`titleEn`의 「적분N / Int N」을 제안 번호에 맞춘다. ID 문자열은 그대로.  
   - `isAdvanced`, `advancedOf`, `kind`, `implemented`는 그대로.

2. **`curriculum_progress_tree.dart`**  
   - 권장안(구버전 행 없음)에서는 수정 없음. `_byCategory`가 새 순서를 따른다.

3. **`math_level_progression.dart` (권장, 해금 보호)**  
   - 현재 칸이 이미 클리어면 `true`를 반환하게 한다. 새 칸이 체인 중간에 끼어도, 예전에 클리어한 `H-INT-04`~`12`가 다시 잠기지 않는다.  
   - 새 학생은 새 체인을 그대로 따른다.  
   - 학습 계획 어댑터도 이 함수를 쓰므로 같이 보호된다.  
   - 미분 재배치 때도 같은 공백이 있었으므로, 적분만이 아니라 공통 보호로 두는 편이 안전하다.

4. **수정하지 않는 것 (ID 기준이라 순서만 바뀌면 됨)**  
   `integral_practice.dart`(handles), `concept_revised_ids.dart`, 은행·생성기·이론, `curriculum_placement.dart`, 학습지 정책, `math_study_plan_adapter.dart`(함수 시그니처). 구판 생성기·이론 경로도 삭제하지 않는다.

5. **문서 (재배치 실행 시)**  
   - `docs/codex/math_edit_map.md` 서문 36행 근처(「행 끝에 붙였고 01~12 번호는 그대로」)와 적분 표 번호 열(약 548~573행)을 제안 번호·제목에 맞게 고친다. 기존 파일은 `.bak_20261113`으로 백업.  
   - `docs/codex/integral26_port_plan_20261112.md` §4·§7, `worklog_integral26_port_20261112.md` 재개 지점에 「지도 재배치 완료」를 적는다.  
   - 이 계획 파일은 실행 후 상태만 갱신한다.

### 3.3 진도·별·잠금에 미치는 영향

- **별·최고 점수·클리어 기록:** ID로 저장되므로 유지된다. 같은 학생이 「정적분의 뜻」(`H-INT-04`)에서 받은 별은, 칸이 Lv4에서 Lv7로 옮겨져도 그 ID에 남는다.  
- **별 표식(concept revised):** ID 집합 그대로.  
- **새 학생:** Word 순서대로 03 다음에 「도함수로 함수 구하기」(`H-INT-13`)가 열린다.  
- **옛 경로(01→12)를 클리어한 학생, 보호 없음:** `H-INT-04`의 새 선수는 `H-INT-14`이다. 14를 아직 안 풀었으면, 이미 클리어한 「정적분의 뜻」이 **다시 잠긴다.** `08`·`09`·`10`·`11`·`12`도 각각 앞에 끼어 든 새 칸(`16`·`17`·`18`·`19`)을 안 풀면 잠긴다.  
- **권장 보호(이미 클리어한 칸은 열어둠):** 예전에 연 칸은 그대로 들어가고, 새 칸은 새 체인으로 연다. 예: 01~12를 다 클리어한 학생은 04~12에 계속 들어가고, `H-INT-13`은 선수 `H-INT-03`이 이미 클리어라 바로 열린다. 14는 13을 클리어해야 한다.

### 3.4 진단 풀 (`allSkillLevels`)에서 구버전을 빼는 방법

지금 구버전 칸이 없으므로 풀에서 뺄 ID는 없다. 진단이 나중에 붙을 때는 설계대로 `implemented && !isAdvanced && kind == normal`이면 된다. 구버전 칸을 나중에 만들 때에만 은퇴 플래그 또는 `kind`/`implemented`로 제외한다. 추천·학습 계획 목록도 같은 조건을 쓰면 된다.

### 3.5 고칠 테스트

`flutter test`만 쓰고, 미분 실패 테스트(H-DER-08·18·19)는 손대지 않는다.

| 테스트 | 이유 |
|---|---|
| **`test/high_calculus_continuity_test.dart` 150~160행** | 지금 「적분 목록 앞 12개가 `H-INT-01`~`12`이고 `levelNumber`가 1~12」라고 단언한다. 재배치 후 깨진다. 26개 전체 순서·번호 단언으로 바꾼다. 40행 `H-DER-12`가 `H-INT-01`보다 앞이라는 검사는, 첫 적분이 여전히 `H-INT-01`이면 통과한다. |
| **새 `test/integral_map_order_test.dart`** | `derivative_map_order_test.dart`와 같은 모양. 3.1 순서, 번호 1~26, 심화 부모, 모의 `kind`, 「심화는 다음 기본 칸을 막지 않음」, 권장 보호를 넣었다면 「클리어한 칸은 선수가 비어도 열림」. |
| `test/integral_unlock_test.dart` | handles·유형 개수라 보통 수정 없음. |
| `test/integral_p1_port_test.dart`, `integral_p2_port_test.dart`, `concept_revised_mark_test.dart` | ID 기준. 번호 단언이 있으면 확인만. |
| 구판 `high_calculus_integral_test.dart` 등 | 생성기 경로·키워드 검사. 지도 순서와 무관하면 그대로. |

실행 묶음(안): `flutter test test/integral_map_order_test.dart test/high_calculus_continuity_test.dart test/derivative_map_order_test.dart test/integral_unlock_test.dart test/integral_p1_port_test.dart test/integral_p2_port_test.dart test/concept_revised_mark_test.dart` 그리고 analyze 0. 미분 파일을 건드리지 않았는지만 `derivative_map_order_test`로 확인한다.

---

## 4. 위험 (기존 진도·잠금)

1. **중간 삽입으로 인한 재잠금 (가장 큼).** 해금이 실시간 계산이라, 보호를 넣지 않으면 01~12를 끝낸 학생이 새 선수(`13`·`14`·`15`·`16`·`17`·`18`·`19`) 때문에 이미 클리어한 뒤쪽 칸에 못 들어간다. **이미 클리어한 칸은 열어 두는 보호를 권장한다.**  
2. **표시 번호·제목 불일치.** 번호를 제목에 안 맞추면 `Lv7 적분4`처럼 보인다. 맞추면 「예전에 적분4였던 정적분의 뜻」이 「적분7」이 된다. 업데이트 안내가 필요하다. 진도 데이터는 ID라 안전하다.  
3. **학습 계획 탭 전체 해금.** 적분 첫 칸이 `H-INT-01`이면 미분→적분 연결은 그대로다. 적분 줄 안의 재잠금은 1번과 같다.  
4. **클리어 조건은 그대로.** 유형을 고르지 않은 20문항 A/S. 재배치가 클리어를 지우지 않는다.  
5. **완료율.** 분모(기본+모의 20)는 같다. 이미 클리어한 칸은 그대로 센다.  
6. **구판 경로.** 학습은 `IntegralBank`로 간다. 구판 테스트를 지우지 않으면 구판 생성기를 당장 삭제하지 않는다.  
7. **범위 밖.** 미분 `derivativeOrder`, ColorBurst, 커밋·빌드·배포는 이 작업에서 하지 않는다.

---

## 5. 확인 결과와 정리 일정

2026-11-13 사용자 확인으로 권장안을 모두 반영해 실행했다.

1. 구버전 지도 행 없음. 신판 26칸만 Word 순으로 재배치.
2. 제목의 「적분N」·`Int N`을 Word/지도 번호에 맞춤.
3. 이미 기록이 있는 단원은 `isMathLevelUnlocked`에서 재잠금하지 않음.
4. 심화 제목은 「적분N (주제) [심화]」로 통일.
5. **구판 생성기·이론 코드와 창고 Word 정리 검토: 2026-12-13 전후.** 그때 다시 확인한 뒤에 옮긴다.

백업은 `.bak_20261113intmap`. 커밋하지 않음.
