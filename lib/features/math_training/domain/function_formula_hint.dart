/// 정비례·비례(M-FN-03) — 처음 5문제 힌트
String? proportionalSlopeFormulaHint(int problemIndex) {
  if (problemIndex >= 5) return null;
  return '정비례 y=ax (원점·직선)\n'
      '반비례 y=a/x (곱 일정)\n'
      '제곱 비례 y=ax²\n'
      '그래프 기울기: (Δy)/(Δx) = (y의 변화량)/(x의 변화량)';
}

/// 일차함수 기울기(M-FN-06) — 문제 아래 힌트
String? slopeFromGraphFormulaHint(int problemIndex) {
  if (problemIndex >= 5) return null;
  return '기울기 m = (Δy)/(Δx)\n'
      '         = (y의 변화량)/(x의 변화량)\n'
      '기약분수·부호 주의\n'
      '입력: 숫자, −, / (분수)';
}

/// 일차함수 절편(식)(M-FN-07) — 문제 아래 힌트, 10문제까지
String? interceptEquationFormulaHint(int problemIndex) {
  if (problemIndex >= 10) return null;
  return 'y절편: x=0 대입 → 숫자 b\n'
      'x절편: y=0 대입 → 숫자 a\n'
      '입력: 절편 값(숫자)만';
}

/// 두 점 일차함수(M-FN-09) — 문제 아래 힌트, 10문제까지
String? linearFromTwoPointsFormulaHint(int problemIndex) {
  if (problemIndex >= 10) return null;
  return '① m = (y의 변화량)/(x의 변화량)\n'
      '② y=mx+b에 한 점 대입 → b\n'
      '③ 다른 점으로 검산';
}

/// 절편→기울기(M-FN-10) — 문제 아래 힌트, 10문제까지
String? slopeFromInterceptsFormulaHint(int problemIndex) {
  if (problemIndex >= 10) return null;
  return 'x절편 a → (a, 0)\n'
      'y절편 b → (0, b)\n'
      'm = −b/a\n'
      '부호 같음 → m<0 · 다름 → m>0';
}

/// @Deprecated Use [interceptEquationFormulaHint] below the question pane.
String? functionFormulaHintForProblemIndex(int problemIndex) =>
    interceptEquationFormulaHint(problemIndex);

/// 두 직선 교점(M-FN-35) — 문제 아래 힌트, 10문제까지
String? lineIntersectionFormulaHint(int problemIndex) {
  if (problemIndex >= 10) return null;
  return '교점: 두 y가 같음\n'
      '오른쪽을 같게 두어 x\n'
      '한 식에 넣어 y\n'
      '두 식에 대입해 검산';
}

/// 절편 삼각형 넓이(M-FN-40) — 문제 아래 힌트, 10문제까지
String? interceptTriangleAreaFormulaHint(int problemIndex) {
  if (problemIndex >= 10) return null;
  return 'A=(x절편, 0), B=(0, y절편)\n'
      'OA=|a|, OB=|b|\n'
      '넓이 = ½ × |a| × |b|';
}

/// 두 직선·한 축 삼각형(M-FN-42) — 문제 아래 힌트, 10문제까지
String? twoLineTriAreaFormulaHint(int problemIndex) {
  if (problemIndex >= 10) return null;
  return '교점 P=(p, q)를 연립으로\n'
      'y축: ½×|b₁−b₂|×|p|\n'
      'x축: ½×|a₁−a₂|×|q|\n'
      '밑변 = 두 절편 차의 절댓값';
}

/// 넓이→절편(M-FN-41) — 문제 아래 힌트, 10문제까지
String? areaToInterceptFormulaHint(int problemIndex) {
  if (problemIndex >= 10) return null;
  return 'A = ½ × |a| × |b|\n'
      '|빠진 절편| = 2A ÷ |알려진 절편|\n'
      '우하향: 부호 같음 · 우상향: 부호 다름';
}

/// 두 직선 사각형 넓이(M-FN-39) — 문제 아래 힌트, 10문제까지
String? twoLineQuadAreaFormulaHint(int problemIndex) {
  if (problemIndex >= 10) return null;
  return 'O, A(x절편), P(교점), B(y절편)\n'
      '△OAP = ½|a|·|q|\n'
      '△OPB = ½|b|·|p|\n'
      '넓이 = 두 삼각형의 합';
}

/// 오른쪽 패널에 항상 표시하는 풀이 요약 (M-FN-11 등)
String? functionMethodSummaryForLevel(String levelId) => switch (levelId) {
      'M-FN-11' =>
        '① y절편 b를 그대로 쓴다\n'
        '② m = −b/a\n'
        '③ y = mx + b\n'
        '④ x=0 → y=b, x=a → y=0',
      _ => null,
    };

bool functionLevelShowsMethodSummary(String levelId) =>
    functionMethodSummaryForLevel(levelId) != null;
