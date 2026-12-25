/// 수학 입학시험 ↔ 새 학습소(`elem_courses`) 다리.
///
/// - 초1~초6(1~6) · 중1~중3(7~9) 중 새 학습소에 대단원이 있는 학년(+학기)은
///   진단 · 승급 문항을 새 학습소 연습 단계 생성기([ElemStage.gen])에서 뽑는다.
/// - 고1 공통수학, 고2 대수·미적분Ⅰ, 고3 선택 과목은 해당 학습소 범위에만 출제한다.
/// - 문항 그림([ElemFigure])은 JSON으로 저장하지 않는다. 대신 단계 id · 씨앗 · 번호를 저장해
///   이어 풀 때 같은 문항을 다시 만들고, 글 · 답이 같은지 확인한다(다르면 새 시험지로 바꾼다).
/// - 통지표 단원 ID는 `elab:<학년>:<대단원 id>` (예: `elab:7:m1-prime`). 학생 화면에는 대단원 제목만 보인다.
library;

import 'dart:math';

import 'package:morpheusmath/features/entrance_exam/domain/entrance_math_selection.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_high_subject.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_fraction_policy.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_paren_problem.dart';

/// 새 학습소 문항 단원 ID 머리.
const String kEntranceNewLabPrefix = 'elab:';

/// 새 학습소 문항의 [EntranceMathSessionItem.tabName] 표지.
const String kEntranceNewLabTabName = 'elemLab';

/// 입학시험 학년 → 새 학습소 학년 번호(초1~고3 = 1~12).
int? entranceNewLabGradeOf(LearnerGradeChoice grade) => switch (grade) {
  LearnerGradeChoice.e1 => 1,
  LearnerGradeChoice.e2 => 2,
  LearnerGradeChoice.e3 => 3,
  LearnerGradeChoice.e4 => 4,
  LearnerGradeChoice.e5 => 5,
  LearnerGradeChoice.e6 => 6,
  LearnerGradeChoice.m1 => 7,
  LearnerGradeChoice.m2 => 8,
  LearnerGradeChoice.m3 => 9,
  LearnerGradeChoice.h1 => 10,
  LearnerGradeChoice.h2 => 11,
  LearnerGradeChoice.h3 => 12,
  _ => null,
};

List<ElemHighSubject> entranceHighMathSubjectsFor(LearnerGradeChoice grade) => [
  for (final subject in ElemHighSubject.values)
    if (subject.grade == entranceNewLabGradeOf(grade)) subject,
];

/// 통지표의 최신 단원 ID에서 과목을 복원한다. 기존 기록의 ID는 수정하지 않는다.
ElemHighSubject? entranceHighMathSubjectOfLevel(String levelId) {
  final lab = parseEntranceNewLabLevelId(levelId);
  if (lab == null) return null;
  for (final subject in ElemHighSubject.values) {
    if (subject.grade == lab.grade && subject.unitIds.contains(lab.unit.id)) {
      return subject;
    }
  }
  return null;
}

String? entranceHighMathScopeLabelOfLevel(String levelId) {
  final lab = parseEntranceNewLabLevelId(levelId);
  if (lab == null) return null;
  return entranceHighMathSubjectOfLevel(levelId)?.label ??
      switch (lab.grade) {
        10 => '공통수학',
        11 when lab.unit.term == 1 => '대수',
        _ => null,
      };
}

/// 그 학년(+학기)에서 출제할 새 학습소 대단원. 고3은 선택 과목이 있어야 한다.
/// 학기가 없으면(초등 진단 · 학기 없는 단계) 학년 전체 대단원을 쓴다.
List<ElemUnit> entranceNewLabUnitsFor({
  required LearnerGradeChoice grade,
  int? semester,
  ElemHighSubject? subject,
}) {
  final g = entranceNewLabGradeOf(grade);
  if (g == null || (subject != null && subject.grade != g)) return const [];
  final scopedSubject = subject;
  final term = semester ?? (g == 11 ? 1 : null);
  if (g == 12 && scopedSubject == null) return const [];
  final course = ElemCourses.forGrade(g);
  if (course == null) return const [];
  final units = scopedSubject == null && (term == 1 || term == 2)
      ? course.unitsForTerm(term!)
      : course.units;
  return [
    for (final u in units)
      if (u.grade == g &&
          !u.id.startsWith('h3-ai-') &&
          u.id != 'h1-matrix' &&
          (scopedSubject == null || scopedSubject.unitIds.contains(u.id)) &&
          _unitHasUsableStages(u))
        u,
  ];
}

