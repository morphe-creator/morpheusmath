import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/science/domain/science_accuracy_grading.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/sail_companion_stats.dart';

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
  const SailCompanionProgress(this.points, this.source, this.ability, {this.sCount = 0});
  static const notConnected = SailCompanionProgress(0, null, '대표 능력치');
  final int points;
  final String? source;
  final String ability;

  /// 연결 과목에서 받은 S등급 개수(동료 능력치 +1씩).
  final int sCount;
  int get score => (50 + points).clamp(50, 999);
  SailCompanionRank get rank =>
      SailCompanionRank.values.lastWhere((rank) => score >= rank.minimum);

  /// 학습 S 보너스(+N, 상한 있음).
  int get studyBonus => sailCompanionStudyBonus(sCount);

  /// 기본 능력치 + 학습 S 보너스.
  int get stat => sailCompanionStat(sCount);

  /// 외형 등급(C 고용 → S 4개 B → S 8개 A).
  String get grade => sailCompanionGrade(sCount);

  static int pointsFor(MathGrade? grade) => switch (grade) {
    MathGrade.s => 5,
    MathGrade.a => 3,
    MathGrade.b => 2,
    MathGrade.c => 1,
    _ => 0,
  };

  /// 직군 id → 연결 과목 S등급 개수(엔진 계산용).
  static Map<String, int> sCounts(Map<String, SailCompanionProgress> all) => {
    for (final e in all.entries) e.key: e.value.sCount,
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
    final mathS = mathUnits.values.where((p) => p >= 5).length;
    final words = WordScoreRepository(prefs)
        .getAllBestRecords()
        .entries
        .where((e) => RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(e.key))
        .toList();
    final english = words.fold<int>(0, (sum, e) => sum + pointsFor(e.value.grade));
    final englishS = words.where((e) => e.value.grade == MathGrade.s).length;
    final science = ScienceScoreRepository(prefs).getAllBestRecords().values.where((r) => r.total > 0).toList();
    final scienceS = science.where((r) => ScienceAccuracyGrading.gradeFromPercent(r.percent) == 'S').length;
    final grammar = GrammarScoreRepository(prefs).getAllBestRecords().values.where((r) => r.total > 0).toList();
    // 바이올렛(정보 품질)은 영문법만이 아니라 국어·영어 읽기·정보 해석으로
    // 자라요. 기존 영문법 S(90점 이상)는 그대로 보존하고, 국어문법·비문학·
    // 단계별 읽기의 연습/실전 3별 단원을 S등급으로 함께 세요.
    // 영어 읽기 전용 S등급 저장소는 확인되지 않아 지어내지 않았어요.
    final grammarS = grammar.where((r) => r.score >= 90).length;
    final readingChapters = <String>{};
    for (final e in LessonMasteryStore(prefs).snapshot().entries) {
      if (e.value < 3) continue;
      final parts = e.key.split('|');
      if (parts.length < 3) continue;
      final track = parts.first;
      final stage = parts.last;
      if (stage == 'concept') continue; // 읽기 완료 자동 3별은 제외
      if (track == 'koreanGrammar' ||
          track == 'nonfiction' ||
          track == 'stagedReading') {
        readingChapters.add('$track|${parts.sublist(1, parts.length - 1).join('|')}');
      }
    }
    final violetS = grammarS + readingChapters.length;
    return {
      'accountant': SailCompanionProgress(math, '수학', '정산력', sCount: mathS),
      'sailor': SailCompanionProgress(math, '수학', '적재 관리', sCount: mathS),
      'guard': SailCompanionProgress(math, '수학', '위험 판단', sCount: mathS),
      'negotiator': SailCompanionProgress(english, '영어 어휘', '교섭력', sCount: englishS),
      'secretary': SailCompanionProgress(violetS * 5, violetS > 0 ? '국어·영어 읽기·정보 해석' : null, '정보판단력', sCount: violetS),
      'navigator': SailCompanionProgress(scienceS * 5, scienceS > 0 ? '과학' : null, '항로 판단', sCount: scienceS),
    };
  }
}
