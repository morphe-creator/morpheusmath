import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

/// 입학시험 구간. 학년 도장(원서)에서 정한다.
enum EntranceBand {
  /// 초1–2
  earlyElementary,

  /// 초3–6
  upperElementary,

  /// 중1–3
  middle,

  /// 고1–3
  high;

  bool get isElementary =>
      this == EntranceBand.earlyElementary ||
      this == EntranceBand.upperElementary;
}

/// 학년 없음·미선택이면 null(입학시험 대상 아님).
EntranceBand? entranceBandFor(LearnerGradeChoice? grade) {
  if (grade == null || grade == LearnerGradeChoice.none) return null;
  if (grade.isEarlyElementary) return EntranceBand.earlyElementary;
  if (grade.isElementary) return EntranceBand.upperElementary;
  return switch (grade) {
    LearnerGradeChoice.m1 ||
    LearnerGradeChoice.m2 ||
    LearnerGradeChoice.m3 => EntranceBand.middle,
    _ => EntranceBand.high,
  };
}

/// 과목 안 하위 영역. [englishReading]은 추후 슬롯(v1 미실시).
enum EntranceArea {
  mathCore,
  koreanVocab,
  koreanNonfiction,
  englishVocab,
  englishGrammar,
  englishReading,
  history,
  science,
  social;

  String get labelKo => switch (this) {
    EntranceArea.mathCore => '수학',
    EntranceArea.koreanVocab => '어휘력',
    EntranceArea.koreanNonfiction => '비문학',
    EntranceArea.englishVocab => '단어',
    EntranceArea.englishGrammar => '문법',
    EntranceArea.englishReading => '독해',
    EntranceArea.history => '역사',
    EntranceArea.science => '과학',
    EntranceArea.social => '사회',
  };

  /// 자리만 남겨 둔 영역. 문항을 배정하지 않는다.
  bool get isFutureSlot => this == EntranceArea.englishReading;
}

enum EntranceSubject {
  math,
  korean,
  english,
  history,
  social,
  science;

  String get id => name;

  String get labelKo => switch (this) {
    EntranceSubject.math => '수학',
    EntranceSubject.korean => '국어',
    EntranceSubject.english => '영어',
    EntranceSubject.history => '역사',
    EntranceSubject.social => '사회',
    EntranceSubject.science => '과학',
  };

  bool get isComingSoon => false;

  /// 초1–2에는 정규 초등 사회 별도 범위가 없어 임의의 진단을 만들지 않는다.
  bool isComingSoonFor(EntranceBand band) =>
      isComingSoon ||
      (this == EntranceSubject.social && band == EntranceBand.earlyElementary);

  /// 역사는 선택 과목.
  bool get isOptional => this == EntranceSubject.history;

  /// 선택 화면에 카드를 보일지. 역사는 초등에서 숨긴다.
  bool isVisibleFor(EntranceBand band) {
    if (this == EntranceSubject.history) return !band.isElementary;
    return true;
  }

  /// 진단을 볼 수 있는 과목인지(보이고, 준비 중이 아님).
  bool isAvailableFor(EntranceBand band) =>
      !isComingSoonFor(band) && isVisibleFor(band);

  String subtitleFor(EntranceBand band) => switch (this) {
    EntranceSubject.math => band.isElementary ? '연산 · 개념' : '진단 본과정',
    EntranceSubject.korean =>
      band == EntranceBand.earlyElementary ? '어휘력 · 짧은 글' : '비문학 · 어휘력',
    EntranceSubject.english =>
      band == EntranceBand.earlyElementary ? '단어' : '단어 · 문법',
    EntranceSubject.history =>
      band == EntranceBand.high ? '고등 한국사' : '중등 한국사 · 세계사',
    EntranceSubject.science => switch (band) {
      EntranceBand.middle => '중등 과학 · 23단원',
      EntranceBand.high => '통합과학 1·2 공통 기초',
      EntranceBand.earlyElementary => '관찰과 생활 과학 · 기초',
      EntranceBand.upperElementary => '해당 학년 과학 · 6단원',
    },
    EntranceSubject.social => switch (band) {
      EntranceBand.middle => '중등 사회①·② · 20단원',
      EntranceBand.high => '통합사회 1·2 공통 기초',
      EntranceBand.earlyElementary => '정규 사회는 초3부터',
      EntranceBand.upperElementary => '해당 학년 사회 · 6단원',
    },
  };

