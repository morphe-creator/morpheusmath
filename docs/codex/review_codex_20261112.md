# Codex 작업 검토 — 2026-11-12 (모페스쿨)

범위: Codex 지침 `docs/codex_instructions/수학_개념정리_유형별예제_확장지침_20261025.md`(+ `00_공통규칙`)과
실행 보고 `tmp/codex_finish_instructions_20261025/실행현황_사회완료_미분확장.md` 기준으로
INT2-07B, H-CONT, H-DER, H-INT, H-FN(23~30 유형별 예제)을 검토함.
git 쓰기·커밋·빌드·배포·Firebase 없음. 수정한 파일은 모두 `.bak_20261112cx`로 먼저 백업함.

## 1. 자동 점검 결과(수정 전)

| 묶음 | 유형별 예제 | 보기 5개·중복 | 정답 위치 분포(1~5) | 문제 |
|---|---|---|---|---|
| H-CONT | 60 | 이상 없음 | 17/21/13/7/2 | 5번이 2회뿐. 1번이 5연속(L1426~1464), 3연속 2곳 |
| H-DER | 158 | 이상 없음 | 26/38/37/30/27 | 1→2→3→4→5 순환이 83%. H-DER-17은 보기 숫자 범위를 밀어서 정답이 1,2,3,4,5 순서 |
| H-INT | 120 | 이상 없음 | 23/26/24/25/22 | 24135 / 25314 / 12345 블록이 반복되는 주기 패턴 |
| H-FN 23~30 | 70 | 이상 없음 | 15/15/13/13/14 | 14352가 레벨마다 반복되는 주기 패턴 |

- 금지 표기 grep(습니다/해요/½/≈/0.5/^1/1x/+−/−−/비상수/A^c 등): 0건.
- 정적분 수치 예제 28개를 sympy로 다시 계산: 정답 일치, 다른 보기와 겹침 없음.
- 홀함수·짝함수·우함수·기함수: 미분·함수 단원 0건. 적분(H-INT)에는 우함수·기함수가 95회 나옴(본문 포함) → 결정 필요 항목.

## 2. 바로 고친 것(사소한 수정)

### 정답 위치 균형(4개 파일)
- 보기 순서만 바꿔 정답 위치를 고르게 하고 주기 패턴을 없앰. 보기 내용·정답 값·풀이는 그대로 둠.
  스크립트는 각 예제마다 바뀐 뒤의 `options[correctIndex]`가 원래 정답과 같은지 확인함.
- 숫자를 오름차순으로 둔 보기와 ㄱㄴㄷ 조합 보기는 순서를 고정함.
- 결과(정답 위치 1~5 개수, 최대 연속):
  - H-CONT 12/12/12/12/12, 최대 2연속
  - H-DER 30/32/32/32/32, 최대 2연속
  - H-INT 24/25/23/24/24, 최대 2연속
  - H-FN 14/14/13/15/14, 최대 2연속
- H-CONT는 풀이에 「N 번째 보기가 맞아/를 골라」가 있어 서수를 새 위치에 맞춰 함께 고침(위치가 바뀐 44곳. 60개 모두 서수와 정답 위치가 일치함을 확인).
- H-DER-17(`high_calculus_derivative_theory_pages.dart` 2957~3046행): 오름차순은 유지하고 숫자 범위만 바꿔 정답 위치를 3,1,4,2,5,2,4,1,3,5로 바꿈.
- H-CONT 3단원(`high_calculus_continuity_theory_pages.dart` 652·662·672행): 「3번 정답」 3연속을 막으려고 숫자 범위를 조정함(662행 1~5, 672행 0~4).

