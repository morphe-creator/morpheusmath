import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';

/// 점선면2와 유사: 양변 1차 계수가 같아 항등식·비유일해가 되는지 감사.
void main() {
  final geo = MiddleGeometryProblemGenerator();
  final eq = MiddleEquationGenerator();

  group('도형: 등각·거리 유형 항등식 배제', () {
    for (final id in ['M-GEO-03', 'M-GEO-04', 'M-GEO-06', 'M-GEO-07']) {
      test('$id generates enough problems without identity pairs', () {
        final problems = geo.generate(id, 40);
        expect(problems.length, 40, reason: id);
        for (final p in problems) {
          _assertNoIdentityLinearPair(p.question, id);
          expect(p.answer.trim(), isNotEmpty);
          // 수치 해면 양의 정수 x
          final x = int.tryParse(p.answer);
          if (x != null) {
            expect(x, greaterThan(0), reason: '${p.question} → ${p.answer}');
          }
        }
      });
    }
  });

  group('방정식: 양변 x항 유형은 유일해', () {
    test('M-EQ-03 never has equal x-coefficients', () {
      final problems = eq.generate('M-EQ-03', 50);
      expect(problems.length, 50);
      for (final p in problems) {
        // 일부 형식은 공백 포함 — 느슨 파싱
        final loose = RegExp(
          r'(-?\d*)x\s*([+\-−].*?)?\s*=\s*(-?\d*)x',
        ).firstMatch(p.question.replaceAll('−', '-'));
        expect(loose, isNotNull, reason: p.question);
        final c1 = _coef(loose!.group(1)!);
        final c2 = _coef(loose.group(3)!);
        expect(c1, isNot(equals(c2)), reason: '항등식 위험: ${p.question}');
        // 좌=우 동일 문자열 금지
        final parts = p.question.split('=');
        expect(parts.length, 2);
        expect(parts[0].trim(), isNot(equals(parts[1].trim())));
      }
    });

    test('M-INEQ-09 both sides keep distinct x coefficients', () {
      final problems = eq.generate('M-INEQ-09', 40);
      expect(problems.length, 40);
      for (final p in problems) {
        final firstLine = p.question.split('\n').first;
        final loose = RegExp(
          r'(-?\d*)x\s*[+\-]?\s*\d*\s*[><≥≤]\s*(-?\d*)x',
        ).firstMatch(firstLine.replaceAll('−', '-'));
        expect(loose, isNotNull, reason: firstLine);
        final c1 = _coef(loose!.group(1)!);
        final c2 = _coef(loose.group(2)!);
        expect(c1, isNot(equals(c2)), reason: firstLine);
        expect(c1! - c2!, greaterThan(0), reason: '양수 나눗셈 가정: $firstLine');
      }
    });

    test('M-EQ-14 4지선다에 특수해 보기가 있고 특수해 정답도 나온다', () {
      final problems = eq.generate('M-EQ-14', 20);
      expect(problems.length, 20);
      final chosen = <String>{};
      for (final p in problems) {
        expect(p.question, contains('해가 없다'));
        expect(p.question, contains('해가 무수히 많다'));
        final opts = <String>[];
        for (final line in p.question.split('\n')) {
          final m = RegExp(r'^(\d+)\.\s*(.+)$').firstMatch(line.trim());
          if (m != null) opts.add(m.group(2)!);
        }
        expect(opts, hasLength(4), reason: p.question);
        final idx = int.parse(p.answer.trim());
        expect(idx, inInclusiveRange(1, 4));
        chosen.add(opts[idx - 1]);
      }
      expect(
        chosen.any((a) => a == '해가 없다' || a.contains('무수히')),
        isTrue,
        reason: 'M-EQ-14 should teach special cases, got $chosen',
      );
    });
  });
}

int? _coef(String raw) {
  if (raw.isEmpty) return 1;
  if (raw == '-') return -1;
  return int.tryParse(raw);
}

/// 문제 문장에서 "Ax+B, Cx+D" 쌍을 찾아 계수 동일 여부 검사.
void _assertNoIdentityLinearPair(String question, String levelId) {
  // 각 식: (2x + 5)° 또는 2x + 5
  final angleExprs = RegExp(
    r'\(([^()]+)\)°',
  ).allMatches(question).map((m) => m.group(1)!.trim()).toList();
  if (angleExprs.length >= 2) {
    final c1 = _xCoefOf(angleExprs[0]);
    final c2 = _xCoefOf(angleExprs[1]);
    if (c1 != null && c2 != null) {
      // 합=180 유형은 계수가 같아도 유일해(합 고정) — 등각 유형만 배제
      final isSumType =
          question.contains('180') ||
          question.contains('평각') ||
          question.contains('동측');
      if (!isSumType) {
        expect(
          c1,
          isNot(equals(c2)),
          reason:
              '[$levelId] 등각 항등식: ${angleExprs[0]} / ${angleExprs[1]}\n$question',
        );
        expect(
          angleExprs[0],
          isNot(equals(angleExprs[1])),
          reason: '[$levelId] 동일 식: $question',
        );
      }
    }
  }

  // 선분 길이 두 식
  final segs = RegExp(r'길이는 (.+?), 선분 CD의 길이는 (.+?)이다').firstMatch(question);
  if (segs != null) {
    expect(segs.group(1)!.trim(), isNot(equals(segs.group(2)!.trim())));
    final c1 = _xCoefOf(segs.group(1)!);
    final c2 = _xCoefOf(segs.group(2)!);
    if (c1 != null && c2 != null) {
      expect(c1, isNot(equals(c2)), reason: question);
    }
  }
}

int? _xCoefOf(String expr) {
  final e = expr.replaceAll(' ', '').replaceAll('−', '-');
  if (e == 'x' || e.startsWith('x+') || e.startsWith('x-')) return 1;
  if (e == '-x' || e.startsWith('-x+') || e.startsWith('-x-')) return -1;
  final m = RegExp(r'^(-?\d+)x').firstMatch(e);
  if (m != null) return int.parse(m.group(1)!);
  if (int.tryParse(e) != null) return 0;
  return null;
}
