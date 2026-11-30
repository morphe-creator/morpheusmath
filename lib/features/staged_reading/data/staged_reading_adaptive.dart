/// 국어 진단 정답률로 단계별 훈련 출발점과 다음 제시를 정한다.
/// 기준값은 이 파일의 [StagedReadingAdaptive]에만 둔다.
library;

import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_grade.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';

/// 시안 `docs/staged_reading/adaptive_plan_20261124.md`의 기준치.
abstract final class StagedReadingAdaptive {
  /// 이 이상이면 권장 단계(단계가 둘이면 높은 쪽)에서 천천히 전진한다.
  static const double highAccuracy = 0.80;

  /// 이 이상 [highAccuracy] 미만이면 권장 단계(단계가 둘이면 낮은 쪽) 앞부분을 촘촘히 본다.
  static const double midAccuracy = 0.60;

  /// 1단계에서 이 미만이어도 더 아래 단계로는 내려가지 않는다.
  static const double foundationAccuracy = 0.40;

  /// 촘촘히 볼 앞부분 단원 수(1~4단원).
  static const int denseFrontUnitCount = 4;

  /// 별 1개가 이 횟수 연속이면 앞 단원이나 아래 단계를 끼워 낸다.
  static const int reviewAfterConsecutiveLowStars = 2;

  /// 다음으로 가거나 아래 단계에서 다시 올라올 때 필요한 별.
  static const int recoverStarThreshold = 2;

  /// 호기심 UI(물음표 카드, 오늘의 질문, 다음 이야기 예고)를 쓰는 단계.
  static const Set<int> curiosityStages = {1, 2, 3};

  /// 매일학습에 제안하는 최대 단원 수.
  static const int dailyUnitCount = 2;

  /// 같은 단계 복습 뒤에 다음 단계 진단을 다시 내기까지 필요한 학습 횟수.
  static const int reviewsBeforeRetryDiagnostic = 2;

  /// 다음 단계 진단평가 문항 수. 남은 문항이 더 적으면 있는 만큼만 낸다.
  static const int stageDiagnosticQuestionCount = 10;

  static bool usesCuriosityUi(int stage) => curiosityStages.contains(stage);

  static double accuracy({
    required int correct,
    required int total,
  }) {
    if (total <= 0) return 0;
    return correct / total;
  }
}

enum StagedReadingPace {
  /// 난이도 유지, 단원을 순서대로 천천히 전진.
  steady,

  /// 같은 단계 1~4단원을 더 촘촘히 본다.
  denseFront,

  /// 한 단계 아래에서 시작하고, 순서를 지키며 올라온다.
  recoverLower,

  /// 다음 단계 진단이 낮아서 같은 단계를 다시 본다.
  reviewSame,
}

class StagedReadingPlacement {
  const StagedReadingPlacement({
    required this.field,
    required this.startStage,
    this.startUnitNumber = 1,
    required this.pace,
    this.accuracy,
  });

  final String field;
  final int startStage;
  final int startUnitNumber;
  final StagedReadingPace pace;
  final double? accuracy;

  bool get isDenseFront => pace == StagedReadingPace.denseFront;

  String get studentStartLabel {
    final unit = startUnitNumber <= 1 ? '첫 이야기' : '$startUnitNumber단원';
    return '$startStage단계 $unit부터';
  }

  String get studentPaceHint => switch (pace) {
        StagedReadingPace.steady => '이야기 순서대로 천천히 앞으로 가요.',
        StagedReadingPace.denseFront =>
          '앞부분 이야기를 조금 더 찬찬히 살펴봐요.',
        StagedReadingPace.recoverLower =>
          '조금 쉬운 이야기부터 차근차근 올라가요.',
        StagedReadingPace.reviewSame =>
          '이 단계 이야기를 한 번 더 찬찬히 살펴봐요.',
      };

  StagedReadingUnit? startUnit() {
    final units = StagedReadingCatalog.regularUnits(field, startStage);
    if (units.isEmpty) return null;
    for (final unit in units) {
      if (unit.number == startUnitNumber) return unit;
    }
    return units.first;
  }

