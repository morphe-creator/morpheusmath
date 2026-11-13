import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  group('M-QUAD-03 인수분해형 MC', () {
    test('보기 4개가 서로 다르고 정답 번호가 유효', () {
      final gen = MiddleEquationGenerator();
      for (var trial = 0; trial < 5; trial++) {
        final ps = gen.generate('M-QUAD-03', 40);
        expect(ps.length, 40);
        for (final p in ps) {
          final n = multipleChoiceOptionCount(p);
          expect(n, 4, reason: p.question);
          final lines = p.question
              .split('\n')
              .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
              .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
              .toList();
          expect(lines.length, 4, reason: p.question);
          expect(
            lines.toSet().length,
            4,
            reason: '중복 보기: $lines\n${p.question}',
          );
          final ans = int.tryParse(p.answer.trim());
          expect(ans, isNotNull);
          expect(ans! >= 1 && ans <= 4, isTrue);
        }
      }
    });

    test('x²=0 · 중근 · 0 포함 해도 중복 보기 없음', () {
      final gen = MiddleEquationGenerator();
      final ps = gen.generate('M-QUAD-03', 80);
      final zeroish = ps.where((p) {
        final q = p.question.replaceAll('−', '-');
        return q.contains('x²=0') ||
            q.contains('(중근)') ||
            q.contains('x(x-') ||
            RegExp(r'\(x-\d+\)\²=0').hasMatch(q) ||
            RegExp(r'\(x-\d+\)\^2=0').hasMatch(q);
      }).toList();
      // 생성 비율상 일부는 반드시 포함
      expect(zeroish, isNotEmpty);
      for (final p in zeroish) {
        final lines = p.question
            .split('\n')
            .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
            .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
            .toList();
        expect(lines.toSet().length, 4, reason: p.question);
      }
    });
  });

  group('M-QUAD-05 완전제곱 인수분해', () {
    test('x²=0 포함 시에도 보기 중복 없음', () {
      final gen = MiddleEquationGenerator();
      final ps = gen.generate('M-QUAD-05', 50);
      expect(ps.length, 50);
      for (final p in ps) {
        final lines = p.question
            .split('\n')
            .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
            .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
            .toList();
        expect(lines.length, 4, reason: p.question);
        expect(lines.toSet().length, 4, reason: '중복: $lines\n${p.question}');
      }
    });
  });
}
