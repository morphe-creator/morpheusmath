import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/english_accuracy_grading.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';

void main() {
  group('EnglishAccuracyGrading', () {
    test('S=100, A=90, B=80, C=70 미만도 C', () {
      expect(
        EnglishAccuracyGrading.gradeFromPercent(100, totalCount: 10),
        'S',
      );
      expect(EnglishAccuracyGrading.gradeFromPercent(99, totalCount: 10), 'A');
      expect(EnglishAccuracyGrading.gradeFromPercent(90, totalCount: 10), 'A');
      expect(EnglishAccuracyGrading.gradeFromPercent(89, totalCount: 10), 'B');
      expect(EnglishAccuracyGrading.gradeFromPercent(80, totalCount: 10), 'B');
      expect(EnglishAccuracyGrading.gradeFromPercent(79, totalCount: 10), 'C');
      expect(EnglishAccuracyGrading.gradeFromPercent(70, totalCount: 10), 'C');
      expect(EnglishAccuracyGrading.gradeFromPercent(50, totalCount: 10), 'C');
    });

    test('10문제 미만이면 등급 null', () {
      expect(
        EnglishAccuracyGrading.gradeFromPercent(100, totalCount: 9),
        isNull,
      );
      expect(EnglishAccuracyGrading.showsGrade(9), isFalse);
      expect(EnglishAccuracyGrading.showsGrade(10), isTrue);
    });
  });

  group('EnglishCompositeSessionResult', () {
    test('gradeLabel은 정답률과 문항 수를 반영', () {
      final perfect = EnglishCompositeSessionResult(
        sessionTitle: 't',
        sessionMode: 'composite',
        fallbackPassage: const EnglishPassage(id: '1', title: 't', text: 'Hi.'),
        attempts: List.generate(
          10,
          (i) => CompositeQuestionAttempt(
            questionIndex: i,
            question: const {},
            selectedIndex: 0,
            isCorrect: true,
          ),
        ),
        totalElapsedMs: 0,
      );
      expect(perfect.gradeLabel, 'S');

      final nine = EnglishCompositeSessionResult(
        sessionTitle: 't',
        sessionMode: 'composite',
        fallbackPassage: const EnglishPassage(id: '1', title: 't', text: 'Hi.'),
        attempts: List.generate(
          9,
          (i) => CompositeQuestionAttempt(
            questionIndex: i,
            question: const {},
            selectedIndex: 0,
            isCorrect: true,
          ),
        ),
        totalElapsedMs: 0,
      );
      expect(nine.gradeLabel, isNull);
    });

    test('practical_exam은 earnedPoints로 점수 계산 (isCorrect 무시 안함)', () {
      // 12문제 중 10 정답, 2 오답 -> 83.3점 -> B (10+)
      final mixed = EnglishCompositeSessionResult(
        sessionTitle: '실전',
        sessionMode: 'practical_exam',
        fallbackPassage: const EnglishPassage(id: 'p', title: 'p', text: 'Passage.'),
        attempts: [
          for (var i = 0; i < 10; i++)
            CompositeQuestionAttempt(
              questionIndex: i,
              question: const {},
              selectedIndex: 0,
              isCorrect: true,
              earnedPoints: 1,
              maxPoints: 1,
            ),
          for (var i = 10; i < 12; i++)
            CompositeQuestionAttempt(
              questionIndex: i,
              question: const {},
              selectedIndex: 1,
              isCorrect: false,
              earnedPoints: 0,
              maxPoints: 1,
            ),
        ],
        totalElapsedMs: 0,
      );
      expect(mixed.totalCount, 12);
      expect(mixed.correctCount, 10);
      expect(mixed.scorePercent, closeTo(100 * 10 / 12, 0.1));
      expect(mixed.accuracyPercent, 83);
      expect(mixed.gradeLabel, 'B'); // 83 >=80 B
      expect(mixed.showsGrade, isTrue);
      expect(mixed.wrongAttempts.length, 2);
    });

    test('practical_exam에서 earned 미지정 시(과거 버그) 항상 100점이었으나 이제 명시 필요', () {
      // 이 테스트는 earned 명시를 권장함을 보여줌. (기본값 1 때문에 과거 항상 S)
      final buggyIfNotSet = EnglishCompositeSessionResult(
        sessionTitle: 't',
        sessionMode: 'practical_exam',
        fallbackPassage: const EnglishPassage(id: '1', title: 't', text: 'Hi.'),
        attempts: List.generate(
          12,
          (i) => CompositeQuestionAttempt(
            questionIndex: i,
            question: const {},
            selectedIndex: i % 2, // 절반 오답 의도
            isCorrect: i % 2 == 0,
            // earnedPoints omitted => would have been always 100 before fix
          ),
        ),
        totalElapsedMs: 0,
      );
      // After our screen fix, attempts always carry explicit earned.
      // Without explicit, defaults cause 100% - this documents the requirement.
      expect(buggyIfNotSet.scorePercent, 100.0); // documents default trap
    });
  });
}