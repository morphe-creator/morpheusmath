// ignore_for_file: avoid_print
/// 연산학습소 레벨별 Word용 페이로드 JSON 내보내기.
/// 실행: flutter test test/export_level_word_payload_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_continuity_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_integral_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_limit_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_combination_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_common_math2_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_complex_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_probability_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_matrix_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_permutation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_sequence_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_irrational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

typedef _Fetch = ({
  bool Function(String id) has,
  List<String> Function(String id) pages,
  String Function(String id) title,
  String section,
});

const _recentIds = {
  'add_16',
  'add_18',
  'add_20',
  'sub_18',
  'sub_20',
  'sub_02',
  'M-INT-01',
  'M-ADD-04',
  'M-ADD-06',
  'M-FN-01',
  'M-FN-02',
  'M-FN-29',
  'M-FN-30',
  'M-FN-03',
  'M-FN-04',
  'M-FN-05',
  'M-FN-06',
  'M-FN-07',
  'M-FN-08',
  'M-FN-09',
  'M-FN-10',
  'M-FN-11',
  'M-FN-12',
  'M-FN-13',
  'M-FN-14',
  'M-FN-15',
  'M-FN-16',
  'M-FN-17',
  'M-FN-18',
  'M-FN-19',
  'M-FN-20',
  'M-FN-21',
  'M-FN-22',
  'M-FN-23',
  'M-FN-24',
  'M-FN-25',
  'M-FN-26',
  'M-FN-27',
  'M-FN-28',
  'M-FN-43',
  'M-FN-44',
  'M-FN-45',
  'M-FN-46',
  'M-FN-38',
  'M-FN-35',
  'M-FN-39',
  'M-FN-40',
  'M-FN-41',
  'M-FN-42',
  'M-DIV-01',
  'M-DIV-02',
  'M-DIV-03',
  'M-DIV-04',
  'M-IRR-01',
  'M-IRR-02',
  'M-IRR-03',
  'M-IRR-04',
  'M-IRR-05',
  'M-IRR-06',
  'M-IRR-07',
  'M-IRR-08',
  'M-IRR-09',
  'M-IRR-10',
  'M-IRR-11',
  'M-IRR-12',
  'M-IRR-13',
  'M-IRR-14',
};

Map<String, dynamic> _sampleJson(MathProblem problem) {
  final explanation = problem.explanation;
  final dual = DualPaneText.tryParse(explanation);
  return {
    'question': problem.question,
    'answer': problem.answer,
    'explanation': explanation,
    if (dual != null) ...{
      'explanationLeft': dual.left,
      'explanationRight': dual.right,
    },
  };
}

