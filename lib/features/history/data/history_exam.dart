import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_wrong_repository.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_map_eras.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 한국사 모의시험 출제. 기존 연습문제만 쓰고 보기 순서는 원본 그대로 둔다.
abstract final class HistoryExam {
  HistoryExam._();

  static const questionCounts = CurriculumExam.questionCounts;

  /// 트리에 속한 대단원(존). 학습 지도와 같은 순서.
  static List<ScienceMapZone> zonesOf(HistoryTree tree) {
    final byId = <String, ScienceMapZone>{
      for (final zone in HistoryForest.zones) zone.id: zone,
    };
    return [
      for (final id in tree.zoneIds)
        if (byId[id] != null) byId[id]!,
    ];
  }

  /// 선택한 존의 연습문제. 문항 id 기준으로 중복을 한 번만 넣는다.
  static List<SciencePredictItem> practicePool({
    required HistoryTree tree,
    required Iterable<String> zoneIds,
  }) {
    final allowed = zoneIds.toSet();
    final seen = <String>{};
    final out = <SciencePredictItem>[];
    for (final zone in zonesOf(tree)) {
      if (!allowed.contains(zone.id)) continue;
      final topics = <String>{};
      for (final level in zone.levels) {
        if (!level.isPractice) continue;
        topics.add(HistoryForest.topicIdOf(level.id));
      }
      for (final topic in topics) {
        for (final item in HistoryPractice.rawForTopic(topic)) {
          if (item.id.isEmpty || !seen.add(item.id)) continue;
          out.add(item);
        }
      }
    }
    return out;
  }

  /// 요청한 문항 수. 풀이 더 적으면 있는 만큼만.
  static int cappedCount(int requested, int available) =>
      CurriculumExam.cappedCount(requested, available);

  /// 풀에서 무작위로, 중복 없이 [requested]개(또는 가능한 만큼)를 뽑는다.
  static List<SciencePredictItem> pick(
    List<SciencePredictItem> pool,
    int requested, {
    Random? random,
  }) =>
      CurriculumExam.pick(pool, requested, random: random);

  static CurriculumExamSetupArgs setupArgs(HistoryTree tree) {
    String? backdropOf(Set<String> ids) {
      for (final zone in zonesOf(tree)) {
        if (!ids.contains(zone.id)) continue;
        final era = historyMapEraOfZone(zone.id);
        if (era != null) return era.backdropAsset;
      }
      final eras = tree.mapEras;
      return eras.isNotEmpty ? eras.first.backdropAsset : null;
    }

    return CurriculumExamSetupArgs(
      titleKo: '${tree.titleKo} 모의시험',
      subtitleKo: '대단원을 고르고, 기존 연습문제에서 출제합니다.',
      theme: CurriculumExamTheme.ink,
      accent: const Color(0xFFFFD54F),
      scopes: [
        for (final zone in zonesOf(tree))
          CurriculumExamScope(
            id: zone.id,
            titleKo: zone.titleKo,
            subtitleKo: zone.subtitleKo,
          ),
      ],
      poolOf: (ids) => practicePool(tree: tree, zoneIds: ids),
      backdropOf: backdropOf,
      category: StarLedgerCategory.historyLesson,
      actionLabel: '${tree.titleKo} 모의시험',
      contentId: 'history-exam-${tree.name}',
      mapRoute: AppRoutes.historyTraining,
      onFinished: (items, answers) {
        unawaited(
          HistoryWrongRepository.applyExam(
            classroom: tree == HistoryTree.standard
                ? HistoryWrongClassroom.standard
                : HistoryWrongClassroom.foundation,
            items: items,
            answers: answers,
          ),
        );
      },
    );
  }
}

/// 모의시험 본 화면으로 넘기는 출제 결과.
class HistoryExamSessionArgs {
  const HistoryExamSessionArgs({
    required this.tree,
    required this.zoneIds,
    required this.items,
    required this.requestedCount,
  });

  final HistoryTree tree;
  final List<String> zoneIds;
  final List<SciencePredictItem> items;
  final int requestedCount;
}

HistoryTree historyExamTreeFromName(String? name) {
  for (final tree in HistoryTree.values) {
    if (tree.name == name) return tree;
  }
  return HistoryTree.foundation;
}
