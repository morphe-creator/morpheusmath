import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  group('M-QUAD-10 근의 공식 계수', () {
    test('생성 문항의 a,|b|,|c|,D 가 연습용 범위 안', () {
      final gen = MiddleEquationGenerator();
      for (var t = 0; t < 3; t++) {
        final ps = gen.generate('M-QUAD-10', 40);
        expect(ps.length, 40);
        for (final p in ps) {
          final stem = p.question.split('\n').first.replaceAll('−', '-');
          // "ax² ± bx ± c = 0" 파싱 (간단)
          // 공백 제거 후 재시도
          final s = stem.replaceAll(' ', '');
          final mm = RegExp(
            r'^(-?\d*)x²(?:([+-])(\d*)x)?(?:([+-])(\d+))?=0',
          ).firstMatch(s);
          expect(mm, isNotNull, reason: stem);

          int parseA(String? g) {
            if (g == null || g.isEmpty || g == '+') return 1;
            if (g == '-') return -1;
            return int.parse(g);
          }

          final a = parseA(mm!.group(1));
          var b = 0;
          if (mm.group(2) != null) {
            final sign = mm.group(2) == '-' ? -1 : 1;
            final coef = mm.group(3)!;
            b = sign * (coef.isEmpty ? 1 : int.parse(coef));
          }
          var c = 0;
          if (mm.group(4) != null) {
            final sign = mm.group(4) == '-' ? -1 : 1;
            c = sign * int.parse(mm.group(5)!);
          }

          expect(a.abs(), inInclusiveRange(1, 3), reason: stem);
          expect(b.abs(), lessThanOrEqualTo(12), reason: stem);
          expect(c.abs(), lessThanOrEqualTo(20), reason: stem);
          // 구식 과대 계수 회귀 방지
          expect(c.abs(), lessThan(100), reason: 'c too large: $stem');
          expect(stem.contains('933'), isFalse);
          expect(stem.contains('946'), isFalse);

          final D = b * b - 4 * a * c;
          expect(D, greaterThan(0));
          expect(D, lessThan(200));

          expect(multipleChoiceOptionCount(p), 4);
          final opts = p.question
              .split('\n')
              .where((l) => RegExp(r'^\d+\.').hasMatch(l.trim()))
              .map((l) => l.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
              .toList();
          expect(opts.toSet().length, 4, reason: p.question);
        }
      }
    });
  });
}
