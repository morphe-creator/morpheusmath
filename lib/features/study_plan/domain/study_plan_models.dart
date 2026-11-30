import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// 다른 과목도 같은 키 규칙을 쓴다: `$subjectId|$unitId`.
String studyUnitStatusKey(String subjectId, String unitId) =>
    '$subjectId|$unitId';

DateTime studyDateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String studyDateKey(DateTime value) {
  final d = studyDateOnly(value);
  final mm = d.month.toString().padLeft(2, '0');
  final dd = d.day.toString().padLeft(2, '0');
  return '${d.year}-$mm-$dd';
}

DateTime? parseStudyDateKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

enum UnitStrength { weak, normal, strong }

enum StudyTaskKind { newUnit, review, wrongNote }

enum StudyPlanEntryState {
  noPlan,
  activeToday,
  completedToday,
  behind,
  restDay,
}

/// 단원 상태. 진단·일일 학습·오답노트·모의시험이 같은 레코드를 갱신한다.
class StudyUnitStatus {
  const StudyUnitStatus({
    required this.subjectId,
    required this.unitId,
    required this.strength,
    required this.updatedAt,
    this.source = 'diagnostic',
    this.lastAccuracyPercent,
    this.lastExamScore,
    this.wrongCount,
  });

  final String subjectId;
  final String unitId;
  final UnitStrength strength;
  final DateTime updatedAt;
  final String source;
  final int? lastAccuracyPercent;
  final int? lastExamScore;
  final int? wrongCount;

  String get key => studyUnitStatusKey(subjectId, unitId);

  StudyUnitStatus copyWith({
    UnitStrength? strength,
    DateTime? updatedAt,
    String? source,
    int? lastAccuracyPercent,
    int? lastExamScore,
    int? wrongCount,
  }) {
    return StudyUnitStatus(
      subjectId: subjectId,
      unitId: unitId,
      strength: strength ?? this.strength,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source ?? this.source,
      lastAccuracyPercent: lastAccuracyPercent ?? this.lastAccuracyPercent,
      lastExamScore: lastExamScore ?? this.lastExamScore,
      wrongCount: wrongCount ?? this.wrongCount,
    );
  }

  Map<String, dynamic> toJson() => {
    'subjectId': subjectId,
    'unitId': unitId,
    'strength': strength.name,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'source': source,
    if (lastAccuracyPercent != null) 'lastAccuracyPercent': lastAccuracyPercent,
    if (lastExamScore != null) 'lastExamScore': lastExamScore,
    if (wrongCount != null) 'wrongCount': wrongCount,
  };

  static StudyUnitStatus fromJson(Map<String, dynamic> json) {
    return StudyUnitStatus(
      subjectId: json['subjectId'] as String? ?? 'math',
      unitId: json['unitId'] as String? ?? '',
      strength: _strengthFrom(json['strength']),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toLocal(),
      source: json['source'] as String? ?? 'diagnostic',
      lastAccuracyPercent: (json['lastAccuracyPercent'] as num?)?.toInt(),
      lastExamScore: (json['lastExamScore'] as num?)?.toInt(),
      wrongCount: (json['wrongCount'] as num?)?.toInt(),
    );
  }

  /// 진단 정답률 → 강함/보통/약함. 문항이 없거나 건너뛰면 보통.
  static UnitStrength strengthFromAccuracy({
    required int correct,
    required int total,
  }) {
    if (total <= 0) return UnitStrength.normal;
    final ratio = correct / total;
    if (ratio >= 0.8) return UnitStrength.strong;
    if (ratio >= 0.5) return UnitStrength.normal;
    return UnitStrength.weak;
  }

  /// 이후 단계에서 매일 결과로 상태를 고칠 때 사용.
  static UnitStrength afterDailyResult({
    required UnitStrength current,
    required int correct,
    required int total,
  }) {
    if (total <= 0) return current;
    final next = strengthFromAccuracy(correct: correct, total: total);
    return _nudge(current, next);
  }

  /// 이후 단계에서 모의시험 점수로 상태를 고칠 때 사용. [score]는 0~100.
  static UnitStrength afterExamScore({
    required UnitStrength current,
    required int score,
  }) {
    final next = score >= 80
        ? UnitStrength.strong
        : score >= 50
        ? UnitStrength.normal
        : UnitStrength.weak;
    return _nudge(current, next);
  }

  /// 이후 단계에서 오답노트 누적으로 상태를 고칠 때 사용.
  static UnitStrength afterWrongNoteCount({
    required UnitStrength current,
    required int wrongCount,
  }) {
    if (wrongCount >= 3) return UnitStrength.weak;
    if (wrongCount <= 0) {
      return current == UnitStrength.weak ? UnitStrength.normal : current;
    }
    return current;
  }

