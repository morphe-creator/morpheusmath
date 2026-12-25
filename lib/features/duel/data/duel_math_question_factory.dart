import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:morpheusmath/features/duel/data/duel_function_codec.dart';
import 'package:morpheusmath/features/duel/data/duel_geometry_codec.dart';
import 'package:morpheusmath/features/duel/data/duel_math_distractors.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

/// 수학 연산 레벨 문제를 대결용 객관식으로 바꾼다.
///
/// - 보기는 보통 4개(정답 + 같은 꼴 오답 3개). 기울기 순위처럼 그래프에
///   직선이 5개면 ①~⑤ 다섯 개.
/// - 도형·함수 그래프는 연습과 같은 extras를 방에 저장해 그린다.
/// - 사분면 탭·점 찍기는 대결이 객관식이라 그래프를 보고 고르는 문항으로 바꾼다.
/// - 분수 색칠·동물 세기·OX는 아직 뺀다.
class DuelMathQuestionFactory {
  DuelMathQuestionFactory._();

  static const choiceCount = 4;

  /// 음수 보기를 쓸 수 있는지.
  /// 정답이 음수이거나, 단원이 음수를 다루는 경우(중1 정수 이상, 초등 음수 단원)만 true.
  static bool allowsNegativeChoices(String stageId, String correct) {
    if (DuelMathDistractors.looksNegative(correct)) return true;
    return unitTeachesNegatives(stageId);
  }

  /// 중1 정수·초등 음수 단원처럼 부호를 배우는 단계인지.
  static bool unitTeachesNegatives(String stageId) {
    if (ElemHomework.isElemStage(stageId)) {
      final treeId = ElemHomework.treeIdOf(stageId) ?? '';
      final found = ElemHomework.locate(treeId);
      if (found == null) return false;
      if (found.grade >= 7) return true;
      return treeId.contains('음수') || treeId.contains('정수');
    }
    final level = findSkillLevel(stageId);
    if (level == null) return false;
    if (level.gradeBand != GradeBand.elementary) return true;
    return level.category == OperationCategory.negativeNumber;
  }

  static final _figureWords = RegExp(
    r'그림|아래 그래프|위 그래프|다음 그래프|그래프를 보고|표를 보고|좌표평면 위의 점을 보고',
  );

  /// 문장 안에 자료가 있는 이름. 없는 그림을 가리키는 말이 아니다.
  static final _selfContainedFigure = RegExp(r'줄기와 잎 그림|그림 카드');
  static final _space = RegExp(r'\s+');

  /// '오른쪽 삼각형에서 변 CA를 터치해.'처럼 그림을 눌러야 하는 활동.
  /// 대결은 그 그림이 없고 보기가 수라서 문제만으로 풀 수 없다.
  static final _touchWord = RegExp(r'터치');
  static final _touchFigurePart = RegExp(r'꼭짓점|변|높이|∠');

  /// 학습 화면 칠판에만 있는 자료표(줄기와 잎 그림·도수분포표) 머리줄.
  static final _dataTableHead = RegExp(r'^\s*(줄기\s*│\s*잎|계급\s*│\s*도수)');
  static final _digit = RegExp(r'\d');
  static final _wideGap = RegExp(r'\s{2,}');