  static EntranceSubject? tryParse(Object? raw) {
    for (final v in EntranceSubject.values) {
      if (v.id == raw) return v;
    }
    return null;
  }
}

/// 한 과목 진단의 문항 수·시간·영역 배분.
class EntranceSubjectSpec {
  const EntranceSubjectSpec({
    required this.subject,
    required this.questionCount,
    required this.minutes,
    required this.areaCounts,
  });

  final EntranceSubject subject;
  final int questionCount;
  final int minutes;
  final Map<EntranceArea, int> areaCounts;

  String get summaryKo => '$questionCount문항 · 약 $minutes분';
}

/// 구성안 3절 표. 준비 중·숨김 과목은 null.
EntranceSubjectSpec? entranceSpecFor(
  EntranceSubject subject,
  EntranceBand band,
) {
  if (!subject.isAvailableFor(band)) return null;
  switch (subject) {
    case EntranceSubject.math:
      return band == EntranceBand.earlyElementary
          ? const EntranceSubjectSpec(
              subject: EntranceSubject.math,
              questionCount: 12,
              minutes: 8,
              areaCounts: {EntranceArea.mathCore: 12},
            )
          : const EntranceSubjectSpec(
              subject: EntranceSubject.math,
              questionCount: 15,
              minutes: 10,
              areaCounts: {EntranceArea.mathCore: 15},
            );
    case EntranceSubject.korean:
      return band == EntranceBand.earlyElementary
          ? const EntranceSubjectSpec(
              subject: EntranceSubject.korean,
              questionCount: 10,
              minutes: 8,
              areaCounts: {
                EntranceArea.koreanVocab: 6,
                EntranceArea.koreanNonfiction: 4,
              },
            )
          : const EntranceSubjectSpec(
              subject: EntranceSubject.korean,
              questionCount: 12,
              minutes: 10,
              areaCounts: {
                EntranceArea.koreanVocab: 6,
                EntranceArea.koreanNonfiction: 6,
              },
            );
    case EntranceSubject.english:
      return switch (band) {
        EntranceBand.earlyElementary => const EntranceSubjectSpec(
          subject: EntranceSubject.english,
          questionCount: 10,
          minutes: 7,
          areaCounts: {EntranceArea.englishVocab: 10},
        ),
        EntranceBand.upperElementary => const EntranceSubjectSpec(
          subject: EntranceSubject.english,
          questionCount: 12,
          minutes: 8,
          areaCounts: {
            EntranceArea.englishVocab: 8,
            EntranceArea.englishGrammar: 4,
          },
        ),
        EntranceBand.middle || EntranceBand.high => const EntranceSubjectSpec(
          subject: EntranceSubject.english,
          questionCount: 12,
          minutes: 8,
          areaCounts: {
            EntranceArea.englishVocab: 6,
            EntranceArea.englishGrammar: 6,
          },
        ),
      };
    case EntranceSubject.history:
      return const EntranceSubjectSpec(
        subject: EntranceSubject.history,
        questionCount: 12,
        minutes: 8,
        areaCounts: {EntranceArea.history: 12},
      );
    case EntranceSubject.science:
      // 초·중등은 학년별, 고등은 통합과학 공통 기초에서 고른다.
      return const EntranceSubjectSpec(
        subject: EntranceSubject.science,
        questionCount: 12,
        minutes: 8,
        areaCounts: {EntranceArea.science: 12},
      );
    case EntranceSubject.social:
      // 초3–6은 학년별, 중등은 사회①·②, 고등은 통합사회 1·2에서 고른다.
      return const EntranceSubjectSpec(
        subject: EntranceSubject.social,
        questionCount: 12,
        minutes: 8,
        areaCounts: {EntranceArea.social: 12},
      );
  }
}

