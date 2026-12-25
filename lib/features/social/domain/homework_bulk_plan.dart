import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

/// 선생님이 학생에게 붙이는 학년. 학생 계정의 학년은 학생 기기에만 있어서
/// 선생님 쪽에서 학생마다 정해 둔다(이 기기에만 저장).
enum SchoolGrade {
  e1,
  e2,
  e3,
  e4,
  e5,
  e6,
  m1,
  m2,
  m3,
  h1,
  h2,
  h3;

  String get wire => name;

  String get labelKo => switch (this) {
    SchoolGrade.e1 => '초1',
    SchoolGrade.e2 => '초2',
    SchoolGrade.e3 => '초3',
    SchoolGrade.e4 => '초4',
    SchoolGrade.e5 => '초5',
    SchoolGrade.e6 => '초6',
    SchoolGrade.m1 => '중1',
    SchoolGrade.m2 => '중2',
    SchoolGrade.m3 => '중3',
    SchoolGrade.h1 => '고1',
    SchoolGrade.h2 => '고2',
    SchoolGrade.h3 => '고3',
  };

  GradeBand get band => switch (this) {
    SchoolGrade.e1 ||
    SchoolGrade.e2 ||
    SchoolGrade.e3 ||
    SchoolGrade.e4 ||
    SchoolGrade.e5 ||
    SchoolGrade.e6 => GradeBand.elementary,
    SchoolGrade.m1 || SchoolGrade.m2 || SchoolGrade.m3 => GradeBand.middle,
    SchoolGrade.h1 || SchoolGrade.h2 || SchoolGrade.h3 => GradeBand.high,
  };

  static SchoolGrade? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final g in SchoolGrade.values) {
      if (g.wire == raw) return g;
    }
    return null;
  }
}

/// 학년 미정 묶음 이름.
const String noGradeLabelKo = '학년 미정';

String gradeLabelKo(SchoolGrade? grade) => grade?.labelKo ?? noGradeLabelKo;

/// 학년 순서(초1→고3), 학년 미정은 맨 뒤.
int compareGrades(SchoolGrade? a, SchoolGrade? b) {
  if (a == b) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return a.index.compareTo(b.index);
}

/// 일괄 숙제 화면의 학생 한 줄.
class RosterStudent {
  const RosterStudent({
    required this.uid,
    required this.name,
    this.grade,
    this.group = '',
    this.openHomework = 0,
    this.lastActiveAt,
  });

  final String uid;
  final String name;
  final SchoolGrade? grade;

  /// 선생님이 붙인 반·모둠 이름. 없으면 빈 문자열.
  final String group;

  /// 이 선생님이 낸 숙제 중 아직 진행 중(assigned)인 개수.
  final int openHomework;

  /// 학생 진도가 마지막으로 올라온 시각(progress.updatedAt).
  final DateTime? lastActiveAt;

  RosterStudent copyWith({SchoolGrade? grade, bool clearGrade = false, String? group}) {
    return RosterStudent(
      uid: uid,
      name: name,
      grade: clearGrade ? null : (grade ?? this.grade),
      group: group ?? this.group,
      openHomework: openHomework,
      lastActiveAt: lastActiveAt,
    );
  }
}

/// 학생 목록 거르기. 빈 조건은 거르지 않는다.
class RosterFilter {
  const RosterFilter({
    this.grades = const {},
    this.includeNoGrade = false,
    this.group = '',
    this.query = '',
    this.onlyOpenHomework = false,
    this.onlyInactive = false,
    this.inactiveDays = 7,
  });

  /// 비어 있고 [includeNoGrade]도 false면 학년으로 거르지 않는다.
  final Set<SchoolGrade> grades;
  final bool includeNoGrade;
  final String group;
  final String query;
  final bool onlyOpenHomework;

  /// [inactiveDays]일 넘게 진도가 올라오지 않은 학생만(기록 없는 학생 포함).
  final bool onlyInactive;
  final int inactiveDays;

  bool get gradeFilterOn => grades.isNotEmpty || includeNoGrade;

  RosterFilter copyWith({
    Set<SchoolGrade>? grades,
    bool? includeNoGrade,
    String? group,
    String? query,
    bool? onlyOpenHomework,
    bool? onlyInactive,
  }) {
    return RosterFilter(
      grades: grades ?? this.grades,
      includeNoGrade: includeNoGrade ?? this.includeNoGrade,
      group: group ?? this.group,
      query: query ?? this.query,
      onlyOpenHomework: onlyOpenHomework ?? this.onlyOpenHomework,
      onlyInactive: onlyInactive ?? this.onlyInactive,
      inactiveDays: inactiveDays,
    );
  }

  bool matches(RosterStudent s, DateTime now) {
    if (gradeFilterOn) {
      final g = s.grade;
      final ok = g == null ? includeNoGrade : grades.contains(g);
      if (!ok) return false;
    }
    if (group.isNotEmpty && s.group != group) return false;
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty && !s.name.toLowerCase().contains(q)) return false;
    if (onlyOpenHomework && s.openHomework <= 0) return false;
    if (onlyInactive) {
      final at = s.lastActiveAt;
      if (at != null && now.difference(at).inDays < inactiveDays) return false;
    }
    return true;
  }

  List<RosterStudent> apply(Iterable<RosterStudent> students, DateTime now) =>
      [for (final s in students) if (matches(s, now)) s];
}