  Map<String, Object?> toJson() => {
        'field': field,
        'startStage': startStage,
        'startUnitNumber': startUnitNumber,
        'pace': pace.name,
        if (accuracy != null) 'accuracy': accuracy,
      };

  static StagedReadingPlacement? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final field = raw['field']?.toString() ?? '';
    final stage = (raw['startStage'] as num?)?.toInt();
    final number = (raw['startUnitNumber'] as num?)?.toInt() ?? 1;
    final paceName = raw['pace']?.toString();
    if (field.isEmpty || stage == null || paceName == null) return null;
    final pace = StagedReadingPace.values.where((p) => p.name == paceName);
    if (pace.isEmpty) return null;
    final acc = (raw['accuracy'] as num?)?.toDouble();
    return StagedReadingPlacement(
      field: field,
      startStage: stage,
      startUnitNumber: number < 1 ? 1 : number,
      pace: pace.first,
      accuracy: acc,
    );
  }
}

enum StagedReadingCueKind {
  next,
  reviewSame,
  insertPrevious,
  insertLower,
}

class StagedReadingAdaptiveCue {
  const StagedReadingAdaptiveCue({
    required this.kind,
    required this.unit,
    required this.studentMessage,
  });

  final StagedReadingCueKind kind;
  final StagedReadingUnit unit;
  final String studentMessage;
}

abstract final class StagedReadingAdaptivePlanner {
  /// 국어 진단 비문학 정답률로 출발 단계·속도를 정한다. 고등은 null.
  static StagedReadingPlacement? placementFromDiagnostic({
    required LearnerGradeChoice grade,
    required int nonfictionCorrect,
    required int nonfictionTotal,
    String field = 'philosophy',
  }) {
    final recommended = StagedReadingGrade.recommendedStages(grade).toList()
      ..sort();
    if (recommended.isEmpty) return null;
    final low = recommended.first;
    final high = recommended.last;
    final rate = StagedReadingAdaptive.accuracy(
      correct: nonfictionCorrect,
      total: nonfictionTotal,
    );

    if (nonfictionTotal <= 0) {
      return StagedReadingPlacement(
        field: field,
        startStage: low,
        pace: StagedReadingPace.steady,
      );
    }

    if (rate >= StagedReadingAdaptive.highAccuracy) {
      return StagedReadingPlacement(
        field: field,
        startStage: high,
        pace: StagedReadingPace.steady,
        accuracy: rate,
      );
    }
    if (rate >= StagedReadingAdaptive.midAccuracy) {
      return StagedReadingPlacement(
        field: field,
        startStage: low,
        pace: StagedReadingPace.denseFront,
        accuracy: rate,
      );
    }
    final down = low <= 1 ? 1 : low - 1;
    return StagedReadingPlacement(
      field: field,
      startStage: down,
      pace: StagedReadingPace.recoverLower,
      accuracy: rate,
    );
  }

  /// 한 단계를 마친 뒤 다음 단계 진단 정답률로 다음 등급을 정한다.
  /// 80% 이상이면 다음 단계, 60~80%면 다음 단계 앞부분, 60% 미만이면 같은 단계 복습.
  static StagedReadingPlacement placementFromStageDiagnostic({
    required int completedStage,
    required int correct,
    required int total,
    String field = 'philosophy',
  }) {
    final rate = StagedReadingAdaptive.accuracy(
      correct: correct,
      total: total,
    );
    final next = nextStage(field, completedStage);
    if (next == null) {
      return StagedReadingPlacement(
        field: field,
        startStage: completedStage,
        pace: StagedReadingPace.steady,
        accuracy: total <= 0 ? null : rate,
      );
    }
    if (total <= 0) {
      return StagedReadingPlacement(
        field: field,
        startStage: next,
        pace: StagedReadingPace.steady,
      );
    }
    if (rate >= StagedReadingAdaptive.highAccuracy) {
      return StagedReadingPlacement(
        field: field,
        startStage: next,
        pace: StagedReadingPace.steady,
        accuracy: rate,
      );
    }
    if (rate >= StagedReadingAdaptive.midAccuracy) {
      return StagedReadingPlacement(
        field: field,
        startStage: next,
        pace: StagedReadingPace.denseFront,
        accuracy: rate,
      );
    }
    return StagedReadingPlacement(
      field: field,
      startStage: completedStage,
      pace: StagedReadingPace.reviewSame,
      accuracy: rate,
    );
  }