/// 과목·영역 판정. 세 단계만 쓴다.
enum EntranceVerdict {
  below,
  onLevel,
  ahead;

  String get labelKo => switch (this) {
    EntranceVerdict.below => '한 학년 아래 개념 보완',
    EntranceVerdict.onLevel => '네 학년 수준',
    EntranceVerdict.ahead => '선행 가능',
  };

  static EntranceVerdict? tryParse(Object? raw) {
    for (final v in EntranceVerdict.values) {
      if (v.name == raw) return v;
    }
    return null;
  }
}

/// 구성안 5절 판정표.
/// - 선행 가능: 해당 학년 80% 이상 + (탐침을 냈다면) 탐침 과반 정답
/// - 네 학년 수준: 60% 이상
/// - 한 학년 아래 개념 보완: 60% 미만
EntranceVerdict judgeEntranceVerdict({
  required int onLevelCorrect,
  required int onLevelTotal,
  int probeCorrect = 0,
  int probeTotal = 0,
}) {
  if (onLevelTotal <= 0) return EntranceVerdict.onLevel;
  final rate = onLevelCorrect / onLevelTotal;
  final probeOk = probeTotal == 0 || probeCorrect * 2 > probeTotal;
  if (rate >= 0.8 && probeOk) return EntranceVerdict.ahead;
  if (rate >= 0.6) return EntranceVerdict.onLevel;
  return EntranceVerdict.below;
}

/// 100점 환산. 해당 학년 정답률 기본 + 탐침 정답 1개당 2점(최대 100).
int entranceScore100({
  required int onLevelCorrect,
  required int onLevelTotal,
  int probeCorrect = 0,
}) {
  if (onLevelTotal <= 0) return 0;
  final base = (onLevelCorrect * 100 / onLevelTotal).round();
  return (base + probeCorrect * 2).clamp(0, 100);
}

/// 앞 문항(5개, 짧은 영역은 3개)을 보고 그 영역만 내릴지/탐침을 붙일지.
enum EntranceAdaptAction { stepDown, addProbe, stay }

EntranceAdaptAction entranceAdaptAfterOpening(
  List<bool> answers, {
  bool shortArea = false,
}) {
  final window = shortArea ? 3 : 5;
  if (answers.length < window) return EntranceAdaptAction.stay;
  final correct = answers.take(window).where((c) => c).length;
  if (correct == window) return EntranceAdaptAction.addProbe;
  if (correct * 2 < window) return EntranceAdaptAction.stepDown;
  return EntranceAdaptAction.stay;
}

/// 승급 테스트(90점 이상, 선택). 실제 시험처럼 20문항.
abstract final class EntrancePromotion {
  static const threshold = 90;
  static const questionCount = 20;
  static const minutes = 20;
}

bool shouldOfferEntrancePromotion(int score) =>
    score >= EntrancePromotion.threshold;

/// 매일 학습 시작 단계. 학기가 있으면 학기, 없으면 응용 난이도 여부로 올린다.
class EntranceStartStep {
  const EntranceStartStep({
    required this.grade,
    this.semester,
    this.applied = false,
  });

  final LearnerGradeChoice grade;

  /// 1 또는 2. 학기 구분이 없는 과목은 null.
  final int? semester;

  /// 같은 범위의 응용 난이도 단계.
  final bool applied;

  String get labelKo {
    final buf = StringBuffer(grade.labelKo);
    if (semester != null) buf.write(' $semester학기');
    if (applied) buf.write(' · 응용');
    return buf.toString();
  }

