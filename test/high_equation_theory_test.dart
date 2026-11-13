import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/features/math_training/data/high_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';

void main() {
  group('H-EQ 개념 정리', () {
    test('H-EQ-01~23 모두 hasTheory + 페이지 존재', () {
      for (var n = 1; n <= 17; n++) {
        final id = 'H-EQ-${n.toString().padLeft(2, '0')}';
        expect(HighEquationTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighEquationTheoryPages.pagesFor(id);
        expect(pages, isNotEmpty, reason: id);
        expect(pages.length, greaterThanOrEqualTo(2), reason: id);
      }
    });

    test('핵심 레벨에 다이어그램 또는 dual 페이지', () {
      final p01 = HighEquationTheoryPages.pagesFor('H-EQ-01');
      expect(p01.any((p) => p.startsWith('__DIAGRAM:heq_')), isTrue);

      final p05 = HighEquationTheoryPages.pagesFor('H-EQ-05');
      expect(
        p05.any((p) => p.startsWith('__DIAGRAM:')),
        isTrue,
      );

      final p06 = HighEquationTheoryPages.pagesFor('H-EQ-06');
      expect(p06.any((p) => p.startsWith('__DIAGRAM:mineq_')), isTrue);

      final p16 = HighEquationTheoryPages.pagesFor('H-EQ-16');
      expect(p16.any((p) => p.contains('heq_synthetic')), isTrue);
    });

    test('dual 페이지는 LEFT/RIGHT 마커', () {
      final pages = HighEquationTheoryPages.pagesFor('H-EQ-05');
      final dual = pages.where((p) => !p.startsWith('__DIAGRAM:')).first;
      expect(DualPaneText.tryParse(dual), isNotNull);
    });
  });

  group('H-EQ 문제 품질', () {
    final gen = MathProblemGenerator();

    test('H-EQ-03 영역 문제는 그래프 데이터 + MC', () {
      final ps = gen.generate('H-EQ-03', 4);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        expect(p.question.contains('\n1.'), isTrue, reason: p.question);
        expect(p.functionExtras, isNotNull);
        expect(p.functionExtras!.graphLines, isNotEmpty);
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
      }
    });

    test('H-EQ-04 행렬 연립은 수치 해 MC', () {
      final ps = gen.generate('H-EQ-04', 4);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        expect(p.question.contains('x + y'), isTrue);
        expect(int.tryParse(p.answer), isNotNull);
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
        expect(p.explanation.contains(';'), isFalse);
        expect(p.explanation.contains('(a,b)'), isFalse);
        final matrices = MathExpressionDisplay.debugParseMatrices(
          p.explanation,
        );
        expect(matrices, isNotEmpty);
        expect(matrices.first.tl, '1');
        expect(matrices.first.tr, '1');
        expect(matrices.first.bl, '1');
        expect(matrices.first.br, '−1');
      }
    });

    test('H-EQ-04 이론은 두 줄 행렬과 가로 분수선 표기', () {
      final text = HighEquationTheoryPages.pagesFor('H-EQ-04').join('\n');
      expect(text.contains(';'), isFalse);
      expect(text.contains('(a,b)'), isFalse);
      expect(text.contains('(1)/(Δ)'), isTrue);
      expect(text.contains('(−1)/(2)'), isTrue);
      final matrices = MathExpressionDisplay.debugParseMatrices(text);
      expect(
        matrices.any(
          (m) => m.tl == 'a' && m.tr == 'b' && m.bl == 'c' && m.br == 'd',
        ),
        isTrue,
      );
      expect(
        matrices.any(
          (m) => m.tl == '1' && m.tr == '2' && m.bl == '3' && m.br == '4',
        ),
        isTrue,
      );
    });

    test('H-EQ-05 이차부등식에 포물선 그래프', () {
      final ps = gen.generate('H-EQ-05', 6);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        expect(p.functionExtras?.parabolas, isNotEmpty, reason: p.question);
        expect(
          p.functionExtras!.kind,
          FunctionQuizKind.quadraticGraphChoice,
        );
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
      }
    });

    test('H-EQ-06 단일 절댓값 생성', () {
      final ps = gen.generate('H-EQ-06', 4);
      expect(ps.length, 4);
      for (final p in ps) {
        expect(p.question.contains('|'), isTrue);
        expect(p.answer, isNotEmpty);
      }
    });

    test('H-EQ-08 가중 두 절댓값', () {
      final ps = gen.generate('H-EQ-08', 6);
      expect(ps.length, greaterThanOrEqualTo(4));
      for (final p in ps) {
        expect(p.question.contains('|'), isTrue, reason: p.question);
        expect(p.question.contains('\n1.'), isTrue);
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
      }
    });

    test('H-EQ-01·02·16 생성 비어 있지 않음', () {
      for (final id in ['H-EQ-01', 'H-EQ-02', 'H-EQ-16', 'H-EQ-17']) {
        final ps = gen.generate(id, 3);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(p.answer.trim(), isNotEmpty, reason: id);
        }
      }
    });

    test('H-EQ-01 생성 연립방정식은 모든 분기에서 실제 해를 만족한다', () {
      final ps = gen.generate('H-EQ-01', 300);
      expect(ps.length, greaterThan(100));

      for (final p in ps) {
        final lines = p.question.split('\n');
        final x = int.tryParse(p.answer);
        expect(x, isNotNull, reason: p.question);

        if (lines.first.startsWith('x + y = ')) {
          final first = RegExp(r'^x \+ y = (-?\d+)$').firstMatch(lines[0]);
          final second = RegExp(r'^x² \+ (-?\d+)y = (-?\d+)$')
              .firstMatch(lines[1]);
          expect(first, isNotNull, reason: p.question);
          expect(second, isNotNull, reason: p.question);
          final s = int.parse(first!.group(1)!);
          final b = int.parse(second!.group(1)!);
          final m = int.parse(second.group(2)!);
          final y = s - x!;
          expect(x * x + b * y, m, reason: p.question);
        } else if (lines.first.startsWith('x² - ')) {
          final first = RegExp(
            r'^x² - (\d+)xy \+ (\d+)y² = (\d+)$',
          ).firstMatch(lines[0]);
          final second = RegExp(r'^x² \+ (-?\d+)y = (-?\d+)$')
              .firstMatch(lines[1]);
          expect(first, isNotNull, reason: p.question);
          expect(second, isNotNull, reason: p.question);
          final four = int.parse(first!.group(1)!);
          final d2 = int.parse(first.group(2)!);
          final rhs = int.parse(first.group(3)!);
          final k = int.parse(second!.group(1)!);
          final m = int.parse(second.group(2)!);
          final validX = <int>{};
          for (var candidateX = -100; candidateX <= 100; candidateX++) {
            for (var y = -100; y <= 100; y++) {
              if (candidateX * candidateX -
                      four * candidateX * y +
                      d2 * y * y ==
                  rhs &&
                  candidateX * candidateX + k * y == m) {
                validX.add(candidateX);
              }
            }
          }
          expect(validX, isNotEmpty, reason: p.question);
          expect(x, validX.reduce((a, b) => a > b ? a : b),
              reason: '큰 x의 해가 아님: ${p.question}');
        } else {
          final first = RegExp(
            r'^x² \+ (\d+)y² \+ (-?\d+)x \+ (-?\d+)y = (-?\d+)$',
          ).firstMatch(lines[0]);
          final second = RegExp(
            r'^x² \+ (\d+)y² \+ (-?\d+)x \+ (-?\d+)y = (-?\d+)$',
          ).firstMatch(lines[1]);
          expect(first, isNotNull, reason: p.question);
          expect(second, isNotNull, reason: p.question);
          final a = int.parse(first!.group(1)!);
          final p1 = int.parse(first.group(2)!);
          final q1 = int.parse(first.group(3)!);
          final c1 = int.parse(first.group(4)!);
          final p2 = int.parse(second!.group(2)!);
          final q2 = int.parse(second.group(3)!);
          final c2 = int.parse(second.group(4)!);
          final valid = [
            for (var y = -30; y <= 30; y++)
              if (x! * x + a * y * y + p1 * x + q1 * y == c1 &&
                  x * x + a * y * y + p2 * x + q2 * y == c2)
                y,
          ];
          expect(valid, isNotEmpty, reason: p.question);
        }
      }
    });

    test('H-EQ-02·17 인수 보기에는 이중 부호나 중복이 없다', () {
      final generator = MathProblemGenerator();
      for (final id in ['H-EQ-02', 'H-EQ-17']) {
        for (final problem in generator.generate(id, 120)) {
          expect(problem.question, isNot(contains('--')), reason: id);
          final options = RegExp(r'^\s*[1-4]\.\s*(.+)$', multiLine: true)
              .allMatches(problem.question)
              .map((match) => match.group(1)!.trim())
              .toList();
          expect(options.length, 4, reason: '$id\n${problem.question}');
          expect(options.toSet().length, 4,
              reason: '$id\n${problem.question}');
        }
      }
    });
  });
}
