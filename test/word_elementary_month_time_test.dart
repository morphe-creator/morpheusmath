import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('초급 열두 달과 시각 단어장은 20개이며 기존 초급 단어와 겹치지 않는다', () async {
    final themes = await WordRepository().themesForGrade(GradeBand.elementary);
    final target = themes.singleWhere(
      (theme) => theme.id == 'elementary_topic_numbers_time_03',
    );

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    expect(target.words, hasLength(20));
    expect(target.words.take(12).map((word) => word.en), months);
    expect(
      target.words.every(
        (word) =>
            word.exampleEn?.trim().isNotEmpty == true &&
            word.exampleKo?.trim().isNotEmpty == true,
      ),
      isTrue,
    );

    final existing = <String>{
      for (final theme in themes)
        if (theme.id != target.id)
          for (final word in theme.words) word.en.trim().toLowerCase(),
    };
    final overlaps = target.words
        .map((word) => word.en.trim().toLowerCase())
        .where(existing.contains)
        .toList();
    expect(overlaps, isEmpty);
  });

  test('초급 목록에서 숫자와 시간 2 다음에 새 단어장이 정렬된다', () async {
    final themes = await WordRepository().themesForGrade(GradeBand.elementary);
    themes.sort(WordTheme.compareElementary);
    final oldIndex = themes.indexWhere(
      (theme) => theme.id == 'elementary_topic_numbers_time_02',
    );
    final newIndex = themes.indexWhere(
      (theme) => theme.id == 'elementary_topic_numbers_time_03',
    );
    expect(oldIndex, greaterThanOrEqualTo(0));
    expect(newIndex, oldIndex + 1);
  });
}
