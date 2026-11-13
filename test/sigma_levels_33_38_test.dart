import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';

int sigmaK(int n) => n * (n + 1) ~/ 2;
int sigmaK2(int n) => n * (n + 1) * (2 * n + 1) ~/ 6;

void main() {
  final gen = ArithmeticSequenceProblemGenerator();

  group('시그마 레벨 33~38 (SIG-09·06·12·21·05·22)', () {
    test('SIG-09 시그마 성질 — 객관식', () {
      final ps = gen.generate('SIG-09', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        expect(p.question.contains('나눈 식'), isTrue, reason: p.question);
        final ans = int.tryParse(p.answer);
        expect(ans, inInclusiveRange(1, 4));
        expect(p.hint, contains('∑'));
      }
    });

    test('SIG-06 Σ(ak+b) 수치', () {
      final ps = gen.generate('SIG-06', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final m = RegExp(
          r'∑_\{k=1\}\^\{(\d+)\} \((-?\d+)k([+-]\d+)\)',
        ).firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        final a = int.parse(m.group(2)!);
        final b = int.parse(m.group(3)!);
        expect(int.parse(p.answer), a * sigmaK(n) + b * n);
      }
    });

    test('SIG-12 홀수의 합', () {
      final ps = gen.generate('SIG-12', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final ans = int.parse(p.answer);
        // 답이 완전제곱수
        // m² form
        final mFromAns = (ans == 0) ? 0 : _isqrt(ans);
        expect(mFromAns * mFromAns, ans, reason: p.question);
        // 힌트에 m² 관련
        final hint = p.hint ?? '';
        expect(
          hint.contains('m²') || hint.contains('2k'),
          isTrue,
          reason: hint,
        );
      }
    });

    test('SIG-21 짝수의 합', () {
      final ps = gen.generate('SIG-21', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final ans = int.parse(p.answer);
        // m(m+1) 형태: 연속 두 수 곱
        var found = false;
        for (var m = 1; m <= 20; m++) {
          if (m * (m + 1) == ans) {
            found = true;
            break;
          }
        }
        expect(found, isTrue, reason: '${p.question} → $ans');
      }
    });

    test('SIG-05 Σk²', () {
      final ps = gen.generate('SIG-05', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final m = RegExp(r'∑_\{k=1\}\^\{(\d+)\} k²').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        expect(int.parse(p.answer), sigmaK2(n));
      }
    });

    test('SIG-22 Σk² 정수배', () {
      final ps = gen.generate('SIG-22', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final m = RegExp(
          r'∑_\{k=1\}\^\{(\d+)\} (-?\d+)k²',
        ).firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        final c = int.parse(m.group(2)!);
        expect(int.parse(p.answer), c * sigmaK2(n));
      }
    });

    test('공식 힌트 맵', () {
      expect(sequenceFormulaHintForLevel('SIG-09'), isNotNull);
      expect(sequenceFormulaHintForLevel('SIG-06'), contains('ak'));
      expect(sequenceFormulaHintForLevel('SIG-12'), contains('m'));
      expect(sequenceFormulaHintForLevel('SIG-21'), contains('m'));
      expect(sequenceFormulaHintForLevel('SIG-05'), contains('k²'));
      expect(sequenceFormulaHintForLevel('SIG-22'), contains('k²'));
    });
  });
}

int _isqrt(int n) {
  if (n <= 0) return 0;
  var x = n;
  var y = (x + 1) ~/ 2;
  while (y < x) {
    x = y;
    y = (x + n ~/ x) ~/ 2;
  }
  return x;
}
