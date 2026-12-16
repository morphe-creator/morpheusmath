import 'dart:math';

import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scope.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 입학시험 수학 문항 한도. 과목 규격·승급 모두 이 사이를 지킨다.
const int kEntranceMathMinQuestions = 10;
const int kEntranceMathMaxQuestions = 20;

int capEntranceMathQuestionCount(int requested) =>
    requested.clamp(kEntranceMathMinQuestions, kEntranceMathMaxQuestions);

/// 트리에서 고른 단원(레벨 ID). 레벨 목록을 코드에 적지 않는다.
class EntranceMathUnit {
  const EntranceMathUnit({
    required this.levelId,
    required this.titleKo,
    required this.laneTitle,
    required this.tab,
    required this.difficulty,
  });

  final String levelId;
  final String titleKo;
  final String laneTitle;
  final CurriculumProgressTab tab;
  final int difficulty;

  String get laneKey => '${tab.name}|$laneTitle';
}

/// 원서 학년(+학기)에 해당하는 진도 탭. 단원 ID가 아니라 탭만 고른다.
/// 그 탭 아래 단원이 늘거나 빠져도 출제는 트리를 다시 읽는다.
List<CurriculumProgressTab> entranceMathTabsFor({
  required LearnerGradeChoice grade,
  int? semester,
}) {
  List<CurriculumProgressTab> both(
    CurriculumProgressTab a,
    CurriculumProgressTab b,
  ) {
    if (semester == 1) return [a];
    if (semester == 2) return [b];
    return [a, b];
  }

  return switch (grade) {
    LearnerGradeChoice.e1 => const [CurriculumProgressTab.elementary1],
    LearnerGradeChoice.e2 => const [CurriculumProgressTab.elementary2],
    LearnerGradeChoice.e3 => const [CurriculumProgressTab.elementary3],
    LearnerGradeChoice.e4 => const [CurriculumProgressTab.elementary4],
    LearnerGradeChoice.e5 => const [CurriculumProgressTab.elementary5],
    LearnerGradeChoice.e6 => const [CurriculumProgressTab.elementary6],
    LearnerGradeChoice.m1 => both(
      CurriculumProgressTab.middle1Term1,
      CurriculumProgressTab.middle1Term2,
    ),
    LearnerGradeChoice.m2 => both(
      CurriculumProgressTab.middle2Term1,
      CurriculumProgressTab.middle2Term2,
    ),
    LearnerGradeChoice.m3 => both(
      CurriculumProgressTab.middle3Term1,
      CurriculumProgressTab.middle3Term2,
    ),
    LearnerGradeChoice.h1 => both(
      CurriculumProgressTab.commonMath1,
      CurriculumProgressTab.commonMath2,
    ),
    LearnerGradeChoice.h2 => both(
      CurriculumProgressTab.algebra,
      CurriculumProgressTab.probabilityStats,
    ),
    LearnerGradeChoice.h3 => both(
      CurriculumProgressTab.calculus,
      CurriculumProgressTab.geometrySelect,
    ),
    LearnerGradeChoice.none => const [],
  };
}

bool entranceMathGradeHasSemester(LearnerGradeChoice grade) =>
    !grade.isElementary && grade != LearnerGradeChoice.none;

bool isEntranceMathDiagnosticLevelAllowed(SkillLevelDefinition level) =>
    !level.titleKo.contains('역함수') && !level.id.startsWith('H-MAT-');

bool isEntranceMathDiagnosticProblemAllowed(MathProblem problem) {
  final text =
      '${problem.question}\n${problem.explanation}\n${problem.hint ?? ''}';
  return !text.contains('역함수') && !text.contains('고차식은 곱셈공식의 역만으로');
}

String normalizeEntranceMathTerminology(String text) => text.replaceAll(
  RegExp(r'det\s*\(\s*A\s*\)', caseSensitive: false),
  '행렬 A의 행렬식',
);

/// 진단 기본 시작 단계. 해당 학년 1학기(학기 구분이 없으면 학년만).
EntranceStartStep entranceMathStartStepFor(LearnerGradeChoice grade) {
  if (!entranceMathGradeHasSemester(grade)) {
    return EntranceStartStep(grade: grade);
  }
  return EntranceStartStep(grade: grade, semester: 1);
}

