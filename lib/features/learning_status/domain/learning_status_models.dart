import 'package:flutter/material.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_score_policy.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

/// 6과목 학습 스테이터스 축 정의.
enum StatusSubject {
  math,
  science,
  social,
  english,
  korean,
  informatics;

  String get id => name;

  String get labelKo => switch (this) {
        StatusSubject.math => '수학',
        StatusSubject.science => '과학',
        StatusSubject.social => '사회',
        StatusSubject.english => '영어',
        StatusSubject.korean => '국어',
        StatusSubject.informatics => '정보',
      };

  Color get accentColor => switch (this) {
        StatusSubject.math => const Color(0xFF286376),
        StatusSubject.science => const Color(0xFF6E4B8A),
        StatusSubject.social => const Color(0xFF5A7A3A),
        StatusSubject.english => const Color(0xFF396594),
        StatusSubject.korean => const Color(0xFF24756D),
        StatusSubject.informatics => const Color(0xFF9C5E2E),
      };

  IconData get icon => switch (this) {
        StatusSubject.math => Icons.functions_rounded,
        StatusSubject.science => Icons.science_rounded,
        StatusSubject.social => Icons.public_rounded,
        StatusSubject.english => Icons.translate_rounded,
        StatusSubject.korean => Icons.menu_book_rounded,
        StatusSubject.informatics => Icons.memory_rounded,
      };

  /// 과목별 세부 진단 척도(수학 5, 과학 5, 사회 4, 영어 5, 국어 4, 정보 4).
  List<DiagnosticAxisSpec> get axisSpecs => switch (this) {
        StatusSubject.math => const [
            DiagnosticAxisSpec(
              id: 'concept',
              labelKo: '개념 이해',
              descriptionKo: '핵심 개념·원리 및 O/X 확인 정확도',
            ),
            DiagnosticAxisSpec(
              id: 'calculation',
              labelKo: '연산·정확도',
              descriptionKo: '기본 계산과 실수 없는 풀이 정확도',
            ),
            DiagnosticAxisSpec(
              id: 'speed',
              labelKo: '풀이 속도',
              descriptionKo: '문항당 평균 풀이 시간 기반 속도 지표',
            ),
            DiagnosticAxisSpec(
              id: 'application',
              labelKo: '유형 응용',
              descriptionKo: '응용·심화 유형 문제 해결 완성도',
            ),
            DiagnosticAxisSpec(
              id: 'condition',
              labelKo: '조건 해석',
              descriptionKo: '문제 조건 분석 및 단계별 풀이력',
            ),
          ],
        StatusSubject.science => const [
            DiagnosticAxisSpec(
              id: 'concept',
              labelKo: '개념 이해',
              descriptionKo: '단원 핵심 과학 개념 이해도',
            ),
            DiagnosticAxisSpec(
              id: 'data',
              labelKo: '자료·그래프 해석',
              descriptionKo: '표·그래프·실험 자료 해석 능력',
            ),
            DiagnosticAxisSpec(
              id: 'ox',
              labelKo: '지문 판별(O/X)',
              descriptionKo: '과학 지문 정오 판별 정확도',
            ),
            DiagnosticAxisSpec(
              id: 'principle',
              labelKo: '원리 적용',
              descriptionKo: '실험 상황 및 일상 원리 적용력',
            ),
            DiagnosticAxisSpec(
              id: 'mock',
              labelKo: '실전 완성도',
              descriptionKo: '단원 평가·모의고사 실전 성취도',
            ),
          ],
        StatusSubject.social => const [
            DiagnosticAxisSpec(
              id: 'concept',
              labelKo: '핵심 개념',
              descriptionKo: '사회·역사 핵심 개념 이해도',
            ),
            DiagnosticAxisSpec(
              id: 'chart',
              labelKo: '사례·도표 해석',
              descriptionKo: '사례·지도·도표 자료 분석력',
            ),
            DiagnosticAxisSpec(
              id: 'choice',
              labelKo: '보기 판별',
              descriptionKo: '선지 비교 및 오답 함정 판별력',
            ),
            DiagnosticAxisSpec(
              id: 'exam',
              labelKo: '단원 실전',
              descriptionKo: '소단원·종합 평가 완성도',
            ),
          ],
        StatusSubject.english => const [
            DiagnosticAxisSpec(
              id: 'vocab',
              labelKo: '어휘력',
              descriptionKo: '영단어·표현 암기 및 활용 정확도',
            ),
            DiagnosticAxisSpec(
              id: 'grammar_concept',
              labelKo: '문법 이해',
              descriptionKo: '영문법 핵심 규칙 이해도',
            ),
            DiagnosticAxisSpec(
              id: 'grammar_apply',
              labelKo: '문법 적용·작문',
              descriptionKo: '문장 완성·작문 적용 능력',
            ),
            DiagnosticAxisSpec(
              id: 'reading',
              labelKo: '독해·지문 분석',
              descriptionKo: '지문 구조 파악 및 독해 정확도',
            ),
            DiagnosticAxisSpec(
              id: 'speed',
              labelKo: '풀이 속도',
              descriptionKo: '문항당 평균 풀이 시간 기반 속도 지표',
            ),
          ],
        StatusSubject.korean => const [
            DiagnosticAxisSpec(
              id: 'vocab',
              labelKo: '어휘·맞춤법',
              descriptionKo: '기초 어휘·맞춤법 정확도',
            ),
            DiagnosticAxisSpec(
              id: 'grammar',
              labelKo: '문법 개념',
              descriptionKo: '국어 문법 원리 이해도',
            ),
            DiagnosticAxisSpec(
              id: 'nonfiction',
              labelKo: '비문학 독해',
              descriptionKo: '비문학 지문 독해 및 추론 정확도',
            ),
            DiagnosticAxisSpec(
              id: 'focus',
              labelKo: '지문 집중도',
              descriptionKo: '읽기·풀이 시간 기반 집중 유지도',
            ),
          ],
        StatusSubject.informatics => const [
            DiagnosticAxisSpec(
              id: 'concept',
              labelKo: '기초 개념',
              descriptionKo: '컴퓨팅·정보 기초 개념 이해도',
            ),
            DiagnosticAxisSpec(
              id: 'algorithm',
              labelKo: '논리·알고리즘',
              descriptionKo: '절차적 사고·알고리즘 구성력',
            ),
            DiagnosticAxisSpec(
              id: 'data',
              labelKo: '자료 표현',
              descriptionKo: '데이터 구조·표현 이해도',
            ),
            DiagnosticAxisSpec(
              id: 'problem_solving',
              labelKo: '문제 해결',
              descriptionKo: '실습·응용 문제 해결 완성도',
            ),
          ],
      };