  static UnitStrength _nudge(UnitStrength current, UnitStrength observed) {
    if (observed == current) return current;
    if (observed == UnitStrength.weak) return UnitStrength.weak;
    if (observed == UnitStrength.strong) {
      return current == UnitStrength.weak
          ? UnitStrength.normal
          : UnitStrength.strong;
    }
    return observed;
  }
}

class StudyPlanCatalogUnit {
  const StudyPlanCatalogUnit({
    required this.subjectId,
    required this.unitId,
    required this.title,
    required this.groupId,
    required this.groupTitle,
    required this.implemented,
    required this.unlocked,
    required this.cleared,
    required this.isAdvanced,
    this.bestGrade,
  });

  final String subjectId;
  final String unitId;
  final String title;
  final String groupId;
  final String groupTitle;
  final bool implemented;
  final bool unlocked;
  final bool cleared;
  final bool isAdvanced;
  final String? bestGrade;
}

class StudyPlanTask {
  const StudyPlanTask({
    required this.kind,
    required this.subjectId,
    required this.unitId,
    required this.problemCount,
    this.available = true,
    this.completed = false,
    this.needsRetry = false,
  });

  final StudyTaskKind kind;
  final String subjectId;
  final String unitId;
  final int problemCount;
  final bool available;
  final bool completed;
  final bool needsRetry;

  StudyPlanTask copyWith({
    bool? completed,
    bool? available,
    int? problemCount,
    bool? needsRetry,
  }) {
    final nextCompleted = completed ?? this.completed;
    return StudyPlanTask(
      kind: kind,
      subjectId: subjectId,
      unitId: unitId,
      problemCount: problemCount ?? this.problemCount,
      available: available ?? this.available,
      completed: nextCompleted,
      needsRetry: nextCompleted ? false : (needsRetry ?? this.needsRetry),
    );
  }

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'subjectId': subjectId,
    'unitId': unitId,
    'problemCount': problemCount,
    'available': available,
    'completed': completed,
    'needsRetry': needsRetry,
  };

  static StudyPlanTask fromJson(Map<String, dynamic> json) {
    return StudyPlanTask(
      kind: _taskKindFrom(json['kind']),
      subjectId: json['subjectId'] as String? ?? 'math',
      unitId: json['unitId'] as String? ?? '',
      problemCount: (json['problemCount'] as num?)?.toInt() ?? 0,
      available: json['available'] as bool? ?? true,
      completed: json['completed'] as bool? ?? false,
      needsRetry: json['needsRetry'] as bool? ?? false,
    );
  }
}

class StudyPlanDaySnapshot {
  const StudyPlanDaySnapshot({
    required this.date,
    required this.isRestDay,
    this.tasks = const [],
  });

  final DateTime date;
  final bool isRestDay;
  final List<StudyPlanTask> tasks;

  String get dateKey => studyDateKey(date);

  bool get isCompleted =>
      !isRestDay && tasks.isNotEmpty && tasks.every((t) => t.completed);

  StudyPlanDaySnapshot copyWith({List<StudyPlanTask>? tasks}) {
    return StudyPlanDaySnapshot(
      date: date,
      isRestDay: isRestDay,
      tasks: tasks ?? this.tasks,
    );
  }

  Map<String, dynamic> toJson() => {
    'date': dateKey,
    'isRestDay': isRestDay,
    'tasks': tasks.map((t) => t.toJson()).toList(),
  };

