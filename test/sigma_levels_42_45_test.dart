import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';

int sigmaK(int n) => n * (n + 1) ~/ 2;

void main() {
  final gen = ArithmeticSequenceProblemGenerator();

  group('시그마 레벨 42~45 (SIG-24·08·13·17)', () {
    test('SIG-24 시그마 합·차', () {
      final ps = gen.generate('SIG-24', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final isSum = p.question.contains(') + ∑_');
        final isDiff = p.question.contains(') − ∑_') ||
            p.question.contains(') - ∑_');
        expect(isSum || isDiff, isTrue, reason: p.question);

        final m = RegExp(
          r'∑_\{k=1\}\^\{(\d+)\} \((-?\d+)k([+-]\d+)\)',
        ).allMatches(p.question).toList();
        expect(m.length, 2, reason: p.question);
        final n = int.parse(m[0].group(1)!);
        final a1 = int.parse(m[0].group(2)!);
        final b1 = int.parse(m[0].group(3)!);
        final a2 = int.parse(m[1].group(2)!);
        final b2 = int.parse(m[1].group(3)!);
        final ak = isSum ? a1 + a2 : a1 - a2;
        final bk = isSum ? b1 + b2 : b1 - b2;
        expect(int.parse(p.answer), ak * sigmaK(n) + bk * n);
      }
    });

    test('SIG-08 등차수열과 Σ', () {
      final ps = gen.generate('SIG-08', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        // aₖ = a1 ± (k−1)×|d|
        final m = RegExp(
          r'aₖ = (\d+) [+−] \(k−1\)×(\d+)',
        ).firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final a1 = int.parse(m!.group(1)!);
        final dAbs = int.parse(m.group(2)!);
        final neg = p.question.contains('− (k−1)');
        final d = neg ? -dAbs : dAbs;
        final nM = RegExp(r'∑_\{k=1\}\^\{(\d+)\}').firstMatch(p.question);
        expect(nM, isNotNull);
        final n = int.parse(nM!.group(1)!);
        final last = a1 + (n - 1) * d;
        expect(int.parse(p.answer), n * (a1 + last) ~/ 2);
      }
    });

    test('SIG-13 첨자 변경', () {
      final ps = gen.generate('SIG-13', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        final m = RegExp(
          r'∑_\{m=(\d+)\}\^\{(\d+)\} \(m−(\d+)\)',
        ).firstMatch(p.question);
        expect(m, isNotNull, reason: p.question);
        final mStart = int.parse(m!.group(1)!);
        final mEnd = int.parse(m.group(2)!);
        final shift = int.parse(m.group(3)!);
        final n = mEnd - shift; // since mEnd = n+shift
        expect(mStart, 1 + shift);
        if (p.question.contains('N의 값')) {
          expect(int.parse(p.answer), n);
        } else {
          expect(int.parse(p.answer), sigmaK(n));
        }
      }
    });

    test('SIG-17 같은 합을 나타내는 시그마', () {
      final ps = gen.generate('SIG-17', 12);
      expect(ps.length, 12);
      for (final p in ps) {
        expect(p.question.contains('같은 값'), isTrue, reason: p.question);
        final ans = int.tryParse(p.answer);
        expect(ans, inInclusiveRange(1, 4));
        // 보기 4개
        for (var i = 1; i <= 4; i++) {
          expect(p.question.contains('$i.'), isTrue);
        }
        // 정답 보기의 합 == 기준 합
        final lines = p.question.split('\n');
        final refLine = lines.first;
        final ref = RegExp(
          r'∑_\{k=1\}\^\{(\d+)\} (.+?) 와',
        ).firstMatch(refLine);
        expect(ref, isNotNull, reason: refLine);
        final n = int.parse(ref!.group(1)!);
        final refInner = ref.group(2)!.trim();
        final refSum = _sumLinearSigma(refInner, 1, n);

        final optLine = lines.firstWhere(
          (l) => l.startsWith('$ans.'),
          orElse: () => '',
        );
        expect(optLine, isNotEmpty);
        final opt = optLine.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim();
        final om = RegExp(r'∑_\{k=(\d+)\}\^\{(\d+)\} (.+)$').firstMatch(opt);
        expect(om, isNotNull, reason: opt);
        final oStart = int.parse(om!.group(1)!);
        final oEnd = int.parse(om.group(2)!);
        final oInner = om.group(3)!.trim();
        expect(_sumLinearSigma(oInner, oStart, oEnd), refSum);
      }
    });

    test('공식 힌트 맵', () {
      expect(sequenceFormulaHintForLevel('SIG-24'), isNotNull);
      expect(sequenceFormulaHintForLevel('SIG-08'), isNotNull);
      expect(sequenceFormulaHintForLevel('SIG-13'), isNotNull);
      expect(sequenceFormulaHintForLevel('SIG-17'), isNotNull);
    });
  });
}

/// ∑_{k=start}^{end} (a k + b) 형태 단순 평가
int _sumLinearSigma(String inner, int start, int end) {
  // k, 2k, 2k+1, 2k-3, -k+2, 상수 등
  var s = inner.replaceAll(' ', '');
  // 괄호 제거
  if (s.startsWith('(') && s.endsWith(')')) {
    s = s.substring(1, s.length - 1);
  }
  int a = 0;
  int b = 0;
  if (s == 'k') {
    a = 1;
  } else if (s == '-k') {
    a = -1;
  } else if (RegExp(r'^-?\d+$').hasMatch(s)) {
    b = int.parse(s);
  } else {
    // a k + b
    final km = RegExp(r'^(-?\d*)k([+-]\d+)?$').firstMatch(s);
    if (km != null) {
      final ac = km.group(1)!;
      a = ac.isEmpty || ac == '+'
          ? 1
          : (ac == '-' ? -1 : int.parse(ac));
      if (km.group(2) != null) b = int.parse(km.group(2)!);
    } else {
      throw FormatException('parse fail: $inner');
    }
  }
  var sum = 0;
  for (var k = start; k <= end; k++) {
    sum += a * k + b;
  }
  return sum;
}
