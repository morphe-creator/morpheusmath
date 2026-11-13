import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';

void main() {
  final gen = ArithmeticSequenceProblemGenerator();

  group('시그마 기초 레벨 24~27 (SIG-01·02·03·19)', () {
    test('SIG-01 시그마의 의미 — 객관식 풀 생성', () {
      final ps = gen.generate('SIG-01', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        expect(p.question.contains('의미로 알맞은'), isTrue, reason: p.question);
        expect(p.question.contains('1.'), isTrue);
        expect(p.question.contains('4.'), isTrue);
        final ans = int.tryParse(p.answer);
        expect(ans, isNotNull);
        expect(ans, inInclusiveRange(1, 4));
        expect(p.hint, isNotEmpty);
        expect(p.explanation, isNotEmpty);
      }
    });

    test('SIG-02 시그마 전개 — 전개식 객관식', () {
      final ps = gen.generate('SIG-02', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        expect(p.question.contains('전개한 식'), isTrue, reason: p.question);
        final ans = int.tryParse(p.answer);
        expect(ans, inInclusiveRange(1, 4));
        for (var i = 1; i <= 4; i++) {
          expect(p.question.contains('$i.'), isTrue);
        }
      }
    });

    test('SIG-03 상수의 합 — 수치 정답', () {
      final ps = gen.generate('SIG-03', 15);
      expect(ps.length, 15);
      for (final p in ps) {
        expect(p.question, contains('∑_'));
        final ans = int.tryParse(p.answer);
        expect(ans, isNotNull);
        expect(ans! > 0, isTrue);
        final m = RegExp(r'∑_\{k=(\d+)\}\^\{(\d+)\} (\d+)').firstMatch(
          p.question.replaceAll('\n', ' '),
        );
        expect(m, isNotNull, reason: p.question);
        final start = int.parse(m!.group(1)!);
        final end = int.parse(m.group(2)!);
        final c = int.parse(m.group(3)!);
        expect(ans, c * (end - start + 1));
      }
    });

    test('SIG-19 항의 개수 — 범위만 반영', () {
      final ps = gen.generate('SIG-19', 15);
      expect(ps.length, 15);
      for (final p in ps) {
        expect(p.question.contains('항의 개수'), isTrue, reason: p.question);
        final m = RegExp(r'∑_\{k=(\d+)\}\^\{(\d+)\}').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final start = int.parse(m!.group(1)!);
        final end = int.parse(m.group(2)!);
        expect(int.parse(p.answer), end - start + 1);
      }
    });

    test('핵심 공식 힌트 맵', () {
      expect(sequenceFormulaHintForLevel('SIG-01'), contains('Σ'));
      expect(sequenceFormulaHintForLevel('SIG-02'), contains('대입'));
      expect(sequenceFormulaHintForLevel('SIG-03'), contains('항의 개수'));
      expect(sequenceFormulaHintForLevel('SIG-19'), contains('끝'));
    });
  });
}