  static StudyPlanDaySnapshot fromJson(Map<String, dynamic> json) {
    final date =
        parseStudyDateKey(json['date'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toLocal();
    final raw = json['tasks'];
    return StudyPlanDaySnapshot(
      date: studyDateOnly(date),
      isRestDay: json['isRestDay'] as bool? ?? false,
      tasks: raw is List
          ? raw
                .whereType<Map>()
                .map(
                  (e) => StudyPlanTask.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
    );
  }
}

/// 저장된 학습 계획. 1단계는 수학만 담지만 상태 맵은 과목 접두어로 확장한다.
class StudyPlanDocument {
  const StudyPlanDocument({
    required this.id,
    required this.subjectId,
    required this.gradeBand,
    required this.dailyMinutes,
    required this.restWeekdays,
    required this.startDate,
    required this.endDate,
    required this.selectedUnitIds,
    required this.statuses,
    required this.days,
    required this.createdAt,
    required this.updatedAt,
    this.diagnosticSkipped = false,
  });

  final String id;
  final String subjectId;
  final GradeBand gradeBand;
  final int dailyMinutes;
  final Set<int> restWeekdays;
  final DateTime startDate;
  final DateTime endDate;
  final List<String> selectedUnitIds;
  final Map<String, StudyUnitStatus> statuses;
  final List<StudyPlanDaySnapshot> days;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool diagnosticSkipped;

  StudyPlanDaySnapshot? dayOn(DateTime date) {
    final key = studyDateKey(date);
    for (final day in days) {
      if (day.dateKey == key) return day;
    }
    return null;
  }

  UnitStrength strengthOf(String unitId) {
    return statuses[studyUnitStatusKey(subjectId, unitId)]?.strength ??
        UnitStrength.normal;
  }

  StudyPlanDocument copyWith({
    List<String>? selectedUnitIds,
    Map<String, StudyUnitStatus>? statuses,
    List<StudyPlanDaySnapshot>? days,
    DateTime? updatedAt,
    bool? diagnosticSkipped,
    int? dailyMinutes,
    Set<int>? restWeekdays,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return StudyPlanDocument(
      id: id,
      subjectId: subjectId,
      gradeBand: gradeBand,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      restWeekdays: restWeekdays ?? this.restWeekdays,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      selectedUnitIds: selectedUnitIds ?? this.selectedUnitIds,
      statuses: statuses ?? this.statuses,
      days: days ?? this.days,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      diagnosticSkipped: diagnosticSkipped ?? this.diagnosticSkipped,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'subjectId': subjectId,
    'gradeBand': gradeBand.name,
    'dailyMinutes': dailyMinutes,
    'restWeekdays': restWeekdays.toList()..sort(),
    'startDate': studyDateKey(startDate),
    'endDate': studyDateKey(endDate),
    'selectedUnitIds': selectedUnitIds,
    'statuses': statuses.map((k, v) => MapEntry(k, v.toJson())),
    'days': days.map((d) => d.toJson()).toList(),
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'diagnosticSkipped': diagnosticSkipped,
  };

  static StudyPlanDocument fromJson(Map<String, dynamic> json) {
    final restRaw = json['restWeekdays'];
    final rest = <int>{};
    if (restRaw is List) {
      for (final v in restRaw) {
        if (v is num) rest.add(v.toInt());
      }
    }
    final statusRaw = json['statuses'];
    final statuses = <String, StudyUnitStatus>{};
    if (statusRaw is Map) {
      for (final entry in statusRaw.entries) {
        final value = entry.value;
        if (value is Map) {
          final parsed = StudyUnitStatus.fromJson(
            Map<String, dynamic>.from(value),
          );
          statuses[entry.key.toString()] = parsed;
        }
      }
    }
    final daysRaw = json['days'];
    return StudyPlanDocument(
      id: json['id'] as String? ?? 'plan',
      subjectId: json['subjectId'] as String? ?? 'math',
      gradeBand: _gradeFrom(json['gradeBand']),
      dailyMinutes: (json['dailyMinutes'] as num?)?.toInt() ?? 20,
      restWeekdays: rest,
      startDate:
          parseStudyDateKey(json['startDate'] as String? ?? '') ??
          DateTime(1970, 1, 1),
      endDate:
          parseStudyDateKey(json['endDate'] as String? ?? '') ??
          DateTime(1970, 1, 1),
      selectedUnitIds: (json['selectedUnitIds'] is List)
          ? (json['selectedUnitIds'] as List).whereType<String>().toList()
          : const [],
      statuses: statuses,
      days: daysRaw is List
          ? daysRaw
                .whereType<Map>()
                .map(
                  (e) => StudyPlanDaySnapshot.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toLocal(),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toLocal(),
      diagnosticSkipped: json['diagnosticSkipped'] as bool? ?? false,
    );
  }
}

class TodayPlanView {
  const TodayPlanView({
    required this.state,
    required this.date,
    this.overdueDays = 0,
    this.cards = const [],
    this.isRestDay = false,
  });

  final StudyPlanEntryState state;
  final DateTime date;
  final int overdueDays;
  final List<StudyPlanTask> cards;
  final bool isRestDay;
}

UnitStrength _strengthFrom(Object? raw) {
  final name = raw?.toString();
  for (final value in UnitStrength.values) {
    if (value.name == name) return value;
  }
  return UnitStrength.normal;
}

StudyTaskKind _taskKindFrom(Object? raw) {
  final name = raw?.toString();
  for (final value in StudyTaskKind.values) {
    if (value.name == name) return value;
  }
  return StudyTaskKind.review;
}

GradeBand _gradeFrom(Object? raw) {
  final name = raw?.toString();
  for (final value in GradeBand.values) {
    if (value.name == name) return value;
  }
  return GradeBand.middle;
}
