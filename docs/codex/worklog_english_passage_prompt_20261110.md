# 영어 지문분석 요청문 보강 작업 기록 (2026-11-10)

시간대: Asia/Seoul

## 1단계 원문 보관과 백업
- 같은 위치 백업(`.bak_20261110r`):
  - `lib\features\english\presentation\english_passage_analysis_screen.dart.bak_20261110r`
  - `lib\features\english\domain\analysis_difficulty.dart.bak_20261110r`
- 요청문 원문 보관본: `docs\codex\english_passage_prompt_rules_v1_20261110.md`
  - 문장 분석 884–926줄, 어휘 재분석 2080–2107줄, 요약 626–658줄, `analysis_difficulty.dart` 난이도 블록 전문을 파일·줄 위치와 함께 저장했다.
  - 이번에 적용하지 않은 항목(지문 전문 대신 앞뒤 한 문장, temperature, preferJsonObject)은 보관본 §6 ‘추후 선택지’에만 적었다.

## 2단계 요청문 보강 (호출 횟수는 그대로)
- 새 파일: `lib\features\english\domain\passage_analysis_prompt_rules.dart`
  - 추가 규칙은 영어 문구로 두었다(모델이 제약을 따르기 쉽게).
- 문장 분석·어휘 재분석·정리요약 프롬프트에 규칙을 연결했다.
  - 어휘는 그 문장에 나온 단어·구만. 지문 전문은 대명사·문맥 참고용.
  - 반의어는 분명한 것만, 없으면 빈 배열. 예시의 ugly 짝은 빈 배열로 바꿨다.
  - 문법은 그 문장 구조만. 동격/강조 구문 오용 금지, 보어와 부사구 구분, 교과서 용어, 조사, 시험 포인트 필수 설명.
  - 요약은 지문 내용만. 지문 밖 장면·평가·함의 금지.
- `analysis_difficulty.dart` 고등 설명: `논지·함의까지` → `지문 범위 안의 주제와 흐름만`. 문제유형 해설의 `논리·함의까지`는 건드리지 않았다.

## 3단계 코드 후처리 (추가 AI 호출 없음)
- 새 파일: `lib\features\english\domain\passage_analysis_sanitize.dart`
- `_parseSentenceAnalysis`와 `_parsePassageSummary`에서 파싱 직후 적용한다. 어휘 재분석도 같은 파서를 쓰므로 함께 적용된다.
- 그 문장에 없는 vocab word 삭제(대소문자·간단한 변화형, `be made of`↔`is made of` 허용).
- however, and, when, but, so 등 기능어의 반의어는 빈 배열로 만든다.
- quantifier, partitive, modality, 양상 표현이 들어간 문법 항목은 뺀다.
- 걸러서 목록이 줄거나 비어도 이 이유만으로 재시도하지 않는다. `_isValidSentenceAnalysis` / `_isValidPassageSummary` 기준은 그대로이다.

## 4단계 테스트와 analyze
- 새 테스트: `test\passage_analysis_sanitize_test.dart`
- `flutter test test/passage_analysis_sanitize_test.dart` → 15개 전부 통과. 실패·수정 없음.
- `flutter test test/english_ai_json_utils_test.dart test/english_docx_export_test.dart` → 10개 전부 통과. 수정 없음.
- `flutter analyze`(고친 파일 5개만) → 오류 0, 경고 0. 안내(info) 1개: `english_passage_analysis_screen.dart` 235줄 `curly_braces_in_flow_control_structures`. import 2줄이 추가되어 줄 번호만 내려갔고, 이번 요청문 수정으로 만든 문제가 아니다. 고치지 않았다.

## 5단계 실제 AI 호출 확인
- 환경 변수 키(이름만 확인, 값은 보지 않음): XAI_API_KEY, OPENAI_API_KEY, GEMINI_API_KEY 등 없음.
- 기존 테스트용 하니스·스크립트 없음.
- 앱의 Grok·GPT 경로는 Firebase 로그인 뒤 서버 프록시(`generateCloudText` → `ServerAiProxy` → `aiComplete`)이다. 배포·빌드 없이, 비밀값을 읽거나 새 키를 만들지 않고 이 경로를 호출할 안전한 방법이 없었다.
- 따라서 실제 모델 호출은 하지 않았다. 자작 지문과 앱에서 직접 확인하는 방법은 `docs\codex\english_passage_test_20261110.md`에 적었다.

## 상태
- 커밋하지 않음. 빌드·배포하지 않음. 파일 삭제 없음.
- 다음에 할 일: 사용자가 앱에서 자작 지문으로 지문분석을 한 번 돌려 결과를 확인하면, 그 출력을 같은 기록 문서에 이어서 판정하면 된다.
