import 'dart:async';

import 'package:morpheusmath/features/history/data/history_wrong_repository.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 중등 세계사 모의시험. 대단원 연습문제를 SciencePredictItem으로 옮긴다.
abstract final class HistoryWorldExam {
  HistoryWorldExam._();

  static SciencePredictItem toPredictItem(SocialQuestion question) {
    return SciencePredictItem(
      id: question.id,
      question: question.prompt,
      choices: question.choices,
      correctIndex: question.answerIndex,
      why: question.explanation,
      keepChoiceOrder: true,
    );
  }
  /// 화면에 섞여 나온 보기 순서를 그대로 오답노트에 남긴다.
  static SciencePredictItem facedPredictItem(
    SocialQuestion question,
    List<int> order,
  ) {
    final choices = [
      for (final index in order)
        if (index >= 0 && index < question.choices.length) question.choices[index],
    ];
    final correct = order.indexOf(question.answerIndex);
    return SciencePredictItem(
      id: question.id,
      question: question.prompt,
      choices: choices,
      correctIndex: correct >= 0 ? correct : question.answerIndex,
      why: question.explanation,
      keepChoiceOrder: true,
    );
  }

  static HistoryWrongLabels labelsForUnit(String unitId) {
    final unit = historyWorldById(unitId);
    return HistoryWrongLabels(
      topicId: unitId,
      topicTitleKo: unit?.title ?? '세계사',
      zoneId: unit?.areaTitle ?? 'world',
      zoneTitleKo: unit?.areaTitle ?? '세계사',
    );
  }


  static List<CurriculumExamScope> scopesOf() => [
        for (final area in historyWorldAreas)
          CurriculumExamScope(
            id: area.id,
            titleKo: area.title,
            subtitleKo: area.subtitle,
          ),
      ];

  static List<SciencePredictItem> practicePool(Iterable<String> areaIds) {
    final allowed = areaIds.toSet();
    final seen = <String>{};
    final out = <SciencePredictItem>[];
    for (final area in historyWorldAreas) {
      if (!allowed.contains(area.id)) continue;
      for (final unit in area.units) {
        for (final question in unit.practiceQuestions) {
          if (question.id.isEmpty ||
              question.choices.isEmpty ||
              !seen.add(question.id)) {
            continue;
          }
          out.add(toPredictItem(question));
        }
      }
    }
    return out;
  }

  static CurriculumExamSetupArgs setupArgs() {
    return CurriculumExamSetupArgs(
      titleKo: '$historyWorldLabelKo 모의시험',
      subtitleKo: '대단원을 고르고, 기존 연습문제에서 출제합니다.',
      theme: CurriculumExamTheme.paper,
      accent: SocialStudyChrome.seal,
      scopes: scopesOf(),
      poolOf: practicePool,
      category: StarLedgerCategory.historyLesson,
      actionLabel: '$historyWorldLabelKo 모의시험',
      contentId: 'history-world-exam',
      mapRoute: AppRoutes.historyWorld,
      onFinished: (items, answers) {
        unawaited(
          HistoryWrongRepository.applyExam(
            classroom: HistoryWrongClassroom.world,
            items: items,
            answers: answers,
          ),
        );
      },
    );
  }
}
