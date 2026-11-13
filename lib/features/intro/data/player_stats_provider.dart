import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';

final playerStatsProvider = FutureProvider<PlayerStats>((ref) async {
  final mathRepo = ref.watch(trainingScoreRepositoryProvider);
  final wordRepo = ref.watch(wordScoreRepositoryProvider);

  final mathRecords = mathRepo.recordsForLevels(
    allSkillLevels.map((level) => level.id),
  );
  final math = _emptyAreaStats();
  for (final level in allSkillLevels) {
    math.add(level.gradeBand, mathRecords[level.id]?.grade);
  }

  final themes = await wordRepository.loadThemes();
  final wordRecords = wordRepo.recordsForThemes(
    themes.map((theme) => theme.id),
  );
  final word = _emptyAreaStats();
  for (final theme in themes) {
    word.add(theme.gradeBand, wordRecords[theme.id]?.grade);
  }

  final recent = <RecentPlayRecord>[];
  for (final level in allSkillLevels) {
    final record = mathRecords[level.id];
    if (record?.playedAt != null) {
      recent.add(RecentPlayRecord(
        subject: '수학',
        title: level.titleKo,
        score: record!.score,
        grade: record.grade,
        playedAt: record.playedAt!,
      ));
    }
  }
  for (final theme in themes) {
    final record = wordRecords[theme.id];
    if (record?.playedAt != null) {
      recent.add(RecentPlayRecord(
        subject: '영단어',
        title: theme.nameKo,
        score: record!.score,
        grade: record.grade,
        playedAt: record.playedAt!,
      ));
    }
  }
  recent.sort((a, b) => b.playedAt.compareTo(a.playedAt));
  return PlayerStats(
    math: math,
    word: word,
    recent: recent.take(5).toList(growable: false),
  );
});

class PlayerStats {
  const PlayerStats({
    required this.math,
    required this.word,
    this.recent = const [],
  });

  final PlayerAreaStats math;
  final PlayerAreaStats word;
  final List<RecentPlayRecord> recent;
}

class RecentPlayRecord {
  const RecentPlayRecord({
    required this.subject,
    required this.title,
    required this.score,
    required this.grade,
    required this.playedAt,
  });

  final String subject;
  final String title;
  final int score;
  final MathGrade? grade;
  final DateTime playedAt;
}

class PlayerAreaStats {
  PlayerAreaStats(this._byBand);

  final Map<GradeBand, GradeAchievementCounts> _byBand;

  GradeAchievementCounts countsFor(GradeBand band) =>
      _byBand[band] ?? const GradeAchievementCounts();

  void add(GradeBand band, MathGrade? grade) {
    final current = _byBand.putIfAbsent(
      band,
      () => const GradeAchievementCounts(),
    );
    if (grade == MathGrade.s) {
      _byBand[band] = current.copyWith(s: current.s + 1);
    } else if (grade == MathGrade.a) {
      _byBand[band] = current.copyWith(a: current.a + 1);
    }
  }
}

class GradeAchievementCounts {
  const GradeAchievementCounts({
    this.s = 0,
    this.a = 0,
  });

  final int s;
  final int a;

  GradeAchievementCounts copyWith({
    int? s,
    int? a,
  }) {
    return GradeAchievementCounts(
      s: s ?? this.s,
      a: a ?? this.a,
    );
  }
}

PlayerAreaStats _emptyAreaStats() {
  return PlayerAreaStats({
    for (final band in GradeBand.values) band: const GradeAchievementCounts(),
  });
}