  /// 만들 수 있는 문항만 돌려준다. 단원의 서로 다른 문제 수가 [generateCount]보다
  /// 적거나(풀이 작은 단원) 일부가 대결에 못 쓰이면 그만큼 적게, 아예 없으면 빈 목록을 준다.
  /// 부족하다고 더 만들려고 반복하지 않는다.
  static List<DuelQuestion> build(
    String stageId, {
    int generateCount = 24,
    Random? rng,
  }) {
    if (ElemHomework.isElemStage(stageId)) {
      return _buildElem(stageId, generateCount: generateCount, rng: rng);
    }
    final random = rng ?? Random();
    List<MathProblem> generated;
    try {
      generated = MathProblemGenerator().generate(stageId, generateCount);
    } catch (_) {
      return const [];
    }
    final usable = generated.where(isUsable).toList();
    if (usable.isEmpty) return const [];

    final parsedList = [for (final p in usable) _parseEmbeddedChoices(p)];
    final answerPool = <String>{
      for (var i = 0; i < usable.length; i++)
        (parsedList[i] == null
                ? usable[i].answer
                : parsedList[i]!.options[parsedList[i]!.correctIndex])
            .trim(),
    }..removeWhere((a) => a.isEmpty);

    final seenStems = <String>{};
    final out = <DuelQuestion>[];
    for (var i = 0; i < usable.length; i++) {
      final problem = usable[i];
      final parsed = parsedList[i];
      final prompt = _promptFor(problem, parsed).trim();
      if (prompt.isEmpty) continue;
      final built = _choicesFor(
        stageId,
        problem,
        parsed,
        prompt,
        answerPool,
        random,
      );
      if (built == null) continue;
      final stemKey =
          '${prompt.replaceAll(_space, '')}|${built.options[built.correctIndex]}|${problem.functionExtras?.kind.name ?? ''}';
      if (!seenStems.add(stemKey)) continue;
      out.add(
        DuelQuestion(
          id: '$stageId-math-$i-${prompt.hashCode.toUnsigned(20)}',
          prompt: prompt,
          sentence: '',
          options: built.options,
          correctIndex: built.correctIndex,
          geometry: problem.geometryExtras == null
              ? const {}
              : DuelGeometryCodec.encode(problem.geometryExtras!),
          function: problem.functionExtras == null
              ? const {}
              : DuelFunctionCodec.encode(problem.functionExtras!),
        ),
      );
    }
    return out;
  }

  /// 대결에 넣을 수 있는지. 도형 extras가 있으면 그림을 그린다.
  ///
  /// 문항 줄의 '탈레스'는 중등 심화 표식이다. 학습 생성은 그대로 두고 대전만 뺀다.
  static bool isUsable(MathProblem p) {
    if (p.answer.trim().isEmpty) return false;
    if (p.question.contains('탈레스')) return false;
    if (p.animalCounter != null || p.fractionShading != null || p.isOxQuiz) {
      return false;
    }
    if (p.geometryExtras != null || p.functionExtras != null) return true;
    if (_touchWord.hasMatch(p.question) &&
        _touchFigurePart.hasMatch(p.question)) {
      return false;
    }
    final text = p.question.replaceAll(_selfContainedFigure, '');
    return !_figureWords.hasMatch(text);
  }

  static String _promptFor(
    MathProblem problem,
    ({String prompt, List<String> options, int correctIndex})? parsed,
  ) {
    final extras = problem.functionExtras;
    if (extras != null) {
      switch (extras.kind) {
        case FunctionQuizKind.planeRegion:
          return '색이 칠해진 부분은 어디입니까?';
        case FunctionQuizKind.plotPoint:
          return '찍힌 점의 좌표는?';
        case FunctionQuizKind.slopeRank:
          return slopeRankQuestionStem(
            (parsed?.prompt ?? problem.question).trim(),
          );
        default:
          break;
      }
    }
    return _withDataTable(problem, (parsed?.prompt ?? problem.question).trim());
  }

  /// 자료가 칠판(줄기와 잎 그림·도수분포표)에만 있는 문항은 문제 아래에 자료를
  /// 글로 붙인다. 정답을 알려 주는 '읽는 법' 줄과 합계 줄은 뺀다.
  static String _withDataTable(MathProblem problem, String prompt) {
    if (problem.geometryExtras != null || problem.functionExtras != null) {
      return prompt;
    }
    String? page;
    for (final b in problem.blackboardPages) {
      if (_dataTableHead.hasMatch(b)) {
        page = b;
        break;
      }
    }
    if (page == null) return prompt;
    final lines = page.split('\n');
    final head = lines.first.trim().replaceAll(_wideGap, ' ');
    final rows = [
      for (final line in lines.skip(1))
        if (line.contains('│') &&
            _digit.hasMatch(line) &&
            !line.contains('합계') &&
            !line.trimLeft().startsWith('읽는 법'))
          line.trim().replaceAll(_wideGap, ' '),
    ];
    if (rows.isEmpty) return prompt;
    final stem = prompt.replaceFirst('오른쪽 줄기와 잎 그림', '아래 줄기와 잎 그림');
    return '$stem\n$head\n${rows.join('\n')}';
  }

