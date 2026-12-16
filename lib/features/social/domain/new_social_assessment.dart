import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/subunit_assessment_reward.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum NewSocialAssessmentKind { schoolExam, csatStyle }

/// Each eligible assessment is a fixed, explicitly reviewed set.
abstract final class NewSocialAssessment {
  static const pilotUnitId = 'INT2-01';
  static const pilotKind = NewSocialAssessmentKind.schoolExam;
  static const pilotSetId = 'v1';
  static const pilotContentGrade = 10;
  static const pilotIds = [
    'INT2-01-P-001',
    'INT2-01-P-002',
    'INT2-01-P-003',
    'INT2-01-P-004',
    'INT2-01-P-005',
    'INT2-01-P-012',
    'INT2-01-P-013',
    'INT2-01-P-014',
    'INT2-01-P-015',
    'INT2-01-P-016',
  ];

  /// 평가 종류 → 소단원평가 공용 난이도. 내신형은 기본, 수능형은 응용 이상.
  static SubunitAssessmentTier tierOf(NewSocialAssessmentKind kind) =>
      switch (kind) {
        NewSocialAssessmentKind.schoolExam => SubunitAssessmentTier.basic,
        NewSocialAssessmentKind.csatStyle => SubunitAssessmentTier.applied,
      };

  static SciencePredictItem adapt(SocialQuestion question) {
    final source = question.source;
    return SciencePredictItem(
      id: question.id,
      question: source == null || source.trim().isEmpty
          ? question.prompt
          : '$source\n\n${question.prompt}',
      choices: question.choices,
      correctIndex: question.answerIndex,
      why: question.explanation,
      keepChoiceOrder: true,
      tables: [
        if (question.sourceTable.isNotEmpty)
          ScienceTheoryTable(
            headers: question.sourceTable.first,
            rows: question.sourceTable.skip(1).toList(growable: false),
          ),
      ],
    );
  }

  static List<SciencePredictItem> pilotOf(SocialIntegratedUnit unit) {
    if (unit.id != pilotUnitId) return const [];
    final byId = {
      for (final question in unit.examQuestions) question.id: question,
    };
    final result = <SciencePredictItem>[];
    for (final id in pilotIds) {
      final q = byId[id];
      if (q == null ||
          q.prompt.trim().isEmpty ||
          q.choices.length < 2 ||
          q.answerIndex < 0 ||
          q.answerIndex >= q.choices.length ||
          q.choices.any((choice) => choice.trim().isEmpty) ||
          q.sourceTable.any(
            (row) => row.length != q.sourceTable.first.length || row.isEmpty,
          )) {
        return const [];
      }
      result.add(adapt(q));
    }
    return List.unmodifiable(result);
  }

  static bool isFullySubmittedS({
    required List<SciencePredictItem> expected,
    required List<SciencePredictItem> items,
    required List<int?> answers,
  }) {
    if (expected.length < 2 ||
        items.length != expected.length ||
        answers.length != expected.length)
      return false;
    final expectedById = {for (final item in expected) item.id: item};
    final seen = <String>{};
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final canonical = expectedById[item.id];
      if (canonical == null ||
          !seen.add(item.id) ||
          answers[i] != canonical.correctIndex)
        return false;
    }
    return true;
  }

  static String rewardKey(
    String unitId,
    NewSocialAssessmentKind kind,
    String setId,
  ) => 'new_social_assessment::${unitId}::${kind.name}::$setId';

  /// Keep the zero-drop consumption separate so other callers' replay
  /// rules and the shared wallet representation do not change.
  static Future<int> claimPilot({
    required ProviderContainer container,
    required SocialIntegratedUnit unit,
    required List<SciencePredictItem> items,
    required List<int?> answers,
    NewSocialAssessmentKind kind = pilotKind,
  }) async {
    if (!isFullySubmittedS(
      expected: pilotOf(unit),
      items: items,
      answers: answers,
    ))
      return 0;
    final prefs = container.read(sharedPreferencesProvider);
    if (!GradeRewardPolicy.eligible(prefs, pilotContentGrade)) return 0;
    final key = rewardKey(pilotUnitId, kind, pilotSetId);
    final consumed = '${key}::consumed';
    if (prefs.getBool(consumed) == true) return 0;
    if (!await prefs.setBool(consumed, true)) return 0;
    // 기본 난이도 S = 별빛 파편 추첨, 응용 이상 S = 호롱의 구슬(공용 규칙).
    if (SubunitAssessmentRewards.kindOf(tierOf(kind)) ==
        SubunitAssessmentRewardKind.orb) {
      final ok = await container
          .read(horongOrbControllerProvider.notifier)
          .earn(
            SubunitAssessmentRewards.orbAmount,
            reason: SubunitAssessmentRewards.orbReason,
            dedupeKey: key,
          );
      return ok ? SubunitAssessmentRewards.orbAmount : 0;
    }
    return container
        .read(starlightShardControllerProvider.notifier)
        .claimDrop(
          grade: 'S',
          reason: 'new_social_assessment',
          dedupeKey: key,
          contentGrade: pilotContentGrade,
        );
  }
}
