import 'dart:math';

import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_choice_order.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_pending.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice_ph.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice_wd.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice_st.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice_dc.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice_or.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice_hs.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice_review.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 종류가 다른 것, 분석이 옳은 것, 성분·자릿수, 표기 vs 발음.
/// 문항·선지는 Word 내용정리·총괄평가에서 복원했다.
class KoreanGrammarPractice {
  KoreanGrammarPractice._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(KoreanGrammarForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) {
    final items = switch (id) {
      'KG-PH-01' => phonemeSystemPractice,
      'KG-PH-02' => consonantSystemPractice,
      'KG-PH-03' => vowelSystemPractice,
      'KG-PH-04' => changeFourPractice,
      'KG-PH-05' => replacementPractice,
      'KG-PH-06' => dropAddMergePractice,
      'KG-WD-01' => morphemePractice,
      'KG-WD-02' => rootAffixPractice,
      'KG-WD-03' => simplexComplexPractice,
      'KG-WD-04' => compoundCutPractice,
      'KG-WD-05' => oneWordMeaningPractice,
      'KG-WD-06' => wordRelationsPractice,
      'KG-WD-07' => posNounVerbPractice,
      'KG-WD-08' => modifierParticlePractice,
      'KG-ST-01' => mainPartsPractice,
      'KG-ST-02' => modifiersPractice,
      'KG-ST-03' => structurePractice,
      'KG-ST-04' => endingHonorTensePractice,
      'KG-ST-05' => voiceNegationPractice,
      'KG-ST-06' => quotationPractice,
      'KG-DC-01' => discourseSituationPractice,
      'KG-DC-02' => cohesionPractice,
      'KG-DC-03' => discourseKindsPractice,
      'KG-OR-01' => twoAxesPractice,
      'KG-OR-02' => saiDueumPractice,
      'KG-OR-03' => spacingPractice,
      'KG-OR-04' => standardRomanPractice,
      'KG-HS-01' => periodSourcesPractice,
      'KG-HS-02' => medievalSoundPractice,
      'KG-HS-03' => medievalGrammarPractice,
      'KG-HS-04' => modernChangePractice,
      'KG-PH-R1' => phReview1,
      'KG-PH-R2' => phReview2,
      'KG-WD-R1' => wdReview1,
      'KG-WD-R2' => wdReview2,
      'KG-ST-R1' => stReview1,
      'KG-ST-R2' => stReview2,
      'KG-DC-R1' => dcReview1,
      'KG-DC-R2' => dcReview2,
      'KG-OR-R1' => orReview1,
      'KG-OR-R2' => orReview2,
      'KG-HS-R1' => hsReview1,
      'KG-HS-R2' => hsReview2,
      _ => koreanGrammarPendingPractice(id),
    };
    return [
      for (final item in items)
        _balancedItem(KoreanGrammarChoiceOrder.apply(item)),
    ];
  }

  /// 한 번 풀기(시도)용 사본. 보기 자리를 시도마다 새로 섞는다.
  /// 화면은 이 목록을 시도가 끝날 때까지 들고 있어야 한다(다시 그려도 같은 자리).
  /// 순서 고정 문항([SciencePredictItem.keepChoiceOrder])은 원고 순서 그대로다.
  /// 채점은 돌려받은 사본의 correctIndex로 하므로 정답 대응이 유지된다.
  static List<SciencePredictItem> attemptForLevelId(
    String levelId, {
    Random? random,
  }) {
    final rng = random ?? Random();
    return [for (final item in forLevelId(levelId)) item.shuffledChoices(rng)];
  }

  /// 대결처럼 섞지 않고 쓰는 곳을 위한 고정 배치(정답 칸을 id 해시로 고르게 돌림).
  static SciencePredictItem _balancedItem(SciencePredictItem item) {
    if (item.choices.isEmpty || item.keepChoiceOrder) return item;
    var stableHash = 0;
    for (final codeUnit in item.id.codeUnits) {
      stableHash = (stableHash * 31 + codeUnit) & 0x7fffffff;
    }
    final targetIndex = stableHash % item.choices.length;
    final shift =
        (targetIndex - item.correctIndex + item.choices.length) %
        item.choices.length;
    if (shift == 0) return item;
    final choices = [
      ...item.choices.sublist(item.choices.length - shift),
      ...item.choices.sublist(0, item.choices.length - shift),
    ];
    final reasons = item.wrongReasons;
    final n = item.choices.length;
    return SciencePredictItem(
      id: item.id,
      question: item.question,
      choices: choices,
      correctIndex: targetIndex,
      why: item.why,
      whyPoints: item.whyPoints,
      imageAsset: item.imageAsset,
      sceneAsset: item.sceneAsset,
      tables: item.tables,
      wrongReasons: reasons == null
          ? null
          : [for (var i = 0; i < n; i++) reasons[(i - shift + n) % n]],
    );
  }
}
