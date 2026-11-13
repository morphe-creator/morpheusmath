import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/path_finding_problem.dart';

void main() {
  group('경로 파서', () {
    test('직선·곡선 2구간 → abc 도식', () {
      final d = parsePathFindingQuestion(
        'A→B 직선2·곡선1, B→C 직선1·곡선2일 때 A→C 경우의 수는?',
      );
      expect(d, isNotNull);
      expect(d!.layout, PathFindingLayout.abc);
      expect(d.segments.length, 2);
      expect(d.segments[0].total, 3);
      expect(d.segments[1].total, 3);
    });

    test('A→B n가지 형식도 도식화', () {
      final d = parsePathFindingQuestion(
        'A→B 3가지, B→C 4가지일 때 A→C 경우의 수는?',
      );
      expect(d, isNotNull);
      expect(d!.segments[0].straight, 3);
      expect(d.segments[1].straight, 4);
    });

    test('왕복 4구간 레이아웃', () {
      final d = parsePathFindingQuestion(
        'A→B 2가지, B→C 3가지, C→B 3가지, B→A 2가지일 때 A→B→C→B→A',
      );
      expect(d, isNotNull);
      expect(d!.layout, PathFindingLayout.roundTrip);
      expect(d.segments.length, 4);
    });
  });

  group('H-PR 합·곱 생성기', () {
    final gen = HighCountingProblemGenerator(random: Random(42));

    for (final id in ['H-PR-01', 'H-PR-02', 'H-PR-03', 'H-PR-04', 'H-PR-05']) {
      test('$id: 비어 있지 않음', () {
        final ps = gen.generate(id, 12);
        expect(ps.length, 12);
        for (final p in ps) {
          expect(p.question.trim(), isNotEmpty);
          expect(p.answer.trim(), isNotEmpty);
          expect(p.explanation.trim(), isNotEmpty);
        }
      });
    }

    test('왕복 문제: B→C 와 C→B 가짓수 대칭 (H-PR-04·05)', () {
      final gen2 = HighCountingProblemGenerator();
      var roundTripCount = 0;
      for (final id in ['H-PR-04', 'H-PR-05']) {
        for (final p in gen2.generate(id, 30)) {
          final q = p.question;
          if (!q.contains('왕복') && !q.contains('A→B→C→B→A')) continue;
          roundTripCount++;
          final m = RegExp(r'B→C\s*(\d+).*C→B\s*(\d+)').firstMatch(q);
          if (m != null) {
            expect(m.group(1), m.group(2), reason: q);
          }
          if (q.contains('A↔B') && q.contains('B↔C')) {
            expect(
              q.contains('동일') || q.contains('왕복') || q.contains('대칭'),
              isTrue,
            );
          }
        }
      }
      expect(roundTripCount, greaterThan(0));
    });

    test('길찾기 문항은 PathDiagram 파싱 가능', () {
      final gen2 = HighCountingProblemGenerator();
      var pathQ = 0;
      for (final p in gen2.generate('H-PR-01', 40)) {
        if (p.question.contains('직선') || p.question.contains('A→B')) {
          final d = parsePathFindingQuestion(p.question);
          if (d != null) pathQ++;
        }
      }
      expect(pathQ, greaterThan(0));
    });

    test('MathProblemGenerator H-PR-01 연결', () {
      final g = MathProblemGenerator();
      final ps = g.generate('H-PR-01', 8);
      expect(ps.length, 8);
    });

    test('H-PR-03: 약수 개수 · 지수+1 · 표/나무 설명', () {
      final gen3 = HighCountingProblemGenerator(random: Random(7));
      final ps = gen3.generate('H-PR-03', 24);
      expect(ps.length, 24);
      var hasPlusOne = 0;
      var hasDiagram = 0;
      for (final p in ps) {
        expect(p.question.contains('회장'), isFalse);
        final e = p.explanation;
        if (e.contains('+1') || e.contains('지수')) hasPlusOne++;
        if (e.contains('표') || e.contains('나무') || e.contains('칸')) {
          hasDiagram++;
        }
      }
      expect(hasPlusOne, greaterThan(0));
      expect(hasDiagram, greaterThan(0));
    });

    test('H-PR-04: 전개 항 수 · 동류항 확인 강조', () {
      final gen4 = HighCountingProblemGenerator(random: Random(11));
      final ps = gen4.generate('H-PR-04', 20);
      expect(ps.length, 20);
      var likeHint = 0;
      for (final p in ps) {
        final t = '${p.question}\n${p.explanation}';
        if (t.contains('동류항')) likeHint++;
      }
      expect(likeHint, greaterThan(5));
      // 전개 문항만: "서로 다른 항의 개수는?"
      final squares = ps.where(
        (p) =>
            (p.question.contains('(a+b)²') || p.question.contains('(x+y)²')) &&
            p.question.contains('서로 다른 항의 개수'),
      );
      expect(squares, isNotEmpty);
      for (final p in squares) {
        expect(p.answer, '3');
        expect(p.explanation.contains('동류항'), isTrue);
      }
    });
  });
}
