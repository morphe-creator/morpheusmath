# 영어 문제 생성 개선·지문분석 미동작 점검 기록 (2026-11-10)

시간대: Asia/Seoul

## A. 문제 생성 개선

### 원문 보관·백업
- 요청문 원문: `docs\codex\english_question_gen_prompt_rules_v1_20261110.md` (파일·줄 위치와 함께 보관)
- 수정 파일마다 같은 위치 `.bak_20261110u` 백업을 만들었다.

### 재시도 축소
- 제목은 적합 3개·부적절 4개, 내용은 일치·불일치 각 4개가 모이면 추가 호출을 멈춘다. (`AiGapFillUtils.canAssembleTitle` / `canAssembleContent`)
- 문법은 풀 4개 이상으로 문항 1개를 조립할 수 있으면, 어휘 변형은 문항 1개를 조립할 수 있으면 멈춘다.
- 목표 수량(제목 5+15, 내용 각 10 등)에 아직 못 미쳐도, 5지선다만 만들 수 있으면 더 부르지 않는다. 최대 시도 5회 한도는 그대로 두었다.

### 제목 추가 생성 버그
- 요청문은 `additional` 키를 요구하는데, 파서는 `good`/`bad`만 읽고 있었다.
- `_parseTitleBulk`가 `additional`을 읽고, `_augmentTitleSources`는 이 키를 먼저 쓰도록 고쳤다.

### 요청문 규칙
- `analysis_difficulty.dart`: 고등 공통 가이드의 `깊이 있는 설명`을 `지문에 나온 내용만 정확하게 설명`으로 바꿨다. 문제유형 해설의 `논리·함의까지`는 `지문 근거만`으로 바꿨다. 지문분석용 `overallSummary`(이미 `지문 범위 안의 주제와 흐름만`)는 그대로 두었다.
- `problemTypeQualityRules()`를 추가하고 `problemTypeDifficultyBlock`에 넣었다. 정답은 하나, 근거는 지문 안에만, 교과서 용어만, 지문 밖 단정 금지.
- 문법: 철자 오류 금지, 원문과 단어 1~3개만 다르게, 교과서 용어로 해설.
- 어휘 변형: 반의어는 분명한 것만. 강제하지 않음. 유의어는 문맥에 맞으면 최대 4개. 대상 단어는 문장 안의 내용어만.

### 코드 후처리 (추가 AI 호출 없음)
- 문법: 원문과 너무 다른 변형(또는 동일한 문장)은 버린다. 임의의 긴 단어를 밑줄 치던 폴백은 쓰지 않는다.
- 어휘 변형: 기능어 표제어·문장에 없는 대상 단어는 버린다. 반의어가 있는 문장이 하나 이상 있어야 출제한다.
- 작문 카드: `target`이 `source_sentence` 안에 있고, 그 문장이 지문과 맞을 때만 남긴다.
- AI 어휘 추출: 지문에 없는 단어는 버린다.
- 더미 제목 폴백 문항은 더 이상 넣지 않는다.
- 정답 위치는 `McQuestionUtils.planAnswerSlots`로 맞춘다 (슬롯별 개수 차이 1 이하, 3연속 금지, 2연속은 최대 2곳, 반복 주기 금지). 제목·내용·순서 배열에 적용. 문법·어휘 변형은 보기 번호가 밑줄 위치와 연결되어 있어, 창을 고를 때 원하는 칸을 우선한다.

### 테스트
- `flutter test test/mc_question_utils_test.dart test/english_question_gen_prompt_test.dart test/vocab_transform_quiz_utils_test.dart test/passage_analysis_sanitize_test.dart test/english_ai_json_utils_test.dart`
- 결과: 38개 전부 통과. 실패·수정 없음.
- `flutter analyze`(고친 Dart 파일) → 오류 0. `_fallbackTitleQuestions` 미사용 경고는 해당 메서드를 제거해 없앴다. 나머지 안내는 기존 화면 코드의 스타일 지적이다.

## B. 지문분석이 안 되는 문제

