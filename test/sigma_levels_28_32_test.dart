import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';

int sigmaK(int n) => n * (n + 1) ~/ 2;

void main() {
  final gen = ArithmeticSequenceProblemGenerator();

  group('시그마 레벨 28~32 (SIG-04·18·07·20·15)', () {
    test('SIG-04 Σk 계산', () {
      final ps = gen.generate('SIG-04', 15);
      expect(ps.length, 15);
      for (final p in ps) {
        final m = RegExp(r'∑_\{k=1\}\^\{(\d+)\} k').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        expect(int.parse(p.answer), sigmaK(n));
        expect(p.hint, contains('n(n+1)/2'));
      }
    });

    test('SIG-18 Σk 계산2 (부분 범위)', () {
      final ps = gen.generate('SIG-18', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final m = RegExp(r'∑_\{k=(\d+)\}\^\{(\d+)\} k').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final start = int.parse(m!.group(1)!);
        final end = int.parse(m.group(2)!);
        expect(start, greaterThan(1));
        expect(int.parse(p.answer), sigmaK(end) - sigmaK(start - 1));
      }
    });

    test('SIG-07 시작값이 다른 합', () {
      final ps = gen.generate('SIG-07', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final m = RegExp(r'∑_\{k=(\d+)\}\^\{(\d+)\} k').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final start = int.parse(m!.group(1)!);
        final end = int.parse(m.group(2)!);
        final ans = int.parse(p.answer);
        expect(ans, sigmaK(end) - sigmaK(start - 1));
        // 등차 검산과 일치
        final terms = end - start + 1;
        expect(ans, terms * (start + end) ~/ 2);
        expect(p.explanation, contains('등차검산'));
      }
    });

    test('SIG-20 시그마 분할', () {
      final ps = gen.generate('SIG-20', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        expect(p.question.contains('∑_'), isTrue);
        final ans = int.tryParse(p.answer);
        expect(ans, isNotNull);
        expect(ans! > 0, isTrue);
        // 뒷 구간 첨자로 검산
        final tail = RegExp(
          r'∑_\{k=(\d+)\}\^\{(\d+)\} k',
        ).allMatches(p.question).toList();
        expect(tail, isNotEmpty, reason: p.question);
        // 마지막 등장하는 구간이 보통 구하는 뒷부분
        final last = tail.last;
        final a = int.parse(last.group(1)!);
        final b = int.parse(last.group(2)!);
        if (a > 1) {
          expect(ans, sigmaK(b) - sigmaK(a - 1));
        }
      }
    });

    test('SIG-15 시그마의 정수배', () {
      final ps = gen.generate('SIG-15', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final m = RegExp(
          r'∑_\{k=1\}\^\{(\d+)\} (-?\d+)k',
        ).firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        final c = int.parse(m.group(2)!);
        expect(int.parse(p.answer), c * sigmaK(n));
        expect(p.hint, contains('c × ∑_{k=1}^{n}k'));
      }
    });

    test('공식 힌트 맵', () {
      expect(sequenceFormulaHintForLevel('SIG-04'), contains('n(n+1)/2'));
      expect(sequenceFormulaHintForLevel('SIG-18'), isNotNull);
      expect(sequenceFormulaHintForLevel('SIG-07'), isNotNull);
      expect(sequenceFormulaHintForLevel('SIG-20'), contains('∑'));
      expect(sequenceFormulaHintForLevel('SIG-15'), contains('c'));
    });
  });
}
