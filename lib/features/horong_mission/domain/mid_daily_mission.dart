/// 중등 오늘의 미션함 규칙(화면 없이 계산만).
///
/// - 매일학습하기 3회: 새 중등 학습소(`elem_course_v1` 진도)에서 이전 진도의 다음 소단원을 잇는다.
/// - 처음 시작하는 과목은 「진단평가 보기」와 「내 학년 처음부터」 중 고른다([MidPlacement]).
/// - 오답복습하기: 오답이 [MidDailyMissionRules.wrongReviewMinCount]개 이상 쌓였을 때만 보인다.
///
/// 학생 화면에는 단원 제목만 보이고 내부 단원 ID는 보이지 않는다.
library;

import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart';

abstract final class MidDailyMissionRules {
  /// 하루 매일학습하기 횟수.
  static const int studyGoal = 3;

  /// 이 개수 이상 오답이 쌓이면 오답복습하기 미션이 열린다.
  static const int wrongReviewMinCount = 3;
}

/// 매일학습하기에서 고르는 과목. [ready]가 false면 「준비 중」으로만 보인다.
enum MidStudySubject {
  math,
  korean,
  english,
  science,
  social;

  String get id => name;

  String get labelKo => switch (this) {
    MidStudySubject.math => '수학',
    MidStudySubject.korean => '국어',
    MidStudySubject.english => '영어',
    MidStudySubject.science => '과학',
    MidStudySubject.social => '사회',
  };

  /// 새 중등 과정(개념 → 유형 → 연습 진도)이 준비된 과목.
  bool get ready =>
      this == MidStudySubject.math ||
      this == MidStudySubject.science ||
      this == MidStudySubject.social ||
      this == MidStudySubject.korean ||
      this == MidStudySubject.english;

  /// 진단평가(입학 진단)에서 같은 과목.
  EntranceSubject get entranceSubject => switch (this) {
    MidStudySubject.math => EntranceSubject.math,
    MidStudySubject.korean => EntranceSubject.korean,
    MidStudySubject.english => EntranceSubject.english,
    MidStudySubject.science => EntranceSubject.science,
    MidStudySubject.social => EntranceSubject.social,
  };

  static MidStudySubject? tryParse(String? id) {
    for (final s in values) {
      if (s.id == id) return s;
    }
    return null;
  }
}

/// 어디서부터 시작했는지.
enum MidPlacementSource {
  /// 진단평가 결과로 시작.
  diagnostic,

  /// 진단 없이 내 학년 처음부터.
  gradeStart,

  /// 이미 새 학습소에서 공부한 기록이 있어 그대로 이어감.
  existingProgress;

  static MidPlacementSource parse(String? id) {
    for (final s in values) {
      if (s.name == id) return s;
    }
    return MidPlacementSource.gradeStart;
  }
}

/// 과목별 시작 위치. [grade] 1~9(중1 = 7), [term] 1·2.
class MidPlacement {
  const MidPlacement({
    required this.grade,
    this.term = 1,
    required this.source,
    required this.savedAt,
  });

  final int grade;
  final int term;
  final MidPlacementSource source;
  final DateTime savedAt;

  String get labelKo {
    final g = elemGradeLabel(grade);
    return '$g $term학기';
  }

  /// `grade|term|source|savedAtMs`
  String encode() =>
      '$grade|$term|${source.name}|${savedAt.millisecondsSinceEpoch}';

  static MidPlacement? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final p = raw.split('|');
    if (p.length < 3) return null;
    final g = int.tryParse(p[0]);
    final t = int.tryParse(p[1]);
    if (g == null || g < 1 || g > 9) return null;
    final ms = p.length > 3 ? int.tryParse(p[3]) : null;
    return MidPlacement(
      grade: g,
      term: (t == 2) ? 2 : 1,
      source: MidPlacementSource.parse(p[2]),
      savedAt: DateTime.fromMillisecondsSinceEpoch(ms ?? 0),
    );
  }
}

/// 중1~중3 학생만 새 중등 미션함을 쓴다.
bool isMidMissionLearner(LearnerGradeChoice? grade) =>
    grade == LearnerGradeChoice.m1 ||
    grade == LearnerGradeChoice.m2 ||
    grade == LearnerGradeChoice.m3;

/// 학년 선택 → 새 학습소 학년 번호(중1 = 7). 고등은 중3, 초등·없음은 중1.
int midCourseGradeOf(LearnerGradeChoice? grade) => switch (grade) {
  LearnerGradeChoice.m1 => 7,
  LearnerGradeChoice.m2 => 8,
  LearnerGradeChoice.m3 ||
  LearnerGradeChoice.h1 ||
  LearnerGradeChoice.h2 ||
  LearnerGradeChoice.h3 => 9,
  _ => 7,
};

/// 「내 학년 처음부터」 위치.
MidPlacement midGradeStartPlacement(
  LearnerGradeChoice? grade, {
  DateTime? now,
}) => MidPlacement(
  grade: midCourseGradeOf(grade),
  term: 1,
  source: MidPlacementSource.gradeStart,
  savedAt: now ?? DateTime.now(),
);

