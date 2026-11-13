import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';

int sigmaK(int n) => n * (n + 1) ~/ 2;

void main() {
  final gen = ArithmeticSequenceProblemGenerator();

  group('시그마 레벨 46~47 (SIG-10·14)', () {
    test('SIG-10 오류 찾기 — 올바른 전개 객관식', () {
      final ps = gen.generate('SIG-10', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        expect(p.question.contains('올바른 전개'), isTrue, reason: p.question);
        final ans = int.tryParse(p.answer);
        expect(ans, inInclusiveRange(1, 4));

        final sm = RegExp(
          r'∑_\{k=1\}\^\{(\d+)\} \((\d+)k\+(\d+)\)',
        ).firstMatch(p.question);
        expect(sm, isNotNull, reason: p.question);
        final n = int.parse(sm!.group(1)!);
        final a = int.parse(sm.group(2)!);
        final b = int.parse(sm.group(3)!);
        final correct = [for (var k = 1; k <= n; k++) a * k + b].join('+');

        final lines = p.question.split('\n');
        final optLine = lines.firstWhere((l) => l.startsWith('$ans.'));
        final chosen = optLine.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim();
        expect(chosen, correct);
      }
    });

    test('SIG-14 합에서 m 구하기', () {
      final ps = gen.generate('SIG-14', 15);
      expect(ps.length, 15);
      for (final p in ps) {
        final m = int.parse(p.answer);
        expect(m, greaterThan(0));
        // 합 S 추출
        final sumM = RegExp(r'= (\d+)').firstMatch(p.question) ??
            RegExp(r'합이 (\d+)').firstMatch(p.question);
        expect(sumM, isNotNull, reason: p.question);
        final sum = int.parse(sumM!.group(1)!);
        expect(sigmaK(m), sum);
        expect(m * (m + 1) ~/ 2, sum);
      }
    });

    test('공식 힌트 맵', () {
      expect(sequenceFormulaHintForLevel('SIG-10'), contains('시작'));
      expect(sequenceFormulaHintForLevel('SIG-14'), contains('m(m+1)/2'));
    });
  });
}
