import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

/// 교사가 생활기록부에서 보는 입학시험 요약. 문항 본문은 올리지 않는다.
class EntranceExamTeacherSubject {
  const EntranceExamTeacherSubject({
    required this.subjectId,
    required this.labelKo,
    required this.completed,
    this.score,
    this.verdictLabel,
    this.startStepLabel,
    this.weakAreas = const [],
    this.completedAt,
    this.firstMissionLevelId,
  });

  final String subjectId;
  final String labelKo;
  final bool completed;
  final int? score;
  final String? verdictLabel;
  final String? startStepLabel;
  final List<String> weakAreas;
  final DateTime? completedAt;
  final String? firstMissionLevelId;

  Map<String, Object?> toMap() => {
        'subjectId': subjectId,
        'labelKo': labelKo,
        'completed': completed,
        if (score != null) 'score': score,
        if (verdictLabel != null) 'verdictLabel': verdictLabel,
        if (startStepLabel != null) 'startStepLabel': startStepLabel,
        if (weakAreas.isNotEmpty) 'weakAreas': weakAreas,
        if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
        if (firstMissionLevelId != null)
          'firstMissionLevelId': firstMissionLevelId,
      };

  static EntranceExamTeacherSubject? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['subjectId'];
    if (id is! String || id.isEmpty) return null;
    final label = raw['labelKo'] is String ? raw['labelKo'] as String : id;
    DateTime? at;
    final atRaw = raw['completedAt'];
    if (atRaw is String) at = DateTime.tryParse(atRaw);
    final weakRaw = raw['weakAreas'];
    return EntranceExamTeacherSubject(
      subjectId: id,
      labelKo: label,
      completed: raw['completed'] == true,
      score: (raw['score'] as num?)?.toInt(),
      verdictLabel:
          raw['verdictLabel'] is String ? raw['verdictLabel'] as String : null,
      startStepLabel: raw['startStepLabel'] is String
          ? raw['startStepLabel'] as String
          : null,
      weakAreas: [
        if (weakRaw is List)
          for (final w in weakRaw)
            if (w is String && w.isNotEmpty) w,
      ],
      completedAt: at,
      firstMissionLevelId: raw['firstMissionLevelId'] is String
          ? raw['firstMissionLevelId'] as String
          : null,
    );
  }
}

class EntranceExamTeacherSummary {
  const EntranceExamTeacherSummary({
    this.gradeId,
    this.gradeLabel,
    this.storyEpisode1Unlocked = false,
    this.subjects = const [],
  });

  final String? gradeId;
  final String? gradeLabel;
  final bool storyEpisode1Unlocked;
  final List<EntranceExamTeacherSubject> subjects;

  bool get hasAnyCompleted => subjects.any((s) => s.completed);

  Map<String, Object?> toMap() => {
        if (gradeId != null) 'gradeId': gradeId,
        if (gradeLabel != null) 'gradeLabel': gradeLabel,
        'storyEpisode1Unlocked': storyEpisode1Unlocked,
        'subjects': [for (final s in subjects) s.toMap()],
      };

  static EntranceExamTeacherSummary? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final list = raw['subjects'];
    return EntranceExamTeacherSummary(
      gradeId: raw['gradeId'] is String ? raw['gradeId'] as String : null,
      gradeLabel:
          raw['gradeLabel'] is String ? raw['gradeLabel'] as String : null,
      storyEpisode1Unlocked: raw['storyEpisode1Unlocked'] == true,
      subjects: [
        if (list is List)
          for (final e in list) ?EntranceExamTeacherSubject.fromMap(e),
      ],
    );
  }
}

/// 클라우드·생활기록부에 올릴 얇은 요약. 세션 문항은 넣지 않는다.
EntranceExamTeacherSummary buildEntranceExamTeacherSummary({
  required EntranceExamState state,
  LearnerGradeChoice? grade,
  EntranceBand? band,
}) {
  final visibleBand = band ?? entranceBandFor(grade);
  final subjects = <EntranceExamTeacherSubject>[
    for (final subject in EntranceSubject.values)
      if (!(visibleBand == null
              ? subject.isComingSoon ||
                  ((subject == EntranceSubject.science ||
                          subject == EntranceSubject.social) &&
                      state.statusOf(subject).kind ==
                          EntranceStatusKind.notStarted)
              : subject.isComingSoonFor(visibleBand)) &&
          (visibleBand == null || subject.isVisibleFor(visibleBand)))
        _row(state, subject),
  ];
  return EntranceExamTeacherSummary(
    gradeId: grade?.id,
    gradeLabel: grade?.labelKo,
    storyEpisode1Unlocked: state.storyEpisode1Unlocked,
    subjects: subjects,
  );
}

EntranceExamTeacherSubject _row(
  EntranceExamState state,
  EntranceSubject subject,
) {
  final st = state.statusOf(subject);
  final result = st.result;
  if (!st.isCompleted || result == null) {
    return EntranceExamTeacherSubject(
      subjectId: subject.id,
      labelKo: subject.labelKo,
      completed: false,
    );
  }
  final weak = <String>[];
  final seen = <String>{};
  for (final item in result.weakItemScores) {
    final name = item.titleKo.isNotEmpty ? item.titleKo : item.laneTitle;
    if (name.isEmpty || !seen.add(name)) continue;
    weak.add(name);
  }
  return EntranceExamTeacherSubject(
    subjectId: subject.id,
    labelKo: subject.labelKo,
    completed: true,
    score: result.score,
    verdictLabel: result.verdict.labelKo,
    startStepLabel: result.startStep.labelKo,
    weakAreas: weak,
    completedAt: result.completedAt,
    firstMissionLevelId: result.firstMissionLevelId,
  );
}
