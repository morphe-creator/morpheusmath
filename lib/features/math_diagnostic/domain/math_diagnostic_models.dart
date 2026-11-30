import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';

/// 진단 응시 학년. 초등 학습자는 영역 진단이 아니라 연산능력평가(D5/D13).
enum MathDiagnosticTarget {
  m1,
  m2,
  m3,
  h1,
  h2,
  h3;

  String get id => name;

  String get labelKo => switch (this) {
        MathDiagnosticTarget.m1 => '중1',
        MathDiagnosticTarget.m2 => '중2',
        MathDiagnosticTarget.m3 => '중3',
        MathDiagnosticTarget.h1 => '고1',
        MathDiagnosticTarget.h2 => '고2',
        MathDiagnosticTarget.h3 => '고3',
      };

  static MathDiagnosticTarget? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final v in MathDiagnosticTarget.values) {
      if (v.id == raw || v.name == raw) return v;
    }
    return null;
  }
}

/// 복습: 직전 교육과정 전체. 시험범위: 선택한 단원·영역만.
enum MathDiagnosticKind {
  reviewAllPrior,
  examRange;

  String get id => name;

  String get labelKo => switch (this) {
        MathDiagnosticKind.reviewAllPrior => '전체 진단',
        MathDiagnosticKind.examRange => '이번 시험 대비 진단',
      };

  String get descriptionKo => switch (this) {
        MathDiagnosticKind.reviewAllPrior =>
          '지금 학년을 배우기 전에 필요한 이전 교육과정 전체를 확인해요.',
        MathDiagnosticKind.examRange =>
          '이번 시험 범위를 배우기 전에 꼭 알아야 할 이전 학년 개념부터 차례로 확인해요.',
      };

  static MathDiagnosticKind parse(String? raw) {
    if (raw == MathDiagnosticKind.examRange.id) {
      return MathDiagnosticKind.examRange;
    }
    return MathDiagnosticKind.reviewAllPrior;
  }
}

enum MathAutoPlanMode {
  review,
  examRange;

  String get id => name;

  String get labelKo => switch (this) {
        MathAutoPlanMode.review => '복습',
        MathAutoPlanMode.examRange => '시험범위',
      };

  static MathAutoPlanMode parse(String? raw) {
    if (raw == MathAutoPlanMode.examRange.id) {
      return MathAutoPlanMode.examRange;
    }
    return MathAutoPlanMode.review;
  }
}

/// 자동학습추천 상태. 진단 결과와 함께 저장한다.
class MathAutoPlanState {
  const MathAutoPlanState({
    this.mode = MathAutoPlanMode.review,
    this.target,
    this.examUnitIds = const <String>{},
    this.examAreaFilters = const <MathDiagnosticAxis>{},
    this.queueUnitIds = const <String>[],
    this.completedUnitIds = const <String>[],
    this.completedSinceReview = 0,
    this.wrongTypeCounts = const <String, int>{},
    this.dailyQuota = 3,
    this.lastReviewAtMs,
    this.mockReady = false,
    this.requestedBy,
    this.resultRecipient,
  });

  final MathAutoPlanMode mode;
  final MathDiagnosticTarget? target;
  final Set<String> examUnitIds;
  final Set<MathDiagnosticAxis> examAreaFilters;
  final List<String> queueUnitIds;
  final List<String> completedUnitIds;
  final int completedSinceReview;
  final Map<String, int> wrongTypeCounts;
  final int dailyQuota;
  final int? lastReviewAtMs;
  final bool mockReady;
  final String? requestedBy;
  final String? resultRecipient;

  MathAutoPlanState copyWith({
    MathAutoPlanMode? mode,
    MathDiagnosticTarget? target,
    Set<String>? examUnitIds,
    Set<MathDiagnosticAxis>? examAreaFilters,
    List<String>? queueUnitIds,
    List<String>? completedUnitIds,
    int? completedSinceReview,
    Map<String, int>? wrongTypeCounts,
    int? dailyQuota,
    int? lastReviewAtMs,
    bool? mockReady,
    String? requestedBy,
    String? resultRecipient,
  }) {
    return MathAutoPlanState(
      mode: mode ?? this.mode,
      target: target ?? this.target,
      examUnitIds: examUnitIds ?? this.examUnitIds,
      examAreaFilters: examAreaFilters ?? this.examAreaFilters,
      queueUnitIds: queueUnitIds ?? this.queueUnitIds,
      completedUnitIds: completedUnitIds ?? this.completedUnitIds,
      completedSinceReview: completedSinceReview ?? this.completedSinceReview,
      wrongTypeCounts: wrongTypeCounts ?? this.wrongTypeCounts,
      dailyQuota: dailyQuota ?? this.dailyQuota,
      lastReviewAtMs: lastReviewAtMs ?? this.lastReviewAtMs,
      mockReady: mockReady ?? this.mockReady,
      requestedBy: requestedBy ?? this.requestedBy,
      resultRecipient: resultRecipient ?? this.resultRecipient,
    );
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.id,
        'target': target?.id,
        'examUnitIds': examUnitIds.toList(),
        'examAreaFilters': examAreaFilters.map((a) => a.id).toList(),
        'queueUnitIds': queueUnitIds,
        'completedUnitIds': completedUnitIds,
        'completedSinceReview': completedSinceReview,
        'wrongTypeCounts': wrongTypeCounts,
        'dailyQuota': dailyQuota,
        'lastReviewAtMs': lastReviewAtMs,
        'mockReady': mockReady,
        'requestedBy': requestedBy,
        'resultRecipient': resultRecipient,
      };