/// 진단평가 시작 단계 → 위치. 초등 결과면 그 초등 학년부터 메운다.
MidPlacement midPlacementFromStartStep(
  EntranceStartStep step, {
  required DateTime savedAt,
}) {
  final grade = switch (step.grade) {
    LearnerGradeChoice.e1 => 1,
    LearnerGradeChoice.e2 => 2,
    LearnerGradeChoice.e3 => 3,
    LearnerGradeChoice.e4 => 4,
    LearnerGradeChoice.e5 => 5,
    LearnerGradeChoice.e6 => 6,
    LearnerGradeChoice.m1 => 7,
    LearnerGradeChoice.m2 => 8,
    LearnerGradeChoice.m3 => 9,
    LearnerGradeChoice.h1 ||
    LearnerGradeChoice.h2 ||
    LearnerGradeChoice.h3 => 9,
    LearnerGradeChoice.none => 7,
  };
  final high =
      step.grade == LearnerGradeChoice.h1 ||
      step.grade == LearnerGradeChoice.h2 ||
      step.grade == LearnerGradeChoice.h3;
  return MidPlacement(
    grade: grade,
    term: high ? 2 : (step.semester == 2 ? 2 : 1),
    source: MidPlacementSource.diagnostic,
    savedAt: savedAt,
  );
}

/// 진단 결과가 지금 위치보다 새로우면 그 결과로 바꾼 위치. 바꿀 게 없으면 null.
MidPlacement? midPlacementAfterDiagnostic({
  required EntranceExamState entrance,
  required MidStudySubject subject,
  MidPlacement? current,
}) {
  final status = entrance.statusOf(subject.entranceSubject);
  final result = status.result;
  if (!status.isCompleted || result == null) return null;
  if (current != null &&
      current.source == MidPlacementSource.diagnostic &&
      !result.completedAt.isAfter(current.savedAt)) {
    return null;
  }
  if (current != null &&
      current.source != MidPlacementSource.diagnostic &&
      result.completedAt.isBefore(current.savedAt)) {
    // 학년 처음부터를 고른 뒤에 본 진단이 아니면 바꾸지 않는다.
    return null;
  }
  return midPlacementFromStartStep(
    result.startStep,
    savedAt: result.completedAt,
  );
}

/// 다음에 이어서 할 학습 한 칸.
class MidNextStudy {
  const MidNextStudy({
    required this.grade,
    required this.unit,
    required this.tree,
    required this.stageIndex,
  });

  final int grade;
  final ElemUnit unit;
  final ElemTree tree;
  final int stageIndex;

  ElemStage get stage => tree.stages[stageIndex];

  /// 학생에게 보이는 한 줄: 「중2 1학기 · 일차함수 · 일차함수의 그래프」.
  String get labelKo {
    final g = elemGradeLabel(grade);
    return '$g ${unit.term}학기 · ${unit.title} · ${tree.title}';
  }
}

/// [placement]부터 진도 순서대로 보며 아직 통과하지 않은 첫 연습 단계를 찾는다.
/// 모두 끝냈으면 null.
MidNextStudy? findMidNextStudy({
  required MidPlacement placement,
  required bool Function(String stageId) passed,
  ElemGradeCourse? Function(int grade)? courseOf,
}) {
  final lookup = courseOf ?? ElemCourses.forGrade;
  for (var g = placement.grade; g <= 9; g++) {
    final course = lookup(g);
    if (course == null) continue;
    for (final unit in course.units) {
      if (g == placement.grade && unit.term < placement.term) continue;
      for (final tree in unit.allTrees) {
        for (var i = 0; i < tree.stages.length; i++) {
          if (!passed(tree.stages[i].id)) {
            return MidNextStudy(
              grade: g,
              unit: unit,
              tree: tree,
              stageIndex: i,
            );
          }
        }
      }
    }
  }
  return null;
}

/// 새 중등 과정(중1~중3)에서 통과한 단계가 하나라도 있는지. 있으면 처음 시작 질문을 건너뛴다.
bool hasMidCourseProgress({
  required bool Function(String stageId) passed,
  ElemGradeCourse? Function(int grade)? courseOf,
}) {
  final lookup = courseOf ?? ElemCourses.forGrade;
  for (var g = 7; g <= 9; g++) {
    final course = lookup(g);
    if (course == null) continue;
    for (final unit in course.units) {
      for (final tree in unit.allTrees) {
        if (tree.stages.any((s) => passed(s.id))) return true;
      }
    }
  }
  return false;
}

/// 오늘 미션함 한 판의 상태.
class MidDailyMissionState {
  const MidDailyMissionState({
    required this.dateKey,
    required this.studyCount,
    required this.wrongTotal,
    required this.reviewDone,
    required this.studyRewarded,
    required this.reviewRewarded,
  });

  final String dateKey;

  /// 오늘 끝낸 학습 횟수(그대로 저장, 화면은 [studyShown]).
  final int studyCount;
  final int wrongTotal;
  final bool reviewDone;
  final bool studyRewarded;
  final bool reviewRewarded;

  int get studyGoal => MidDailyMissionRules.studyGoal;

  int get studyShown => studyCount > studyGoal ? studyGoal : studyCount;

  bool get studyComplete => studyCount >= studyGoal;

  /// 오답이 쌓였거나, 오늘 이미 복습을 끝냈으면 칸을 보인다.
  bool get showWrongReview =>
      reviewDone || wrongTotal >= MidDailyMissionRules.wrongReviewMinCount;

  bool get studyRewardPending => studyComplete && !studyRewarded;

  bool get reviewRewardPending => reviewDone && !reviewRewarded;
}

String midStudyRewardKey(String dateKey) => 'mid-study:$dateKey';

String midReviewRewardKey(String dateKey) => 'mid-review:$dateKey';