### 내용 수정
| 파일:행 | 수정 전 | 수정 후 | 이유 |
|---|---|---|---|
| high_calculus_continuity_theory_pages.dart:360 | 보기 `1/(x−0)` | `(x+1)/x` | `1/x`와 같은 함수(중복 보기), `x−0` 표기 |
| high_calculus_continuity_theory_pages.dart:1467 | 보기 `1/(x−0)` | `√(x−1)` | 합성함수가 아니고 `x−0` 표기 |
| high_calculus_integral_theory_pages.dart:1646 | 「리만합 전체에서도」 | 「작은 넓이 조각을 모두 더할 때도」 | 수학Ⅱ 범위 밖 용어 |
| high_calculus_integral_theory_pages.dart:1688 | 보기 `∫f=−∫역방향 f` | `∫_{a}^{b}f=−∫_{b}^{a}f` | 비수학적 축약 |
| high_calculus_integral_theory_pages.dart:1953, 2255 | `f=x−2, [0,4]에서 ∫|f|−|∫f|는?` | `f(x)=x−2일 때 ∫_{0}^{4}|f(x)|dx−|∫_{0}^{4}f(x)dx|의 값은?` | 구간·dx가 빠진 축약 표기 |
| high_function_theory_pages.dart:521 | 「3→7이다.」 | 「3→7이야.」 | 해라체(지침 위반) |
| high_function_theory_pages.dart:539~543 | 「함수가 아니다. 같은 y가 반복된다」 등 5개 | 「함수가 아니다(같은 y가 반복된다)」 형태 | 보기 안의 「~다.」 |
| high_function_theory_pages.dart:898 | 「5000원이다.」 | 「5000원이야.」 | 해라체 |
| high_function_theory_pages.dart:914 | 「생각한다.」 | 「생각하자.」 | 해라체 |
| high_calculus_problem_generator.dart:8165~8171 (H-DER-15 default) | `x³−3${k}x`, k∈{1,2}: k=1이면 x³−31x로 보이는데 정답은 ±√1이고, ±1 보기와 겹침 | `x³−${3*k}x`, k∈{2,5}, 보기 `±√(3k)` 추가 | Codex가 보고했지만 남아 있던 정답 불일치 |
| high_calculus_problem_generator.dart:8155·8157 | `(-∞`, `[-1,1]` | `(−∞`, `[−1,1]` | ASCII 하이픈 마이너스 |
| social_integrated_unit07b.dart:34 (PART 5 points) | 본문을 그대로 복사함 | 원고의 「자료 문제를 읽는 순서 ①~⑤」 | 원고 매핑 오류 |
| social_integrated_unit07b.dart:22, 26 | 「굽는다.가격이」처럼 문장이 붙음 | 문장 사이에 줄바꿈(`\n`) | docx 추출 때 줄바꿈이 사라짐 |
| social_integrated_unit07b.dart:159, 355, 363 | 「(가)…(나)」, 「갑…을:」, 「ㄱ.…ㄹ.」이 한 줄로 붙음 | 줄바꿈 | 읽기 어려움 |
| test/high_calculus_theory_tone_test.dart | 미분 P1 레벨(Word 해요체 이식)까지 반말 검사 → 실패 | `DerivativeTheoryP1.handles(level)`인 레벨은 제외(import 추가) | 승인된 P1 결정 때문에 깨진 기대값 |

백업:
- `high_calculus_continuity_theory_pages.dart.bak_20261112cx`
- `high_calculus_derivative_theory_pages.dart.bak_20261112cx`
- `high_calculus_integral_theory_pages.dart.bak_20261112cx`
- `high_function_theory_pages.dart.bak_20261112cx`
- `high_calculus_problem_generator.dart.bak_20261112cx`
- `social_integrated_unit07b.dart.bak_20261112cx`
- `test/high_calculus_theory_tone_test.dart.bak_20261112cx`

## 3. 결정이 필요한 것(구조·범위, 고치지 않음)

1. **적분의 우함수·기함수**: H-INT-05/07/09/12의 유형 이름(exampleTypes)과 예제에 「우함수」「기함수」가 파일 전체에서 95회 나옴.
   - 「미분·함수 단원 금지」 규칙에는 걸리지 않지만, 수학Ⅱ 교과서는 「f(−x)=f(x)인 함수」 식으로 씀.
   - 바꾸려면 유형 이름, exampleTypes, 테스트의 `generatorTypes`, 생성기 문구를 함께 고쳐야 해서 고치지 않음.
