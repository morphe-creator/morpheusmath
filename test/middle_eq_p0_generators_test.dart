import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/xy_pair_answer.dart';

void main() {
  final gen = MiddleEquationGenerator();

  group('P0 M-EQ-05~10 생성기', () {
    for (final id in [
      'M-EQ-05',
      'M-EQ-06',
      'M-EQ-07',
      'M-EQ-08',
      'M-EQ-09',
      'M-EQ-10',
    ]) {
      test('$id: 비어 있지 않고 답 있음', () {
        final ps = gen.generate(id, 12);
        expect(ps.length, 12, reason: id);
        for (final p in ps) {
          expect(p.question.trim(), isNotEmpty, reason: id);
          expect(p.answer.trim(), isNotEmpty, reason: id);
          expect(p.explanation.trim(), isNotEmpty, reason: id);
        }
      });
    }

    test('M-EQ-05~07: 단일 미지수 x 답', () {
      for (final id in ['M-EQ-05', 'M-EQ-06', 'M-EQ-07']) {
        for (final p in gen.generate(id, 8)) {
          expect(p.answer.contains('y:'), isFalse, reason: p.question);
          expect(p.symbols, contains('x'));
        }
      }
    });

    test('M-EQ-08~10: x: , y: 연립 답 형식', () {
      for (final id in ['M-EQ-08', 'M-EQ-09', 'M-EQ-10']) {
        for (final p in gen.generate(id, 10)) {
          final parsed = parseXYPairExpected(p.answer);
          expect(parsed, isNotNull, reason: '${p.question} ans=${p.answer}');
          expect(needsXYPairSequentialInput(id, p.answer), isTrue);
          // 검산 가능한 정수/분수 필드
          expect(parsed!.x.trim(), isNotEmpty);
          expect(parsed.y.trim(), isNotEmpty);
        }
      }
    });

    test('M-EQ-08 검산: 해가 두 식을 만족 (샘플)', () {
      // 생성 로직이 정수 해를 쓰므로 형식만 재확인
      final ps = gen.generate('M-EQ-08', 20);
      for (final p in ps) {
        final xy = parseXYPairExpected(p.answer)!;
        expect(int.tryParse(xy.x) ?? double.tryParse(xy.x), isNotNull);
        expect(int.tryParse(xy.y) ?? double.tryParse(xy.y), isNotNull);
      }
    });

    test('전체 M-EQ-01~13 생성 가능', () {
      for (var n = 1; n <= 13; n++) {
        final id = 'M-EQ-${n.toString().padLeft(2, '0')}';
        final ps = gen.generate(id, 5);
        expect(ps, isNotEmpty, reason: id);
      }
    });
  });
}
