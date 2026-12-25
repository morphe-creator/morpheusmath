import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_grade.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';

void main() {
  group('StagedReadingCatalog philosophy', () {
    test('단원·평가·문항 수가 맞다', () {
      expect(StagedReadingCatalog.fields, [
        StagedReadingField.philosophy,
        StagedReadingField.science,
        StagedReadingField.people,
        StagedReadingField.arts,
        StagedReadingField.socialScience,
        StagedReadingField.technology,
      ]);
      expect(StagedReadingCatalog.unitCount, 181);
      expect(StagedReadingCatalog.examCount, 14);
      expect(StagedReadingCatalog.questionCount, 1209);
      expect(StagedReadingCatalog.stagesFor('philosophy'), [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
      ]);
    });

    test('단계마다 단원 12개와 통합 평가 2개가 있다', () {
      const expectedQuestions = {
        1: 80,
        2: 80,
        3: 92,
        4: 92,
        5: 116,
        6: 116,
        7: 116,
      };
      for (var stage = 1; stage <= 7; stage++) {
        final units = StagedReadingCatalog.regularUnits('philosophy', stage);
        final exams = StagedReadingCatalog.exams('philosophy', stage);
        expect(units.length, 12, reason: '$stage단계 단원');
        expect(exams.length, 2, reason: '$stage단계 평가');
        final questions = [
          ...units,
          ...exams,
        ].fold<int>(0, (sum, unit) => sum + unit.questions.length);
        expect(questions, expectedQuestions[stage], reason: '$stage단계 문항');
      }
    });

    test('모든 문항이 사지선다이고 정답 인덱스가 살아 있다', () {
      var answers = <int, int>{0: 0, 1: 0, 2: 0, 3: 0};
      for (final unit in StagedReadingCatalog.unitsFor(field: 'philosophy')) {
        expect(unit.field, 'philosophy');
        expect(unit.fieldLabelKo, '철학');
        expect(unit.id, startsWith('SR-philosophy-'));
        expect(unit.questions, isNotEmpty);
        if (!unit.isExam) {
          expect(unit.storyParagraphs, isNotEmpty, reason: unit.id);
          expect(unit.explainParagraphs, isNotEmpty, reason: unit.id);
          expect(unit.philosophers, isNotEmpty, reason: unit.id);
        }
        for (final question in unit.questions) {
          expect(question.choices.length, 4, reason: question.id);
          expect(
            question.answerIndex,
            inInclusiveRange(0, 3),
            reason: question.id,
          );
          answers[question.answerIndex] =
              (answers[question.answerIndex] ?? 0) + 1;
        }
      }
      for (final count in answers.values) {
        expect(count, greaterThan(0));
      }
    });

    test('통합 평가 문항은 진단용으로 표시되어 있다', () {
      final questions = StagedReadingCatalog.diagnosticQuestions(
        field: 'philosophy',
        stages: {1, 2, 3, 4, 5, 6, 7},
      );
      expect(questions.length, 140);
      expect(questions.every((q) => q.diagnosticEligible), isTrue);
    });
  });

  group('field-aware keys and routes', () {
    test('진도 키와 경로에 분야가 들어간다', () {
      const unitId = 'SR-philosophy-S1-01';
      expect(
        StagedReadingProgress.chapterKey(field: 'philosophy', unitId: unitId),
        'philosophy|$unitId',
      );
      expect(
        StagedReadingRoutes.fieldOf('philosophy'),
        '/nonfiction-training/staged/philosophy',
      );
      expect(
        StagedReadingRoutes.stageOf('philosophy', 3),
        '/nonfiction-training/staged/philosophy/stage/3',
      );
      expect(
        StagedReadingRoutes.quizOf('philosophy', unitId),
        '/nonfiction-training/staged/philosophy/unit/$unitId/quiz',
      );
    });

    test('학년과 권장 단계가 맞다', () {
      expect(StagedReadingGrade.recommendedStages(LearnerGradeChoice.e1), {1});
      expect(StagedReadingGrade.recommendedStages(LearnerGradeChoice.e4), {
        2,
        3,
      });
      expect(StagedReadingGrade.recommendedStages(LearnerGradeChoice.e6), {
        4,
        5,
      });
      expect(StagedReadingGrade.recommendedStages(LearnerGradeChoice.m1), {6});
      expect(StagedReadingGrade.recommendedStages(LearnerGradeChoice.m3), {7});
      expect(
        StagedReadingGrade.recommendedStages(LearnerGradeChoice.h1),
        isEmpty,
      );
    });
  });
}
