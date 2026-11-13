# 영어 문법 보수 P1 — Codex 지시서 (2026-11-01)

근거 문서: `docs/codex/english_grammar_audit_20261101.md` (감사 결과 전체). 이 문서는 그중 **직접 고치지 않고 Codex에 맡기는 큰 작업**만 모았다.

## 0. 공통 규칙 (모든 항목에 적용)

- 수정 전 대상 파일의 mtime과 `Get-FileHash`를 기록하고, `<파일>.bak_20261101<a,b,c…>`로 백업한다. 이미 있는 백업은 절대 덮어쓰지 말고 다음 미사용 글자를 쓴다.
- UTF-8 **BOM 없이** 저장하고 기존 줄바꿈(LF/CRLF)을 그대로 유지한다. PowerShell의 `>`·`Out-File`은 UTF-16이 되거나 한글이 깨지므로 쓰지 말고 `[IO.File]::WriteAllText(path, text, New-Object Text.UTF8Encoding $false)` 또는 Node로 쓴다.
- **레벨 ID(`E-GR-B-*`, `E-GR-D-46…59B`)는 절대 바꾸지 않는다.** 표시용 번호·제목·카탈로그만 바꾼다.
- git 명령 금지. ColorBurst/colorburstV2 건드리지 않는다. Codex 소유 `memory_h1_*` 파일은 수정하지 않는다.
- Dart 수정 후 `flutter analyze` (error 0 필수, 기존 info는 무시 가능). 존재하는 파일만 import한다.
- 테스트는 `flutter test <파일>` 로 **한 파일씩** 실행한다. `dart test`는 쓰지 않는다.
- 이미 직접 수정한 항목(건드리지 말 것): `d52x-w29`, `d49b-w15`, `b14b-w21`, `b14b-w22`, `b14e-w13`, `b12-k5`, `b12-k6`, `b12-k20` (백업 `.bak_20261101a`).
- 알려진 기존 실패: `flutter test test/grammar_practice_item_test.dart` 가 `d52p-w1`(`grammar_practice_rel_adv2_bank.dart` L6)의 한글 힌트 `〔 〕` 때문에 실패한다(시제 단원이 아닌데 힌트 포함). 이번 수정과 무관하며, 이 문서 7항에서 함께 처리해도 된다.

---

## 1. 정답 위치 공식 결함 + 원본 데이터 재균형

**문제**
- `lib/features/english_grammar/domain/grammar_models.dart` L221–250 `GrammarMcProblem.balancedForDisplay()`의 L237–238:
  `targetIndex = (numbers.first + numbers.last − 1) % options.length`
  id에 숫자가 하나뿐이고 보기가 4개면 정답이 ②/④(인덱스 1·3)에만 놓인다. B-ART, B-ARTB, B-NOUN, B-FIVE, B-PREP, B-QTY가 이 영향.
- 원본 데이터가 한쪽으로 치우쳐 있음: 91개 단원 중 70개 플래그. 원본 전체 ①463 ②641 ③285 ④162 (n=1551). 표시 후 ①393 ②431 ③388 ④339.
- OX 문항은 `balancedForDisplay`가 건드리지 않음: O 34 / X 63 (X 65%).
- 표시 후에도 한 위치 40% 초과 단원: B-00, B-01, B-01B, B-ART, B-ARTB, B-NOUN, B-FIVE, B-PREP, B-QTY, B-08, B-08B, B-10, B-10B, B-20C, D-52D (경계 40%: B-11C, B-11D, B-20, B-20B).

**작업**
1. `balancedForDisplay`를 문항 id가 아니라 "단원 내 문항 순번"을 기준으로 정답 위치를 분배하도록 고친다(예: 단원 문항을 순서대로 돌며 ①②③④를 순환하되 직전 두 문항과 같은 위치가 3번 연속되지 않게). 결정론적이어야 하며(같은 입력=같은 출력) 앱 재실행·워크시트·대결 모드에서 결과가 일정해야 한다.
2. 원본 raw 데이터(미니퀴즈 `GrammarMcProblem` 정의 파일들)도 같은 기준으로 정답 보기 순서를 재배치한다. 정답 텍스트·해설·ID는 그대로, 보기 순서와 `correctIndex`만 바꾼다. 보기에 "①②" 같은 상호 참조("둘 다", "위 모두")가 있으면 순서를 바꾸지 않는다.
3. OX 문항: 단원별 O/X 비율을 50±10%로 맞춘다. 필요하면 일부 X 문항을 O로 쓰이는 문장(옳은 진술)으로 바꾸고 해설을 맞춘다.
4. 호출부 확인(수정 필요 시 함께): theory screen L164, practice session L124/L162, banks L200, grammar_eval L193/L206, worksheet exporter L131/L153/L517/L539, duel_question_factory L109/L275/L278.

