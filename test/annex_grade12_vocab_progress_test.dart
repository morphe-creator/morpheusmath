import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/korean/data/annex_grade12_diagnostic_hook.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocab_album.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_level_progress.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('1·2학년 어휘 진도와 도감', () {
    test('표시 단계는 14개이고 13단계는 빠지며, 1·2단계가 처음부터 열린다', () {
      expect(AnnexGrade12Vocab.playableLevelCount, 14);
      expect(
        KoreanHangulActivity.levelCount(KoreanHangulActivity.annexVocab),
        AnnexGrade12Vocab.playableLevelCount,
      );
      expect(AnnexGrade12Vocab.levelNumberForDisplay(1), 0);
      expect(AnnexGrade12Vocab.levelNumberForDisplay(2), 1);
      expect(AnnexGrade12Vocab.levelNumberForDisplay(14), 14);
      expect(AnnexGrade12Vocab.displayIndexOf(0), 1);
      expect(AnnexGrade12Vocab.displayIndexOf(14), 14);
    });

    test('처음부터 기초와 학교 단계가 열리고, 학교를 통과하면 다음이 열린다', () async {
      final progress = await KoreanHangulLevelProgress.load();
      const activity = KoreanHangulActivity.annexVocab;
      expect(progress.openThrough(activity), 2);
      expect(progress.isUnlocked(activity, 1), isTrue);
      expect(progress.isUnlocked(activity, 2), isTrue);
      expect(progress.isUnlocked(activity, 3), isFalse);

      expect(
        await progress.record(activity: activity, level: 1, correct: 5, total: 6),
        isTrue,
      );
      expect(progress.clearedLevel(activity), 1);
      expect(progress.openThrough(activity), 2);

      expect(
        await progress.record(activity: activity, level: 2, correct: 5, total: 6),
        isTrue,
      );
      expect(progress.clearedLevel(activity), 2);
      expect(progress.isUnlocked(activity, 3), isTrue);
      expect(progress.isUnlocked(activity, 4), isFalse);

      expect(
        await progress.record(activity: activity, level: 2, correct: 4, total: 6),
        isFalse,
      );
      expect(progress.clearedLevel(activity), 2);
    });

    test('12단계를 통과하면 14단계(딱딱한 생활어)가 열린다', () async {
      SharedPreferences.setMockInitialValues({
        'hangul_level_progress_v1': '{"annex_vocab":13}',
      });
      final progress = await KoreanHangulLevelProgress.load();
      expect(progress.clearedLevel(KoreanHangulActivity.annexVocab), 13);
      expect(progress.openThrough(KoreanHangulActivity.annexVocab), 14);
      expect(progress.isUnlocked(KoreanHangulActivity.annexVocab, 14), isTrue);
    });

    test('도감은 모은 낱말을 겹치지 않게 쌓는다', () async {
      final first = AnnexGrade12Vocab.questionEntries(0).first;
      final second = AnnexGrade12Vocab.questionEntries(1).first;
      var ids = await AnnexGrade12VocabAlbum.add([first.id, first.id]);
      expect(ids, {first.id});
      ids = await AnnexGrade12VocabAlbum.add([second.id]);
      expect(ids, {first.id, second.id});
      expect(AnnexGrade12VocabAlbum.collectedInLevel(0, ids), 1);
      expect(AnnexGrade12VocabAlbum.collectedInLevel(1, ids), 1);
    });

    test('진단 초급 훅은 출제 대상만 주고 민감 어휘를 빼다', () {
      final pool = AnnexGrade12DiagnosticHook.beginnerPool();
      expect(pool, hasLength(AnnexGrade12Vocab.diagnosticBeginnerPool().length));
      expect(pool, hasLength(470));
      expect(
        pool.any(
          (entry) =>
              AnnexGrade12Vocab.excludedSensitiveWords.contains(entry.word),
        ),
        isFalse,
      );
    });
  });
}
