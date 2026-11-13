import 'package:flutter_test/flutter_test.dart';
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
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';

/// quiz_screen `_getTheoryPages` 와 같은 고등 라우팅.
List<String> highTheoryPages(String id) {
  if (HighSequenceTheoryPages.hasTheory(id)) {
    return HighSequenceTheoryPages.pagesFor(id);
  }
  if (HighCalculusLimitTheoryPages.hasTheory(id)) {
    return HighCalculusLimitTheoryPages.pagesFor(id);
  }
  if (HighCalculusContinuityTheoryPages.hasTheory(id)) {
    return HighCalculusContinuityTheoryPages.pagesFor(id);
  }
  if (HighCalculusDerivativeTheoryPages.hasTheory(id)) {
    return HighCalculusDerivativeTheoryPages.pagesFor(id);
  }
  if (HighCalculusIntegralTheoryPages.hasTheory(id)) {
    return HighCalculusIntegralTheoryPages.pagesFor(id);
  }
  if (HighFunctionTheoryPages.hasTheory(id)) {
    return HighFunctionTheoryPages.pagesFor(id);
  }
  if (HighPolynomialTheoryPages.hasTheory(id)) {
    return HighPolynomialTheoryPages.pagesFor(id);
  }
  if (HighCountingProbabilityTheoryPages.hasTheory(id)) {
    return HighCountingProbabilityTheoryPages.pagesFor(id);
  }
  if (HighDistributionTheoryPages.hasTheory(id)) {
    return HighDistributionTheoryPages.pagesFor(id);
  }
  if (HighNormalEstimationTheoryPages.hasTheory(id)) {
    return HighNormalEstimationTheoryPages.pagesFor(id);
  }
  if (HighPermutationTheoryPages.hasTheory(id)) {
    final pages = HighPermutationTheoryPages.pagesFor(id);
    if (pages.isNotEmpty) return pages;
  }
  if (HighCombinationTheoryPages.hasTheory(id)) {
    final pages = HighCombinationTheoryPages.pagesFor(id);
    if (pages.isNotEmpty) return pages;
  }
  if (HighGeometryTheoryPages.hasTheory(id)) {
    final pages = HighGeometryTheoryPages.pagesFor(id);
    if (pages.isNotEmpty) return pages;
  }
  if (HighCommonMath2TheoryPages.hasTheory(id)) {
    final pages = HighCommonMath2TheoryPages.pagesFor(id);
    if (pages.isNotEmpty) return pages;
  }
  if (HighEquationTheoryPages.hasTheory(id)) {
    return HighEquationTheoryPages.pagesFor(id);
  }
  if (HighMatrixTheoryPages.hasTheory(id)) {
    return HighMatrixTheoryPages.pagesFor(id);
  }
  if (HighComplexTheoryPages.hasTheory(id)) {
    return HighComplexTheoryPages.pagesFor(id);
  }
  return const [];
}

final _kind = RegExp(r'(습니다|입니다|됩니다|합니다|예요|해요)');

void main() {
  final highLevels = allSkillLevels
      .where((l) => l.gradeBand == GradeBand.high)
      .toList();

  group('1차 목록 — 고등 레벨 vs 개념 페이지', () {
    test('고등 레벨이 비어 있지 않다', () {
      expect(highLevels.length, greaterThan(100));
    });

    test('개념 페이지 없는 고등 레벨 목록', () {
      final missing = <String>[];
      final catalogGap = <String>[];
      for (final l in highLevels) {
        final pages = highTheoryPages(l.id);
        if (pages.isEmpty) missing.add('${l.id} ${l.titleKo}');
        final inQuiz = pages.isNotEmpty;
        final inCatalog = MathTheoryPagesCatalog.hasTheory(l.id);
        if (inQuiz && !inCatalog) {
          catalogGap.add(l.id);
        }
      }
      // ignore: avoid_print
      print('고등 레벨 ${highLevels.length}개');
      // ignore: avoid_print
      print('개념 없음 ${missing.length}개:\n${missing.join('\n')}');
      // ignore: avoid_print
      print('퀴즈엔 있고 카탈로그엔 없음 ${catalogGap.length}개: $catalogGap');
      expect(missing, isEmpty, reason: '개념 페이지 없는 고등 레벨');
    });
  });

  group('2차 DualPane — 요점/친절 설명', () {
    test('비다이어그램 페이지는 DualPane 파싱', () {
      final badParse = <String>[];
      final noKind = <String>[];
      final copied = <String>[];
      var dualPages = 0;
      for (final l in highLevels) {
        final pages = highTheoryPages(l.id);
        for (var i = 0; i < pages.length; i++) {
          final p = pages[i];
          if (p.startsWith('__DIAGRAM:')) continue;
          // 좌우 대화형 페이지는 대화 파서로 검증한다.
          if (TheoryChatPage.looksLike(p)) {
            if (TheoryChatPage.tryParse(p) == null) badParse.add('${l.id}#$i');
            continue;
          }
          final pane = DualPaneText.tryParse(p);
          if (pane == null) {
            badParse.add('${l.id}#$i');
            continue;
          }
          dualPages++;
          if (!_kind.hasMatch(pane.right)) {
            noKind.add('${l.id}#$i');
          }
          final left = pane.left.replaceAll(RegExp(r'\s+'), '');
          final right = pane.right.replaceAll(RegExp(r'\s+'), '');
          if (left.length > 40 && right.startsWith(left)) {
            copied.add('${l.id}#$i');
          }
        }
      }
      // ignore: avoid_print
      print('DualPane 페이지 $dualPages');
      // ignore: avoid_print
      print('파싱 실패 ${badParse.length}: $badParse');
      // ignore: avoid_print
      print('설명에 습니다/입니다 없음 ${noKind.length}: $noKind');
      // ignore: avoid_print
      print('설명이 요점 복사 ${copied.length}: $copied');
      expect(badParse, isEmpty);
    });
  });

  group('3차 문제 해설 DualPane', () {
    test('레벨당 2문항 생성·해설 형식', () {
      final gen = MathProblemGenerator();
      final noProblems = <String>[];
      final noDualExpl = <String>[];
      final genFail = <String>[];
      var ok = 0;
      for (final l in highLevels) {
        try {
          final qs = gen.generate(l.id, 2);
          if (qs.isEmpty) {
            noProblems.add('${l.id} ${l.titleKo}');
            continue;
          }
          for (final q in qs) {
            final pane = DualPaneText.tryParse(q.explanation);
            if (pane == null) {
              noDualExpl.add('${l.id}::${q.question.hashCode}');
            }
          }
          ok++;
        } catch (e) {
          genFail.add('${l.id} $e');
        }
      }
      // ignore: avoid_print
      print('문제 생성 성공 $ok / ${highLevels.length}');
      // ignore: avoid_print
      print('문제 0개 ${noProblems.length}:\n${noProblems.join('\n')}');
      // ignore: avoid_print
      print('생성 예외 ${genFail.length}:\n${genFail.take(20).join('\n')}');
      // ignore: avoid_print
      print('해설 DualPane 아님 ${noDualExpl.length} (샘플 ${noDualExpl.take(30).join(', ')})');
      expect(noProblems, isEmpty, reason: '문제 생성이 비어 있는 고등 레벨');
      expect(genFail, isEmpty);
    }, timeout: const Timeout(Duration(minutes: 4)));
  });
}
