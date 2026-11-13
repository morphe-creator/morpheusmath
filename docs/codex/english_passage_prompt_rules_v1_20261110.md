# 영어 지문분석 요청문 규칙 보관본 v1 (2026-11-10)

이 문서는 규칙 보강 직전, 앱이 Grok·GPT에 보내던 요청문 원문이다.
수정 후와 비교할 때 이 파일을 기준으로 한다. 코드를 실행하거나 바꾸지 않는 보관본이다.

- 저장 시각: 2026-11-10 (Asia/Seoul)
- 프로젝트: `C:\Users\janghwi\StudioProjects\morpheusmath`
- 백업: 같은 위치의 `.bak_20261110r`

## 1. 정리요약 요청문

파일: `lib/features/english/presentation/english_passage_analysis_screen.dart` 626–658줄  
함수: `_ensurePassageSummary`  
`maxTokens`: 1500

```dart
626|      final prompt =
627|          '''
628|${passageAnalysisDifficultyBlock(widget.analysisDifficulty)}
629|
630|다음 영어 지문 전체를 한국어로 정리·요약해 주세요.
631|
632|지문 제목: ${widget.passage.title}
633|
634|영어 지문:
635|${widget.passage.displayText}
636|
637|문장 목록:
638|$numberedSentences
639|
640|${koreanLines.isNotEmpty ? '한국어 해석 참고:\n$koreanLines' : ''}
641|
642|반드시 JSON만 출력하세요 (다른 텍스트 금지):
643|{
644|  "keyGrammar": [
645|    {"pattern": "핵심 문법 패턴명", "description": "이 지문에서의 쓰임과 의미 (한국어)"}
646|  ],
647|  "sentenceSummaries": [
648|    {"index": 1, "summary": "도파민에 대해"},
649|    {"index": 2, "summary": "소셜미디어와 도파민의 관계"},
650|    {"index": 3, "summary": "..."}
651|  ],
652|  "overallSummary": "지문 전체의 주제, 흐름, 핵심 메시지를 한국어로 3~5문장 요약"
653|}
654|
655|- keyGrammar: 지문 전체에서 가장 중요한 문법 포인트 3~6개
656|- sentenceSummaries: **문장별 내용요약** — 전체 해석·직역·장문 설명 금지. 각 문장이 무엇을 다루는지만 한국어로 **아주 짧게** (보통 5~25자, 한 구절). 형식 예: "도파민에 대해", "소셜미디어와 도파민의 관계", "문제의 심각성". index는 1부터, 문장 수와 동일한 개수.
657|- overallSummary: 전체 내용을 한눈에 파악할 수 있는 종합 요약 (문장별 요약보다 상세해도 됨)
658|''';
```

## 2. 문장 분석 요청문 (어휘·문법·직독직해)

파일: `lib/features/english/presentation/english_passage_analysis_screen.dart` 884–926줄  
함수: `_ensureAnalysisForSentence`  
`maxTokens`: 기본 800  
한 번에 문장 1개 + `전체 지문 (참고)`로 지문 전문을 보낸다.

```dart
884|      final prompt =
885|          '''
886|${passageAnalysisDifficultyBlock(widget.analysisDifficulty)}
887|
888|다음 영어 문장을 "지문 분석 자습서" 형식으로 분석해 주세요.
889|
890|문장: "$sentence"
891|
892|전체 지문 (참고):
893|${widget.passage.displayText}
894|
895|반드시 JSON만 출력하세요 (다른 텍스트 금지):
896|{
897|  "vocab": [
898|    {
899|      "word": "beautiful",
900|      "meaning": "아름다운",
901|      "synonyms": [{"word": "pretty", "meaning": "예쁜"}],
902|      "antonyms": [{"word": "ugly", "meaning": "추한"}]
903|    }
904|  ],
905|  "grammar": [
906|    {"pattern": "문법 패턴", "analysis": "쓰임과 의미", "interpretationMethod": "한국어 해석 방법"}
907|  ],
908|  "directReading": [
909|    {"chunk": "영어 구/절 1", "translation": "해당 부분 한국어 직역"},
910|    {"chunk": "영어 구/절 2", "translation": "해당 부분 한국어 직역"}
911|  ]
912|}
913|
914|어휘(vocab) 규칙:
915|- 주요 단어 2~5개, 각 항목에 word(영단어)·meaning(간결 한국어 뜻) 필수
916|- synonyms·antonyms 각 0~2개
917|- synonyms·antonyms 항목은 반드시 {"word": "영단어", "meaning": "간결 한국어 뜻"} 객체 (영단어만 나열 금지)
918|- 표시 형식: 영단어(뜻) — 예: pretty (예쁜)
919|
920|직독직해(directReading) 규칙:
921|- 문장을 의미 단위 **2개 이상**으로 나눌 것 (최소 2, 긴 문장은 3~5개)
922|- chunk에는 반드시 **실제 영어 구/절**만 (예: "Social media", "has changed our brains")
923|- "전체문장", "전체", "whole sentence" 같은 placeholder **절대 금지**
924|- 문장 전체를 chunk 하나에 넣지 말 것
925|- translation은 chunk에 대응하는 **짧은 한국어 직역**만
926|''';
```

