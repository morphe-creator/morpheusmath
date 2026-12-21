import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('초급 학습에서 자연스러운 예문과 한글 해석을 함께 읽는다', () async {
    final themes = await WordRepository().themesForGrade(GradeBand.elementary);
    final first = themes.singleWhere(
      (theme) => theme.id == 'elementary_topic_pronoun_01',
    );
    final second = themes.singleWhere(
      (theme) => theme.id == 'elementary_topic_pronoun_02',
    );
    expect(
      first.words.singleWhere((word) => word.en == 'we').exampleEn,
      'We are in the same class.',
    );
    expect(
      first.words.singleWhere((word) => word.en == 'him').exampleEn,
      'I see him at school.',
    );
    expect(
      second.words.singleWhere((word) => word.en == 'myself').exampleEn,
      'I can dress myself.',
    );
    final words = themes.expand((theme) => theme.words).toList();
    expect(words, hasLength(557));
    final grammarTemplate = RegExp(r'을/를|은/는|이/가|과/와|와/과|으로/로');
    expect(
      words.where((word) => grammarTemplate.hasMatch(word.exampleKo ?? '')),
      isEmpty,
    );
    expect(
      words.every(
        (word) =>
            word.exampleEn?.trim().isNotEmpty == true &&
            word.exampleKo?.trim().isNotEmpty == true,
      ),
      isTrue,
    );
  });

  test('중등 학교·학습 단어 스무 개 모두에서 한영 예문을 읽는다', () async {
    final themes = await WordRepository().themesForGrade(GradeBand.middle);
    final school = themes.singleWhere(
      (theme) => theme.id == 'middle_core_school_learning',
    );
    expect(school.words, hasLength(20));
    expect(
      school.words.every(
        (word) =>
            word.exampleEn?.trim().isNotEmpty == true &&
            word.exampleKo?.trim().isNotEmpty == true,
      ),
      isTrue,
    );
    final concentrate = school.words.singleWhere(
      (word) => word.en == 'concentrate',
    );
    expect(concentrate.exampleEn, contains('concentrate on'));
    expect(concentrate.exampleKo, contains('숙제에 집중'));
  });

  test('중등 일상·미디어 주제 40단어는 한영 예문이 연결된다', () async {
    final themes = await WordRepository().themesForGrade(GradeBand.middle);
    for (final id in ['middle_core_daily_life', 'middle_core_communication']) {
      final theme = themes.singleWhere((theme) => theme.id == id);
      expect(theme.words, hasLength(20));
      for (final word in theme.words) {
        expect(word.exampleEn, contains(word.en));
        expect(word.exampleKo?.trim(), isNotEmpty);
      }
    }
    final daily = themes.singleWhere((t) => t.id == 'middle_core_daily_life');
    expect(
      daily.words.singleWhere((w) => w.en == 'borrow').exampleEn,
      contains('from you'),
    );
    expect(
      daily.words.singleWhere((w) => w.en == 'lend').exampleEn,
      contains('lend me'),
    );
    final media = themes.singleWhere(
      (t) => t.id == 'middle_core_communication',
    );
    expect(
      media.words.singleWhere((w) => w.en == 'upload').exampleEn,
      contains('to the class website'),
    );
  });
}