2. **H-INT-08 「양쪽 끝이 변수인 적분」**: `∫_{x}^{2x}f(t)dt` 미분에는 합성함수 미분(연쇄법칙)이 필요함. 미적분 범위라서 생성기 분기부터 정리해야 함.
3. **H-CONT 범위**: 예제와 생성기에 eˣ−3, cos x−x, sin(x²), log x가 나옴. 수학Ⅱ 연속 범위 밖이라서(공통규칙 22) 생성기 분기와 함께 정리해야 함.
4. **H-INT-12 종합 예제**: 앞 레벨 예제를 그대로 다시 씀(∫_{0}^{4}|x−2|dx, ∫_{−2}^{2}|2x|dx, y=x−2 넓이, y=x와 y=x² 등 6건). 숫자를 바꾼 새 예제로 바꾸는 것이 좋음.
5. **H-CONT·H-INT의 고정 문장 오답**: 「정의되지 않은 함수」, 「g(x)/0」, 「두 정적분의 곱」, 「0」 같은 채우기 보기가 많음(공통규칙 16). 예제를 다시 쓸 때 정답과 같은 형태의 오답으로 바꾸는 것을 권함.
6. **Codex가 보고한 생성기 문제 중 남은 것**: H-DER-18 kind 2 정답 판정, H-DER-13 「접점 수 = 직선 수」, H-DER-09 삼차 분기에 도달하지 못함, H-DER-08/14에 도달하지 못하는 분기.
   - 이번에는 H-DER-15만 고침.
   - 나머지는 미분 P1 재구성(Word 기준)과 겹치므로 그 작업에서 처리하는 것을 권함.
7. **INT2-07B OX 정답 순서**: 개념 OX가 0,1,0,1,0,1로 번갈아 나옴. 「승인된 원고의 정답 순서를 유지」한 것이라 그대로 둠.
8. **기존 실패 테스트** `high_function_graph_items_test`(2개): H-FN-23 Word 동기화(P2-A)로 그래프 종류가 바뀌어 'sideParabola'와 'line'이 없음. 이번 수정과 관계없음. 할 일 목록 「기존 실패 테스트 정리」에 이미 있음.

## 4. 테스트·분석

`flutter test`를 파일마다 따로 돌림. 초등 60,600문항 감사 테스트는 제외.

| 테스트 | 결과 |
|---|---|
| high_calculus_continuity_examples_test | 12 통과 |
| high_calculus_continuity_test | 13 통과 |
| high_calculus_derivative_examples_test | 17 통과 |
| high_calculus_derivative_test | 17 통과 |
| high_calculus_integral_examples_test | 12 통과 |
| high_calculus_integral_test | 24 통과 |
| integral_review_regression_test | 4 통과 |
| high_calculus_theory_dual_test | 16 통과 |
| high_calculus_theory_tone_test | 1 통과(수정 전 실패: 미분 P1 해요체) |
| high_calculus_generator_tone_test | 1 통과 |
| high_calculus_notation_regression_test | 1 통과 |
| high_calculus_wrong_answer_regression_test | 2 통과 |
| high_calculus_scope_test | 4 통과 |
| high_function_examples_test | 1 통과 |
| high_function_advanced_ids_test | 3 통과 |
| high_function_graph_items_test | 2 실패(기존, 3-8번 참고) |
| social_capitalism_app_test | 2 통과 |
| social_integrated2_catalog_test | 6 통과 |
| social_assessment_test | 10 통과 |
| social_integrated2_map_test | 9 통과 |
| social_notes_narrow_layout_test | 2 통과 |

`flutter analyze`(바꾼 7개 파일): error 0, warning 0. info 51건은 모두 `high_calculus_problem_generator.dart`에 원래 있던 스타일 info(unnecessary_brace 등)임.

## 5. Codex 다음 단계(H-FN 유리함수 + 23~25 드릴)에 대한 의견

- 순서는 지침 §6과 맞음. 다만 H-FN-23~30은 이미 exampleTypes와 70개 예제가 있고, 개정 Word 기준 동기화(P2-A)와 28~30 이식이 진행 중임.
  - 23~25는 **읽기 전용 감사**로 하고, `high_function_theory_pages.dart`, generator, bank/drill 편집은 맡은 쪽 하나로 정할 것을 권함(동시 편집 충돌 위험).
  - 유리함수 `high_rational_theory_pages.dart`는 아직 exampleTypes가 없으므로 Codex가 먼저 맡기에 알맞음.