### 오늘 수정과의 관계
- 낮에 바꾼 요청문·후처리(`passage_analysis_prompt_rules.dart`, `passage_analysis_sanitize.dart`, 분석 화면, `analysis_difficulty.dart`)를 `.bak_20261110r` / `.bak_20261110s`와 비교했다.
- 후처리가 어휘·문법을 모두 지워도, 검증은 `(어휘 또는 문법) 그리고 직독직해`이다. 직독직해가 남고 둘 중 하나만 있어도 통과한다. 후처리만으로 항상 실패한다고 보기는 어렵다. 프롬프트 문자열 보간 오류는 없었다.
- 가장 유력한 원인은 **문장 분석 maxTokens가 800으로 그대로였던 것**이다. 오늘 규칙이 늘고 유의어가 최대 4개가 되면서 JSON이 잘리면 파싱이 실패하고, 백그라운드 파이프라인은 문장마다 최대 5번·10초 간격으로 재시도한 뒤 `분석 실패` 창을 띄운다. 그동안은 분석이 안 되는 것처럼 보일 수 있다.

### 조치
- `CloudAiClient.passageAnalysisMaxTokens = 2048`을 추가했다.
- 문장 분석·정리요약 모두 이 한도를 쓰고, JSON 모드(`preferJsonObject: true`)를 켜 두었다. 서버는 JSON 모드를 못 받으면 일반 모드로 한 번 더 시도한다.

### 다른 원인 (오늘 수정과 무관할 수 있음)
- 별이 부족하거나, 생성 확인·분석 모드 창에서 취소하면 호출이 시작되지 않는다. (`WalletStarGate.trySpend`, `StarEconomy.passageFullAnalysis`)
- Firebase 로그인이 없으면 서버 GPT/Grok를 쓰지 못한다.
- 이미 분석 DB가 있는 지문을 `useCachedOnly`로만 열면 새로 분석하지 않는다. 생산 화면에서 새로 돌릴 때는 `supplementInBackground: true`라서 이 경로는 아니다.
- 앱을 다시 실행(핫 리스타트만이 아니라 전체 재실행)하지 않으면 오늘 낮 수정이 반영되지 않을 수 있다.

### 사용자가 기기에서 확인할 위치
- 화면: 진행 배너(`문장 n · 어휘·문법·직독직해`, `정리요약`), 실패 시 `분석 실패` 대화상자, 완료 시 `AI 지문 분석이 완료되었습니다.`
- 개발자(관리자 계정) 로그: `[AI 개발자 진단]` (`ServerAiProxy`). 일반 사용자에게는 안 보인다.
- 별을 쓴 뒤에도 바로 실패하면 로그인·네트워크·서버 오류일 가능성이 크다.

## 상태
- 커밋하지 않음. 빌드·배포하지 않음. 파일 삭제 없음.
- 지문분석이 다시 돌아가는지 확인하려면, 앱을 새로 실행한 뒤 같은 지문으로 분석을 한 번 더 돌려 보면 된다.

## 되돌리기 (2026-11-10 저녁, t1528u, Asia/Seoul)

오늘 바꾼 영어 파일의 현재본을 .bak_20261110w로 보존한 뒤, 가장 이른 백업(r → 없으면 s → 없으면 u)으로 복원했다. Cloud Functions·우편 파일은 건드리지 않았다.

복원: analysis_difficulty·english_passage_analysis_screen ← r, 그 외 기존 파일(cloud_ai_client, ai_gap_fill_utils, production_screen, McQuestionUtils, grammar/vocab/reorder/writing quiz utils, 일부 docs) ← u 또는 s.

오늘 새로 만든 소스·테스트·검토 문서는 삭제하지 않고 `바탕 화면\모페스쿨\보관\docs_창고_20261110\english_ai_rework\`로 옮겼다 (passage_analysis_prompt_rules.dart, passage_analysis_sanitize.dart, 관련 테스트, 제목 슬롯 규칙 테스트, 요청문/검토 md). 이동기록.txt를 그 폴더에 남겼다. 복원본(비백업 dart)은 이 파일들을 import하지 않는다.

flutter analyze(복원 dart 10개): 오류·경고 0, 기존 info 57. flutter test english_ai_json_utils / english_docx_export / vocab_transform_quiz_utils: 14개 전부 통과.

원인 단서(미확정): 분석 시작 경로(버튼·initState·배너)는 오늘 이전 백업과 같았고, 로그의 dispose(ref)와 제작화면 Scrollbar+이중 ListView는 기존 오류였다. 진행 배너가 안 뜬 것은 이미 분석된 지문이라 파이프라인이 공백 없이 조용히 끝났거나, 화면이 먼저 닫힌 정황이며, maxTokens/JSON 모드는 호출 이후라 시작 실패의 직접 원인으로 보기 어렵다.

커밋·빌드·배포·삭제는 하지 않았다.