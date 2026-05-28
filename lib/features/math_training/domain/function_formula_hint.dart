/// 정비례 기울기(H-FN-03) — 처음 5문제만 공식 힌트
String? proportionalSlopeFormulaHint(int problemIndex) {
  if (problemIndex >= 5) return null;
  return '기울기 = y증가량 ÷ x증가량\n'
      '(그래프에서 Δy / Δx)';
}

/// 일차함수 절편(식)(H-FN-07) — 문제 아래 힌트, 10문제까지
String? interceptEquationFormulaHint(int problemIndex) {
  if (problemIndex >= 10) return null;
  return 'y절편: x에 0을 대입\n'
      'x절편: y에 0을 대입';
}

/// 두 점 일차함수(H-FN-09) — 문제 아래 힌트, 10문제까지
String? linearFromTwoPointsFormulaHint(int problemIndex) {
  if (problemIndex >= 10) return null;
  return '① 기울기 m = (y₂−y₁) ÷ (x₂−x₁)\n'
      '② 좌표 하나를 y = mx + b에 대입 → b 구하기';
}

/// 절편→기울기(H-FN-10) — 문제 아래 힌트
String? slopeFromInterceptsFormulaHint(int problemIndex) {
  return 'x절편 (a, 0), y절편 (0, b)\n'
      '기울기 = (0−b) ÷ (a−0) = −b/a';
}

/// @Deprecated Use [interceptEquationFormulaHint] below the question pane.
String? functionFormulaHintForProblemIndex(int problemIndex) =>
    interceptEquationFormulaHint(problemIndex);

/// 오른쪽 패널에 항상 표시하는 풀이 요약 (H-FN-11 등)
String? functionMethodSummaryForLevel(String levelId) => switch (levelId) {
      'H-FN-11' =>
        '【일차함수】\n'
        '① 기울기 m = −b/a\n'
        '② y절편 = b\n'
        '③ y = mx + b',
      _ => null,
    };

bool functionLevelShowsMethodSummary(String levelId) =>
    functionMethodSummaryForLevel(levelId) != null;
