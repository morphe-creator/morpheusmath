import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/presentation/reviewed_social_worksheet.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/features/social/domain/social_reviewed_exam_bank.dart';
import 'package:morpheusmath/features/social/domain/new_social_assessment.dart';
import 'package:morpheusmath/features/worksheet_export/src/model/worksheet_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'reviewed INT1 worksheet keeps live item IDs, tables and answer keys',
    () async {
      const id = 'INT1-02';
      final pass = reviewedSocialPass(
        courseId: 'test',
        title: '통합사회1',
        titles: const {id: '시험'},
      );
      final items = await SocialReviewedExamBank.load(
        id,
        NewSocialAssessmentKind.csatStyle,
      );
      final questions = [
        for (final item in items)
          reviewedSocialExamProblem(item, WorksheetDifficulty.hard),
      ];
      final worksheet = reviewedSocialWorksheet(
        subject: pass,
        plan: socialConceptPlan(id)!,
        accent: Colors.blue,
        problems: questions,
      );
      expect(worksheet.id, id);
      expect(pass.unitIds, [id]);
      expect(questions.map((q) => q.sourceLabel), items.map((q) => q.id));
      expect(
        questions.map((q) => q.answerIndex),
        items.map((q) => q.correctIndex),
      );
      expect(questions.any((q) => q.materials.isNotEmpty), isTrue);
      expect(worksheet.explanation, isNotEmpty);
    },
  );
}
