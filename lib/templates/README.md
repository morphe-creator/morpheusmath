# lib/templates — 공용 템플릿 목록 가이드

모든 과목 · 단원 화면은 여기 있는 **공용 템플릿에 데이터만 채워서** 만듭니다.
단원마다 화면 · 대응 · 문제 생성 코드를 따로 짜지 않습니다(T-224, 2026-12-05).

## 0. 새 단원 작성 전 확인 규칙 (꼭 이 순서)

1. **확인** — 새 단원을 쓰기 전에 아래 「템플릿 목록」에서 맞는 템플릿을 찾는다.
2. **있으면** — 그 템플릿의 「채울 데이터 칸」만 채운다. 화면 코드 · 대응 코드 · `Random` 생성기를 새로 쓰지 않는다.
3. **없거나 부족하면** — 새 템플릿이나 새 데이터 칸을 어떻게 만들지 **먼저 장휘님께 제안**한다(화면 유형, 칸, 예시 단원).
4. **승인 후 공용으로 추가** — `lib/templates/<이름>/` 에 넣고, 아래 목록에 한 줄 등록하고(테스트 파일 포함), 테스트를 붙인다.
5. **사용** — 그 다음에 그 템플릿으로 단원을 만든다. 다음 단원도 같은 템플릿을 쓴다.

가드 테스트 `test/templates/templates_guard_test.dart` 가 이 규칙을 지킵니다.
- 새 파일에서 `Random(` · `Random.secure` 를 쓰면 실패(옛 생성기는 `test/templates/guard_allowlist.txt` 로 동결).
- 단원 파일(`…/units/`, `…_units/`)이 `lib/templates/` 밖의 화면(`presentation/` · `template/`)을 import 하면 실패(기존 파일은 목록으로 동결).
- 이 README 목록에 없는 템플릿 폴더 · import, 목록에 적은 테스트 파일이 없으면 실패.

## 1. 템플릿 목록

