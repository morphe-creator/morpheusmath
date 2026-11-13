import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';

void main() {
  group('ParabolaDescriptor', () {
    test('x²+5x-6 꼭짓점·실근', () {
      const p = ParabolaDescriptor(
        index: 1,
        aNumerator: 1,
        aDenominator: 1,
        b: 5,
        c: -6,
      );
      expect(p.vertexX, closeTo(-2.5, 1e-9));
      expect(p.vertexY, closeTo(-12.25, 1e-9));
      final roots = p.realRoots();
      expect(roots.length, 2);
      expect(roots[0], closeTo(-6, 1e-9));
      expect(roots[1], closeTo(1, 1e-9));
    });

    test('D=0 중근', () {
      const p = ParabolaDescriptor(
        index: 1,
        aNumerator: 1,
        aDenominator: 1,
        b: -4,
        c: 4,
      );
      expect(p.realRoots(), [2.0]);
    });

    test('D<0 실근 없음', () {
      const p = ParabolaDescriptor(
        index: 1,
        aNumerator: 1,
        aDenominator: 1,
        b: 1,
        c: 1,
      );
      expect(p.realRoots(), isEmpty);
    });
  });

  group('functionGridExtentFor', () {
    test('x²+5x-6 은 기본 7 격자 밖으로 확장', () {
      const p = ParabolaDescriptor(
        index: 1,
        aNumerator: 1,
        aDenominator: 1,
        b: 5,
        c: -6,
        showVertex: true,
      );
      final extent = functionGridExtentFor(parabolas: [p]);
      // 꼭짓점 y≈-12.25 → 최소 13 이상
      expect(extent, greaterThanOrEqualTo(13));
      expect(extent, lessThanOrEqualTo(16));
      // 꼭짓점·실근이 격자 안
      expect(p.vertexY.abs(), lessThanOrEqualTo(extent.toDouble()));
      for (final r in p.realRoots()) {
        expect(r.abs(), lessThanOrEqualTo(extent.toDouble()));
      }
    });

    test('작은 포물선은 기본 범위 유지', () {
      const p = ParabolaDescriptor(
        index: 1,
        aNumerator: 1,
        aDenominator: 1,
        b: 0,
        c: 0,
      );
      final extent = functionGridExtentFor(parabolas: [p]);
      expect(extent, kFunctionGridMax);
    });
  });
}
