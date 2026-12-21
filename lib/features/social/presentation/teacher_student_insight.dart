import 'package:morpheusmath/features/guardian_report/data/guardian_recent_activity.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_sequential_homework.dart';
import 'package:morpheusmath/features/learning_status/data/study_telemetry_store.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 과목별 성취도 요약 한 줄.
class TeacherSubjectAchievement {
  const TeacherSubjectAchievement({
    required this.labelKo,
    required this.levelsCompleted,
    required this.bestAvgScore,
  });

  final String labelKo;
  final int levelsCompleted;
  final int bestAvgScore;

  bool get hasRecord => levelsCompleted > 0;
}

/// 약점 단원·자주 틀린 유형 진단 한 줄.
class TeacherWeaknessItem {
  const TeacherWeaknessItem({
    required this.subject,
    required this.homeworkSubject,
    required this.stageId,
    required this.titleKo,
    required this.wrongCount,
    required this.reasonKo,
    this.accuracyPercent,
    this.conceptKo,
  });

  final StatusSubject subject;
  final HomeworkSubject homeworkSubject;
  final String stageId;
  final String titleKo;

  /// 오답노트 문항 수 또는 틀린 문항 수(실제 기록이 있을 때만).
  final int wrongCount;
  final double? accuracyPercent;
  final String reasonKo;

  /// 부족 개념 설명(오답노트 요약 등 실제 저장된 내용).
  final String? conceptKo;
}

class TeacherStudentInsight {
  const TeacherStudentInsight({
    required this.achievements,
    required this.recentActivities,
    required this.weaknesses,
    required this.recommendations,
    required this.usedLocalWrongNotes,
    required this.recommendationSourceKo,
  });

  final List<TeacherSubjectAchievement> achievements;
  final List<GuardianRecentActivity> recentActivities;

  /// 수학 우선 정렬.
  final List<TeacherWeaknessItem> weaknesses;

  /// 추천 보충 숙제 후보.
  final List<TeacherWeaknessItem> recommendations;
  final bool usedLocalWrongNotes;
  final String recommendationSourceKo;
}

/// 선생님 학생관리 상세: 성취도·최근 학습·오답/약점 진단·추천 보충 숙제.
class TeacherStudentInsightService {
  TeacherStudentInsightService(this._prefs);

  final SharedPreferences _prefs;

  static const double weakScoreThreshold = 70;

  static final Map<String, String> _mathTitles = {
    for (final l in allSkillLevels) l.id: l.titleKo,
  };

  static List<TeacherSubjectAchievement> achievementsOf(ProgressSummary p) => [
        for (final e in p.subjects.entries)
          TeacherSubjectAchievement(
            labelKo: e.key,
            levelsCompleted: e.value.levelsCompleted,
            bestAvgScore: e.value.bestAvgScore,
          ),
      ];

  static LearnerGradeChoice? gradeFromId(String? gradeId) {
    if (gradeId == null) return null;
    for (final g in LearnerGradeChoice.values) {
      if (g.id == gradeId && g != LearnerGradeChoice.none) return g;
    }
    return null;
  }

