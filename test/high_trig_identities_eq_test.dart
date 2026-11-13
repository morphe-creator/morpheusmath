import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_question_repository.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('H-GEO-53 and H-GEO-54 exist in high geometry levels', () {
    final ids = highGeometrySkillLevels.map((l) => l.id).toSet();
    expect(ids.contains('H-GEO-53'), isTrue);
    expect(ids.contains('H-GEO-54'), isTrue);
    final l53 = highGeometrySkillLevels.firstWhere((l) => l.id == 'H-GEO-53');
    final l54 = highGeometrySkillLevels.firstWhere((l) => l.id == 'H-GEO-54');
    expect(l53.category, OperationCategory.trigonometry);
    expect(l54.category, OperationCategory.trigonometry);
    expect(l53.titleKo.contains('상호관계') || l53.titleKo.contains('특수각'), isTrue);
    expect(l54.titleKo.contains('방정식'), isTrue);
  });

  test('circle branch order: 05 → 53 → 06 … 21 → 54', () {
    final circle = highGeometrySkillTreeSections
        .firstWhere((s) => s.branch == GeometrySkillBranch.circle);
    final ids = circle.levelIds;
    final i05 = ids.indexOf('H-GEO-05');
    final i53 = ids.indexOf('H-GEO-53');
    final i06 = ids.indexOf('H-GEO-06');
    final i21 = ids.indexOf('H-GEO-21');
    final i54 = ids.indexOf('H-GEO-54');
    expect(i05, greaterThanOrEqualTo(0));
    expect(i53, greaterThan(i05));
    expect(i06, greaterThan(i53));
    expect(i54, greaterThan(i21));
    // 덧셈정리·배각·합성은 미적분으로 옮겼다.
    for (final id in ['H-GEO-67', 'H-GEO-68', 'H-GEO-69']) {
      expect(ids.contains(id), isFalse, reason: id);
    }
  });

  test('H-GEO-67~69 sit in 미적분 「삼각함수의 덧셈정리」, not 대수 삼각함수', () {
    final algebraIds = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.algebra,
    ).expand((l) => l.levelIds).toList();
    final calc = CurriculumProgressTree.lanesFor(CurriculumProgressTab.calculus);
    final lane = calc.firstWhere((l) => l.title == '삼각함수의 덧셈정리');
    expect(lane.levelIds, ['H-GEO-67', 'H-GEO-68', 'H-GEO-69']);
    for (final id in lane.levelIds) {
      expect(algebraIds.contains(id), isFalse, reason: id);
    }
    expect(highGeometryDisplayLevel('H-GEO-67'), isNull);
  });

  test('H-GEO-53/54 parametric pools generate MC problems', () {
    final gen = HighGeometryProblemGenerator();
    for (final id in ['H-GEO-53', 'H-GEO-54']) {
      final ps = gen.generate(id, 16);
      expect(ps.length, greaterThanOrEqualTo(12), reason: id);
      final qs = ps.map((p) => p.question).toSet();
      expect(qs.length, greaterThanOrEqualTo(8), reason: id);
      for (final p in ps) {
        final n = int.tryParse(p.answer);
        expect(n != null && n >= 1 && n <= 5, isTrue, reason: id);
        expect(p.explanation.length, greaterThan(10), reason: id);
      }
    }
  });

  test('H-GEO-53 curriculum keywords in generator problems', () {
    final gen = HighGeometryProblemGenerator();
    final bag = gen
        .generate('H-GEO-53', 24)
        .map((p) => '${p.question}\n${p.explanation}')
        .join();
    expect(
      bag.contains('sin²') || bag.contains('상호') || bag.contains('sin'),
      isTrue,
    );
    expect(bag.contains('특수각') || bag.contains('30') || bag.contains('π/'), isTrue);
    expect(bag.contains('사분면') || bag.contains('제2'), isTrue);
  });

  test('H-GEO-54 curriculum keywords in generator problems', () {
    final gen = HighGeometryProblemGenerator();
    final bag = gen
        .generate('H-GEO-54', 24)
        .map((p) => '${p.question}\n${p.explanation}')
        .join();
    expect(bag.contains('sin x') || bag.contains('방정식'), isTrue);
    expect(bag.contains('0 ≤') || bag.contains('2π') || bag.contains('해'), isTrue);
    expect(bag.contains('π/6') || bag.contains('π/4') || bag.contains('π/3'), isTrue);
  });

  test('MathProblemGenerator routes H-GEO-53/54', () {
    final gen = MathProblemGenerator();
    for (final id in ['H-GEO-53', 'H-GEO-54']) {
      final ps = gen.generate(id, 6);
      expect(ps.length, greaterThanOrEqualTo(4), reason: id);
    }
  });

  test('H-GEO-53/54 JSON banks load when assets available', () async {
    final repo = MiddleQuestionRepository();
    for (final id in ['H-GEO-53', 'H-GEO-54']) {
      final pool = await repo.loadProblems(id);
      // 에셋 로드 실패 시 빈 목록 가능 — 파라메트릭이 본 경로
      if (pool.isEmpty) continue;
      expect(pool.length, greaterThanOrEqualTo(16), reason: id);
      for (final p in pool) {
        final n = int.tryParse(p.answer);
        expect(n != null && n >= 1 && n <= 4, isTrue, reason: id);
      }
    }
  });
}