| 폴더 | 화면 유형 · 용도 | 채울 데이터 칸 | 예시 단원 | 테스트 |
|---|---|---|---|---|
| `node_v2/` | 노드형 단원(단원 트리 → 개념 → Step 1~4 자료 소통 · 수치 변형 풀이 → 심화 · 모의고사). 고등 선택과학 v2 템플릿을 옮긴 것 | `UnitSpec`(area · concept · steps[`StepSpec`: materials · `VariantRule` · `QuizOpt`] · lab · mock) | 고등 물리Ⅰ·화학Ⅰ·생명Ⅰ·지구Ⅰ 30단원, 역학과 에너지 6단원 (`science/high_sci_v2/units`, `mech_units`) | `test/templates/node_v2_move_test.dart` |
| `response/` | 공용 답변 대응 모듈(모든 템플릿이 학생 답을 넘기면 판정 · 피드백 · 힌트/재시도/해설 · 약점 기록 · 연속 정답 · 효과). 화면이 아니라 템플릿 안에서 부르는 부품 | 문항마다 `ResponseSpec` 하나(아래 「대응 방식」 표) 또는 `{'mode': …}` 데이터 | 수학 `ElemProblem` 은 `responseSpecFromElem` 으로 바로 연결 | `test/templates/response_engine_test.dart`, `test/templates/response_effects_test.dart` |
| `summary/` | 요약(한 장 요약): 핵심 정리 → 용어 · 공식 → 자주 하는 실수 → 호롱이 한마디 | `SummarySpec`(title · points · terms · mistakes · horong) | (새 템플릿 — 첫 적용 단원은 다음 단계에서 정함) | `test/templates/summary_and_prereq_test.dart` |
| `prereq/` | 선수 개념 복습 묻기: 개념정리 「시작」 → 호롱이 「관련 개념을 복습하고 갈까요?」 O/X → O 면 준비 개념 확인 | 단원 id · 제목 · 준비 개념 수(수학은 `ElemPrereqChecklist` 데이터 그대로) | 중2 「유리수와 순환소수」 등 초5~고2 수학 대단원 전부 | `test/templates/summary_and_prereq_test.dart`, `test/prereq_checklist_test.dart` |
| `math_script/` | 수학 대본 재생: 왼쪽 칠판(식으로 그리는 그래프) + 오른쪽 메신저식 대화, 대본 검사기, 개발자 전용 실험소 | 대본 텍스트 파일 하나(`assets/math_script/*.txt`): `호롱:` `질문:` 보기·`→`반응·`정답:` · `왼쪽:` 상태(`그래프:` `구간:` `점:` `강조:` `음영:`) | 0725 사차함수 1단계 시범 · 2단계 서식 예 | `test/templates/math_script_test.dart`, `test/templates/math_script_lab_test.dart` |
| `concept_recap/` | 마지막 정리(되묻기 정리): 개념 대화 본편이 끝난 뒤 물음 없는 별도 화면. 호롱 짧은 되묻기 → 학생 탭(보기 또는 「생각해 봤어요」) → 핵심 한 줄 → 끝에 정리 그림. 넓은 화면은 왼쪽 핵심 모음/정리 그림 · 오른쪽 대화. 점수 · 구슬 · 진도에 세지 않음 | 원고 맨 끝 `## 마지막 정리` 구역: `정리그림:` · `호롱:`(인트로) · `되묻기:` · `보기:`(선택) · `정답:` · `핵심:` → `ConceptRecap` | 생활과 윤리 ETH-01~24 (사회 txt 로더 `social_concept_txt.dart` · `social_concept_dialogue.dart`) | `test/templates/concept_recap_test.dart` |
| `practice_txt/` | 교과 공통 문제 txt(`*.practice.txt`) 파서 · 품질 점검 · 진술 은행 뽑기(순수 Dart, 화면 없음). 정보 `INF-xx.practice.txt` 문법(`@unit` · `@concept자료` · `@자료` · `@문항`, 단계 OX · 자료해석 · 실전1 · 실전2)을 그대로 읽고, 사회용 칸을 더함 | `@자료`: 제목 · 본문 · 행 · 이미지 · 그래프 + `화자:`(사상가 목소리 글) · `대화: 갑 \| 말` · `벤: A \| B \| C` + `영역: ㄱ \| AB` / `@진술`(공유 OX 은행): 진술 · 정답 · 해설 · 자료 · 단계 · 사상가 · 오류구절 · 교정 / `@문항`: `ㄱ:`~`ㅁ:` 진술 ID(〈보기〉 조합형, 정답 자동 검사) → `PracticeBank` · `reviewPracticeBank` · `draw` | 윤리와 사상 THT-01~05 초안(`docs/social_concept_drafts/THT-xx.practice.txt`), 정보 INF-01 호환 | `test/templates/practice_txt_test.dart` |
| `source_blocks/` | 문제 자료 화면 부품: 사상가 목소리 글(화자 칩 + 글 상자) · 갑·을 대화 · 세 집합 벤 그림(코드로 그림, 영역 ㄱ~ㅁ) · 표. 해설에 은설 · 흑설 말풍선 없음 | `PracticeSourceView(source)` 하나, 또는 `ThinkerPassageBlock(speaker · lines)` · `DialogueBlock(turns)` · `Venn3Diagram(labels · regions)` | 윤리와 사상 실전2(공자 · 묵자 · 한비자 벤, 갑·을 대화) | `test/templates/source_blocks_test.dart` |
| `unit_select/` | 공용 단원 선택 「2단 스플릿 워크북형」(2026-12-17 장휘님 시안 B 확정). 상단 과정·학년 세그먼트 + 공용 액션 슬롯(오답노트, 과목별 시험 보기·학습지 만들기 — 연결된 것만). 넓은 화면은 왼쪽 단원 목록(번호 배지 · 제목 · 단계 진도 도트 · 선택 강조) / 오른쪽 선택 단원 상세(제목 · 한 줄 요약 · 진행 막대 + 2열 단계 카드 · 상태 칩). 폭 760 미만은 단원 목록 → 상세 전환(「단원 목록」·뒤로가기로 복귀). 단계 화면에서 돌아오면 다시 그림 | `UnitSelectSplitView(accentColor · units[UnitSelectUnit: id · number · title · eyebrow · summary · stages[UnitSelectStage: title · description · icon · completed · statusLabel · tone · onOpen]] · segments · actions · listTitle · listMeta · legend · onRefresh)` | 기술·가정 학습실(`tech_home/tech_home_classroom.dart`) | `test/templates/unit_select_split_view_test.dart`, `test/tech_home_classroom_test.dart` |
| `response/assessment_screen.dart` + `response/paper_tokens.dart` | **과학·사회·정보 공용 O/X · 자료해석 · 실전 화면**(2026-12-13 장휘님 승인 t3584u). 넓은 화면(폭 840 이상 · 글자 150% 이하)은 왼쪽 문제·자료 고정 스크롤 / 오른쪽 `[보기 \| 해설]` 탭, 좁은 화면은 위 접이식 문제(최대 40%) + 아래 탭. 같은 보기 두 번 터치 확정(첫 터치 「선택」), 제한시간 없으면 확정 0.4초 뒤 해설 탭 자동 전환, 제한시간 있으면 제출 후 결과에서만 해설. 상단 `가− 100% 가+` 글자 크기(기기 저장). `PaperTheme.of` 로 다크 앱 테마 위에서도 글자가 진한 잉크색 | `AssessmentScreen(unit · mode · items[AssessmentItem] · heading · timeLimit · subjectAccent · subjectBadge · deferExplanation · onCompleted · onSubmitted · exitLabel)` / `AssessmentItem`(prompt · options · correctOption · optionFeedback · clauses+falseClause(문장 고르기) 또는 phraseChoices+falsePhrase(구절 고르기) · correction · explanation · material · hint) | 통합과학1·2, 물리·화학·생명·지구, 사회 숙제·선택과목, 정보 INF-xx(`InformaticsPracticeScreen` 이 어댑터) | `test/assessment_screen_paper_theme_test.dart`, `test/science_assessment_design_test.dart`, `test/informatics_*_test.dart` |


