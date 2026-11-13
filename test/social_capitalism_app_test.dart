import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/data/social_assessment.dart';
import 'package:morpheusmath/features/social/data/social_manuscript_files.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';

void main() {
  test('07B keeps old IDs, follows 07, and joins the same assessment', () {
    final u = socialIntegrated2ById('INT2-07B')!;
    expect(socialIntegrated1Units.length + socialIntegrated2Units.length, 29);
    expect(socialIntegrated2Next('INT2-07')!.id, u.id);
    expect(socialIntegrated2Next(u.id)!.id, 'INT2-08');
    expect(u.number, 8);
    expect(socialIntegrated2Areas[2].units.length, 4);
    final mid = socialAssessmentUnits(SocialAssessmentKind.midterm, SocialBook.int2);
    expect(mid.map((e) => e.id), containsAll(['INT2-07', 'INT2-07B', 'INT2-09']));
    expect(mid.map((e) => e.id), isNot(contains('INT2-10')));
    expect(socialAssessmentUnits(SocialAssessmentKind.finalExam, SocialBook.int2).first.id, 'INT2-11');
    for (final stage in LessonStage.values) {
      for (var old = 8; old <= 16; old++) {
        expect(LessonStarPolicy.entryCost(chapterNumber: old + 1, stage: stage, stageBestStars: 0, treeUnlocked: false),
          LessonStarPolicy.entryCost(chapterNumber: old, stage: stage, stageBestStars: 0, treeUnlocked: false));
      }
    }
  });
  test('new manuscript answers, supplements and assets are preserved', () {
    final u = socialIntegrated2ById('INT2-07B')!;
    expect(u.sections.length, 6);
    expect(u.glossary.length, 12);
    expect(u.thinkingSteps.length, 5);
    expect(u.usesDualNotes, isTrue);
    expect(u.conceptQuestions.map((q)=>q.answerIndex).toList(), [0,1,0,1,0,1,0,0,1,0,2,4]);
    expect(u.practiceQuestions.map((q)=>q.answerIndex).toList(), [0,0,1,0,1,1,0,1,0,1,1,0,1,0,0,0,1,0,1,1]);
    expect(u.examQuestions.map((q)=>q.answerIndex).toList(), [3,1,4,0,2,1]);
    expect(u.examQuestions[2].prompt, contains('갑:'));
    expect(u.examQuestions[3].prompt, contains('(가) 시기:'));
    final ids=<String>{};
    for (final unit in socialIntegrated2Units) {
      for (final q in [...unit.conceptQuestions,...unit.practiceQuestions,...unit.examQuestions]) {
        expect(ids.add(q.id), isTrue, reason:q.id);
        expect(q.answerIndex, inInclusiveRange(0,q.choices.length-1));
        expect(q.explanation.trim(), isNotEmpty);
      }
    }
    for (final pair in [('06',6),('07',4),('08',3)]) {
      final qs=socialIntegrated2ById('INT2-${pair.$1}')!.conceptQuestions.where((q)=>q.group=='보충 확인');
      expect(qs.length,pair.$2);
    }
    for (final ext in ['pdf','docx']) {
      for (final kind in ['개념','문제은행','실전문제']) {
        expect(File('assets/social/int2/INT2-07B_$kind.$ext').existsSync(),isTrue);
      }
    }
    expect(socialInt2Manuscripts['INT2-07B'],hasLength(3));
  });
}