**완료 기준**
- 모든 단원에서 한 위치 정답 비율 ≤ 40%, 같은 위치 정답 3연속 없음 (원본 데이터와 `balancedForDisplay` 출력 둘 다).
- OX 단원별 O 비율 40~60%.
- 위 조건을 강제하는 단위 테스트 신설(예: `test/grammar_answer_position_balance_test.dart`): 전 단원 순회.
- 기존 grammar 관련 테스트 통과.

**테스트**: `flutter analyze`; `flutter test test/grammar_answer_position_balance_test.dart`; 영향받는 기존 `test/grammar_*_test.dart`를 한 파일씩.

---

## 2. 사역동사 복수 정답 33문항 (D-46 ~ D-48B)

**문제**: 구성(compose) 문항의 오답 보기에 다른 사역동사(make/let/have/get/force/allow/…)가 들어 있고 `acceptedVariants`(`var`)가 비어 있어, 한글 뜻만으로는 정답이 하나로 정해지지 않는다.

**대상 ID (33개)**
- d46-w11
- d47-w1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 15, 16, 17, 18, 19, 20, 21, 22, 24, 25, 26, 27, 29, 30
- d48-w1
- d48b-w1, 2, 3, 14, 26

**작업** (항목마다 아래 중 하나)
1. 한글 뜻에 허락/강제/지시/사전 약속 같은 뉘앙스를 넣어 사역동사가 하나만 맞게 한다 (let=허락, make=강제, have=지시/부탁, get=설득해서 하게 함, help=돕다).
2. 정말 동의어로 인정할 수 있으면 `acceptedVariants`에 추가한다.
3. 경쟁하는 사역동사를 오답 보기에서 빼고, 동사 형태(원형/to부정사/p.p./-ing)만 가르는 오답으로 교체한다.
- `d47-w10/11/12`는 같은 문장 틀이고 한글 뉘앙스로만 구분되므로 서로 겹치지 않게 뉘앙스를 분명히 한다.
- 정답 단어열, ID, 문항 수(30) 유지.

**완료 기준**: 33문항 모두에서 "한글 뜻 → 정답 하나"가 성립(허용 변형 포함). 감사 스크립트 또는 신규 테스트가 사역동사 오답 보기 + 빈 `var` 조합이 0건임을 확인.

**테스트**: `flutter analyze`; 사역동사 관련 `test/grammar_*causative*_test.dart`(있는 것) 한 파일씩; `flutter test test/grammar_practice_item_test.dart` (0항의 기존 실패 제외하고 새 실패 없음).

---

## 3. 미니퀴즈를 이론 페이지에서 분리 (잠긴 규칙)

**문제**: 이론 페이지 안에 미니퀴즈가 섞여 있다. 잠긴 규칙은 이론과 문제를 분리하는 것. 이론 페이지 994쪽 중 422쪽에 `miniChecks`가 있다.

**파일**: `lib/features/english_grammar/presentation/grammar_theory_screen.dart`
- L50 `_showMini`, L112–114 `_dualMini`(`useSideBySideLearningLayout`), L345–346 `dual`/`hideConcept`, L420–427, L700–713, L733–745, `_pagesWithIntro` L164.

**작업**
1. 이론 페이지에서는 미니퀴즈 UI를 제거하고, 같은 페이지의 미니퀴즈로 이동하는 별도 화면(별도 route/위젯)을 만든다. 이동 시점은 해당 이론 페이지 직후 또는 단원 이론 끝(기존 진행 흐름과 맞게 결정, 진행도/정답 기록 로직은 그대로 재사용).
2. 좌우 레이아웃은 기존 `useSideBySideLearningLayout` 판정을 그대로 사용한다(임계값은 감사에서 확인하지 못했으므로 코드에서 확인하고 변경하지 않는다). 넓은 화면은 좌=개념/지문, 우=문제, 좁은 화면은 세로 배치.
3. `miniChecks` 데이터 구조와 ID는 바꾸지 않는다. 뒤로 가기·이어하기 동작이 깨지지 않게 한다.