## 3. 어휘 재분석 요청문

파일: `lib/features/english/presentation/english_passage_analysis_screen.dart` 2080–2107줄  
함수: `_reanalyzeVocabOnly`  
`maxTokens`: 기본 800

```dart
2080|      final prompt =
2081|          '''
2082|${passageAnalysisDifficultyBlock(widget.analysisDifficulty)}
2083|
2084|다음 영어 문장에서 어휘만 다시 골라 주세요. 문법과 직독직해는 만들지 마세요.
2085|
2086|문장: "$sentence"
2087|
2088|전체 지문 (참고):
2089|${widget.passage.displayText}
2090|
2091|반드시 JSON만 출력하세요 (다른 텍스트 금지):
2092|{
2093|  "vocab": [
2094|    {
2095|      "word": "beautiful",
2096|      "meaning": "아름다운",
2097|      "synonyms": [{"word": "pretty", "meaning": "예쁜"}],
2098|      "antonyms": [{"word": "ugly", "meaning": "추한"}]
2099|    }
2100|  ]
2101|}
2102|
2103|어휘(vocab) 규칙:
2104|- 주요 단어 2~5개, 각 항목에 word(영단어)·meaning(간결 한국어 뜻) 필수
2105|- synonyms·antonyms 각 0~2개
2106|- synonyms·antonyms 항목은 반드시 {"word": "영단어", "meaning": "간결 한국어 뜻"} 객체 (영단어만 나열 금지)
2107|''';
```

## 4. 난이도 블록 (`analysis_difficulty.dart`)

파일: `lib/features/english/domain/analysis_difficulty.dart` 전체(1–85줄)  
지문 분석 프롬프트 상단에는 `passageAnalysisDifficultyBlock`이 들어간다(78–79줄).  
기본 난이도는 고등(`GradeBand.high`)이다.