  static ({List<String> options, int correctIndex})? _choicesFor(
    String stageId,
    MathProblem problem,
    ({String prompt, List<String> options, int correctIndex})? parsed,
    String prompt,
    Set<String> answerPool,
    Random rng,
  ) {
    final fromGraph = _functionChoices(problem, rng, stageId: stageId);
    if (fromGraph != null) return fromGraph;
    final String correct;
    final wrong = <String>[];
    if (parsed != null) {
      correct = parsed.options[parsed.correctIndex].trim();
    } else {
      correct = problem.answer.trim();
    }
    if (correct.isEmpty) return null;
    final allowNegative = allowsNegativeChoices(stageId, correct);
    if (parsed != null) {
      for (final o in parsed.options) {
        final t = o.trim();
        if (t.isEmpty || t == correct || wrong.contains(t)) continue;
        if (!allowNegative && DuelMathDistractors.looksNegative(t)) continue;
        wrong.add(t);
      }
    }
    for (final mistake in _operationMistakes(prompt, correct, allowNegative)) {
      if (mistake != correct && !wrong.contains(mistake)) wrong.add(mistake);
    }
    if (wrong.length < choiceCount - 1) {
      final extra = DuelMathDistractors.pick(
        correct,
        rng: rng,
        pool: answerPool,
        exclude: wrong,
        allowNegative: allowNegative,
        count: choiceCount - 1 - wrong.length,
      );
      if (extra == null) return null;
      wrong.addAll(extra);
    }
    return _packChoices(correct, wrong, rng, allowNegative: allowNegative);
  }

  /// 덧셈을 뺄셈으로, 곱셈을 덧셈으로 착각한 값처럼 흔한 연산 실수.
  static Iterable<String> _operationMistakes(
    String prompt,
    String correct,
    bool allowNegative,
  ) sync* {
    final m = RegExp(
      r'^\s*(-?\d+)\s*([+\-−×x*÷/])\s*(-?\d+)\s*=',
    ).firstMatch(prompt);
    if (m == null) return;
    final a = int.parse(m.group(1)!);
    final b = int.parse(m.group(3)!);
    final op = m.group(2)!;
    final cands = <int>[];
    if (op == '+') {
      cands.add(a - b);
      cands.add(b - a);
      cands.add(a + b + 1);
      cands.add(a + b - 1);
      if (b != 0) cands.add(a * b);
    } else if (op == '-' || op == '\u2212') {
      cands.add(a + b);
      cands.add(b - a);
      cands.add(a - b + 1);
      cands.add(a - b - 1);
    } else if (op == '\u00d7' || op == '*' || op == 'x') {
      cands.add(a + b);
      cands.add((a - b).abs());
      if (b != 0 && a % b == 0) cands.add(a ~/ b);
      cands.add(a * b + a);
      cands.add(a * (b + 1));
      cands.add(a * (b - 1));
    } else if (op == '\u00f7' || op == '/') {
      cands.add(a * b);
      cands.add(a + b);
      cands.add((a - b).abs());
      if (b != 0) cands.add(a ~/ b + 1);
    }
    final ans = int.tryParse(correct.replaceAll('\u2212', '-').trim());
    for (final v in cands) {
      if (ans != null && v == ans) continue;
      if (!allowNegative && v < 0) continue;
      yield '$v';
    }
  }

  /// 그래프를 보고 고르는 문항. 연습의 탭·찍기는 객관식으로 바꾼다.
  static ({List<String> options, int correctIndex})? _functionChoices(
    MathProblem problem,
    Random rng, {
    required String stageId,
  }) {
    final allowNegative = allowsNegativeChoices(stageId, problem.answer);
    final extras = problem.functionExtras;
    if (extras == null) return null;
    switch (extras.kind) {
      case FunctionQuizKind.planeRegion:
        final region = extras.region;
        if (region == null) return null;
        return _packChoices(
          region.labelKo,
          _regionPool(region),
          rng,
          allowNegative: allowNegative,
        );
      case FunctionQuizKind.plotPoint:
        final point = extras.targetPoint;
        if (point == null) return null;
        return _packChoices(
          '(${point.x}, ${point.y})',
          _plotPool(point),
          rng,
          allowNegative: allowNegative,
        );
      case FunctionQuizKind.slopeRank:
        if (extras.graphLines.length < 4) return null;
        final marks = [
          for (final line in extras.graphLines)
            '그래프 ${graphChoiceMark(line.index) ?? line.index}',
        ];
        final answer = int.tryParse(problem.answer.trim());
        if (answer == null || answer < 1 || answer > marks.length) return null;
        final correct = marks[answer - 1];
        return _packChoices(
          correct,
          [
            for (final m in marks)
              if (m != correct) m,
          ],
          rng,
          count: marks.length,
        );
      default:
        return null;
    }
  }

