import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

void main() {
  test('H-GEO-06~11 titles follow sin transform curriculum', () {
    final byId = {for (final l in highGeometrySkillLevels) l.id: l};
    expect(byId['H-GEO-06']!.titleKo.contains('sin x'), isTrue);
    expect(byId['H-GEO-07']!.titleKo.contains('진폭') || byId['H-GEO-07']!.titleKo.contains('a sin'), isTrue);
    expect(byId['H-GEO-08']!.titleKo.contains('주기') || byId['H-GEO-08']!.titleKo.contains('ax'), isTrue);
    expect(byId['H-GEO-09']!.titleKo.contains('이동') || byId['H-GEO-09']!.titleKo.contains('p'), isTrue);
    expect(byId['H-GEO-10']!.titleKo.contains('q') || byId['H-GEO-10']!.titleKo.contains('이동'), isTrue);
    expect(byId['H-GEO-11']!.titleKo.contains('종합') || byId['H-GEO-11']!.titleKo.contains('a sin'), isTrue);
  });

  test('H-GEO-06~11 generate graph-to-equation problems with trigSinGraph', () {
    final gen = HighGeometryProblemGenerator();
    for (var n = 6; n <= 11; n++) {
      final id = 'H-GEO-${n.toString().padLeft(2, '0')}';
      final ps = gen.generate(id, 12);
      expect(ps.length, greaterThanOrEqualTo(4), reason: id);
      final withGraph = ps.where((p) =>
          p.geometryExtras?.kind == GeometryDiagramKind.trigSinGraph);
      expect(withGraph.length, greaterThanOrEqualTo(2), reason: id);
      final bag = ps.map((p) => p.question).join();
      expect(
        bag.contains('해당하는 식') ||
            bag.contains('그래프') ||
            bag.contains('주기') ||
            bag.contains('진폭'),
        isTrue,
        reason: id,
      );
      for (final p in ps) {
        final ans = int.tryParse(p.answer);
        expect(ans != null && ans >= 1 && ans <= 5, isTrue, reason: id);
        expect(p.explanation.length, greaterThan(10), reason: id);
      }
    }
  });

  test('MathProblemGenerator routes H-GEO-06~11', () {
    final gen = MathProblemGenerator();
    for (var n = 6; n <= 11; n++) {
      final id = 'H-GEO-${n.toString().padLeft(2, '0')}';
      expect(gen.generate(id, 4).length, greaterThanOrEqualTo(4), reason: id);
    }
  });

  test('trigsin extras encode a,b,p,q', () {
    final gen = HighGeometryProblemGenerator();
    final ps = gen.generate('H-GEO-11', 20);
    final g = ps
        .map((p) => p.geometryExtras)
        .whereType<GeometryDiagramExtras>()
        .where((e) => e.kind == GeometryDiagramKind.trigSinGraph)
        .first;
    expect(g.markedSides.first, 'trigsin');
    expect(g.markedSides.length, greaterThanOrEqualTo(5));
    expect(g.labels, isNotEmpty);
  });
}
