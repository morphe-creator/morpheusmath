/// 학습 우선순위 별 (많을수록 기초·우선)
///
/// - 3: 중등 핵심
/// - 2: 고등 기초
/// - 1: 수능 어휘
int parseWordPriority(Object? raw, {int fallback = 3}) {
  if (raw is int && raw >= 1 && raw <= 3) return raw;
  return fallback;
}

String wordPriorityLabelKo(int priority) => switch (priority) {
      3 => '중등 핵심',
      2 => '고등 기초',
      1 => '수능 어휘',
      _ => '중등 핵심',
    };