  /// 승급 테스트 통과 시 다음 단계. 더 올라갈 곳이 없으면 null.
  EntranceStartStep? nextForPromotion() {
    if (semester == 1) {
      return EntranceStartStep(grade: grade, semester: 2);
    }
    if (semester == 2) {
      final next = grade.nextGrade;
      if (next != null) return EntranceStartStep(grade: next, semester: 1);
    }
    if (!applied) {
      return EntranceStartStep(grade: grade, semester: semester, applied: true);
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'grade': grade.id,
    if (semester != null) 'semester': semester,
    if (applied) 'applied': true,
  };

  static EntranceStartStep? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final g = raw['grade'];
    final grade = g is String ? LearnerGradeChoice.tryParse(g) : null;
    if (grade == null) return null;
    final sem = raw['semester'];
    return EntranceStartStep(
      grade: grade,
      semester: sem is int && (sem == 1 || sem == 2) ? sem : null,
      applied: raw['applied'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EntranceStartStep &&
      other.grade == grade &&
      other.semester == semester &&
      other.applied == applied;

  @override
  int get hashCode => Object.hash(grade, semester, applied);
}

class EntranceAreaResult {
  const EntranceAreaResult({
    required this.area,
    required this.correct,
    required this.total,
    required this.verdict,
  });

  final EntranceArea area;
  final int correct;
  final int total;
  final EntranceVerdict verdict;

  Map<String, Object?> toJson() => {
    'area': area.name,
    'correct': correct,
    'total': total,
    'verdict': verdict.name,
  };

  static EntranceAreaResult? fromJson(Object? raw) {
    if (raw is! Map) return null;
    EntranceArea? area;
    for (final a in EntranceArea.values) {
      if (a.name == raw['area']) area = a;
    }
    final verdict = EntranceVerdict.tryParse(raw['verdict']);
    final correct = raw['correct'];
    final total = raw['total'];
    if (area == null || verdict == null || correct is! int || total is! int) {
      return null;
    }
    return EntranceAreaResult(
      area: area,
      correct: correct,
      total: total,
      verdict: verdict,
    );
  }
}

/// 수학 문항 한 개의 결과. 레벨 ID는 트리가 바뀌어도 문자열 그대로 둔다.
class EntranceMathItemScore {
  const EntranceMathItemScore({
    required this.levelId,
    required this.correct,
    this.laneTitle = '',
    this.titleKo = '',
    this.tabName,
  });

  final String levelId;
  final bool correct;
  final String laneTitle;
  final String titleKo;
  final String? tabName;

  Map<String, Object?> toJson() => {
    'levelId': levelId,
    'correct': correct,
    if (laneTitle.isNotEmpty) 'laneTitle': laneTitle,
    if (titleKo.isNotEmpty) 'titleKo': titleKo,
    if (tabName != null) 'tabName': tabName,
  };

  /// 없는 레벨 ID도 그대로 읽는다. levelId가 비면 null.
  static EntranceMathItemScore? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['levelId'];
    if (id is! String || id.isEmpty) return null;
    return EntranceMathItemScore(
      levelId: id,
      correct: raw['correct'] == true,
      laneTitle: raw['laneTitle'] is String ? raw['laneTitle'] as String : '',
      titleKo: raw['titleKo'] is String ? raw['titleKo'] as String : '',
      tabName: raw['tabName'] is String ? raw['tabName'] as String : null,
    );
  }
}

class EntranceSubjectResult {
  const EntranceSubjectResult({
    required this.score,
    required this.verdict,
    required this.areas,
    required this.startStep,
    required this.completedAt,
    this.promotionsPassed = 0,
    this.itemScores = const [],
    this.firstMissionLevelId,
  });

  final int score;
  final EntranceVerdict verdict;
  final List<EntranceAreaResult> areas;
  final EntranceStartStep startStep;
  final DateTime completedAt;
  final int promotionsPassed;

  /// 문항별 결과. 지금은 수학만 채운다. 빠진 레벨 ID도 그대로 보관한다.
  final List<EntranceMathItemScore> itemScores;

  /// 오늘의 첫 미션으로 쓸 단원. 통지표에서 다른 약한 영역을 누르면 바뀐다.
  final String? firstMissionLevelId;

  bool get offersPromotion => shouldOfferEntrancePromotion(score);

  List<EntranceMathItemScore> get weakItemScores => [
    for (final i in itemScores)
      if (!i.correct) i,
  ];

  EntranceSubjectResult copyWith({
    int? score,
    EntranceStartStep? startStep,
    int? promotionsPassed,
    List<EntranceMathItemScore>? itemScores,
    String? firstMissionLevelId,
    bool clearFirstMission = false,
  }) {
    return EntranceSubjectResult(
      score: score ?? this.score,
      verdict: verdict,
      areas: areas,
      startStep: startStep ?? this.startStep,
      completedAt: completedAt,
      promotionsPassed: promotionsPassed ?? this.promotionsPassed,
      itemScores: itemScores ?? this.itemScores,
      firstMissionLevelId: clearFirstMission
          ? null
          : (firstMissionLevelId ?? this.firstMissionLevelId),
    );
  }

  Map<String, Object?> toJson() => {
    'score': score,
    'verdict': verdict.name,
    'areas': [for (final a in areas) a.toJson()],
    'startStep': startStep.toJson(),
    'completedAt': completedAt.toIso8601String(),
    'promotionsPassed': promotionsPassed,
    if (itemScores.isNotEmpty)
      'itemScores': [for (final i in itemScores) i.toJson()],
    if (firstMissionLevelId != null) 'firstMissionLevelId': firstMissionLevelId,
  };

  static EntranceSubjectResult? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final score = raw['score'];
    final verdict = EntranceVerdict.tryParse(raw['verdict']);
    final step = EntranceStartStep.fromJson(raw['startStep']);
    final atRaw = raw['completedAt'];
    final at = atRaw is String ? DateTime.tryParse(atRaw) : null;
    if (score is! int || verdict == null || step == null || at == null) {
      return null;
    }
    final areasRaw = raw['areas'];
    final promos = raw['promotionsPassed'];
    final itemsRaw = raw['itemScores'];
    final mission = raw['firstMissionLevelId'];
    return EntranceSubjectResult(
      score: score,
      verdict: verdict,
      areas: [
        if (areasRaw is List)
          for (final a in areasRaw) ?EntranceAreaResult.fromJson(a),
      ],
      startStep: step,
      completedAt: at,
      promotionsPassed: promos is int ? promos : 0,
      itemScores: [
        if (itemsRaw is List)
          for (final i in itemsRaw) ?EntranceMathItemScore.fromJson(i),
      ],
      firstMissionLevelId: mission is String && mission.isNotEmpty
          ? mission
          : null,
    );
  }
}

/// 진행 중 시험(이어 풀기). [answers]는 문항 순서대로 고른 답(문자열).
class EntranceProgress {
  const EntranceProgress({
    required this.nextIndex,
    this.answers = const [],
    this.seed,
    this.isPromotion = false,
    this.sessionItems = const [],
  });

