import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';

int sigmaK(int n) => n * (n + 1) ~/ 2;
int sigmaK2(int n) => n * (n + 1) * (2 * n + 1) ~/ 6;
int sigmaK3(int n) {
  final s = sigmaK(n);
  return s * s;
}

void main() {
  final gen = ArithmeticSequenceProblemGenerator();

  group('시그마 레벨 39~41 (SIG-23·11·16)', () {
    test('SIG-23 Σk² 부분범위', () {
      final ps = gen.generate('SIG-23', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final m = RegExp(r'∑_\{k=(\d+)\}\^\{(\d+)\} k²').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final start = int.parse(m!.group(1)!);
        final end = int.parse(m.group(2)!);
        expect(start, greaterThan(1));
        expect(int.parse(p.answer), sigmaK2(end) - sigmaK2(start - 1));
        expect(p.explanation, contains('−'));
      }
    });

    test('SIG-11 Σk³', () {
      final ps = gen.generate('SIG-11', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final m = RegExp(r'∑_\{k=1\}\^\{(\d+)\} k³').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        expect(int.parse(p.answer), sigmaK3(n));
        expect(int.parse(p.answer), sigmaK(n) * sigmaK(n));
      }
    });

    test('SIG-16 시그마 다항식', () {
      final ps = gen.generate('SIG-16', 15);
      expect(ps.length, 15);
      for (final p in ps) {
        final m = RegExp(r'∑_\{k=1\}\^\{(\d+)\}').firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final n = int.parse(m!.group(1)!);
        final ans = int.tryParse(p.answer);
        expect(ans, isNotNull);
        // 직접 전개 합과 비교: 문제 식 파싱이 복잡하므로 답·해설 일관성만 확인
        expect(p.explanation, isNotEmpty);
        expect(p.hint ?? '', contains('∑_{k=1}^{n}k'));
        // 답은 유한 정수
        expect(ans!.abs(), lessThan(1000000));
        // n 범위
        expect(n, inInclusiveRange(3, 12));
      }
    });

    test('SIG-16 다항식 답이 항별 공식과 일치 (샘플 수동 검증 패턴)', () {
      // 생성 풀 전체를 재계산: explanation에 Σ 값이 있으면 그 합 사용
      // 더 견고하게: poly를 단순 평가
      final ps = gen.generate('SIG-16', 20);
      for (final p in ps) {
        final nM = RegExp(r'∑_\{k=1\}\^\{(\d+)\}').firstMatch(p.question)!;
        final n = int.parse(nM.group(1)!);
        // 식 추출: ∑_{k=1}^{n} (...) 또는 단일항
        final body = p.question
            .replaceFirst(RegExp(r'∑_\{k=1\}\^\{\d+\} '), '')
            .replaceAll(' 의 값을 구하세요.', '')
            .trim();
        final inner = body.startsWith('(') && body.endsWith(')')
            ? body.substring(1, body.length - 1)
            : body;
        final recomputed = _evalPolySum(inner, n);
        expect(
          recomputed,
          int.parse(p.answer),
          reason: '${p.question} inner=$inner',
        );
      }
    });

    test('공식 힌트 맵', () {
      expect(sequenceFormulaHintForLevel('SIG-23'), isNotNull);
      expect(sequenceFormulaHintForLevel('SIG-11'), contains('k³'));
      expect(sequenceFormulaHintForLevel('SIG-16'), isNotNull);
    });
  });
}

/// 간단한 다항식 항 합 평가 (k³, k², k, 상수)
int _evalPolySum(String expr, int n) {
  // 예: 2k³+k²-4k+3, -k³+2k, k², 3k-1
  var s = expr.replaceAll(' ', '');
  // 항 분리: 앞에 + 붙이기
  if (!s.startsWith('+') && !s.startsWith('-')) s = '+$s';
  final terms = RegExp(r'[+\-][^+-]+').allMatches(s).map((m) => m.group(0)!);
  var a = 0, b = 0, c = 0, d = 0;
  for (final t in terms) {
    final neg = t.startsWith('-');
    final body = t.substring(1);
    if (body.contains('k³') || body.contains('k3')) {
      final coef = body.replaceAll(RegExp(r'k³|k3'), '');
      final v = coef.isEmpty ? 1 : int.parse(coef);
      a += neg ? -v : v;
    } else if (body.contains('k²') || body.contains('k2')) {
      final coef = body.replaceAll(RegExp(r'k²|k2'), '');
      final v = coef.isEmpty ? 1 : int.parse(coef);
      b += neg ? -v : v;
    } else if (body.endsWith('k')) {
      final coef = body.substring(0, body.length - 1);
      final v = coef.isEmpty ? 1 : int.parse(coef);
      c += neg ? -v : v;
    } else {
      final v = int.parse(body);
      d += neg ? -v : v;
    }
  }
  return a * sigmaK3(n) + b * sigmaK2(n) + c * sigmaK(n) + d * n;
}