/// 판정에 맞춰 매일 학습 시작 단계를 정한다. 한 학년 아래면 직전 학년으로 내린다.
EntranceStartStep entranceMathResolvedStartStep({
  required LearnerGradeChoice stampedGrade,
  required EntranceVerdict verdict,
}) {
  if (verdict == EntranceVerdict.below) {
    final prev = stampedGrade.previousGrade;
    if (prev != null && prev != LearnerGradeChoice.none) {
      return entranceMathStartStepFor(prev);
    }
  }
  return entranceMathStartStepFor(stampedGrade);
}

/// [tab]의 구현된 일반 단원을 트리에서 읽는다. [lanesFor]·[findLevel]은 테스트 주입용.
List<EntranceMathUnit> collectEntranceMathUnits({
  required List<CurriculumProgressTab> tabs,
  List<SkillTreeLane> Function(CurriculumProgressTab tab)? lanesFor,
  SkillLevelDefinition? Function(String id)? findLevel,
  bool Function(SkillLevelDefinition level)? includeLevel,
}) {
  final lanesOf = lanesFor ?? CurriculumProgressTree.lanesFor;
  final lookup = findLevel ?? findSkillLevel;
  final include = includeLevel ?? isImplementedNormalUnit;
  final out = <EntranceMathUnit>[];
  final seen = <String>{};
  for (final tab in tabs) {
    for (final lane in lanesOf(tab)) {
      final ids = lane.levelIds;
      for (final id in ids) {
        if (!seen.add(id)) continue;
        final level = lookup(id);
        if (level == null ||
            !include(level) ||
            !isEntranceMathDiagnosticLevelAllowed(level)) {
          continue;
        }
        out.add(
          EntranceMathUnit(
            levelId: id,
            titleKo: level.titleKo,
            laneTitle: lane.title,
            tab: tab,
            difficulty: diagnosticDifficultyOf(level: level, laneLevelIds: ids),
          ),
        );
      }
    }
  }
  return out;
}

/// 레인(중단원) 사이를 돌아가며 고른다. 개수는 최대 20.
/// 단원이 모자라면 같은 단원을 한 번 더 써서 문항 수에 맞춘다.
List<EntranceMathUnit> evenSampleEntranceMathUnits(
  List<EntranceMathUnit> units, {
  required int targetCount,
  required Random random,
  bool preferHarder = false,
}) {
  final cap = targetCount.clamp(1, kEntranceMathMaxQuestions);
  if (units.isEmpty || cap <= 0) return const [];

  final laneOrder = <String>[];
  final byLane = <String, List<EntranceMathUnit>>{};
  for (final u in units) {
    final key = u.laneKey;
    if (byLane
        .putIfAbsent(key, () {
          laneOrder.add(key);
          return <EntranceMathUnit>[];
        })
        .every((e) => e.levelId != u.levelId)) {
      byLane[key]!.add(u);
    }
  }
  for (final key in laneOrder) {
    final lane = byLane[key]!;
    lane.shuffle(random);
    if (preferHarder) {
      lane.sort((a, b) => b.difficulty.compareTo(a.difficulty));
    }
  }

  final picked = <EntranceMathUnit>[];
  final usedCounts = <String, int>{};

  bool takePass({required bool allowRepeat}) {
    var added = false;
    for (final key in laneOrder) {
      if (picked.length >= cap) break;
      final lane = byLane[key]!;
      EntranceMathUnit? next;
      var bestUsed = 1 << 30;
      for (final u in lane) {
        final n = usedCounts[u.levelId] ?? 0;
        if (!allowRepeat && n > 0) continue;
        if (n < bestUsed) {
          bestUsed = n;
          next = u;
        }
      }
      if (next == null) continue;
      picked.add(next);
      usedCounts[next.levelId] = (usedCounts[next.levelId] ?? 0) + 1;
      added = true;
    }
    return added;
  }

  while (picked.length < cap) {
    if (!takePass(allowRepeat: false)) break;
  }
  while (picked.length < cap) {
    if (!takePass(allowRepeat: true)) break;
  }
  return picked;
}