/// 학년별 묶음. 학년 순서(초1→고3, 미정 맨 뒤), 묶음 안은 이름순.
List<MapEntry<SchoolGrade?, List<RosterStudent>>> groupStudentsByGrade(
  Iterable<RosterStudent> students,
) {
  final map = <SchoolGrade?, List<RosterStudent>>{};
  for (final s in students) {
    map.putIfAbsent(s.grade, () => []).add(s);
  }
  final keys = map.keys.toList()..sort(compareGrades);
  return [
    for (final k in keys)
      MapEntry(k, map[k]!..sort((a, b) => a.name.compareTo(b.name))),
  ];
}

/// 보낼 단원 하나.
class StagePick {
  const StagePick({required this.stageId, required this.titleKo});

  final String stageId;
  final String titleKo;

  @override
  bool operator ==(Object other) =>
      other is StagePick && other.stageId == stageId;

  @override
  int get hashCode => stageId.hashCode;
}

/// 같은 숙제를 받는 학생 묶음.
class BulkHomeworkGroup {
  const BulkHomeworkGroup({
    required this.label,
    required this.studentUids,
    required this.stages,
    this.grade,
  });

  /// 학년별 보내기면 그 학년, 모두 같은 숙제면 null.
  final SchoolGrade? grade;
  final String label;
  final List<String> studentUids;
  final List<StagePick> stages;

  int get assignmentCount => studentUids.length * stages.length;
}

/// 한 번에 보내는 숙제 계획. 학생 × 단원마다 assignments 문서가 하나씩 생긴다.
class BulkHomeworkPlan {
  const BulkHomeworkPlan({
    required this.subject,
    required this.groups,
    required this.deadlineAt,
    this.minScore,
  });

  final HomeworkSubject subject;
  final List<BulkHomeworkGroup> groups;
  final DateTime deadlineAt;
  final int? minScore;

  /// 받는 학생(중복 없이).
  List<String> get studentUids => [
    ...{
      for (final g in groups)
        if (g.stages.isNotEmpty) ...g.studentUids,
    },
  ];

  int get studentCount => studentUids.length;

  int get assignmentCount =>
      groups.fold(0, (sum, g) => sum + g.assignmentCount);

  /// 단원을 아직 고르지 않은 묶음.
  List<BulkHomeworkGroup> get groupsMissingStages => [
    for (final g in groups)
      if (g.studentUids.isNotEmpty && g.stages.isEmpty) g,
  ];

  /// 모두 같은 숙제: 한 묶음.
  factory BulkHomeworkPlan.same({
    required HomeworkSubject subject,
    required List<RosterStudent> students,
    required List<StagePick> stages,
    required DateTime deadlineAt,
    int? minScore,
  }) {
    return BulkHomeworkPlan(
      subject: subject,
      deadlineAt: deadlineAt,
      minScore: minScore,
      groups: [
        BulkHomeworkGroup(
          label: '모두',
          studentUids: [for (final s in students) s.uid],
          stages: stages,
        ),
      ],
    );
  }

  /// 학년별로 맞춰 보내기: 학생마다 자기 학년 묶음의 단원을 받는다.
  factory BulkHomeworkPlan.byGrade({
    required HomeworkSubject subject,
    required List<RosterStudent> students,
    required Map<SchoolGrade?, List<StagePick>> stagesByGrade,
    required DateTime deadlineAt,
    int? minScore,
  }) {
    return BulkHomeworkPlan(
      subject: subject,
      deadlineAt: deadlineAt,
      minScore: minScore,
      groups: [
        for (final e in groupStudentsByGrade(students))
          BulkHomeworkGroup(
            grade: e.key,
            label: gradeLabelKo(e.key),
            studentUids: [for (final s in e.value) s.uid],
            stages: stagesByGrade[e.key] ?? const [],
          ),
      ],
    );
  }

  /// 기존 단건 숙제([AssignmentRepository.assignHomework])와 같은 모양의 문서들.
  List<Map<String, dynamic>> assignmentPayloads({
    required String teacherUid,
    required DateTime now,
  }) {
    final at = now.toIso8601String();
    final out = <Map<String, dynamic>>[];
    final seen = <String>{};
    for (final g in groups) {
      for (final uid in g.studentUids) {
        for (final st in g.stages) {
          // 같은 학생에게 같은 단원이 두 번 가지 않게 한다.
          if (!seen.add('$uid|${st.stageId}')) continue;
          final score = st.stageId.isEmpty ? null : minScore;
          final payload = <String, dynamic>{
            'teacherUid': teacherUid,
            'studentUid': uid,
            'subject': subject.wire,
            'stageId': st.stageId,
            'titleKo': st.titleKo.trim(),
            'status': 'assigned',
            'minScore': ?score,
            'assignedAt': at,
            'deadlineAt': deadlineAt.toIso8601String(),
          };
          if (ElemHomework.isElemStage(st.stageId)) {
            payload['minAppVersion'] = ElemHomework.requiredVersionFor(st.stageId);
          }
          out.add(payload);
        }
      }
    }
    return out;
  }
}
