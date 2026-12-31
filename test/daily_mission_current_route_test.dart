import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_new_lab_math_adapter.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_mission_pools.dart';
import 'package:morpheusmath/features/horong_mission/domain/mid_daily_mission.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

EntranceSubjectResult resultFor(LearnerGradeChoice grade, {String? id}) =>
    EntranceSubjectResult(
      score: 80,
      verdict: judgeEntranceVerdict(onLevelCorrect: 80, onLevelTotal: 100),
      areas: const [],
      startStep: EntranceStartStep(grade: grade),
      completedAt: DateTime(2026, 12, 30),
      firstMissionLevelId: id,
    );

void main() {
  test('lobby math pool uses real current units rather than legacy diagnostic IDs', () async {
    for (final grade in [LearnerGradeChoice.e1, LearnerGradeChoice.e6, LearnerGradeChoice.h1]) {
      final state = const EntranceExamState().withCompleted(
        EntranceSubject.math, resultFor(grade, id: 'M-ADD-01'),
      );
      final pools = await loadHorongMissionPools(state: state, grade: grade);
      expect(pools.math, isNotEmpty);
      for (final unit in pools.math) {
        expect(parseEntranceNewLabLevelId(unit.levelId), isNotNull);
        expect(unit.levelId, startsWith('elab:'));
      }
      final box = generateHorongDailyMissionBox(
        state: state, day: DateTime(2026, 12, 30), pools: pools,
      );
      expect(box.slotOf(HorongMissionKind.arithmetic)?.levelId, startsWith('elab:'));
      expect(box.slotOf(HorongMissionKind.recommended)?.levelId, isNot('M-ADD-01'));
    }
  });

  test('middle subject picker exposes all five core subjects', () {
    expect(MidStudySubject.values.every((s) => s.ready), isTrue);
  });

  test('English diagnostic unlock creates current mission slot', () async {
    const grade = LearnerGradeChoice.h1;
    final state = const EntranceExamState().withCompleted(EntranceSubject.english, resultFor(grade));
    final pools = await loadHorongMissionPools(state: state, grade: grade);
    final box = generateHorongDailyMissionBox(state: state, day: DateTime(2026, 12, 30), pools: pools);
    expect(box.slotOf(HorongMissionKind.english)?.subject, EntranceSubject.english);
    expect(box.slotOf(HorongMissionKind.english)?.levelId, 'mission-englishVocab');
  });
}