- 이번에 반복해서 나온 실수를 다음 지시에 넣을 것을 권함:
  - 정답 위치를 고르게 하고 주기 패턴 금지.
  - 같은 함수인 보기 금지.
  - 「∫f」 같은 축약 표기 금지.
  - 보기와 지문에 해라체 「~다.」 금지.
  - 수학Ⅱ 범위 확인(연쇄법칙, 지수·삼각·로그 금지).
  - 종합 레벨은 숫자를 바꾼 새 예제로.
  - 풀이에 「N 번째 보기」 같은 위치 표현 금지.

## 6. 사용자 결정 반영 2026-11-12

3장의 결정 항목 1~4를 사용자 결정대로 반영함. 고치기 전 파일은 모두 `.bak_20261112dec`로 백업함. 커밋·빌드·배포·Firebase는 하지 않음.

### 결정 1. 적분: 짝함수·홀함수를 기본 용어로
- `high_calculus_integral_theory_pages.dart`: 우함수·기함수 95회 중 93회를 짝함수·홀함수로 바꿈. 처음 소개하는 적분5 【4】에만 「(우함수·기함수라고 부르기도 해)」를 남김(2회).
  - 482행 적분5 【4. 짝함수 · 홀함수】: 뜻(짝 f(−x)=f(x), y축 대칭 / 홀 f(−x)=−f(x), 원점 대칭)과, −a부터 a까지 적분하면 짝은 2∫₀ᵃ, 홀은 0이라 계산이 쉬워지는 이유를 넣음. 그림 `calc_even`을 붙임.
  - 504행 새 쪽 【5. 짝함수 · 홀함수 구분 표】: ① f(−x) 조건 ② 그래프 ③ 다항식 차수(짝수 차수+상수항 / 홀수 차수만) ④ 예(x², x⁴+3, |x| / x, x³, x³−2x / 둘 다 아님 x²+x) ⑤ [−a, a] 정적분. 오른쪽 칸에 짝×짝=짝, 홀×홀=짝, 홀×짝=홀을 넣음. 뒤 쪽 번호는 【6. 실수+반례】, 【7. 정리】로 밀림.
  - 675행 적분7 【4. 짝함수 · 홀함수 대칭】: 뜻과 대칭을 한 줄씩 다시 보여 줌(별명 주석은 넣지 않음).
  - 적분 앱에는 표 위젯이 없음. 그래서 dual 텍스트 안에 줄 단위 표(①~⑤ 행, 짝/홀 열)로 넣음.
- `high_calculus_problem_generator.dart`: 생성기 문구 16곳을 짝함수·홀함수로 바꿈(「주기함수」는 그대로 둠). 「【우함수】 f(−x)=f(x) (짝함수)」처럼 겹친 표기를 정리함.
- `calculus_theory_diagrams.dart`: 그림 설명 2곳을 「짝함수 y=x²」, 「홀함수 y=x³」로 바꿈.
- docs Word(9월 7일 내보낸 구판) H-INT-04/05/07/12: 본문 용어 23곳을 바꿈. 05 【4】 제목에 「우함수·기함수라고 부르기도 함」을 붙임. 표는 Word에 넣지 않음. 앱과 맞추려면 다시 내보내야 함.

### 결정 2. 적분8 ∫_{x}^{2x}f(t)dt는 [심화]로
- 기존 관례([심화] 꼬리표)를 따름. 유형 이름은 「양쪽 끝이 변수인 적분 [심화]」(1150행 exampleTypes)이고, 예제는 적분8 맨 끝 1882행으로 옮김. 문제 앞에 [심화]를 붙이고, 풀이에 「합성함수 미분이 필요한 심화 내용」을 덧붙임. 정답 위치는 2.
- 개념 【4. 숫자 예】 779행의 K(x)=∫ₓ²ˣ 2t dt 문단 앞에도 [심화]를 붙임.
- 생성기 `_int8At` default 분기(index%8==7)는 기본 묶음에서 뺌. 그 자리에는 기본 문항 「F(x)=∫_0^x (3t²+m) dt 이면 F′(1)=?」(정답 m+3)을 넣음(10261행). 원래 문항은 지우지 않고 공개 메서드 `int8BothEndsAdvancedAt`(10275행)으로 옮김. 지금은 이 메서드를 부르는 곳이 없음.

### 결정 3. 연속: eˣ·sin·cos·log 제거
- `high_calculus_continuity_theory_pages.dart` 15곳:
  - 개념 문장: 171, 229, 471, 733, 1165, 1172, 1185, 1399, 1407행.
  - 예제: 360, 1245, 1255, 1429, 1467행.
