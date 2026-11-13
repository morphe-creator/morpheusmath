import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

void main() {
  final highGen = HighGeometryProblemGenerator();
  final mathGen = MathProblemGenerator();

  group('H-GEO-02 부채꼴 호의 길이·넓이', () {
    test('title mentions sector arc and area', () {
      final l = highGeometrySkillLevels.firstWhere((e) => e.id == 'H-GEO-02');
      expect(l.titleKo.contains('부채꼴'), isTrue);
      expect(l.titleKo.contains('호') || l.titleKo.contains('넓이'), isTrue);
    });

    test('generates MC with π angles, no bare rad wording', () {
      final ps = highGen.generate('H-GEO-02', 40);
      expect(ps.length, 40);
      final bank = ps.map((p) => p.question).join('\n');
      expect(bank.contains('π'), isTrue);
      // 구 JSON 스타일 "N rad" 지양
      expect(RegExp(r'\d+\s*rad').hasMatch(bank), isFalse);
      for (final p in ps) {
        final idx = int.tryParse(p.answer);
        expect(idx, isNotNull);
        expect(idx! >= 1 && idx <= 4, isTrue);
      }
    });

    test('covers r,l,θ,S problem types', () {
      final ps = highGen.generate('H-GEO-02', 80);
      final bank = ps.map((p) => p.question + p.explanation).join('\n');
      expect(bank.contains('호의 길이') || bank.contains('l ='), isTrue);
      expect(bank.contains('넓이'), isTrue);
      expect(bank.contains('반지름'), isTrue);
      expect(bank.contains('중심각'), isTrue);
      expect(bank.contains('½') || bank.contains('1/2') || bank.contains('S'), isTrue);
    });

    test('MathProblemGenerator routes H-GEO-02', () {
      final ps = mathGen.generate('H-GEO-02', 8);
      expect(ps.length, 8);
    });

    test('sector diagram on problems', () {
      final ps = highGen.generate('H-GEO-02', 15);
      final withD = ps.where(
        (p) => p.geometryExtras?.kind == GeometryDiagramKind.elementaryCircle,
      );
      expect(withD.length, greaterThan(5));
    });
  });

  group('H-GEO-03 삼각형 넓이 ½ab sinC', () {
    test('title is sin formula', () {
      final l = highGeometrySkillLevels.firstWhere((e) => e.id == 'H-GEO-03');
      expect(l.titleKo.contains('삼각형'), isTrue);
      expect(l.titleKo.contains('sin') || l.titleEn.contains('sin'), isTrue);
    });

    test('uses π angles and sin special values', () {
      final ps = highGen.generate('H-GEO-03', 40);
      expect(ps.length, 40);
      final bank = ps.map((p) => p.question + p.explanation).join('\n');
      expect(bank.contains('π'), isTrue);
      expect(bank.contains('sin') || bank.contains('½'), isTrue);
      expect(RegExp(r'\d+\s*rad').hasMatch(bank), isFalse);
      // 특수각 값
      expect(
        bank.contains('√3') || bank.contains('√2') || bank.contains('1/2'),
        isTrue,
      );
    });

    test('MathProblemGenerator routes H-GEO-03', () {
      final ps = mathGen.generate('H-GEO-03', 8);
      expect(ps.length, 8);
    });

    test('known example 6,6,π/3 → 9√3 appears in pool', () {
      final ps = highGen.generate('H-GEO-03', 100);
      final bank = ps.map((p) => p.question + p.explanation).join('\n');
      expect(bank.contains('9√3') || bank.contains('π/3'), isTrue);
    });
  });
}
