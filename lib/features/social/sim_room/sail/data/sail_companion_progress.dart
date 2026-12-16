import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SailCompanionRank {
  c(50, 'C'),
  b(100, 'B'),
  a(300, 'A');

  const SailCompanionRank(this.minimum, this.label);
  final int minimum;
  final String label;
  SailCompanionRank? get next =>
      this == a ? null : SailCompanionRank.values[index + 1];
}

class SailCompanionProgress {
  const SailCompanionProgress(this.points, this.source, this.ability);
  static const notConnected = SailCompanionProgress(0, null, '대표 능력치');
  final int points;
  final String? source;
  final String ability;
  int get score => (50 + points).clamp(50, 999);
  SailCompanionRank get rank =>
      SailCompanionRank.values.lastWhere((rank) => score >= rank.minimum);

  static int pointsFor(MathGrade? grade) => switch (grade) {
    MathGrade.s => 5,
    MathGrade.a => 3,
    MathGrade.b => 2,
    MathGrade.c => 1,
    _ => 0,
  };

  /// Reads active local learning records. A best result is counted once
  /// even when the basic and advanced versions have separate score IDs.
  static Map<String, SailCompanionProgress> read(SharedPreferences prefs) {
    final mathUnits = <String, int>{};
    for (final entry in TrainingScoreRepository(
      prefs,
    ).getAllBestRecords().entries) {
      final points = pointsFor(entry.value.grade);
      if (points == 0) continue;
      final level = findSkillLevel(entry.key);
      if (level == null || level.kind != SkillLevelKind.normal) continue;
      final id = level.advancedOf ?? level.id;
      final base = findSkillLevel(id);
      if (base == null || !base.implemented || base.isAdvanced) continue;
      final old = mathUnits[base.id] ?? 0;
      if (points > old) mathUnits[base.id] = points;
    }
    final math = mathUnits.values.fold<int>(0, (sum, points) => sum + points);
    final english = WordScoreRepository(prefs)
        .getAllBestRecords()
        .entries
        .where((e) => RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(e.key))
        .fold<int>(0, (sum, e) => sum + pointsFor(e.value.grade));
    return {
      'accountant': SailCompanionProgress(math, '수학', '정산력'),
      'sailor': SailCompanionProgress(math, '수학', '적재 관리'),
      'guard': SailCompanionProgress(math, '수학', '위험 판단'),
      'negotiator': SailCompanionProgress(english, '영어 어휘', '교섭력'),
      'secretary': const SailCompanionProgress(0, null, '정보판단력'),
      'navigator': const SailCompanionProgress(0, null, '항로 판단'),
    };
  }
}