  static MathAutoPlanState fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MathAutoPlanState();
    final areaRaw = json['examAreaFilters'];
    final areas = <MathDiagnosticAxis>{};
    if (areaRaw is List) {
      for (final item in areaRaw) {
        final axis = _axisOf(item?.toString());
        if (axis != null) areas.add(axis);
      }
    }
    final wrongRaw = json['wrongTypeCounts'];
    final wrong = <String, int>{};
    if (wrongRaw is Map) {
      for (final entry in wrongRaw.entries) {
        final n = entry.value;
        wrong[entry.key.toString()] = n is int ? n : int.tryParse('$n') ?? 0;
      }
    }
    return MathAutoPlanState(
      mode: MathAutoPlanMode.parse(json['mode']?.toString()),
      target: MathDiagnosticTarget.tryParse(json['target']?.toString()),
      examUnitIds: _stringSet(json['examUnitIds']),
      examAreaFilters: areas,
      queueUnitIds: _stringList(json['queueUnitIds']),
      completedUnitIds: _stringList(json['completedUnitIds']),
      completedSinceReview: _asInt(json['completedSinceReview']),
      wrongTypeCounts: wrong,
      dailyQuota: _asInt(json['dailyQuota'], fallback: 3).clamp(2, 3),
      lastReviewAtMs: json['lastReviewAtMs'] is int
          ? json['lastReviewAtMs'] as int
          : int.tryParse('${json['lastReviewAtMs']}'),
      mockReady: json['mockReady'] == true,
      requestedBy: json['requestedBy']?.toString(),
      resultRecipient: json['resultRecipient']?.toString(),
    );
  }
}

class MathDiagnosticItemResult {
  const MathDiagnosticItemResult({
    required this.levelId,
    required this.axis,
    required this.tab,
    required this.laneTitle,
    required this.difficulty,
    required this.correct,
    required this.elapsedMs,
    required this.speedBlock,
  });

  final String levelId;
  final MathDiagnosticAxis axis;
  final CurriculumProgressTab tab;
  final String laneTitle;
  final int difficulty;
  final bool correct;
  final int elapsedMs;
  final bool speedBlock;

  Map<String, dynamic> toJson() => {
        'levelId': levelId,
        'axis': axis.id,
        'tab': tab.name,
        'laneTitle': laneTitle,
        'difficulty': difficulty,
        'correct': correct,
        'elapsedMs': elapsedMs,
        'speedBlock': speedBlock,
      };

  static MathDiagnosticItemResult fromJson(Map<String, dynamic> json) {
    return MathDiagnosticItemResult(
      levelId: json['levelId']?.toString() ?? '',
      axis: _axisOf(json['axis']?.toString()) ?? MathDiagnosticAxis.number,
      tab: _tabOf(json['tab']?.toString()),
      laneTitle: json['laneTitle']?.toString() ?? '',
      difficulty: _asInt(json['difficulty'], fallback: 2),
      correct: json['correct'] == true,
      elapsedMs: _asInt(json['elapsedMs']),
      speedBlock: json['speedBlock'] == true,
    );
  }
}

class MathDiagnosticRun {
  const MathDiagnosticRun({
    required this.id,
    required this.completedAtMs,
    required this.kind,
    required this.target,
    required this.questionCount,
    required this.items,
    required this.axisScores,
    required this.overallScore,
    this.examUnitIds = const <String>{},
    this.examAreaFilters = const <MathDiagnosticAxis>{},
    this.starCost = 0,
    this.isFirstFree = false,
  });

  final String id;
  final int completedAtMs;
  final MathDiagnosticKind kind;
  final MathDiagnosticTarget target;
  final int questionCount;
  final List<MathDiagnosticItemResult> items;
  final Map<MathDiagnosticAxis, double> axisScores;
  final double overallScore;
  final Set<String> examUnitIds;
  final Set<MathDiagnosticAxis> examAreaFilters;
  final int starCost;
  final bool isFirstFree;

  Map<String, dynamic> toJson() => {
        'id': id,
        'completedAtMs': completedAtMs,
        'kind': kind.id,
        'target': target.id,
        'questionCount': questionCount,
        'items': items.map((e) => e.toJson()).toList(),
        'axisScores': {
          for (final e in axisScores.entries) e.key.id: e.value,
        },
        'overallScore': overallScore,
        'examUnitIds': examUnitIds.toList(),
        'examAreaFilters': examAreaFilters.map((a) => a.id).toList(),
        'starCost': starCost,
        'isFirstFree': isFirstFree,
      };