/// 입학 진단·승급 시험의 단원 목록. 트리가 늘어나도 이 함수만 다시 돌리면 된다.
List<EntranceMathUnit> selectEntranceMathUnits({
  required LearnerGradeChoice grade,
  int? semester,
  required int questionCount,
  int? seed,
  Random? random,
  bool applied = false,
  List<SkillTreeLane> Function(CurriculumProgressTab tab)? lanesFor,
  SkillLevelDefinition? Function(String id)? findLevel,
  bool Function(SkillLevelDefinition level)? includeLevel,
}) {
  final rng = random ?? Random(seed ?? 0);
  final tabs = entranceMathTabsFor(grade: grade, semester: semester);
  final units = collectEntranceMathUnits(
    tabs: tabs,
    lanesFor: lanesFor,
    findLevel: findLevel,
    includeLevel: includeLevel,
  );
  return evenSampleEntranceMathUnits(
    units,
    targetCount: capEntranceMathQuestionCount(questionCount),
    random: rng,
    preferHarder: applied,
  );
}

/// 저장·이어 풀기에 쓰는 문항. 진단 화면에서 직접 조작해야 하는 정보는 유지한다.
class EntranceMathSessionItem {
  const EntranceMathSessionItem({
    required this.levelId,
    required this.laneTitle,
    required this.tabName,
    required this.titleKo,
    required this.question,
    required this.answer,
    required this.explanation,
    this.hint,
    this.isOxQuiz = false,
    this.multipleChoiceGridLayout = false,
    this.practiceTypeId,
    this.answerPrefix,
    this.symbols = const [],
    this.fractionShading,
    this.correct,
    this.userAnswer,
    this.newLabGrade,
    this.newLabStageId,
    this.newLabSeed,
    this.newLabIndex,
  });

  final String levelId;
  final String laneTitle;
  final String tabName;
  final String titleKo;
  final String question;
  final String answer;
  final String explanation;
  final String? hint;
  final bool isOxQuiz;
  final bool multipleChoiceGridLayout;
  final String? practiceTypeId;
  final String? answerPrefix;
  final List<String> symbols;
  final FractionShadingVisual? fractionShading;
  final bool? correct;
  final String? userAnswer;

  /// 새 학습소(`elem_courses`) 문항이면 학년 번호(1~9). 기존 math_training 문항은 null.
  final int? newLabGrade;

  /// 새 학습소 연습 단계 id. 이 단계 생성기로 같은 문항(그림 포함)을 다시 만든다.
  final String? newLabStageId;

  /// 문항을 만든 씨앗과 생성기 번호(0~9).
  final int? newLabSeed;
  final int? newLabIndex;

  /// 새 학습소 문항인지(그림은 저장하지 않고 단계 · 씨앗으로 다시 만든다).
  bool get isNewLab =>
      newLabGrade != null &&
      newLabStageId != null &&
      newLabSeed != null &&
      newLabIndex != null;

  MathProblem toProblem() => MathProblem(
    question: normalizeEntranceMathTerminology(question),
    answer: answer,
    explanation: normalizeEntranceMathTerminology(explanation),
    hint: hint == null ? null : normalizeEntranceMathTerminology(hint!),
    isOxQuiz: isOxQuiz,
    multipleChoiceGridLayout: multipleChoiceGridLayout,
    practiceTypeId: practiceTypeId,
    answerPrefix: answerPrefix,
    symbols: symbols,
    fractionShading: fractionShading,
  );

  EntranceMathSessionItem withAttempt({
    required String userAnswer,
    required bool correct,
  }) {
    return EntranceMathSessionItem(
      levelId: levelId,
      laneTitle: laneTitle,
      tabName: tabName,
      titleKo: titleKo,
      question: normalizeEntranceMathTerminology(question),
      answer: answer,
      explanation: explanation,
      hint: hint,
      isOxQuiz: isOxQuiz,
      multipleChoiceGridLayout: multipleChoiceGridLayout,
      practiceTypeId: practiceTypeId,
      answerPrefix: answerPrefix,
      symbols: symbols,
      fractionShading: fractionShading,
      correct: correct,
      userAnswer: userAnswer,
      newLabGrade: newLabGrade,
      newLabStageId: newLabStageId,
      newLabSeed: newLabSeed,
      newLabIndex: newLabIndex,
    );
  }

