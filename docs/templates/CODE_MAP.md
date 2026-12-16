# 코드 지도 초안 (T-224)

> 2026-12-05 점검표(AUDIT) 기준 초안. 과목 계열마다 어떤 화면 틀을 쓰고 문제를 어떻게 만드는지 한눈에 보는 표입니다. 숫자는 대략값입니다.

## 1. 과목 계열

| 과목 | 범위 | 계열 | 상태 | 단원 | 화면 | 문제 만드는 법 | Random 생성 파일 |
|---|---|---|---|---|---|---|---|
| 수학 | 초1~고3 | 수학 · 새 코스(초~고, ElemCourse) | 새(메뉴: 초등 학습소·중고등 수학학습소) | 126단원(84트리) | 공용(T03 page_templates + T04 Elem 화면) 100% | Random 생성: 단원 파일마다 Random r로 숫자 바꾸기 + elem_gen_kit/upper_kit/학년별 *_kit 공용 도구. 단원 수만큼 구현이 따로 있음 | 105 |
| 수학 | 초~고(레벨42 + 생성기 다수) | 수학 · 구 연산학습소(레벨ID) | 옛이지만 메뉴 연결(구 연산학습소)+숙제·대결·진도가 레벨ID에 의존 | 레벨ID 42 + 파생 | 자체: QuizScreen 14,084줄(T10) | Random 생성: *_problem_generator 51개 + bank 14개, 레벨/단원별 따로. elem_legacy_links.dart로 새 트리와 별칭 연결 | 63 |
| 수학 | 고등 함수 24~29단원 | 수학 · advanced/function(고등 함수 심화) | 옛(구 연산학습소 generator가 호출) | 11파일 | QuizScreen | Random 생성(unit_xx_x.dart 10개) | 10 |
| 과학 | 초3~6 | 과학 · 초등 | 새(메뉴: 초등 과학학습소) | 약 36단원 + 미니게임 학년별 | 자체 ElemSci 화면(study_template은 2파일만) | 손으로 쓴 고정 문항(ElemScience *_units_a/b) + 학년별 미니게임 보드 | 0 |
| 과학 | 중1~3 18단원 | 과학 · 중등 옛 학습소(middle) | 옛이지만 연결(중등 과학 v2 홈의 「이전 학습소」 버튼) | 18단원 | study_template(껍데기만) + 자체 화면 12파일 | 손으로 쓴 고정 문항(mid_science_g*_units 3파일 약 2,000줄) | 0 |
| 과학 | 중1~3 23단원 | 과학 · 중등 v2 | 새(메뉴: 중등 과학학습소) | 23단원 | 모듈 템플릿 T05 100% + study_template/causal/math page_templates 일부 겹쳐 씀 | 원고(md)→*_sources.g.dart→ MathNode + VariantRule(매개변수 격자 변형, Random 아님). 예외: g3u17_l1_drill nextInt 21 | 1 |
| 과학 | 고1 통합과학 약 11단원 | 과학 · 고등 통합과학 | 새(메뉴: 고등 통합과학) | 약 11단원 | study_template + 자체 화면 12파일(중등 옛과 복제쌍) | 손으로 쓴 고정 문항 | 0 |
| 과학 | 고 선택 30단원(물Ⅰ·화Ⅰ·생Ⅰ·지Ⅰ+역학과에너지) | 과학 · 고등 선택과학 v2 | 새(메뉴: 고등 선택과학) | 30단원 | 모듈 템플릿 T06 100% | VariantRule 변형 + 손으로 쓴 QuizOpt(보기별 why) | 0 |
| 과학 | 중·고 주제형 + 실험 14종 | 과학 · 옛 주제형 과학학습소/실험소(presentation·domain·data) | 옛이지만 메뉴 연결(과학학습소·과학실험소). 한국사·국어문법·교과시험·대결도 이 위젯/모델을 import | 주제 다수(science/data 67파일) | 자체 위젯 T09(보기별 오답 이유 튜터 있음) | 손으로 쓴 고정 문항 + science_param_item/science_ox(진술 은행 조합·섞기) | 3 |
| 사회 | 초3~6 24단원 | 사회 · 초등 | 새(메뉴: 초등 사회학습소) | 24단원 | study_template 13파일 + 자체 화면 | 손으로 쓴 고정 문항 + 단원 전용 상호작용(interactions 4종) | 0 |
| 사회 | 중1~2 20단원 | 사회 · 중등 | 새(메뉴: 중등 사회학습소) | 20단원 | 모듈 템플릿 T08 + study_template + causal + math page_templates (4겹) | 원고→ *_sources.g.dart + 고정 문항, 퀴즈풀은 shuffle | 0 |
| 사회 | 고 사회탐구 5과목 37단원+역사선택 12단원 | 사회 · 고등 v2(+역사선택) | 새(메뉴: 고등 사회학습소) | 49단원 | 모듈 템플릿 T07 100% | VariantRule + 손으로 쓴 QuizOpt | 0 |
| 사회 | 고1 통합사회 29단원(social_integrated*) + 친구·숙제·진도 화면 | 사회 · 옛 통합사회+진도·숙제 공용 | 옛이지만 메뉴 연결(고등 통합사회) | 29단원 | 자체: social_integrated_training_screen 1,670줄 + quiz | 손으로 쓴 고정 문항(social_integrated*_unit*.dart) | 0 |
| 사회 | 시뮬 28파일(sail) | 사회 · 시뮬레이션룸 | 새(로비 버튼) | — | 전용(시뮬 예외) | — | 0 |
| 한국사 | 중·고 한국사 + 세계사 | 한국사/역사 | 새(메뉴: 역사학습소·연표) | data 330파일 | 과학 옛 위젯(T09) + 자체 history 화면 12 | 손으로 쓴 고정 데이터(history_memory_*, shuffle만) | 0 |
| 국어 | 초1~6 | 국어 · 초등 v2 | 새(메뉴: 초등 국어학습소) | — | 자체 widgets(T12) | 손으로 쓴 고정 문항 | 0 |
| 국어 | 어휘·한글·비문학 분석 | 국어 · 옛(어휘·한글·비문학) | 옛+새 혼재(어휘훈련소·비문학 분석실 연결, hub/band/hangul practice 화면은 미사용) | — | 자체 화면 | 손으로 쓴 고정 + shuffle | 0 |
| 국어 | 문법 | 국어 · 문법 | 새(문법학습소) | — | 자체 + 과학 위젯 일부 | 고정 문항 + shuffle | 0 |
| 영어 | 문법 126데이터 | 영어 · 문법 | 새(문법학습소) | — | 자체 화면 6 + 수학 quiz 위젯 import | 손으로 쓴 고정 문제은행 | 0 |
| 영어 | 지문 분석·AI 문제 | 영어 · 지문/AI | 새 | — | 자체 | 지문에서 섞기·조합(shuffle 38, Random 소량) | 4 |
| 영어 | 단어훈련 | 영어 · 단어 | 새 | — | 자체 + math quiz 위젯 | 단어 은행 + distractor 생성기(21) | 1 |

