import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/science/domain/science_accuracy_grading.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('연습 정답률은 100=S, 90=A 로 내려간다', () {
    expect(ScienceAccuracyGrading.gradeFromPercent(100), 'S');
    expect(ScienceAccuracyGrading.gradeFromPercent(90), 'A');
    expect(ScienceAccuracyGrading.gradeFromPercent(89), 'B');
    expect(ScienceAccuracyGrading.gradeFromPercent(80), 'B');
    expect(ScienceAccuracyGrading.gradeFromPercent(70), 'C');
    expect(ScienceAccuracyGrading.gradeFromPercent(69), 'D');
    expect(ScienceAccuracyGrading.starsFromPercent(100), 3);
    expect(ScienceAccuracyGrading.starsFromPercent(90), 3);
    expect(ScienceAccuracyGrading.starsFromPercent(80), 2);
    expect(ScienceAccuracyGrading.starsFromPercent(70), 1);
    expect(ScienceAccuracyGrading.starsFromPercent(0), 0);
  });

  test('개념 별은 예제 맞춘 개수이고 3칸이다', () {
    expect(ScienceAccuracyGrading.starsFromQuizCorrect(0), 0);
    expect(ScienceAccuracyGrading.starsFromQuizCorrect(2), 2);
    expect(ScienceAccuracyGrading.starsFromQuizCorrect(3), 3);
    expect(ScienceAccuracyGrading.starsFromQuizCorrect(5), 3);
  });

  test('과학 점수는 최고 기록만 남긴다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = ScienceScoreRepository(prefs);
    const theory = ScienceLevel(
      id: 'P-ME-C1-01-T',
      unitIndex: 1,
      kind: ScienceNodeKind.theory,
      titleKo: '힘의 느낌',
      subtitleKo: '',
      goalKo: '',
      playable: true,
    );
    const practice = ScienceLevel(
      id: 'P-ME-C1-01-P',
      unitIndex: 1,
      kind: ScienceNodeKind.practice,
      titleKo: '힘의 느낌',
      subtitleKo: '',
      goalKo: '',
      playable: true,
    );

    await repo.saveTheoryBest(levelId: theory.id, correct: 2, total: 3);
    await repo.saveTheoryBest(levelId: theory.id, correct: 1, total: 3);
    expect(repo.starsForLevel(theory), 2);
    await repo.saveTheoryBest(levelId: theory.id, correct: 3, total: 3);
    expect(repo.starsForLevel(theory), 3);

    await repo.savePracticeBest(levelId: practice.id, correct: 16, total: 20);
    expect(repo.letterGradeForLevel(practice), 'B');
    expect(repo.starsForLevel(practice), 2);
    await repo.savePracticeBest(levelId: practice.id, correct: 15, total: 20);
    expect(repo.letterGradeForLevel(practice), 'B');
    await repo.savePracticeBest(levelId: practice.id, correct: 20, total: 20);
    expect(repo.letterGradeForLevel(practice), 'S');
    expect(repo.starsForLevel(practice), 3);
    expect(repo.letterGradeForLevel(theory), isNull);
    expect(PhysicsForest.allLevels, isNotEmpty);
  });
}
