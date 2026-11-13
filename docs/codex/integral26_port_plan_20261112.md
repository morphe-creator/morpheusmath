# 적분 26단원 신판 Word → 앱 이식 계획 (2026-11-12)

원본: `C:\Users\janghwi\OneDrive\바탕 화면\모페스쿨\Word_20261110\적분_26단원\` (26개 + `적분_설계안_v2.docx`)
앱 사본: `docs\math_operations\levels\고등\적분\01. 부정적분의 뜻.docx` … `26. 적분 통합 모의 [심화 15문항].docx`
선례: 미분 신판 이식(`derivative_practice.dart` / `derivative_bank.dart` / `derivative_fixed_p1.dart` / `derivative_generators_p1.dart` / `derivative_theory_p1.dart`).

> 26개 Word가 모두 있다. 처음 목록에서 06·12·16·20·23·26이 빠져 보였던 것은 PowerShell `Copy-Item`이 파일명의 `[심화]`를 와일드카드로 읽어 조용히 건너뛴 탓이다(`-LiteralPath`로 해결).

## 1. ID 대응 (설계안 v2 트리 = Word 파일 순서)

기존 ID는 번호를 바꾸지 않는다. 단원이 맞는 곳은 H-INT ID를 그대로 쓰고, 새 단원은 미분처럼 새 ID를 붙인다(★ = 새 ID, 아직 레벨 등록 전).

| Word | 단원 | ID | 비고 |
|---|---|---|---|
| 01 | 부정적분의 뜻 | H-INT-01 | **이식 완료** |
| 02 | 다항함수의 부정적분 | H-INT-02 | **이식 완료** |
| 03 | 부정적분의 성질 | H-INT-03 | **이식 완료** |
| 04 | 도함수로 함수 구하기 | ★H-INT-13 | **이식 완료**(보강본, p2) |
| 05 | 관계식·구간식으로 함수 구하기 | ★H-INT-14 | **이식 완료**(p2) |
| 06 | 부정적분과 함수 결정 [심화] | ★H-INT-14-1 | **이식 완료**(심화, p2) |
| 07 | 정적분의 뜻 | H-INT-04 | **이식 완료**(그림 7개, p2) |
| 08 | 다항함수의 정적분 | H-INT-05 | **이식 완료**(p2) |
| 09 | 미적분학의 기본정리 | H-INT-06 | **이식 완료**(p2) |
| 10 | 정적분의 성질 | H-INT-07 | **이식 완료**(p2) |
| 11 | 구간별·절댓값·대칭·주기 함수의 정적분 | ★H-INT-15 | **이식 완료**(짝함수·홀함수 용어본, p2, 유형 4) |
| 12 | 정적분 계산 종합 [심화] | ★H-INT-15-1 | **이식 완료**(보강본, 심화, p2) |
| 13 | 정적분으로 정의된 함수 | H-INT-08 | **이식 완료**(p2) |
| 14 | 정적분을 포함한 등식 | ★H-INT-16 | **이식 완료**(보강본, p2) |
| 15 | 정의된 함수의 극값·최대최소·극한 | ★H-INT-17 | **이식 완료**(보강본, p2) |
| 16 | 정적분으로 정의된 함수 [심화] | ★H-INT-17-1 | **이식 완료**(심화, p2) |
| 17 | 곡선과 x축 사이의 넓이 | H-INT-09 | **이식 완료**(p2) |
| 18 | 두 곡선 사이의 넓이 | H-INT-10 | **이식 완료**(p2) |
| 19 | 접선과 넓이·넓이가 같은 경우 | ★H-INT-18 | **이식 완료**(그림 2개, p2) |
| 20 | 넓이 활용 [심화] | ★H-INT-18-1 | **이식 완료**(심화, 그림 2개, p2) |
| 21 | 속도와 거리 | H-INT-11 | **이식 완료**(p2) |
| 22 | 방향 전환·되돌아옴·속도 그래프·던진 물체 | ★H-INT-19 | **이식 완료**(그림 1개, p2) |
| 23 | 속도와 거리 [심화] | ★H-INT-19-1 | **이식 완료**(심화, p2) |
| 24 | 적분 종합 | H-INT-12 | **이식 완료**(p2) |
| 25 | 적분 통합 모의 (기본 20문항) | ★H-INT-20 | **이식 완료**(kind mock, 고정 20문항·유형 4·안내 대화 1쪽) |
| 26 | 적분 통합 모의 [심화 15문항] | ★H-INT-20-1 | **이식 완료**(심화 mock, 고정 15문항·유형 3·안내 대화 1쪽) |

심화 칸(`-1`)은 `_calc(..., isAdvanced: true, advancedOf: 부모 ID)`로 등록한다(`_renumberHighCalculusLevel`이 이미 복사함).

## 2. 파일 배치 (미분 선례와 같은 모양)

| 역할 | 파일 |
|---|---|
| 레벨·유형 카탈로그, 해금 규칙 | `lib\features\math_training\domain\integral_practice.dart` (`IntegralPractice`) |
| 회차 조립(유형 큐·중복 stem/묻는 방식 회피·슬롯 균형) | `lib\features\math_training\data\integral_bank.dart` (`IntegralBank`) |
| Word B·S 고정 문항(5지, 정답 1번) | `integral_fixed_p1.dart`(01~03), `integral_fixed_p2.dart`(04~17) |
| 파라미터 생성기 | `integral_generators_p1.dart`(01~03), `integral_generators_p2.dart`(04~17) |
| 개념 페이지(대화·유도·색 상자 3종·개념이해 문항) | `integral_theory_p1.dart`(01~03, 신판 단원 위임), `integral_theory_p2.dart`(04~17) |
| 구판 진입점(신판 단원은 위임) | `high_calculus_integral_theory_pages.dart` `pagesFor`/`titleFor` |
| 앱 연결 | `math_problem_generator.dart`(raw 반환 예외 + `IntegralBank.round` 분기), `quiz_screen.dart`(해금 기록·유형 시트·tallies·perType·catalogIds) |
| 테스트 | `test\integral_p1_port_test.dart`, `test\integral_p2_port_test.dart`, `test\integral_unlock_test.dart` |

P2(H-INT-04, Word 07)부터는 `_p2.dart`로 나눈다.

## 3. 단원별 전환 방식

1. Word를 파싱(`OMML→앱 표기`, 빨간 굵은 글씨→`**…**`, 색 상자: 빨강 `★ 핵심 문답`, 초록 `왜 그럴까?`, 노랑 `기억할 것`).
2. B 유형 3개를 `IntegralPractice` 유형으로 등록(라벨 = Word 유형 제목).
3. B 12문항 + S 2문항을 5지 고정 풀로. 단답형(B-4·8·12)은 Word 해설의 오답 원인으로 보기 4개를 만든다.
4. 유형마다 묻는 방식 4가지 생성기(정답 1번 → `FunctionDefinitionBank.arrange`로 슬롯 균형).
5. `IntegralPractice.handles` · `IntegralTheoryP1.handles`에 ID 추가 → 그 단원만 신판 경로로 바뀐다. 다른 단원은 구판 그대로.
6. 구판 테스트 중 그 단원의 구판 내용(dual-pane, 반말, 예제 페이지)을 보는 부분은 `IntegralTheoryP1.handles`로 제외(미분 선례).
7. 구판 Word(`H-INT-NN_…docx`)는 `docs\math_operations\levels\창고\`로 옮긴다.

## 4. 영향

- **진도 데이터**: ID 기준 저장이라 01~03 기록은 그대로 유지된다. 신판은 해금 조건이 「전체 풀이 20문항 이상 A/S」(`PracticeUnlockPolicy`, 미분과 동일)로 바뀐다.
- **지도 번호·새 ID 등록 방식**(2026-11-12 확정): 적분 행에는 `integralOrder`가 없고 `_calc`의 `n`과 리스트 순서가 곧 지도 번호다. 새 ID(`H-INT-13`~`20-1`)는 **행 끝에 붙인다**. 기존 `H-INT-01`~`12`의 지도 번호 1~12는 그대로 둔다(중간에 끼우면 04 이후 번호가 밀린다). 아직 이식하지 않은 새 칸은 `implemented:false`로 잠그고, 심화 칸은 부모 바로 뒤에 `isAdvanced`/`advancedOf`를 쓴다. 새 칸의 임시 번호는 13~26이다. Word 진도순 재배치는 2026-11-13에 `integralOrder`로 완료했다. 자세한 내용은 `docs\codex\integral_map_reorder_plan_20261113.md`.
- **테스트**: 구판 적분 테스트는 신판 단원(`IntegralTheoryP1.handles`, 01~12)을 제외한다. 구판 생성기·구판 페이지 본문은 삭제하지 않고 남겨 둔다.

## 5. Word 품질 메모

보강이 끝나 이식한 Word: 04(보강본), 05, 06, 11(짝함수·홀함수 용어 수정, `.bak_20261112term`), 12(정적분 계산 종합 [심화]), 14(정적분을 포함한 등식, 보강본), 15(정의된 함수의 극값·최대최소·극한, 보강본). 아직 남은 Word: **16, 19, 20, 22, 23**, 그리고 모의 25·26. 이식은 진도순으로 한 단원씩 한다.

## 6. 다음 순서

- 기존 ID `H-INT-01`~`12`와 새 ID `H-INT-13`(Word 04 보강본), `H-INT-14`(Word 05), `H-INT-14-1`(Word 06), `H-INT-15`(Word 11 용어 수정본), `H-INT-15-1`(Word 12 보강본), `H-INT-16`(Word 14 보강본), `H-INT-17`(Word 15 보강본)는 신판으로 이식 완료했고, 13·14·14-1·15·15-1·16·17의 잠금도 풀었다. 지도 번호는 그대로(임시 13~19)다. 재배치는 나중에 한다.
- 다음 정식 이식: Word 16→H-INT-17-1, 이어서 19→18, 20→18-1, 22→19, 23→19-1, 25→20, 26→20-1. 한 단원을 테스트 통과·analyze 0·잠금 해제·별 표식 ID 추가까지 끝낸 뒤에 다음을 시작한다.
- 미분 7–21은 이 적분 새 ID 배치가 끝난 뒤에 한다. 미분 Word 폴더와 미분 지시서는 다른 작업이 고치는 중이므로 건드리지 않는다.

## 7. 26단원 이식 완료 (2026-11-12 밤)

- Word 16→17-1, 19→18, 20→18-1, 22→19, 23→19-1, 25→20(모의), 26→20-1(심화 모의)까지 이식하고 잠금을 모두 풀었다. `ConceptRevisedIds`에도 모두 들어 있다.
- 통합 모의 설계: `SkillLevelKind.mock`은 앱에서 따로 처리하지 않으므로 일반 `IntegralPractice` 레벨로 둔다. Word 문항 전부를 고정 풀(정답 1번)로, 생성기는 `IntegralGeneratorsP2.mockSources` / `mockSourcesAdvanced`에 적은 앞 단원 유형 생성기에서 하나를 골라 모의 유형 ID로 다시 단다(`_mockFrom`). 개념 페이지는 안내 대화 1쪽. 테스트는 `integral_p2_port_test.dart`의 `_mocks` 묶음.
- **지도 번호 재배치는 2026-11-13에 완료했다.** `integralOrder`로 Word 01~26 순서를 적용했고, ID는 유지했다. 구버전 행은 만들지 않았다. 구판 코드·창고 Word 정리 검토는 2026-12-13 전후(`docs\codex\integral_map_reorder_plan_20261113.md`).