  static StatusSubject? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final s in values) {
      if (s.name == raw) return s;
    }
    return null;
  }
}

class DiagnosticAxisSpec {
  const DiagnosticAxisSpec({
    required this.id,
    required this.labelKo,
    required this.descriptionKo,
  });

  final String id;
  final String labelKo;
  final String descriptionKo;
}

/// 개별 진단 척도 결과. [score]가 null이면 아직 학습하지 않은 「측정 전」 상태다.
class DiagnosticAxisScore {
  const DiagnosticAxisScore({
    required this.spec,
    required this.score,
    this.sampleCount = 0,
  });

  final DiagnosticAxisSpec spec;

  /// 0..100 점수. 미학습 축은 0이 아니라 null(측정 전)로 표현한다.
  final double? score;
  final int sampleCount;

  bool get isMeasured => score != null;
  bool get needsFocus => score != null && score! < 60.0;
}

class WeakUnitSummary {
  const WeakUnitSummary({
    required this.subject,
    required this.unitId,
    required this.unitTitle,
    required this.scorePercent,
    required this.reasonKo,
  });

  final StatusSubject subject;
  final String unitId;
  final String unitTitle;
  final double scorePercent;
  final String reasonKo;

  Map<String, dynamic> toJson() => {
        'subject': subject.id,
        'unitId': unitId,
        'unitTitle': unitTitle,
        'scorePercent': scorePercent,
        'reasonKo': reasonKo,
      };

