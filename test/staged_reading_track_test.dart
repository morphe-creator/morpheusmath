import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_labels.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';

void main() {
  group('StagedReadingTrack', () {
    test('초등은 1~5단계, 중등은 6~7단계다', () {
      expect(StagedReadingTrack.elementary.stages, {1, 2, 3, 4, 5});
      expect(StagedReadingTrack.middle.stages, {6, 7});
      expect(StagedReadingTrack.ofStage(5), StagedReadingTrack.elementary);
      expect(StagedReadingTrack.ofStage(6), StagedReadingTrack.middle);
    });

    test('학생에게 보이는 이름에 내부 코드가 없다', () {
      expect(StagedReadingTrack.elementary.labelKo, '초등독해 훈련소');
      expect(StagedReadingTrack.middle.labelKo, '중등독해 훈련소');
      expect(NonfictionLabels.highSchoolTraining, '고등 비문학 훈련소');
      expect(NonfictionLabels.treePass, '비문학 학습 자유이용권');
      expect(
        StagedReadingTrack.elementary.labelKo,
        isNot(contains('elementary')),
      );
      expect(
        NonfictionLabels.treePassEffect,
        isNot(contains('nonfiction_tree')),
      );
      expect(NonfictionLabels.highSchoolTraining, isNot(contains('PH-')));
    });

    test('학년과 출발 등급으로 입구를 고른다', () {
      expect(
        StagedReadingTrack.ofGrade(LearnerGradeChoice.e4),
        StagedReadingTrack.elementary,
      );
      expect(
        StagedReadingTrack.ofGrade(LearnerGradeChoice.m1),
        StagedReadingTrack.middle,
      );
      expect(
        StagedReadingTrack.ofGrade(LearnerGradeChoice.m3),
        StagedReadingTrack.middle,
      );
      expect(
        StagedReadingTrack.resolve(
          placement: const StagedReadingPlacement(
            field: 'philosophy',
            startStage: 6,
            pace: StagedReadingPace.steady,
          ),
          grade: LearnerGradeChoice.e4,
        ),
        StagedReadingTrack.middle,
      );
    });

    test('경로에 입구를 붙이고 진도 키 형식은 그대로다', () {
      expect(
        StagedReadingRoutes.rootOf(track: StagedReadingTrack.elementary),
        '/nonfiction-training/staged?track=elementary',
      );
      expect(
        StagedReadingRoutes.fieldOf(
          'philosophy',
          track: StagedReadingTrack.middle,
        ),
        '/nonfiction-training/staged/philosophy?track=middle',
      );
      expect(
        StagedReadingRoutes.fieldOf('philosophy'),
        '/nonfiction-training/staged/philosophy',
      );
      expect(
        StagedReadingRoutes.trainingOf(track: StagedReadingTrack.elementary),
        '/nonfiction-training/staged/philosophy?track=elementary',
      );
      expect(
        StagedReadingRoutes.trainingOf(track: StagedReadingTrack.middle),
        '/nonfiction-training/staged/philosophy?track=middle',
      );
      final unit = StagedReadingCatalog.regularUnits('philosophy', 1).first;
      expect(unit.id, startsWith('SR-'));
    });
  });
}