/// 이 학년(+학기)을 새 학습소로 출제하는지.
bool entranceUsesNewLab({
  required LearnerGradeChoice grade,
  int? semester,
  ElemHighSubject? subject,
}) => entranceNewLabUnitsFor(
  grade: grade,
  semester: semester,
  subject: subject,
).isNotEmpty;

bool _unitHasUsableStages(ElemUnit u) =>
    u.trees.any((t) => _diagnosticStages(t).isNotEmpty);

/// 진단용 단계: 연산 반복 · 문장제 3단계(문장만) · 소단원 총괄평가.
/// 개념 읽기 · 떠올리기 · O/X 개념 이해 단계는 쓰지 않는다. 없으면 그림 · 힌트 문장제로 채운다.
List<ElemStage> _diagnosticStages(ElemTree t) {
  final main = [
    for (final s in t.stages)
      if (s.kind == ElemStageKind.compute ||
          s.kind == ElemStageKind.wordText ||
          s.kind == ElemStageKind.finalAssessment)
        s,
  ];
  if (main.isNotEmpty) return main;
  return [
    for (final s in t.stages)
      if (s.kind == ElemStageKind.wordHint ||
          s.kind == ElemStageKind.wordPicture)
        s,
  ];
}

/// 승급(응용) 단계: 대단원 2순환(응용·심화) 단계. 없으면 진단용 단계.
List<ElemStage> _appliedStages(ElemUnit u) {
  final applied = [
    for (final s in u.applied.stages)
      if (s.kind == ElemStageKind.applied ||
          s.kind == ElemStageKind.compute ||
          s.kind == ElemStageKind.wordText ||
          s.kind == ElemStageKind.finalAssessment)
        s,
  ];
  if (applied.isNotEmpty) return applied;
  return [for (final t in u.trees) ..._diagnosticStages(t)];
}

/// 그림을 가리키는 문제 글. 그림(문제 그림 · 보기 그림)이 없으면 이런 문항은 내지 않는다.
final RegExp _figureReference = RegExp(
  r'그림|(그래프|표|도형|수직선|좌표평면)(을|를)\s*보고|(다음|아래|위|오른쪽|왼쪽)\s*(의\s*)?(도형|그래프|표|수직선|좌표평면)',
);

/// 숫자판으로 칠 수 있는 답: 정수 · 소수 · 분수 · 근호 · π.
final RegExp _typeableAnswer = RegExp(
  r'^-?(\d+(\.\d+)?|\d+/\d+|\d*√\{?\d+\}?|\d*(\.\d+)?π)$',
);

/// 입학시험에 그대로 낼 수 있는 문항인지. 그림이 빠지거나, O/X · 괄호 고르기처럼
/// 입학시험 틀에 없는 조작이거나, 숫자판으로 칠 수 없는 답이면 false.
bool entranceNewLabProblemUsable(ElemProblem p) {
  if (p is ElemParenProblem) return false;
  if (p.isOx) return false;
  final prompt = p.prompt.trim();
  final answer = p.answer.trim();
  if (prompt.isEmpty || answer.isEmpty) return false;
  final choices = p.choices;
  if (choices != null) {
    if (choices.length < 2 || choices.length > 5) return false;
    if (choices.any((c) => c.trim().isEmpty)) return false;
    if (choices.contains(ElemProblem.oxUnsure)) return false;
    if (!choices.contains(p.answer)) return false;
    if (choices.toSet().length != choices.length) return false;
    final figs = p.choiceFigures;
    if (figs != null && figs.length != choices.length) return false;
  } else {
    final norm = answer.replaceAll('−', '-').replaceAll(' ', '');
    if (!_typeableAnswer.hasMatch(norm)) return false;
  }
  if (p.figure == null &&
      p.choiceFigures == null &&
      _figureReference.hasMatch(prompt)) {
    return false;
  }
  return true;
}

