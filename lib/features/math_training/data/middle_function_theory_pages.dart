import 'package:morpheusmath/features/math_training/data/middle_function_linear_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_quadratic_theory_pages.dart';

/// 중등 함수 챕터 개념정리 통합 진입점.
///
/// - 좌표평면 · 일차함수 → [MiddleFunctionLinearTheoryPages]
/// - 이차함수 → [MiddleFunctionQuadraticTheoryPages]
///
/// 모두 좌(요점)·우(설명) [DualPaneText] 형식.
class MiddleFunctionTheoryPages {
  MiddleFunctionTheoryPages._();

  static bool hasTheory(String levelId) =>
      MiddleFunctionLinearTheoryPages.hasTheory(levelId) ||
      MiddleFunctionQuadraticTheoryPages.hasTheory(levelId);

  static String headerTitle(String levelId) {
    if (MiddleFunctionLinearTheoryPages.hasTheory(levelId)) {
      return MiddleFunctionLinearTheoryPages.headerTitle(levelId);
    }
    if (MiddleFunctionQuadraticTheoryPages.hasTheory(levelId)) {
      return MiddleFunctionQuadraticTheoryPages.headerTitle(levelId);
    }
    return '중등 함수 — 개념 정리';
  }

  static List<String> pagesFor(String levelId) {
    if (MiddleFunctionLinearTheoryPages.hasTheory(levelId)) {
      return MiddleFunctionLinearTheoryPages.pagesFor(levelId);
    }
    if (MiddleFunctionQuadraticTheoryPages.hasTheory(levelId)) {
      return MiddleFunctionQuadraticTheoryPages.pagesFor(levelId);
    }
    return const [];
  }
}
