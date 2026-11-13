// ignore_for_file: avoid_print
/// 전체 개념정리 페이지를 JSON으로 덤프합니다.
/// 실행: dart run tool/export_all_theory_json.dart
import 'dart:convert';
import 'dart:io';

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
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

typedef TheoryFetch = ({
  bool Function(String id) has,
  List<String> Function(String id) pages,
  String Function(String id) title,
  String section,
});

void main() {
  final fetchers = <TheoryFetch>[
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
      section: '고등 공통수학2 (집합·명제 등)',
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
    (
      has: MiddleIrrationalTheoryPages.hasTheory,
      pages: MiddleIrrationalTheoryPages.pagesFor,
      title: MiddleIrrationalTheoryPages.headerTitle,
      section: '중등 수와 식 · 무리수',
    ),
  ];

  // Candidate IDs: all skill levels + dense scan for known prefixes
  final candidates = <String>{
    for (final l in allSkillLevels) l.id,
  };
  // Dense fill for ranges that might miss from skill list
  void addRange(String prefix, int a, int b) {
    for (var i = a; i <= b; i++) {
      candidates.add('$prefix-${i.toString().padLeft(2, '0')}');
    }
  }

  addRange('H-LIM', 1, 20);
  addRange('H-CONT', 1, 15);
  addRange('H-DER', 1, 20);
  addRange('H-INT', 1, 15);
  addRange('H-FN', 1, 40);
  addRange('H-EQ', 1, 30);
  addRange('H-GEO', 1, 80);
  addRange('H-CPX', 1, 20);
  addRange('H-MAT', 1, 15);
  addRange('H-POLY', 1, 31);
  addRange('H-PE', 1, 20);
  addRange('H-CB', 1, 20);
  addRange('H-PR', 1, 20);
  addRange('H-SET', 1, 20);
  addRange('H-PROP', 1, 20);
  addRange('SEQ', 1, 40);
  addRange('M-ADD', 1, 15);
  addRange('M-SUB', 1, 15);
  addRange('M-MUL', 1, 15);
  addRange('M-DIV', 1, 15);
  addRange('M-EXP', 1, 15);
  addRange('M-POLY', 1, 25);
  addRange('M-DIVM', 1, 30);
  addRange('M-EQ', 1, 30);
  addRange('M-INEQ', 1, 20);
  addRange('M-FN', 1, 40);
  addRange('M-GEO', 1, 65);
  addRange('M-PR', 1, 20);
  addRange('M-ST', 1, 20);
  addRange('M-IRR', 1, 15);
  addRange('M-MONO', 1, 15);

  final bySection = <String, List<Map<String, dynamic>>>{};
  var totalLevels = 0;
  var totalPages = 0;

  for (final id in candidates.toList()..sort()) {
    for (final f in fetchers) {
      if (!f.has(id)) continue;
      final pages = f.pages(id);
      if (pages.isEmpty) continue;
      final parsed = <Map<String, dynamic>>[];
      for (var i = 0; i < pages.length; i++) {
        final raw = pages[i];
        final dual = DualPaneText.tryParse(raw);
        if (raw.trim().startsWith('__DIAGRAM:')) {
          parsed.add({
            'index': i + 1,
            'type': 'diagram',
            'marker': raw.trim(),
          });
        } else if (dual != null) {
          parsed.add({
            'index': i + 1,
            'type': 'dual',
            'left': dual.left,
            'right': dual.right,
          });
        } else {
          parsed.add({
            'index': i + 1,
            'type': 'mono',
            'text': raw,
          });
        }
      }
      SkillLevelDefinition? level;
      try {
        level = allSkillLevels.cast<SkillLevelDefinition?>().firstWhere(
              (l) => l!.id == id,
              orElse: () => null,
            );
      } catch (_) {
        level = null;
      }
      final entry = {
        'id': id,
        'title': f.title(id),
        'section': f.section,
        'grade': level?.gradeBand.name ?? _guessGrade(id),
        'titleKo': level?.titleKo,
        'pageCount': pages.length,
        'pages': parsed,
      };
      bySection.putIfAbsent(f.section, () => []).add(entry);
      totalLevels++;
      totalPages += pages.length;
      break; // first matching fetcher
    }
  }

  // Sort each section by id
  for (final list in bySection.values) {
    list.sort((a, b) => (a['id'] as String).compareTo(b['id'] as String));
  }

  final out = {
    'exportedAt': DateTime.now().toIso8601String(),
    'totalLevels': totalLevels,
    'totalPages': totalPages,
    'sections': bySection.keys.toList(),
    'bySection': bySection,
  };

  final path = 'docs/all_theory_export.json';
  File(path).writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(out),
  );
  print('Wrote $path');
  print('levels=$totalLevels pages=$totalPages sections=${bySection.length}');
  for (final s in bySection.keys) {
    print('  $s: ${bySection[s]!.length}');
  }
}

String _guessGrade(String id) {
  if (id.startsWith('E-') || id.startsWith('add_')) return GradeBand.elementary.name;
  if (id.startsWith('M-')) return GradeBand.middle.name;
  if (id.startsWith('H-') || id.startsWith('SEQ-')) return GradeBand.high.name;
  return 'unknown';
}