/// 고등 문제에서는 긴 분수 칸이나 숫자판에 없는 기호가 필요한 답을 걸러낸다.
bool _fitsHighDiagnosticPad(ElemProblem p) {
  if (p.isChoice) return true;
  final compact = p.answer
      .trim()
      .replaceAll('−', '-')
      .replaceAll(RegExp(r'[ {}]'), '');
  if (compact.contains('/')) {
    return p.isFraction && RegExp(r'^-?\d{1,3}/\d{1,3}$').hasMatch(compact);
  }
  return compact.length <= p.inputLimit;
}

/// 단계 위치(대단원 · 소단원 · 단계).
class EntranceNewLabStageRef {
  const EntranceNewLabStageRef({
    required this.grade,
    required this.unit,
    required this.tree,
    required this.stage,
  });

  final int grade;
  final ElemUnit unit;
  final ElemTree tree;
  final ElemStage stage;
}

final Map<int, Map<String, EntranceNewLabStageRef>> _stageIndex = {};

Map<String, EntranceNewLabStageRef> _indexFor(int grade) =>
    _stageIndex.putIfAbsent(grade, () {
      final out = <String, EntranceNewLabStageRef>{};
      final course = ElemCourses.forGrade(grade);
      if (course == null) return out;
      for (final u in course.units) {
        for (final t in u.allTrees) {
          for (final s in t.stages) {
            out.putIfAbsent(
              s.id,
              () => EntranceNewLabStageRef(
                grade: grade,
                unit: u,
                tree: t,
                stage: s,
              ),
            );
          }
        }
      }
      return out;
    });

EntranceNewLabStageRef? entranceNewLabStageRef(int grade, String stageId) =>
    _indexFor(grade)[stageId];

/// 통지표 단원 ID.
String entranceNewLabLevelId(int grade, String unitId) =>
    '$kEntranceNewLabPrefix$grade:$unitId';

bool isEntranceNewLabLevelId(String id) => id.startsWith(kEntranceNewLabPrefix);

/// 통지표 단원 ID가 가리키는 새 학습소 대단원. 없는 학년 · 단원이면 null.
({int grade, ElemUnit unit})? parseEntranceNewLabLevelId(String id) {
  if (!isEntranceNewLabLevelId(id)) return null;
  final rest = id.substring(kEntranceNewLabPrefix.length);
  final at = rest.indexOf(':');
  if (at <= 0) return null;
  final grade = int.tryParse(rest.substring(0, at));
  final unitId = rest.substring(at + 1);
  if (grade == null || unitId.isEmpty) return null;
  final course = ElemCourses.forGrade(grade);
  if (course == null) return null;
  for (final u in course.units) {
    if (u.id == unitId) return (grade: grade, unit: u);
  }
  return null;
}

/// 단원 ID의 학생용 제목(대단원 제목). 새 학습소 ID가 아니거나 없으면 null.
String? entranceNewLabTitleOf(String id) =>
    parseEntranceNewLabLevelId(id)?.unit.title;

/// 저장한 단계 · 씨앗 · 번호로 문항을 다시 만든다.
ElemProblem? _build(EntranceNewLabStageRef ref, int seed, int index) {
  try {
    return ref.stage.gen(Random(seed), index);
  } catch (_) {
    return null;
  }
}

/// 새 학습소 문항이면 그 문항([ElemProblem], 그림 포함)을 다시 만든다.
/// 저장된 글 · 답과 다르면(원고가 바뀐 경우) null → 화면은 새 시험지를 만든다.
ElemProblem? entranceNewLabProblemOf(EntranceMathSessionItem item) {
  final grade = item.newLabGrade;
  final stageId = item.newLabStageId;
  final seed = item.newLabSeed;
  final index = item.newLabIndex;
  if (grade == null || stageId == null || seed == null || index == null) {
    return null;
  }
  final ref = entranceNewLabStageRef(grade, stageId);
  if (ref == null ||
      entranceNewLabLevelId(grade, ref.unit.id) != item.levelId) {
    return null;
  }
  final p = _build(ref, seed, index);
  if (p == null || !entranceNewLabProblemUsable(p)) return null;
  if (normalizeEntranceMathTerminology(p.prompt) != item.question ||
      p.answer != item.answer) {
    return null;
  }
  return p;
}