  static ({List<String> options, int correctIndex})? _packChoices(
    String correct,
    List<String> distractors,
    Random rng, {
    int count = choiceCount,
    bool allowNegative = true,
  }) {
    final c = correct.trim();
    if (c.isEmpty || count < 2) return null;
    final wrong = <String>[];
    for (final raw in distractors) {
      final t = raw.trim();
      if (t.isEmpty || t == c || wrong.contains(t)) continue;
      if (!allowNegative && DuelMathDistractors.looksNegative(t)) continue;
      wrong.add(t);
    }
    if (wrong.length < count - 1) return null;
    final picked = _pickWrong(c, wrong, rng, count - 1);
    if (picked.length < count - 1) return null;
    final options = <String>[c, ...picked];
    if (options.toSet().length != count) return null;
    options.shuffle(rng);
    return (options: options, correctIndex: options.indexOf(c));
  }

  /// 정답이 항상 가운데(또는 항상 최댓값·최솟값)가 되지 않게 오답을 고른다.
  static List<String> _pickWrong(
    String correct,
    List<String> distractors,
    Random rng,
    int need,
  ) {
    // 들어온 보기 순서가 생성기마다 달라도, 같은 씨앗이면 같게 고른다.
    final pool = [...distractors]
      ..sort()
      ..shuffle(rng);
    if (pool.length <= need) return pool;
    final cNum = DuelMathDistractors.tryParseNumber(correct);
    if (cNum == null) return pool.take(need).toList();

    final below = <String>[];
    final above = <String>[];
    for (final d in pool) {
      final n = DuelMathDistractors.tryParseNumber(d);
      if (n == null) continue;
      if (n < cNum) {
        below.add(d);
      } else if (n > cNum) {
        above.add(d);
      }
    }
    final mode = rng.nextInt(3);
    final wantBelow = switch (mode) {
      0 => need, // 정답이 가장 클 수 있음
      1 => 0, // 정답이 가장 작을 수 있음
      _ => 1 + rng.nextInt(need), // 섞음
    };
    final picked = <String>[];
    void addFrom(List<String> src, int maxAdd) {
      var added = 0;
      for (final s in src) {
        if (added >= maxAdd || picked.length >= need) return;
        if (picked.contains(s)) continue;
        picked.add(s);
        added++;
      }
    }

    addFrom(below, wantBelow);
    addFrom(above, need - picked.length);
    addFrom(below, need - picked.length);
    addFrom(pool, need - picked.length);
    return picked;
  }

  static List<String> _regionPool(PlaneRegion region) {
    const quads = ['제1사분면', '제2사분면', '제3사분면', '제4사분면'];
    if (region == PlaneRegion.q1 ||
        region == PlaneRegion.q2 ||
        region == PlaneRegion.q3 ||
        region == PlaneRegion.q4) {
      return quads;
    }
    return const ['x축', 'y축', '원점', '제1사분면'];
  }

  static List<String> _plotPool(GridPoint p) {
    final correct = '(${p.x}, ${p.y})';
    final out = <String>{};
    void add(int x, int y) {
      final s = '($x, $y)';
      if (s != correct) out.add(s);
    }

    add(p.y, p.x);
    add(-p.x, p.y);
    add(p.x, -p.y);
    for (final d in const [-2, -1, 1, 2]) {
      add(p.x + d, p.y);
      add(p.x, p.y + d);
    }
    add(p.x + 1, p.y + 1);
    add(p.x - 1, p.y - 1);
    add(1, 0);
    add(0, 1);
    add(-1, 0);
    add(0, -1);
    return out.toList();
  }

  /// 문제 안의 `1. …` 보기와 번호 정답을 분리한다.
  static ({String prompt, List<String> options, int correctIndex})?
  _parseEmbeddedChoices(MathProblem problem) {
    final answer = int.tryParse(problem.answer.trim());
    if (answer == null || answer < 1) return null;
    final optionPattern = RegExp(r'^\s*(\d+)\.\s*(.+?)\s*$');
    final options = <String>[];
    final stem = <String>[];
    for (final line in problem.question.split('\n')) {
      final match = optionPattern.firstMatch(line);
      if (match == null) {
        if (options.isEmpty) stem.add(line);
      } else {
        options.add(match.group(2)!.trim());
      }
    }
    if (options.length < 2 || answer > options.length) return null;
    if (options.toSet().length != options.length) return null;
    return (
      prompt: stem.join('\n').trim(),
      options: options,
      correctIndex: answer - 1,
    );
  }

