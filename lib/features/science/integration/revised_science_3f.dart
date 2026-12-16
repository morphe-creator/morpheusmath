import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/integration/mid_sci_v2_duel_bank.dart';

import 'generated/revised_high_science_bank.dart';
import 'generated/biology_v7_duel_bank.dart';
import 'generated/earth22_general_duel_bank.dart';
import '../high_integrated/presentation/planet_assessment.dart';
import '../high_integrated/presentation/spectrum_assessment.dart';
import '../high_integrated/presentation/stars_assessment.dart';

abstract final class RevisedScience3F {
  static const courses = ['통합과학1', '통합과학2', '물리학', '화학', '생명과학', '지구과학'];

  static final _special = {
    'SCI1-06': spectrumAssessment.ox,
    'SCI1-07': starAssessment.ox,
    'SCI1-08': planetAssessment.ox,
  };
  static final _requiresFigure = RegExp(
    r'그림(?!자)|사진|도표|지도(?!자)|사료|다음\s*(?:표|그래프|자료)|이\s*(?:표|그래프|자료)',
  );

  static Iterable<String> unitsFor(String course) sync* {
    if (course == '생명과학') yield* biologyV7DuelBank.keys;
    if (course == '지구과학') yield* earth22GeneralDuelBank.keys;
    for (final entry in revisedHighScienceUnits.entries) {
      if (entry.value.course == course && itemsFor(entry.key).isNotEmpty) {
        yield entry.key;
      }
    }
  }

  static String? titleFor(String id) {
    if (biologyV7DuelBank[id] case final bio?) return bio.$1;
    if (earth22GeneralDuelBank[id] case final earth?) return earth.$1;
    final high = revisedHighScienceUnits[id];
    if (high != null && itemsFor(id).isNotEmpty) return high.title;
    for (final zone in MidSciV2DuelBank.zones()) {
      for (final unit in zone.children) {
        if (unit.id == id) return unit.titleKo;
      }
    }
    return null;
  }

  static bool owns(String id) =>
      MidSciV2DuelBank.owns(id) || itemsFor(id).isNotEmpty;

  static List<SciencePredictItem> itemsFor(String id) {
    if (biologyV7DuelBank[id] case final bio?) return bio.$2;
    if (earth22GeneralDuelBank[id] case final earth?) return earth.$2;
    if (MidSciV2DuelBank.owns(id)) return MidSciV2DuelBank.itemsFor(id);
    final special = _special[id];
    if (special != null) {
      return [
        for (final q in special)
          if (q.material == null && !_requiresFigure.hasMatch(q.prompt))
            SciencePredictItem(
              id: '$id-${q.id}',
              question: q.prompt,
              choices: const ['O · 맞다', 'X · 틀리다'],
              correctIndex: q.isTrue ? 0 : 1,
              why: q.explanation,
              keepChoiceOrder: true,
            ),
      ];
    }
    return [
      for (final item
          in revisedHighScienceUnits[id]?.items ?? const <SciencePredictItem>[])
        if (!_requiresFigure.hasMatch(item.question)) item,
    ];
  }
}