void main() {
  test('export level word payload json', () async {
    const recentOnly = bool.fromEnvironment('WORD_RECENT');
    final fetchers = <_Fetch>[
      (
        has: HighCalculusLimitTheoryPages.hasTheory,
        pages: HighCalculusLimitTheoryPages.pagesFor,
        title: HighCalculusLimitTheoryPages.headerTitle,
        section: '고등 미적분 · 극한',
      ),
      (
        has: HighCalculusContinuityTheoryPages.hasTheory,
        pages: HighCalculusContinuityTheoryPages.pagesFor,
        title: HighCalculusContinuityTheoryPages.headerTitle,
        section: '고등 미적분 · 연속',
      ),
      (
        has: HighCalculusDerivativeTheoryPages.hasTheory,
        pages: HighCalculusDerivativeTheoryPages.pagesFor,
        title: HighCalculusDerivativeTheoryPages.headerTitle,
        section: '고등 미적분 · 미분',
      ),
      (
        has: HighCalculusIntegralTheoryPages.hasTheory,
        pages: HighCalculusIntegralTheoryPages.pagesFor,
        title: HighCalculusIntegralTheoryPages.headerTitle,
        section: '고등 미적분 · 적분',
      ),
      (
        has: HighFunctionTheoryPages.hasTheory,
        pages: HighFunctionTheoryPages.pagesFor,
        title: HighFunctionTheoryPages.headerTitle,
        section: '고등 함수',
      ),
      (
        has: HighEquationTheoryPages.hasTheory,
        pages: HighEquationTheoryPages.pagesFor,
        title: HighEquationTheoryPages.headerTitle,
        section: '고등 방정식·부등식',
      ),
      (
        has: HighGeometryTheoryPages.hasTheory,
        pages: HighGeometryTheoryPages.pagesFor,
        title: HighGeometryTheoryPages.headerTitle,
        section: '고등 기하',
      ),
      (
        has: HighSequenceTheoryPages.hasTheory,
        pages: HighSequenceTheoryPages.pagesFor,
        title: HighSequenceTheoryPages.headerTitle,
        section: '고등 수열',
      ),
      (
        has: HighCommonMath2TheoryPages.hasTheory,
        pages: HighCommonMath2TheoryPages.pagesFor,
        title: HighCommonMath2TheoryPages.headerTitle,
        section: '고등 공통수학2',
      ),
      (
        has: HighComplexTheoryPages.hasTheory,
        pages: HighComplexTheoryPages.pagesFor,
        title: HighComplexTheoryPages.headerTitle,
        section: '고등 복소수',
      ),
      (
        has: HighMatrixTheoryPages.hasTheory,
        pages: HighMatrixTheoryPages.pagesFor,
        title: HighMatrixTheoryPages.headerTitle,
        section: '고등 행렬',
      ),
      (
        has: HighPermutationTheoryPages.hasTheory,
        pages: HighPermutationTheoryPages.pagesFor,
        title: HighPermutationTheoryPages.headerTitle,
        section: '고등 순열',
      ),
      (
        has: HighCombinationTheoryPages.hasTheory,
        pages: HighCombinationTheoryPages.pagesFor,
        title: HighCombinationTheoryPages.headerTitle,
        section: '고등 조합',
      ),
      (
        has: HighCountingProbabilityTheoryPages.hasTheory,
        pages: HighCountingProbabilityTheoryPages.pagesFor,
        title: HighCountingProbabilityTheoryPages.headerTitle,
        section: '고등 경우의 수·확률',
      ),
      (
        has: MiddleNumberTheoryPages.hasTheory,
        pages: MiddleNumberTheoryPages.pagesFor,
        title: MiddleNumberTheoryPages.headerTitle,
        section: '중등 수와 연산',
      ),
      (
        has: MiddleIrrationalTheoryPages.hasTheory,
        pages: MiddleIrrationalTheoryPages.pagesFor,
        title: MiddleIrrationalTheoryPages.headerTitle,
        section: '중등 수와 식 · 무리수',
      ),
      (
        has: MiddleEquationTheoryPages.hasTheory,
        pages: MiddleEquationTheoryPages.pagesFor,
        title: MiddleEquationTheoryPages.headerTitle,
        section: '중등 방정식·부등식',
      ),
      (
        has: MiddleFunctionTheoryPages.hasTheory,
        pages: MiddleFunctionTheoryPages.pagesFor,
        title: MiddleFunctionTheoryPages.headerTitle,
        section: '중등 함수',
      ),
      (
        has: MiddleGeometryTheoryPages.hasTheory,
        pages: MiddleGeometryTheoryPages.pagesFor,
        title: MiddleGeometryTheoryPages.headerTitle,
        section: '중등 도형',
      ),
      (
        has: MiddleStatisticsTheoryPages.hasTheory,
        pages: MiddleStatisticsTheoryPages.pagesFor,
        title: MiddleStatisticsTheoryPages.headerTitle,
        section: '중등 자료와 통계',
      ),
      (
        has: MiddleProbabilityTheoryPages.hasTheory,
        pages: MiddleProbabilityTheoryPages.pagesFor,
        title: MiddleProbabilityTheoryPages.headerTitle,
        section: '중등 경우의 수·확률',
      ),
    ];

    final gen = MathProblemGenerator();
    final levels = <Map<String, dynamic>>[];
    var theoryCount = 0;
    var problemOk = 0;
    var problemFail = 0;

    for (final level in allSkillLevels) {
      if (recentOnly && !_recentIds.contains(level.id)) continue;
      String? section;
      String? theoryTitle;
      final pagesOut = <Map<String, dynamic>>[];

      for (final f in fetchers) {
        if (!f.has(level.id)) continue;
        final pages = f.pages(level.id);
        if (pages.isEmpty) continue;
        section = f.section;
        theoryTitle = f.title(level.id);
        for (var i = 0; i < pages.length; i++) {
          final raw = pages[i];
          final dual = DualPaneText.tryParse(raw);
          if (raw.trim().startsWith('__DIAGRAM:')) {
            pagesOut.add({
              'index': i + 1,
              'type': 'diagram',
              'marker': raw.trim(),
            });
          } else if (dual != null) {
            pagesOut.add({
              'index': i + 1,
              'type': 'dual',
              'left': dual.left,
              'right': dual.right,
            });
          } else {
            pagesOut.add({
              'index': i + 1,
              'type': 'mono',
              'text': raw,
            });
          }
        }
        break;
      }
      if (pagesOut.isNotEmpty) theoryCount++;

      final samples = <Map<String, dynamic>>[];
      try {
        final problems = gen.generate(level.id, 3);
        for (final p in problems) {
          samples.add(_sampleJson(p));
        }
        if (samples.isNotEmpty) problemOk++;
      } catch (e) {
        problemFail++;
        samples.add({
          'question': '(예시 문제 생성 실패)',
          'answer': '',
          'explanation': '$e',
        });
      }

      final gradeKo = switch (level.gradeBand) {
        GradeBand.elementary => '초등',
        GradeBand.middle => '중등',
        GradeBand.high => '고등',
      };

      levels.add({
        'id': level.id,
        'titleKo': level.titleKo.replaceAll('\n', ' ').trim(),
        'titleEn': level.titleEn,
        'grade': gradeKo,
        'gradeBand': level.gradeBand.name,
        'category': level.category.name,
        'categoryKo': categoryLabelKo(level.category),
        'section': section ?? '$gradeKo · ${categoryLabelKo(level.category)}',
        'theoryTitle': theoryTitle,
        'levelNumber': level.levelNumber,
        'sGradeSeconds': level.effectiveSGradeSeconds,
        'gradeStepSeconds': level.effectiveGradeStepSeconds,
        'sGradeDefined': level.sGradeSeconds,
        'gradeStepDefined': level.gradeStepSeconds,
        'pages': pagesOut,
        'samples': samples,
      });
    }

    final payload = {
      'exportedAt': DateTime.now().toIso8601String(),
      'totalLevels': levels.length,
      'levelsWithTheory': theoryCount,
      'levelsWithProblems': problemOk,
      'problemGenFailures': problemFail,
      'levels': levels,
    };

    final out = File(
      recentOnly
          ? 'docs/math_operations/level_word_payload_recent.json'
          : 'docs/math_operations/level_word_payload.json',
    );
    out.parent.createSync(recursive: true);
    out.writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(payload),
    );
    print(
      'Wrote ${out.path} · levels=${levels.length} theory=$theoryCount '
      'problemsOk=$problemOk fail=$problemFail',
    );
    expect(levels, isNotEmpty);
  }, timeout: const Timeout(Duration(minutes: 15)));
}
