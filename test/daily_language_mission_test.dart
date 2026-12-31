import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_mission_pools.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/horong_daily_mission_box_screen.dart';
import 'package:morpheusmath/features/horong_mission/presentation/daily_language_mission.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';

EntranceSubjectResult _result(LearnerGradeChoice grade) => EntranceSubjectResult(
  score: 80, verdict: judgeEntranceVerdict(onLevelCorrect: 80, onLevelTotal: 100),
  areas: const [], startStep: EntranceStartStep(grade: grade), completedAt: DateTime(2026,12,30),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final day = DateTime(2026, 12, 30);
  test('Korean reading uses current grade-stage catalog, no unrelated unit', () {
    for (final grade in LearnerGradeChoice.values.where((g) => g != LearnerGradeChoice.none)) {
      final questions = currentKoreanReadingMission(grade: grade, day: day);
      expect(questions.length, 5, reason: grade.name);
      final allowed = {
        for (final unit in StagedReadingCatalog.allUnits)
          if (missionReadingStages(grade).contains(unit.stage))
            for (final q in unit.questions) q.id,
      };
      expect(questions.every((q) => allowed.contains(q.id) && q.material != null && q.hint == null), isTrue);
      expect(questions.map((q) => q.id).toSet().length, 5);
    }
  });
  test('reviewed English reading 160 catalog is grade-specific', () async {
    for (final grade in LearnerGradeChoice.values.where((g) => g.isElementary)) {
      final questions = await currentElementaryEnglishReadingMission(bundle: rootBundle, grade: grade, day: day);
      expect(questions.length, 5, reason: grade.name);
      expect(questions.every((q) => q.id.startsWith('ER${grade.index+1}-') && q.material != null && q.hint == null), isTrue);
    }
    expect(await currentElementaryEnglishReadingMission(bundle: rootBundle, grade: LearnerGradeChoice.h1, day: day), isEmpty);
  });
  test('Korean mission labels indicate actual scope; no grade means no fallback', () async {
    final state = const EntranceExamState().withCompleted(EntranceSubject.korean, _result(LearnerGradeChoice.e3));
    final missing = await loadHorongMissionPools(state: state);
    expect(missing.vocab, isEmpty);
    expect(missing.nonfiction, isEmpty);
    final current = await loadHorongMissionPools(state: state, grade: LearnerGradeChoice.e3);
    expect(current.vocab.single.levelId, 'mission-koreanVocab');
    expect(current.nonfiction.single.levelId, 'mission-koreanNonfiction');
  });
  testWidgets('new mission envelope cannot claim completion manually', (tester) async {
    var manual = 0;
    for (final (kind, subject, id) in [
      (HorongMissionKind.arithmetic, EntranceSubject.math, 'elab:1:e1'),
      (HorongMissionKind.vocab, EntranceSubject.korean, 'mission-koreanVocab'),
      (HorongMissionKind.english, EntranceSubject.english, 'mission-englishReading'),
      (HorongMissionKind.science, EntranceSubject.science, 'sci'),
      (HorongMissionKind.social, EntranceSubject.social, 'soc'),
    ]) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: HorongMissionEnvelopeCard(
        slot: HorongDailyMissionSlot(kind:kind, levelId:id, titleKo:'학습', subject:subject),
        onOpen: () {}, onDone: () {manual++;},
      ))));
      expect(find.text('완료했어요'), findsNothing);
    }
    expect(manual, 0);
  });
}
