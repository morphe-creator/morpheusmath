import 'package:morpheusmath/features/nonfiction/data/generated/nonfiction_units.g.dart';
import 'package:morpheusmath/features/nonfiction/data/generated/eastern_nonfiction_units.g.dart';
import 'package:morpheusmath/features/nonfiction/data/generated/eastern_medieval_nonfiction_units.g.dart';
import 'package:morpheusmath/features/nonfiction/data/generated/eastern_modern_nonfiction_units.g.dart';
import 'package:morpheusmath/features/nonfiction/data/generated/eastern_contemporary_nonfiction_units.g.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';

abstract final class NonfictionCatalog {
  static const List<NonfictionUnit> units = [
    ...kNonfictionUnits,
    ...kEasternNonfictionUnits,
    ...kEasternMedievalNonfictionUnits,
    ...kEasternModernNonfictionUnits,
    ...kEasternContemporaryNonfictionUnits,
  ];

  static const int unitCount = 61;

  static List<NonfictionUnit> unitsIn(
    NonfictionEra era, {
    NonfictionTradition? tradition,
  }) => [
    for (final unit in units)
      if (unit.era == era && (tradition == null || unit.tradition == tradition))
        unit,
  ];

  static List<NonfictionUnit> unitsFor(NonfictionTradition tradition) => [
    for (final unit in units)
      if (unit.tradition == tradition) unit,
  ];

  /// 입학진단·일일미션은 동양철학 문항 검수를 마친 뒤 별도로 연다.
  static List<NonfictionUnit> get diagnosticUnits =>
      unitsFor(NonfictionTradition.western);

  static List<NonfictionUnit> get missionUnits => diagnosticUnits;

  static NonfictionUnit? byId(String id) {
    for (final unit in units) {
      if (unit.id == id) return unit;
    }
    return null;
  }

  /// 같은 철학 계보 안의 진도 번호.
  static int chapterNumber(String id) {
    final unit = byId(id);
    if (unit == null) return 1;
    final branch = unitsFor(unit.tradition);
    final index = branch.indexWhere((candidate) => candidate.id == id);
    return index < 0 ? 1 : index + 1;
  }

  static NonfictionUnit? previousOf(String id) {
    final unit = byId(id);
    if (unit == null) return null;
    final branch = unitsFor(unit.tradition);
    final index = branch.indexWhere((candidate) => candidate.id == id);
    if (index <= 0) return null;
    return branch[index - 1];
  }

  static int questionTotal() {
    var n = 0;
    for (final unit in units) {
      n += unit.checkQuestions.length + unit.passageQuestions.length;
    }
    return n;
  }

  static String answerKey(NonfictionUnit unit, NonfictionLayer layer) {
    final questions = unit.questionsFor(layer);
    const marks = '①②③④⑤';
    final buf = StringBuffer();
    for (final question in questions) {
      if (question.answerIndex >= 0 && question.answerIndex < 5) {
        buf.write(marks[question.answerIndex]);
      } else {
        buf.write('?');
      }
    }
    return buf.toString();
  }
}