**완료 기준**: 이론 화면 위젯 트리에 `GrammarMcProblem` 선택지 UI가 없다. 분리된 화면에서 기존과 같은 문제가 같은 순서로 나온다. 좌우/세로 레이아웃 위젯 테스트 존재.

**테스트**: `flutter analyze`; `flutter test test/grammar_theory_screen*_test.dart`(있는 것)와 신규 위젯 테스트를 한 파일씩.

---

## 4. 2사이클 단원이 1사이클 기초를 다시 가르치는 문제

사이클1 내용을 다시 강의하지 말고, 그 위에 쌓는 내용으로 다시 쓴다. 이미 배운 개념은 "복습 한 줄 + 링크/참조"로 줄이고 새 내용에 분량을 쓴다.

| 단원 | 문제 | 겹치는 사이클1 |
|---|---|---|
| D-50 / D-51 | D-50 페이지가 "1. 문장의 핵심 찾기 / 2. 목적어와 보어 / 3. 1~5형식 / 4. 시제·조동사·태" | B-03~B-05 등 문장 형식·시제 단원 |
| D-59 | 페이지 3–7이 stop/remember/forget/try 재설명 | B-21C |
| D-58 | 페이지 9–10 so that / so…that / too…to | B-21E, D-52E |
| D-49C | 페이지 1, 2, 7이 감각동사 2형식 | B-03 |

경미한 중복(P2): D-49 p6 (B-17 -ing), D-52R p8 / D-59B p5–6 (B-20 -ing), D-57 p2 (B-11B~11D).
문장 단위 중복은 낮음(문제은행 11/1410, 미니 5/899)이라 문장 교체보다 **이론 페이지 재작성**이 핵심.

**완료 기준**: 각 단원 이론이 사이클1 개념을 새로 정의하지 않고 사이클2 고유 쟁점(예: 형식 간 전환, 준동사 의미 차, 혼동 쌍)에 집중. 페이지 수·ID·miniChecks ID 유지. Word 원고(`applied_manuscripts`, `server_content`)도 같은 내용으로 갱신(6항 규칙).

**테스트**: `flutter analyze`; 해당 단원 테스트(`test/grammar_*50*`, `*51*`, `*58*`, `*59*`, `*49c*` 등 존재하는 파일)를 한 파일씩.

---

## 5. 누락된 수량표현(B-QTY) Word 원고 작성

- 현재 `docs/english_grammar/applied_manuscripts/E-GR-B-QTY.docx`는 수량표현이 아니라 **"49 수일치 심화1 · 앱 맵 49 · E-GR-B-33"**(수일치) 내용이다.
- 앱 내용(`E-GR-B-QTY`): many / a few / much / a little / some / any / a lot of / a cup of tea. 이론 페이지: "1. 목표: 명사 뒤에 양을 붙이다 / 2. 셀 수 있을 때: many / a few / 3. 세기 어려울 때: much / a little / 4. 양쪽 모두: some / any / a lot of / 5. 전치사 of로 단위를 잇는다 / 6. 한 줄로 모아 읽기".

**작업**
1. 앱의 B-QTY 이론·미니·연습 데이터를 기준으로 다른 단원 원고와 같은 서식(스타일 `H2Custom`, `OneLineCustom` 등)으로 새 원고 작성. 기존 수일치 내용은 해당하는 수일치 단원 원고에 이미 있는지 확인 후 옮기거나 폐기(내용 손실 금지: 백업 필수).
2. 반영 위치: `applied_manuscripts/E-GR-B-QTY.docx`, `server_content/docx/E-GR-B-QTY.docx`, `server_content/pdf/E-GR-B-QTY.pdf`, `catalog.json` 항목.
3. `data/grammar_manuscripts.dart`의 등록은 그대로 유지(ID 불변).

**완료 기준**: 원고 제목/본문/푸터가 수량표현이고, 앱 이론 6페이지와 순서·예문이 일치. docx와 pdf 모두 갱신. catalog.json 항목의 앱 맵 번호가 앱과 일치.

---

## 6. Word 번호·푸터·catalog.json을 앱 맵과 동기화