/// 새 학습소 채점: 학습소와 같은 규칙(분수 약분 정책 · 소수 · 근호 · π 표기 동일시).
bool gradeEntranceNewLabAnswer({
  required ElemProblem problem,
  required int? grade,
  required String input,
}) {
  if (input.trim().isEmpty) return false;
  if (problem.isUnsure(input)) return false;
  return ElemFractionPolicy.accepts(
    grade: grade,
    problem: problem,
    input: input,
  );
}

/// 학년(+학기)의 새 학습소 대단원에서 고르게 [questionCount]문항(10~20)을 뽑는다.
/// [applied]면 대단원 응용·심화(2순환) 단계를 쓴다. 새 학습소에 없는 범위면 빈 목록.
List<EntranceMathSessionItem> selectEntranceNewLabItems({
  required LearnerGradeChoice grade,
  int? semester,
  required int questionCount,
  required Random random,
  bool applied = false,
  ElemHighSubject? subject,
}) {
  final g = entranceNewLabGradeOf(grade);
  if (g == null) return const [];
  final units = entranceNewLabUnitsFor(
    grade: grade,
    semester: semester,
    subject: subject,
  );
  if (units.isEmpty) return const [];
  final cap = capEntranceMathQuestionCount(questionCount);

  // 단원이 문항 수보다 많으면 진도 순서를 지키며 고르게 건너뛴다.
  final picked = units.length <= cap
      ? units
      : [for (var i = 0; i < cap; i++) units[(i * units.length) ~/ cap]];

  // 대단원마다 소단원(트리) 순서를 섞어 두고 차례로 돈다.
  final treeOrder = <String, List<ElemTree>>{};
  for (final u in picked) {
    final trees = [
      for (final t in u.trees)
        if (_diagnosticStages(t).isNotEmpty) t,
    ]..shuffle(random);
    treeOrder[u.id] = trees;
  }
  final usedTimes = <String, int>{};
  final seenKeys = <String>{};
  final out = <EntranceMathSessionItem>[];

  EntranceMathSessionItem? makeFrom(
    ElemUnit u,
    ElemTree tree,
    List<ElemStage> stages,
  ) {
    if (stages.isEmpty) return null;
    for (var attempt = 0; attempt < 30; attempt++) {
      final stage = stages[random.nextInt(stages.length)];
      final seed = random.nextInt(0x7fffffff);
      final index = random.nextInt(10);
      final ref = EntranceNewLabStageRef(
        grade: g,
        unit: u,
        tree: tree,
        stage: stage,
      );
      final p = _build(ref, seed, index);
      if (p == null || !entranceNewLabProblemUsable(p)) continue;
      if (g >= 10 &&
          (!_fitsHighDiagnosticPad(p) ||
              p.prompt.contains('역함수') ||
              p.explanation.contains('역함수')))
        continue;
      if (!seenKeys.add(p.key)) continue;
      return EntranceMathSessionItem(
        levelId: entranceNewLabLevelId(g, u.id),
        laneTitle: tree.title,
        tabName: kEntranceNewLabTabName,
        titleKo: u.title,
        question: normalizeEntranceMathTerminology(p.prompt),
        answer: p.answer,
        explanation: normalizeEntranceMathTerminology(p.explanation),
        newLabGrade: g,
        newLabStageId: stage.id,
        newLabSeed: seed,
        newLabIndex: index,
      );
    }
    return null;
  }

  EntranceMathSessionItem? pickFor(ElemUnit u) {
    final n = usedTimes[u.id] ?? 0;
    usedTimes[u.id] = n + 1;
    if (applied) {
      final item = makeFrom(u, u.applied, _appliedStages(u));
      if (item != null) return item;
    }
    final trees = treeOrder[u.id] ?? const <ElemTree>[];
    for (var k = 0; k < trees.length; k++) {
      final tree = trees[(n + k) % trees.length];
      final item = makeFrom(u, tree, _diagnosticStages(tree));
      if (item != null) return item;
    }
    return null;
  }

  var lap = 0;
  while (out.length < cap && lap < 12) {
    var added = false;
    for (final u in picked) {
      if (out.length >= cap) break;
      final item = pickFor(u);
      if (item == null) continue;
      out.add(item);
      added = true;
    }
    if (!added) break;
    lap++;
  }
  return out;
}
