import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/new_social_assessment.dart';
import 'package:morpheusmath/features/social/domain/social_reviewed_exam_bank.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('통합사회 29개 단원 개념 자료와 600개 실전을 모두 불러온다', () async {
    final expected = {
      for (var i = 1; i <= 12; i++) 'INT1-${i.toString().padLeft(2, '0')}',
      for (var i = 1; i <= 16; i++) 'INT2-${i.toString().padLeft(2, '0')}',
      'INT2-07B',
    };
    expect(SocialReviewedExamBank.assetByUnit.keys.toSet(), expected);
    final unique = <String>{};
    var individuallyExplained = 0;
    for (final id in expected) {
      final plan = socialConceptPlan(id);
      expect(plan, isNotNull, reason: id);
      expect(
        plan!.steps.expand((s) => s.beats).any((b) => b.figure != null),
        isTrue,
        reason: id,
      );
      for (final stage in NewSocialAssessmentKind.values) {
        final items = await SocialReviewedExamBank.load(id, stage);
        expect(
          items,
          hasLength(id == 'INT2-01' ? 20 : 10),
          reason: '$id/${stage.name}',
        );
        for (final q in items) {
          expect(unique.add(q.id), isTrue, reason: q.id);
          expect(q.why.trim().isNotEmpty, isTrue, reason: q.id);
          if (q.wrongReasons != null) individuallyExplained++;
        }
      }
    }
    expect(unique, hasLength(600));
    expect(individuallyExplained, greaterThanOrEqualTo(260));
  });
}
