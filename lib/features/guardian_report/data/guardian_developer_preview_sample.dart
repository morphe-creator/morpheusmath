import 'package:morpheusmath/features/guardian_report/data/guardian_study_insights.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

/// 개발자 보호자 체험에서만 쓰는 체험용 샘플 자녀 id 접두사.
const String kDeveloperGuardianSampleIdPrefix = 'dev-guardian-sample-';

bool isDeveloperGuardianSampleChild(GuardianChildProfile child) =>
    child.id.startsWith(kDeveloperGuardianSampleIdPrefix);

class _SampleUnit {
  const _SampleUnit(
    this.subject,
    this.unitId,
    this.titleKo,
    this.score,
    this.repeat,
    this.seconds,
    this.daysAgo,
  );

  final StatusSubject subject;
  final String unitId;
  final String titleKo;
  final double score;
  final int repeat;
  final double seconds;
  final int daysAgo;
}

class _SampleChildSpec {
  const _SampleChildSpec({
    required this.id,
    required this.name,
    required this.grade,
    required this.subjects,
    required this.units,
    required this.dailyMinutes,
    required this.coaching,
  });

  final String id;
  final String name;
  final LearnerGradeChoice grade;

  /// 과목별 (진도율, 평균 정답률, 완료 단원, 전체 단원, 평균 풀이 초).
  final Map<StatusSubject, (double, double, int, int, double)> subjects;
  final List<_SampleUnit> units;
  final List<int> dailyMinutes;
  final List<String> coaching;
}

const _specs = <_SampleChildSpec>[
  _SampleChildSpec(
    id: '${kDeveloperGuardianSampleIdPrefix}e4',
    name: '하늘',
    grade: LearnerGradeChoice.e4,
    subjects: {
      StatusSubject.math: (62, 84, 13, 21, 38),
      StatusSubject.science: (48, 76, 8, 17, 44),
      StatusSubject.social: (41, 71, 6, 15, 52),
      StatusSubject.english: (55, 88, 11, 20, 26),
      StatusSubject.korean: (50, 69, 7, 14, 47),
      StatusSubject.informatics: (30, 80, 3, 10, 41),
    },
    units: [
      _SampleUnit(StatusSubject.math, 'SAMPLE-E4-M1', '큰 수의 곱셈과 나눗셈', 92, 1, 34, 0),
      _SampleUnit(StatusSubject.english, 'SAMPLE-E4-E1', '가족·친구 소개 표현', 90, 2, 24, 0),
      _SampleUnit(StatusSubject.math, 'SAMPLE-E4-M2', '분수의 덧셈과 뺄셈', 64, 3, 58, 1),
      _SampleUnit(StatusSubject.korean, 'SAMPLE-E4-K1', '이야기의 흐름 파악하기', 66, 2, 49, 1),
      _SampleUnit(StatusSubject.science, 'SAMPLE-E4-S1', '식물의 한살이', 78, 1, 42, 2),
      _SampleUnit(StatusSubject.social, 'SAMPLE-E4-C1', '우리 지역의 모습', 58, 3, 55, 3),
      _SampleUnit(StatusSubject.math, 'SAMPLE-E4-M3', '들이와 무게', 86, 1, 36, 4),
      _SampleUnit(StatusSubject.korean, 'SAMPLE-E4-K2', '낱말의 뜻 짐작하기', 72, 1, 45, 5),
      _SampleUnit(StatusSubject.informatics, 'SAMPLE-E4-I1', '순서대로 생각하기', 80, 1, 40, 6),
    ],
    dailyMinutes: [25, 0, 30, 20, 35, 40, 15],
    coaching: [
      '수학 「분수의 덧셈과 뺄셈」과 사회 「우리 지역의 모습」은 여러 번 다시 풀었지만 정답률이 낮아 보충이 필요해요.',
      '영어는 빠르고 정확하게 풀고 있어요. 국어 독해는 천천히 근거를 찾는 연습을 권해요.',
    ],
  ),
  _SampleChildSpec(
    id: '${kDeveloperGuardianSampleIdPrefix}m1',
    name: '도윤',
    grade: LearnerGradeChoice.m1,
    subjects: {
      StatusSubject.math: (58, 74, 9, 16, 55),
      StatusSubject.science: (52, 81, 7, 14, 40),
      StatusSubject.social: (46, 77, 6, 13, 43),
      StatusSubject.english: (63, 70, 10, 16, 33),
      StatusSubject.korean: (44, 83, 6, 14, 50),
      StatusSubject.informatics: (36, 66, 4, 11, 48),
    },
    units: [
      _SampleUnit(StatusSubject.science, 'SAMPLE-M1-S1', '생물의 구성과 다양성', 88, 1, 38, 0),
      _SampleUnit(StatusSubject.math, 'SAMPLE-M1-M1', '정수와 유리수', 68, 3, 62, 0),
      _SampleUnit(StatusSubject.english, 'SAMPLE-M1-E1', '현재진행형과 빈도부사', 72, 2, 31, 1),
      _SampleUnit(StatusSubject.korean, 'SAMPLE-M1-K1', '설명하는 글 읽기', 85, 1, 47, 2),
      _SampleUnit(StatusSubject.math, 'SAMPLE-M1-M2', '문자와 식', 61, 2, 66, 2),
      _SampleUnit(StatusSubject.social, 'SAMPLE-M1-C1', '내가 사는 세계', 79, 1, 41, 3),
      _SampleUnit(StatusSubject.informatics, 'SAMPLE-M1-I1', '자료의 디지털 표현', 64, 2, 52, 4),
      _SampleUnit(StatusSubject.math, 'SAMPLE-M1-M3', '소인수분해', 90, 1, 44, 5),
      _SampleUnit(StatusSubject.english, 'SAMPLE-M1-E2', '기초 어휘 복습', 82, 1, 22, 6),
    ],
    dailyMinutes: [30, 20, 0, 45, 25, 50, 35],
    coaching: [
      '수학 「정수와 유리수」와 「문자와 식」은 반복 횟수가 많고 풀이 시간이 길어 개념 복습을 권해요.',
      '과학·국어는 정답률이 안정적이에요. 정보는 학습한 단원이 적어 조금씩 늘려 가면 좋아요.',
    ],
  ),
];