  static List<DuelQuestion> _buildElem(
    String stageId, {
    int generateCount = 24,
    Random? rng,
  }) {
    final treeId = ElemHomework.treeIdOf(stageId);
    if (treeId == null) return const [];
    final random = rng ?? Random();
    final advanced = ElemAdvanced.parseStageId(treeId);
    if (advanced != null) {
      final (anchor, level) = advanced;
      final ladder = ElemAdvancedRegistry.forTree(anchor);
      final location = ElemHomework.locate(anchor);
      if (location == null || ladder == null) return const [];
      for (final step in ladder.steps) {
        if (step.level.number != level) continue;
        final plans = ElemAdvancedStudyCatalog.plans(ladder.unitId, step);
        final auditedSlots = plans
            ?.map((plan) => plan.slots)
            .where((slots) => slots.isNotEmpty)
            .toList();
        final indexedSlots =
            auditedSlots ??
            [
              for (var i = 0; i < 10; i++) [i],
            ];
        return buildModern(stageId, generateCount, random, [
          for (final slots in indexedSlots)
            (round) => step.gen(random, slots[round % slots.length]).problem,
        ]);
      }
      return const [];
    }
    final location = ElemHomework.locate(treeId);
    final tree = location?.tree;
    if (location != null && location.grade >= 10 && tree != null) {
      return buildModern(stageId, generateCount, random, [
        for (final stage in tree.stages)
          (round) => stage.gen(random, round % 10),
      ]);
    }
    if (tree == null || tree.stages.isEmpty) return const [];
    final usable = <ElemProblem>[];
    final seen = <String>{};
    for (final stage in tree.stages) {
      final batch = stage.buildSet(random, count: generateCount);
      for (final p in batch) {
        if (!_elemUsable(p)) continue;
        if (!seen.add(p.key)) continue;
        usable.add(p);
        if (usable.length >= generateCount) break;
      }
      if (usable.length >= generateCount) break;
    }
    if (usable.isEmpty) return const [];
    final answerPool = {for (final p in usable) p.answer.trim()}
      ..removeWhere((a) => a.isEmpty);
    final out = <DuelQuestion>[];
    for (var i = 0; i < usable.length; i++) {
      final p = usable[i];
      final prompt = p.prompt.trim();
      if (prompt.isEmpty) continue;
      final built = _elemChoices(stageId, p, answerPool, random);
      if (built == null) continue;
      out.add(
        DuelQuestion(
          id: '$stageId-elem-$i-${prompt.hashCode.toUnsigned(20)}',
          prompt: prompt,
          sentence: '',
          options: built.options,
          correctIndex: built.correctIndex,
        ),
      );
    }
    return out;
  }

  /// Quick preflight of the same renderer-safe pool used for a new room.
  /// The creation screen still checks the actual selection before starting.
  static bool canOfferModernStage(String stageId, {required int minimum}) {
    try {
      return [57, 461].every(
        (seed) =>
            build(stageId, generateCount: minimum, rng: Random(seed)).length >=
            minimum,
      );
    } catch (_) {
      // One generator or malformed catalog row cannot break the stage picker.
      return false;
    }
  }

  static final _modernFigureReference = RegExp(
    r'(그림|그래프|도형|도표|표)(을|를) (보고|보면|참고)|아래 그림|위 그림|오른쪽 그림|왼쪽 그림|터치|클릭',
  );
  static final _modernMissingData = RegExp(
    r'(다음|아래|위|오른쪽|왼쪽)\s*(그림|그래프|도표|표)([을를은는와과]|\s)',
  );
  static final _modernTextAnswer = RegExp(r'증명하|서술하|설명하시오|설명하여라');
  static final _modernSpace = RegExp(r'\s+');

  static String _choiceKey(String s) {
    final text = s.replaceAll(_modernSpace, '').replaceAll('−', '-').trim();
    final value = _modernNumber(text);
    return value == null ? text : 'n:${value == 0 ? 0.0 : value}';
  }

  static double? _modernNumber(String answer) {
    try {
      return DuelMathDistractors.tryParseNumber(answer);
    } on FormatException {
      return null;
    }
  }

