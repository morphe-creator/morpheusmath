import 'package:morpheusmath/features/math_training/data/advanced_academy_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/practical_exam_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_continuity_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_integral_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_limit_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_combination_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_common_math2_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_complex_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_probability_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_distribution_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_matrix_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_normal_estimation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_permutation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_sequence_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_irrational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/probability_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/elementary_geometry_theory_pages.dart';

/// quiz_screen `_getTheoryPages` 와 같은 XxxTheoryPages 라우팅.
///
/// quiz_screen 안에만 남아 있는 인라인 개념(수천 줄)은 넣지 않는다.
/// 카탈로그가 빈 목록이면 개념 페이지 없음으로 본다.
class MathTheoryPagesCatalog {
  MathTheoryPagesCatalog._();

  static bool hasTheory(String levelId) => pagesFor(levelId).isNotEmpty;

  static List<String> pagesFor(String levelId) {
    if (ElementaryGeometryTheoryPages.hasTheory(levelId)) {
      return ElementaryGeometryTheoryPages.pagesFor(levelId);
    }
    if (PracticalExamTheoryPages.hasTheory(levelId)) {
      return PracticalExamTheoryPages.pagesFor(levelId);
    }
    if (AdvancedAcademyTheoryPages.hasTheory(levelId)) {
      return AdvancedAcademyTheoryPages.pagesFor(levelId);
    }
    if (HighSequenceTheoryPages.hasTheory(levelId)) {
      return HighSequenceTheoryPages.pagesFor(levelId);
    }
    if (HighCalculusLimitTheoryPages.hasTheory(levelId)) {
      return HighCalculusLimitTheoryPages.pagesFor(levelId);
    }
    if (HighCalculusContinuityTheoryPages.hasTheory(levelId)) {
      return HighCalculusContinuityTheoryPages.pagesFor(levelId);
    }
    if (HighCalculusDerivativeTheoryPages.hasTheory(levelId)) {
      return HighCalculusDerivativeTheoryPages.pagesFor(levelId);
    }
    if (HighCalculusIntegralTheoryPages.hasTheory(levelId)) {
      return HighCalculusIntegralTheoryPages.pagesFor(levelId);
    }
    if (HighFunctionTheoryPages.hasTheory(levelId)) {
      return HighFunctionTheoryPages.pagesFor(levelId);
    }
    if (MiddleNumberTheoryPages.hasTheory(levelId)) {
      return MiddleNumberTheoryPages.pagesFor(levelId);
    }
    if (HighPolynomialTheoryPages.hasTheory(levelId)) {
      return HighPolynomialTheoryPages.pagesFor(levelId);
    }
    if (HighComplexTheoryPages.hasTheory(levelId)) {
      return HighComplexTheoryPages.pagesFor(levelId);
    }
    if (HighMatrixTheoryPages.hasTheory(levelId)) {
      return HighMatrixTheoryPages.pagesFor(levelId);
    }
    if (MiddleStatisticsTheoryPages.hasTheory(levelId)) {
      return MiddleStatisticsTheoryPages.pagesFor(levelId);
    }
    if (ProbabilityTheoryP1.handles(levelId)) {
      return ProbabilityTheoryP1.pagesFor(levelId);
    }
    if (levelId.startsWith('M-PR-')) {
      if (MiddleProbabilityTheoryPages.hasTheory(levelId)) {
        return MiddleProbabilityTheoryPages.pagesFor(levelId);
      }
    }
    if (HighCountingProbabilityTheoryPages.hasTheory(levelId)) {
      return HighCountingProbabilityTheoryPages.pagesFor(levelId);
    }
    if (HighDistributionTheoryPages.hasTheory(levelId)) {
      return HighDistributionTheoryPages.pagesFor(levelId);
    }
    if (HighNormalEstimationTheoryPages.hasTheory(levelId)) {
      return HighNormalEstimationTheoryPages.pagesFor(levelId);
    }
    if (HighPermutationTheoryPages.hasTheory(levelId)) {
      final pages = HighPermutationTheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    }
    if (HighCombinationTheoryPages.hasTheory(levelId)) {
      final pages = HighCombinationTheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    }
    if (HighGeometryTheoryPages.hasTheory(levelId)) {
      final pages = HighGeometryTheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    }
    if (HighCommonMath2TheoryPages.hasTheory(levelId)) {
      final pages = HighCommonMath2TheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    }
    if (MiddleEquationTheoryPages.hasTheory(levelId)) {
      final pages = MiddleEquationTheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    }
    if (ProbabilityTheoryP1.handles(levelId)) {
      return ProbabilityTheoryP1.pagesFor(levelId);
    }
    if (MiddleProbabilityTheoryPages.hasTheory(levelId)) {
      return MiddleProbabilityTheoryPages.pagesFor(levelId);
    }
    if (MiddleFunctionTheoryPages.hasTheory(levelId)) {
      return MiddleFunctionTheoryPages.pagesFor(levelId);
    }
    if (MiddleIrrationalTheoryPages.hasTheory(levelId)) {
      return MiddleIrrationalTheoryPages.pagesFor(levelId);
    }
    if (MiddleGeometryTheoryPages.hasTheory(levelId)) {
      final pages = MiddleGeometryTheoryPages.pagesFor(levelId);
      if (pages.isNotEmpty) return pages;
    }
    if (HighEquationTheoryPages.hasTheory(levelId)) {
      return HighEquationTheoryPages.pagesFor(levelId);
    }
    return const [];
  }
}