  Map<String, Object?> toJson() => {
    'levelId': levelId,
    'laneTitle': laneTitle,
    'tabName': tabName,
    'titleKo': titleKo,
    'question': question,
    'answer': answer,
    'explanation': explanation,
    if (hint != null) 'hint': hint,
    if (isOxQuiz) 'isOxQuiz': true,
    if (multipleChoiceGridLayout) 'multipleChoiceGridLayout': true,
    if (practiceTypeId != null) 'practiceTypeId': practiceTypeId,
    if (answerPrefix != null) 'answerPrefix': answerPrefix,
    if (symbols.isNotEmpty) 'symbols': symbols,
    if (fractionShading != null)
      'fractionShading': {
        'numerator': fractionShading!.numerator,
        'denominator': fractionShading!.denominator,
        'style': fractionShading!.style,
      },
    if (correct != null) 'correct': correct,
    if (userAnswer != null) 'userAnswer': userAnswer,
    if (isNewLab) ...{
      'newLabGrade': newLabGrade,
      'newLabStageId': newLabStageId,
      'newLabSeed': newLabSeed,
      'newLabIndex': newLabIndex,
    },
  };

  /// 알 수 없는 레벨 ID도 그대로 읽는다. 필수 문자열이 없으면 null.
  static EntranceMathSessionItem? fromJson(Object? raw) {
    if (raw is! Map) return null;
    String? str(Object? v) => v is String ? v : null;
    final levelId = str(raw['levelId']);
    final question = str(raw['question']);
    final answer = str(raw['answer']);
    if (levelId == null ||
        levelId.isEmpty ||
        question == null ||
        answer == null) {
      return null;
    }
    final symbolsRaw = raw['symbols'];
    final fractionRaw = raw['fractionShading'];
    FractionShadingVisual? fractionShading;
    if (fractionRaw is Map &&
        fractionRaw['numerator'] is int &&
        fractionRaw['denominator'] is int) {
      fractionShading = FractionShadingVisual(
        numerator: fractionRaw['numerator'] as int,
        denominator: fractionRaw['denominator'] as int,
        style: str(fractionRaw['style']) ?? 'bar',
      );
    }
    return EntranceMathSessionItem(
      levelId: levelId,
      laneTitle: str(raw['laneTitle']) ?? '',
      tabName: str(raw['tabName']) ?? '',
      titleKo: str(raw['titleKo']) ?? levelId,
      question: normalizeEntranceMathTerminology(question),
      answer: answer,
      explanation: normalizeEntranceMathTerminology(
        str(raw['explanation']) ?? '',
      ),
      hint: str(raw['hint']) == null
          ? null
          : normalizeEntranceMathTerminology(str(raw['hint'])!),
      isOxQuiz: raw['isOxQuiz'] == true,
      multipleChoiceGridLayout: raw['multipleChoiceGridLayout'] == true,
      practiceTypeId: str(raw['practiceTypeId']),
      answerPrefix: str(raw['answerPrefix']),
      symbols: [
        if (symbolsRaw is List)
          for (final s in symbolsRaw)
            if (s is String) s,
      ],
      fractionShading: fractionShading,
      correct: raw['correct'] is bool ? raw['correct'] as bool : null,
      userAnswer: str(raw['userAnswer']),
      newLabGrade: raw['newLabGrade'] is int ? raw['newLabGrade'] as int : null,
      newLabStageId: str(raw['newLabStageId']),
      newLabSeed: raw['newLabSeed'] is int ? raw['newLabSeed'] as int : null,
      newLabIndex: raw['newLabIndex'] is int ? raw['newLabIndex'] as int : null,
    );
  }
}

class EntranceMathPaper {
  const EntranceMathPaper({
    required this.units,
    required this.items,
    required this.seed,
    required this.grade,
    this.semester,
    this.applied = false,
    this.isPromotion = false,
  });

  final List<EntranceMathUnit> units;
  final List<EntranceMathSessionItem> items;
  final int seed;
  final LearnerGradeChoice grade;
  final int? semester;
  final bool applied;
  final bool isPromotion;

  int get questionCount => items.length;
}

