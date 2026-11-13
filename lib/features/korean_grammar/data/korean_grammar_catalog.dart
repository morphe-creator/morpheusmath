import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_pages_a.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_pages_ph.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_pages_wd.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_pages_wd_b.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_pages_st.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_pages_dc.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_pages_or.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_pages_hs.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_pending.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

class KoreanGrammarPages {
  KoreanGrammarPages._();

  static List<ScienceDualPage> forLevelId(String levelId) =>
      forTopic(KoreanGrammarForest.topicIdOf(levelId));

  static List<ScienceDualPage> forTopic(String id) {
    final filled = switch (id) {
      'KG-PH-01' => KoreanGrammarPagesA.phonemeSystem,
      'KG-PH-02' => KoreanGrammarPagesPh.consonant,
      'KG-PH-03' => KoreanGrammarPagesPh.vowel,
      'KG-PH-04' => KoreanGrammarPagesPh.fourKinds,
      'KG-PH-05' => KoreanGrammarPagesPh.replacement,
      'KG-PH-06' => KoreanGrammarPagesPh.dropAddMerge,
      'KG-WD-01' => KoreanGrammarPagesWd.morpheme,
      'KG-WD-02' => KoreanGrammarPagesWd.rootAffix,
      'KG-WD-03' => KoreanGrammarPagesWd.simplexComplex,
      'KG-WD-04' => KoreanGrammarPagesWdB.compoundCut,
      'KG-WD-05' => KoreanGrammarPagesWdB.oneWordMeaning,
      'KG-WD-06' => KoreanGrammarPagesWdB.wordRelations,
      'KG-WD-07' => KoreanGrammarPagesWdB.posNounVerb,
      'KG-WD-08' => KoreanGrammarPagesWdB.modifierParticle,
      'KG-ST-01' => KoreanGrammarPagesSt.mainParts,
      'KG-ST-02' => KoreanGrammarPagesSt.modifiers,
      'KG-ST-03' => KoreanGrammarPagesSt.structure,
      'KG-ST-04' => KoreanGrammarPagesSt.endingHonorTense,
      'KG-ST-05' => KoreanGrammarPagesSt.voiceNegation,
      'KG-ST-06' => KoreanGrammarPagesSt.quotation,
      'KG-DC-01' => KoreanGrammarPagesDc.situation,
      'KG-DC-02' => KoreanGrammarPagesDc.cohesion,
      'KG-DC-03' => KoreanGrammarPagesDc.kinds,
      'KG-OR-01' => KoreanGrammarPagesOr.twoAxes,
      'KG-OR-02' => KoreanGrammarPagesOr.saiDueum,
      'KG-OR-03' => KoreanGrammarPagesOr.spacing,
      'KG-OR-04' => KoreanGrammarPagesOr.standardRoman,
      'KG-HS-01' => KoreanGrammarPagesHs.periodSources,
      'KG-HS-02' => KoreanGrammarPagesHs.medievalSound,
      'KG-HS-03' => KoreanGrammarPagesHs.medievalGrammar,
      'KG-HS-04' => KoreanGrammarPagesHs.modernChange,
      _ => const <ScienceDualPage>[],
    };
    if (filled.isNotEmpty) return filled;
    final cover = KoreanGrammarForest.byId('$id-T');
    return koreanGrammarPendingPages(cover?.titleKo ?? id);
  }
}
