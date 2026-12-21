import 'package:flutter/material.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_study_insights.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

/// 보호자가 등록한 자녀 프로필(최대 3명).
class GuardianChildProfile {
  const GuardianChildProfile({
    required this.id,
    required this.name,
    required this.grade,
    this.inviteCode,
    this.isLocalDevice = false,
    this.memo = '',
    required this.createdAt,
    this.remoteUid,
  });

  final String id;
  final String name;
  final LearnerGradeChoice grade;
  final String? inviteCode;
  final bool isLocalDevice;
  final String memo;
  final DateTime createdAt;

  /// 선생님 학생관리에서 연 담당 학생의 클라우드 uid.
  /// 있으면 아이디코드 조회 없이 이 uid로 학습 기록을 불러오고 숙제를 보낸다.
  final String? remoteUid;

  GuardianChildProfile copyWith({
    String? name,
    LearnerGradeChoice? grade,
    String? inviteCode,
    bool clearInviteCode = false,
    bool? isLocalDevice,
    String? memo,
  }) {
    return GuardianChildProfile(
      id: id,
      name: name ?? this.name,
      grade: grade ?? this.grade,
      inviteCode: clearInviteCode ? null : (inviteCode ?? this.inviteCode),
      isLocalDevice: isLocalDevice ?? this.isLocalDevice,
      memo: memo ?? this.memo,
      createdAt: createdAt,
      remoteUid: remoteUid,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'grade': grade.id,
        if (inviteCode != null && inviteCode!.isNotEmpty)
          'inviteCode': inviteCode,
        'isLocalDevice': isLocalDevice,
        'memo': memo,
        'createdAt': createdAt.toIso8601String(),
      };

  static GuardianChildProfile? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString() ?? '';
    final name = raw['name']?.toString().trim() ?? '';
    final grade = LearnerGradeChoice.tryParse(raw['grade']?.toString());
    if (id.isEmpty || name.isEmpty || grade == null) return null;
    return GuardianChildProfile(
      id: id,
      name: name,
      grade: grade,
      inviteCode: raw['inviteCode']?.toString(),
      isLocalDevice: raw['isLocalDevice'] == true,
      memo: raw['memo']?.toString() ?? '',
      createdAt: DateTime.tryParse(raw['createdAt']?.toString() ?? '') ??
          DateTime(2026, 3, 1),
    );
  }
}

/// 시간 × 정답률 4분면 진단 분류.
enum SolveQuadrant {
  fastAccurate,
  carefulAccurate,
  hastyGuess,
  needsConceptReview;

  String get labelKo => switch (this) {
        SolveQuadrant.fastAccurate => '빠르고 정확',
        SolveQuadrant.carefulAccurate => '꼼꼼한 이해',
        SolveQuadrant.hastyGuess => '성급함·찍기 주의',
        SolveQuadrant.needsConceptReview => '개념 재학습 필요',
      };

  Color get color => switch (this) {
        SolveQuadrant.fastAccurate => const Color(0xFF15803D),
        SolveQuadrant.carefulAccurate => const Color(0xFF1D4ED8),
        SolveQuadrant.hastyGuess => const Color(0xFFD97706),
        SolveQuadrant.needsConceptReview => const Color(0xFFB91C1C),
      };

  static SolveQuadrant classify({
    required double avgSeconds,
    required double accuracyPercent,
  }) {
    final accurate = accuracyPercent >= 70.0;
    if (accurate) {
      return avgSeconds <= 45.0
          ? SolveQuadrant.fastAccurate
          : SolveQuadrant.carefulAccurate;
    }
    return avgSeconds <= 35.0
        ? SolveQuadrant.hastyGuess
        : SolveQuadrant.needsConceptReview;
  }
}

class QuadrantPoint {
  const QuadrantPoint({
    required this.subject,
    required this.labelKo,
    required this.avgSeconds,
    required this.accuracyPercent,
    required this.quadrant,
  });

  final StatusSubject subject;
  final String labelKo;
  final double avgSeconds;
  final double accuracyPercent;
  final SolveQuadrant quadrant;
}

class SubjectPreferenceStat {
  const SubjectPreferenceStat({
    required this.subject,
    required this.ratio,
    required this.focusedSeconds,
    this.tagKo,
  });

  final StatusSubject subject;
  final double ratio;
  final int focusedSeconds;

  /// '선호 과목' / '회피 주의' / null
  final String? tagKo;
}

class DailyFocusBar {
  const DailyFocusBar({
    required this.dateKey,
    required this.weekdayKo,
    required this.focusedMinutes,
    required this.questionCount,
  });

  final String dateKey;
  final String weekdayKo;
  final int focusedMinutes;
  final int questionCount;
}

class GuardianChildReport {
  const GuardianChildReport({
    required this.child,
    required this.status,
    required this.previousYearReport,
    required this.isRemoteData,
    required this.remoteStatusMessageKo,
    required this.hasAnyLearningData,
    required this.benchmarkDeltaPercent,
    required this.dailyFocus7d,
    required this.avgDailyFocusedMinutes7d,
    required this.avgSolveSeconds,
    required this.quadrantPoints,
    required this.preferences,
    required this.coachingMessages,
    this.recentActivities = const [],
    this.insights = const GuardianStudyInsights(),
  });

  final GuardianChildProfile child;
  final GradeLearningStatus status;
  final PreviousYearReportViewData? previousYearReport;
  final bool isRemoteData;
  final String? remoteStatusMessageKo;
  final bool hasAnyLearningData;
  final double benchmarkDeltaPercent;
  final List<DailyFocusBar> dailyFocus7d;
  final double avgDailyFocusedMinutes7d;
  final double? avgSolveSeconds;
  final List<QuadrantPoint> quadrantPoints;
  final List<SubjectPreferenceStat> preferences;
  final List<String> coachingMessages;

  /// 최근 학습 기록(최신순, 최대 20건).
  final List<GuardianRecentActivity> recentActivities;

  /// 「최근학습·숙제」 탭 집계(단원별 기록·비중·활동 요약).
  final GuardianStudyInsights insights;
}

/// 보호자 리포트 「최근 학습한 내용」 한 건(실제 저장된 기록만).
class GuardianRecentActivity {
  const GuardianRecentActivity({
    required this.at,
    required this.subject,
    required this.unitId,
    required this.titleKo,
    required this.resultKo,
  });

  /// 저장된 학습 시각. 시각이 없는 레거시 기록은 null.
  final DateTime? at;
  final StatusSubject subject;
  final String unitId;
  final String titleKo;

  /// 등급·정답률·점수·소요시간 중 실제 존재하는 값.
  final String resultKo;
}

/// 최근 학습 기록의 날짜별 묶음.
class GuardianRecentActivityDayGroup {
  const GuardianRecentActivityDayGroup({
    required this.dateKey,
    required this.headerKo,
    required this.items,
    this.undated = false,
  });

  final String dateKey;
  final String headerKo;
  final List<GuardianRecentActivity> items;
  final bool undated;
}
