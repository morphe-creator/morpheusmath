import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

void main() {
  test('H-GEO-12~17 titles follow cos transform curriculum', () {
    final byId = {for (final l in highGeometrySkillLevels) l.id: l};
    expect(byId['H-GEO-12']!.titleKo.contains('cos x'), isTrue);
    expect(
      byId['H-GEO-13']!.titleKo.contains('진폭') ||
          byId['H-GEO-13']!.titleKo.contains('a cos'),
      isTrue,
    );
    expect(
      byId['H-GEO-14']!.titleKo.contains('주기') ||
          byId['H-GEO-14']!.titleKo.contains('ax'),
      isTrue,
    );
    expect(
      byId['H-GEO-15']!.titleKo.contains('이동') ||
          byId['H-GEO-15']!.titleKo.contains('p'),
      isTrue,
    );
    expect(
      byId['H-GEO-16']!.titleKo.contains('q') ||
          byId['H-GEO-16']!.titleKo.contains('이동'),
      isTrue,
    );
    expect(
      byId['H-GEO-17']!.titleKo.contains('종합') ||
          byId['H-GEO-17']!.titleKo.contains('a cos'),
      isTrue,
    );
  });

  test('H-GEO-12~17 generate graph-to-equation problems with trigcos', () {
    final gen = HighGeometryProblemGenerator();
    for (var n = 12; n <= 17; n++) {
      final id = 'H-GEO-${n.toString().padLeft(2, '0')}';
      final ps = gen.generate(id, 12);
      expect(ps.length, greaterThanOrEqualTo(4), reason: id);
      final withGraph = ps.where(
        (p) => p.geometryExtras?.kind == GeometryDiagramKind.trigSinGraph,
      );
      expect(withGraph.length, greaterThanOrEqualTo(2), reason: id);
      final cosMarked = withGraph.where(
        (p) => p.geometryExtras!.markedSides.isNotEmpty &&
            p.geometryExtras!.markedSides.first == 'trigcos',
      );
      expect(cosMarked.length, greaterThanOrEqualTo(1), reason: id);
      final bag = ps.map((p) => '${p.question}\n${p.explanation}').join();
      expect(bag.contains('cos') || bag.contains('Cos'), isTrue, reason: id);
      for (final p in ps) {
        final ans = int.tryParse(p.answer);
        expect(ans != null && ans >= 1 && ans <= 5, isTrue, reason: id);
        expect(p.explanation.length, greaterThan(10), reason: id);
      }
    }
  });

  test('MathProblemGenerator routes H-GEO-12~17', () {
    final gen = MathProblemGenerator();
    for (var n = 12; n <= 17; n++) {
      final id = 'H-GEO-${n.toString().padLeft(2, '0')}';
      expect(gen.generate(id, 4).length, greaterThanOrEqualTo(4), reason: id);
    }
  });
}
