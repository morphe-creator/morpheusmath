/// 고난도 수학 「설명듣기」 — 호롱이 단계별 유추 코칭 데이터 모델.
///
/// 호롱이가 혼자 일방적으로 풀이하지 않고, 각 단계마다 학생이 단서를 보고
/// 방향 · 조건 · 갈림길을 직접 유추해 선택하며 오답 선택 시 함정을 짚어 주는 구조다.
library;

/// 한 단계에서 학생이 고를 수 있는 선택지 하나와 그에 대한 호롱이 맞춤 피드백.
class ElemCoachingOption {
  const ElemCoachingOption({
    required this.label,
    required this.text,
    required this.feedback,
  });

  /// 보기 기호(예: 'A', 'B', 'C').
  final String label;

  /// 선택지 내용(앱 수식 문법 지원).
  final String text;

  /// 학생이 이 선택지를 골랐을 때 호롱이가 보여 주는 맞춤 피드백.
  final String feedback;
}

/// 유추 코칭의 한 단계.
class ElemCoachingStep {
  const ElemCoachingStep({
    required this.title,
    required this.horongPrompt,
    required this.options,
    required this.correctIndex,
    required this.keyTakeaway,
  });

  /// 단계 제목(예: 'Step 1. 대칭축 번역하기').
  final String title;

  /// 호롱이가 학생에게 던지는 단서와 질문.
  final String horongPrompt;

  /// 학생이 유추해 고를 선택지 목록(2~3개).
  final List<ElemCoachingOption> options;

  /// 정답 선택지의 인덱스.
  final int correctIndex;

  /// 이 단계를 통과하면 왼쪽 정리 판에 누적되는 핵심 한 줄.
  final String keyTakeaway;
}

/// 한 유형의 대표 문항에 대한 전체 단계별 유추 코칭 대본.
class ElemCoachingScript {
  const ElemCoachingScript({
    required this.typeId,
    required this.problemTitle,
    required this.representativeProblem,
    required this.steps,
    required this.finalSummary,
  });

  /// 고유 유형 ID(기존 학생 진도 키와 충돌 없는 ID, 예: 'h1_poly_hd_01').
  final String typeId;

  /// 유형 이름.
  final String problemTitle;

  /// 대표 문항 본문(앱 수식 문법 사용, 정답 노출 힌트 없음).
  final String representativeProblem;

  /// 4~5단계 유추 코칭 단계 목록.
  final List<ElemCoachingStep> steps;

  /// 모든 단계 완료 후 보여 주는 핵심 전략 요약.
  final String finalSummary;
}
