import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';

void main() {
  group('arithmeticPartialSum', () {
    test('matches term-by-term accumulation', () {
      for (final a1 in [-9, -7, -1, 1, 5, 10, 12]) {
        for (final d in [-5, -3, -1, 1, 2, 4]) {
          var sum = 0;
          for (var n = 1; n <= 15; n++) {
            sum += a1 + (n - 1) * d;
            expect(
              arithmeticPartialSum(a1: a1, n: n, d: d),
              sum,
              reason: 'a1=$a1 d=$d n=$n',
            );
          }
        }
      }
    });
  });

  group('arithmeticPartialSumExtrema closed form', () {
    test('max without zero: a1=10 d=-3', () {
      final ex = arithmeticPartialSumExtrema(a1: 10, d: -3)!;
      expect(ex.isMaximum, isTrue);
      expect(ex.hasZeroTerm, isFalse);
      expect(ex.ns, [4]);
      expect(ex.value, 22);
    });

    test('max with zero: a1=12 d=-4', () {
      final ex = arithmeticPartialSumExtrema(a1: 12, d: -4)!;
      expect(ex.isMaximum, isTrue);
      expect(ex.hasZeroTerm, isTrue);
      expect(ex.ns, [3, 4]);
      expect(ex.value, 24);
      expect(ex.zeroIndex, 4);
    });

    test('min without zero: a1=-7 d=2', () {
      final ex = arithmeticPartialSumExtrema(a1: -7, d: 2)!;
      expect(ex.isMaximum, isFalse);
      expect(ex.hasZeroTerm, isFalse);
      expect(ex.ns, [4]);
      expect(ex.value, -16);
    });

    test('min with zero: a1=-9 d=3', () {
      final ex = arithmeticPartialSumExtrema(a1: -9, d: 3)!;
      expect(ex.isMaximum, isFalse);
      expect(ex.hasZeroTerm, isTrue);
      expect(ex.ns, [3, 4]);
      expect(ex.value, -18);
    });

    test('max a1=11 d=-2', () {
      final ex = arithmeticPartialSumExtrema(a1: 11, d: -2)!;
      expect(ex.ns, [6]);
      expect(ex.value, 36);
    });

    test('min a1=-8 d=3', () {
      final ex = arithmeticPartialSumExtrema(a1: -8, d: 3)!;
      expect(ex.ns, [3]);
      expect(ex.value, -15);
    });

    test('no finite max when always increasing', () {
      expect(arithmeticPartialSumExtrema(a1: 5, d: 2), isNull);
    });

    test('no finite min when always decreasing negative', () {
      expect(arithmeticPartialSumExtrema(a1: -5, d: -2), isNull);
    });

    test('closed form matches scan for many pairs', () {
      for (var a1 = 3; a1 <= 20; a1++) {
        for (var dAbs = 1; dAbs <= 6; dAbs++) {
          final maxEx = arithmeticPartialSumExtrema(a1: a1, d: -dAbs);
          if (maxEx != null) {
            final scanned = _scan(a1, -dAbs, wantMax: true);
            expect(maxEx.value, scanned.$1, reason: 'max val a1=$a1 d=-$dAbs');
            expect(maxEx.ns, scanned.$2, reason: 'max ns a1=$a1 d=-$dAbs');
          }
          final minEx = arithmeticPartialSumExtrema(a1: -a1, d: dAbs);
          if (minEx != null) {
            final scanned = _scan(-a1, dAbs, wantMax: false);
            expect(minEx.value, scanned.$1, reason: 'min val a1=-$a1 d=$dAbs');
            expect(minEx.ns, scanned.$2, reason: 'min ns a1=-$a1 d=$dAbs');
          }
        }
      }
    });
  });
}

(int, List<int>) _scan(int a1, int d, {required bool wantMax, int limit = 40}) {
  var sum = 0;
  var best = wantMax ? -0x3fffffff : 0x3fffffff;
  final ns = <int>[];
  for (var n = 1; n <= limit; n++) {
    sum += a1 + (n - 1) * d;
    if (wantMax) {
      if (sum > best) {
        best = sum;
        ns
          ..clear()
          ..add(n);
      } else if (sum == best) {
        ns.add(n);
      }
    } else if (sum < best) {
      best = sum;
      ns
        ..clear()
        ..add(n);
    } else if (sum == best) {
      ns.add(n);
    }
  }
  return (best, ns);
}
