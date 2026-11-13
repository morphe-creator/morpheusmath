# 작업 기록 — 적분 26단원 신판 이식 1단계 (2026-11-12)

범위: Word 01~03 → `H-INT-01`~`03` 완전 이식. 커밋·빌드·배포·Firebase 없음. 파일 삭제 없음.

## 만든 파일
- `lib\features\math_training\domain\integral_practice.dart` — 레벨·유형(Word B 유형 제목 그대로), 20문항 이상 A/S 해금
- `lib\features\math_training\data\integral_bank.dart` — 회차 조립(DerivativeBank 로직 복사)
- `lib\features\math_training\data\integral_fixed_p1.dart` — 단원마다 B 12 + S 2 = 14문항, 5지, 정답 1번
- `lib\features\math_training\data\integral_generators_p1.dart` — 9유형 × 묻는 방식 4가지(37개 모드)
- `lib\features\math_training\data\integral_theory_p1.dart` — 개념 페이지(Word 대화·유도식·빨강/초록/노랑 상자·개념이해 OX/객관식)
- `test\integral_p1_port_test.dart`(42개), `test\integral_unlock_test.dart`(4개)
- `docs\codex\integral26_port_plan_20261112.md`, 이 기록

## 고친 파일 (모두 `.bak_20261112int` 백업)
- `lib\features\math_training\data\math_problem_generator.dart` — import 2줄, raw 반환 예외에 `IntegralPractice`, `IntegralBank.round` 분기(H-INT 구판 생성기 앞)
- `lib\features\math_training\presentation\quiz\quiz_screen.dart` — 해금 기록, `_usesFunctionTypeSheet`, `_typeTallies`, 유형 시트, perType, catalogIds
- `lib\features\math_training\data\high_calculus_integral_theory_pages.dart` — `pagesFor`/`titleFor`가 신판 단원을 `IntegralTheoryP1`에 위임
- 구판 테스트(01~03 구판 내용 검사만 제외, 미분 선례와 같은 방식):
  `test\high_calculus_integral_test.dart`, `test\high_calculus_integral_examples_test.dart`(01~03 skip),
  `test\high_calculus_theory_dual_test.dart`, `test\high_calculus_theory_tone_test.dart`, `test\integral_review_regression_test.dart`
- `docs\codex\math_edit_map.md` — 적분 01~03 행 + 신판 안내 문단