## 2. 기존 템플릿 · 공용 화면 (아직 lib/templates/ 밖)

| id | 경로 | 화면 유형 | 범위 | 쓰는 단원 | 답 대응 |
|---|---|---|---|---|---|
| T01 | core/widgets/study_template/ (StudyShell·StudyTopBar·설정시트·글씨크기·StudyDensity) | 공용 껍데기(위 막대·⚙️·글씨 배율·저/고학년 배치) | 과목 공용 | 단원 약 150개(과학 mid v2 23·옛중등 18·통합과학 11·사회 중등 20·사회 초등 24 등) | 없음(껍데기만) |
| T02 | core/widgets/study_template/causal/ (인과 사슬·대조·예측·만약에 카드+LessonPlayer) | 개념정리(인과 질문 트리) | 과목 공용 | mid_sci_v2·중등 사회 단원 | 예측카드에 선택 반응만, 보기별 오개념·재시도·약점 기록 없음 |
| T03 | math elementary/presentation/page_templates/ (intro·dialogue·infographic·compare·supplement·problem·ai_lab) | 개념정리·설명 페이지(원고 형식 이름) | 수학 새 코스 + 중등 과학·사회가 빌려 씀 | 수학 126단원 전부 + mid_sci_v2/mid_soc 43단원 | problem 형식에 힌트/해설. 보기별 피드백·오개념 태그 없음 |
| T04 | math elementary/presentation/ 화면군 (ElemCourseScreen·ElemPracticeScreen·ElemDrillScreen·TwoPassView·Branch·Hollong·ScratchPad…) | 문제(연습·드릴)·개념 트리(알아요/모르겠어요 갈림)·해설 | 수학 새 코스(+중등 과학·사회가 import) | 수학 126단원 + 43단원 간접 | 힌트5·오답노트기록(MidMissionRecorder)·재시도·두번 탭 확인 있음. 보기별 오개념 없음, ElemProblem 필드는 prompt/answer/explanation/choices뿐 |
| T05 | science/mid_sci_v2/template/ (UnitFlow·ConceptStudy·StepNode·Interaction·MathNodes·Drill·Prereq·ExamPage·spec) | 개념정리·문제(변형 규칙)·O/X 드릴·시험 | 중등 과학 v2 전용 | 23단원 100% | VariantRule/PracticeInstance(distractors·trap·solution)+QuizOpt(보기별 why). 재시도·약점 기록은 약함 |
| T06 | science/high_sci_v2/template/ (NodeShell·ConceptNode·StepPractice·DeepBridge·MockExam·UnitTreeMap·spec) | 개념정리·문제·모의고사 | 고등 선택과학 전용(T05와 같은 설계의 복제) | 30단원 100% | QuizOpt(보기별 why)+PracticeInstance(trap). 약점 기록 없음 |
| T07 | social/high_v2/template/ (T06을 이름만 바꾼 복제 + games) | 개념정리·문제·모의고사·게임 | 고등 사회 v2 전용 | 49단원 100% | T06과 같음 |
| T08 | social/middle/math_style/ (mid_soc_quiz·branch·geo·math_screens) | 수학형 개념/문제 화면(수학 템플릿을 사회용으로 다시 감쌈) | 중등 사회 전용 | 20단원 100% | 퀴즈 힌트/해설, 재시도 일부 |
| T09 | science/presentation/widgets/ (ConceptBook·PracticeBook·AnswerTutor·StageResult·DualPane·FigureView) | 개념정리·문제·해설(오답 이유 튜터) | 옛 과학학습소 + 한국사·국어문법·교과시험이 빌려 씀 | 옛 과학 주제 전부+한국사 화면 대부분 | ScienceWrongReason(틀린 보기별 이유) 있음 → 가장 완성된 "보기별 오답 이유". 재시도/약점기록은 science_stage_result 쪽 |
| T10 | math_training/presentation/quiz/ (QuizScreen 14,084줄 + widgets 69개) | 문제(실전·레벨)·해설 | 구 수학 + 영어·국어·한국사·단어·대결·입학시험이 빌려 씀 | 구 연산학습소 레벨 전부 + 타 과목 문제 화면 | 힌트26·재시도19·오답노트2. 한 파일에 몰려 있음(분리 필요) |
| T11 | social/presentation/social_study_chrome.dart (70줄) | 공용 화면 틀(상단바) | 과목 공용(사실상) | — | 없음 |
| T12 | korean/elementary_v2/src/widgets/ (common·…) | 국어 초등 v2 화면 부품 | 국어 초등 v2 전용 | 국어 초등 v2 전체 | HorongAvatar 등 자체 복제 |
| T13 | science/middle/presentation/ ↔ science/high_integrated/presentation/ (거의 같은 12파일 두 벌) | 단원지도·대화·자료카드·연습·미니게임 | 옛 중등 과학 / 통합과학 전용(복제쌍) | 중등 옛 18 + 통합과학 11단원 | 연습화면 재시도 4 |

## 3. 옮김 현황 (2026-12-05)

- T06 고등 선택과학 v2 템플릿 → `lib/templates/node_v2/` (옛 경로는 다시 내보내기만 남김).
- T07 고등 사회 v2 · T05 중등 과학 v2 → 다음 단계(README 「합치기 계획」).
- 새로 만든 공용: `lib/templates/response/`(답변 대응), `summary/`(요약), `prereq/`(선수 개념 묻기).

## 4. 같은 내용 두 벌 — 기준 정하기

- 통합사회: 새 `social/high_v2`(tongsa)를 기준으로. 옛 `social_integrated*`(29단원)는 동결(새 기능은 새 쪽에만). 메뉴 정리는 사용자 확인 후.
- 역학과 에너지: 새 `science/high_sci_v2/mech_units`를 기준으로. 옛 `science/…/mech_energy`(16단원+모의3)는 동결. 메뉴 정리는 사용자 확인 후.
