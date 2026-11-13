import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/entitlement_sync_codec.dart';
import 'package:morpheusmath/features/korean/data/korean_dictation_sub_levels.dart';
import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_level_progress.dart';
import 'package:morpheusmath/features/korean/data/korean_word_listen_bank.dart';

/// 작은 단계로 나누기 전부터 내던 X-1 고정 20문제. 기록이 이어지도록 바뀌면 안 된다.
const _legacyFirstSubLevel = <int, List<String>>{
  2: [
    '가게', '고기', '기사', '까까', '나비', '도끼', '메모', '미로', '바지', '뽀뽀', //
    '세모', '시계', '얘기', '이마', '자세', '지하', '차비', '치아', '타조', '포기',
  ],
  3: [
    '가구', '거미', '귀', '누나', '도구', '라디오', '메시지', '미래', '보너스', '사다리', //
    '소개', '수도', '아내', '어깨', '우표', '재주', '주스', '치료', '토마토', '허리',
  ],
  4: [
    '가격', '결혼', '공장', '꽃', '농촌', '동네', '면', '반찬', '벽지', '빵', //
    '세상', '시장', '악당', '양쪽', '옥상', '잎', '조심', '쪽지', '코앞', '폭탄',
  ],
  5: [
    '가로등', '곤충', '그다음', '냉면', '도시락', '말투', '미용실', '벌금', '빗줄기', '선택', //
    '슛', '야옹이', '완성', '유령', '자동문', '정글', '지름길', '축복', '팬', '해적',
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('받아쓰기 작은 단계 목록', () {
    test('1단계는 하나, 2~5단계는 작은 단계 4개씩, 모두 17칸이다', () {
      expect(KoreanDictationSubLevels.subLevelCount(1), 1);
      for (var level = 2; level <= 5; level++) {
        expect(KoreanDictationSubLevels.subLevelCount(level), 4);
      }
      expect(KoreanDictationSubLevels.stageCount, 17);
    });

    test('목록 번호와 이름이 1, 2-1 … 5-4 순서로 이어진다', () {
      final labels = [
        for (final stage in KoreanDictationSubLevels.stages) stage.label,
      ];
      expect(labels.first, '1');
      expect(labels[1], '2-1');
      expect(labels.last, '5-${KoreanDictationSubLevels.subLevelCount(5)}');
      expect(labels.toSet(), hasLength(labels.length));
      expect(
        KoreanHangulActivity.levelCount(KoreanHangulActivity.dictation),
        KoreanDictationSubLevels.stageCount,
      );
      for (var level = 2; level <= 5; level++) {
        final count = KoreanDictationSubLevels.subLevelCount(level);
        expect(count, inInclusiveRange(3, 4), reason: '$level단계');
        for (var sub = 1; sub <= count; sub++) {
          final display = KoreanDictationSubLevels.displayIndexOf(level, sub);
          expect(
            KoreanDictationSubLevels.stageAt(display).label,
            '$level-$sub',
          );
        }
      }
    });

    test('새 작은 단계는 20개씩이고 단계마다 60~80개, 겹치는 정답이 없다', () {
      for (var level = 2; level <= 5; level++) {
        final all = [..._legacyFirstSubLevel[level]!];
        for (
          var sub = 2;
          sub <= KoreanDictationSubLevels.subLevelCount(level);
          sub++
        ) {
          final words = KoreanDictationSubLevels.wordsFor(level, sub);
          expect(words, hasLength(20), reason: '$level-$sub');
          all.addAll(words);
        }
        expect(all.length, inInclusiveRange(60, 80), reason: '$level단계');
        expect(all.toSet(), hasLength(all.length), reason: '$level단계 중복');
        expect(all, isNot(contains('책')), reason: '깨진 표제어로 보고된 낱말');
      }
    });
  });

  group('받아쓰기 작은 단계 문제', () {
    test('X-1은 예전 고정 20문제와 문항 id·낱말이 같다', () async {
      final entries = await KoreanFoundationVocabularyRepository.load();
      for (var level = 2; level <= 5; level++) {
        final dictationLevel = KoreanDictationLevel.values[level - 1];
        final legacy = KoreanWordListenBank.build(entries, dictationLevel);
        final first = KoreanWordListenBank.buildSubLevel(
          entries,
          dictationLevel,
          1,
        );
        expect(
          [for (final q in first) q.id],
          [
            for (var i = 1; i <= 20; i++)
              'word-l$level-${i.toString().padLeft(2, '0')}',
          ],
        );
        expect([for (final q in first) q.id], [for (final q in legacy) q.id]);
        expect(
          [for (final q in first) q.answer],
          _legacyFirstSubLevel[level],
          reason: '$level-1 낱말이 바뀌면 예전 기록과 이어지지 않는다',
        );
        expect(
          [for (final q in first) q.vocabularyId],
          [for (final q in legacy) q.vocabularyId],
        );
      }
    });

    test('작은 단계마다 20문제, 단계 안에서 정답·문항 id가 겹치지 않고 보기가 바르다', () async {
      final entries = await KoreanFoundationVocabularyRepository.load();
      for (var level = 2; level <= 5; level++) {
        final dictationLevel = KoreanDictationLevel.values[level - 1];
        final levelWords = entries
            .where((entry) => entry.recommendedLevel == dictationLevel)
            .map((entry) => entry.word)
            .toSet();
        final answers = <String>{};
        final ids = <String>{};
        for (
          var sub = 1;
          sub <= KoreanDictationSubLevels.subLevelCount(level);
          sub++
        ) {
          final bank = KoreanWordListenBank.buildSubLevel(
            entries,
            dictationLevel,
            sub,
          );
          expect(bank, hasLength(20), reason: '$level-$sub');
          if (sub > 1) {
            expect([
              for (final q in bank) q.answer,
            ], KoreanDictationSubLevels.wordsFor(level, sub));
          }
          for (final question in bank) {
            final where = '$level-$sub ${question.answer}';
            expect(question.levelNumber, level);
            expect(answers.add(question.answer), isTrue, reason: '중복 $where');
            expect(ids.add(question.id), isTrue, reason: 'id 중복 $where');
            expect(levelWords, contains(question.answer), reason: where);
            expect(question.choices.first, question.answer);
            expect(
              question.choices.toSet(),
              hasLength(question.choices.length),
              reason: where,
            );
            expect(
              question.choices.where((c) => c == question.answer),
              hasLength(1),
              reason: where,
            );
            if (level < 5) {
              expect(question.choices, hasLength(4), reason: where);
              for (final choice in question.choices.skip(1)) {
                expect(
                  levelWords,
                  contains(choice),
                  reason: '$where -> $choice',
                );
              }
            }
          }
        }
      }
    });
  });

  group('받아쓰기 작은 단계 진도', () {
    const activity = KoreanHangulActivity.dictation;

    test('작은 단계는 차례로 열리고 16/20 이상이어야 다음 칸이 열린다', () async {
      final progress = await KoreanHangulLevelProgress.load();
      int at(int level, int sub) =>
          KoreanDictationSubLevels.displayIndexOf(level, sub);
      expect(progress.isUnlocked(activity, at(1, 1)), isTrue);
      expect(progress.isUnlocked(activity, at(2, 1)), isFalse);

      await progress.record(
        activity: activity,
        level: at(1, 1),
        correct: 16,
        total: 20,
      );
      expect(progress.isUnlocked(activity, at(2, 1)), isTrue);
      expect(progress.isUnlocked(activity, at(2, 2)), isFalse);

      await progress.record(
        activity: activity,
        level: at(2, 1),
        correct: 15,
        total: 20,
      );
      expect(progress.isUnlocked(activity, at(2, 2)), isFalse);
      await progress.record(
        activity: activity,
        level: at(2, 1),
        correct: 16,
        total: 20,
      );
      expect(progress.isUnlocked(activity, at(2, 2)), isTrue);
      expect(progress.isUnlocked(activity, at(2, 3)), isFalse);

      // 열리지 않은 칸은 통과해도 기록하지 않는다(건너뛰기 없음).
      await progress.record(
        activity: activity,
        level: at(3, 1),
        correct: 20,
        total: 20,
      );
      expect(progress.isUnlocked(activity, at(3, 1)), isFalse);

      final last = KoreanDictationSubLevels.subLevelCount(2);
      for (var sub = 2; sub <= last; sub++) {
        await progress.record(
          activity: activity,
          level: at(2, sub),
          correct: 20,
          total: 20,
        );
      }
      // 2단계의 마지막 작은 단계를 통과하면 3-1이 열린다.
      expect(progress.isUnlocked(activity, at(3, 1)), isTrue);
      expect(progress.isUnlocked(activity, at(3, 2)), isFalse);
      expect(progress.clearedLevel(activity), at(2, last));

      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(StorageKeys.hangulLevelProgress)!;
      expect(
        saved,
        contains('"${KoreanHangulActivity.dictationSubLevelStorage}"'),
      );
    });

    test('예전 X단계 통과 기록은 X-1 통과로 이어지고, 예전에 열렸던 단계의 X-1은 열어 둔다', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.hangulLevelProgress: '{"dictation":2}',
      });
      final progress = await KoreanHangulLevelProgress.load();
      int at(int level, int sub) =>
          KoreanDictationSubLevels.displayIndexOf(level, sub);
      expect(progress.clearedLevel(activity), at(2, 1));
      expect(progress.isUnlocked(activity, at(2, 2)), isTrue);
      // 예전에 3단계가 열려 있었으므로 3-1도 열려 있다.
      expect(progress.isUnlocked(activity, at(3, 1)), isTrue);
      expect(progress.isUnlocked(activity, at(3, 2)), isFalse);

      // 새 기록이 생겨도 예전 기록은 그대로 인정된다.
      await progress.record(
        activity: activity,
        level: at(2, 2),
        correct: 18,
        total: 20,
      );
      expect(progress.clearedLevel(activity), at(2, 2));
      expect(progress.isUnlocked(activity, at(3, 1)), isTrue);
    });

    test('예전에 별로 연 단계도 X-1까지 열려 있다', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.hangulPaidLevelUnlock: '{"dictation":4}',
      });
      final progress = await KoreanHangulLevelProgress.load();
      expect(progress.clearedLevel(activity), 0);
      expect(
        progress.openThrough(activity),
        KoreanDictationSubLevels.displayIndexOf(4, 1),
      );
    });

    test('예전·새 받아쓰기 유료 열기 기록을 동기화에서 버리지 않는다', () {
      final normalized = EntitlementSyncCodec.normalizeHangulPaid({
        'dictation': 3,
        'dictation_sub': 7,
      });
      expect(normalized['dictation'], 3);
      expect(normalized['dictation_sub'], 7);
    });
  });
}