  final int nextIndex;
  final List<String?> answers;
  final int? seed;
  final bool isPromotion;

  /// 이어 풀기용 수학 문항 JSON. 다른 과목은 비워 둔다.
  final List<Map<String, Object?>> sessionItems;

  Map<String, Object?> toJson() => {
    'nextIndex': nextIndex,
    'answers': answers,
    if (seed != null) 'seed': seed,
    if (isPromotion) 'isPromotion': true,
    if (sessionItems.isNotEmpty) 'sessionItems': sessionItems,
  };

  static EntranceProgress? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final next = raw['nextIndex'];
    if (next is! int || next < 0) return null;
    final ans = raw['answers'];
    final seedRaw = raw['seed'];
    final itemsRaw = raw['sessionItems'];
    return EntranceProgress(
      nextIndex: next,
      answers: [
        if (ans is List)
          for (final a in ans) a is String ? a : null,
      ],
      seed: seedRaw is int ? seedRaw : null,
      isPromotion: raw['isPromotion'] == true,
      sessionItems: [
        if (itemsRaw is List)
          for (final i in itemsRaw)
            if (i is Map)
              {for (final e in i.entries) e.key.toString(): e.value},
      ],
    );
  }
}

enum EntranceStatusKind { notStarted, inProgress, completed }

class EntranceSubjectStatus {
  const EntranceSubjectStatus._(this.kind, {this.progress, this.result});

  const EntranceSubjectStatus.notStarted()
    : this._(EntranceStatusKind.notStarted);