  static int? nextStage(String field, int stage) {
    final stages = StagedReadingCatalog.stagesFor(field);
    final pos = stages.indexOf(stage);
    if (pos < 0 || pos >= stages.length - 1) return null;
    return stages[pos + 1];
  }

  static bool isStageComplete({
    required String field,
    required int stage,
    required bool Function(StagedReadingUnit unit) isCleared,
  }) {
    final regular = StagedReadingCatalog.regularUnits(field, stage);
    final exams = StagedReadingCatalog.exams(field, stage);
    if (regular.isEmpty || exams.isEmpty) return false;
    return [...regular, ...exams].every(isCleared);
  }

  static List<StagedReadingQuestion> stageDiagnosticItems({
    required String field,
    required int diagnosticStage,
    required Set<String> usedIds,
    int? limit,
  }) {
    final cap = limit ?? StagedReadingAdaptive.stageDiagnosticQuestionCount;
    final all = StagedReadingCatalog.diagnosticQuestions(
      field: field,
      stages: {diagnosticStage},
    );
    final fresh = [
      for (final question in all)
        if (!usedIds.contains(question.id)) question,
    ];
    if (fresh.length <= cap) return fresh;
    return fresh.sublist(0, cap);
  }

  static StagedReadingPlacement? placementFromKoreanResult({
    required LearnerGradeChoice grade,
    required EntranceSubjectResult result,
    String field = 'philosophy',
  }) {
    final area = result.areas.where(
      (item) => item.area == EntranceArea.koreanNonfiction,
    );
    if (area.isEmpty) return null;
    return placementFromDiagnostic(
      grade: grade,
      nonfictionCorrect: area.first.correct,
      nonfictionTotal: area.first.total,
      field: field,
    );
  }

  /// 같은 단계 단원 → 통합 평가 → 다음 단계 첫 단원. 단계를 건너뛰지 않는다.
  static StagedReadingUnit? sequentialNext(StagedReadingUnit unit) {
    final regular = StagedReadingCatalog.regularUnits(unit.field, unit.stage);
    final exams = StagedReadingCatalog.exams(unit.field, unit.stage);
    if (!unit.isExam) {
      final index = regular.indexWhere((item) => item.id == unit.id);
      if (index >= 0 && index < regular.length - 1) {
        return regular[index + 1];
      }
      if (exams.isNotEmpty) return exams.first;
      return _firstOfNextStage(unit);
    }
    final examIndex = exams.indexWhere((item) => item.id == unit.id);
    if (examIndex >= 0 && examIndex < exams.length - 1) {
      return exams[examIndex + 1];
    }
    return _firstOfNextStage(unit);
  }

  static StagedReadingUnit? _firstOfNextStage(StagedReadingUnit unit) {
    final stages = StagedReadingCatalog.stagesFor(unit.field);
    final pos = stages.indexOf(unit.stage);
    if (pos < 0 || pos >= stages.length - 1) return null;
    final next = StagedReadingCatalog.regularUnits(unit.field, stages[pos + 1]);
    return next.isEmpty ? null : next.first;
  }

  static StagedReadingUnit? previousRegular(StagedReadingUnit unit) {
    if (unit.isExam) {
      final regular = StagedReadingCatalog.regularUnits(unit.field, unit.stage);
      return regular.isEmpty ? null : regular.last;
    }
    final regular = StagedReadingCatalog.regularUnits(unit.field, unit.stage);
    final index = regular.indexWhere((item) => item.id == unit.id);
    if (index > 0) return regular[index - 1];
    final stages = StagedReadingCatalog.stagesFor(unit.field);
    final pos = stages.indexOf(unit.stage);
    if (pos <= 0) return null;
    final prev = StagedReadingCatalog.regularUnits(unit.field, stages[pos - 1]);
    return prev.isEmpty ? null : prev.last;
  }

