import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 범위 종합 모의시험 공통 출제.
abstract final class CurriculumExam {
  CurriculumExam._();

  static const questionCounts = [10, 20, 30];

  static int yellowStarCost(int questionCount) =>
      StarEconomy.rangeExamYellowCost(questionCount);

  static int cappedCount(int requested, int available) {
    if (requested <= 0 || available <= 0) return 0;
    return requested < available ? requested : available;
  }

  static List<SciencePredictItem> pick(
    List<SciencePredictItem> pool,
    int requested, {
    Random? random,
  }) {
    final n = cappedCount(requested, pool.length);
    if (n <= 0) return const [];
    final copy = List<SciencePredictItem>.of(pool)..shuffle(random ?? Random());
    return copy.sublist(0, n);
  }
}

class CurriculumExamScope {
  const CurriculumExamScope({
    required this.id,
    required this.titleKo,
    this.subtitleKo = '',
  });

  final String id;
  final String titleKo;
  final String subtitleKo;
}

/// 설정·결과 화면의 학습소 톤.
enum CurriculumExamTheme { ink, cosmic, paper }

class CurriculumExamSetupArgs {
  const CurriculumExamSetupArgs({
    required this.titleKo,
    required this.subtitleKo,
    required this.theme,
    required this.accent,
    required this.scopes,
    required this.poolOf,
    required this.category,
    required this.actionLabel,
    required this.contentId,
    required this.mapRoute,
    this.backdropOf,
    this.onFinished,
  });

  final String titleKo;
  final String subtitleKo;
  final CurriculumExamTheme theme;
  final Color accent;
  final List<CurriculumExamScope> scopes;
  final List<SciencePredictItem> Function(Set<String> scopeIds) poolOf;
  final String? Function(Set<String> scopeIds)? backdropOf;
  final StarLedgerCategory category;
  final String actionLabel;
  final String contentId;
  final String mapRoute;
  final void Function(List<SciencePredictItem> items, List<int?> answers)?
  onFinished;
}

class CurriculumExamSessionArgs {
  const CurriculumExamSessionArgs({
    required this.titleKo,
    required this.theme,
    required this.accent,
    required this.items,
    required this.mapRoute,
    this.backdropAsset,
    this.setupExtra,
    this.onFinished,
    this.revealAnswersDuringExam = true,
    this.showItemReviewDetails = false,
    this.reviewFigureAssets = const {},
    this.wrongNoteSubjectOf,
    this.timeLimit,
  });

  final String titleKo;
  final CurriculumExamTheme theme;
  final Color accent;
  final List<SciencePredictItem> items;
  final String mapRoute;
  final String? backdropAsset;
  final CurriculumExamSetupArgs? setupExtra;
  final bool revealAnswersDuringExam;
  final bool showItemReviewDetails;
  final Map<String, String> reviewFigureAssets;
  final String? Function(SciencePredictItem)? wrongNoteSubjectOf;
  // Opt-in only: ordinary practice and existing assessments stay unchanged.
  final Duration? timeLimit;
  final void Function(List<SciencePredictItem> items, List<int?> answers)?
  onFinished;
}
