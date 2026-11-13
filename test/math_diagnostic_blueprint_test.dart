import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_blueprint.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scope.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

import 'math_diagnostic_test_helpers.dart';

void main() {
  List<MathDiagnosticCandidate> buildPool() {
    final levels = <SkillLevelDefinition>[];
    final lanes = <MathDiagnosticLane>[];

    void addLane({
      required CurriculumProgressTab tab,
      required MathSkillTab skillTab,
      required String title,
      required OperationCategory category,
      required String prefix,
      required int count,
    }) {
      final ids = [for (var i = 1; i <= count; i++) '$prefix-$i'];
      for (final id in ids) {
        levels.add(
          diagLevel(
            id: id,
            category: category,
            tab: skillTab,
            band: tab == CurriculumProgressTab.elementary
                ? GradeBand.elementary
                : GradeBand.middle,
          ),
        );
      }
      lanes.add(MathDiagnosticLane(tab: tab, title: title, levelIds: ids));
    }

    addLane(
      tab: CurriculumProgressTab.elementary,
      skillTab: MathSkillTab.numbersAndExpressions,
      title: '덧셈',
      category: OperationCategory.addition,
      prefix: 'E-ADD',
      count: 6,
    );
    addLane(
      tab: CurriculumProgressTab.middle1Term1,
      skillTab: MathSkillTab.numbersAndExpressions,
      title: '식',
      category: OperationCategory.factorization,
      prefix: 'M-EXP',
      count: 6,
    );
    addLane(
      tab: CurriculumProgressTab.middle1Term1,
      skillTab: MathSkillTab.equations,
      title: '방정식',
      category: OperationCategory.basicEquation,
      prefix: 'M-EQ',
      count: 6,
    );
    addLane(
      tab: CurriculumProgressTab.middle1Term2,
      skillTab: MathSkillTab.functions,
      title: '함수',
      category: OperationCategory.linearFunction,
      prefix: 'M-FN',
      count: 6,
    );
    addLane(
      tab: CurriculumProgressTab.middle1Term2,
      skillTab: MathSkillTab.geometry,
      title: '도형',
      category: OperationCategory.triangleSimilarity,
      prefix: 'M-GEO',
      count: 6,
    );

    return collectDiagnosticCandidates(
      levels: levels,
      lanes: lanes,
      target: MathDiagnosticTarget.m2,
    );
  }

  test('같은 시드면 같은 블루프린트가 나오고 속도 블록이 맨 앞이다', () {
    final pool = buildPool();
    final a = buildDiagnosticBlueprint(
      candidates: pool,
      target: MathDiagnosticTarget.m2,
      questionCount: 30,
      seed: 42,
    );
    final b = buildDiagnosticBlueprint(
      candidates: pool,
      target: MathDiagnosticTarget.m2,
      questionCount: 30,
      random: Random(42),
    );
    expect(a.items.map((e) => '${e.levelId}:${e.speedBlock}'),
        b.items.map((e) => '${e.levelId}:${e.speedBlock}'));
    expect(a.questionCount, 30);
    expect(a.capped, isFalse);
    expect(a.items.take(6).every((e) => e.speedBlock), isTrue);
    expect(a.items.skip(6).any((e) => e.speedBlock), isFalse);
    expect(a.items.take(6).every((e) => e.candidate.speedEligible), isTrue);
  });

  test('이해 문항은 축 개수 차이가 1 이하이고, 후보가 충분하면 단원을 중복하지 않는다', () {
    final built = buildDiagnosticBlueprint(
      candidates: buildPool(),
      target: MathDiagnosticTarget.m2,
      questionCount: 20,
      seed: 7,
    );
    final understand = built.items.where((e) => !e.speedBlock).toList();
    final counts = <MathDiagnosticAxis, int>{};
    for (final item in understand) {
      counts[item.axis] = (counts[item.axis] ?? 0) + 1;
    }
    final values = counts.values.toList()..sort();
    expect(values.last - values.first, lessThanOrEqualTo(1));
    expect(built.items.map((e) => e.levelId).toSet().length, built.items.length);
  });

  test('풀이 적으면 있는 만큼만 내고 capped 표시를 한다', () {
    final one = collectDiagnosticCandidates(
      levels: [
        diagLevel(id: 'E-ADD-01', category: OperationCategory.addition),
      ],
      lanes: [
        const MathDiagnosticLane(
          tab: CurriculumProgressTab.elementary,
          title: '덧셈',
          levelIds: ['E-ADD-01'],
        ),
      ],
      target: MathDiagnosticTarget.m1,
    );
    final built = buildDiagnosticBlueprint(
      candidates: one,
      target: MathDiagnosticTarget.m1,
      questionCount: 20,
      seed: 1,
    );
    expect(built.items, isNotEmpty);
    expect(built.capped, isTrue);
    expect(built.items.length, lessThan(20));
  });
}