  static StagedReadingUnit? lowerStageNearby(StagedReadingUnit unit) {
    final stages = StagedReadingCatalog.stagesFor(unit.field);
    final pos = stages.indexOf(unit.stage);
    if (pos <= 0) return previousRegular(unit);
    final lower =
        StagedReadingCatalog.regularUnits(unit.field, stages[pos - 1]);
    if (lower.isEmpty) return previousRegular(unit);
    for (final candidate in lower) {
      if (candidate.number == unit.number) return candidate;
    }
    return lower.last;
  }

  /// 방금 받은 별과 최근 별로 다음에 낼 단원을 고른다. 단계를 올려 건너뛰지 않는다.
  static StagedReadingAdaptiveCue cueAfterQuiz({
    required StagedReadingUnit current,
    required int stars,
    required List<int> recentStarsIncludingCurrent,
  }) {
    final next = sequentialNext(current);
    final recent = recentStarsIncludingCurrent.isEmpty
        ? <int>[stars]
        : recentStarsIncludingCurrent;
    final last = recent.last;
    final lowStreak = _trailingCount(
      recent,
      (value) => value > 0 && value < StagedReadingAdaptive.recoverStarThreshold,
    );

    if (last <= 0) {
      final lower = lowerStageNearby(current) ?? current;
      return StagedReadingAdaptiveCue(
        kind: lower.id == current.id
            ? StagedReadingCueKind.reviewSame
            : StagedReadingCueKind.insertLower,
        unit: lower,
        studentMessage: lower.id == current.id
            ? '같은 이야기를 한 번 더 살펴보면 좋아요.'
            : '조금 쉬운 이야기를 먼저 보고 다시 이어 가요.',
      );
    }

    if (last < StagedReadingAdaptive.recoverStarThreshold) {
      if (lowStreak >= StagedReadingAdaptive.reviewAfterConsecutiveLowStars) {
        final previous = previousRegular(current) ?? current;
        return StagedReadingAdaptiveCue(
          kind: previous.id == current.id
              ? StagedReadingCueKind.reviewSame
              : StagedReadingCueKind.insertPrevious,
          unit: previous,
          studentMessage: previous.id == current.id
              ? '이 이야기를 한 번 더 천천히 읽어 봐요.'
              : '바로 앞 이야기를 한 번 더 보고 오면 좋아요.',
        );
      }
      return StagedReadingAdaptiveCue(
        kind: StagedReadingCueKind.reviewSame,
        unit: current,
        studentMessage: '이 이야기를 한 번 더 살펴보면 다음이 더 잘 열려요.',
      );
    }

    if (next == null) {
      return StagedReadingAdaptiveCue(
        kind: StagedReadingCueKind.reviewSame,
        unit: current,
        studentMessage: '이 단계의 이야기를 다 읽었어요.',
      );
    }
    return StagedReadingAdaptiveCue(
      kind: StagedReadingCueKind.next,
      unit: next,
      studentMessage: '다음 이야기로 천천히 이어 가요.',
    );
  }

  static int _trailingCount(List<int> values, bool Function(int) test) {
    var count = 0;
    for (var i = values.length - 1; i >= 0; i--) {
      if (!test(values[i])) break;
      count++;
    }
    return count;
  }

  /// 1~3단계 단원 제목을 오늘의 질문으로 쓴다. 내부 코드는 넣지 않는다.
  static String curiosityQuestion(StagedReadingUnit unit) {
    final title = unit.displayTitle.trim();
    if (title.endsWith('?') || title.endsWith('요') || title.endsWith('까')) {
      return title;
    }
    return title;
  }

  static String nextStoryTeaser(StagedReadingUnit? next, {required bool hideTitle}) {
    if (next == null) return '이 단계의 이야기를 다 읽었어요.';
    if (next.isExam) return '다음에는 이 단계를 돌아보는 문제가 기다려요.';
    if (hideTitle) return '다음에는 또 다른 궁금한 질문이 기다리고 있어요.';
    return '다음에는 「${next.displayTitle}」 이야기가 기다려요.';
  }
}