  static MathDiagnosticRun fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['items'];
    final items = <MathDiagnosticItemResult>[];
    if (itemsRaw is List) {
      for (final raw in itemsRaw) {
        if (raw is Map<String, dynamic>) {
          items.add(MathDiagnosticItemResult.fromJson(raw));
        } else if (raw is Map) {
          items.add(MathDiagnosticItemResult.fromJson(
            raw.map((k, v) => MapEntry(k.toString(), v)),
          ));
        }
      }
    }
    final scoreRaw = json['axisScores'];
    final scores = <MathDiagnosticAxis, double>{};
    if (scoreRaw is Map) {
      for (final entry in scoreRaw.entries) {
        final axis = _axisOf(entry.key.toString());
        if (axis == null) continue;
        final n = entry.value;
        scores[axis] = n is num ? n.toDouble() : double.tryParse('$n') ?? 0;
      }
    }
    final areaRaw = json['examAreaFilters'];
    final areas = <MathDiagnosticAxis>{};
    if (areaRaw is List) {
      for (final item in areaRaw) {
        final axis = _axisOf(item?.toString());
        if (axis != null) areas.add(axis);
      }
    }
    return MathDiagnosticRun(
      id: json['id']?.toString() ?? '',
      completedAtMs: _asInt(json['completedAtMs']),
      kind: MathDiagnosticKind.parse(json['kind']?.toString()),
      target: MathDiagnosticTarget.tryParse(json['target']?.toString()) ??
          MathDiagnosticTarget.m2,
      questionCount: _asInt(json['questionCount']),
      items: items,
      axisScores: scores,
      overallScore: json['overallScore'] is num
          ? (json['overallScore'] as num).toDouble()
          : double.tryParse('${json['overallScore']}') ?? 0,
      examUnitIds: _stringSet(json['examUnitIds']),
      examAreaFilters: areas,
      starCost: _asInt(json['starCost']),
      isFirstFree: json['isFirstFree'] == true,
    );
  }
}

class MathDiagnosticStore {
  const MathDiagnosticStore({
    this.runs = const <MathDiagnosticRun>[],
    this.plan = const MathAutoPlanState(),
    this.hasUsedFreeDiagnostic = false,
  });

  final List<MathDiagnosticRun> runs;
  final MathAutoPlanState plan;
  final bool hasUsedFreeDiagnostic;

  MathDiagnosticRun? get latest => runs.isEmpty ? null : runs.first;

  MathDiagnosticRun? previousOf(MathDiagnosticRun current) {
    final i = runs.indexWhere((r) => r.id == current.id);
    if (i < 0 || i + 1 >= runs.length) {
      return runs.length >= 2 && runs.first.id == current.id
          ? runs[1]
          : (i < 0 && runs.isNotEmpty ? runs.first : null);
    }
    return runs[i + 1];
  }

  Map<String, dynamic> toJson() => {
        'runs': runs.map((e) => e.toJson()).toList(),
        'plan': plan.toJson(),
        'hasUsedFreeDiagnostic': hasUsedFreeDiagnostic,
      };

  static MathDiagnosticStore fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MathDiagnosticStore();
    final runsRaw = json['runs'] ?? json['results'];
    final runs = <MathDiagnosticRun>[];
    if (runsRaw is List) {
      for (final raw in runsRaw) {
        if (raw is Map<String, dynamic>) {
          runs.add(MathDiagnosticRun.fromJson(raw));
        } else if (raw is Map) {
          runs.add(MathDiagnosticRun.fromJson(
            raw.map((k, v) => MapEntry(k.toString(), v)),
          ));
        }
      }
    }
    final planRaw = json['plan'];
    return MathDiagnosticStore(
      runs: runs,
      plan: planRaw is Map<String, dynamic>
          ? MathAutoPlanState.fromJson(planRaw)
          : planRaw is Map
              ? MathAutoPlanState.fromJson(
                  planRaw.map((k, v) => MapEntry(k.toString(), v)),
                )
              : const MathAutoPlanState(),
      hasUsedFreeDiagnostic: json['hasUsedFreeDiagnostic'] == true,
    );
  }
}

int mathDiagnosticStarCost({
  required int questionCount,
  required bool isFirstFree,
}) {
  if (isFirstFree) return 0;
  return (questionCount / 2).ceil();
}

MathDiagnosticAxis? _axisOf(String? raw) {
  if (raw == null) return null;
  for (final v in MathDiagnosticAxis.values) {
    if (v.id == raw || v.name == raw) return v;
  }
  return null;
}

CurriculumProgressTab _tabOf(String? raw) {
  for (final v in CurriculumProgressTab.values) {
    if (v.name == raw) return v;
  }
  // 예전 저장값 'elementary'(초등 탭 하나)와 알 수 없는 값은 진단의 초등 묶음으로 읽는다.
  return elementaryDiagnosticTab;
}

Set<String> _stringSet(dynamic raw) {
  if (raw is! List) return <String>{};
  return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toSet();
}

List<String> _stringList(dynamic raw) {
  if (raw is! List) return const <String>[];
  return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
}

int _asInt(dynamic raw, {int fallback = 0}) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return int.tryParse('$raw') ?? fallback;
}
