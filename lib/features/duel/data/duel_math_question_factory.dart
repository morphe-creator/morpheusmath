import 'dart:math';

import 'package:morpheusmath/features/duel/data/duel_function_codec.dart';
import 'package:morpheusmath/features/duel/data/duel_geometry_codec.dart';
import 'package:morpheusmath/features/duel/data/duel_math_distractors.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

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

  static final _figureWords = RegExp(
    r'그림|아래 그래프|위 그래프|다음 그래프|그래프를 보고|표를 보고|좌표평면 위의 점을 보고',
  );

  /// 문장 안에 자료가 있는 이름. 없는 그림을 가리키는 말이 아니다.
  static final _selfContainedFigure = RegExp(r'줄기와 잎 그림|그림 카드');
  static final _space = RegExp(r'\s+');

  /// 만들 수 있는 문항만 돌려준다. 단원의 서로 다른 문제 수가 [generateCount]보다
  /// 적거나(풀이 작은 단원) 일부가 대결에 못 쓰이면 그만큼 적게, 아예 없으면 빈 목록을 준다.
  /// 부족하다고 더 만들려고 반복하지 않는다.
  static List<DuelQuestion> build(
    String stageId, {
    int generateCount = 24,
    Random? rng,
  }) {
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
      final built = _choicesFor(problem, parsed, prompt, answerPool, random);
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
    return (parsed?.prompt ?? problem.question).trim();
  }

  static ({List<String> options, int correctIndex})? _choicesFor(
    MathProblem problem,
    ({String prompt, List<String> options, int correctIndex})? parsed,
    String prompt,
    Set<String> answerPool,
    Random rng,
  ) {
    final fromGraph = _functionChoices(problem, rng);
    if (fromGraph != null) return fromGraph;
    final allowNegative = RegExp(r'[-\u2212]|음수|정수|유리수|실수').hasMatch(prompt);
    final String correct;
    final wrong = <String>[];
    if (parsed != null) {
      correct = parsed.options[parsed.correctIndex].trim();
      for (final o in parsed.options) {
        final t = o.trim();
        if (t.isNotEmpty && t != correct && !wrong.contains(t)) wrong.add(t);
      }
    } else {
      correct = problem.answer.trim();
    }
    if (correct.isEmpty) return null;
    if (wrong.length < choiceCount - 1) {
      final extra = DuelMathDistractors.pick(
        correct,
        rng: rng,
        pool: answerPool,
        exclude: wrong,
        allowNegative: allowNegative || correct.startsWith('-'),
        count: choiceCount - 1 - wrong.length,
      );
      if (extra == null) return null;
      wrong.addAll(extra);
    }
    return _packChoices(correct, wrong, rng);
  }

  /// 그래프를 보고 고르는 문항. 연습의 탭·찍기는 객관식으로 바꾼다.
  static ({List<String> options, int correctIndex})? _functionChoices(
    MathProblem problem,
    Random rng,
  ) {
    final extras = problem.functionExtras;
    if (extras == null) return null;
    switch (extras.kind) {
      case FunctionQuizKind.planeRegion:
        final region = extras.region;
        if (region == null) return null;
        return _packChoices(region.labelKo, _regionPool(region), rng);
      case FunctionQuizKind.plotPoint:
        final point = extras.targetPoint;
        if (point == null) return null;
        return _packChoices('(${point.x}, ${point.y})', _plotPool(point), rng);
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
  }) {
    final c = correct.trim();
    if (c.isEmpty || count < 2) return null;
    final wrong = <String>[];
    for (final raw in distractors) {
      final t = raw.trim();
      if (t.isEmpty || t == c || wrong.contains(t)) continue;
      wrong.add(t);
    }
    wrong.sort();
    if (wrong.length < count - 1) return null;
    final options = <String>[c, ...wrong.take(count - 1)];
    if (options.toSet().length != count) return null;
    options.shuffle(rng);
    return (options: options, correctIndex: options.indexOf(c));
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
}