  @visibleForTesting
  static List<DuelQuestion> buildModern(
    String stageId,
    int count,
    Random random,
    List<ElemProblem Function(int)> sources,
  ) {
    final seen = <String>{};
    final out = <DuelQuestion>[];
    for (var round = 0; round < 48 && out.length < count; round++) {
      for (final source in sources) {
        if (out.length >= count) break;
        final ElemProblem problem;
        try {
          problem = source(round);
        } catch (_) {
          continue;
        }
        final prompt = problem.prompt.trim();
        final correct = problem.answer.trim();
        if (prompt.isEmpty ||
            correct.isEmpty ||
            problem.ox ||
            problem.twoPass != null ||
            problem.figure != null ||
            problem.choiceFigures != null ||
            _modernFigureReference.hasMatch(prompt) ||
            _modernMissingData.hasMatch(prompt) ||
            _modernTextAnswer.hasMatch(prompt)) {
          continue;
        }
        final List<String> alternatives;
        final authored = problem.choices;
        if (authored != null) {
          alternatives = authored.map((choice) => choice.trim()).toList();
          if (alternatives.length < 4 ||
              alternatives.length > 5 ||
              alternatives.where((choice) => choice == correct).length != 1) {
            continue;
          }
        } else {
          // Only closed, numeric responses may be converted to multiple choice.
          // Never fabricate options for a proof, a graph, or a mathematical expression.
          if (_modernNumber(correct) == null) continue;
          final wrong = DuelMathDistractors.pick(correct, rng: random);
          if (wrong == null) continue;
          alternatives = [correct, ...wrong];
        }
        if (alternatives.any((choice) => choice.isEmpty) ||
            alternatives.map(_choiceKey).toSet().length !=
                alternatives.length) {
          continue;
        }
        final key = prompt.replaceAll(_modernSpace, '');
        if (!seen.add(key)) continue;
        alternatives.shuffle(random);
        out.add(
          DuelQuestion(
            id: '$stageId-modern-${out.length}-${prompt.hashCode.toUnsigned(20)}',
            prompt: prompt,
            sentence: '',
            options: alternatives,
            correctIndex: alternatives.indexOf(correct),
          ),
        );
      }
    }
    return out;
  }

  static final _elemTouch = RegExp(r'터치');
  static final _elemTouchPart = RegExp(r'꼭짓점|변|높이|∠');
  static final _elemNeedFigure = RegExp(
    r'그림|아래 그래프|위 그래프|다음 그래프|그래프를 보고|표를 보고|좌표평면 위의 점을 보고',
  );
  static final _elemSelfFigure = RegExp(r'줄기와 잎 그림|그림 카드');
  static final _elemDigit = RegExp(r'\d');

  /// 대결에서 그림 없이 풀 수 있는 학습소 문항만 쓴다. 그림 보기·터치 활동은 뺀다.
  static bool _elemUsable(ElemProblem p) {
    if (p.answer.trim().isEmpty) return false;
    if (p.choiceFigures != null) return false;
    if (_elemTouch.hasMatch(p.prompt) && _elemTouchPart.hasMatch(p.prompt)) {
      return false;
    }
    if (p.figure != null) {
      final text = p.prompt.replaceAll(_elemSelfFigure, '');
      if (_elemNeedFigure.hasMatch(text)) return false;
      if (!_elemDigit.hasMatch(p.prompt)) return false;
    }
    return true;
  }

  static ({List<String> options, int correctIndex})? _elemChoices(
    String stageId,
    ElemProblem problem,
    Set<String> pool,
    Random rng,
  ) {
    final correct = problem.answer.trim();
    if (correct.isEmpty) return null;
    final allowNegative = allowsNegativeChoices(stageId, correct);
    final wrong = <String>[];
    if (problem.choices != null) {
      for (final o in problem.choices!) {
        final t = o.trim();
        if (t.isEmpty || t == correct || wrong.contains(t)) continue;
        if (!allowNegative && DuelMathDistractors.looksNegative(t)) continue;
        wrong.add(t);
      }
    }
    if (wrong.length < 3) {
      final extra = DuelMathDistractors.pick(
        correct,
        rng: rng,
        pool: pool,
        exclude: [correct, ...wrong],
        allowNegative: allowNegative,
        count: 3 - wrong.length,
      );
      if (extra != null) wrong.addAll(extra);
    }
    if (wrong.length < 3) return null;
    final options = [correct, ...wrong.take(3)]..shuffle(rng);
    return (options: options, correctIndex: options.indexOf(correct));
  }
}