  const EntranceSubjectStatus.inProgress(EntranceProgress progress)
    : this._(EntranceStatusKind.inProgress, progress: progress);

  const EntranceSubjectStatus.completed(EntranceSubjectResult result)
    : this._(EntranceStatusKind.completed, result: result);

  final EntranceStatusKind kind;
  final EntranceProgress? progress;
  final EntranceSubjectResult? result;

  bool get isCompleted => kind == EntranceStatusKind.completed;
  bool get isInProgress => kind == EntranceStatusKind.inProgress;

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    if (progress != null) 'progress': progress!.toJson(),
    if (result != null) 'result': result!.toJson(),
  };

  static EntranceSubjectStatus fromJson(Object? raw) {
    if (raw is! Map) return const EntranceSubjectStatus.notStarted();
    switch (raw['kind']) {
      case 'inProgress':
        final p = EntranceProgress.fromJson(raw['progress']);
        if (p != null) return EntranceSubjectStatus.inProgress(p);
      case 'completed':
        final r = EntranceSubjectResult.fromJson(raw['result']);
        if (r != null) return EntranceSubjectStatus.completed(r);
    }
    return const EntranceSubjectStatus.notStarted();
  }
}

/// 입학시험 전체 상태(과목별). 로컬 JSON으로 저장한다.
class EntranceExamState {
  const EntranceExamState({
    this.subjects = const {},
    this.storyEpisode1Unlocked = false,
    this.unreadLetters = const {},
  });

  final Map<EntranceSubject, EntranceSubjectStatus> subjects;

  /// 첫 과목 진단을 끝낸 순간 열린다.
  final bool storyEpisode1Unlocked;

  /// 「호롱의 편지 도착」이 아직 안 읽힌 과목.
  final Set<EntranceSubject> unreadLetters;

  EntranceSubjectStatus statusOf(EntranceSubject subject) =>
      subjects[subject] ?? const EntranceSubjectStatus.notStarted();

  bool get hasAnyCompleted => subjects.values.any((s) => s.isCompleted);

  /// 매일 학습·3+1 미션에 넣을 과목. 진단을 끝낸 과목만(준비 중 제외).
  List<EntranceSubject> get unlockedDailySubjects => [
    for (final s in EntranceSubject.values)
      if (!s.isComingSoon && statusOf(s).isCompleted) s,
  ];

  bool isDailyUnlocked(EntranceSubject subject) =>
      unlockedDailySubjects.contains(subject);

  /// 로비에 「진단 보러 가기」를 띄울 과목. 선택 과목(역사)은 넣지 않는다.
  List<EntranceSubject> pendingDiagnosisSubjects(EntranceBand band) => [
    for (final s in EntranceSubject.values)
      if (s.isAvailableFor(band) && !s.isOptional && !statusOf(s).isCompleted)
        s,
  ];

  /// 이어 풀 문항 위치. 완료면 null, 진단 전이면 0.
  int? resumeIndexOf(EntranceSubject subject) {
    final st = statusOf(subject);
    return switch (st.kind) {
      EntranceStatusKind.notStarted => 0,
      EntranceStatusKind.inProgress => st.progress!.nextIndex,
      EntranceStatusKind.completed => null,
    };
  }

  EntranceExamState _withStatus(
    EntranceSubject subject,
    EntranceSubjectStatus status, {
    bool? episode1,
    Set<EntranceSubject>? letters,
  }) {
    return EntranceExamState(
      subjects: {...subjects, subject: status},
      storyEpisode1Unlocked: episode1 ?? storyEpisode1Unlocked,
      unreadLetters: letters ?? unreadLetters,
    );
  }

  /// 진행 저장. 이미 완료한 과목은 건드리지 않는다.
  EntranceExamState withProgress(
    EntranceSubject subject, {
    required int nextIndex,
    List<String?> answers = const [],
    int? seed,
    bool isPromotion = false,
    List<Map<String, Object?>> sessionItems = const [],
  }) {
    if (statusOf(subject).isCompleted) return this;
    return _withStatus(
      subject,
      EntranceSubjectStatus.inProgress(
        EntranceProgress(
          nextIndex: nextIndex,
          answers: answers,
          seed: seed,
          isPromotion: isPromotion,
          sessionItems: sessionItems,
        ),
      ),
    );
  }

