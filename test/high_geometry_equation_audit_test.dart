import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 점·선·면(H-GEO) 중 방정식·거리·원 교점 계산 정합성 검수.
/// 정수 답을 만들기 위해 잘못된 방정식을 심었는지 수학적으로 확인.
void main() {
  final g = HighGeometryProblemGenerator(random: Random(42));

  String mcText(MathProblem p) {
    final idx = int.tryParse(p.answer);
    if (idx == null) return p.answer;
    final opts = RegExp(r'^\d+\.\s+(.+)$', multiLine: true)
        .allMatches(p.question)
        .map((m) => m.group(1)!.trim())
        .toList();
    if (idx < 1 || idx > opts.length) return p.answer;
    return opts[idx - 1];
  }

  group('내분·외분·중점 응용 (일차방정식)', () {
    test('H-GEO-29 내분 응용 정답 검증', () {
      final ps = g.generate('H-GEO-29', 30);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        final ans = int.parse(p.answer);
        if (p.question.contains('A(2, k)') &&
            p.question.contains('1:2') &&
            p.question.contains('y좌표가 8')) {
          expect((2 * ans + 10) / 3, 8);
        }
        if (p.question.contains('A(a, 0)') &&
            p.question.contains('2:1') &&
            p.question.contains('x좌표가 4')) {
          expect((ans + 12) / 3, 4);
        }
        if (p.question.contains('1:1') && p.question.contains('y좌표가 5')) {
          expect((1 + ans) / 2, 5);
        }
        if (p.question.contains('A(3, k)') && p.question.contains('y좌표가 11')) {
          expect((2 * ans + 15) / 3, 11);
        }
        if (p.question.contains('B(a, 14)') && p.question.contains('x좌표가 6')) {
          expect((2 * ans) / 3, 6);
        }
        if (p.question.contains('B(7, b)') && p.question.contains('y좌표가 6')) {
          expect((8 + ans) / 3, 6);
        }
      }
    });

    test('H-GEO-31 외분 응용 정답 검증', () {
      final ps = g.generate('H-GEO-31', 20);
      for (final p in ps) {
        final ans = int.parse(p.answer);
        if (p.question.contains('3:1') &&
            p.question.contains('y좌표가 2') &&
            p.question.contains('A(2, k)')) {
          expect((12 - ans) / 2, 2);
        }
        if (p.question.contains('3:2') && p.question.contains('x좌표가 16')) {
          expect(30 - 2 * ans, 16);
        }
        if (p.question.contains('2:1') && p.question.contains('y좌표가 10')) {
          expect(8 - ans, 10);
        }
        if (p.question.contains('P의 x좌표가 8') && p.question.contains('2:1')) {
          expect(2 * ans, 8);
        }
        if (p.question.contains('A(1, 2)') &&
            p.question.contains('3:1') &&
            p.question.contains('x좌표는?')) {
          expect(ans, 10);
        }
      }
    });

    test('H-GEO-33 중점 응용 정답 검증', () {
      final ps = g.generate('H-GEO-33', 20);
      for (final p in ps) {
        final ans = int.parse(p.answer);
        if (p.question.contains('M(4, 5)') && p.question.contains('a+b')) {
          expect(ans, 10);
        }
        if (p.question.contains('A(-2, k)') && p.question.contains('y좌표가 5')) {
          expect((ans + 7) / 2, 5);
        }
        if (p.question.contains('A(a, -1)') && p.question.contains('x좌표가 2')) {
          expect((ans + 5) / 2, 2);
        }
        if (p.question.contains('y = 2x') && p.question.contains('a+b')) {
          expect(ans, 6);
        }
      }
    });
  });

  group('원·직선 (거리·교점·접선)', () {
    test('H-GEO-43 d vs r 라벨 = 실제 거리 비교', () {
      final ps = g.generate('H-GEO-43', 40);
      var checked = 0;
      for (final p in ps) {
        final sides = p.geometryExtras!.markedSides;
        if (sides.length < 6) continue;
        if (!p.question.contains('위치 관계')) continue;
        final cx = double.parse(sides[0]);
        final cy = double.parse(sides[1]);
        final r = double.parse(sides[2]);
        final la = double.parse(sides[3]);
        final lb = double.parse(sides[4]);
        final lc = double.parse(sides[5]);
        final d =
            (la * cx + lb * cy + lc).abs() / sqrt(la * la + lb * lb);
        final rel = p.geometryExtras!.labels.first;
        if (!const {'two', 'one', 'none'}.contains(rel)) continue;
        checked++;
        final actual = (d - r).abs() < 1e-6
            ? 'one'
            : (d < r ? 'two' : 'none');
        expect(rel, actual,
            reason:
                'd=$d r=$r | ${p.question.split('\n').first}');
      }
      expect(checked, greaterThan(10));
    });

    test('H-GEO-44 정답 교점이 원과 직선 위', () {
      final ps = g.generate('H-GEO-44', 30);
      var checked = 0;
      for (final p in ps) {
        final sides = p.geometryExtras!.markedSides;
        final cx = double.parse(sides[0]);
        final cy = double.parse(sides[1]);
        final r = double.parse(sides[2]);
        final la = double.parse(sides[3]);
        final lb = double.parse(sides[4]);
        final lc = double.parse(sides[5]);
        final ansText = mcText(p);
        // 교점 좌표만 (중점·개수 문항 제외)
        if (!ansText.contains('(')) continue;
        final pts = RegExp(r'\((-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)\)')
            .allMatches(ansText)
            .map((m) => (
                  double.parse(m.group(1)!),
                  double.parse(m.group(2)!),
                ))
            .toList();
        if (pts.isEmpty) continue;
        for (final (x, y) in pts) {
          checked++;
          // r 이 √n 이면 부동소수 오차 → 상대 허용
          final lhs = (x - cx) * (x - cx) + (y - cy) * (y - cy);
          expect(
            (lhs - r * r).abs(),
            lessThan(1e-2),
            reason: 'not on circle: ($x,$y) ${p.question.split('\n').first}',
          );
          expect(
            (la * x + lb * y + lc).abs(),
            lessThan(1e-6),
            reason: 'not on line: ($x,$y)',
          );
        }
      }
      expect(checked, greaterThan(5));
    });

    test('H-GEO-45 두 원 위치 라벨 = d vs r1,r2', () {
      final ps = g.generate('H-GEO-45', 25);
      for (final p in ps) {
        if (!p.question.contains('위치 관계')) continue;
        final s = p.geometryExtras!.markedSides;
        final c1x = double.parse(s[0]);
        final c1y = double.parse(s[1]);
        final r1 = double.parse(s[2]);
        final c2x = double.parse(s[3]);
        final c2y = double.parse(s[4]);
        final r2 = double.parse(s[5]);
        final d = sqrt(
          (c1x - c2x) * (c1x - c2x) + (c1y - c2y) * (c1y - c2y),
        );
        final rel = p.geometryExtras!.labels.first;
        final sum = r1 + r2;
        final diff = (r1 - r2).abs();
        const eps = 1e-6;

        String actual;
        if (d < eps) {
          actual = 'concentric';
        } else if ((d - sum).abs() < eps) {
          actual = 'ext';
        } else if ((d - diff).abs() < eps) {
          actual = 'int';
        } else if (d > sum) {
          actual = 'external';
        } else if (d < diff) {
          actual = 'internal';
        } else {
          actual = 'two';
        }

        final norm = switch (rel) {
          'outer_tangent' || 'ext' => 'ext',
          'inner_tangent' || 'int' => 'int',
          'external' || 'out' => 'external',
          'internal' || 'in' => 'internal',
          'two' || 'chord' => 'two',
          _ => rel,
        };

        expect(norm, actual,
            reason:
                'label=$rel d=$d r1=$r1 r2=$r2 | ${p.question.split('\n').first}');
      }
    });

    test('H-GEO-46 교점이 두 원 위 (중점·개수 문항 제외)', () {
      final ps = g.generate('H-GEO-46', 20);
      var checked = 0;
      for (final p in ps) {
        // 중점·개수·곱 등은 교점 좌표가 아님
        if (p.question.contains('중점') ||
            p.question.contains('개수') ||
            p.question.contains('곱') ||
            p.question.contains('공통 x') ||
            p.question.contains('y좌표는?')) {
          continue;
        }
        final s = p.geometryExtras!.markedSides;
        final c1x = double.parse(s[0]);
        final c1y = double.parse(s[1]);
        final r1 = double.parse(s[2]);
        final c2x = double.parse(s[3]);
        final c2y = double.parse(s[4]);
        final r2 = double.parse(s[5]);
        final ansText = mcText(p);
        final pts = RegExp(r'\((-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)\)')
            .allMatches(ansText)
            .map((m) => (
                  double.parse(m.group(1)!),
                  double.parse(m.group(2)!),
                ))
            .toList();
        for (final (x, y) in pts) {
          checked++;
          final d1 =
              (x - c1x) * (x - c1x) + (y - c1y) * (y - c1y);
          final d2 =
              (x - c2x) * (x - c2x) + (y - c2y) * (y - c2y);
          expect((d1 - r1 * r1).abs(), lessThan(1e-2),
              reason: '($x,$y) not on C1 | ${p.question.split('\n').first}');
          expect((d2 - r2 * r2).abs(), lessThan(1e-2),
              reason: '($x,$y) not on C2');
        }
      }
      expect(checked, greaterThan(3));
    });

    test('H-GEO-47 공통현 계수 = ①−② 가감 (비례)', () {
      final ps = g.generate('H-GEO-47', 20);
      var checked = 0;
      for (final p in ps) {
        if (!p.question.contains('방정식') &&
            !p.question.contains('공통현')) {
          continue;
        }
        // 개념 설명 문항 스킵
        if (p.question.contains('옳은 설명')) continue;
        final s = p.geometryExtras!.markedSides;
        if (s.length < 9) continue;
        final c1x = double.parse(s[0]);
        final c1y = double.parse(s[1]);
        final r1 = double.parse(s[2]);
        final c2x = double.parse(s[3]);
        final c2y = double.parse(s[4]);
        final r2 = double.parse(s[5]);
        final la = double.parse(s[6]);
        final lb = double.parse(s[7]);
        final lc = double.parse(s[8]);

        final d1 = -2 * c1x;
        final e1 = -2 * c1y;
        final f1 = c1x * c1x + c1y * c1y - r1 * r1;
        final d2 = -2 * c2x;
        final e2 = -2 * c2y;
        final f2 = c2x * c2x + c2y * c2y - r2 * r2;
        final a = d1 - d2;
        final b = e1 - e2;
        final c = f1 - f2;

        // 비례: |u×v| / (|u||v|) 작으면 평행
        final cross1 = a * lb - b * la;
        final cross2 = a * lc - c * la;
        final cross3 = b * lc - c * lb;
        final scale = sqrt(a * a + b * b + c * c) *
                sqrt(la * la + lb * lb + lc * lc) +
            1e-9;
        checked++;
        expect(
          (cross1.abs() + cross2.abs() + cross3.abs()) / scale,
          lessThan(1e-3),
          reason:
              'diagram=($la,$lb,$lc) from circles=($a,$b,$c) | '
              '${p.question.split('\n').first}',
        );
      }
      expect(checked, greaterThan(5));
    });

    test('H-GEO-48 접선 도형 d=r', () {
      final ps = g.generate('H-GEO-48', 25);
      for (final p in ps) {
        final s = p.geometryExtras!.markedSides;
        final cx = double.parse(s[0]);
        final cy = double.parse(s[1]);
        final r = double.parse(s[2]);
        final la = double.parse(s[3]);
        final lb = double.parse(s[4]);
        final lc = double.parse(s[5]);
        final d =
            (la * cx + lb * cy + lc).abs() / sqrt(la * la + lb * lb);
        expect(
          (d - r).abs(),
          lessThan(1e-3),
          reason: 'd=$d r=$r | ${p.question.split('\n').first}',
        );
      }
    });
  });

  group('원 표준·조건 (완전제곱)', () {
    test('H-GEO-41 전개형 완전제곱 — 중심·r 일치', () {
      final ps = g.generate('H-GEO-41', 20);
      for (final p in ps) {
        final s = p.geometryExtras!.markedSides;
        // [cx, cy, r]
        expect(s.length, greaterThanOrEqualTo(3));
        final cx = double.parse(s[0]);
        final cy = double.parse(s[1]);
        final r = double.parse(s[2]);
        expect(r, greaterThan(0));
        // answer is MC — 중심 or r in options
        final ans = mcText(p);
        // if answer looks like center
        final m = RegExp(r'\((-?\d+),\s*(-?\d+)\)').firstMatch(ans);
        if (m != null) {
          expect(double.parse(m.group(1)!), cx);
          expect(double.parse(m.group(2)!), cy);
        }
      }
    });

    test('H-GEO-39~42 생성·MC 인덱스', () {
      for (final id in ['H-GEO-39', 'H-GEO-40', 'H-GEO-41', 'H-GEO-42']) {
        final ps = g.generate(id, 10);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          final idx = int.tryParse(p.answer);
          expect(idx, inInclusiveRange(1, 4), reason: id);
          expect(p.explanation, isNotEmpty);
        }
      }
    });
  });
}
