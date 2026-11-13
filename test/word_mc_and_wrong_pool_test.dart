import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_wrong_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('객관식 보기 4지선다', () {
    test('단어가 적어도 보기 4개를 채운다', () {
      final theme = WordTheme(
        id: 'test_tiny',
        gradeBand: GradeBand.middle,
        nameKo: '테스트',
        nameEn: 'Test',
        words: const [
          WordEntry(en: 'apple', ko: '사과'),
          WordEntry(en: 'banana', ko: '바나나'),
        ],
      );
      final qs = wordRepository.buildQuiz(theme, 2);
      expect(qs.length, 2);
      for (final q in qs) {
        expect(q.choices.length, 4, reason: q.promptKo);
        expect(q.choices.map((c) => c.toLowerCase()), contains(q.correctEn.toLowerCase()));
        expect(q.promptKo, isNotEmpty);
      }
    });

    test('빈 뜻은 영어 단어로 대체', () {
      final theme = WordTheme(
        id: 'test_empty_ko',
        gradeBand: GradeBand.middle,
        nameKo: '테스트',
        nameEn: 'Test',
        words: const [
          WordEntry(en: 'cat', ko: '  '),
          WordEntry(en: 'dog', ko: '개'),
          WordEntry(en: 'bird', ko: '새'),
          WordEntry(en: 'fish', ko: '물고기'),
        ],
      );
      final qs = wordRepository.buildQuiz(theme, 4);
      final cat = qs.firstWhere((q) => q.correctEn == 'cat');
      expect(cat.promptKo, 'cat');
    });
  });

  group('오답풀 · 나의 단어장 삭제 연동', () {
    late WordWrongRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      repo = WordWrongRepository(prefs);
    });

    test('테마 삭제 시 해당 오답 제거', () async {
      await repo.addWrong(themeId: 'my_book1', en: 'run', ko: '달리다');
      await repo.addWrong(themeId: 'my_book1', en: 'walk', ko: '걷다');
      await repo.addWrong(themeId: 'my_book2', en: 'jump', ko: '뛰다');
      final n = await repo.removeByThemeId('my_book1');
      expect(n, 2);
      final left = repo.loadAll();
      expect(left.length, 1);
      expect(left.first.en, 'jump');
    });

    test('남은 단어만 유지하도록 prune', () async {
      await repo.addWrong(themeId: 'my_book1', en: 'run', ko: '달리다');
      await repo.addWrong(themeId: 'my_book1', en: 'walk', ko: '걷다');
      await repo.addWrong(themeId: 'my_book1', en: 'jump', ko: '뛰다');
      final n = await repo.pruneThemeToRemainingWords(
        themeId: 'my_book1',
        remainingEnglishWords: ['run', 'JUMP'],
      );
      expect(n, 1); // walk 제거
      final left = repo.loadAll().map((r) => r.en.toLowerCase()).toSet();
      expect(left, {'run', 'jump'});
    });

    test('같은 단어를 두 번 틀려도 오답노트에는 하나', () async {
      await repo.addWrong(themeId: 'conj', en: 'When', ko: '~할 때, ~하면');
      await repo.addWrong(themeId: 'conj', en: 'when', ko: '~할 때, ~하면');
      await repo.addWrong(
        themeId: 'practice_test',
        en: ' when ',
        ko: '~할 때, ~하면',
      );
      final all = repo.loadAll();
      expect(all, hasLength(1));
      expect(all.single.correctStreak, 0);
      expect(all.single.themeId, 'conj');
    });

    test('같은 철자라도 뜻이 다르면 따로 남긴다', () async {
      await repo.addWrong(themeId: 'a', en: 'spring', ko: '봄');
      await repo.addWrong(themeId: 'b', en: 'spring', ko: '용수철');
      expect(repo.loadAll(), hasLength(2));
    });

    test('다시 틀리면 연속 정답만 되돌리고 칸은 늘리지 않는다', () async {
      await repo.addWrong(themeId: 'conj', en: 'because', ko: '~때문에');
      final removed = await repo.recordCorrectInWrongPool(
        themeId: 'conj',
        en: 'Because',
      );
      expect(removed, isFalse);
      expect(repo.loadAll().single.correctStreak, 1);
      await repo.addWrong(themeId: 'practice_test', en: 'because', ko: '~때문에');
      final all = repo.loadAll();
      expect(all, hasLength(1));
      expect(all.single.correctStreak, 0);
      expect(all.single.themeId, 'conj');
    });

    test('다른 테마 오답은 유지', () async {
      await repo.addWrong(themeId: 'asset_theme', en: 'happy', ko: '행복한');
      await repo.addWrong(themeId: 'my_x', en: 'sad', ko: '슬픈');
      await repo.removeByThemeId('my_x');
      expect(repo.loadAll().single.en, 'happy');
    });
  });
}