/// 고른 단원마다 문항을 만든다. 실패한 단원은 건너뛰고 다음 단원으로 채운다.
Future<List<EntranceMathSessionItem>> materializeEntranceMathItems({
  required List<EntranceMathUnit> units,
  required Future<List<MathProblem>> Function(String id, int count) generate,
  required Random random,
  int targetCount = kEntranceMathMaxQuestions,
}) async {
  final cap = targetCount.clamp(1, kEntranceMathMaxQuestions);
  final out = <EntranceMathSessionItem>[];
  final usedKeys = <String>{};
  for (final unit in units) {
    if (out.length >= cap) break;
    // 행렬은 현행 고1 공통수학 입학 진단 범위에서 제외한다.
    if (unit.levelId.startsWith('H-MAT-')) continue;
    List<MathProblem> generated = const [];
    try {
      generated = await generate(unit.levelId, 4);
    } catch (_) {
      generated = const [];
    }
    generated = [
      for (final problem in generated)
        if (isEntranceMathDiagnosticProblemAllowed(problem)) problem,
    ];
    if (generated.isEmpty) continue;
    final unused = [
      for (final p in generated)
        if (!usedKeys.contains(diagnosticItemKeyOf(p))) p,
    ];
    final pool = unused.isNotEmpty ? unused : generated;
    final chosen = pool[random.nextInt(pool.length)];
    usedKeys.add(diagnosticItemKeyOf(chosen));
    out.add(
      EntranceMathSessionItem(
        levelId: unit.levelId,
        laneTitle: unit.laneTitle,
        tabName: unit.tab.name,
        titleKo: unit.titleKo,
        question: normalizeEntranceMathTerminology(chosen.question),
        answer: chosen.answer,
        explanation: normalizeEntranceMathTerminology(chosen.explanation),
        hint: chosen.hint == null
            ? null
            : normalizeEntranceMathTerminology(chosen.hint!),
        isOxQuiz: chosen.isOxQuiz,
        multipleChoiceGridLayout: chosen.multipleChoiceGridLayout,
        practiceTypeId: chosen.practiceTypeId,
        answerPrefix: chosen.answerPrefix,
        symbols: chosen.symbols,
        fractionShading: chosen.fractionShading,
      ),
    );
  }
  return out;
}

String diagnosticItemKeyOf(MathProblem problem) {
  final q = problem.question.replaceAll(RegExp(r'\s+'), '');
  final a = problem.answer.replaceAll(RegExp(r'\s+'), '');
  return '$q|$a';
}

/// 문항 결과로 통지표를 만든다. 없는 레벨 ID는 결과에 그대로 남긴다.
EntranceSubjectResult scoreEntranceMathPaper({
  required List<EntranceMathSessionItem> items,
  required LearnerGradeChoice stampedGrade,
  DateTime? completedAt,
}) {
  final answered = [
    for (final i in items)
      if (i.correct != null &&
          (i.userAnswer == null || i.userAnswer!.trim().isNotEmpty))
        i,
  ];
  final total = answered.length;
  final correct = answered.where((i) => i.correct == true).length;
  final score = entranceScore100(onLevelCorrect: correct, onLevelTotal: total);
  final verdict = judgeEntranceVerdict(
    onLevelCorrect: correct,
    onLevelTotal: total,
  );
  final startStep = entranceMathResolvedStartStep(
    stampedGrade: stampedGrade,
    verdict: verdict,
  );
  final itemScores = [
    for (final i in answered)
      EntranceMathItemScore(
        levelId: i.levelId,
        correct: i.correct == true,
        laneTitle: i.laneTitle,
        titleKo: i.titleKo,
        tabName: i.tabName,
      ),
  ];
  String? firstMission;
  for (final i in itemScores) {
    if (!i.correct) {
      firstMission = i.levelId;
      break;
    }
  }
  firstMission ??= itemScores.isEmpty ? null : itemScores.first.levelId;
  return EntranceSubjectResult(
    score: score,
    verdict: verdict,
    areas: [
      if (answered.isNotEmpty)
        EntranceAreaResult(
          area: EntranceArea.mathCore,
          correct: correct,
          total: total,
          verdict: verdict,
        ),
    ],
    startStep: startStep,
    completedAt: completedAt ?? DateTime.now(),
    itemScores: itemScores,
    firstMissionLevelId: firstMission,
  );
}

int entranceMathPromotionScore(List<EntranceMathSessionItem> items) {
  final answered = [
    for (final i in items)
      if (i.correct != null &&
          (i.userAnswer == null || i.userAnswer!.trim().isNotEmpty))
        i,
  ];
  final total = answered.length;
  final correct = answered.where((i) => i.correct == true).length;
  return entranceScore100(onLevelCorrect: correct, onLevelTotal: total);
}
