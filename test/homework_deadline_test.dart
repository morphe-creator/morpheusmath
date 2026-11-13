import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';

void main() {
  test('기한 미설정 기본값은 이틀 뒤 자정이다', () {
    final now = DateTime(2026, 10, 22, 15, 37);

    expect(
      defaultHomeworkDeadline(now),
      DateTime(2026, 10, 24),
    );
  });
}
