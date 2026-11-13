import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

String analysisDifficultyLabel(GradeBand band) {
  switch (band) {
    case GradeBand.elementary:
      return '초등';
    case GradeBand.middle:
      return '중등';
    case GradeBand.high:
      return '고등';
  }
}

/// AI 분석·문제 생성 프롬프트에 삽입할 난이도 지침.
String analysisDifficultyGuide(GradeBand band) {
  switch (band) {
    case GradeBand.elementary:
      return '분석 난이도: 초등 — 기초 어휘와 단순 문법 중심, 쉬운 한국어로 설명하고 난이도 높은 표현은 최소화';
    case GradeBand.middle:
      return '분석 난이도: 중등 — 중급 어휘와 핵심 문법 중심, 수능 기초 수준의 설명과 예시 사용';
    case GradeBand.high:
      return '분석 난이도: 고등 — 고급 어휘와 복합 문법 중심, 수능·내신 고난도 수준의 깊이 있는 설명';
  }
}

/// 지문 분석(문장·요약) 설명 톤·길이.
String passageAnalysisExplanationGuide(GradeBand band) {
  switch (band) {
    case GradeBand.elementary:
      return '''[설명 방식]
- meaning·analysis·description: 쉬운 말 1~2문장, 어려운 용어·약어 금지
- interpretationMethod: 한 줄 해석 요령("주어+동사부터" 수준)
- overallSummary: 2~3문장, 핵심만''';
    case GradeBand.middle:
      return '''[설명 방식]
- meaning·analysis·description: 핵심 2~3문장, 기본 문법 용어 가능
- interpretationMethod: 1~2문장, 간단한 이유 포함
- overallSummary: 3~4문장, 흐름과 핵심 메시지''';
    case GradeBand.high:
      return '''[설명 방식]
- meaning·analysis·description: 2~4문장, 근거·뉘앙스·구조 포함
- interpretationMethod: 구조 분석 후 해석 순서
- overallSummary: 4~5문장, 논지·함의까지''';
  }
}

/// 문제유형 AI 해설(reason·explanation) 톤·길이.
String problemTypeExplanationGuide(GradeBand band) {
  switch (band) {
    case GradeBand.elementary:
      return '''[해설 방식]
- reason·explanation: 왜 맞/틀린지 쉬운 말 1~2문장
- 지문을 그대로 베끼지 말고 학생 눈높이로''';
    case GradeBand.middle:
      return '''[해설 방식]
- reason·explanation: 지문 근거 중심 2~3문장
- 핵심 표현 1곳 짚어 주기''';
    case GradeBand.high:
      return '''[해설 방식]
- reason·explanation: 논리·함의까지 2~4문장
- 오답 함정이면 그 이유도 한 줄''';
  }
}

/// 난이도별 시험·출제 스타일 라벨.
String problemExamStyleLabel(GradeBand band) {
  switch (band) {
    case GradeBand.elementary:
      return '초등 영어 시험';
    case GradeBand.middle:
      return '중등 영어 시험';
    case GradeBand.high:
      return '고등·수능 모의고사';
  }
}

/// 지문 분석 프롬프트 상단 블록.
String passageAnalysisDifficultyBlock(GradeBand band) {
  return '${analysisDifficultyGuide(band)}\n${passageAnalysisExplanationGuide(band)}';
}

/// 문제유형 AI 프롬프트 상단 블록.
String problemTypeDifficultyBlock(GradeBand band) {
  return '${analysisDifficultyGuide(band)}\n${problemTypeExplanationGuide(band)}';
}