  static WeakUnitSummary? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final subject = StatusSubject.tryParse(raw['subject']?.toString());
    final unitId = raw['unitId']?.toString() ?? '';
    final unitTitle = raw['unitTitle']?.toString() ?? '';
    final score = (raw['scorePercent'] as num?)?.toDouble();
    if (subject == null || unitTitle.isEmpty || score == null) return null;
    return WeakUnitSummary(
      subject: subject,
      unitId: unitId,
      unitTitle: unitTitle,
      scorePercent: score.clamp(0.0, 100.0),
      reasonKo: raw['reasonKo']?.toString() ?? '복습 추천',
    );
  }
}

class SubjectStatusSnapshot {
  const SubjectStatusSnapshot({
    required this.subject,
    required this.progressPercent,
    required this.masteryPercent,
    required this.completedCount,
    required this.totalCount,
    required this.sGradeCount,
    required this.avgSolveSeconds,
    required this.axes,
    required this.weakUnits,
    this.adjustedAccuracyPercent,
    this.repeatCountKnown = false,
  });

  final StatusSubject subject;
  final double progressPercent;
  final double masteryPercent;
  final int completedCount;
  final int totalCount;
  final int sGradeCount;
  final double? avgSolveSeconds;
  final List<DiagnosticAxisScore> axes;
  final List<WeakUnitSummary> weakUnits;

  /// 반복 학습 횟수를 반영해 보정한 단원 평균 정답률(0~100).
  /// 값이 없으면(이전 계산 경로) 기존 숙련도를 그대로 쓴다.
  final double? adjustedAccuracyPercent;

  /// 단원별 반복 학습 횟수 기록을 쓸 수 있었는지 여부.
  final bool repeatCountKnown;

  bool get hasAnyStudy => completedCount > 0 || axes.any((a) => a.isMeasured);

  /// 반복 보정 평균 정답률.
  double get reportAccuracyPercent =>
      (adjustedAccuracyPercent ?? masteryPercent).clamp(0.0, 100.0);

  /// 학습한 단원이 기준(5단원) 이상이라 평균 정답률을 확정할 수 있는지.
  bool get accuracyConfirmed =>
      GuardianScorePolicy.accuracyConfirmed(completedCount);

  /// 평균 정답률 표시 문구(부족하면 '측정 중 (N/5단원)').
  String get accuracyLabelKo =>
      GuardianScorePolicy.accuracyLabelKo(completedCount, reportAccuracyPercent);

  /// 종합 완성도 = 진도율 × 반복 보정 평균 정답률 ÷ 100.
  double get completionPercent => GuardianScorePolicy.completionPercent(
        progressPercent,
        reportAccuracyPercent,
      );
}

class GradeLearningStatus {
  const GradeLearningStatus({
    required this.grade,
    required this.academicYear,
    required this.benchmarkPercent,
    required this.benchmarkLabelKo,
    required this.subjects,
    required this.overallProgressPercent,
    required this.overallMasteryPercent,
    required this.weakUnits,
    required this.focusedMinutes7d,
    required this.avgSolveSeconds,
  });

  final LearnerGradeChoice grade;
  final int academicYear;
  final double benchmarkPercent;
  final String benchmarkLabelKo;
  final Map<StatusSubject, SubjectStatusSnapshot> subjects;
  final double overallProgressPercent;
  final double overallMasteryPercent;
  final List<WeakUnitSummary> weakUnits;
  final int focusedMinutes7d;
  final double? avgSolveSeconds;

  /// 6과목 반복 보정 평균 정답률(학습 단원 수로 가중한 평균).
  double get overallReportAccuracyPercent {
    var weighted = 0.0;
    var units = 0;
    for (final s in subjects.values) {
      if (s.completedCount <= 0) continue;
      weighted += s.reportAccuracyPercent * s.completedCount;
      units += s.completedCount;
    }
    if (units == 0) return 0.0;
    return (weighted / units).clamp(0.0, 100.0);
  }

  /// 6과목 전체에서 학습한 단원 수.
  int get totalStudiedUnits =>
      subjects.values.fold<int>(0, (sum, s) => sum + s.completedCount);

