import 'dart:math';

import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_homework.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';

/// 국어 어휘학습소의 낱말 묶음을 대결용 객관식 문항으로 변환한다.
///
/// 어휘학습소의 필기·뜻 고르기 화면과 달리 대결에서는 모든 참가자가
/// 같은 객관식 문항을 보므로, 뜻을 제시하고 낱말을 고르게 한다.
abstract final class DuelKoreanVocabularyQuestionFactory {
  DuelKoreanVocabularyQuestionFactory._();

  static List<DuelQuestion> build({
    required String stageId,
    required List<KoreanVocabularyTrainingEntry> entries,
    required Random rng,
  }) {
    final found = KoreanVocabularyHomework.findUnit(entries, stageId);
    if (found == null) return const [];

    final unitEntries = _uniqueWords(found.unit.entries);
    if (unitEntries.isEmpty) return const [];
    final allEntries = _uniqueWords(entries);
    final sameBand = allEntries
        .where((entry) => entry.band == found.band)
        .toList(growable: false);

    final out = <DuelQuestion>[];
    for (var index = 0; index < unitEntries.length; index++) {
      final entry = unitEntries[index];
      final distractors = <String>[];
      _takeDistractors(
        source: sameBand,
        answer: entry.word,
        target: distractors,
        rng: rng,
      );
      if (distractors.length < 3) {
        _takeDistractors(
          source: allEntries,
          answer: entry.word,
          target: distractors,
          rng: rng,
        );
      }
      if (distractors.length < 3) continue;

      out.add(
        DuelQuestion(
          id: 'korean-vocab:$stageId:$index',
          prompt: '다음 뜻에 알맞은 낱말은?\n${entry.shortMeaning}',
          sentence: [
            if (entry.partOfSpeech.trim().isNotEmpty)
              '품사: ${entry.partOfSpeech.trim()}',
            '예문: ${entry.exampleSentence}',
          ].join('\n'),
          options: [entry.word, ...distractors],
          correctIndex: 0,
        ),
      );
    }
    return out;
  }

  static List<KoreanVocabularyTrainingEntry> _uniqueWords(
    Iterable<KoreanVocabularyTrainingEntry> source,
  ) => KoreanVocabularyTrainingRepository.uniqueWords(source);

  static void _takeDistractors({
    required Iterable<KoreanVocabularyTrainingEntry> source,
    required String answer,
    required List<String> target,
    required Random rng,
  }) {
    final candidates = source
        .where((entry) => entry.word != answer && !target.contains(entry.word))
        .toList()
      ..shuffle(rng);
    for (final entry in candidates) {
      target.add(entry.word);
      if (target.length == 3) return;
    }
  }
}