```dart
1|import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
2|
3|String analysisDifficultyLabel(GradeBand band) {
4|  switch (band) {
5|    case GradeBand.elementary:
6|      return '초등';
7|    case GradeBand.middle:
8|      return '중등';
9|    case GradeBand.high:
10|      return '고등';
11|  }
12|}
13|
14|/// AI 분석·문제 생성 프롬프트에 삽입할 난이도 지침.
15|String analysisDifficultyGuide(GradeBand band) {
16|  switch (band) {
17|    case GradeBand.elementary:
18|      return '분석 난이도: 초등 — 기초 어휘와 단순 문법 중심, 쉬운 한국어로 설명하고 난이도 높은 표현은 최소화';
19|    case GradeBand.middle:
20|      return '분석 난이도: 중등 — 중급 어휘와 핵심 문법 중심, 수능 기초 수준의 설명과 예시 사용';
21|    case GradeBand.high:
22|      return '분석 난이도: 고등 — 고급 어휘와 복합 문법 중심, 수능·내신 고난도 수준의 깊이 있는 설명';
23|  }
24|}
25|
26|/// 지문 분석(문장·요약) 설명 톤·길이.
27|String passageAnalysisExplanationGuide(GradeBand band) {
28|  switch (band) {
29|    case GradeBand.elementary:
30|      return '''[설명 방식]
31|- meaning·analysis·description: 쉬운 말 1~2문장, 어려운 용어·약어 금지
32|- interpretationMethod: 한 줄 해석 요령("주어+동사부터" 수준)
33|- overallSummary: 2~3문장, 핵심만''';
34|    case GradeBand.middle:
35|      return '''[설명 방식]
36|- meaning·analysis·description: 핵심 2~3문장, 기본 문법 용어 가능
37|- interpretationMethod: 1~2문장, 간단한 이유 포함
38|- overallSummary: 3~4문장, 흐름과 핵심 메시지''';
39|    case GradeBand.high:
40|      return '''[설명 방식]
41|- meaning·analysis·description: 2~4문장, 근거·뉘앙스·구조 포함
42|- interpretationMethod: 구조 분석 후 해석 순서
43|- overallSummary: 4~5문장, 논지·함의까지''';
44|  }
45|}
46|
47|/// 문제유형 AI 해설(reason·explanation) 톤·길이.
48|String problemTypeExplanationGuide(GradeBand band) {
49|  switch (band) {
50|    case GradeBand.elementary:
51|      return '''[해설 방식]
52|- reason·explanation: 왜 맞/틀린지 쉬운 말 1~2문장
53|- 지문을 그대로 베끼지 말고 학생 눈높이로''';
54|    case GradeBand.middle:
55|      return '''[해설 방식]
56|- reason·explanation: 지문 근거 중심 2~3문장
57|- 핵심 표현 1곳 짚어 주기''';
58|    case GradeBand.high:
59|      return '''[해설 방식]
60|- reason·explanation: 논리·함의까지 2~4문장
61|- 오답 함정이면 그 이유도 한 줄''';
62|  }
63|}
64|
65|/// 난이도별 시험·출제 스타일 라벨.
66|String problemExamStyleLabel(GradeBand band) {
67|  switch (band) {
68|    case GradeBand.elementary:
69|      return '초등 영어 시험';
70|    case GradeBand.middle:
71|      return '중등 영어 시험';
72|    case GradeBand.high:
73|      return '고등·수능 모의고사';
74|  }
75|}
76|
77|/// 지문 분석 프롬프트 상단 블록.
78|String passageAnalysisDifficultyBlock(GradeBand band) {
79|  return '${analysisDifficultyGuide(band)}\n${passageAnalysisExplanationGuide(band)}';
80|}
81|
82|/// 문제유형 AI 프롬프트 상단 블록.
83|String problemTypeDifficultyBlock(GradeBand band) {
84|  return '${analysisDifficultyGuide(band)}\n${problemTypeExplanationGuide(band)}';
85|}
```

고등 지문 분석 설명 방식의 핵심 문구(43줄): `overallSummary: 4~5문장, 논지·함의까지`

문제유형 해설(`problemTypeExplanationGuide`)의 `논리·함의까지`는 지문 분석 요청문이 아니므로 이 작업에서 바꾸지 않았다.

## 5. 호출·설정 참고 (당시 상태)

- 모델: 빠른 분석(fast)은 Grok `grok-4-1-fast-non-reasoning`, 정밀 분석(precise, 기본)은 서버 기준 GPT `gpt-4.1-mini`
- Grok·GPT는 `generateCloudText`가 서버 프록시(`functions`의 `aiComplete`)를 사용한다.
- `temperature`는 넣지 않아 API 기본값을 쓴다.
- 지문 분석 화면은 `preferJsonObject`를 켜지 않는다. JSON Schema도 없다.
- 후처리 검증은 형식만 본다. 문장 분석은 어휘 또는 문법이 하나라도 있고 직독직해가 쓸 만하면 통과한다. 요약은 `overallSummary`가 비어 있지 않으면 통과한다. 어휘가 그 문장에 있는지는 검사하지 않았다.
- `SynAntScope`는 단어 학습 화면에만 있고, 지문분석 요청문에는 연결되어 있지 않다.
- 호출 횟수: 문장마다 1회, 이어서 정리요약 1회.

## 6. 추후 선택지 (이번 작업에서는 적용하지 않음)

다음은 검토에서 효과가 있을 수 있으나, 이번에 넣지 않기로 한 항목이다.

1. **지문 전문 대신 앞뒤 한 문장만 넣기**  
   문장 분석·어휘 재분석의 `전체 지문 (참고)`를 앞뒤 문장으로 줄이면 입력 토큰이 줄고, 다른 문장 어휘가 섞일 여지도 줄어든다. 대명사 해석이 어려워질 수 있어 별도로 시험해 본 뒤 결정한다.

2. **`temperature`를 낮추기**  
   지금은 API 기본값이다. 낮추면 억지 반의어·지문 밖 요약이 줄 수는 있으나, 이번 규칙 보강과 후처리 효과를 먼저 본다.

3. **`preferJsonObject: true`**  
   형식 실패를 줄일 수는 있다. 내용 오류(문장 밖 어휘, 틀린 문법)는 막지 못하므로 이번에는 켜지 않는다.

검증용 AI를 한 번 더 부르는 방법도 사용량 때문에 쓰지 않는다.