**현황**
- Word 제목 번호가 앱 번호와 다른 파일: 91개 중 78개.
- 푸터에 옛 패밀리 ID가 남은 파일 55개: "앱 맵 NN · E-GR-…" (E-GR-B-22~65, E-GR-S-01~05 등).
- `docs/english_grammar/catalog.json`: B-01 항목 없음(90개), 35개 항목의 앱 맵 번호가 앱과 다름.
- 앱 맵 번호 7이 중복: B-PREP "07 전치사구"와 B-QTY "07B 수량표현" (B 계열 44개가 43개 번호를 공유).
- B-16 ID 공백, D 계열 ID는 46~59B인데 제목 번호는 43~89 (예: `E-GR-D-46` 제목은 "43 사역동사1").
- 사이클 정의가 `cycle2_curriculum.md`, `cycle3_curriculum.md`, catalog에서 서로 다름.

**작업**
1. 기준표를 정한다: 앱의 맵 정의(`grammar_map_tabs.dart` 등)의 번호를 단일 기준으로 삼고, 중복 7은 B-PREP=07, B-QTY=07B(또는 앱에서 표시하는 방식)로 **표시 번호만** 구분한다. **레벨 ID는 바꾸지 않는다.**
2. 기준표(ID → 앱 맵 번호 → 제목)를 `docs/english_grammar/` 아래 CSV/MD로 먼저 만든다.
3. 각 docx의 제목 번호·푸터를 기준표에 맞게 수정(`word/document.xml`, `word/footer*.xml`). 텍스트가 여러 run으로 쪼개져 있으면 run 단위로 안전하게 치환하고, 치환 후 docx를 다시 열어 검증. 파일마다 백업 필수.
4. `server_content/docx`·`server_content/pdf`를 재생성/동기화하고 `catalog.json`을 91개로 맞춘다(B-01 추가).
5. 사이클 정의 문서 3종의 불일치를 기준표 기준으로 정리.
6. 참고: Word 파일이 앱 데이터보다 오래됨(최신 docx 2026-10-11 vs `grammar_tense_track.dart` 10-27, `grammar_map_tabs.dart` 10-30). 이후 앱 텍스트 변경분도 점검. 특히 D-52X 이론 예문 `No less than ten students volunteered.`의 한글 "자원한 학생이 적어도 열 명이나 되었다."(applied/server_content 두 docx와 PDF)는 앱 문제은행 d52x-w29와 같은 오류(no less than ≠ 적어도)이므로 "무려 열 명이나 되었다."로 고친다.

**완료 기준**: 91개 docx 제목 번호·푸터가 기준표와 100% 일치, `catalog.json` 91개 항목·번호 일치, 번호 중복 없음, 레벨 ID 변경 0건(`git diff` 대신 ID 목록 스냅샷 비교).

**테스트**: manuscript 등록 관련 `test/grammar_manuscript*_test.dart`(있는 것) 한 파일씩; `flutter analyze`.

---

## 7. P2 항목

1. **단원 내 중복 문장 27쌍**: 감사 문서 2e 목록 기준으로 한쪽을 다른 예문으로 교체(정답 단어열이 달라지므로 해설·한글·오답 보기 모두 갱신, ID 유지). 교차 단원 중복 265건은 대부분 복습 단원 재사용이라 그대로 두되, 같은 단원 흐름에서 연속 노출되는 것만 정리.
2. **D-53 / D-53B / D-53C 고정 오답**: 오답 보기가 거의 항상 will / rains / am (D-53: will 30/30, rains 30/30, am 29/30, 53B·53C는 24~26/30)이라 오답 소거만으로 풀린다. 가정법 개념에 맞는 오답(had, would have, were, were to 등)으로 문항별로 바꾼다.
3. **추가된 주어 한글 불일치**: `b17-w4`("웃고 있는 소녀가 손을 흔들었다" vs "waved at us"), `b17-w5`/`b17-w15`/`b18-w10`("I heard a crying baby"), `d52f-w20`("we"), `d52v-w15`, `d52e-w27`, `d52c-w27/28` — 영어 정답에 없는 주어/뜻이 한글에 있는지 확인해 한글을 영어 정답에 맞춘다.
4. 0항의 기존 실패 `d52p-w1` 힌트 `〔 〕` 제거 또는 테스트 대상 조정.

**완료 기준**: 위 항목별로 감사 스크립트 재실행 시 해당 건수 0, 관련 테스트 통과.

**테스트**: `flutter analyze`; 수정한 뱅크에 대응하는 `test/grammar_*_test.dart`를 한 파일씩; `flutter test test/grammar_practice_item_test.dart`.