- 유형 이름을 「지수함수 근의 존재」에서 「분수식 방정식 근의 존재」로, 「삼각함수 근의 존재」에서 「√가 있는 방정식 근의 존재」로 바꿈.
- 예제 정답:
  - 3/(x+1)=x → f(x)=3/(x+1)−x, [0,2]. f(0)=3, f(2)=−1이고 분모가 0이 아님.
  - √x=3−x → h(x)=√x+x−3. h(1)=−1, h(4)=3.
  - 두 합성함수 판정 → √(x²+1). 함정 보기는 √(x²−1).
  - 연속인 함수 고르기의 log x 보기 → √(x−1).
  - 합의 연속의 log f 보기 → √f.
- 생성기 5곳:
  - 5866행: 「f가 삼각함수」 → 「f가 [a,b]에서 연속인 분수식」.
  - 6008행: eˣ−3 → g(x)=3/(x+1)−x, g(0)=3, g(2)=−1.
  - 6027행: cos x=x → √x=3−x, h(1)=−1, h(4)=3.
  - 6111·6113행: sin, cos 보기 → 1/(x+2), √x.
  - 6238행: sin x와 x² → √(x+1)과 x². f(g(x))=√(x²+1), g(f(x))=x+1.
- 문항 의도(사이값으로 근 존재, 합성 연속, 적용 가능한 상황)는 그대로 두고 값을 다시 계산함(sympy). 연속 docs Word(구판)에는 sin·eˣ가 남아 있음. 다시 내보낼 때 반영됨.

### 결정 4. 적분12 종합: 앞 단원 예제를 그대로 쓴 6개를 새 예제로
| 유형 | 새 문제 | 정답 |
|---|---|---|
| 두 곡선 넓이 종합 | y=2x와 y=x²으로 둘러싸인 넓이 | 4/3 |
| 축을 가로지르는 넓이 종합 | y=2x, [−1,3]에서 x축과 사이 넓이 | 10 (정적분 8) |
| 이동한 절댓값 종합 | ∫_{0}^{4}\|x−1\|dx | 5 |
| 상수배 절댓값 종합 | ∫_{−2}^{4}\|3x\|dx | 30 |
| 상쇄와 실제 넓이 종합 | y=6−2x, [0,6] 실제 넓이 | 18 (정적분 0) |
| \|∫f\|와 ∫\|f\| 종합 | f(x)=x−1, ∫_{0}^{3}\|f\|−\|∫_{0}^{3}f\| | 1 |
- 모두 sympy로 다시 계산함. 보기는 5개이고 겹치지 않음. 풀이에 「N 번째 보기」 표현이 없음.
- 적분12 정답 위치는 13545311542234432. 1~5번 개수는 3/3/4/4/3이고, 같은 번호는 최대 2번까지만 이어지며 주기 패턴이 없음.

### 테스트 기대값 수정(내용 변경으로 깨진 것만)
- `test/high_calculus_integral_examples_test.dart`: 유형 이름(짝·홀)과 적분8 순서([심화]를 맨 끝으로)를 고침.
- `test/high_calculus_integral_test.dart`:
  - 우함수·기함수를 검사하던 4곳을 짝함수·홀함수 검사로 바꿈.
  - 별명 주석, 표 내용, 곱 규칙 검사를 추가함.
  - 「[심화] 문항은 기본 묶음에 없고 심화 메서드로 남는다」 테스트 1개를 추가함.
- `test/high_calculus_continuity_examples_test.dart`: 바뀐 유형 이름 2개와 독립 검산 정답 3개를 고침.

### 결과
- `flutter test`(파일마다 따로, 초등 60,600 감사는 제외): 모두 통과.
  - integral_examples 12, integral 25, integral_review_regression 4
  - continuity_examples 12, continuity 13
  - theory_dual 16, theory_tone 1, generator_tone 1, notation_regression 1, wrong_answer_regression 2
  - scope 4, integral_bounds 9, integral_limit 12
  - math_caret_superscript 3, high_geo_routing_and_catalog 4
  - derivative 17, derivative_examples 17
- `flutter analyze`(바꾼 7개 파일): error 0, warning 0. info 51건은 생성기에 원래 있던 스타일 info로, 수정 전과 같음.
