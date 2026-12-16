import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 통합사회 묶음 복습. 세계사 [HistoryWorldExam]과 같이 SocialQuestion을 모의시험 문항으로 옮긴다.
abstract final class SocialIntegratedExam {
  SocialIntegratedExam._();

  static SciencePredictItem toPredictItem(SocialQuestion question) {
    final source = question.source?.trim() ?? '';
    final prompt = question.prompt.trim();
    final sourceRows = question.sourceTable;
    return SciencePredictItem(
      id: question.id,
      question: source.isEmpty || prompt.contains(source)
          ? prompt
          : '$source\n\n$prompt',
      tables: [
        if (sourceRows.isNotEmpty)
          ScienceTheoryTable(
            headers: List.unmodifiable(sourceRows.first),
            rows: sourceRows
                .skip(1)
                .map((r) => List<String>.unmodifiable(r))
                .toList(growable: false),
          ),
      ],
      choices: question.choices,
      correctIndex: question.answerIndex,
      why: question.explanation,
      keepChoiceOrder: true,
    );
  }

  static List<SciencePredictItem> practicePool({
    required Iterable<SocialIntegratedUnit> units,
    required Iterable<String> unitIds,
  }) {
    final allowed = unitIds.toSet();
    final seen = <String>{};
    final out = <SciencePredictItem>[];
    for (final unit in units) {
      if (!allowed.contains(unit.id)) continue;
      for (final question in unit.practiceQuestions) {
        if (question.id.isEmpty ||
            question.choices.isEmpty ||
            !seen.add(question.id)) {
          continue;
        }
        out.add(toPredictItem(question));
      }
    }
    return out;
  }

  static CurriculumExamSetupArgs setupArgsForUnits({
    required String titleKo,
    required String subtitleKo,
    required List<SocialIntegratedUnit> units,
    required List<String> unitIds,
    required String contentId,
    required String mapRoute,
  }) {
    final byId = {for (final unit in units) unit.id: unit};
    final scoped = [
      for (final id in unitIds)
        if (byId[id] != null) byId[id]!,
    ];
    return CurriculumExamSetupArgs(
      titleKo: titleKo,
      subtitleKo: subtitleKo,
      theme: CurriculumExamTheme.paper,
      accent: SocialStudyChrome.seal,
      scopes: [
        for (final unit in scoped)
          CurriculumExamScope(
            id: unit.id,
            titleKo: unit.title,
            subtitleKo: unit.areaTitle,
          ),
      ],
      poolOf: (ids) => practicePool(units: scoped, unitIds: ids),
      category: StarLedgerCategory.socialLesson,
      actionLabel: titleKo,
      contentId: contentId,
      mapRoute: mapRoute,
    );
  }

  static List<SocialIntegratedUnit> unitsOfBook(String subjectId) {
    if (subjectId == 'social.integrated1') return socialIntegrated1Units;
    if (subjectId == 'social.integrated2') return socialIntegrated2Units;
    return const [];
  }
}