  EntranceExamState withFirstMissionHint(
    EntranceSubject subject,
    String levelId,
  ) {
    final result = statusOf(subject).result;
    if (!statusOf(subject).isCompleted || result == null) return this;
    if (levelId.isEmpty || result.firstMissionLevelId == levelId) return this;
    return _withStatus(
      subject,
      EntranceSubjectStatus.completed(
        result.copyWith(firstMissionLevelId: levelId),
      ),
    );
  }

  String? firstMissionLevelIdOf(EntranceSubject subject) =>
      statusOf(subject).result?.firstMissionLevelId;

  /// 과목 완료 → 매일 학습 해금, 편지 도착, 첫 완료면 이야기 1화.
  /// [grantFirstRewards]가 false이면 편지 도착은 다시 넣지 않는다(다시 보기).
  EntranceExamState withCompleted(
    EntranceSubject subject,
    EntranceSubjectResult result, {
    bool grantFirstRewards = true,
  }) {
    return _withStatus(
      subject,
      EntranceSubjectStatus.completed(result),
      episode1: true,
      letters: grantFirstRewards ? {...unreadLetters, subject} : unreadLetters,
    );
  }

  /// 다시 보기를 위해 그 과목 결과·진행만 지운다. 이야기 해금과 다른 과목은 유지한다.
  EntranceExamState resetSubjectForRetake(EntranceSubject subject) {
    final status = statusOf(subject);
    if (!status.isCompleted && !status.isInProgress) return this;
    final next = Map<EntranceSubject, EntranceSubjectStatus>.of(subjects)
      ..remove(subject);
    return EntranceExamState(
      subjects: next,
      storyEpisode1Unlocked: storyEpisode1Unlocked,
      unreadLetters: {...unreadLetters}..remove(subject),
    );
  }

  /// 승급 테스트 결과 반영. 90점 미만이면 단계를 그대로 둔다.
  EntranceExamState withPromotionResult(EntranceSubject subject, int score) {
    final st = statusOf(subject);
    final result = st.result;
    if (!st.isCompleted || result == null) return this;
    if (!shouldOfferEntrancePromotion(score)) return this;
    final next = result.startStep.nextForPromotion();
    if (next == null) return this;
    return _withStatus(
      subject,
      EntranceSubjectStatus.completed(
        result.copyWith(
          startStep: next,
          promotionsPassed: result.promotionsPassed + 1,
        ),
      ),
    );
  }

  EntranceExamState withLetterRead(EntranceSubject subject) {
    if (!unreadLetters.contains(subject)) return this;
    return EntranceExamState(
      subjects: subjects,
      storyEpisode1Unlocked: storyEpisode1Unlocked,
      unreadLetters: {...unreadLetters}..remove(subject),
    );
  }

  Map<String, Object?> toJson() => {
    'v': 1,
    'subjects': {for (final e in subjects.entries) e.key.id: e.value.toJson()},
    'storyEpisode1Unlocked': storyEpisode1Unlocked,
    'unreadLetters': [for (final s in unreadLetters) s.id],
  };

  static EntranceExamState fromJson(Object? raw) {
    if (raw is! Map) return const EntranceExamState();
    final subs = <EntranceSubject, EntranceSubjectStatus>{};
    final rawSubs = raw['subjects'];
    if (rawSubs is Map) {
      for (final e in rawSubs.entries) {
        final s = EntranceSubject.tryParse(e.key);
        if (s != null) subs[s] = EntranceSubjectStatus.fromJson(e.value);
      }
    }
    final letters = raw['unreadLetters'];
    return EntranceExamState(
      subjects: subs,
      storyEpisode1Unlocked: raw['storyEpisode1Unlocked'] == true,
      unreadLetters: {
        if (letters is List)
          for (final l in letters) ?EntranceSubject.tryParse(l),
      },
    );
  }
}

