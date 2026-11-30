/// 연산 연습 문제 출처: 기존 연산학습소 생성기(`MathProblemGenerator`)를 그대로 쓴다.
///
/// 소단원·대단원이 이미 가진 `legacyLevelIds` 중 「기초 연산」 꼴 레벨만 고르고,
/// 숫자판으로 바로 칠 수 있는 한 줄 문항(정수·소수·분수 답)만 뽑는다.
/// 보기·그림·O/X·여러 줄 문항은 버린다. 쓸 만한 문항이 없는 레벨은 목록에서 빠지므로,
/// 맞는 생성기가 없는 단원은 연산 연습 입구가 나오지 않는다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

abstract final class ElemDrillSource {
  /// 기초 연산 레벨: 덧셈·뺄셈·곱셈·나눗셈, 소수·분수 연산, 혼합 계산.
  static final RegExp _family = RegExp(
    r'^(add_\d+|sub_\d+|mul_\d+|div_\d+|div_adv_\d+|E-(ADD|SUB|MUL|DIV|DD|DM|FD|FM|MIX)-\d+|E-EX-07)$',
  );
  static final RegExp _typeable = RegExp(r'^(\d{1,9}|\d+\.\d+|\d+/\d+)$');

  /// 문장제처럼 긴 문항은 연산 연습에서 뺀다.
  static const int maxPromptLength = 48;

  static MathProblemGenerator? _gen;
  static final Map<String, bool> _idOk = {};

  static MathProblemGenerator get _generator => _gen ??= MathProblemGenerator();

  /// 숫자판으로 바로 풀 수 있는 한 줄 연산 문항인지.
  static bool usable(MathProblem p) {
    final q = p.question.trim();
    return q.isNotEmpty &&
        q.length <= maxPromptLength &&
        !q.contains('\n') &&
        _typeable.hasMatch(p.answer.trim()) &&
        !p.isOxQuiz &&
        multipleChoiceOptionCount(p) == null &&
        p.geometryExtras == null &&
        p.functionExtras == null &&
        p.popupFigureRef == null &&
        p.animalCounter == null &&
        p.fractionShading == null &&
        p.blackboardPages.isEmpty;
  }

  static List<ElemProblem> _batch(String levelId, int n) {
    try {
      return [
        for (final p in _generator.generate(levelId, n))
          if (usable(p))
            ElemProblem(
              prompt: p.question.trim(),
              answer: p.answer.trim(),
              explanation: p.explanation,
            ),
      ];
    } catch (_) {
      return const [];
    }
  }

  static bool _levelOk(String id) =>
      _idOk.putIfAbsent(id, () => _family.hasMatch(id) && _distinctCount(_batch(id, 60)) >= minDistinct);

  /// 한 레벨에서 서로 다른 문항이 이만큼은 나와야 연산 연습에 쓴다(되풀이 방지).
  static const int minDistinct = 25;

  static int _distinctCount(List<ElemProblem> ps) => {for (final p in ps) p.key}.length;

  /// [levelIds] 중 연산 연습에 쓸 수 있는 레벨(순서 유지, 중복 제거). 비어 있으면 입구를 숨긴다.
  static List<String> usableIds(Iterable<String> levelIds) {
    final seen = <String>{};
    return [
      for (final id in levelIds)
        if (seen.add(id) && _levelOk(id)) id,
    ];
  }

  /// 한 회 [count]문항. 레벨을 고르게 섞고 같은 문항은 다시 넣지 않는다.
  static List<ElemProblem> build(List<String> levelIds, Random random, int count) {
    final ids = usableIds(levelIds);
    if (ids.isEmpty || count <= 0) return const [];
    final out = <ElemProblem>[];
    final seen = <String>{};
    for (var pass = 0; pass < 6 && out.length < count; pass++) {
      // 필터로 버려지는 문항이 많아 넉넉히 만든다.
      final per = max(40, (count * 3) ~/ ids.length + 8);
      final pool = <ElemProblem>[
        for (final id in ids) ..._batch(id, per),
      ]..shuffle(random);
      for (final p in pool) {
        if (out.length >= count) break;
        if (seen.add(p.key)) out.add(p);
      }
    }
    return out;
  }
}