import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_general_angle_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';

void main() {
  group('H-GEO-61~65 일반각 레벨·트리', () {
    test('levels exist with expected titles', () {
      final byId = {for (final l in highGeometrySkillLevels) l.id: l};
      expect(byId['H-GEO-61']!.titleKo.contains('일반각'), isTrue);
      expect(byId['H-GEO-62']!.titleKo.contains('사분면'), isTrue);
      expect(byId['H-GEO-63']!.titleKo.contains('사분면'), isTrue);
      expect(byId['H-GEO-64']!.titleKo.contains('다른 각'), isTrue);
      expect(byId['H-GEO-65']!.titleKo.contains('nθ') ||
          byId['H-GEO-65']!.titleKo.contains('θ'), isTrue);
    });

    test('skill tree: 61~65 after 호도법, before 호의 길이', () {
      final circle = highGeometrySkillTreeSections
          .firstWhere((s) => s.levelIds.contains('H-GEO-01'))
          .levelIds;
      final i01 = circle.indexOf('H-GEO-01');
      final i61 = circle.indexOf('H-GEO-61');
      final i64 = circle.indexOf('H-GEO-64');
      final i65 = circle.indexOf('H-GEO-65');
      final i02 = circle.indexOf('H-GEO-02');
      expect(i61, greaterThan(i01));
      expect(i65, greaterThan(i64));
      expect(i02, greaterThan(i65));
    });
  });

  group('개념 페이지', () {
    for (final id in [
      'H-GEO-61',
      'H-GEO-62',
      'H-GEO-63',
      'H-GEO-64',
      'H-GEO-65',
    ]) {
      test('$id has theory with diagram marker', () {
        expect(HighGeneralAngleTheoryPages.hasTheory(id), isTrue);
        final pages = HighGeneralAngleTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(4));
        expect(pages.any((p) => p.startsWith('__DIAGRAM:ga_')), isTrue);
      });
    }

    test('H-GEO-65 theory covers coterminal, line, symmetry, range steps', () {
      final text = HighGeneralAngleTheoryPages.pagesFor('H-GEO-65').join('\n');
      expect(text.contains('동경'), isTrue);
      expect(text.contains('같은 직선') || text.contains('일직선'), isTrue);
      expect(text.contains('x축'), isTrue);
      expect(text.contains('범위'), isTrue);
      expect(text.contains('(n−1)') || text.contains('(n-1)'), isTrue);
      expect(text.contains('360'), isTrue);
      expect(text.contains('180'), isTrue);
      // 단계적 설명
      expect(text.contains('Step') || text.contains('단계'), isTrue);
    });
  });

  group('개념→문제 적용 검토', () {
    final highGen = HighGeometryProblemGenerator(random: null);

    test('61 theory formula appears in problem stems/explanations', () {
      final theory = HighGeneralAngleTheoryPages.pagesFor('H-GEO-61').join();
      final ps = highGen.generate('H-GEO-61', 40);
      final bank = ps.map((p) => '${p.question}\n${p.explanation}').join();
      expect(theory.contains('360'), isTrue);
      expect(bank.contains('360'), isTrue);
      expect(bank.contains('α') || bank.contains('동경'), isTrue);
    });

    test('62 quadrant labels appear in answers', () {
      final ps = highGen.generate('H-GEO-62', 40);
      final bank = ps.map((p) => p.question + p.explanation).join();
      expect(bank.contains('사분면') || bank.contains('축'), isTrue);
    });

    test('63 general-angle case split in pool', () {
      final theory = HighGeneralAngleTheoryPages.pagesFor('H-GEO-63').join();
      final ps = highGen.generate('H-GEO-63', 20);
      final bank = ps.map((p) => p.question + p.explanation).join();
      expect(theory.contains('짝') || theory.contains('홀'), isTrue);
      expect(bank.contains('제1') || bank.contains('제2'), isTrue);
    });

    test('64 coterminal find-other relations', () {
      final theory = HighGeneralAngleTheoryPages.pagesFor('H-GEO-64').join();
      final ps = highGen.generate('H-GEO-64', 30);
      final bank = ps.map((p) => p.question).join();
      expect(theory.contains('동경'), isTrue);
      expect(bank.contains('동경') || bank.contains('°'), isTrue);
    });

    test('65 theory formulas wired into problem types', () {
      final theory = HighGeneralAngleTheoryPages.pagesFor('H-GEO-65').join();
      final ps = highGen.generate('H-GEO-65', 50);
      final bank = ps.map((p) => '${p.question}\n${p.explanation}').join();
      // 개념의 네 조건
      expect(theory.contains('(n−1)θ = 360') || theory.contains('360°·k'), isTrue);
      expect(theory.contains('180'), isTrue);
      expect(theory.contains('x축'), isTrue);
      // 문제에 동일 조건 반영
      expect(bank.contains('동경'), isTrue);
      expect(bank.contains('같은 직선') || bank.contains('직선'), isTrue);
      expect(bank.contains('x축') || bank.contains('대칭'), isTrue);
      expect(bank.contains('0°') && bank.contains('360'), isTrue);
      // 단계 풀이 흔적
      expect(bank.contains('①') || bank.contains('단계') || bank.contains('→'), isTrue);
    });
  });

  group('생성기', () {
    final highGen = HighGeometryProblemGenerator(random: null);
    final mathGen = MathProblemGenerator();

    for (final id in [
      'H-GEO-61',
      'H-GEO-62',
      'H-GEO-63',
      'H-GEO-64',
      'H-GEO-65',
    ]) {
      test('$id generates MC with generalAngle diagram', () {
        final ps = highGen.generate(id, 20);
        expect(ps.length, 20);
        for (final p in ps) {
          expect(p.answer, isNotEmpty);
          final idx = int.tryParse(p.answer);
          expect(idx, isNotNull);
          expect(idx! >= 1 && idx <= 4, isTrue);
          expect(p.question.contains('\n1.'), isTrue);
        }
        final withGa = ps.where(
          (p) => p.geometryExtras?.kind == GeometryDiagramKind.generalAngle,
        );
        expect(withGa.length, greaterThan(10));
      });

      test('MathProblemGenerator routes $id', () {
        final ps = mathGen.generate(id, 5);
        expect(ps, isNotEmpty);
        expect(ps.length, 5);
      });
    }

    test('H-GEO-61 660° style answers include 300° form', () {
      final ps = highGen.generate('H-GEO-61', 80);
      final joined = ps.map((p) => '${p.question}\n${p.explanation}').join('\n');
      expect(joined.contains('660'), isTrue);
      expect(joined.contains('300'), isTrue);
    });

    test('H-GEO-65 includes nθ coterminal and symmetry items', () {
      final ps = highGen.generate('H-GEO-65', 40);
      final q = ps.map((p) => p.question + p.explanation).join('\n');
      expect(q.contains('2θ') || q.contains('3θ') || q.contains('nθ'), isTrue);
      expect(q.contains('대칭') || q.contains('직선'), isTrue);
    });
  });
}
