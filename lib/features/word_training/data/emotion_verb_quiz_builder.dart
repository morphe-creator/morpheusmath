import 'dart:math';

import 'package:morpheusmath/features/word_training/data/cloze_surface_form.dart';
import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';

/// 감정동사 — 예문 빈칸 + 필기 입력 퀴즈 생성
class EmotionVerbQuizBuilder {
  EmotionVerbQuizBuilder({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<WordQuizQuestion> build({
    required WordTheme theme,
    required int count,
    required WordVocabMode vocabMode,
  }) {
    final items = _expandPool(theme, vocabMode);
    if (items.isEmpty) return [];

    final shuffled = List<_ClozeItem>.from(items)..shuffle(_random);
    return shuffled
        .take(count.clamp(1, shuffled.length))
        .map(
          (item) => WordQuizQuestion(
            themeId: theme.id,
            promptKo: item.meaningKo,
            correctEn: item.correctSurface,
            choices: const [],
            quizType: WordQuizType.clozeHandwriting,
            clozeSentence: item.cloze.sentence,
            exampleKo: item.cloze.exampleKo,
            targetLemma: item.lemma,
            vocabMode: vocabMode,
            pos: item.cloze.agreement.wordClass,
          ),
        )
        .toList();
  }

  List<_ClozeItem> _expandPool(WordTheme theme, WordVocabMode mode) {
    final out = <_ClozeItem>[];
    for (final rich in theme.richGroups) {
      final cloze = rich.cloze;
      if (cloze == null) continue;

      final targets = <({String en, String ko})>[];
      targets.add((en: rich.essentialEn, ko: rich.essentialKo));
      if (mode == WordVocabMode.synonym || mode == WordVocabMode.all) {
        for (final s in rich.synonyms) {
          targets.add((en: s.en, ko: s.ko));
        }
      }
      if (mode == WordVocabMode.antonym || mode == WordVocabMode.all) {
        for (final a in rich.antonyms) {
          targets.add((en: a.en, ko: a.ko));
        }
      }

      for (final t in targets) {
        // blank_form + 문장 문맥(will/to/did…) 우선 — agreement만으로 returns 등을 강요하지 않음
        final surface = ClozeSurfaceForm.surfaceForTarget(
          lemma: t.en,
          essentialLemma: rich.essentialEn,
          cloze: cloze,
        );
        out.add(
          _ClozeItem(
            lemma: t.en,
            meaningKo: t.ko,
            correctSurface: surface,
            cloze: cloze,
          ),
        );
      }
    }
    return out;
  }
}

class _ClozeItem {
  const _ClozeItem({
    required this.lemma,
    required this.meaningKo,
    required this.correctSurface,
    required this.cloze,
  });

  final String lemma;
  final String meaningKo;
  final String correctSurface;
  final WordClozeData cloze;
}