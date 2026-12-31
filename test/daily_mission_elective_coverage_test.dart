import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_new_lab_math_adapter.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_mission_pools.dart';
import 'package:morpheusmath/features/horong_mission/presentation/daily_subject_mission_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const stages = [PracticeStage.evidence, PracticeStage.practicalOne, PracticeStage.practicalTwo, PracticeStage.ox];
  void check(List<AssessmentItem> items, String id) {
    final candidates = selectElectiveMissionQuestions(items,31);
    expect(candidates.length, 5, reason: id);
    for (final q in candidates) {
      expect(q.correctOption!, inInclusiveRange(0, q.options.length - 1), reason: id);
    }
  }
  test('all 175 science elective chapters load through live reviewed loader', () async {
    final assets = (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
    expect(missionScienceElectives.length, 11);
    var count = 0;
    for (final scope in missionScienceElectives.values) {
      final folder = scope.$2;
      final ids = assets.where((k) => k.startsWith(folder) && k.endsWith('.practice.txt')).map((k) => k.substring(folder.length,k.length - '.practice.txt'.length)).where((id) => assets.contains(folder + id + '.txt')).toList();
      expect(ids, isNotEmpty, reason: scope.$1);
      for (final id in ids) {
        final loaded = await loadPhysics22Unit(rootBundle, id, assets);
        check([for (final stage in stages) ...loaded.items(stage, round: 31)], id);
        count++;
      }
    }
    expect(count, 175);
  });
  test('all 254 social elective chapters load through live reviewed loader', () async {
    expect(missionSocialElectives.length, 19);
    var count = 0;
    for (final course in missionSocialElectives) {
      expect(isSocialElectiveAvailable(course), isTrue, reason: course);
      final chapters = await loadSocialElectiveCatalog(rootBundle, course);
      expect(chapters, isNotEmpty, reason: course);
      for (final chapter in chapters) {
        final loaded = await loadSocialElectiveUnit(rootBundle, course, chapter.id);
        check([for (final stage in stages) ...loaded.items(stage, round: 31)], chapter.id);
        count++;
      }
    }
    expect(count, 254);
  });
  test('high3 legacy diagnosis presents explicit current subject chooser; current scope stays exact', () async {
    const grade = LearnerGradeChoice.h3;
    EntranceExamState state(String id) => const EntranceExamState().withCompleted(EntranceSubject.math, EntranceSubjectResult(score: 80, verdict: judgeEntranceVerdict(onLevelCorrect: 80, onLevelTotal: 100), areas: const [], startStep: const EntranceStartStep(grade: grade), completedAt: DateTime(2026,12,30), firstMissionLevelId:id));
    final missing = await loadHorongMissionPools(state: state('M-ADD-01'), grade: grade);
    expect(missing.math.single.levelId, 'mission-highMathScope');
    final subjects = entranceHighMathSubjectsFor(grade);
    expect(subjects.length, 3);
    for (final subject in subjects) {
      final units = entranceNewLabUnitsFor(grade:grade, subject:subject);
      expect(units, isNotEmpty);
      final current = await loadHorongMissionPools(state:state(entranceNewLabLevelId(12,units.first.id)), grade:grade);
      expect(current.math, isNotEmpty);
      expect(current.math.every((u) => entranceHighMathSubjectOfLevel(u.levelId)==subject), isTrue);
    }
  });
}
