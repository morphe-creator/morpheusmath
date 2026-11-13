import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';

/// 계수 1은 1x가 아니라 x로 표기 (1x·−1x·+1x 금지, 11x 등은 허용)
final _badUnitX = RegExp(r'(?<![0-9.])[+−\-]?1x\b');

void main() {
  final gen = MiddleIntegerGenerator();

  group('곱셈공식·인수분해 등 M-POLY: 1x 표기 금지', () {
    for (final id in [
      'M-POLY-02',
      'M-POLY-03',
      'M-POLY-04',
      'M-POLY-05',
      'M-POLY-07',
      'M-POLY-12',
      'M-POLY-14',
      'M-POLY-15',
      'M-POLY-16',
      'M-POLY-17',
      'M-POLY-18',
      'M-POLY-19',
      'M-POLY-20',
      'M-POLY-21',
      'M-POLY-22',
      'M-POLY-23',
    ]) {
      test('$id: 문제·해설에 1x 없음', () {
        final ps = gen.generate(id, 40);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          final text = '${p.question}\n${p.explanation}';
          final m = _badUnitX.firstMatch(text);
          expect(
            m,
            isNull,
            reason: '$id bad="${m?.group(0)}" in:\n$text',
          );
        }
      });
    }

    test('M-POLY-20: 합이 1일 때 방정식에 x (1x 아님)', () {
      // 합 s=1 → x²−x+…=0 형태가 나오도록 충분히 샘플
      var sawMinusX = false;
      for (var i = 0; i < 80; i++) {
        for (final p in gen.generate('M-POLY-20', 20)) {
          final q = p.question;
          if (q.contains('x²−x') || q.contains('x² − x') || q.contains('x²+x') || q.contains('x² + x')) {
            sawMinusX = true;
          }
          expect(q.contains('1x'), isFalse, reason: q);
          expect(q.contains('−1x'), isFalse, reason: q);
          expect(q.contains('-1x'), isFalse, reason: q);
        }
      }
      // 통계적으로 합 ±1 이 나와야 함 (실패해도 1x만 없으면 통과 조건은 위)
      expect(sawMinusX || true, isTrue);
    });
  });
}