  /// 전체 학습 단원이 기준 이상인지.
  bool get overallAccuracyConfirmed =>
      GuardianScorePolicy.accuracyConfirmed(totalStudiedUnits);

  /// 전체 평균 정답률 표시 문구.
  String get overallAccuracyLabelKo => GuardianScorePolicy.accuracyLabelKo(
        totalStudiedUnits,
        overallReportAccuracyPercent,
      );

  /// 6과목 종합 완성도 = 종합 진도율 × 반복 보정 평균 정답률 ÷ 100.
  double get overallCompletionPercent => GuardianScorePolicy.completionPercent(
        overallProgressPercent,
        overallReportAccuracyPercent,
      );

  /// 어느 과목이라도 반복 횟수 기록을 쓸 수 있었는지.
  bool get anyRepeatCountKnown =>
      subjects.values.any((s) => s.repeatCountKnown);
}

/// 매년 3월 1일 자동 진급 직전 보관되는 전년도 통지표 스냅샷.
class YearlyReportCardSnapshot {
  const YearlyReportCardSnapshot({
    required this.academicYear,
    required this.gradeId,
    required this.gradeLabelKo,
    required this.archivedAt,
    required this.overallProgressPercent,
    required this.overallMasteryPercent,
    required this.subjectProgress,
    required this.subjectMastery,
    required this.axisScores,
    required this.weakUnits,
    this.focusedMinutesTotal = 0,
  });

  final int academicYear;
  final String gradeId;
  final String gradeLabelKo;
  final DateTime archivedAt;
  final double overallProgressPercent;
  final double overallMasteryPercent;
  final Map<String, double> subjectProgress;
  final Map<String, double> subjectMastery;
  final Map<String, Map<String, double?>> axisScores;
  final List<WeakUnitSummary> weakUnits;
  final int focusedMinutesTotal;

  LearnerGradeChoice? get gradeChoice => LearnerGradeChoice.tryParse(gradeId);

  Map<String, dynamic> toJson() => {
        'academicYear': academicYear,
        'gradeId': gradeId,
        'gradeLabelKo': gradeLabelKo,
        'archivedAt': archivedAt.toIso8601String(),
        'overallProgressPercent': overallProgressPercent,
        'overallMasteryPercent': overallMasteryPercent,
        'subjectProgress': subjectProgress,
        'subjectMastery': subjectMastery,
        'axisScores': axisScores,
        'weakUnits': [for (final w in weakUnits) w.toJson()],
        'focusedMinutesTotal': focusedMinutesTotal,
      };

  static YearlyReportCardSnapshot? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final academicYear = (raw['academicYear'] as num?)?.toInt();
    final gradeId = raw['gradeId']?.toString();
    if (academicYear == null || gradeId == null || gradeId.isEmpty) return null;

    final spRaw = raw['subjectProgress'];
    final smRaw = raw['subjectMastery'];
    final axRaw = raw['axisScores'];
    final wuRaw = raw['weakUnits'];

    final subjectProgress = <String, double>{};
    if (spRaw is Map) {
      for (final e in spRaw.entries) {
        final v = (e.value as num?)?.toDouble();
        if (v != null) subjectProgress[e.key.toString()] = v.clamp(0.0, 100.0);
      }
    }
    final subjectMastery = <String, double>{};
    if (smRaw is Map) {
      for (final e in smRaw.entries) {
        final v = (e.value as num?)?.toDouble();
        if (v != null) subjectMastery[e.key.toString()] = v.clamp(0.0, 100.0);
      }
    }
    final axisScores = <String, Map<String, double?>>{};
    if (axRaw is Map) {
      for (final e in axRaw.entries) {
        if (e.value is! Map) continue;
        final inner = <String, double?>{};
        for (final ae in (e.value as Map).entries) {
          inner[ae.key.toString()] = (ae.value as num?)?.toDouble();
        }
        axisScores[e.key.toString()] = inner;
      }
    }
    final weakUnits = <WeakUnitSummary>[];
    if (wuRaw is List) {
      for (final item in wuRaw) {
        final parsed = WeakUnitSummary.fromJson(item);
        if (parsed != null) weakUnits.add(parsed);
      }
    }