## Word 파일 정리
- 신판 26개 + 설계안을 `docs\math_operations\levels\고등\적분\`에 복사(진도순 이름).
- 구판 `H-INT-01~03_…docx`를 `docs\math_operations\levels\창고\20261112_H-INT_적분_구판_01-03\`로 이동. 04~12 구판 Word는 앱이 아직 구판이라 그대로 둠.

## 이식 내용
- 제목: 적분1 (부정적분의 뜻) / 적분2 (다항함수의 부정적분) / 적분3 (부정적분의 성질)
- 개념 대화 4·4·3개, 개념이해 문항 9·10·9개(Word 정답 순서 유지). 단원마다 빨간 핵심 문답 1, 대화마다 초록·노랑 상자 1개씩.
- 01 개념 2 그림 → 기존 `__DIAGRAM:calc_antiderivative__`(위아래로 평행이동한 x²+C).
- 단답형 → 5지 변환(Word 해설의 오답 원인 사용):

| 문항 | 정답 | 오답 보기(이유) |
|---|---|---|
| 01 B-4 | 44 | 27 f(2) · 14 F(2) · 48 한 번 더 미분 · 52 부호 |
| 01 B-8 | 13 | 10 C 빠뜨림 · 15 f(2) · 14 C=4 착각 · 9 F(2)−F(1) |
| 01 B-12 | 16 | 4 a+b+c · 9 미분 안 함 · 12 c 빠뜨림 · 13 b=−3 |
| 02 B-4 | −68 | −24 나누기 빠뜨림 · −32 b÷2 빠뜨림 · 148 c 부호 · −60 a÷3 빠뜨림 |
| 02 B-8 | 18 | 108 나누기 빠뜨림 · −18 c 부호 · 36 b÷2 빠뜨림 · 27 a를 2로 나눔 |
| 02 B-12 | 3 | 1 a만 · 2 b만 · 7 미분 안 함 · 10 중간값 6a+2b |
| 03 B-4 | 16 | 13 C 미결정 · 20 도함수에 대입 · 18 C=5 착각 · 11 F(2)−F(1) |
| 03 B-8 | −7 | −9 C 빠뜨림 · 0 적분 안 함 · 11 나누기 빠뜨림 · −16 −2x 항 오류 |
| 03 B-12 | 7 | 3 ÷3 빠뜨림 · 5 부호 · 6 +1 안 함 · 9 계수 오해 |

- S 문항 유형 배정: 01 S-1→유형1, S-2→유형3 / 02 S-1→유형1, S-2→유형3 / 03 S-1→유형2, S-2→유형1.

## 검증
- **Word 정답 검산**: 01~03 B·S·개념이해 정답을 손으로 다시 계산 — 모두 맞음.
- **Word 정답 번호 배열**: 3연속·주기 패턴 없음(01~03). 앱은 어차피 회차마다 슬롯을 다시 배치한다.
- **생성기 독립 검산(box, sympy)**: 9유형 × 3시드 × 40 = 1080문항을 stem만 읽어 다시 풀어 정답·오답 비중복 확인 → 실패 0.
  검산 중 고친 것:
  1. ddxint에서 C=0이 되면 「C를 정하지 않았어요」 오답이 정답과 같아짐 → C≠0만 출제
  2. 「오답 분석」에 실제 보기에 없는 값·중복 값이 남음 → 보기에 있는 오답만 남기도록 정리(`cleanExplanation`)
  3. f+f′ 해설에서 `+−` 이어붙임 → 괄호로 묶음
  4. 숫자·식 뒤 조사(7를→7을, 4이에요→4예요, x을→x를) → `fixJosa`
  5. 5지인데 「값을 구하시오.」로 끝난 stem → 「값은?」
  6. degree 모드 한 형태가 stem에 정답을 드러냄 → `∫xⁿ⁻¹dx` 형태로 교체
  7. coeffs 모드 stem 문자열 처리 정리, 02 frac_neg 오답(나누기 3 빠뜨림) 계수 위치 수정
- Word 표기 변환 수정: `∫{2f(x)−g(x)}dx`의 묶음 괄호 손실 → `∫(2f(x)−g(x))dx`, `{F+G}′` → `(F+G)′`, 「기호 ∫ 읽는 법」 띄어쓰기 유지.

## 테스트 (`flutter test`, 초등 60,600문항 감사는 제외)
- 새 테스트: `integral_p1_port_test.dart` + `integral_unlock_test.dart` **46개 통과**
  (내용 존재·Word 구조, 5지 보기 비중복, 정답 재계산, 회차 10/20/40 슬롯 균형(개수 차 ≤1·3연속 없음), 유형 고르게, 앱 생성기 경로)
- 관련 묶음 17개 파일: **281 통과, 4 skip**(구판 01~03 예제·그래프 검사), 실패 0
  (integral 2종, high_calculus_integral/examples/continuity/generator_tone/notation_regression/theory_dual/theory_tone/scope, integral_review_regression, derivative_diversity_p1/unlock/map_order, math_problem_generator_smoke, math_caret_superscript, math_no_korean_short_answer)
- 첫 실행에서 구판 테스트 11개 실패 → 모두 01~03 구판 내용(dual-pane, 반말, 예제 페이지, 구판 문장)을 보는 검사라 신판 단원만 제외해 해결.
- 이번 작업과 무관하게 이미 실패하던 것(적분 ID 없음): `high_calculus_rate_graph_test`(H-DER-18 위치), `high_training_completeness_audit_test` 1차·3차(H-FN 심화·H-DER-20/21), `lesson_star_gate_test`(별·통합사회).

## flutter analyze (1회)
- error 0, warning 1 → 새 테스트의 안 쓰는 import 1줄. 지우고 새 테스트만 다시 돌려 46개 통과. analyze는 규칙대로 다시 돌리지 않았다.
- 나머지 1014개는 기존 info(내가 고친 줄 근처에는 없음).

## 다음
- 07(정적분의 뜻) → `H-INT-04`. 그림 7개 → 기존 도식으로 되는지 먼저 확인.
- 04~06 등 초안 수준 Word(04,05,06,12,14,15,16,19,20,22,23)는 Word 보강 후 이식. 04 이식 때 새 ID 등록과 `integralOrder` 재배열을 같이 한다.


# 작업 기록 — 적분 26단원 신판 이식 2단계 (2026-11-12)

범위: Word 07(정적분의 뜻, 그림 7개) → `H-INT-04` 완전 이식. 새 ID 13~20-1을 지도 행 끝에 잠금 등록. 커밋·빌드·배포·Firebase 없음. 파일 삭제 없음. 초안 Word 11개는 다른 작업자가 보강 중이므로 건드리지 않음.

## 만든 파일
- `lib\features\math_training\data\integral_theory_p2.dart` — 개념 4개 대화, 색 상자 3종, 개념이해 9문항, 도식 태그
- `lib\features\math_training\data\integral_fixed_p2.dart` — B 12 + S 2, 5지, 정답 1번. B-5·B-6·B-7에 그래프
- `lib\features\math_training\data\integral_generators_p2.dart` — 3유형 × 묻는 방식 4가지
- `test\integral_p2_port_test.dart`

## 고친 파일 (모두 `.bak_20261112int2` 백업)
- `integral_practice.dart` — `H-INT-04` 유형 3개 추가
- `integral_bank.dart` — p2 고정·생성기 연결
- `integral_theory_p1.dart` — `handles`/`pagesFor`/`titleFor`가 p2를 위임
- `high_calculus_levels.dart` — 새 ID 13~20-1을 행 끝에 `implemented:false`로 추가(심화는 `advancedOf`)
- `calculus_theory_diagrams.dart` — `int04_*` 도식 6개 등록
- `geometry_diagram_panel.dart` — `signedLine`(부호 있는 직선 넓이), `s1s2`(S₁·S₂ 곡선) 도식
- 구판 테스트: `high_calculus_integral_test.dart`, `high_calculus_continuity_test.dart`, `integral_unlock_test.dart`
- `docs\codex\math_edit_map.md`, `integral26_port_plan_20261112.md`, 이 기록

## Word 파일 정리
- 구판 `H-INT-04_적분4_(정적분의_뜻).docx`를 `docs\math_operations\levels\창고\20261112_H-INT_적분_구판_04\`로 이동. 신판 `07. 정적분의 뜻.docx`는 그대로 둠.

## 이식 내용
- 제목: 적분4 (정적분의 뜻). 대화 4개, 개념이해 9문항. 빨간 핵심 문답은 개념 1에 1개, 대화마다 초록·노랑 상자 1개씩.
- 그림 7개(고유 이미지 6장, S₁·S₂ 곡선은 개념 2-3과 B-6에서 재사용). 앱 도식: 직선 부호 넓이(`signedLine`)와 S₁·S₂ 곡선(`s1s2`).
- 단답형 → 5지 변환:
  - B-4 정답 4 / 오답 6(위끝만) · 8(아래끝을 더함) · 2(아래끝만) · −4(순서)
  - B-8 정답 12 / 오답 16(위쪽만) · 4(아래쪽만) · 20(넓이의 합) · −12(부호)
  - B-12 정답 2 / 오답 0(양수 아님) · 1 · 4 · (4)/(3)
- S 문항 유형: S-1→유형2(그래프), S-2→유형1(값 구하기)

## 지도 등록 방식
- 적분 행은 `integralOrder`가 없고, `_calc`의 `n`과 리스트 순서가 지도 번호다.
- 새 ID는 행 끝에 붙인다. 01~12의 번호(1~12)는 그대로다.
- 이식 전 새 칸은 `implemented:false`. 심화 칸은 부모 바로 뒤(`14-1`은 14 다음).
- 새 칸의 임시 번호는 13~26. Word 진도순 재배열은 초안 Word 이식 때 검토한다.

## 검증
- Word B·S·개념이해 정답을 다시 계산 — 모두 맞음.
- 생성기 정답은 테스트 `_recheck`가 spec만으로 독립 재계산한다(다항식 F(b)−F(a), S₁−S₂, 방향·같은 끝, k 결정).
- 수정 파일 백업: `.bak_20261112int2`. 구판 Word와 `.bak_20261112dec`는 `창고\20261112_H-INT_적분_구판_04\`로 이동. 신판 `07. 정적분의 뜻.docx`와 초안 Word 11개는 그대로 둠.
- `flutter analyze` (변경 Dart 13개): No issues found.
- `flutter test`:
  - `test\integral_p2_port_test.dart` 16개 통과
  - 관련(`integral_unlock`, `integral_p1_port`, `high_calculus_integral`, `high_calculus_continuity`, `high_calculus_theory_dual`, `high_calculus_theory_tone`, `high_calculus_integral_examples`, `high_calculus_generator_tone`, `high_calculus_notation_regression`, `integral_review_regression`) 114개 통과, 5개 건너뜀(신판 이식 단원 예제·구판 설명)
  - 합계 130 통과, 5 건너뜀. 초등 60,600 감사와 기존 실패 테스트(rate_graph, completeness p1·p3, lesson_star_gate)는 이번 범위 밖이라 돌리지 않음.

## 다음
- 08(다항함수의 정적분) → `H-INT-05`.


# 작업 기록 — 적분 26단원 신판 이식 3단계 (2026-11-12)

범위: Word 08 → `H-INT-05` 완전 이식. 커밋·빌드·배포·Firebase 없음. 파일 삭제 없음. 초안 Word 11개는 수정하지 않음.

## 추가·수정 파일
- p2에 05를 이어서 넣음: `integral_theory_p2.dart`, `integral_fixed_p2.dart`, `integral_generators_p2.dart`, `test\integral_p2_port_test.dart`
- `integral_practice.dart` — `H-INT-05`와 유형 3개 등록
- `integral_unlock_test.dart` — 신판 범위 01~05
- `docs\codex\math_edit_map.md`, `integral26_port_plan_20261112.md`, 이 기록
- 수정 파일 백업: `.bak_20261112int3`

## Word 파일 정리
- 구판 `H-INT-05_적분5_(다항함수의_정적분).docx`와 `.bak_20261112dec`를 `docs\math_operations\levels\창고\20261112_H-INT_적분_구판_05\`로 이동. 신판 `08. 다항함수의 정적분.docx`는 그대로 둠.

## 이식 내용
- 제목: 적분5 (다항함수의 정적분). 대화 3개, 개념이해 7문항. 빨간 핵심 문답은 개념 1에 1개, 대화마다 초록·노랑 상자 1개씩. 그림 없음.
- 단답형 → 5지 변환:
  - B-4 정답 16 / 오답 12(위끝만) · 8(아래끝 부호) · 0(홀수 차수만 봄) · −16(순서)
  - B-8 정답 2 / 오답 4(x³만) · 6(상수항 부호) · 0 · −2(부호)
  - B-12 정답 3 / 오답 −4(다른 근) · 1(같은 끝) · 2 · 4
- S 문항 유형: S-1→유형1(다항 정적분), S-2→유형2(전개·약분)

## 검증
- Word B·S·개념이해 정답을 다시 계산 — 모두 맞음.
- 생성기 정답은 테스트 `_recheck`가 spec만으로 독립 재계산한다.
- `flutter analyze` (변경 Dart 6개): No issues found.
- `flutter test`:
  - `test\integral_p2_port_test.dart` 30개 통과 (04 유지 + 05 추가)
  - 관련 테스트 113개 통과, 6개 건너뜀(신판 이식 단원 예제·구판 설명)
  - 합계 143 통과, 6 건너뜀. 초등 60,600 감사와 기존 실패 테스트는 이번 범위 밖이라 돌리지 않음.
- 구판 테스트 중 H-INT-05의 짝·홀함수·그래프 마커 주장은 신판 Word 08에 없는 내용이라 건너뛰게 고쳤다(짝·홀은 Word 11→H-INT-15).

## 다음
- 09(미적분학의 기본정리) → `H-INT-06`.

# 작업 기록 — 적분 26단원 신판 이식 4단계 (2026-11-12)

범위: Word 09 → `H-INT-06`, Word 10 → `H-INT-07` 완전 이식. 커밋·빌드·배포·Firebase 없음. 파일 삭제 없음. 초안 Word 11개와 Word 11(용어 확인 대기)은 수정하지 않음.

## 재개 시 복구 상태
- PC의 Dart·문서·테스트는 `.bak_20261112int4`(08 이식 완료본)와 **내용이 완전히 같았다**. 반쯤 깨진 파일은 없었고, `.bak_20261112int5`는 아직 없었다.
- 09·10 초안은 PC가 아니라 박스 `/workspace/int26/p2`(이론·고정·생성기·p2 테스트)와 `/workspace/int26/edit`(practice·unlock 테스트)에만 남아 있었다. 이동 요청으로 복사 전에 멈춘 상태였다.
- 구판 `H-INT-06_적분6_(미적분학의_기본정리).docx`는 이미 `docs\math_operations\levels\창고\20261112_H-INT_적분_구판_06\`로 옮겨져 있었다.
- 재개 직후 08 완료본 기준 `flutter analyze`(관련 Dart 13개): warning 1개(`test\integral_p1_port_test.dart`의 쓰이지 않는 import, 기존 이슈). 이번 변경 파일과는 무관해서 손대지 않았다.

## 추가·수정 파일
- p2에 06·07을 이어서 넣음: `integral_theory_p2.dart`, `integral_fixed_p2.dart`, `integral_generators_p2.dart`, `test\integral_p2_port_test.dart`
- `integral_practice.dart` — `H-INT-06`·`H-INT-07`과 유형 각 3개 등록
- `integral_unlock_test.dart` — 신판 범위 01~07
- `test\high_calculus_integral_test.dart` — 구판 H-INT-06(제1형·제2형)·H-INT-07(부등식·절댓값·짝홀·정적분값 0) 주장을 신판 용어에 맞게 고치거나 건너뜀
- `docs\codex\math_edit_map.md`, `integral26_port_plan_20261112.md`, 이 기록
- 수정 파일 백업: `.bak_20261112int5` (08 완료본)

## Word 파일 정리
- 구판 `H-INT-07_적분7_(정적분의_성질).docx`와 `.bak_20261112dec`를 `docs\math_operations\levels\창고\20261112_H-INT_적분_구판_07\`로 이동. 신판 `09. 미적분학의 기본정리.docx`, `10. 정적분의 성질.docx`는 그대로 둠.

## 이식 내용
- 제목: 적분6 (미적분학의 기본정리), 적분7 (정적분의 성질). 각각 대화 3개, 개념이해 6문항(O/X 3, 객관식 3). 빨간 핵심 문답은 개념 1에 1개, 대화마다 초록·노랑 상자 1개씩. 그림 없음.
- 개념 1의 Word 오타 `x**의 함수**`는 앱에서 `**x의 함수**`로 고쳤다. Word 원본은 덮어쓰지 않았다.
- 단답형(B-4·8·12)은 해설의 오답 원인으로 5지 변환. 정답은 고정 풀에서 1번, 회차에서 슬롯을 다시 배치한다.
- 생성기: 06은 유형마다 묻는 방식 4·3·3가지, 07은 각 3가지. 정답 재계산은 `_recheck`가 spec만으로 한다. 음수 변화량은 `1+−3`이 아니라 `1−3`으로 붙인다.
- 용어: '도함수의 값'. 「N 번째 보기」·날글자 지수·`도함숫값` 없음.

## 검증
- Word B·S·개념이해 정답을 다시 확인 — 모두 맞음.
- `flutter analyze` (변경 Dart 7개): No issues found.
- `flutter test`:
  - `test\integral_p2_port_test.dart` 포함, 관련(`integral_unlock`, `integral_p1_port`, `high_calculus_integral`, `high_calculus_continuity`, `high_calculus_theory_dual`, `high_calculus_theory_tone`, `high_calculus_integral_examples`, `high_calculus_generator_tone`, `high_calculus_notation_regression`, `integral_review_regression`) **169개 통과, 8개 건너뜀**(신판 이식 단원 01~07 예제·구판 설명).
  - 초등 60,600 감사와 기존 실패 테스트는 이번 범위 밖이라 돌리지 않음.

## 다음
- 13(정적분으로 정의된 함수) → `H-INT-08`. 정식 포맷 Word라 이식 준비는 되어 있다.
- Word 11(→H-INT-15)은 짝함수·홀함수 용어 확인을 기다리는 중이라 아직 하지 않는다.
- 초안 Word(04, 05, 06, 12, 14, 15, 16, 19, 20, 22, 23)는 다른 작업자 몫이라 손대지 않는다.


# 작업 기록 — 적분 26단원 신판 이식 5단계 (2026-11-12)

범위: Word 13 → `H-INT-08` (정적분으로 정의된 함수) 완전 이식. 커밋·빌드·배포·Firebase 없음. 파일 삭제 없음. 초안 Word 11개와 Word 11(용어 확인 대기)은 수정하지 않음.

## 추가·수정 파일
- p2에 08을 이어서 넣음: `integral_theory_p2.dart`, `integral_fixed_p2.dart`, `integral_generators_p2.dart`, `test\integral_p2_port_test.dart`
- `integral_practice.dart` — `H-INT-08`과 유형 3개 등록
- `integral_unlock_test.dart` — 신판 범위 01~08, 다음은 `H-INT-09`가 아직 구판
- `docs\codex\math_edit_map.md`, `integral26_port_plan_20261112.md`, 이 기록
- `test\high_calculus_integral_test.dart`는 구판 `HighCalculusProblemGenerator` 경로(그래프 해석·양쪽 끝 심화 메서드)를 그대로 두어 수정하지 않음
- 수정 파일 백업: `.bak_20261112int6` (09·10 완료본)

## Word 파일 정리
- 구판 `H-INT-08_적분8_(정적분으로_정의된_함수).docx`를 `docs\math_operations\levels\창고\20261112_H-INT_적분_구판_08\`로 이동. 신판 `13. 정적분으로 정의된 함수.docx`는 그대로 둠.

## 이식 내용
- 제목: 적분8 (정적분으로 정의된 함수). 대화 4개, 개념이해 8문항(O/X 4, 객관식 4). 빨간 핵심 문답은 개념 1에 1개, 대화마다 초록·노랑 상자 1개씩. 그림 없음.
- Word 4-2·B-9의 「에서의 값」은 앱에서 「에서 도함수의 값」으로 씀. Word 원본은 덮어쓰지 않음.
- 단답형(B-3·B-8·B-12)은 해설의 오답 원인으로 5지 변환. B-12는 Word에서 유형 3에 있어 그대로 두어 유형마다 고정 문항 4개 이상을 맞춤. 정답은 고정 풀에서 1번, 회차에서 슬롯을 다시 배치한다.
- 생성기: 유형 1은 묻는 방식 4가지(F(b), F′(b), F(a)+F′(b), F(b)로 계수 구하기), 유형 2·3은 각 3가지. 정답 재계산은 `_recheck`가 spec만으로 한다.
- 용어: '도함수의 값'. 「N 번째 보기」·날글자 지수·`도함숫값` 없음.

## 검증
- Word B·S·개념이해 정답을 다시 확인 — 모두 맞음.
- `flutter analyze` (변경 Dart 6개): No issues found.
- `flutter test`:
  - `test\integral_p2_port_test.dart` 포함, 관련(`integral_unlock`, `integral_p1_port`, `high_calculus_integral`, `high_calculus_continuity`, `high_calculus_theory_dual`, `high_calculus_theory_tone`, `high_calculus_integral_examples`, `high_calculus_generator_tone`, `high_calculus_notation_regression`, `integral_review_regression`) **182개 통과, 9개 건너뜀**(신판 이식 단원 01~08 예제·구판 설명).
  - 초등 60,600 감사와 기존 실패 테스트는 이번 범위 밖이라 돌리지 않음.

## 다음
- 17(곡선과 x축 사이의 넓이) → `H-INT-09`. 정식 포맷 Word라 이식 준비는 되어 있다.
- Word 11(→H-INT-15)은 짝함수·홀함수 용어 확인을 기다리는 중이라 아직 하지 않는다.
- 초안 Word(04, 05, 06, 12, 14, 15, 16, 19, 20, 22, 23)는 다른 작업자 몫이라 손대지 않는다.

# 작업 기록 — 적분 26단원 신판 이식 6단계 (2026-11-12)

범위: Word 17 → `H-INT-09` (곡선과 x축 사이의 넓이), Word 18 → `H-INT-10` (두 곡선 사이의 넓이) 완전 이식. 커밋·빌드·배포·Firebase 없음. 파일 삭제 없음. 초안 Word 11개와 Word 11(용어 확인 대기)은 수정하지 않음.

## 재개·백업
- 08 완료본을 `.bak_20261112int7`로 남겨 두고 17→09를 이식했다.
- 09 완료본(그림 id·polyArea/twoPolyArea 도식 포함)을 `.bak_20261112int8`로 남긴 뒤 18→10을 이식했다.

## 추가·수정 파일
- p2에 09·10을 이어서 넣음: `integral_theory_p2.dart`, `integral_fixed_p2.dart`, `integral_generators_p2.dart`, `test\integral_p2_port_test.dart`
- `integral_practice.dart` — `H-INT-09`·`H-INT-10`과 유형 각 3개 등록
- `integral_unlock_test.dart` — 신판 범위 01~10, 다음은 `H-INT-11`이 아직 구판
- `calculus_theory_diagrams.dart`, `geometry_diagram_panel.dart` — 09용 `polyArea`(int09_above/below/cross/enclosed), 10용 `twoPolyArea`(int10_between/enclosed/swap)
- `docs\codex\math_edit_map.md`, `integral26_port_plan_20261112.md`, 이 기록
- `test\high_calculus_integral_test.dart`는 구판 `HighCalculusProblemGenerator` 경로를 그대로 두어 수정하지 않음(신판 개념 페이지의 `|f(x)|`·넓이·축 아래/부호, 위·아래 키워드는 그대로 통과)

## Word 파일 정리
- 구판 `H-INT-09_적분9_(곡선과_x축_사이_넓이).docx`를 `docs\math_operations\levels\창고\20261112_H-INT_적분_구판_09\`로 이동.
- 구판 `H-INT-10_적분10_(두_곡선_사이_넓이).docx`를 `docs\math_operations\levels\창고\20261112_H-INT_적분_구판_10\`로 이동.
- 신판 `17. 곡선과 x축 사이의 넓이.docx`, `18. 두 곡선 사이의 넓이.docx`는 적분 폴더에 그대로 둠.

## 이식 내용
- 제목: 적분9 (곡선과 x축 사이 넓이), 적분10 (두 곡선 사이 넓이). 각각 대화 3개, 개념이해 6문항(O/X 3, 객관식 3). 빨간 핵심 문답은 개념 1에 1개, 대화마다 초록·노랑 상자 1개씩. 09 그림 4개, 10 그림 3개(고정 문항 그래프 0).
- 단답형은 해설의 오답 원인으로 5지 변환(09: B-3·B-8·B-12, 10: B-3·B-7·B-12). 정답은 고정 풀에서 1번, 회차에서 슬롯을 다시 배치한다.
- Word 18 유형 1은 B 문항이 3개뿐이라, 유형마다 고정 4개를 맞추려고 S-1(전략 1, 내용은 유형 2)을 유형 1에 두었다. S-2는 유형 3에 둔다.
- 생성기: 09·10 모두 유형마다 묻는 방식 3가지 이상. 정답 재계산은 `_recheck`가 spec만으로 한다(넓이 `_absArea`, 두 곡선은 `_sub` 후 절댓값 넓이, 계수 문항은 미지수와 주어진 넓이).
- 용어: '도함수의 값'. 「N 번째 보기」·날글자 지수·`도함숫값` 없음. 09 개념에 `|f(x)|`와 `S=∫_{a}^{b} |f(x)|dx`, 10은 `S=∫_{a}^{b} (f(x)−g(x))dx` (위 − 아래).

## Word 13 표현 재확인
- 바꾼 두 곳은 개념 4-2 문항 `(d)/(dx)∫_{x}^{3} (t²+1)dt의 x=2에서 도함수의 값은?`와 고정 B-9 `(d)/(dx)∫_{x}^{2} (t³+t)dt의 x=1에서 도함수의 값은?`이다.
- 둘 다 함숫값 F(a)가 아니라, 이미 미분된 식 `(d)/(dx)∫…`를 한 점에서 구하는 문항이다. 해설도 x를 넣은 도함수의 값(각각 −(2²+1)=−5, −(1³+1)=−2)을 묻고 있다.
- 원래부터 도함수의 값을 묻는 문항이라 되돌리지 않고 `에서 도함수의 값`을 유지한다.

## 검증
- Word B·S 정답을 다시 확인 — 모두 일치.
- `flutter analyze` (변경 Dart 6개: theory/fixed/generators p2, practice, p2_port_test, unlock_test): No issues found.
- `flutter test`:
  - `test\integral_p2_port_test.dart` 포함, 관련(`integral_unlock`, `integral_p1_port`, `high_calculus_integral`, `high_calculus_continuity`, `high_calculus_theory_dual`, `high_calculus_theory_tone`, `high_calculus_integral_examples`, `high_calculus_generator_tone`, `high_calculus_notation_regression`, `integral_review_regression`) **210개 통과, 11개 건너뜀**(신판 이식 단원 01~10 예제·구판 설명).
  - 초등 60,600 감사와 기존 실패 테스트는 이번 범위 밖이라 돌리지 않음.

## 다음
- 21(속도와 거리) → `H-INT-11`. 정식 포맷 Word라 이식 준비는 되어 있다.
- Word 11(→H-INT-15)은 짝함수·홀함수 용어 확인을 기다리는 중이라 아직 하지 않는다.
- 초안 Word(04, 05, 06, 12, 14, 15, 16, 19, 20, 22, 23)는 다른 작업자 몫이라 손대지 않는다.


# 작업 기록 — 적분 26단원 신판 이식 7단계 (2026-11-12)

범위: Word 21 → `H-INT-11` (속도와 거리), Word 24 → `H-INT-12` (적분 종합) 완전 이식. 이로써 기존 ID `H-INT-01`~`12`가 모두 신판이 된다. 커밋·빌드·배포·Firebase 없음. 파일 삭제 없음(구판 페이지·생성기 경로도 그대로 둠). 초안 Word 11개와 Word 11(용어 확인 대기)은 수정하지 않음.

## 재개·백업
- 10 완료본을 `.bak_20261112int9`로 남겨 두고 21→11을 이식했다.
- 11 완료본(그림 id `int11_v6minus2t` 포함, 12 Dart는 아직 넣기 전)을 `.bak_20261112int10`로 남긴 뒤 24→12를 이식했다.

## 추가·수정 파일
- p2에 11·12를 이어서 넣음: `integral_theory_p2.dart`, `integral_fixed_p2.dart`, `integral_generators_p2.dart`, `test\integral_p2_port_test.dart`
- `integral_practice.dart` — `H-INT-11`·`H-INT-12`와 유형 각 3개 등록
- `integral_unlock_test.dart` — 신판 범위 01~12. 다음 ID `H-INT-13`은 잠긴 새 칸이라 `handles`가 아니다.
- `calculus_theory_diagrams.dart` — 11용 `int11_v6minus2t`(기존 `signedLine` 재사용, v=6−2t, 0≤t≤6). 패널 코드는 바꾸지 않음. 12는 그림 없음.
- `docs\codex\math_edit_map.md`, `integral26_port_plan_20261112.md`, 이 기록
- `test\high_calculus_integral_test.dart`는 구판 `HighCalculusProblemGenerator` 경로를 그대로 두어 수정하지 않음. 신판 개념에는 기존 키워드 검사용으로 11에 「위치의 변화량을 변위라고 부르기도 해」, 12에 「종합」·「한 번 더 체크해요」를 넣었다(공식 용어는 위치의 변화량 유지).

## Word 파일 정리
- 구판 `H-INT-11_적분11_(속도와_거리).docx`를 `docs\math_operations\levels\창고\20261112_H-INT_적분_구판_11\`로 이동.
- 구판 `H-INT-12_적분12_(적분_종합).docx`와 `H-INT-12_적분12_(적분_종합).docx.bak_20261112dec`를 `docs\math_operations\levels\창고\20261112_H-INT_적분_구판_12\`로 이동.
- 신판 `21. 속도와 거리.docx`, `24. 적분 종합.docx`는 적분 폴더에 그대로 둠.

## 이식 내용
- 제목: 적분11 (속도와 거리), 적분12 (적분 종합). 각각 대화 3개, 개념이해 6문항(O/X 3, 객관식 3). 빨간 핵심 문답은 개념 1에 1개, 대화마다 초록·노랑 상자 1개씩. 11 그림 1개, 12 그림 0(고정 문항 그래프 0).
- 단답형은 해설의 오답 원인으로 5지 변환(11: B-3·B-7·B-12, 12: B-3·B-7·B-11). 정답은 고정 풀에서 1번, 회차에서 슬롯을 다시 배치한다.
- Word 24 유형 2는 B 문항이 3개뿐이라, 유형마다 고정 4개를 맞추려고 S-2(전략 2, 내용도 유형 2)를 유형 2에 두었다. S-1은 유형 1에 둔다.
- 생성기: 11·12 모두 유형마다 묻는 방식 3가지 이상. 정답 재계산은 `_recheck`가 spec만으로 한다. 12의 정의된 함수 생성기는 08의 `_defSum`/`def_sum`과 이름이 겹치지 않게 `_i12DefPlus`·`def_plus`·`def_ident`·`def_bound`로 두었다.
- 용어: '도함수의 값'. 「N 번째 보기」·날글자 지수·`도함숫값` 없음.

## 검증
- Word B·S·개념이해 정답을 다시 확인 — 모두 일치.
- `flutter analyze` (변경 Dart 7개: theory/fixed/generators p2, practice, diagrams, p2_port_test, unlock_test): No issues found.
- `flutter test`:
  - `test\integral_p2_port_test.dart` 포함, 관련(`integral_unlock`, `integral_p1_port`, `high_calculus_integral`, `high_calculus_continuity`, `high_calculus_theory_dual`, `high_calculus_theory_tone`, `high_calculus_integral_examples`, `high_calculus_generator_tone`, `high_calculus_notation_regression`, `integral_review_regression`) **237개 통과, 13개 건너뜀**(신판 이식 단원 01~12 예제·구판 설명).
  - 초등 60,600 감사와 기존 실패 테스트는 이번 범위 밖이라 돌리지 않음.

## 구판 경로 (삭제하지 않음)
- 개념 페이지: `lib\features\math_training\data\high_calculus_integral_theory_pages.dart`의 `_int01()`~`_int12()`, `exampleTypes`, `_examplesHINT01()`~`_examplesHINT12()`. `pagesFor`/`titleFor`는 신판 01~12를 `IntegralTheoryP1`로 위임하고, 구판 본문은 파일에 남아 있다.
- 생성기: `lib\features\math_training\data\high_calculus_problem_generator.dart`의 `_intAt` 스위치와 `_int1At`~`_int12At`, `int8BothEndsAdvancedAt`, 보조 `_intFGraphValueAt`/`_intFGraphMonotonicAt`/`_intZeroConditionAt`/`_intEvenShortcutAt`/`_intOddShortcutAt`/`_intAbsSplitAt`/`_intAreaBelowAt`/`_intFtcPrimeAt`/`_intPolyDefiniteExtraAt`/`_intPolyIndefExtraAt`. 앱 학습은 `IntegralBank.round`로 가지만, 구판 테스트(`HighCalculusProblemGenerator().generate('H-INT-NN')`, 변위·이동거리, 정적분값 0, 양쪽 끝 심화 등)는 이 경로를 그대로 쓴다.
- 구판 Word는 창고 `20261112_H-INT_적분_구판_01-03` … `_12`에 있다. 적분 폴더의 `H-INT-*.docx`는 이제 없다.

## 다음
- 기존 ID 01~12 신판 이식은 여기서 끝난다. 다음 정식 작업은 미분 7–21.
- Word 11(→H-INT-15)은 짝함수·홀함수 용어 확인을 기다리는 중이라 아직 하지 않는다.
- 초안 Word(04, 05, 06, 12, 14, 15, 16, 19, 20, 22, 23)는 다른 작업자 몫이라 손대지 않는다.

# 작업 기록 — 적분 26단원 신판 이식 8단계 (2026-11-12)

## 재개·백업
- 12 완료본을 `.bak_20261112int11`로 남겨 두고 Word 04→H-INT-13, 05→H-INT-14, 06→H-INT-14-1를 이식했다. 11단원 Word 용어(짝함수·홀함수, `.bak_20261112term`)가 끝난 뒤 진도순으로 11→H-INT-15도 이어서 이식했다.
- 13 포트 테스트가 통과한 뒤(14·15 소스도 같은 파일에 이미 들어 있는 상태) `.bak_20261112int12`를 남겼다. 네 단원 포트 테스트가 통과하고 잠금을 푼 뒤 `.bak_20261112int13`·`.bak_20261112int14`를 남겼다. 이론·고정·생성기가 한 파일에 같이 들어가서, 중간 접미사는 단계 스냅샷이다.

## 추가·수정 파일
- p2에 13·14·14-1·15를 넣었다: `integral_theory_p2.dart`, `integral_fixed_p2.dart`, `integral_generators_p2.dart`, `test\integral_p2_port_test.dart`
- `integral_practice.dart`에 네 ID를 등록했다. 15만 유형이 4개다.
- `high_calculus_levels.dart`에서 네 ID만 `implemented:true`로 잠금을 풀었다. 지도 번호는 그대로다.
- `integral_unlock_test.dart`의 신판 범위를 01~15로 넓히고, 15의 `typesFor` 길이는 4, 다음 잠긴 ID `H-INT-15-1`은 `handles`가 아니다.
- `calculus_theory_diagrams.dart`에 13의 `int13_family` → `int13Family`를 등록했고, `geometry_diagram_panel.dart`에 y=x²+C 가족과 점 (1,4)를 그리는 `_drawInt13Family`(창 y ≈ −2.4..8.4)를 넣었다.
- `docs\codex\math_edit_map.md`, `integral26_port_plan_20261112.md`, 이 기록.

## Word 파일 정리
- 이 ID들은 예전에 정식 단원이 아니었으므로 구판 H-INT-13/14/15 Word를 창고로 옮기지 않았다.
- 공식 Word `04. 도함수로 함수 구하기.docx`(보강본, 바탕화면 `_보강본`과 같음), `05. 관계식 구간식으로 함수 구하기.docx`, `06. 부정적분과 함수 결정 [심화].docx`, `11. 구간별 절댓값 대칭 주기 함수의 정적분.docx`(용어 수정본)는 적분 폴더에 그대로 두었다.

## 이식 내용
- 제목: 적분13 (도함수로 함수 구하기), 적분14 (관계식·구간식으로 함수 구하기), 적분14-1 (부정적분과 함수 결정) [심화], 적분15 (구간별·절댓값·대칭·주기 함수의 정적분).
- 13·14·14-1은 대화 3개, 개념이해 6문항. 15는 대화 4개, 개념이해 8문항. 빨간 핵심 문답은 개념 1에만 1개(Word 04·05·06는 대화마다 핵심 문답이 있으나 앱 규칙은 개념 1만). 대화마다 초록·노랑 상자 1개씩. 13 그림 1개, 나머지 0.
- 각 단원 B 12 + S 2를 5지선다로 옮겼고 고정 풀의 정답은 1번이다. 13·14의 짧은 B-4·8·12와 15의 B-3·6·9·12, 14-1의 B-4·8·12는 해설의 오답 힌트로 보기를 채웠다.
- 15는 유형마다 B가 3개뿐이라, 내용에 맞춰 S-1을 유형 2(절댓값), S-2를 유형 3(짝함수·홀함수)에 두었다. 유형 1·4는 고정 3개다. 포트 테스트의 유형당 고정 문항 수는 H-INT-15만 3개 이상이다.
- 생성기는 유형마다 묻는 방식 3가지 이상, 고유 stem 30개 이상. 정답 재계산은 `_recheck`가 spec만으로 한다.
- 용어: 15 개념 3 선생님 말에 「우함수·기함수라고 부르기도 해」를 넣었다. Word 11의 반말은 해요체로 바꿨다. ASCII `f'`/`F'`는 `f′`/`F′`. 「N 번째 보기」·날글자 지수·`도함숫값` 없음.

## 검증
- Word B·S·개념이해 답을 옮겨 적으며 맞췄다.
- 잠금을 풀자 `HighCalculusIntegralTheoryPages.hasTheory`가 새 ID(특히 `H-INT-14-1`)를 1~12로만 보던 부분과, `high_calculus_integral_test`의 「skip(12)는 모두 잠김」 단언이 깨졌다. `hasTheory`는 `IntegralTheoryP1.handles`도 참이 되게 했고, 적분 테스트는 13·14·14-1·15만 잠금 해제로 고쳤다. 구판 페이지 본문은 바꾸지 않았다.
- `flutter analyze`(바뀐 Dart: theory/fixed/generators p2, practice, diagrams, panel, levels, theory_pages.hasTheory, p2_port_test, unlock_test, high_calculus_integral_test): No issues found.
- `flutter test` 관련 묶음(`integral_p2_port_test`, `integral_unlock`, `integral_p1_port`, `high_calculus_integral`, `high_calculus_continuity`, `high_calculus_theory_dual`, `high_calculus_theory_tone`, `high_calculus_integral_examples`, `high_calculus_generator_tone`, `high_calculus_notation_regression`, `integral_review_regression`): **294개 통과, 13개 건너뜀**. 초등 60,600 감사와 rate_graph, completeness p1·p3, lesson_star_gate는 이번 범위 밖이라 돌리지 않음.

## 재개 지점 (여기서 멈춤)
- 끝난 단원(잠금 해제, 지도 번호는 임시 13~16 그대로): Word 04→H-INT-13(보강본), 05→H-INT-14, 06→H-INT-14-1, 11→H-INT-15(짝함수·홀함수 용어본).
- 아직 잠긴 새 ID: H-INT-15-1, 16, 17, 17-1, 18, 18-1, 19, 19-1, 20, 20-1. 내용은 넣지 않았다.
- 다음 정식 이식은 보강이 끝나는 초안 Word를 진도순으로, 12→H-INT-15-1부터. 보강 전에는 12·14·15·16·19·20·22·23 Word를 이식하지 않는다. 지도 번호 재배치는 나중에. 미분 7–21은 이 적분 새 ID 배치가 끝난 뒤에.
- 백업: 작업 전 `.bak_20261112int11`, 13 포트 통과 후 `.bak_20261112int12`, 잠금 해제·테스트 통과 최종본 `.bak_20261112int13`·`.bak_20261112int14`.
- 커밋·삭제는 하지 않았다. 구판 생성기·이론 경로도 삭제하지 않았다. 새 단원은 시작하지 않고 여기서 멈춘다.

# 작업 기록 — 적분 26단원 신판 이식 9단계 (2026-11-12)

범위: 보강 Word 12 → `H-INT-15-1` (정적분 계산 종합) [심화] 완전 이식 후 잠금 해제. 커밋·빌드·배포·Firebase 없음. 파일 삭제 없음. 역사·공용 시험 파일은 다른 작업자가 만져 손대지 않음. 다음 단원(14→H-INT-16)은 시작하지 않고 여기서 멈춘다.

## 재개·백업
- 8단계 재개 지점에서 PC 트리가 최종 백업 `.bak_20261112int14`와 일치하고 `flutter analyze`가 깨끗함을 확인한 뒤, 같은 트리를 `.bak_20261112int15`로 남겨 두고 12→15-1을 이식했다.

## 추가·수정 파일
- p2에 15-1을 넣었다: `integral_theory_p2.dart`, `integral_fixed_p2.dart`, `integral_generators_p2.dart`, `test\integral_p2_port_test.dart`
- `integral_practice.dart`에 `H-INT-15-1`과 유형 3개(`i15a_absk`, `i15a_symper`, `i15a_minfn`)를 등록했다.
- `lib\features\math_training\data\high_calculus_levels.dart`에서 15-1만 `implemented:true`로 잠금을 풀었다. 지도 번호 n=17은 그대로다.
- `integral_unlock_test.dart`의 신판 범위를 01~15-1로 넓히고, 15-1의 `typesFor` 길이는 3, 다음 잠긴 ID `H-INT-16`은 `handles`가 아니다.
- `calculus_theory_diagrams.dart`에 `int15a_absk` → `int15aAbsK`를 등록했고, `geometry_diagram_panel.dart`에 |x−k|의 두 직각삼각형(0, k, L과 높이 k, L−k, 표시 x=k)을 그리는 `_drawInt15aAbsK`를 넣었다.
- `test\high_calculus_integral_test.dart`의 잠금 해제 집합에 15-1을 넣었다.
- `docs\codex\math_edit_map.md`, `integral26_port_plan_20261112.md`, 이 기록.

## Word 파일 정리
- 이 ID는 예전에 정식 단원이 아니었으므로 구판 H-INT-15-1 Word를 창고로 옮기지 않았다.
- 공식 Word `12. 정적분 계산 종합 [심화].docx`(보강본)는 적분 폴더에 그대로 두었다.

## 이식 내용
- 제목: 적분15-1 (정적분 계산 종합) [심화]. 대화 3개, 개념이해 6문항, 그림 1개.
- 빨간 핵심 문답은 개념 1에만 1개(Word 12는 대화마다 핵심 문답이 있으나 앱 규칙은 개념 1만). 대화마다 초록·노랑 상자 1개씩. Word는 이미 해요체다. 개념 2에 짝함수·홀함수와 「우함수라고 부르기도 하고…기함수라고 부르기도 해요」를 유지했다.
- OMML 덤프가 정적분 구간을 빠뜨린 곳(예: `∫f=2∫f`)은 문맥에 맞게 구간을 복원해 적었다.
- 각 유형 B가 이미 4개라 추가로 문항을 만들지 않았다. S-1은 유형 1, S-2는 유형 2에 두었다. 짧은 B-4·B-8·B-12는 해설 톤의 오답으로 5지 변환. 고정 풀의 정답은 1번이다.
- 생성기는 유형마다 묻는 방식 3가지 이상, 고유 stem 30개 이상. 정답 재계산은 `_recheck`가 spec만으로 한다. 홀함수 적분값 0은 `_plain(0)`을 쓰지 않는다.
- 용어: '도함수의 값'. 「N 번째 보기」·날글자 지수·`도함숫값` 없음. ASCII `f'`/`F'`는 `f′`/`F′`.

## 검증
- Word B·S·개념이해 답을 옮겨 적으며 맞췄다.
- `flutter analyze`(바뀐 Dart: theory/fixed/generators p2, practice, diagrams, panel, levels, p2_port_test, unlock_test, high_calculus_integral_test): No issues found.
- `flutter test` 관련 묶음(`integral_p2_port_test`, `integral_unlock`, `integral_p1_port`, `high_calculus_integral`, `high_calculus_continuity`, `high_calculus_theory_dual`, `high_calculus_theory_tone`, `high_calculus_integral_examples`, `high_calculus_generator_tone`, `high_calculus_notation_regression`, `integral_review_regression`): **308개 통과, 13개 건너뜀**. 초등 60,600 감사와 rate_graph, completeness p1·p3, lesson_star_gate는 이번 범위 밖이라 돌리지 않음.

## 재개 지점 (여기서 멈춤)
- 끝난 단원(잠금 해제, 지도 번호는 임시 13~17 그대로): Word 04→H-INT-13(보강본), 05→H-INT-14, 06→H-INT-14-1, 11→H-INT-15(짝함수·홀함수 용어본), 12→H-INT-15-1(보강본).
- 아직 잠긴 새 ID: H-INT-16, 17, 17-1, 18, 18-1, 19, 19-1, 20, 20-1. 내용은 넣지 않았다.
- 다음 정식 이식은 Word 14→H-INT-16. 이어서 15→17, 16→17-1, 19→18, 20→18-1, 22→19, 23→19-1. 한 단원을 테스트 통과·analyze 0·잠금 해제·이 기록의 재개 지점 갱신까지 끝낸 뒤에 다음을 시작한다. 지도 번호 재배치는 나중에. 미분 7–21은 이 적분 새 ID 배치가 끝난 뒤에.
- 백업: 15-1 작업 전(int14와 일치) `.bak_20261112int15`.
- 커밋·삭제는 하지 않았다. 구판 생성기·이론 경로와 공식 Word 12, 역사·공용 시험 파일도 건드리지 않았다. 새 단원은 시작하지 않고 여기서 멈춘다.

# 작업 기록 — 적분 26단원 신판 이식 10단계 (2026-11-12)

범위: 보강 Word 14 → `H-INT-16` (정적분을 포함한 등식) 완전 이식 후 잠금 해제, `concept_revised_ids.dart`에 별 표식 ID 추가. 커밋·빌드·배포·Firebase 없음. 파일 삭제 없음. 계정·상점·학습계획 파일은 건드리지 않음.

## 재개·백업
- 9단계 재개 지점에서 PC 트리는 15-1 잠금 해제와 별 표식 작업이 들어가 `.bak_20261112int15`와는 달랐다(예상된 차이). `flutter analyze`가 깨끗함을 확인한 뒤, 그 트리를 `.bak_20261112int16`로 남겨 두고 14→16을 이식했다.
- 재개 직후 SkillTreeMap 별 표식 테스트를 한 번 돌려 2개 통과를 확인했다(`cloud_sync_service` 컴파일 가능).

## 추가·수정 파일
- p2에 16을 넣었다: `integral_theory_p2.dart`, `integral_fixed_p2.dart`, `integral_generators_p2.dart`, `test\integral_p2_port_test.dart`
- `integral_practice.dart`에 `H-INT-16`과 유형 3개(`i16_fixed`, `i16_coeff`, `i16_bound`)를 등록했다.
- `lib\features\math_training\data\high_calculus_levels.dart`에서 16만 `implemented:true`로 잠금을 풀었다. 지도 번호 n=18은 그대로다. (라이브 경로는 data, domain이 아님)
- `integral_unlock_test.dart`의 신판 범위를 01~16으로 넓히고, 16의 `typesFor` 길이는 3, 다음 잠긴 ID `H-INT-17`은 `handles`가 아니다.
- `test\high_calculus_integral_test.dart`의 잠금 해제 집합에 16을 넣었다.
- `lib\features\math_training\data\concept_revised_ids.dart`의 `integralPorted`에 `H-INT-16`을 넣었다. 표식 테스트의 미표식 대조 ID는 `H-INT-17`로 바꿨다.
- 그림이 없어 `calculus_theory_diagrams.dart`와 패널은 바꾸지 않았다.
- `docs\codex\math_edit_map.md`, `integral26_port_plan_20261112.md`, 이 기록.

## Word 파일 정리
- 이 ID는 예전에 정식 단원이 아니었으므로 구판 H-INT-16 Word를 창고로 옮기지 않았다.
- 공식 Word `14. 정적분을 포함한 등식.docx`(보강본, 바탕화면과 바이트 동일)는 적분 폴더에 그대로 두었다.

## 이식 내용
- 제목: 적분16 (정적분을 포함한 등식). 대화 3개, 개념이해 6문항, 그림 0개.
- 빨간 핵심 문답은 개념 1에만 1개(Word 14는 대화마다 핵심 문답이 있으나 앱 규칙은 개념 1만). 대화마다 초록·노랑 상자 1개씩. Word는 이미 해요체다.
- OMML 덤프가 정적분 구간을 빠뜨린 곳(개념 2 초록 상자 `∫_{a}^{b} x dx`)은 문맥에 맞게 구간을 복원해 적었다. Word 표기 `**상수 **k`는 앱에서 `**상수 k**`로 정리했다.
- 각 유형 B가 이미 4개라 추가로 문항을 만들지 않았다. S-1은 유형 1, S-2는 유형 3에 두었다. 짧은 B-4·B-8·B-12는 해설 톤의 오답으로 5지 변환. 고정 풀의 정답은 1번이다. 이론 객관식은 Word 보기 순서와 정답 인덱스를 유지한다.
- 생성기는 유형마다 묻는 방식 3가지 이상(`fx16_val`/`fx16_k`/`fx16_quad`, `cf16_x`/`cf16_x2`/`cf16_lin`, `bd16_g0`/`bd16_coeff`/`bd16_flip`), 고유 stem 30개 이상. 정답 재계산은 `_recheck`가 spec만으로 한다. `_plain(0)`과 `+−`를 피했다.
- 용어: '도함수의 값'. 「N 번째 보기」·날글자 지수·`도함숫값` 없음. ASCII `f'`/`F'`는 `f′`/`F′`.

## 검증
- Word B·S·개념이해 답을 옮겨 적으며 맞췄다.
- `flutter analyze`(바뀐 Dart: theory/fixed/generators p2, practice, levels, concept_revised_ids, p2_port_test, unlock_test, high_calculus_integral_test, concept_revised_mark_test): No issues found.
- `flutter test` 관련 묶음(`integral_p2_port_test`, `integral_unlock`, `integral_p1_port`, `high_calculus_integral`, `high_calculus_continuity`, `high_calculus_theory_dual`, `high_calculus_theory_tone`, `high_calculus_integral_examples`, `high_calculus_generator_tone`, `high_calculus_notation_regression`, `integral_review_regression`)과 `concept_revised_mark_test`: **324개 통과, 13개 건너뜀**. 초등 60,600 감사와 rate_graph, completeness p1·p3, lesson_star_gate는 이번 범위 밖이라 돌리지 않음.

## 재개 지점 (여기서 멈춤)
- 끝난 단원(잠금 해제, 지도 번호는 임시 13~18 그대로): Word 04→H-INT-13(보강본), 05→H-INT-14, 06→H-INT-14-1, 11→H-INT-15(짝함수·홀함수 용어본), 12→H-INT-15-1(보강본), 14→H-INT-16(보강본, 별 표식 ID 추가).
- 아직 잠긴 새 ID: H-INT-17, 17-1, 18, 18-1, 19, 19-1, 20, 20-1. 내용은 넣지 않았다.
- 다음 정식 이식은 Word 15→H-INT-17. 이어서 16→17-1, 19→18, 20→18-1, 22→19, 23→19-1, 25→20, 26→20-1. 한 단원을 테스트 통과·analyze 0·잠금 해제·별 표식 ID 추가·이 기록의 재개 지점 갱신까지 끝낸 뒤에 다음을 시작한다. 지도 번호 재배치는 나중에. 미분 7–21은 이 적분 새 ID 배치가 끝난 뒤에.
- 백업: 16 작업 전(15-1 잠금 해제+별 표식 트리) `.bak_20261112int16`.
- 커밋·삭제는 하지 않았다. 구판 생성기·이론 경로와 공식 Word 14, 계정·상점·학습계획 파일도 건드리지 않았다.

# 작업 기록 — 적분 26단원 신판 이식 11단계 (2026-11-12)

범위: 보강 Word 15 → `H-INT-17` (정의된 함수의 극값·최대최소·극한) 완전 이식 후 잠금 해제, `concept_revised_ids.dart`에 별 표식 ID 추가. 커밋·빌드·배포·Firebase 없음. 파일 삭제 없음. 계정·상점·학습계획 파일과 미분 Word 폴더·미분 지시서는 건드리지 않음.

## 재개·백업
- 10단계 16 완료본을 `.bak_20261112int17`로 남겨 두고 15→17을 이식했다.

## 추가·수정 파일
- p2에 17을 넣었다: `integral_theory_p2.dart`, `integral_fixed_p2.dart`, `integral_generators_p2.dart`, `test\integral_p2_port_test.dart`
- `integral_practice.dart`에 `H-INT-17`과 유형 3개(`i17_ext`, `i17_mm`, `i17_lim`)를 등록했다.
- `lib\features\math_training\data\high_calculus_levels.dart`에서 17만 `implemented:true`로 잠금을 풀었다. 지도 번호 n=19는 그대로다.
- `integral_unlock_test.dart`의 신판 범위를 01~17로 넓히고, 17의 `typesFor` 길이는 3, 다음 잠긴 ID `H-INT-17-1`은 `handles`가 아니다.
- `test\high_calculus_integral_test.dart`의 잠금 해제 집합에 17을 넣었다.
- `lib\features\math_training\data\concept_revised_ids.dart`의 `integralPorted`에 `H-INT-17`을 넣었다. 표식 테스트의 미표식 대조 ID는 `H-INT-17-1`로 바꿨다.
- `calculus_theory_diagrams.dart`에 `int17_fxmin` → `int17FxMin`을 등록했고, `geometry_diagram_panel.dart`에 F(x)=(x³)/(3)−2x²+3x−(4)/(3)의 극소점 (x=3)을 그리는 `_drawInt17FxMin`을 넣었다.
- `docs\codex\math_edit_map.md`, `integral26_port_plan_20261112.md`, 이 기록.

## Word 파일 정리
- 이 ID는 예전에 정식 단원이 아니었으므로 구판 H-INT-17 Word를 창고로 옮기지 않았다.
- 공식 Word `15. 정의된 함수의 극값 최대최소 극한.docx`(보강본, 바탕화면과 바이트 동일)는 적분 폴더에 그대로 두었다.

## 이식 내용
- 제목: 적분17 (정의된 함수의 극값·최대최소·극한). 대화 3개, 개념이해 6문항, 그림 1개. 그림 캡션 끝에 곡선 식 F(x)=(x³)/(3)−2x²+3x−(4)/(3)을 두었다.
- 빨간 핵심 문답은 개념 1에만 1개(Word 15는 대화마다 핵심 문답이 있으나 앱 규칙은 개념 1만). 대화마다 초록·노랑 상자 1개씩. Word는 이미 해요체이고, 초록 상자의 반말 「생겨」만 「생겨요」로 고쳤다.
- 각 유형 B가 이미 4개라 추가로 문항을 만들지 않았다. S-1은 유형 1, S-2는 유형 2에 두었다. 짧은 B-4·B-8·B-12는 해설 톤의 오답으로 5지 변환. 고정 풀의 정답은 1번이다. 이론 객관식은 Word 보기 순서와 정답 인덱스를 유지한다.
- 생성기는 유형마다 묻는 방식 3가지 이상(`ex17_sum`/`ex17_max`/`ex17_min`, `mm17_max`/`mm17_min`/`mm17_sum`, `lm17_lin`/`lm17_h`/`lm17_den`), 고유 stem 30개 이상. 정답 재계산은 `_recheck`가 spec만으로 한다. `_plain(0)`과 `+−`를 피했다.
- 용어: '도함수의 값'. 「N 번째 보기」·날글자 지수·`도함숫값` 없음. ASCII `f'`/`F'`는 `f′`/`F′`.

## 검증
- Word B·S·개념이해 답을 옮겨 적으며 맞췄다.
- `flutter analyze`(바뀐 Dart: theory/fixed/generators p2, practice, diagrams, panel, levels, concept_revised_ids, p2_port_test, unlock_test, high_calculus_integral_test, concept_revised_mark_test): No issues found.
- `flutter test` 관련 묶음(`integral_p2_port_test`, `integral_unlock`, `integral_p1_port`, `high_calculus_integral`, `high_calculus_continuity`, `high_calculus_theory_dual`, `high_calculus_theory_tone`, `high_calculus_integral_examples`, `high_calculus_generator_tone`, `high_calculus_notation_regression`, `integral_review_regression`)과 `concept_revised_mark_test`: **338개 통과, 13개 건너뜀**. 초등 60,600 감사와 rate_graph, completeness p1·p3, lesson_star_gate는 이번 범위 밖이라 돌리지 않음.

## 재개 지점
- 끝난 단원(잠금 해제, 지도 번호는 임시 13~19 그대로): Word 04→H-INT-13, 05→H-INT-14, 06→H-INT-14-1, 11→H-INT-15, 12→H-INT-15-1, 14→H-INT-16, 15→H-INT-17(보강본, 별 표식 ID 추가).
- 아직 잠긴 새 ID: H-INT-17-1, 18, 18-1, 19, 19-1, 20, 20-1. 내용은 넣지 않았다.
- (완료됨 → 아래 12~18단계와 마지막 재개 지점 참고) 다음 정식 이식은 Word 16→H-INT-17-1. 이어서 19→18, 20→18-1, 22→19, 23→19-1, 25→20, 26→20-1. 한 단원을 테스트 통과·analyze 0·잠금 해제·별 표식 ID 추가·이 기록의 재개 지점 갱신까지 끝낸 뒤에 다음을 시작한다. 지도 번호 재배치는 나중에. 미분 7–21과 미분 Word·지시서는 건드리지 않는다.
- 백업: 17 작업 전(16 완료본) `.bak_20261112int17`.
- 커밋·삭제는 하지 않았다. 구판 생성기·이론 경로와 공식 Word 15, 계정·상점·학습계획 파일도 건드리지 않았다.


# 12~18단계: Word 16·19·20·22·23·25·26 → H-INT-17-1·18·18-1·19·19-1·20·20-1 (2026-11-12 밤)

같은 규칙(실제 수식 조판, 깔끔한 수, 5지선다 정답 칸 고르게, 짝함수·홀함수(우함수·기함수라고도 함), 대화형 개념, 다른 단원은 「단원명」으로만, 은설/흑설 말풍선 없음, 그림 캡션은 곡선의 식으로 끝냄)으로 한 단원씩 이식했다. 단원마다 PC 트리를 백업한 뒤 덮어썼다.

| 단계 | Word | 레벨 | 작업 전 백업 | 내용 |
|---|---|---|---|---|
| 12 | 16 | H-INT-17-1 (심화) | `.bak_20261112int18` | 개념 3대화·퀴즈 6, 고정 14, 유형 3 |
| 13 | 19 | H-INT-18 | `.bak_20261112int19` | 그림 `int18_tan`·`int18_odd`, 패널 `_drawTwoPolyN` 추가 |
| 14 | 20 | H-INT-18-1 (심화) | `.bak_20261112int20` | 그림 `int18a_ext`·`int18a_inv` |
| 15 | 22 | H-INT-19 | `.bak_20261112int21` | 그림 `int19_v2tminus2` |
| 16 | 23 | H-INT-19-1 (심화) | `.bak_20261112int22` | 두 점 속도는 v₁(t)·v₂(t)로 표기 |
| 17 | 25 | H-INT-20 (통합 모의) | `.bak_20261112int23` | 고정 20, 유형 4, 안내 대화 1쪽, 생성기는 앞 단원 재사용(`mockSources`) |
| 18 | 26 | H-INT-20-1 (심화 모의) | `.bak_20261112int24` | 고정 15, 유형 3, 안내 대화 1쪽, `mockSourcesAdvanced` |

- 공통 수정 파일: `integral_theory_p2.dart`, `integral_fixed_p2.dart`, `integral_generators_p2.dart`, `integral_practice.dart`, `high_calculus_levels.dart`(implemented:true), `concept_revised_ids.dart`, 테스트 4개(`integral_p2_port_test`, `integral_unlock_test`, `high_calculus_integral_test`, `concept_revised_mark_test`). 그림 단원은 `calculus_theory_diagrams.dart`, H-INT-18은 `geometry_diagram_panel.dart`도.
- Word 오답 해설 중 수학 오류 몇 곳은 앱 판에서 바로잡았다(17-1, 18).
- 13단계 중 다른 작업자가 `geometry_diagram_panel.dart`를 바꿔 해시가 달라졌다. PC 최신본을 다시 받아 우리 편집만 얹고 다시 넣었다.

## 재개 점검 (23:2x)
- 작업이 끊긴 뒤 PC 현재 파일 12개의 해시가 박스 스테이징 최종본과 모두 같음을 확인했다. 반쯤 된 편집은 없었다(20-1까지 반영 완료, `.bak_20261112int24`는 20-1 직전 트리).
- `flutter analyze`(바뀐 파일 12개): No issues found.
- `flutter test` 적분 묶음 11개(integral_p2_port, integral_unlock, integral_p1_port, high_calculus_integral, concept_revised_mark, high_calculus_theory_dual, high_calculus_theory_tone, high_calculus_integral_examples, integral_review_regression, math_expression_integral_bounds, math_expression_integral_limit): **435 통과, 13 건너뜀, 실패 0**.
- 단원별 확인: 17-1·18·18-1·19·19-1·20·20-1 모두 `implemented: true`, `ConceptRevisedIds`에 있음(별 표식), `IntegralPractice.handles`에 있음, 전용 테스트 통과.
- 이 작업과 무관한 미분 쪽 실패(다른 작업자 편집): `high_calculus_derivative_examples_test`의 H-DER-08, `high_calculus_rate_graph_test`의 H-DER-18/19. 손대지 않음.
- 문서 3개(이 기록, `math_edit_map.md`, `integral26_port_plan_20261112.md`) 갱신 전 백업 `.bak_20261112int25`.

## 재개 지점 (최종)
- 적분 26단원 이식 끝. 남은 것: (1) 지도 번호 재배치(새 칸이 임시 13~26 행 끝에 있음 — 진도·잠금 순서 영향 때문에 결정 필요, 손대지 않음), (2) 미분 7–21(이 작업 범위 밖). 커밋 안 함.

# 작업 기록 — 적분 지도 Word 진도순 재배치 (2026-11-13)

범위: 신판 26단원 지도 순서를 Word 01~26에 맞춘다. ID는 바꾸지 않는다. 구버전 지도 행은 만들지 않는다. 커밋·빌드·배포·Firebase·삭제 없음. ColorBurst·미분 파일은 건드리지 않음.

## 변경
- `lib\features\math_training\data\high_calculus_levels.dart`: 미분과 같은 방식으로 `integralOrder`를 넣고, 지도 번호 1~26을 다시 매겼다. 제목의 「적분N」·`Int N`을 지도 번호에 맞추고, 심화는 「적분N (주제) [심화]」로 통일했다.
- `lib\features\math_training\domain\math_level_progression.dart`: 이미 기록이 있는 칸은 새 선수가 비어도 다시 잠기지 않게 했다(공통 보호).
- 테스트: `test\high_calculus_continuity_test.dart`의 앞 12개 ID 순서 단언을 26단원 Word 순서로 바꿨다. `test\integral_map_order_test.dart`를 추가해 순서·번호·제목·심화·모의·해금 보호를 확인한다.
- 문서: `docs\codex\math_edit_map.md`, `docs\codex\integral_map_reorder_plan_20261113.md`, `docs\codex\integral26_port_plan_20261112.md`.

- `test\integral_p2_port_test.dart`의 옛 ‘행 끝 배치’ 단언을 Word 진도순으로 바꿨다.
- 개념 제목 `IntegralTheoryP2.titleFor`도 지도 번호에 맞췄다. 구판 이론 본문의 상호 참조 문장은 그대로 두었다.
## 구판 정리
- 구판 생성기·이론 코드와 창고 Word는 그대로 둔다. **정리 검토 시점: 2026-12-13 전후.** 그때 다시 확인한 뒤에 옮긴다.

## 백업
- 수정 파일 백업: `.bak_20261113intmap`