### 공용 O/X · 실전 화면 색 규칙 (`response/paper_tokens.dart`, 2026-12-13)

- 화면 최상단은 반드시 `Theme(data: PaperTheme.of(context, accent: …))` 로 감싼다(AssessmentScreen 은 스스로 감싼다). 색을 직접 주지 않은 글자 · AppBar 제목 · 표 · 힌트도 `PaperTokens.ink`(#2A241C)로 나온다.
- 면: 바탕 #F6F1E7 · 카드 #FFFBF4 · 옅은 면 #F9F4EA · 표 머리 #EDE4D3 · 테두리 #D4C4A8 · 구분선 #E7DCC8. 글자: 본문 #2A241C · 보조 #5A4E40 · 비활성 #9C8F7E.
- 상태(글자 대비 4.5:1 이상): 선택 #E4F0F2 / 테두리·글자 #1F4E5F 「선택」 · 정답 #E5F4EC / #2E7D32 / #1B5E20 「✓ 정답」 · 오답 #F8E4DC / #C62828 / #9A2A1A 「✕ 내 답」 · 제한시간 기록 「내 답」(선택색).
- 과목 포인트 색은 진행 막대 · 탭 밑줄 · 과목 배지 · 다음 버튼에만: 과학 #1F6F62 · 사회 #1E4D8C · 정보 #2F6B3A.
- 해설 칸에 은설 · 흑설 말풍선을 넣지 않는다(「핵심 정리 · 호롱이 해설」 글 상자).

## 2. 답변 대응 모듈 (`response/`)

템플릿은 `import 'package:morpheusmath/templates/response/response.dart';` 하나만 하고,
학생이 답하면 `engine.respond(itemId, spec, answer)` 를 불러 돌려받은 결과대로 그립니다.
**단원별 대응 코드는 금지**입니다. 대응 방식은 아래 이름 중 하나를 데이터로만 고릅니다(적지 않으면 `basic`).

| 이름 | 대응 방식 | 데이터 칸 |
|---|---|---|
| `basic` | 기본: 정답/오답 표시 + 해설 | answer |
| `ox` | O/X + 몰라요. 몰라요는 오답과 따로 기록, 벌점 없이 힌트로 | truth · wrongWhy |
| `choice` | 객관식 · ㄱㄴㄷ 조합형. 보기별 오개념 피드백 · 태그. ㄱㄴㄷ는 진술별 ○/× 이유를 자동으로 붙임 | options[text · why · ok · tag · combo] · bogi[label · text · truth · why] |
| `numeric` | 수치 입력. 6/4 = 1.5 = 3/2 동치, 단위 누락 · 다른 단위, 부호 실수, 흔한 오답값별 피드백 | answer · unit · requireUnit · wrongValues{값: feedback · tag} |
| `steps` | 단계별 풀이. 틀린 첫 단계의 힌트만 | steps[label · answer · hint · tag] |

모든 방식 공통 칸: `hints`(오답 뒤 차례로) · `explanation` · `remedial`(같은 오개념 2번이면 해설 대신) · `typeId` · `maxTries`(기본 2) · `ask`(질문 버튼 답변).

- **공통 흐름**: 첫 오답 → 힌트 + 재시도 → 그래도 틀리면 해설(같은 오개념 반복이면 보충).
- **질문 버튼**: 「왜 그래요?」「다시 설명해 줘요」「예시 보여 줘요」 → `ask` 에 미리 쓴 호롱이 답. 없으면 해설 · 힌트.
- **약점 기록**: `WeaknessSink`(기본 메모리, 앱은 `PrefsWeaknessSink` 키 `templates_weakness_v1`). 오답과 몰라요를 따로 센다.
- **연속 정답**: 3 · 5연속 콤보 효과, 5연속마다 `ResponseNext.suggestNextType`(다음 유형 제안).
- **보상 자리**: `ResponseEngine(onResult: …)` — 판정마다 `ResponseEvent` 가 온다. 보상 지급(T-229)은 여기에 꽂는다. 콜백 예외는 삼킨다.
- **효과**(`ResponseFeedbackLayer`): 정답 빨간 동그라미 도장 · 재시도 후 정답 작은 세모 · 오답 빗금 + 살짝 흔들림(6px, 0.3초) · 몰라요 파란 물음표 · 3/5연속 배지.
- **소리**(`QuizResponseSound`): 앱 효과음 서비스(`QuizSoundService`)와 그 설정(효과음 켜기/끄기 · 크기)을 그대로 따른다. 새 에셋 없이 앱에 있는 소리만: 정답 `assets/sound/correct.mp3`, 오답 `assets/sound/wrong.wav`, 몰라요 `assets/sound/blink-93025.mp3`(짧고 부드러운 소리).
- **사회 · 과학 O/X 두 번 탭 규칙**: 같은 보기를 두 번 눌러 확정하는 것은 템플릿 화면이 하고, 확정된 답만 모듈에 넘긴다. 모듈은 탭을 모른다.

## 3. 문제 만들기 — 문제은행 + 변형 규칙

- 새 문항은 **문제은행(고정 문항 · 진술 은행 `{statement, truth, why, tag}`) + 변형 규칙(`VariantRule`: 매개변수 격자 → 정답 · 오답 후보 · 함정 · 풀이)** 으로만 만든다. 단원별 `Random` 생성기는 새로 만들지 않는다.
- 옛 수학 생성기(새 코스 `math_training/elementary/data` 103파일, 구 연산학습소 `math_training/data` 63파일 등)는 **동결**: 지우지 않고 그대로 쓰되 늘리지 않는다(가드 테스트 목록).
- 수학 `ElemProblem` 에 `choiceFeedback`(보기 글 → 피드백) · `misconceptionTags`(보기 글 → 태그) 칸을 추가했다. 비워 두면 기존과 똑같이 동작한다.

## 4. 기준 정하기 (같은 내용 두 벌)

- 통합사회: 새 고등 사회 v2(tongsa)가 기준. 옛 `social_integrated*` 는 동결.
- 역학과 에너지: 새 `high_sci_v2/mech_units` 가 기준. 옛 `science/…/mech_energy` 는 동결.
- 메뉴에서 옛것을 내리는 일은 장휘님 확인 후에 한다.

## 5. 합치기 계획 (3벌 복제 템플릿)

1단계(완료): 고등 선택과학 v2 템플릿을 `node_v2/` 로 옮기고 옛 경로 7파일은 다시 내보내기 한 줄만 남김. 동작 변화 없음.

다음 단계:
1. **고등 사회 v2**(`social/high_v2/template`) → `node_v2` 에 흡수. 차이: 과목 테마 enum(`SciArea` ↔ `SubjArea`), `PassageSpec`(사회만), `QuizOpt`/`QuizB` · `MockGuide` · `GraphSpec.vMin` · 실험실 `LabSpec`(과학만), 게임 `GameSpec` + `games.dart`(사회만), 자료 탭 `tab`, 흐름 스코프(`SciFlowScope` ↔ `SocFlowScope`: onLabDone ↔ onGameDone · picked). → 테마를 `NodeTheme` 데이터로 바꾸고, 차이 나는 칸은 합집합(없으면 기본값)으로 넣고, 흐름 스코프를 하나로 합친 뒤 사회 단원 49개 렌더 테스트로 화면이 같은지 확인.
2. **중등 과학 v2**(`science/mid_sci_v2/template`) — 수학 Elem 화면 위에 얹은 다른 구조라 `node_v2` 와 바로 합치지 않고 `lib/templates/elem_style/`(가칭)로 옮겨 수학 템플릿과 한 계열로 묶음. 공통 칸(`GraphSpec`·`TableSpec`·`BarSpec`·`VariantRule`·`PracticeInstance`)은 그 다음에 한 벌로.
3. 각 템플릿의 답 처리를 `response/` 호출로 바꾸기(보기별 why → `ChoiceResponse`, O/X 드릴 → `OxResponse`).

### 마지막 정리 템플릿 (`concept_recap/`, 2026-12-10)

- 교과 공통 txt 문법(사회 로더가 먼저 사용, 과학 · 정보 txt 로더도 같은 파서를 부르면 됨). 자세한 작성 규칙: `docs/social_concepts/README_작성규칙.md` 「3-1. 마지막 정리」.
- `concept_recap.dart`(순수 Dart): `splitConceptRecap(원고)` → 본편 · 정리 구역 분리, `parseConceptRecap(줄들)` → `ConceptRecap` + 줄 번호 오류, `conceptRecapFromSource(원고)`.
- `concept_recap_view.dart`: `ConceptRecapView(title · recap · onFinish · finishLabel · onBack · imageBuilder)`. 보상 콜백이 없다(`ConceptRecap.countsTowardRewards == false`). 틀려도 재시도 없이 정답과 핵심을 보여 준다.
- 변환기는 이 구역을 검사만 하고 원고 끝에 그대로 둔다. 앱 파서(`ElemConceptMarkdown`)에는 본편만 넘기므로 Step · 물음 수에 들어가지 않는다.

### 문제 txt · 자료 블록 (`practice_txt/` · `source_blocks/`, 2026-12-11)

- 형식은 새로 만들지 않고 정보 `docs/informatics_pilot/공용_정보_문제은행_TXT_작성규격.txt` 의 블록 문법을 그대로 쓴다. 정보 원고도 이 파서로 읽힌다(테스트). 정보 화면 · 파서(`informatics_practice_txt.dart`)는 바꾸지 않았다.
- 더한 칸만 기억하면 된다. `@진술` 은 한 단원의 공유 OX 은행이다. `자료: -` 이면 개념 OX, 자료 ID 가 있으면 자료해석, `단계: 실전2` 면 새 자료 전용. X 진술은 `오류구절:`(진술 안에 한 번 나오는 구절) + `교정:` 필수.
- 실전1 은 `ㄱ: 진술ID` ~ `ㄷ:`(또는 `ㄹ:`)로 은행 진술을 불러 〈보기〉를 만든다. 보기 5줄은 「ㄱ, ㄷ」 같은 조합, 파서가 진술 O/X 로 맞는 조합이 하나인지와 정답 번호를 검사한다. 실전2 〈보기〉는 실전2 진술만, 실전2 자료는 앞 단계에서 재사용 금지.
- 벤 그림: `벤: 공자 | 묵자 | 한비자`, `영역: ㄱ | A`(A만) · `ㄴ | AB`(A와 B만) · `ㄹ | ABC`(셋 모두). 보기는 「ㄴ: 진술」 꼴로 영역 표지를 앞에 쓴다.
- `PracticeBank.draw(단계, 개수, round:)` 는 O · X 반씩, 회차마다 다른 묶음을 돌림판 방식으로 뽑는다(Random 금지 규칙 준수).
- `reviewPracticeBank` 경고: X 진술 극단어(항상 · 오직 · 모든 · 절대 · 반드시 · 전혀) · O/X 불균형 · 정답 위치 쏠림 · 정답만 가장 긴 보기 20% 초과.
- 화면: `PracticeSourceView` 는 자료 판(위)만 그린다. 〈보기〉 · ①~⑤ 와 짧은 화면 「자료 | 보기·문제」 탭은 기존 실전 페이지 규칙(`mid_sci_v2/template/exam_page.dart`)을 따른다. 앱 과목 연결은 아직 안 함.

### 수학 「유형별 풀이 학습」 · 수학 개념 원고 마지막 정리 (2026-12-11, 장휘님 승인 t3543u)

- **두 번 풀이(`ElemTwoPass`) 선택 구역 추가**: `entryPrompt`(진입 물음 「풀이를 같이 해 보고 갈까요, 바로 풀까요?」) · `alternatives`(「다른 풀이」 `ElemTwoPassAlt(name · how)` 여러 개) · `comparison`(「비교」) · `whyNot`(「안 되는 경우」: 익숙한 풀이가 안 통하거나 너무 길어지는 이유). 모두 선택 칸이라 기존 Dart 호출은 그대로 동작한다. 화면(`elem_two_pass_view.dart`)은 2회차(같이 풀기)를 마친 뒤 다른 풀이 → 비교 → 안 되는 경우 → 넘기기 순서로 호롱 말풍선을 띄운다.
- **txt 로더**: `features/math_training/elementary/domain/elem_two_pass_txt.dart` 의 `parseElemTwoPassTxt(원문)` → `ElemTwoPassTxt`(유형 목록 · 줄 번호 오류). 원고는 `docs/elementary_concepts/<단원>.guide.txt`.
  - 문법: `@unit` · `진입:`(파일 공통) / `## 유형 <ID> <이름>` · `@tree` · `무엇을 묻나:` · `중요한 값:` · `첫 걸음:` · `예제:` + `예제정리:`(채점 문항과 다른 수) · `걸음 N:` 아래 `설명:`(선택) `보기: A | B | C` `정답:` `맞으면:` `틀리면:` `칠판:` · `다른 풀이: 이름 | 방법` · `비교:` · `안 되는 경우:` · `넘기기:`.
  - `dart run tool/sync_elem_concepts.dart` 가 `*.guide.txt` 를 같은 로더로 검사한 뒤 `data/elem_two_pass_guides.g.dart`(`elemTwoPassGuideSources`)를 만든다. 단원 파일은 `parseElemTwoPassTxt(elemTwoPassGuideSources['<단원>']!)` 로 읽어 `ElemProblem.twoPass` 에 붙인다(예: `data/high1_polynomial.dart`).
- **수학 개념 원고의 마지막 정리**: `docs/elementary_concepts/*.md` 의 트리마다 끝에 `## 마지막 정리`(이 문서 「마지막 정리 템플릿」과 같은 문법, `정리그림:` 필수)를 둘 수 있다. `ElemConceptMarkdown` 이 그 구역을 본편 Step 에서 떼어 `ElemConceptLesson.recapLines` 로 넘기고, `ElemConceptBook.recapFor(트리 ID)` 가 `ConceptRecap` 을 준다. `ElemConceptScreen` 은 본편이 끝나면 「마지막 정리」 버튼으로 `ConceptRecapView` 를 연다(정리가 없는 트리는 예전과 같다). 변환기도 정리 구역을 검사한다.
- 첫 적용: 공통수학1 「다항식의 연산」(`h1-polynomial`, 고1 과정 맨 앞) 1~3차시 + 유형 7개(ADD-1·2, MUL-1·2, DIV-1·2·3), 정리그림 `assets/math/h1_polynomial/H1-POLY-0N_F99.webp`. 테스트: `test/high1_polynomial_v5_test.dart`, `test/elem_two_pass_txt_test.dart`.

## 6. 참고 문서

- 코드 지도 초안: `docs/templates/CODE_MAP.md`
- 미사용 51파일 archive 이동 후보(목록만, 이동 · 삭제 안 함): `docs/templates/ARCHIVE_CANDIDATES.md`

## 7. 대본 작성 절차와 역할 (2026-12-06 장휘님과 확정)

**역할**: 문제·유형 선별은 장휘님, 유형 분석·질문 흐름·해설·변형 설계와 입력은 모과장. 목적은 모과장이 불필요한 일(단원별 dart 작성, 반복 검사)을 하지 않아 사용량을 아끼는 것.

**페이지마다 반복**
1. 템플릿 고르기 — 그림·그래프가 있는가/없는가로 먼저 나눈다. 호롱이 대사가 많아지면 메신저처럼 위로 올라가는 대화형 템플릿(후보, 아직 없음)을 쓴다.
2. 내용 입력 — 고른 템플릿의 칸에 맞춰 대본을 쓴다.
3. 맞는 템플릿이 없으면 — 0번 규칙대로 새 형태를 장휘님과 논의·승인 후 공용으로 추가한다.

**대본 양식 + 변환기 (구축 예정)**
- 모과장은 dart 파일이 아니라 짧은 표시 양식의 대본 파일 하나만 쓴다(예: `호롱:` `질문:` `①…` `→정답대사` `그림: M-0725`).
- PC 변환 스크립트가 읽어서 자동 검사(빈 칸, 없는 그림 번호, 정답 범위, 끊긴 분기) 후 앱 데이터로 바꾸고, 공용 템플릿이 그린다.
- 같은 유형 설명·조건 해석 카드(예: 「양쪽 부호가 같으면 중근」)는 한 번만 저장하고 번호로 재사용한다.
- 변형 문제는 숫자 틀만 적고 코드가 생성·정답 재계산·깔끔한 수 필터링을 한다.
- 초반 검사 결과는 검수기록.xlsx에 쌓고, 10회 연속 0건인 검사는 내린다.

**어려운 수학 문제 3단계**
1. 시범 — 호롱이가 조건 해석 질문을 스스로 묻고 답한다(학생은 중간 O/X로 따라옴).
2. 대화 — 비슷한 문제에서 호롱이가 같은 질문을 던지고 학생이 선택지로 답한다. 오답 선택지마다 되짚는 대사.
3. 변형 — 변형 문제를 혼자 푼다. 막히면 2단계 질문 하나를 힌트로.
목적은 풀이 암기가 아니라 조건 해석 능력. 첫 시범 문제: 0725(사차함수, 0이 f'의 중근), 0726.

**수학 대본 그래프 줄과 실험소 (2026-12-06, `math_script/`)**
- 대본은 `assets/math_script/<이름>.txt` 하나다(UTF-8, `#` 줄은 주석). 앱이 직접 읽어 그리므로 변환 단계가 없다. 그림 파일 대신 **식을 코드가 그린다**(외부 AI · eval 없음, 다항식 · 분수 · 거듭제곱 · f'(도함수)까지).
- 머리 줄: `제목:` `문제:`(여러 줄 가능) `ㄱ. …`(보기) `최종정답: ③` `해설:` `카드: 번호 | 문장`(한 번 정의 → `카드사용: 번호`).
- 쪽과 대사: `쪽: 제목`(새 쪽) · `호롱: …` · `질문: …`. 보기는 `①…` 바로 아래 `→ 그 보기를 골랐을 때 호롱이 대사`, 보기 뒤 `정답: ②`. 글 속 수식은 `x^2` `x^{-1}`(위첨자) `a_1`(아래첨자) `{1/3}`(분수)로 쓰면 실제 조판으로 나온다(`A^c` 같은 글자 표기는 쓰지 않는다).
- **왼쪽 칠판은 대사 바로 아래 줄들**이 그 대사가 나올 때의 상태다(안 쓰면 직전 상태 그대로). 정답 아래 줄은 맞힌 뒤의 칠판이다.
  - `왼쪽: 새로 | 설명글` (칠판을 지우고 설명글 표시, `유지 | 설명글`은 그대로 두고 설명만 바꿈)
  - `그래프: y = x^4 - 4/3x^3 | 파랑 | 굵게 | 라벨` (`f(x) = …`는 f로 저장돼 `음영: f'<0`에서 부를 수 있음, `f'(x) = …`는 도함수 그래프를 그리는 것, 옵션: 색 이름 빨강 파랑 초록 주황 보라 회색 검정 · `점선` · `굵게`)
  - `구간: -1~2` · `세로: -1~3` (보이는 x · y 범위, 한 번 쓰면 이어짐)
  - `점: (1, -1/3) | 최솟값` · `강조: x=0 | 주황` · `점선: x=1 | α` · `음영: 0~2 | 빨강 | 라벨` 또는 `음영: f'<0 | 빨강`(조건을 만족하는 구간) · `그림: M-0725`(그림 번호 자리표시)
- 검사기가 줄 번호와 함께 알려 주는 것: 식 읽기 실패 · 모르는 함수/글자 · **구간 밖 점·선** · 알 수 없는 줄 · 보기 번호 순서/범위 · 정답 줄 없음 · 정의 안 된 카드 · 곡선 위가 아닌 점(경고) · 구간 줄 없음(경고).
- **실험소**: 3층 교무실 왼쪽 아래 버튼 「실험소」(개발자 계정 `AdminConfig.isAdminEmail` 에게만 보임, 「받은 쪽지함」과 같은 조건). 대본 목록 → 대본을 고르면 템플릿으로 재생(다음 · 이전 · 자동 재생 · 처음부터), 오른쪽 위 「오류 N · 경고 N」으로 줄 번호가 붙은 오류 목록을 본다. 대본을 고쳤으면 앱을 다시 빌드하거나(에셋) 목록의 새로고침으로 다시 읽는다.
- 새 단원을 쓸 때: 먼저 이 형식으로 대본만 쓴다. 그래프로 표현이 안 되는 칠판 요소(작은 그림 여러 개 나란히, 표 등)가 필요하면 0번 규칙대로 장휘님과 먼저 논의한다.

### 수학 대본 → 고등 수학학습소 개념 틀 연결 (2026-12-06)

실험소는 대본을 예전 임시 재생기가 아니라 **학습소 개념 틀(`ElemStepConceptView`)** 로 연다. 틀(왼쪽 칠판 · 오른쪽 호롱 대화 · 보기 · 정답 반응 · 아래 단계 칩)은 학습소 것을 그대로 쓰고, `math_script_adapter.dart` 가 대본을 `ElemLessonPlan` 으로 바꾼 뒤 왼쪽 칠판만 `LeftGraphPanel` 로 채우는 페이지 형식 `mathScript` 를 `ElemPageRegistry.registerExtra` 로 더한다.

- 쪽 → Step, 대사 → 장면(beat). 호롱 · 카드 → 호롱 말풍선, 보기 없는 질문 → 학생 말풍선, 보기 있는 질문 → `ElemStepPrompt`(정답 · 보기별 반응).
- 정답 뒤 칠판(`afterLeft`)은 `ElemPageContext.resolved`(선택 칸, 기본 false)로 바꾼다. 다른 템플릿은 읽지 않는다.
- 다른 입력(JSON 등)은 `MathScript` 모델만 채워 `adaptMathScript()` 에 넘기면 된다.
- 예전 재생기(`math_script_player.dart`)는 예비로 남아 있고 `MathScriptLabScreen(legacyPlayer: true)` 로만 쓴다.
- 테스트: `test/templates/math_script_adapter_test.dart`