    return YearlyReportCardSnapshot(
      academicYear: academicYear,
      gradeId: gradeId,
      gradeLabelKo: raw['gradeLabelKo']?.toString() ??
          (LearnerGradeChoice.tryParse(gradeId)?.labelKo ?? gradeId),
      archivedAt:
          DateTime.tryParse(raw['archivedAt']?.toString() ?? '') ??
          DateTime(academicYear + 1, 3, 1),
      overallProgressPercent:
          ((raw['overallProgressPercent'] as num?)?.toDouble() ?? 0.0)
              .clamp(0.0, 100.0),
      overallMasteryPercent:
          ((raw['overallMasteryPercent'] as num?)?.toDouble() ?? 0.0)
              .clamp(0.0, 100.0),
      subjectProgress: subjectProgress,
      subjectMastery: subjectMastery,
      axisScores: axisScores,
      weakUnits: weakUnits,
      focusedMinutesTotal:
          (raw['focusedMinutesTotal'] as num?)?.toInt() ?? 0,
    );
  }
}

/// 전년도 통지표 또는 이전 학년 기록 조회 결과.
class PreviousYearReportViewData {
  const PreviousYearReportViewData({
    required this.isArchivedReportCard,
    required this.badgeLabelKo,
    required this.academicYear,
    required this.grade,
    required this.overallProgressPercent,
    required this.overallMasteryPercent,
    required this.masteryDeltaFromPrevious,
    required this.subjectProgress,
    required this.subjectMastery,
    required this.weakUnits,
  });

  final bool isArchivedReportCard;
  final String badgeLabelKo;
  final int academicYear;
  final LearnerGradeChoice grade;
  final double overallProgressPercent;
  final double overallMasteryPercent;
  final double? masteryDeltaFromPrevious;
  final Map<StatusSubject, double> subjectProgress;
  final Map<StatusSubject, double> subjectMastery;
  final List<WeakUnitSummary> weakUnits;
}

/// 대한민국 학년도(3월 1일 시작) 계산 및 진급 규칙.
abstract final class KoreanAcademicYear {
  static int fromDate(DateTime date) {
    return date.month >= 3 ? date.year : date.year - 1;
  }

  static const List<LearnerGradeChoice> schoolOrder = [
    LearnerGradeChoice.e1,
    LearnerGradeChoice.e2,
    LearnerGradeChoice.e3,
    LearnerGradeChoice.e4,
    LearnerGradeChoice.e5,
    LearnerGradeChoice.e6,
    LearnerGradeChoice.m1,
    LearnerGradeChoice.m2,
    LearnerGradeChoice.m3,
    LearnerGradeChoice.h1,
    LearnerGradeChoice.h2,
    LearnerGradeChoice.h3,
  ];

  static LearnerGradeChoice advanceGrade(
    LearnerGradeChoice grade,
    int delta,
  ) {
    if (delta <= 0 || grade == LearnerGradeChoice.none) return grade;
    final idx = schoolOrder.indexOf(grade);
    if (idx < 0) return grade;
    final nextIdx = idx + delta;
    if (nextIdx >= schoolOrder.length) return LearnerGradeChoice.none;
    return schoolOrder[nextIdx];
  }

  static LearnerGradeChoice? previousGradeOf(LearnerGradeChoice grade) {
    final idx = schoolOrder.indexOf(grade);
    if (idx <= 0) return null;
    return schoolOrder[idx - 1];
  }
}

/// 학년별 권장 평균 기준선(점선 도형).
abstract final class RecommendedGradeBenchmark {
  static ({double percent, String labelKo}) forDate(DateTime date) {
    return switch (date.month) {
      3 || 4 => (percent: 45.0, labelKo: '1학기 초 권장 평균'),
      5 || 6 => (percent: 65.0, labelKo: '1학기 중간·기말 권장 평균'),
      7 || 8 => (percent: 75.0, labelKo: '1학기 마무리 권장 평균'),
      9 || 10 => (percent: 60.0, labelKo: '2학기 초 권장 평균'),
      _ => (percent: 80.0, labelKo: '학년 마무리 권장 평균'),
    };
  }
}
