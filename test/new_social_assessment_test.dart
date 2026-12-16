import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/subunit_assessment_reward.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/domain/new_social_assessment.dart';
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';

void main() {
  final unit = socialIntegratedById(NewSocialAssessment.pilotUnitId)!;
  final items = NewSocialAssessment.pilotOf(unit);
  final answers = items.map<int?>((item) => item.correctIndex).toList();

  bool eligible(List<int?> submitted) => NewSocialAssessment.isFullySubmittedS(
    expected: items,
    items: items,
    answers: submitted,
  );

  test(
    'uses ten legacy exam questions and retains source text and table cells',
    () {
      expect(items, hasLength(10));
      for (final item in items) {
        final old = unit.examQuestions.singleWhere((q) => q.id == item.id);
        expect(item.question, contains(old.prompt));
        expect(item.choices, old.choices);
        expect(item.correctIndex, old.answerIndex);
        if (old.source != null) expect(item.question, contains(old.source!));
        if (old.hasSourceTable) {
          expect(item.tables.single.headers, old.sourceTable.first);
          expect(item.tables.single.rows, old.sourceTable.skip(1).toList());
        }
      }
      final tableQuestion = unit.practiceQuestions.singleWhere(
        (q) => q.id == 'INT2-01-R-007',
      );
      final table = NewSocialAssessment.adapt(tableQuestion).tables.single;
      expect(table.headers, tableQuestion.sourceTable.first);
      expect(table.rows, tableQuestion.sourceTable.skip(1).toList());
      expect(
        NewSocialAssessment.pilotOf(socialIntegratedById('INT2-02')!),
        isEmpty,
      );
    },
  );

  test('only a full perfect submission in the expected set earns a roll', () {
    expect(eligible(answers), isTrue);
    expect(eligible([null, ...answers.skip(1)]), isFalse);
    expect(
      eligible([
        (answers.first! + 1) % items.first.choices.length,
        ...answers.skip(1),
      ]),
      isFalse,
    );
    expect(eligible(answers.take(1).toList()), isFalse);
    expect(
      NewSocialAssessment.isFullySubmittedS(
        expected: items,
        items: [items.first, ...items.take(items.length - 1)],
        answers: answers,
      ),
      isFalse,
    );
  });

  test('the pilot uses the existing same-or-higher content-grade rule', () {
    final grade = NewSocialAssessment.pilotContentGrade;
    expect(isEligibleForGradeReward(grade, 9), isTrue);
    expect(isEligibleForGradeReward(grade, 10), isTrue);
    expect(isEligibleForGradeReward(grade, 11), isFalse);
    expect(
      NewSocialAssessment.rewardKey(
        unit.id,
        NewSocialAssessment.pilotKind,
        NewSocialAssessment.pilotSetId,
      ),
      'new_social_assessment::INT2-01::schoolExam::v1',
    );
  });

  test('S reward kind follows difficulty: basic = shard, applied and above = orb', () {
    expect(
      SubunitAssessmentRewards.kindOf(SubunitAssessmentTier.basic),
      SubunitAssessmentRewardKind.shard,
    );
    expect(
      SubunitAssessmentRewards.kindOf(SubunitAssessmentTier.applied),
      SubunitAssessmentRewardKind.orb,
    );
    expect(
      SubunitAssessmentRewards.kindOf(SubunitAssessmentTier.advanced),
      SubunitAssessmentRewardKind.orb,
    );
    expect(
      NewSocialAssessment.tierOf(NewSocialAssessmentKind.schoolExam),
      SubunitAssessmentTier.basic,
    );
    expect(
      NewSocialAssessment.tierOf(NewSocialAssessmentKind.csatStyle),
      SubunitAssessmentTier.applied,
    );
    expect(SubunitAssessmentRewards.earnedText(SubunitAssessmentTier.basic, 2), contains('파편'));
    expect(SubunitAssessmentRewards.earnedText(SubunitAssessmentTier.applied, 1), contains('구슬'));
    expect(SubunitAssessmentRewards.earnedText(SubunitAssessmentTier.applied, 0), isEmpty);
  });

  test('applied-tier S gives one orb once and no shard; imperfect gives nothing', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    const kind = NewSocialAssessmentKind.csatStyle;

    expect(
      await NewSocialAssessment.claimPilot(
        container: container,
        unit: unit,
        items: items,
        answers: [null, ...answers.skip(1)],
        kind: kind,
      ),
      0,
    );
    expect(container.read(horongOrbControllerProvider).balance, 0);

    expect(
      await NewSocialAssessment.claimPilot(
        container: container,
        unit: unit,
        items: items,
        answers: answers,
        kind: kind,
      ),
      SubunitAssessmentRewards.orbAmount,
    );
    expect(
      container.read(horongOrbControllerProvider).balance,
      SubunitAssessmentRewards.orbAmount,
    );
    expect(container.read(starlightShardControllerProvider).balance, 0);

    expect(
      await NewSocialAssessment.claimPilot(
        container: container,
        unit: unit,
        items: items,
        answers: answers,
        kind: kind,
      ),
      0,
    );
    expect(
      container.read(horongOrbControllerProvider).balance,
      SubunitAssessmentRewards.orbAmount,
    );
  });
}
