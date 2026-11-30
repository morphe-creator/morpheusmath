import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/lesson_letter_grade.dart';
import 'package:morpheusmath/features/history/data/history_quiz_grading.dart';

void main() {
  String grade({required int total, required int wrongs}) {
    return LessonLetterGrade.fromScore(correct: total - wrongs, total: total);
  }

  group('문항 수별 0·1·2·3개 오답 등급', () {
    test('10문항', () {
      expect(grade(total: 10, wrongs: 0), 'S');
      expect(grade(total: 10, wrongs: 1), 'A');
      expect(grade(total: 10, wrongs: 2), 'B');
      expect(grade(total: 10, wrongs: 3), 'C');
    });

    test('15문항', () {
      expect(grade(total: 15, wrongs: 0), 'S');
      expect(grade(total: 15, wrongs: 1), 'A');
      expect(grade(total: 15, wrongs: 2), 'B');
      expect(grade(total: 15, wrongs: 3), 'B');
    });

    test('20문항', () {
      expect(grade(total: 20, wrongs: 0), 'S');
      expect(grade(total: 20, wrongs: 1), 'A');
      expect(grade(total: 20, wrongs: 2), 'A');
      expect(grade(total: 20, wrongs: 3), 'B');
    });

    test('문항이 적어도 오답 1개로 두 단계 떨어지지 않는다', () {
      for (final total in [3, 5, 7, 8, 9]) {
        expect(grade(total: total, wrongs: 0), 'S', reason: '$total문항 만점');
        expect(grade(total: total, wrongs: 1), 'A', reason: '$total문항 1오답');
      }
    });
  });

  test('20문항에서 정답률 80% 안팎은 B이다', () {
    expect(grade(total: 20, wrongs: 4), 'B');
    expect(grade(total: 20, wrongs: 5), 'C');
  });

  test('역사 결과 함수가 같은 규칙을 쓴다', () {
    expect(HistoryQuizGrading.gradeFromResult(correct: 19, total: 20), 'A');
    expect(HistoryQuizGrading.gradeFromWrongs(2, total: 20), 'A');
    expect(HistoryQuizGrading.gradeFromWrongs(1), 'A');
    expect(HistoryQuizGrading.gradeFromWrongs(2), 'B');
  });
}