/// 체험용 샘플 자녀 프로필(저장하지 않는 메모리 전용).
List<GuardianChildProfile> developerGuardianSampleChildren({DateTime? now}) {
  final clock = now ?? DateTime.now();
  return [
    for (final s in _specs)
      GuardianChildProfile(
        id: s.id,
        name: s.name,
        grade: s.grade,
        memo: '개발자 보호자 체험용 샘플',
        createdAt: clock,
      ),
  ];
}

const _weekdays = <String>['월', '화', '수', '목', '금', '토', '일'];

String _dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

List<DiagnosticAxisScore> _axes(StatusSubject subject, double base) {
  final specs = subject.axisSpecs;
  return [
    for (var i = 0; i < specs.length; i++)
      DiagnosticAxisScore(
        spec: specs[i],
        score: (base + ((i % 3) - 1) * 7).clamp(0, 100).toDouble(),
        sampleCount: 6 + i,
      ),
  ];
}

/// 샘플 자녀 id에 해당하는 체험용 리포트. 샘플이 아니면 null.
GuardianChildReport? developerGuardianSampleReport(
  GuardianChildProfile child, {
  DateTime? now,
}) {
  _SampleChildSpec? spec;
  for (final s in _specs) {
    if (s.id == child.id) spec = s;
  }
  if (spec == null) return null;
  final clock = now ?? DateTime.now();
  final today = DateTime(clock.year, clock.month, clock.day);

  final subjects = <StatusSubject, SubjectStatusSnapshot>{};
  final weak = <WeakUnitSummary>[];
  var progressSum = 0.0;
  var masteryWeighted = 0.0;
  var completedSum = 0;
  for (final subject in StatusSubject.values) {
    final v = spec.subjects[subject]!;
    final weakUnits = [
      for (final u in spec.units)
        if (u.subject == subject && u.score < 70)
          WeakUnitSummary(
            subject: subject,
            unitId: u.unitId,
            unitTitle: u.titleKo,
            scorePercent: u.score,
            reasonKo: '정답률 ${u.score.round()}% · ${u.repeat}회 학습',
          ),
    ];
    weak.addAll(weakUnits);
    subjects[subject] = SubjectStatusSnapshot(
      subject: subject,
      progressPercent: v.$1,
      masteryPercent: v.$2,
      completedCount: v.$3,
      totalCount: v.$4,
      sGradeCount: (v.$3 / 3).floor(),
      avgSolveSeconds: v.$5,
      axes: _axes(subject, v.$2),
      weakUnits: weakUnits,
      adjustedAccuracyPercent: v.$2,
      repeatCountKnown: true,
    );
    progressSum += v.$1;
    masteryWeighted += v.$2 * v.$3;
    completedSum += v.$3;
  }
  final benchmark = RecommendedGradeBenchmark.forDate(clock);
  final overallMastery =
      completedSum == 0 ? 0.0 : masteryWeighted / completedSum;
  final status = GradeLearningStatus(
    grade: spec.grade,
    academicYear: KoreanAcademicYear.fromDate(clock),
    benchmarkPercent: benchmark.percent,
    benchmarkLabelKo: benchmark.labelKo,
    subjects: subjects,
    overallProgressPercent: progressSum / StatusSubject.values.length,
    overallMasteryPercent: overallMastery,
    weakUnits: weak,
    focusedMinutes7d: spec.dailyMinutes.fold<int>(0, (a, b) => a + b),
    avgSolveSeconds: 44,
  );

  final daily = <DailyFocusBar>[];
  for (var i = 6; i >= 0; i--) {
    final d = today.subtract(Duration(days: i));
    final minutes = spec.dailyMinutes[6 - i];
    daily.add(DailyFocusBar(
      dateKey: _dateKey(d),
      weekdayKo: _weekdays[d.weekday - 1],
      focusedMinutes: minutes,
      questionCount: minutes * 2,
    ));
  }

  final quadrants = <QuadrantPoint>[
    for (final subject in StatusSubject.values)
      QuadrantPoint(
        subject: subject,
        labelKo: subject.labelKo,
        avgSeconds: spec.subjects[subject]!.$5,
        accuracyPercent: spec.subjects[subject]!.$2,
        quadrant: SolveQuadrant.classify(
          avgSeconds: spec.subjects[subject]!.$5,
          accuracyPercent: spec.subjects[subject]!.$2,
        ),
      ),
  ];

  final totalMinutes = spec.dailyMinutes.fold<int>(0, (a, b) => a + b);
  final preferences = <SubjectPreferenceStat>[];
  final studied = <StatusSubject, int>{
    for (final subject in StatusSubject.values)
      subject: spec.units.where((u) => u.subject == subject).length,
  };
  final studiedTotal = studied.values.fold<int>(0, (a, b) => a + b);
  for (final subject in StatusSubject.values) {
    final share = studiedTotal == 0 ? 0.0 : studied[subject]! / studiedTotal;
    preferences.add(SubjectPreferenceStat(
      subject: subject,
      ratio: share,
      focusedSeconds: (totalMinutes * 60 * share).round(),
    ));
  }
  final sortedPrefs = [...preferences]
    ..sort((a, b) => b.ratio.compareTo(a.ratio));
  final tagged = <SubjectPreferenceStat>[
    for (final p in preferences)
      SubjectPreferenceStat(
        subject: p.subject,
        ratio: p.ratio,
        focusedSeconds: p.focusedSeconds,
        tagKo: p.subject == sortedPrefs.first.subject
            ? '선호 과목'
            : (p.subject == sortedPrefs.last.subject ? '회피 주의' : null),
      ),
  ];

  final activities = <GuardianRecentActivity>[
    for (final u in spec.units)
      GuardianRecentActivity(
        at: today
            .subtract(Duration(days: u.daysAgo))
            .add(Duration(hours: 19, minutes: 10 + u.daysAgo)),
        subject: u.subject,
        unitId: u.unitId,
        titleKo: u.titleKo,
        resultKo: '정답률 ${u.score.round()}%',
      ),
  ]..sort((a, b) => b.at!.compareTo(a.at!));

  final unitStats = <GuardianUnitStat>[
    for (final u in spec.units)
      GuardianUnitStat(
        subject: u.subject,
        unitId: u.unitId,
        titleKo: u.titleKo,
        scorePercent: u.score,
        repeatCount: u.repeat,
        avgSeconds: u.seconds,
        lastAt: today.subtract(Duration(days: u.daysAgo)),
      ),
  ];
  final baseline = spec.units.fold<double>(0, (a, u) => a + u.seconds) /
      spec.units.length;
  final insights = GuardianStudyInsights(
    units: unitStats,
    shares: [
      for (final p in tagged)
        GuardianSubjectShare(subject: p.subject, amount: p.ratio, share: p.ratio),
    ],
    shareBasisKo: '최근 학습한 단원 수 기준',
    repeatDataAvailable: true,
    lastStudyAt: activities.first.at,
    weekCompletedUnits: spec.units.length,
    streakDays: 3,
    hasDatedRecords: true,
    baselineSeconds: baseline,
  );

  return GuardianChildReport(
    child: child,
    status: status,
    previousYearReport: null,
    isRemoteData: false,
    remoteStatusMessageKo: null,
    hasAnyLearningData: true,
    benchmarkDeltaPercent: overallMastery - benchmark.percent,
    dailyFocus7d: daily,
    avgDailyFocusedMinutes7d: totalMinutes / 7.0,
    avgSolveSeconds: 44,
    quadrantPoints: quadrants,
    preferences: tagged,
    coachingMessages: spec.coaching,
    recentActivities: activities,
    insights: insights,
  );
}
