import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/settings/presentation/settings_sheet.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // 복구 서비스까지 테스트 컴파일 경로에 포함해 동기화 코드의 타입 오류를 잡는다.
  test('복구 서비스가 컴파일된다', () {
    expect(CloudSyncService.pushDebounce, isNotNull);
    expect(showSettingsSheet, isNotNull);
  });

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('서버 수학 최고기록은 로컬보다 좋을 때만 복원한다', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = TrainingScoreRepository(prefs);

    await repo.recordIfBest('M-EQ-01', 60);
    await repo.mergeStoredRecords({
      'M-EQ-01': {'score': 90, 'grade': 'a'},
      'M-EQ-02': {'score': 70, 'grade': 's'},
    });
    await repo.mergeStoredRecords({
      'M-EQ-01': {'score': 40, 'grade': 'c'},
    });

    expect(repo.getBestScore('M-EQ-01'), 90);
    expect(repo.getBestScore('M-EQ-02'), 70);
    expect(prefs.getString(StorageKeys.mathBestScores), isNotNull);
  });

  test('고등·고등 심화 레벨도 동일한 점수 저장소에 기록된다', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = TrainingScoreRepository(prefs);

    await repo.recordIfBest('H-EQ-01', 95, grade: MathGrade.a);
    await repo.recordIfBest('ADV-EQ-01', 88, grade: MathGrade.b);

    expect(findSkillLevel('H-EQ-01')?.gradeBand, GradeBand.high);
    expect(findSkillLevel('ADV-EQ-01')?.gradeBand, GradeBand.high);
    expect(repo.getBestScore('H-EQ-01'), 95);
    expect(repo.getBestScore('ADV-EQ-01'), 88);
  });

  test('단어·문법·과학 기록도 서버 기록을 복원한다', () async {
    final prefs = await SharedPreferences.getInstance();
    final words = WordScoreRepository(prefs);
    final grammar = GrammarScoreRepository(prefs);
    final science = ScienceScoreRepository(prefs);

    await words.mergeStoredRecords({'theme-1': {'score': 80}});
    await grammar.mergeStoredRecords({
      'G-01': {'score': 75, 'correct': 3, 'total': 4},
    });
    await grammar.mergeTheoryCompletedIds(['G-T-01']);
    await science.mergeStoredRecords({
      'S-01': {'correct': 8, 'total': 10, 'percent': 80},
    });

    expect(words.getAllBestRecords()['theme-1']?.score, 80);
    expect(grammar.getAllBestRecords()['G-01']?.score, 75);
    expect(grammar.exportTheoryCompletedIds(), contains('G-T-01'));
    expect(science.getAllBestRecords()['S-01']?.percent, 80);
  });
}
