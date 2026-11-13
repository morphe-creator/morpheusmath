import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';

void main() {
  final gen = MiddleGeometryProblemGenerator();

  test('M-GEO-03 generates enough distinct problems', () {
    final problems = gen.generate('M-GEO-03', 30);
    expect(problems.length, 30);
    final qs = problems.map((p) => p.question).toSet();
    expect(qs.length, greaterThanOrEqualTo(20));
  });

  test('M-GEO-03: no identity equations (same-length expressions)', () {
    final problems = gen.generate('M-GEO-03', 60);
    for (final p in problems) {
      final q = p.question;
      // twoSegments: "선분 AB의 길이는 A, 선분 CD의 길이는 B"
      final equal = RegExp(
        r'선분 AB의 길이는 (.+?), 선분 CD의 길이는 (.+?)이다',
      ).firstMatch(q);
      if (equal != null) {
        final e1 = equal.group(1)!.trim();
        final e2 = equal.group(2)!.trim();
        expect(e1, isNot(equals(e2)), reason: '항등식(동일 식): $q');
        // 계수 동일 여부: "Nx + c" 형태 파싱
        final c1 = _coefOfX(e1);
        final c2 = _coefOfX(e2);
        if (c1 != null && c2 != null) {
          expect(c1, isNot(equals(c2)), reason: 'x 계수 동일(항등식): $e1 = $e2\n$q');
        }
      }

      // ratio: AB : BC = m : n
      final ratio = RegExp(
        r'AB = (.+?), BC = (.+?), AB : BC = (\d+) : (\d+)',
      ).firstMatch(q);
      if (ratio != null) {
        final m = int.parse(ratio.group(3)!);
        final n = int.parse(ratio.group(4)!);
        final ca = _coefOfX(ratio.group(1)!);
        final cc = _coefOfX(ratio.group(2)!);
        if (ca != null && cc != null) {
          // n*ca ≠ m*cc 이어야 유일해
          expect(n * ca, isNot(equals(m * cc)), reason: '비 조건 항등식: $q');
        }
      }

      // collinear: AB + BC = AC
      final col = RegExp(r'AB = (\d+), BC = (.+?), AC = (.+?)\n').firstMatch(q);
      if (col != null) {
        final cb = _coefOfX(col.group(2)!);
        final cac = _coefOfX(col.group(3)!);
        if (cb != null && cac != null) {
          expect(cb, isNot(equals(cac)), reason: '일직선 항등식: $q');
        }
      }
    }
  });

  test('M-GEO-03: answer matches solved x and positive lengths', () {
    final problems = gen.generate('M-GEO-03', 40);
    for (final p in problems) {
      final x = int.parse(p.answer);
      expect(x, greaterThan(0));

      final equal = RegExp(
        r'선분 AB의 길이는 (.+?), 선분 CD의 길이는 (.+?)이다',
      ).firstMatch(p.question);
      if (equal != null) {
        final l1 = _evalLinear(equal.group(1)!, x);
        final l2 = _evalLinear(equal.group(2)!, x);
        expect(l1, isNotNull);
        expect(l2, isNotNull);
        expect(l1, equals(l2), reason: p.question);
        expect(l1!, greaterThan(0));
      }

      final ratio = RegExp(
        r'AB = (.+?), BC = (.+?), AB : BC = (\d+) : (\d+)',
      ).firstMatch(p.question);
      if (ratio != null) {
        final ab = _evalLinear(ratio.group(1)!, x)!;
        final bc = _evalLinear(ratio.group(2)!, x)!;
        final m = int.parse(ratio.group(3)!);
        final n = int.parse(ratio.group(4)!);
        expect(ab, greaterThan(0));
        expect(bc, greaterThan(0));
        expect(n * ab, equals(m * bc), reason: p.question);
      }

      final col = RegExp(
        r'AB = (\d+), BC = (.+?), AC = (.+?)\n',
      ).firstMatch(p.question);
      if (col != null) {
        final ab = int.parse(col.group(1)!);
        final bc = _evalLinear(col.group(2)!, x)!;
        final ac = _evalLinear(col.group(3)!, x)!;
        expect(ab + bc, equals(ac), reason: p.question);
        expect(bc, greaterThan(0));
        expect(ac, greaterThan(0));
      }
    }
  });
}

/// "3x + 2", "x − 1", "−x + 4", "2x" 등에서 x 계수
int? _coefOfX(String expr) {
  final e = expr.replaceAll(' ', '').replaceAll('−', '-');
  if (e == 'x' || e.startsWith('x+') || e.startsWith('x-')) return 1;
  if (e == '-x' || e.startsWith('-x+') || e.startsWith('-x-')) return -1;
  final m = RegExp(r'^(-?\d+)x').firstMatch(e);
  if (m != null) return int.parse(m.group(1)!);
  // 상수만이면 계수 0
  if (int.tryParse(e) != null) return 0;
  return null;
}

int? _evalLinear(String expr, int x) {
  final e = expr
      .replaceAll(' ', '')
      .replaceAll('−', '-')
      .replaceAll('–', '-')
      .replaceAll('—', '-');
  // ax+b, x+b, -x+b, ax, x, constant (음수 상수 포함)
  final m = RegExp(r'^(-?\d*)x([+-]\d+)?$').firstMatch(e);
  if (m != null) {
    final coefRaw = m.group(1)!;
    final coef = coefRaw.isEmpty
        ? 1
        : coefRaw == '-'
        ? -1
        : int.parse(coefRaw);
    final constRaw = m.group(2);
    final c = constRaw == null ? 0 : int.parse(constRaw);
    return coef * x + c;
  }
  return int.tryParse(e);
}
