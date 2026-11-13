import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/number_line_movement_hint.dart';

void main() {
  group('중등 정수 수직선 파싱', () {
    test('괄호 이진 덧셈', () {
      final p = parseMiddleIntegerNumberLine(
        question: '(-3) + (5) = ',
        answer: '2',
        levelId: 'M-ADD-01',
      );
      expect(p, isNotNull);
      expect(p!.start, -3);
      expect(p.end, 2);
      expect(p.move, 5);
      expect(p.isRight, isTrue);
    });

    test('음수 빼기 (왼쪽 이동)', () {
      final p = parseMiddleIntegerNumberLine(
        question: '5 − 8 = ',
        answer: '-3',
        levelId: 'M-SUB-03',
      );
      expect(p, isNotNull);
      expect(p!.start, 5);
      expect(p.end, -3);
      expect(p.move, 8);
      expect(p.isRight, isFalse);
    });

    test('빼기 음수 = 오른쪽 이동', () {
      final p = parseMiddleIntegerNumberLine(
        question: '(-2) − (-5) = ',
        answer: '3',
        levelId: 'M-SUB-01',
      );
      expect(p, isNotNull);
      expect(p!.start, -2);
      expect(p.end, 3);
      expect(p.move, 5);
      expect(p.isRight, isTrue);
    });

    test('연쇄는 첫 항→답 알짜 이동', () {
      final p = parseMiddleIntegerNumberLine(
        question: '(-1) + (2) + (3) = ',
        answer: '4',
        levelId: 'M-ADD-02',
      );
      expect(p, isNotNull);
      expect(p!.start, -1);
      expect(p.end, 4);
      expect(p.move, 5);
      expect(p.isRight, isTrue);
    });

    test('M-ADD-05 무리수 구간은 제외', () {
      final p = parseMiddleIntegerNumberLine(
        question: '(-3) + (5) = ',
        answer: '2',
        levelId: 'M-ADD-05',
      );
      expect(p, isNull);
    });

    test('곱셈 레벨 제외', () {
      final p = parseMiddleIntegerNumberLine(
        question: '(-3) × (2) = ',
        answer: '-6',
        levelId: 'M-MUL-01',
      );
      expect(p, isNull);
    });
  });
}
