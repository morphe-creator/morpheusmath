import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';

void main() {
  test('기존 자연관 실전에서 오채점 3개를 정답 해설과 일치시킨다', () {
    final unit = socialIntegratedById('INT1-05')!;
    final answers = {
      'INT1-05-P-003': '생태계 전체의 관계',
      'INT1-05-P-009': '이용 필요와 생태계 영향',
      'INT1-05-P-011': '야간 생물에 미치는 영향',
    };
    for (final entry in answers.entries) {
      final q = unit.examQuestions.singleWhere((x) => x.id == entry.key);
      expect(q.answerIndex, 2);
      expect(q.choices[q.answerIndex], contains(entry.value));
    }
  });
}