  /// [includeLocalRecords]는 이 기기의 학생 기록일 때만 true로 준다.
  Future<TeacherStudentInsight> build({
    required ProgressSummary progress,
    required bool includeLocalRecords,
  }) async {
    final recent = <GuardianRecentActivity>[
      ...GuardianRecentActivityCollector.collectRemote(progress),
    ];
    if (includeLocalRecords) {
      recent.addAll(GuardianRecentActivityCollector(_prefs).collectLocal());
    }
    final seen = <String>{};
    final mergedRecent = <GuardianRecentActivity>[];
    for (final a in GuardianRecentActivityCollector.sortAndLimit(
      recent,
      limit: recent.length,
    )) {
      final day = a.at == null
          ? ''
          : '${a.at!.year}-${a.at!.month}-${a.at!.day}';
      if (seen.add('${a.subject.id}|${a.unitId}|$day')) mergedRecent.add(a);
    }

    final weaknesses = <TeacherWeaknessItem>[];
    final keys = <String>{};

    // 1) 수학 오답노트(이 기기 학생일 때만): 단원별 오답 문항 수.
    var usedWrong = false;
    if (includeLocalRecords) {
      final byLevel = <String, List<MathWrongRecord>>{};
      for (final w in MathWrongRepository(_prefs).loadAll()) {
        byLevel.putIfAbsent(w.levelId, () => []).add(w);
      }
      final sorted = byLevel.entries.toList()
        ..sort((a, b) => b.value.length.compareTo(a.value.length));
      for (final e in sorted) {
        final summaries = <String>{
          for (final w in e.value)
            if ((w.summary ?? w.title ?? '').trim().isNotEmpty)
              (w.summary ?? w.title ?? '').trim(),
        };
        weaknesses.add(TeacherWeaknessItem(
          subject: StatusSubject.math,
          homeworkSubject: HomeworkSubject.math,
          stageId: e.key,
          titleKo: _mathTitles[e.key] ?? e.key,
          wrongCount: e.value.length,
          reasonKo: '오답노트 ${e.value.length}문항',
          conceptKo: summaries.isEmpty ? null : summaries.take(2).join(' / '),
        ));
        keys.add('math|${e.key}');
        usedWrong = true;
      }

      // 2) 문항 풀이 텔레메트리: 단원별 정답률.
      final byUnit = <String, List<StudyTelemetryRecord>>{};
      for (final r in StudyTelemetryStore(_prefs).recentRecords()) {
        if (r.subject == StatusSubject.english) continue;
        byUnit.putIfAbsent('${r.subject.id}|${r.unitId}', () => []).add(r);
      }
      for (final e in byUnit.entries) {
        final list = e.value;
        if (list.length < 3) continue;
        final correct = list.where((r) => r.correct).length;
        final pct = correct * 100 / list.length;
        if (pct >= weakScoreThreshold) continue;
        if (keys.contains(e.key)) continue;
        final first = list.first;
        final hw = _homeworkSubjectOf(first.subject);
        if (hw == null) continue;
        weaknesses.add(TeacherWeaknessItem(
          subject: first.subject,
          homeworkSubject: hw,
          stageId: first.unitId,
          titleKo: first.unitTitle.trim().isEmpty
              ? first.unitId
              : first.unitTitle,
          wrongCount: list.length - correct,
          accuracyPercent: pct,
          reasonKo:
              '정답률 ${pct.round()}% · 오답 ${list.length - correct}/${list.length}문항',
        ));
        keys.add(e.key);
      }
    }

    // 3) 클라우드 동기화 기록: 최고 점수 70점 미만 단원.
    void addCloudWeak(
      StatusSubject subject,
      HomeworkSubject hw,
      List<RecentLevelEntry> entries,
    ) {
      for (final r in entries) {
        final score = r.score;
        if (score == null || score >= weakScoreThreshold) continue;
        final key = '${subject.id}|${r.levelId}';
        if (!keys.add(key)) continue;
        weaknesses.add(TeacherWeaknessItem(
          subject: subject,
          homeworkSubject: hw,
          stageId: r.levelId,
          titleKo: _mathTitles[r.levelId] ?? r.levelId,
          wrongCount: 0,
          accuracyPercent: score.toDouble(),
          reasonKo: '최고 기록 $score점${r.grade == null ? '' : ' · ${r.grade}'}',
        ));
      }
    }

    addCloudWeak(StatusSubject.math, HomeworkSubject.math, [
      ...progress.math.recentLevels,
      if (progress.math.recentLevels.isEmpty) ...progress.recentLevels,
    ]);
    addCloudWeak(
      StatusSubject.science,
      HomeworkSubject.science,
      progress.science.recentLevels,
    );
    addCloudWeak(
      StatusSubject.social,
      HomeworkSubject.social,
      progress.social.recentLevels,
    );
    addCloudWeak(
      StatusSubject.social,
      HomeworkSubject.history,
      progress.history.recentLevels,
    );
    addCloudWeak(
      StatusSubject.korean,
      HomeworkSubject.korean,
      progress.korean.recentLevels,
    );

    int rank(StatusSubject s) => s == StatusSubject.math ? 0 : 1;
    weaknesses.sort((a, b) {
      final bySubject = rank(a.subject).compareTo(rank(b.subject));
      if (bySubject != 0) return bySubject;
      final byWrong = b.wrongCount.compareTo(a.wrongCount);
      if (byWrong != 0) return byWrong;
      return (a.accuracyPercent ?? 100).compareTo(b.accuracyPercent ?? 100);
    });

    // 추천: 약점 단원 우선. 약점이 없으면 수학 순차 진도 추천으로 보조.
    var recommendations = weaknesses.take(5).toList();
    var source = recommendations.isEmpty ? '' : '약점 단원 우선 추천';
    if (recommendations.isEmpty) {
      final grade = gradeFromId(progress.entranceExam?.gradeId);
      if (grade != null) {
        try {
          final ordered = await GuardianSequentialHomeworkPlanner.orderedUnits(
            subject: GuardianHomeworkSubjectChoice.math,
            grade: grade,
          );
          final completed = <String>{
            for (final r in progress.math.recentLevels) r.levelId,
          };
          final rec = GuardianSequentialHomeworkPlanner.recommend(
            subject: GuardianHomeworkSubjectChoice.math,
            ordered: ordered,
            completedStageIds: completed,
            openHomeworkStageIds: const {},
            count: 2,
          );
          recommendations = [
            for (final u in rec.units)
              for (final s in u.stages.take(3))
                TeacherWeaknessItem(
                  subject: StatusSubject.math,
                  homeworkSubject: HomeworkSubject.math,
                  stageId: s.stageId,
                  titleKo: '${u.titleKo} · ${s.titleKo}',
                  wrongCount: 0,
                  reasonKo: '다음 순차 진도',
                ),
          ];
          if (recommendations.isNotEmpty) source = '약점 기록이 없어 수학 다음 순차 진도로 추천';
        } catch (_) {
          recommendations = [];
        }
      }
    }

    return TeacherStudentInsight(
      achievements: achievementsOf(progress),
      recentActivities: GuardianRecentActivityCollector.sortAndLimit(
        mergedRecent,
      ),
      weaknesses: weaknesses,
      recommendations: recommendations,
      usedLocalWrongNotes: usedWrong,
      recommendationSourceKo: source,
    );
  }

  static HomeworkSubject? _homeworkSubjectOf(StatusSubject s) => switch (s) {
        StatusSubject.math => HomeworkSubject.math,
        StatusSubject.science => HomeworkSubject.science,
        StatusSubject.social => HomeworkSubject.social,
        StatusSubject.korean => HomeworkSubject.korean,
        StatusSubject.english => null,
        StatusSubject.informatics => null,
      };
}
