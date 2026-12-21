import 'dart:math';

import 'rational_horong_supplement.dart';

import 'package:morpheusmath/features/math_training/advanced/function/advanced_function_units.dart';
import 'package:morpheusmath/features/math_training/data/constant_function_bank.dart';
import 'package:morpheusmath/features/math_training/data/correspondence_bank.dart';
import 'package:morpheusmath/features/math_training/data/identity_function_bank.dart';
import 'package:morpheusmath/features/math_training/data/composite_function_bank.dart';
import 'package:morpheusmath/features/math_training/data/inverse_function_bank.dart';
import 'package:morpheusmath/features/math_training/data/review_function_bank.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';
import 'package:morpheusmath/features/math_training/data/high_radical_expr_bank.dart';
import 'package:morpheusmath/features/math_training/data/one_to_one_bank.dart';
import 'package:morpheusmath/features/math_training/domain/constant_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/correspondence_practice.dart';
import 'package:morpheusmath/features/math_training/domain/identity_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/composite_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/inverse_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/review_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/one_to_one_practice.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/partial_fraction_practice.dart';
import 'package:morpheusmath/features/math_training/domain/rational_arithmetic_practice.dart';
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

/// 좌표의 부호로 사분면 이름을 고른다. 축 위의 점은 「축」.
String rationalQuadrantName(int x, int y) {
  if (x == 0 || y == 0) return '축';
  if (x > 0 && y > 0) return '제1사분면';
  if (x < 0 && y > 0) return '제2사분면';
  if (x < 0 && y < 0) return '제3사분면';
  return '제4사분면';
}

/// y=a/(x-p)+q 의 x절편 x좌표. q=0 이거나 a가 q로 나누어 떨어지지 않으면 null.
int? rationalXIntercept(int a, int p, int q) {
  if (q == 0 || a % q != 0) return null;
  return p - a ~/ q;
}

/// y절편 y좌표. p=0 이거나 a가 p로 나누어 떨어지지 않으면 null.
int? rationalYIntercept(int a, int p, int q) {
  if (p == 0 || a % p != 0) return null;
  return q - a ~/ p;
}

/// 고등 함수 — 일반(23~30) · 유리(01~11, 47~51) · 무리(12~22) · 지수·로그(31~46)
/// 그래프: GeometryDiagramKind.rationalLimitGraph (aqp / sqrt / exp / log)
/// 식 표기 정리: `+-1`→`−1`, `−-1`→`+1`, 꼬리 `+0` 제거, `(x−0)`→`x`.
/// [unifyMinus]이면 ASCII `-`를 수학 빼기 기호 `−`로 바꾼다.
String tidyMathNotation(String raw, {bool unifyMinus = false}) {
  var s = raw;
  if (unifyMinus) s = s.replaceAll('-', '−');
  s = s
      .replaceAll(RegExp(r'\+\s?[−-]'), '−')
      .replaceAll(RegExp(r'[−-]\s?[−-]'), '+')
      .replaceAll(RegExp(r'\(x[−-]0\)'), 'x')
      .replaceAll(RegExp(r'x[−+]0(?![\d.,/])'), 'x')
      .replaceAll(RegExp(r'(?<=[)x])\+0(?![\d.,/])'), '');
  return s;
}

int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);

/// 홀로 선 정수 분수 `4/2`, `3/−4`를 기약분수(또는 정수)로 바꾼다.
String reduceStandaloneFractions(String raw) {
  return raw.replaceAllMapped(
    RegExp(r'(?<![\w)/.²])(\d+)/([−-]?)(\d+)(?![\w(/.])'),
    (m) {
      final num = int.parse(m.group(1)!);
      final den = int.parse(m.group(3)!);
      if (den == 0) return m.group(0)!;
      final neg = m.group(2)!.isNotEmpty;
      final g = _gcd(num, den);
      final n = num ~/ g;
      final d = den ~/ g;
      final sign = neg && n != 0 ? '−' : '';
      return d == 1 ? '$sign$n' : '$sign$n/$d';
    },
  );
}

/// 같은 값을 가리키는 보기를 하나로 묶기 위한 비교 열쇠.
String choiceValueKey(String raw) {
  final t = tidyMathNotation(
    reduceStandaloneFractions(tidyMathNotation(raw, unifyMinus: true)),
    unifyMinus: true,
  ).replaceAll(RegExp(r'\s'), '');
  return t;
}

/// 보기 안의 정수 하나를 ±1, ±2 바꾸거나 부호를 뒤집은 같은 꼴의 후보.
List<String> choiceVariants(String text) {
  final matches = RegExp(r'\d+').allMatches(text).take(3).toList();
  final out = <String>[];
  String swap(RegExpMatch m, String v) =>
      text.substring(0, m.start) + v + text.substring(m.end);
  for (final delta in [1, 2, -1]) {
    for (final m in matches) {
      final n = int.parse(m.group(0)!) + delta;
      if (n < 0) continue;
      out.add(swap(m, '$n'));
    }
  }
  for (final m in matches) {
    final before = m.start > 0 ? text[m.start - 1] : '';
    if (before == '−' || before == '-') {
      out.add(text.substring(0, m.start - 1) + text.substring(m.start));
    } else if (before == '' ||
        before == '=' ||
        before == '(' ||
        before == ' ' ||
        before == ',') {
      out.add(swap(m, '−${m.group(0)}'));
    }
  }
  return out;
}

class HighFunctionProblemGenerator {
  HighFunctionProblemGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// 유리식·유리함수 칸. 이 칸의 문항은 빼기 기호를 −로 통일한다.
  static const rationalLevelIds = <String>{
    'H-FN-01',
    'H-FN-02',
    'H-FN-03',
    'H-FN-04',
    'H-FN-05',
    'H-FN-06',
    'H-FN-07',
    'H-FN-08',
    'H-FN-09',
    'H-FN-10',
    'H-FN-11',
    'H-FN-47',
    'H-FN-48',
    'H-FN-49',
    'H-FN-50',
    'H-FN-51',
  };

  bool _tidyMinus = false;

  /// 함수 일반(고1) 칸.
  static const fnGeneralLevelIds = <String>{
    'H-FN-23',
    'H-FN-24',
    'H-FN-25',
    'H-FN-26',
    'H-FN-27',
    'H-FN-28',
    'H-FN-29',
    'H-FN-30',
    'H-FN-23-1',
    'H-FN-24-1',
    'H-FN-24-2',
    'H-FN-25-1',
    'H-FN-25-2',
    'H-FN-27-1',
    'H-FN-28-1',
    'H-FN-29-1',
    'H-FN-53',
  };

  /// 함수 일반: 같은 꼴(수만 다른) 문항의 한 회차 상한.
  static const fnTemplateCap = 3;

  bool _fnTidy = false;
  bool _rejectLast = false;

  /// 함수 일반: 1x → x, +0·−0 지우기, 1(…) → (…), (…)/1 → … 로 고친다.
  static String fnNotation(String t) {
    var s = t;
    s = s.replaceAllMapped(
      RegExp(r'(?<![\d.])1(?=[xy](?![a-zA-Z가-힣]))'),
      (_) => '',
    );
    s = s.replaceAllMapped(RegExp(r'(?<![\d.·])1(?=\()'), (m) {
      // f(1(…)) 처럼 함수 기호 뒤가 아니라 계수 1일 때만 지운다.
      final i = m.start;
      if (i > 0 && RegExp(r'[=+\-−\s(·]').hasMatch(s[i - 1])) return '';
      return '1';
    });
    s = s.replaceAll(RegExp(r'[+\-−]0(?![\d.,)])'), '');
    s = s.replaceAllMapped(
      RegExp(r'=\(([^()]*)\)/1(?![\d.])'),
      (m) => '=${m.group(1)}',
    );
    s = s.replaceAll(RegExp(r'(?<=[x)])/1(?![\d.])'), '');
    s = s.replaceAll('[0,∞)', '{x | x≥0}');
    s = s.replaceAll('(−∞,0]', '{x | x≤0}');
    s = s.replaceAll('→{x | x≥0}', '→{y | y≥0}');
    s = s.replaceAll('-', '−');
    return s;
  }

  List<MathProblem> generate(String levelId, int count, {String? typeId}) {
    if (levelId == HighRadicalExprBank.levelId) {
      return HighRadicalExprBank.round(
        count: count,
        typeId: typeId,
        random: _random,
      );
    }
    if (levelId == FunctionDefinitionPractice.levelId) {
      return FunctionDefinitionBank.round(
        count: count,
        typeId: typeId,
        random: _random,
      );
    }
    if (levelId == OneToOnePractice.levelId) {
      return OneToOneBank.round(count: count, typeId: typeId, random: _random);
    }
    if (levelId == CorrespondencePractice.levelId) {
      return CorrespondenceBank.round(
        count: count,
        typeId: typeId,
        random: _random,
      );
    }
    if (levelId == ConstantFunctionPractice.levelId) {
      return ConstantFunctionBank.round(
        count: count,
        typeId: typeId,
        random: _random,
      );
    }
    if (levelId == IdentityFunctionPractice.levelId) {
      return IdentityFunctionBank.round(
        count: count,
        typeId: typeId,
        random: _random,
      );
    }
    if (levelId == CompositeFunctionPractice.levelId) {
      return CompositeFunctionBank.round(
        count: count,
        typeId: typeId,
        random: _random,
      );
    }
    if (levelId == InverseFunctionPractice.levelId) {
      return InverseFunctionBank.round(
        count: count,
        typeId: typeId,
        random: _random,
      );
    }
    if (levelId == ReviewFunctionPractice.levelId) {
      return ReviewFunctionBank.round(
        count: count,
        typeId: typeId,
        random: _random,
      );
    }
    final advancedUnit = AdvancedFunctionUnits.byLevel(levelId);
    if (advancedUnit != null) {
      return advancedUnit.round(
        count: count,
        typeId: typeId,
        random: _random,
      );
    }
    _tidyMinus = rationalLevelIds.contains(levelId);
    _fnTidy = fnGeneralLevelIds.contains(levelId);
    final templateCount = <String, int>{};
    final problems = <MathProblem>[];
    final seen = <String>{};
    var lengthCueCount = 0;
    // 순차 시드로 모든 유형(case 0,1,2,…)을 고르게 순회한다.
    // (length+attempts 는 성공 시 짝/홀만 남아 일부 case 가 영구 누락됨)
    var attempts = 0;
    while (problems.length < count && attempts < count * 160) {
      attempts++;
      _rejectLast = false;
      final p = typeId == null &&
              rationalSupplementIds.contains(levelId) &&
              attempts % 4 == 0
          ? rationalSupplement(levelId, attempts ~/ 4 - 1, _random)
          : _one(levelId, attempts, typeId: typeId);
      if (p == null) continue;
      // 함수 일반: 오답이 정답과 같아지는 수(예: a=c=1)는 버린다.
      if (_rejectLast) continue;
      // 문장형 보기의 길이 차이가 정답 단서가 되지 않도록 조정한다.
      // 문장을 억지로 늘려 의미를 흐리지 않고, 길이가 크게 벌어진
      // 후보 자체를 다른 시드 문항으로 교체한다.
      if (_hasUnbalancedSentenceChoices(p)) continue;
      if (_isLengthCue(p) &&
          (lengthCueCount + 1) * 100 > (problems.length + 1) * 30) {
        continue;
      }
      final key = () {
        final q = p.question;
        final i = q.indexOf('\n1.');
        final stem = i >= 0 ? q.substring(0, i) : q;
        // 같은 발문에 보기가 다른 유리함수 고르기 문항을 한 회차에 함께 남긴다.
        if (stem.contains('유리함수인 것을') || _tidyMinus) {
          final choices = _choicesOf(p)..sort();
          return '$stem|${choices.join('|')}';
        }
        return stem;
      }();
      if (seen.contains(key)) continue;
      // 함수 일반: 수만 바꾼 같은 꼴 문항은 한 회차에 3개까지만 둔다.
      String? template;
      if (_fnTidy) {
        template = key.replaceAll(RegExp(r'[−-]?\d+'), '#');
        if ((templateCount[template] ?? 0) >= fnTemplateCap) continue;
      }
      seen.add(key);
      if (template != null) {
        templateCount[template] = (templateCount[template] ?? 0) + 1;
      }
      problems.add(p);
      if (_isLengthCue(p)) lengthCueCount++;
    }
    if (_slotBalancedLevelIds.contains(levelId)) {
      return _balanceAnswerSlots(problems);
    }
    return problems;
  }

  /// 정답 번호가 한 회차에서 한쪽으로 쏠리지 않게 맞추는 칸.
  static const _slotBalancedLevelIds = <String>{
    'H-FN-26',
    'H-FN-28',
    'H-FN-30',
    'H-FN-23-1',
    'H-FN-24-1',
    'H-FN-24-2',
    'H-FN-25-1',
    'H-FN-25-2',
    'H-FN-27-1',
    'H-FN-28-1',
    'H-FN-29-1',
    'H-FN-53',
  };

  /// 보기 수별로 정답 자리를 돌려 가며 배정한다. 정답 보기와 그 자리 보기를 맞바꾼다.
  /// 보기가 서로를 번호로 가리키거나 한 줄이 아닌 문항은 그대로 둔다.
  List<MathProblem> _balanceAnswerSlots(List<MathProblem> problems) {
    final bags = <int, List<int>>{};
    int nextSlot(int k) {
      final bag = bags.putIfAbsent(k, () => <int>[]);
      if (bag.isEmpty) {
        bag
          ..addAll(List<int>.generate(k, (i) => i))
          ..shuffle(_random);
      }
      return bag.removeLast();
    }

    return [
      for (final p in problems)
        () {
          final lines = p.question.split('\n');
          final starts = <int>[];
          for (var i = lines.length - 1; i >= 0; i--) {
            final m = RegExp(r'^(\d+)\. (.+)$').firstMatch(lines[i]);
            if (m == null) break;
            starts.add(i);
          }
          final k = starts.length;
          final answer = int.tryParse(p.answer);
          if (k < 3 || k > 5 || answer == null || answer < 1 || answer > k) {
            return p;
          }
          final first = starts.last;
          final texts = [
            for (var i = 0; i < k; i++)
              lines[first + i].replaceFirst(RegExp(r'^\d+\. '), ''),
          ];
          for (var i = 0; i < k; i++) {
            if (!lines[first + i].startsWith('${i + 1}. ') ||
                RegExp(
                  r'[1-5]번|위의 보기|위 보기|모두 옳|모두 맞|모두 틀',
                ).hasMatch(texts[i])) {
              return p;
            }
          }
          final target = nextSlot(k);
          final from = answer - 1;
          if (target != from) {
            final t = texts[from];
            texts[from] = texts[target];
            texts[target] = t;
          }
          final rebuilt = [
            ...lines.sublist(0, first),
            for (var i = 0; i < k; i++) '${i + 1}. ${texts[i]}',
          ].join('\n');
          return MathProblem(
            question: rebuilt,
            answer: '${target + 1}',
            explanation: p.explanation,
            hint: p.hint,
            intermediateSteps: p.intermediateSteps,
            symbols: p.symbols,
            horizontalLayout: p.horizontalLayout,
            answerPrefix: p.answerPrefix,
            functionExtras: p.functionExtras,
            geometryExtras: p.geometryExtras,
            animalCounter: p.animalCounter,
            fractionShading: p.fractionShading,
            isOxQuiz: p.isOxQuiz,
            blackboardPages: p.blackboardPages,
            multipleChoiceGridLayout: p.multipleChoiceGridLayout,
            practiceTypeId: p.practiceTypeId,
          );
        }(),
    ];
  }

  List<String> _choicesOf(MathProblem problem) =>
      RegExp(r'^\s*\d+\.\s*(.+)$', multiLine: true)
          .allMatches(problem.question)
          .map((match) => match.group(1)!.trim())
          .toList();

  bool _isSentenceLike(String choice) {
    return choice.length >= 12 &&
        RegExp(r'[가-힣]').hasMatch(choice) &&
        RegExp(r'\s').hasMatch(choice);
  }

  bool _isLengthCue(MathProblem problem) {
    final answer = int.tryParse(problem.answer);
    if (answer == null) return false;
    final choices = _choicesOf(problem);
    if (answer < 1 || answer > choices.length || choices.length < 4) {
      return false;
    }
    final correct = choices[answer - 1];
    if (!_isSentenceLike(correct)) return false;
    final lengths = choices.map((choice) => choice.length).toList();
    final longest = lengths.reduce(max);
    final longestCount = lengths.where((length) => length == longest).length;
    final nextLongest = lengths
        .where((length) => length != longest)
        .fold<int>(0, (a, b) => a > b ? a : b);
    // 8자 미만의 차이는 자연스러운 표현 차이로 보고 허용한다.
    return correct.length == longest &&
        longestCount == 1 &&
        correct.length - nextLongest >= 8;
  }

  bool _hasUnbalancedSentenceChoices(MathProblem problem) {
    final choices = _choicesOf(problem);
    if (choices.length < 4 || !choices.every(_isSentenceLike)) return false;
    final lengths = choices.map((choice) => choice.length).toList();
    final spread = lengths.reduce(max) - lengths.reduce(min);
    // 모든 보기가 문장형일 때는 지나치게 긴 보기를 다른 후보로 교체한다.
    // 10자 이내의 차이는 자연스러운 문장 표현을 위해 허용한다.
    return spread > 10;
  }

  MathProblem? _one(String levelId, int index, {String? typeId}) =>
      switch (levelId) {
        // 함수의 일반
        'H-FN-23' => _fnDef(index),
        'H-FN-24' => _fnInjective(index),
        'H-FN-25' => _fnBijective(index),
        'H-FN-26' => _fnConstant(index),
        'H-FN-27' => _fnIdentity(index),
        'H-FN-28' => _fnCompose(index),
        'H-FN-29' => _fnInverse(index),
        'H-FN-30' => _fnGeneralReview(index),
        // 유리
        'H-FN-01' => _ratExprDef(index),
        'H-FN-02' => _ratMulDiv(index, typeId: typeId),
        'H-FN-03' => index % 3 == 2 ? _ratGraphPick(index) : _ratFind(index),
        'H-FN-04' =>
          index.isEven ? _ratBaseKx(index ~/ 2) : _ratScaleA(index ~/ 2),
        'H-FN-05' => _ratTranslation(index),
        'H-FN-06' => index.isEven ? _ratIntercept(index) : _ratQuadrant(index),
        'H-FN-07' => _ratQuadrantCondition(index),
        'H-FN-08' => _ratOverlap(index),
        'H-FN-09' => _ratInverse(index),
        'H-FN-10' => _ratLineIntersection(index),
        'H-FN-11' => _ratComprehensive(index),
        'H-FN-49' => _ratAsymptote(index),
        'H-FN-50' => _ratLineCondition(index),
        'H-FN-51' => _ratWordProblem(index + 2),
        'H-FN-47' => _ratArith(index, typeId: typeId),
        'H-FN-48' => _ratPartial(index, typeId: typeId),
        // 무리
        'H-FN-12' => _radExprDef(index),
        'H-FN-13' => _radExprDomain(index),
        'H-FN-14' => _radBaseSqrt(index),
        'H-FN-15' => _radScaleA(index),
        'H-FN-16' => _radShiftP(index),
        'H-FN-17' => _radShiftQ(index),
        'H-FN-18' => _radStandard(index),
        'H-FN-19' => _radStartDomain(index),
        'H-FN-20' => _radEqToGraph(index),
        'H-FN-21' => _radGraphToEq(index),
        'H-FN-22' => _radReview(index),
        // 지수·로그
        'H-FN-31' => _expMeaning(index),
        'H-FN-32' => _expLaws(index),
        'H-FN-33' => _expRational(index),
        'H-FN-34' => _expFnDef(index),
        'H-FN-35' => _expFnGraph(index),
        'H-FN-36' => _expFnEq(index),
        'H-FN-37' => _logDef(index),
        'H-FN-38' => _logLaws(index),
        'H-FN-39' => _logChangeBase(index),
        'H-FN-40' => _logFnDef(index),
        'H-FN-41' => _logFnGraph(index),
        'H-FN-42' => _expLogReview(index),
        'H-FN-43' => _logEq(index),
        'H-FN-44' => _expLogIneq(index),
        'H-FN-45' => _expLogShift(index),
        'H-FN-46' => _expLogAdvancedReview(index),
        _ => null,
      };

  // ── 함수의 일반 (고1) ────────────────────────────────────

  MathProblem _fnDef(int index) {
    final a = 1 + _random.nextInt(4); // 1..4
    final b = _random.nextInt(5); // 0..4
    switch (index % 12) {
      case 0:
        return _mc(
          question: '함수 f:X→Y 에 대한 설명으로 옳은 것은?',
          correct: 'X의 각 원소에 Y의 원소가 오직 하나 대응',
          distractors: [
            'Y의 모든 원소가 X에 대응되어야 한다',
            '한 원소에 여러 함숫값이 있어도 된다',
            '정의역이 없어도 된다',
            '대응이 없으면 함수이다',
          ],
          explanation: DualPaneText.encode(
            '함수\n한 x → 한 y',
            '정의역 X의 모든 원소에 함숫값이 하나씩만 대응되어야 해.\n공역을 모두 채울 필요는 없어.',
          ),
        );
      case 1:
        return _mc(
          question: '함수 f의 정의역이란?',
          correct: '함숫값이 정해지는 x 전체의 집합',
          distractors: ['함숫값들의 집합만', '공역과 항상 같다', '치역의 다른 이름', '그래프의 교점 집합'],
          explanation: DualPaneText.encode('정의역 = x의 집합', '함숫값이 정해지는 x의 집합이야.'),
        );
      case 2:
        return _mc(
          question: '함수 y=f(x) 에서 치역이란?',
          correct: '실제로 나오는 함숫값 전체의 집합',
          distractors: [
            '함숫값을 정하는 x 전체',
            '항상 실수 전체',
            '공역과 반드시 같다',
            '정의역의 다른 이름',
          ],
          explanation: DualPaneText.encode(
            '치역 ⊂ 공역',
            '실제로 나온 함숫값의 집합이야. 공역은 정해 둔 집합이고, 치역은 그 결과야. 둘은 같을 수도 있어.',
          ),
        );
      case 3:
        final u = 2 + _random.nextInt(4);
        final v = u + 2;
        return _mc(
          question: '다음 중 함수가 아닌 대응은? (x∈{1,2})',
          correct: '1→$u, 1→$v, 2→${u + 1}',
          distractors: ['1→$u, 2→$v', '1→$u, 2→$u', '1→1, 2→$u', '1→0, 2→0'],
          lockChoices: true,
          explanation: DualPaneText.encode(
            '한 x에 두 y\n→ 함수 아님',
            '1이 $u 와 $v 둘 다로 가면 함수가 아니야.',
          ),
        );
      case 4:
        // f(x)=ax+b, domain {0,1,2}
        final y0 = b;
        final y1 = a + b;
        final y2 = 2 * a + b;
        return _mc(
          question:
              'f(x)=${a}x${b == 0
                  ? ''
                  : b > 0
                  ? '+$b'
                  : '$b'}, '
              '정의역 {0,1,2} 일 때 치역은?',
          correct: '{$y0,$y1,$y2}',
          distractors: [
            '{0,1,2}',
            '{$y0,$y1}',
            '{$y1,$y2,${y2 + a}}',
            '{${a},$b}',
          ],
          explanation:
              'f(0)=$y0, f(1)=$y1, f(2)=$y2.\n'
              '치역 = {실제로 나온 값}.',
        );
      case 5:
        return _mc(
          question: '그래프가 함수인지 판별하는 방법으로 알맞은 것은?',
          correct: 'x=5에서 y값이 두 개이면 함수가 아니다',
          distractors: [
            'x=5에서 y값이 하나이면 함수가 아니다',
            'y=5에서 x값이 두 개이면 함수가 아니다',
            '원점을 지나면 곧 그 그래프는 함수이다',
            '끊기지 않은 그래프는 언제나 함수이다',
            'x=5에서 y값이 여러 개여도 함수이다',
          ],
          explanation:
              '예를 들어 x=5에서 y값이 두 개라면 같은 x에 두 y가 대응되므로 함수가 아니야.\n'
              '각 x에는 y값이 하나씩만 대응되어야 해.',
        );
      case 6:
        return _mc(
          question: '공역과 치역에 대한 설명으로 옳은 것은?',
          correct: '치역은 공역의 부분집합이다',
          distractors: [
            '공역은 항상 치역의 부분집합',
            '둘은 항상 같다',
            '공역은 정의역과 같다',
            '치역은 정의역과 같다',
          ],
          explanation:
              '치역 ⊂ 공역이야. 공역은 정해 둔 집합이고, 치역은 실제로 나온 함숫값이야. 둘은 같을 수도 있어.',
        );
      case 8:
        final n = 3 + _random.nextInt(3);
        return _mc(
          question:
              'f: X={1,2,...,$n} → Y=ℝ(모든 실수)일 때, f(x)=${a}x의 치역의 원소 개수는?',
          correct: '$n',
          distractors: ['${n + 1}', '${n - 1}', '${a * n}', '1'],
          explanation: DualPaneText.encode(
            '치역 {$a,${2 * a},…,${a * n}}',
            '정의역의 원소가 $n개이고 일차식이라 함숫값도 $n개야.',
          ),
        );
      case 9:
        return _mc(
          question:
              '대응 {(1,$a),(2,${a + b}),(3,${2 * a + b})} 이 함수인 이유로 알맞은 것은?',
          correct: 'x가 1, 2, 3일 때 함숫값이 하나씩만 있다',
          distractors: [
            '치역이 공역과 같다',
            '함숫값이 모두 다르다',
            '정의역이 실수 전체이다',
            '그래프가 원점을 지난다',
          ],
          explanation: DualPaneText.encode(
            '한 x → 한 y',
            'x가 1, 2, 3로 서로 다르고 함숫값이 하나씩이라 함수야. 일대일인지는 따로 봐.',
          ),
        );
      case 10:
        final p = 1 + _random.nextInt(4);
        return _mc(
          question: 'f(x)=1/(x-$p) 의 정의역으로 알맞은 것은?',
          correct: 'x≠$p 인 실수',
          distractors: ['모든 실수', 'x>$p', 'x≥$p', 'x=$p'],
          explanation: DualPaneText.encode(
            '분모 ≠ 0\nx≠$p',
            '분모가 0이 되면 함숫값이 정해지지 않아.',
          ),
        );
      default:
        final x = 1 + _random.nextInt(5);
        final fx = a * x + b;
        final expr = b == 0
            ? '${a}x'
            : b > 0
            ? '${a}x+$b'
            : '${a}x$b';
        return _mc(
          question: 'f(x)=$expr 에서 f($x)의 값은?',
          correct: '$fx',
          distractors: ['${a + x + b}', '${a * x}', '${x + b}', '${a * x - b}'],
          explanation: DualPaneText.encode('대입 x=$x', 'f($x)=${a}·$x+$b=$fx.'),
        );
    }
  }

  MathProblem _fnInjective(int index) {
    final k = 2 + _random.nextInt(8); // 2..9
    final b = _random.nextInt(7) - 3;
    final bStr = b == 0
        ? ''
        : b > 0
        ? '+$b'
        : '$b';
    switch (index % 12) {
      case 0:
        return _mc(
          question: '일대일함수의 뜻으로 알맞은 것은?',
          correct: 'x가 다르면 y도 달라',
          distractors: [
            '치역과 공역이 같아',
            '모든 x가 같은 y를 골라',
            '정의역과 치역이 같아',
            '상수함수라서 같아',
          ],
          explanation: DualPaneText.encode(
            'x₁≠x₂ ⇒ f(x₁)≠f(x₂)',
            '같은 함숫값이 서로 다른 두 x에서 나오면 일대일이 아니야.',
          ),
        );
      case 1:
        return _mc(
          question: '다음 중 일대일함수인 것은? (실수 전체)',
          correct: 'f(x)=${k}x$bStr',
          distractors: ['f(x)=x²', 'f(x)=|x|', 'f(x)=$k (상수)', 'f(x)=x²-$k'],
          explanation: DualPaneText.encode(
            '기울기 $k ≠ 0',
            '일차 ${k}x$bStr 는 일대일이야. x², |x|, 상수는 아니야.',
          ),
        );
      case 2:
        return _mc(
          question: 'f(x)=x²-$k (실수 전체)가 일대일이 아닌 이유는?',
          correct: 'f($k)=f(−$k)',
          distractors: ['정의역이 없다', '함숫값이 없다', '그래프가 직선이라서', '치역이 공역과 같아서'],
          explanation: DualPaneText.encode(
            'f($k)=f(-$k)',
            '서로 다른 x가 같은 y → 일대일 아님.',
          ),
        );
      case 3:
        return _mc(
          question: '일대일 여부를 판별하는 조건으로 알맞은 것은?',
          correct: '서로 다른 x가 같은 y를 골라',
          distractors: [
            '서로 다른 x가 서로 다른 y를 골라',
            '원점을 지나는 함수라서 일대일이야',
            '이어진 함수라서 언제나 일대일이야',
            '치역이 비어 있어서 일대일이야',
            'x₁≠x₂이면 y도 달라서 일대일이야',
          ],
          explanation:
              '서로 다른 두 입력 x₁, x₂에서 같은 함숫값이 나오면 일대일이 아니야. '
              '즉 x₁≠x₂인데 f(x₁)=f(x₂)인 경우를 찾아.',
        );
      case 4:
        final v = k + b.abs();
        return _mc(
          question:
              'f: X={1,2,3} → Y=ℝ(모든 실수)일 때, '
              'f(1)=$v, f(2)=${v + 1}, f(3)=$v이면?',
          correct: '함수 O, 일대일 X',
          distractors: ['함수 O, 일대일 O', '함수 X, 대응도 X', '항등함수라서 O', '상수함수라서 O'],
          explanation: DualPaneText.encode(
            'f(1)=f(3)=$v',
            '1≠3인데 함숫값이 같아 일대일이 아니야. 각 x에 값은 하나라 함수야.',
          ),
        );
      case 5:
        return _mc(
          question: 'f(x)=|x|-$k (실수 전체)에 대해 옳은 것은?',
          correct: '함수 O, 일대일 X',
          distractors: ['함수 O, 일대일 O', '함수 X, 대응도 X', '일대일대응이라서 O', '항등함수라서 O'],
          explanation: DualPaneText.encode(
            'f($k)=f(-$k)',
            '|x| 는 양·음에서 같은 값을 줘.',
          ),
        );
      case 6:
        return _mc(
          question: 'f(x₁)=f(x₂) 이면 항상 x₁=x₂ 일 때 f는?',
          correct: '일대일함수이다',
          distractors: ['상수함수이다', '함수가 아니다', '치역이 한 점', '치역이 반드시 공역과 같다'],
          explanation: '일대일의 동치 조건: f(x₁)=f(x₂) ⇒ x₁=x₂.',
        );
      case 10:
        return _mc(
          question: '다음 중 일대일함수의 그래프는?',
          correct: 'y=2x+1',
          distractors: ['y=x²', 'y=|x|', 'y=3'],
          explanation:
              'y=2x+1은 기울기가 0이 아닌 일차함수라서 수평선과 한 번만 만나. '
              '따라서 일대일함수야.',
          optionCount: 4,
        );
      case 11:
        return _mc(
          question: '다음 함수모형 중 일대일함수 모형은?',
          correct: '1↦a, 2↦b, 3↦c',
          distractors: ['1↦a, 2↦a, 3↦c', '1↦b, 2↦b, 3↦b', '1↦a, 2↦b'],
          explanation: '일대일함수 모형에서는 서로 다른 X의 원소가 서로 다른 Y의 원소를 골라야 해.',
          optionCount: 4,
        );
      default:
        return _mc(
          question: '다음 중 일대일이 아닌 것은? (실수 전체)',
          correct: 'f(x)=x²-$k',
          distractors: [
            'f(x)=${k}x$bStr',
            'f(x)=-x+$k',
            'f(x)=x',
            'f(x)=${k}x-1',
          ],
          explanation: DualPaneText.encode(
            '이차 x²-$k',
            '기울기≠0 일차·항등은 일대일, 이차는 아니야.',
          ),
        );
    }
  }

  MathProblem _fnBijective(int index) {
    final m = 2 + _random.nextInt(8);
    switch (index % 10) {
      case 0:
        return _mc(
          question: '일대일대응의 뜻으로 옳은 것은?',
          correct: '일대일이고 치역이 공역과 같다',
          distractors: [
            '일대일이면 그것으로 충분하다',
            '상수함수이면 일대일대응이다',
            '정의역의 원소가 하나이면 된다',
            '함숫값이 언제나 0이면 충분하다',
          ],
          explanation:
              '일대일대응은 일대일이고 치역이 공역과 같아.\n'
              '공역의 각 원소가 어떤 x의 함숫값이야.',
        );
      case 1:
        return _mc(
          question: '치역이 공역과 같다는 말의 뜻으로 알맞은 것은?',
          correct: '공역의 원소가 모두 함숫값으로 나온다',
          distractors: [
            'x가 다르면 함숫값도 서로 다르다',
            '함숫값이 언제나 하나의 상수이다',
            '정의역의 원소가 오직 하나이다',
            '그래프가 언제나 직선으로 그려진다',
          ],
          explanation:
              '공역의 어떤 원소 y에 대해서도 f(x)=y인 x가 있어.\n'
              '이때 치역과 공역이 같아.',
        );
      case 2:
        return _mc(
          question: 'f:ℝ→ℝ, f(x)=${m}x+1 은?',
          correct: '일대일대응이다',
          distractors: ['일대일이지만 치역이 공역과 같지 않다', '상수함수이다', '함수가 아니다', '치역이 {0}'],
          explanation: '기울기≠0 일차: 실수→실수 일대일대응.',
        );
      case 3:
        return _mc(
          question: 'f:ℝ→ℝ, f(x)=x²-$m 이 일대일대응이 아닌 이유는?',
          correct: '일대일도 아니고 치역도 ℝ 전체가 아님',
          distractors: ['함수가 아니라서', '정의역이 없어서', '항상 일대일대응이다', '함숫값이 없어서'],
          explanation:
              'f(2)=f(−2)=${4 - m}이야. '
              '치역은 [−$m, ∞)라서 실수 전체가 아니야. '
              '서로 다른 x의 함숫값이 같아 일대일도 아니야.',
        );
      case 4:
        return _mc(
          question:
              'f: X={1,2,3} → Y={$m,${m + 1}}일 때, '
              'f(1)=$m, f(2)=${m + 1}, f(3)=$m이면?',
          correct: '공역은 다 채우지만 일대일함수는 아니다',
          distractors: [
            '세 쌍의 대응은 일대일대응이다',
            '1과 2와 3의 대응은 함수가 아니다',
            '치역이 공역의 일부만 나온 대응이다',
            'f(x)=x인 항등함수로 볼 수 있다',
          ],
          explanation: DualPaneText.encode(
            'f(1)=f(3)=$m',
            'f(1)=f(3)=$m이라 일대일이 아니야. '
                '공역 {$m, ${m + 1}}의 두 값이 모두 함숫값이라 치역과 공역이 같아.',
          ),
        );
      case 5:
        return _mc(
          question: '일대일대응이면 반드시 성립하는 것은?',
          correct: '역함수 f⁻¹ 가 존재한다',
          distractors: ['상수함수이다', '치역이 한 점', '정의역이 비어 있다', 'f(x)=0 뿐이다'],
          explanation: '일대일대응 ↔ 역함수 존재(고1).',
        );
      case 6:
        return _mc(
          question: '집합 X={1,2}, Y={a,b} 에서 일대일대응의 개수는?',
          correct: '2',
          distractors: ['1', '4', '0', '3'],
          explanation: '1→a,2→b 또는 1→b,2→a. (2!=2)',
        );
      case 7:
        return _mc(
          question: 'f:ℝ→[$m,∞), f(x)=x²+$m 에 대해 옳은 것은?',
          correct: '치역은 공역과 같지만 일대일은 아니다',
          distractors: [
            '이 함수는 일대일대응이다',
            '치역도 일대일도 모두 성립하지 않는다',
            '이 대응은 함수가 아니다',
            '치역이 공역보다 더 큰 집합이다',
          ],
          explanation: DualPaneText.encode(
            '치역 [$m,∞)',
            '치역이 [$m, ∞)로 공역과 같아. f(1)=f(−1)이라 일대일은 아니야.',
          ),
        );
      case 8:
        return _mc(
          question: 'f(x)=${m}x-1 (실수→실수)의 역함수는?',
          correct: 'f⁻¹(x)=(x+1)/$m',
          distractors: [
            'f⁻¹(x)=${m}x+1',
            'f⁻¹(x)=x/$m',
            'f⁻¹(x)=$m(x+1)',
            '역함수 없음',
          ],
          explanation: 'y=${m}x-1 → x=(y+1)/$m.',
        );
      default:
        return _mc(
          question: '일대일함수이지만 일대일대응이 아닐 수 있는 경우는?',
          correct: '치역이 공역보다 작을 때',
          distractors: ['치역이 공역과 같을 때', '상수함수일 때', '함수가 아닐 때', '정의역이 비었을 때'],
          explanation:
              '일대일이고 치역이 공역과 같아야 일대일대응이야. '
              '치역이 공역보다 작으면 일대일대응이 아니야. '
              '치역 ⊂ 공역은 두 집합이 같을 때도 성립해.',
        );
    }
  }

  MathProblem _fnConstant(int index) {
    final c = 1 + _random.nextInt(6); // 1..6
    final x = _random.nextInt(9) - 2; // -2..6
    final r = index % 16;
    if (r >= 10) return _fnConstantExtra(r - 10);
    switch (r) {
      case 0:
        return _mc(
          question: '상수함수의 뜻으로 옳은 것은?',
          correct: '모든 x에 대해 f(x)가 같은 상수 c',
          distractors: ['f(x)=x', '일대일함수이다', '치역이 공역과 같다(항상)', '정의역이 한 점만 가능'],
          explanation: 'f(x)=c. 그래프는 가로 직선 y=c.',
        );
      case 1:
        return _mc(
          question: '다음 중 상수함수는?',
          correct: 'f(x)=$c',
          distractors: ['f(x)=x', 'f(x)=${c}x+1', 'f(x)=x²', 'f(x)=|x|'],
          explanation: 'x에 관계없이 $c.',
        );
      case 2:
        return _mc(
          question: 'f(x)=$c (실수 전체)의 치역은?',
          correct: '{$c}',
          distractors: ['ℝ', '{0}', '∅', '{x}'],
          explanation: '함숫값이 항상 $c → 치역 {$c}.',
        );
      case 3:
        return _mc(
          question: '상수함수 f(x)=c (정의역에 원소 2개 이상)에 대해 옳은 것은?',
          correct: '일대일함수가 아니다',
          distractors: [
            '서로 다른 x의 값이 다르다',
            '치역이 공역과 항상 같다',
            '함수가 아니다',
            '정의역이 한 점뿐이다',
          ],
          explanation: '서로 다른 x가 같은 c → 일대일 아님.',
        );
      case 4:
        return _mc(
          question: '상수함수 y=$c 의 그래프 모양은?',
          correct: 'x축에 평행한 직선',
          distractors: ['y축에 평행한 직선', '원점을 지나는 직선', '포물선'],
          explanation: 'x가 달라도 y값이 ${_ro('$c')} 같으므로 x축에 평행한 가로 직선이야.',
          optionCount: 4,
        );
      case 5:
        return _mc(
          question: 'f(x)=$c 에서 f($x)의 값은?',
          correct: '$c',
          distractors: ['$x', '${c + x}', '${c * x}', '0'],
          explanation: '상수함수이므로 어떤 x든 f(x)=$c.',
        );
      case 6:
        return _mc(
          question: '다음 중 상수함수의 그래프 모양을 골라.',
          correct: 'x축에 평행한 직선',
          distractors: ['y축에 평행한 직선', '원', '위로 열린 포물선'],
          explanation: '상수함수는 모든 x에서 같은 y값을 가지므로 가로 직선으로 나타나.',
          optionCount: 4,
        );
      case 7:
        return _mc(
          question:
              '다음 함수모형 중 상수함수 모형을 골라.\n'
              '각 화살표는 X의 원소가 Y의 원소를 고른다는 뜻이야.',
          correct: '1↦b, 2↦b, 3↦b',
          distractors: ['1↦a, 2↦b, 3↦c', '1↦a, 2↦a, 3↦c', '1↦a, 2↦b'],
          explanation: '상수함수 모형에서는 정의역의 모든 원소가 공역의 같은 원소 b를 골라.',
          optionCount: 4,
        );
      case 8:
        return _mc(
          question: 'f:ℝ→ℝ, f(x)=$c 에 대해 옳은 것은?',
          correct: '함수이지만 일대일대응이 아니다',
          distractors: ['일대일대응이다', '함수가 아니다', '치역이 ℝ', '치역이 ∅'],
          explanation: '함수 O, 치역 {$c}≠ℝ, 일대일 X.',
        );
      default:
        return _mc(
          question: 'f:ℝ→ℝ, f(x)=$c 의 치역과 공역의 관계로 옳은 것은?',
          correct: '치역은 {$c}이고 공역의 일부이다',
          distractors: ['치역과 공역이 모두 ℝ이다', '치역은 ∅이다', '치역은 {x}이다'],
          explanation: '모든 x에서 c만 나오므로 치역은 {$c}이고 공역 ℝ 전체를 채우지 못해.',
          optionCount: 4,
        );
    }
  }

  MathProblem _fnIdentity(int index) {
    final t = 1 + _random.nextInt(8);
    final c = 2 + _random.nextInt(4);
    final r = index % 23;
    if (r >= 13) return _fnIdentityExtra(r - 13);
    switch (r) {
      case 0:
        return _mc(
          question: '항등함수의 뜻으로 옳은 것은?',
          correct: '모든 x에 대해 f(x)=x',
          distractors: ['f(x)=c (상수)', 'f(x)=0', 'f(x)=x²', 'f(x)=|x|'],
          explanation: '넣은 x가 그대로 함숫값이 돼. f(x)=x.',
        );
      case 1:
        return _mc(
          question: '다음 중 항등함수는?',
          correct: 'f(x)=x',
          distractors: ['f(x)=1', 'f(x)=${c}x', 'f(x)=-x', 'f(x)=x+1'],
          explanation: 'f(x)=x 만 항등.',
        );
      case 2:
        return _mc(
          question: '항등함수 f(x)=x 에서 f($t)=$t 이다. 이 함수는?',
          correct: '일대일대응이다',
          distractors: ['상수함수이다', '일대일이 아니다', '치역이 {0}', '함수가 아니다'],
          explanation: 'f(x)=x 는 일대일대응 · 자기 자신이 역함수.',
        );
      case 3:
        return _mc(
          question: '항등함수의 그래프는?',
          correct: '직선 y=x (원점을 지나는 기울기 1)',
          distractors: ['가로 직선 y=1', '세로 직선 x=0', '포물선 y=x²', '원 x²+y²=1'],
          lockChoices: true,
          explanation: 'y=x.',
        );
      case 4:
        return _mc(
          question: '상수함수와 항등함수를 비교한 것으로 옳은 것은?',
          correct: '상수는 f(x)=c, 항등은 f(x)=x',
          distractors: ['둘 다 f(x)=x', '둘 다 f(x)=c', '상수만 일대일대응', '항등은 함수가 아님'],
          explanation: '상수 ≠ 항등. 항등만 (실수에서) 일대일대응.',
        );
      case 5:
        return _mc(
          question: '항등함수 f(x)=x 에서 f($t)의 값은?',
          correct: '$t',
          distractors: ['0', '1', '${t + 1}', '${-t}'],
          explanation: 'f($t)=$t.',
        );
      case 6:
        return _mc(
          question: '항등함수의 역함수는?',
          correct: '자기 자신 (f⁻¹(x)=x)',
          distractors: ['없다', 'f⁻¹(x)=0', 'f⁻¹(x)=-x', 'f⁻¹(x)=1/x'],
          explanation: 'f(x)=x 의 역함수도 f⁻¹(x)=x.',
        );
      case 7:
        return _mc(
          question: '다음 중 항등함수가 아닌 것은?',
          correct: 'f(x)=x+$c',
          distractors: ['f(x)=x', 'g(t)=t', 'h(u)=u', 'k(s)=s'],
          lockChoices: true,
          explanation: 'f(x)=x+$c 는 평행이동, 항등 아님.',
        );
      case 8:
        final sum = t + c;
        return _mc(
          question: 'f(x)=x+$c 에서 f($t)의 값은?',
          correct: '$sum',
          distractors: ['$t', '${t + 1}', '$c', '${sum + 1}'],
          explanation: DualPaneText.encode(
            '대입',
            'f($t)=$t+$c=$sum 이야. f(x)=x+$c 는 항등함수가 아니야.',
          ),
        );
      case 9:
        return _mc(
          question: 'g(x)=${c}x 에 대한 설명으로 옳은 것은?',
          correct: 'g(x)=x가 아니라서 항등이 아니다',
          distractors: [
            '실수 전체에서 g(x)=x인 항등함수이다',
            '상수함수이므로 항등함수이다',
            '역함수가 없어서 함수가 아니다',
            '정의역이 없어서 함수가 아니다',
          ],
          explanation: DualPaneText.encode(
            '항등함수는 f(x)=x',
            'g(x)=${c}x 는 함숫값이 x의 $c배야. 항등함수는 f(x)=x 뿐이야.',
          ),
        );
      case 10:
        final other = t + 1;
        final total = t + other;
        return _mc(
          question: '항등함수 f(x)=x 에서 f($t)+f($other)의 값은?',
          correct: '$total',
          distractors: ['$t', '$other', '${total + 1}', '0'],
          explanation: DualPaneText.encode(
            'f(x)=x',
            'f($t)=$t, f($other)=$other 이므로 합은 $total 이야.',
          ),
        );
      case 11:
        return _mc(
          question: '다음 중 항등함수의 그래프는?',
          correct: 'y=x',
          distractors: ['y=1', 'y=2x', 'y=x+1'],
          explanation: '항등함수는 모든 x에서 f(x)=x이므로 그래프는 y=x야.',
          optionCount: 4,
        );
      case 12:
        return _mc(
          question: '다음 함수모형 중 항등함수 모형은?',
          correct: '1↦1, 2↦2, 3↦3',
          distractors: ['1↦2, 2↦1, 3↦3', '1↦1, 2↦1, 3↦3', '1↦1, 2↦2'],
          explanation: '항등함수 모형에서는 X의 각 원소가 자기 자신과 같은 Y의 원소를 골라.',
          optionCount: 4,
        );
    }
    throw StateError('H-FN-27');
  }

  MathProblem _fnCompose(int index) {
    final a = 1 + _random.nextInt(3); // 1..3
    final b = 1 + _random.nextInt(4); // 1..4
    final c = 1 + _random.nextInt(3); // 1..3
    final x0 = 1 + _random.nextInt(4); // 1..4
    final r = index % 14;
    if (r >= 8) return _fnComposeExtra(r - 8);
    switch (r) {
      case 0:
        return _mc(
          question: '합성함수 (f∘g)(x) 의 뜻으로 옳은 것은?',
          correct: 'f(g(x)) — 먼저 g, 그다음 f',
          distractors: [
            'g(f(x)) 와 항상 같다',
            'f(x)·g(x)',
            'f(x)+g(x)',
            'f⁻¹(g(x))',
          ],
          explanation:
              '【합성함수】\n'
              '(f∘g)(x) = f(g(x))\n'
              '오른쪽(안쪽) 함수를 먼저 적용해.',
        );
      case 1:
        return _mc(
          question: '(f∘g)(x) 와 (g∘f)(x) 에 대해 옳은 것은?',
          correct: '일반적으로 서로 다를 수 있다',
          distractors: ['항상 같다', '항상 상수', '둘 다 정의되지 않는다', '항상 항등함수'],
          explanation: '합성은 교환법칙이 성립하지 않는 것이 일반적이야.',
        );
      case 2:
        // f(x)=ax+b, g(x)=cx → (f∘g)(x)=a(cx)+b = acx+b
        final ac = a * c;
        return _mc(
          question: 'f(x)=${a}x+$b, g(x)=${c}x 일 때 (f∘g)(x)는?',
          correct: '${ac}x+$b',
          distractors: ['${ac}x', '${a}x+$b', '${c}x+$b', '${a + c}x+$b'],
          explanation:
              '(f∘g)(x)=f(g(x))=f(${c}x)\n'
              '=${a}(${c}x)+$b=${ac}x+$b.',
        );
      case 3:
        // (g∘f)(x)=c(ax+b)=acx+cb
        final ac = a * c;
        final cb = c * b;
        return _mc(
          question: 'f(x)=${a}x+$b, g(x)=${c}x 일 때 (g∘f)(x)는?',
          correct: '${ac}x+$cb',
          distractors: ['${ac}x+$b', '${a}x+$cb', '${c}x+$b', '${ac}x'],
          explanation:
              '(g∘f)(x)=g(f(x))=g(${a}x+$b)\n'
              '=${c}(${a}x+$b)=${ac}x+$cb.',
        );
      case 4:
        // numerical: f(x)=x+a, g(x)=bx, (f∘g)(x0)
        final val = b * x0 + a;
        return _mc(
          question: 'f(x)=x+$a, g(x)=${b}x 일 때 (f∘g)($x0)의 값은?',
          correct: '$val',
          distractors: [
            '${b * x0}',
            '${x0 + a}',
            '${b * (x0 + a)}',
            '${a * x0 + b}',
          ],
          explanation:
              'g($x0)=${b}·$x0=${b * x0}\n'
              'f(${b * x0})=${b * x0}+$a=$val.',
        );
      case 5:
        return _mc(
          question: 'f(x)=2x, g(x)=x+3 일 때 (f∘g)(x)는?',
          correct: '2x+6',
          distractors: ['2x+3', '2x+1', 'x+6', '2(x+3)+1'],
          explanation: 'f(g(x))=f(x+3)=2(x+3)=2x+6.',
        );
      case 6:
        return _mc(
          question: '합성 (f∘g) 이 정의되려면 필요한 조건은?',
          correct: 'g의 치역이 f의 정의역에 포함되어야 한다',
          distractors: [
            'f와 g가 같아야 한다',
            '둘 다 상수함수여야 한다',
            'f가 역함수를 가져야 한다',
            '정의역이 비어 있어야 한다',
          ],
          explanation:
              'g(x)가 f에 들어갈 수 있어야 해.\n'
              'g의 치역이 f의 정의역에 포함되면 돼.',
        );
      default:
        return _mc(
          question: 'f(x)=x+1, g(x)=2x 일 때 (g∘f)(3)의 값은?',
          correct: '8',
          distractors: ['7', '6', '4', '9'],
          explanation:
              'f(3)=4, g(4)=8.\n'
              '(또는 g(f(3))=2·4=8)',
        );
    }
  }

  MathProblem _fnInverse(int index) {
    final a = 2 + _random.nextInt(3); // 2..4
    final b = 1 + _random.nextInt(5); // 1..5
    final r = index % 23;
    if (r >= 13) return _fnInverseExtra(r - 13);
    switch (r) {
      case 0:
        return _mc(
          question: '역함수 f⁻¹ 가 존재하기 위한 조건으로 알맞은 것은?',
          correct: 'f가 일대일대응일 때',
          distractors: [
            'f가 상수함수일 때',
            'f가 이차함수일 때(실수 전체)',
            '정의역이 비었을 때',
            '치역이 한 점일 때',
          ],
          explanation:
              '【역함수】\n'
              '일대일대응이면 역함수가 존재해.\n'
              'f(a)=b ⇔ f⁻¹(b)=a.',
        );
      case 1:
        return _mc(
          question: 'f(x)=${a}x+$b 의 역함수는? (실수→실수)',
          correct: 'f⁻¹(x)=(x-$b)/$a',
          distractors: [
            'f⁻¹(x)=${a}x-$b',
            'f⁻¹(x)=$a(x-$b)',
            'f⁻¹(x)=(x+$b)/$a',
            'f⁻¹(x)=x/$a+$b',
          ],
          explanation:
              'y=${a}x+$b → ${a}x=y-$b\n'
              '→ f⁻¹(x)=(x-$b)/$a.',
        );
      case 2:
        return _mc(
          question: 'f(x)=2x-1 일 때 f⁻¹(5)의 값은?',
          correct: '3',
          distractors: ['2', '4', '9', '1'],
          explanation:
              'f⁻¹(5)=x ⇔ f(x)=5\n'
              '2x-1=5 → x=3.',
        );
      case 3:
        return _mc(
          question:
              '오른쪽 그래프는 점 (1, 2)에서 시작해 점 (2, 3)을 지나는 '
              'y=f(x)의 그래프야. y=f⁻¹(x)의 그래프에 대한 설명으로 옳은 것은?',
          correct: '점 (2, 1)에서 시작해 점 (3, 2)을 지난다',
          distractors: [
            '점 (1, 2)에서 시작해 점 (2, 3)을 지난다',
            '점 (−1, 2)에서 시작해 점 (−2, 3)을 지난다',
            '점 (2, −1)에서 시작해 점 (3, −2)을 지난다',
            '원래 그래프와 원점 대칭이다',
          ],
          explanation:
              '역함수의 그래프는 y=x에 대칭이야. 점의 좌표를 서로 바꾸면 '
              '(1,2)는 (2,1), (2,3)은 (3,2)가 돼.',
          graph: GeometryDiagramExtras(
            kind: GeometryDiagramKind.rationalLimitGraph,
            role: GeometryDiagramRole.essential,
            labels: const ['', 'teach'],
            markedSides: ['sqrt', '1', '1', '2', '1', '2', '3'],
          ),
        );
      case 4:
        return _mc(
          question: 'f와 f⁻¹ 에 대해 항상 성립하는 것은?',
          correct: '(f∘f⁻¹)(x)=x, (f⁻¹∘f)(x)=x (정의되는 범위에서)',
          distractors: [
            'f(x)·f⁻¹(x)=1',
            'f(x)+f⁻¹(x)=0',
            'f=f⁻¹ 항상',
            'f⁻¹ 는 상수',
          ],
          explanation: '서로 합성하면 항등함수(정의 범위 안).',
        );
      case 5:
        return _mc(
          question: '다음 중 실수 전체에서 역함수가 존재하는 것은?',
          correct: 'f(x)=${a}x-$b',
          distractors: ['f(x)=x²', 'f(x)=|x|', 'f(x)=$b (상수)', 'f(x)=x²+$a'],
          explanation: '기울기≠0 일차는 일대일대응. 이차·절댓값·상수는 아님.',
        );
      case 6:
        return _mc(
          question: '(f∘g)⁻¹ 에 대해 옳은 것은? (둘 다 일대일대응일 때)',
          correct: '(f∘g)⁻¹ = g⁻¹∘f⁻¹',
          distractors: [
            '(f∘g)⁻¹ = f⁻¹∘g⁻¹',
            '(f∘g)⁻¹ = f∘g',
            '(f∘g)⁻¹ = g∘f',
            '역함수가 없다',
          ],
          explanation: '합성의 역은 순서 반전: g⁻¹∘f⁻¹.',
        );
      case 7:
        return _mc(
          question: 'f(x)=x² (x∈ℝ) 에 역함수가 없는 이유로 알맞은 것은?',
          correct: '일대일이 아니므로 (정의역을 제한하면 가능)',
          distractors: ['연속이 아니라서', '치역이 없어서', '항상 역함수가 있다', '다항이라서'],
          explanation:
              '【정의역 제한】\n'
              '실수 전체에서는 f(2)=f(−2).\n'
              '예: 정의역을 x≥0 으로 두면 일대일대응\n'
              'f:[0,∞)→[0,∞), f⁻¹(x)=√x.',
        );
      case 8:
        return _mc(
          question: 'f(x)=x², 정의역 x≥0, 공역 y≥0 일 때 역함수는?',
          correct: 'f⁻¹(x)=√x  (x≥0)',
          distractors: ['f⁻¹(x)=x²', 'f⁻¹(x)=−√x', '역함수 없음', 'f⁻¹(x)=1/x'],
          explanation:
              '정의역 제한으로 일대일대응.\n'
              'y=x² (x≥0) → x=√y → f⁻¹(x)=√x.',
        );
      case 9:
        return _mc(
          question: 'f(x)=3x+2 의 역함수 f⁻¹(x)는?',
          correct: '(x-2)/3',
          distractors: ['3x-2', '(x+2)/3', 'x/3+2', '3(x-2)'],
          explanation:
              'y=3x+2 → x=(y-2)/3\n'
              '→ f⁻¹(x)=(x-2)/3.',
        );
      case 10:
        return _mc(
          question: 'f(x)=${a}x-$b 의 역함수는? (실수→실수)',
          correct: 'f⁻¹(x)=(x+$b)/$a',
          distractors: [
            'f⁻¹(x)=${a}x+$b',
            'f⁻¹(x)=(x-$b)/$a',
            'f⁻¹(x)=$a(x+$b)',
            'f⁻¹(x)=x/$a-$b',
          ],
          explanation: DualPaneText.encode(
            'y=${a}x-$b',
            'y=${a}x-$b 에서 ${a}x=y+$b 이므로 f⁻¹(x)=(x+$b)/$a 이야.',
          ),
        );
      case 11:
        final x0 = 1 + _random.nextInt(5);
        final y0 = a * x0 + b;
        return _mc(
          question: 'f(x)=${a}x+$b 일 때 f⁻¹($y0)의 값은?',
          correct: '$x0',
          distractors: ['$y0', '${x0 + 1}', '${y0 - 1}', '${a + b}'],
          explanation: DualPaneText.encode(
            'f($x0)=$y0',
            '$a·$x0+$b=$y0 이므로 f⁻¹($y0)=$x0 이야.',
          ),
        );
      case 12:
        return _mc(
          question: 'f(x)=x-$b 의 역함수 f⁻¹(x)는?',
          correct: 'x+$b',
          distractors: ['x-$b', '-x+$b', 'x/$b', '${b}x-1'],
          explanation: DualPaneText.encode(
            'y=x-$b',
            'y=x-$b 에서 x=y+$b 이므로 f⁻¹(x)=x+$b 이야.',
          ),
        );
    }
    throw StateError('H-FN-29');
  }

  MathProblem _fnGeneralReview(int index) {
    final t = index % 9;
    final variant = (index ~/ 9) % 3;
    if (t == 0) {
      final u = 2 + _random.nextInt(4);
      final v = u + 2;
      return _mc(
        question: '다음 중 함수가 아닌 대응은? (x∈{1,2})',
        correct: '1→$u, 1→$v, 2→${u + 1}',
        distractors: ['1→$u, 2→$v', '1→$u, 2→$u', '1→$v, 2→$u', '1→1, 2→$u'],
        lockChoices: true,
        explanation: '1이 서로 다른 두 값을 골라서 함수 조건을 어겨. 나머지는 x마다 값이 하나씩이야.',
      );
    }
    if (t == 1) {
      final yCount = 5 + variant;
      final answer = yCount * (yCount - 1) * (yCount - 2);
      return _mc(
        question: '|X|=3, |Y|=$yCount일 때 X에서 Y로의 일대일함수의 개수는?',
        correct: '$answer',
        distractors: [
          '${yCount * yCount * yCount}',
          '${yCount * (yCount - 1)}',
          '${yCount + 3}',
          '${answer + 5}',
        ],
        explanation:
            '첫 x는 $yCount가지, 다음 x는 ${yCount - 1}가지, 마지막 x는 ${yCount - 2}가지라서 $yCount·${yCount - 1}·${yCount - 2}=$answer야.',
      );
    }
    if (t == 2) {
      return _mc(
        question:
            '표 ${variant + 1}: f(1)=2, f(2)=3, f(3)=1이고 g(1)=3, g(2)=1, g(3)=2일 때 (g∘f)(1)+f⁻¹(3)은?',
        correct: '3',
        distractors: ['1', '2', '4', '5'],
        explanation: 'f(1)=2라서 g(f(1))=g(2)=1이고, f⁻¹(3)=2야. 따라서 1+2=3이야.',
      );
    }
    if (t == 3) {
      return _mc(
        question: 'f(x)=${2 + variant}x+1, g(x)=x−3일 때 (g∘f)⁻¹(x)는?',
        correct: '(x+2)/${2 + variant}',
        distractors: [
          '(x−2)/${2 + variant}',
          '${2 + variant}x+2',
          'x/${2 + variant}−2',
          '(x+3)/${2 + variant}',
        ],
        explanation:
            'g(f(x))=${2 + variant}x−2야. y=${2 + variant}x−2에서 x=(y+2)/${2 + variant}로 풀면 돼.',
      );
    }
    if (t == 4) {
      return _mc(
        question: 'f(x)=ax+2이고 f⁻¹(${8 + 3 * variant})=3일 때 a의 값은?',
        correct: '${2 + variant}',
        distractors: [
          '${1 + variant}',
          '${3 + variant}',
          '${4 + variant}',
          '${5 + variant}',
        ],
        explanation:
            'f⁻¹(${8 + 3 * variant})=3이면 f(3)=${8 + 3 * variant}이야. 3a+2=${8 + 3 * variant}를 풀면 a=${2 + variant}를 얻어.',
      );
    }
    if (t == 5) {
      return _mc(
        question: 'f(x)=ax+1이 f(0)=1, f(2)=${7 + 2 * variant}을 만족할 때 a의 값은?',
        correct: '${3 + variant}',
        distractors: [
          '${1 + variant}',
          '${2 + variant}',
          '${4 + variant}',
          '${5 + variant}',
        ],
        explanation:
            'f(2)=2a+1=${7 + 2 * variant}이므로 2a=${6 + 2 * variant}, a=${3 + variant}이야.',
      );
    }
    if (t == 6) {
      return _mc(
        question:
            'f(x)=${2 + variant}x−${(1 + variant) * (4 + 2 * variant)}의 그래프와 역함수 그래프가 만나는 점의 x좌표는?',
        correct: '${4 + 2 * variant}',
        distractors: [
          '−${4 + 2 * variant}',
          '${2 + variant}',
          '0',
          '${6 + 2 * variant}',
        ],
        explanation:
            '이 증가하는 일차함수와 역함수의 교점은 y=x 위에 있어. ${2 + variant}x−${(1 + variant) * (4 + 2 * variant)}=x에서 ${1 + variant}x=${(1 + variant) * (4 + 2 * variant)}이므로 x=${4 + 2 * variant}야.',
      );
    }
    if (t == 7) {
      return _mc(
        question: '정가에서 1,000원을 빼고 남은 금액의 절반을 냈더니 ${4 + variant}000원이었어. 정가는?',
        correct: '${9 + 2 * variant},000원',
        distractors: [
          '${7 + 2 * variant},000원',
          '${8 + 2 * variant},000원',
          '${10 + 2 * variant},000원',
          '${12 + 2 * variant},000원',
        ],
        explanation:
            '정가를 x라 하면 (x−1,000)/2=${4 + variant}000이야. x−1,000=${8 + 2 * variant}000이라서 x=${9 + 2 * variant},000원이야.',
      );
    }
    if (t == 8) {
      return _mc(
        question: '다음 중 옳지 않은 설명은? (각 함수의 정의역에는 서로 다른 원소가 둘 이상 있다.)',
        correct: '실수 전체의 x²+${variant}에는 역함수가 있어',
        distractors: [
          '일대일대응이면 역함수가 있어',
          '상수함수는 일대일이 아니야',
          '합성에는 치역 조건이 필요해',
          '항등함수는 일대일대응이야',
        ],
        lockChoices: true,
        explanation:
            '실수 전체의 x²+${variant}은 f(1)=f(−1)이라 일대일이 아니야. '
            '그래서 실수 전체에서는 역함수가 없어.',
      );
    }
    return _fnInverse(index + 3);
  }

  // ── 함수 일반: 개념 보강 문항 (수만 바뀌는 꼴은 회차당 3개까지) ──

  MathProblem _fnConstantExtra(int k) {
    final c = 2 + _random.nextInt(5); // 2..6
    final d = 1 + _random.nextInt(5);
    switch (k % 6) {
      case 0:
        return _mc(
          question: 'f(x)=$c, g(x)=2x+1일 때 (g∘f)(3)의 값은?',
          correct: '${2 * c + 1}',
          distractors: ['$c', '${2 * c}', '${c + 1}', '${3 * c + 1}'],
          explanation:
              'f(3)=$c이고 g($c)=2·$c+1=${2 * c + 1}이야. '
              '상수함수와 합성해도 이렇게 계산하면 돼.',
        );
      case 1:
        return _mc(
          question: 'f(x)=ax+b가 상수함수가 되기 위한 조건은?',
          correct: 'a=0',
          distractors: ['b=0', 'a=1', 'a=b', 'a=1, b=0'],
          explanation: 'x에 따라 값이 바뀌지 않아야 하므로 x의 계수 a가 0이어야 해.',
        );
      case 2:
        return _mc(
          question: 'f(x)=(a−$c)x+$d${_jo(d, '이', '가')} 상수함수일 때 a의 값은?',
          correct: '$c',
          distractors: ['${-c}', '$d', '${c + d}', '0'],
          explanation: 'x의 계수가 0이어야 하므로 a−$c=0, 곧 a=$c이야.',
        );
      case 3:
        return _mc(
          question: 'X={1,2,3}에서 Y={4,5}로의 상수가 아닌 함수의 개수는?',
          correct: '6',
          distractors: ['2', '3', '4', '8'],
          explanation: '전체 함수는 2³=8개야. 그중 상수함수 2개를 빼면 8−2=6개야.',
        );
      case 4:
        return _mc(
          question: '정액 요금 함수 f(x)=${c * 1000}원에서 이용 횟수 x가 3일 때 f(3)의 값은?',
          correct: '${c * 1000}원',
          distractors: [
            '${c * 3000}원',
            '${(c + 1) * 1000}원',
            '${c * 1000 + 3000}원',
            '0원',
          ],
          explanation:
              '정액 요금은 이용 횟수와 관계없이 ${c * 1000}원이야. 그래서 f(3)=${c * 1000}원이야.',
        );
      default:
        final p = 2 + _random.nextInt(5);
        return _mc(
          question: 'f(x)=x²−${2 * p}x+$d의 정의역을 정해 상수함수로 만들 때, 정의역 {0,a}의 a는?',
          correct: '${2 * p}',
          distractors: ['$p', '${p * p}', '${2 * p + 1}', '0'],
          explanation: 'f(0)과 f(a)가 같아야 해. 두 값을 비교하면 a=2p=${2 * p}일 때 가능해.',
        );
    }
  }

  MathProblem _fnIdentityExtra(int k) {
    final b = 1 + _random.nextInt(5);
    final c = 2 + _random.nextInt(4);
    final d = 1 + _random.nextInt(4);
    switch (k % 10) {
      case 0:
        return _mc(
          question: 'f(x)=x²+1, g(x)=x²+1일 때 두 함수가 서로 같은지 골라.',
          correct: '서로 같은 함수야',
          distractors: ['서로 다른 함수야', '둘 다 상수함수야', 'f만 일대일함수야', 'g는 함수가 아니야'],
          explanation: '모든 x에서 f(x)와 g(x)가 같은 식 x²+1이야. 그래서 서로 같은 함수야.',
        );
      case 1:
        return _mc(
          question: 'I가 항등함수일 때 (I∘f)(x)와 같은 것은?',
          correct: 'f(x)',
          distractors: ['x', 'I(x)+f(x)', 'f(x)+x', 'x·f(x)'],
          explanation: 'I(x)=x이므로 (I∘f)(x)=I(f(x))=f(x)이야.',
        );
      case 2:
        final p = 1 + _random.nextInt(3);
        final q = p + 1 + _random.nextInt(3);
        final r = q + 1 + _random.nextInt(3);
        return _mc(
          question: 'X={$p,$q,$r}에서 X로의 항등함수 f에 대해 f($p)+f($q)+f($r)의 값은?',
          correct: '${p + q + r}',
          distractors: ['3', '${p * q * r}', '${p + q + r + 3}', '$r'],
          explanation: '항등함수는 f(x)=x이므로 $p+$q+$r=${p + q + r}이야.',
        );
      case 3:
        return _mc(
          question: '항등함수 y=x의 그래프에 대한 설명으로 옳은 것은?',
          correct: '원점을 지나고 기울기가 1인 직선',
          distractors: [
            'x축에 평행한 직선',
            '원점을 지나는 포물선',
            '기울기가 0인 직선',
            'y축에 평행한 직선',
          ],
          explanation: 'y=x는 원점을 지나고 x가 1 늘면 y도 1 느는 직선이야.',
        );
      case 4:
        return _mc(
          question: 'f가 실수 전체에서 정의된 항등함수이고 f(2a−$c)=a일 때 a의 값은?',
          correct: '$c',
          distractors: ['${2 * c}', '${-c}', '${c + 1}', '0'],
          explanation: '항등함수이므로 f(2a−$c)=2a−$c이야. 2a−$c=a에서 a=$c이야.',
        );
      case 5:
        return _mc(
          question: '정의역과 공역이 {1,2,3}인 함수 f가 f(1)=1, f(2)=2, f(3)=3일 때 옳은 것은?',
          correct: '항등함수이다',
          distractors: ['상수함수이다', '함수가 아니다', '일대일함수가 아니다', '치역이 {1}이다'],
          explanation: '모든 x에 대해 f(x)=x이므로 항등함수야.',
        );
      case 6:
        return _mc(
          question: 'f(x)=ax+b가 항등함수일 때 a+b의 값은?',
          correct: '1',
          distractors: ['0', '2', '−1', '3'],
          explanation: 'f(x)=x와 같아야 하므로 a=1, b=0이야. 그래서 a+b=1이야.',
        );
      case 7:
        return _mc(
          question: '항등함수 I에 대한 설명으로 옳은 것은?',
          correct: '일대일대응이고 역함수도 I이다',
          distractors: [
            '상수함수의 한 종류이다',
            '일대일함수가 아니다',
            '역함수가 없는 함수이다',
            '치역이 한 원소이다',
          ],
          explanation: 'I(x)=x는 서로 다른 x를 서로 다른 값으로 보내고 치역이 공역과 같아. 거꾸로 보내도 I야.',
        );
      case 8:
        return _mc(
          question: 'f(x)=(a−$c)x+b−$d${_jo(d, '이', '가')} 항등함수일 때 a+b의 값은?',
          correct: '${c + 1 + d}',
          distractors: ['${c + d}', '${c + 1}', '${c - d + 1}', '${d + 1}'],
          explanation:
              'x의 계수가 1, 상수항이 0이어야 해. a−$c=1에서 a=${c + 1}, b−$d=0에서 b=$d야. 그래서 a+b=${c + 1 + d}이야.',
        );
      default:
        return _mc(
          question: 'f(x)=−x+$b일 때 두 번 합성하면 (f∘f)(x)의 값은?',
          correct: 'x',
          distractors: ['−x', 'x+$b', '−x+$b', 'x−$b'],
          explanation: 'f(f(x))=−(−x+$b)+$b=x야. 두 번 합성하면 항등함수가 돼.',
        );
    }
  }

  MathProblem _fnComposeExtra(int k) {
    final a = 2 + _random.nextInt(2); // 2..3
    final b = 1 + _random.nextInt(4);
    final c = 2 + _random.nextInt(3);
    final d = 2 + _random.nextInt(6);
    switch (k % 6) {
      case 0:
        final perm = [1, 2, 3]..shuffle(_random);
        final ff1 = perm[perm[0] - 1];
        return _mc(
          question:
              'X={1,2,3}에서 X로의 함수 f가 f(1)=${perm[0]}, f(2)=${perm[1]}, f(3)=${perm[2]}일 때 (f∘f)(1)의 값은?',
          correct: '$ff1',
          distractors: [
            for (final v in [1, 2, 3])
              if (v != ff1) '$v',
          ],
          lockChoices: true,
          optionCount: 3,
          explanation: '(f∘f)(1)=f(f(1))=f(${perm[0]})=$ff1이야.',
        );
      case 1:
        return _mc(
          question: '세 함수 f, g, h에 대해 (f∘g)∘h와 f∘(g∘h)의 관계로 옳은 것은?',
          correct: '항상 같다',
          distractors: [
            '항상 다르다',
            'f=g일 때만 같다',
            'h가 항등함수일 때만 같다',
            '둘 다 정의되지 않는다',
          ],
          explanation:
              '두 식 모두 x에 h, g, f를 차례로 적용한 f(g(h(x)))이야. 합성은 결합법칙이 성립해.',
        );
      case 2:
        return _mc(
          question: 'f(x)=${_linStr(a, b)}일 때 (f∘f)(x)는?',
          correct: _linStr(a * a, a * b + b),
          distractors: [
            _linStr(a * a, b),
            _linStr(2 * a, 2 * b),
            _linStr(a * a, a * b),
            _linStr(2 * a, a * b + b),
          ],
          explanation:
              '(f∘f)(x)=f(f(x))=$a(${_linStr(a, b)})+$b=${_linStr(a * a, a * b + b)}이야.',
        );
      case 3:
        return _mc(
          question: 'f(x)=x+$b이고 (f∘h)(x)=${_linStr(c, d)}일 때 h(x)는?',
          correct: _linStr(c, d - b),
          distractors: [
            _linStr(c, d + b),
            _linStr(c, d),
            _linStr(c - 1, d - b),
            _linStr(c, b - d),
          ],
          explanation:
              'f(h(x))=h(x)+$b=${_linStr(c, d)}이야. 그래서 h(x)=${_linStr(c, d - b)}이야.',
        );
      case 4:
        return _mc(
          question: '항등함수 I와 함수 f에 대해 f∘I와 I∘f에 대한 설명으로 옳은 것은?',
          correct: '둘 다 f와 같다',
          distractors: ['둘 다 I와 같다', 'f∘I만 f와 같다', 'I∘f만 f와 같다', '둘은 서로 다르다'],
          explanation: '(f∘I)(x)=f(x), (I∘f)(x)=I(f(x))=f(x)이므로 둘 다 f이야.',
        );
      default:
        return _mc(
          question:
              '1달러를 ${1200 + 100 * (b - 1)}원으로 바꾸고 수수료 ${1000 * a}원을 뺀다고 하자. '
              '${b + 1}달러를 바꾼 뒤 받는 금액은?',
          correct: '${(1200 + 100 * (b - 1)) * (b + 1) - 1000 * a}원',
          distractors: [
            '${(1200 + 100 * (b - 1)) * (b + 1)}원',
            '${(1200 + 100 * (b - 1)) * b - 1000 * a}원',
            '${(1200 + 100 * (b - 1)) + (b + 1) - 1000 * a}원',
            '${1000 * a}원',
          ],
          explanation:
              '환전 금액은 환율×달러 수라서 '
              '${1200 + 100 * (b - 1)}×${b + 1}원이고, 수수료 ${1000 * a}원을 빼면 '
              '${(1200 + 100 * (b - 1)) * (b + 1) - 1000 * a}원이야.',
        );
    }
  }

  MathProblem _fnInverseExtra(int k) {
    final a = 2 + _random.nextInt(3); // 2..4
    final b = 1 + _random.nextInt(5);
    final n = 1 + _random.nextInt(4);
    final p = 1 + _random.nextInt(5);
    var q = 1 + _random.nextInt(5);
    if (q == p) q = p == 5 ? 1 : p + 1;
    switch (k % 10) {
      case 0:
        return _mc(
          question: '역함수가 있는 함수 f에 대해 (f⁻¹)⁻¹와 같은 것은?',
          correct: 'f',
          distractors: ['f⁻¹', '항등함수', 'f∘f', '정의되지 않는다'],
          explanation: 'f⁻¹는 f가 보낸 것을 되돌려. 그것을 다시 되돌리면 처음의 f가 돼.',
        );
      case 1:
        final kk = 2 + _random.nextInt(6);
        return _mc(
          question: 'f(x)=${_linStr(a, b)}일 때 (f∘f⁻¹)($kk)의 값은?',
          correct: '$kk',
          distractors: ['${a * kk + b}', '$a', '${kk + b}', '${a * kk}'],
          explanation: 'f⁻¹로 보낸 값을 f가 다시 되돌리므로 (f∘f⁻¹)($kk)=$kk야.',
        );
      case 2:
        final kk = 1 + _random.nextInt(5);
        final m = a * n + kk;
        return _mc(
          question: 'f(x)=${a}x+k에 대해 f⁻¹($m)=$n일 때 상수 k의 값은?',
          correct: '$kk',
          distractors: ['${m - n}', '$m', '${kk + a}', '${m + a * n}'],
          explanation: 'f⁻¹($m)=$n이면 f($n)=$m이야. $a·$n+k=$m에서 k=$kk야.',
        );
      case 3:
        final vals = [4, 5, 6]..shuffle(_random);
        final target = vals[1];
        return _mc(
          question:
              'X={1,2,3}에서 Y={4,5,6}으로의 일대일대응 f가 f(1)=${vals[0]}, f(2)=${vals[1]}, f(3)=${vals[2]}일 때 f⁻¹($target)의 값은?',
          correct: '2',
          distractors: ['1', '3', '$target'],
          lockChoices: true,
          optionCount: 4,
          explanation: 'f(2)=$target이므로 f⁻¹($target)=2야.',
        );
      case 4:
        return _mc(
          question: '함수 f의 역함수가 존재하기 위한 조건은?',
          correct: 'f가 일대일대응이다',
          distractors: [
            'f가 상수함수이다',
            'f의 치역이 한 원소이다',
            'f의 그래프가 원점을 지난다',
            'f가 일차함수이다',
          ],
          explanation: '거꾸로 보낼 때도 값이 하나씩 정해지려면 f가 일대일대응이어야 해.',
        );
      case 5:
        return _mc(
          question: 'y=f(x)와 y=f⁻¹(x)의 그래프 사이의 관계로 옳은 것은?',
          correct: '직선 y=x에 대하여 대칭이다',
          distractors: [
            'x축에 대하여 대칭이다',
            'y축에 대하여 대칭이다',
            '원점에 대하여 대칭이다',
            '항상 서로 일치한다',
          ],
          explanation:
              '(a, b)가 y=f(x) 위에 있으면 (b, a)가 y=f⁻¹(x) 위에 있어. 두 점은 y=x에 대하여 대칭이야.',
        );
      case 6:
        return _mc(
          question:
              'y=f(x)의 그래프가 점 ($p, $q)${_jo(q, '을', '를')} 지날 때 y=f⁻¹(x)의 그래프가 반드시 지나는 점은?',
          correct: '($q, $p)',
          distractors: ['($p, $q)', '(−$p, −$q)', '(−$q, −$p)', '($p, −$q)'],
          explanation:
              'f($p)=$q이면 f⁻¹($q)=$p야. 그래서 점 ($q, $p)${_jo(p, '을', '를')} 지나.',
        );
      case 7:
        return _mc(
          question:
              '택시 요금 f(x)=${3000 + 500 * b}+${1000 * a}x원에서 '
              '요금이 ${3000 + 500 * b + 1000 * a * n}원이면 이동 거리는?',
          correct: '${n}km',
          distractors: [
            '${n + 1}km',
            '${a * n}km',
            '${b}km',
            '${3000 + 500 * b}km',
          ],
          explanation:
              '기본요금을 빼면 ${1000 * a * n}원이야. '
              '${1000 * a}로 나누면 거리는 ${n}km야.',
        );
      case 8:
        return _mc(
          question: '역함수가 있는 함수 f에 대해 (f⁻¹∘f)(x)와 같은 것은?',
          correct: 'x',
          distractors: ['f(x)', 'f⁻¹(x)', '0', '1'],
          explanation: 'f로 보낸 값을 f⁻¹가 되돌리므로 (f⁻¹∘f)(x)=x이야.',
        );
      default:
        return _mc(
          question: 'f(x)=x+$b일 때 f⁻¹(x)는?',
          correct: 'f⁻¹(x)=x−$b',
          distractors: [
            'f⁻¹(x)=x+$b',
            'f⁻¹(x)=−x+$b',
            'f⁻¹(x)=${b}x',
            'f⁻¹(x)=−x−$b',
          ],
          explanation: 'y=x+$b에서 x=y−$b야. x와 y를 바꾸면 y=x−$b야.',
        );
    }
  }

  // ── graphs ────────────────────────────────────────────────

  GeometryDiagramExtras _graphAqp(
    int a,
    int p,
    int q, {
    String mode = 'teach',
    bool showFormula = true,
  }) {
    // 정답이 식에 드러나는 문항은 showFormula=false로 그래프 위 식을 숨긴다.
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      role: GeometryDiagramRole.essential,
      labels: [showFormula ? _fmtAqp(a, p, q) : '', mode],
      markedSides: ['aqp', '$a', '$p', '$q'],
    );
  }

  GeometryDiagramExtras _graphSqrt(
    int a,
    int p,
    int q, {
    String mode = 'teach',
    bool showFormula = true,
    int inner = 1,
    List<int>? mark,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      role: GeometryDiagramRole.essential,
      labels: [showFormula && inner == 1 ? _fmtSqrt(a, p, q) : '', mode],
      // [sqrt, α, p, q, (근호 안 부호 ±1), (표시 점 x, y)]
      markedSides: [
        'sqrt',
        '$a',
        '$p',
        '$q',
        if (inner != 1 || mark != null) '$inner',
        if (mark != null) ...['${mark[0]}', '${mark[1]}'],
      ],
    );
  }

  String _shiftCore(int p) => p == 0 ? 'x' : (p > 0 ? 'x−$p' : 'x+${-p}');

  String _shiftTail(int q) => q == 0 ? '' : (q > 0 ? '+$q' : '−${-q}');

  String _pt(int x, int y) {
    final xs = x < 0 ? '−${-x}' : '$x';
    final ys = y < 0 ? '−${-y}' : '$y';
    return '($xs,$ys)';
  }

  int _powInt(int base, int exp) {
    var v = 1;
    for (var i = 0; i < exp; i++) {
      v *= base;
    }
    return v;
  }

  List<String> _fourChoices(String correct, List<String> seeds) {
    final out = <String>[];
    for (final raw in seeds) {
      final s = raw.trim();
      if (s.isEmpty || s == correct || out.contains(s)) continue;
      out.add(s);
      if (out.length == 4) return out;
    }
    var k = 0;
    while (out.length < 4 && k < 16) {
      final s = '${k + 6}';
      k++;
      if (s == correct || out.contains(s)) continue;
      out.add(s);
    }
    return out;
  }

  GeometryDiagramExtras _graphExp(num base, int p, int q) {
    final shown = base == 0.5 ? '(1/2)' : '$base';
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      role: GeometryDiagramRole.essential,
      labels: ['y=$shown${mmSup(_shiftCore(p))}${_shiftTail(q)}', 'teach'],
      markedSides: ['exp', '$base', '$p', '$q'],
    );
  }

  GeometryDiagramExtras _graphLog(num base, int p, int q) {
    final shown = base == 0.5 ? '1/2' : '$base';
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      role: GeometryDiagramRole.essential,
      labels: ['y=log_$shown (${_shiftCore(p)})${_shiftTail(q)}', 'teach'],
      markedSides: ['log', '$base', '$p', '$q'],
    );
  }

  MathProblem _withGraph(MathProblem problem, GeometryDiagramExtras graph) {
    if (problem.geometryExtras != null) return problem;
    return MathProblem(
      question: problem.question,
      answer: problem.answer,
      explanation: problem.explanation,
      horizontalLayout: problem.horizontalLayout,
      multipleChoiceGridLayout: problem.multipleChoiceGridLayout,
      geometryExtras: graph,
    );
  }

  GeometryDiagramExtras _expGraphForWheel(int wheel) {
    switch (wheel) {
      case 1:
      case 3:
        return _graphExp(0.5, 0, 0);
      case 5:
        return _graphExp(3, 0, 0);
      default:
        return _graphExp(2, 0, 0);
    }
  }

  GeometryDiagramExtras _shiftGraphForWheel(int wheel) {
    switch (wheel) {
      case 0:
        return _graphExp(2, 3, 0);
      case 1:
        return _graphExp(3, 0, 2);
      case 2:
        return _graphLog(2, 1, 0);
      case 8:
        return _graphLog(2, -2, 0);
      case 4:
      case 5:
        return _graphLog(2, 0, 0);
      default:
        return _graphExp(2, 0, 0);
    }
  }

  MathProblem _mc({
    required String question,
    required String correct,
    required List<String> distractors,
    required String explanation,
    GeometryDiagramExtras? graph,
    bool lockChoices = false,
    int optionCount = 5,
  }) {
    assert(optionCount >= 2 && optionCount <= 5);
    if (_fnTidy) {
      question = fnNotation(question);
      correct = fnNotation(correct);
      distractors = [for (final d in distractors) fnNotation(d)];
      explanation = fnNotation(explanation);
      final ck = choiceValueKey(_tidyChoice(correct));
      if (distractors.any((d) => choiceValueKey(_tidyChoice(d)) == ck)) {
        _rejectLast = true;
      }
    }
    final answer = _tidyChoice(correct);
    graph = _hideLeakingLabel(graph, answer);
    final keys = <String>{choiceValueKey(answer)};
    final opts = <String>[answer];
    bool tryAdd(String raw) {
      if (opts.length >= optionCount) return false;
      final text = _tidyChoice(raw);
      if (text.trim().isEmpty) return false;
      if (!keys.add(choiceValueKey(text))) return false;
      opts.add(text);
      return true;
    }

    for (final d in distractors) {
      tryAdd(d);
    }
    // 보기를 잠그면 정답의 숫자만 바꾼 변형을 넣지 않는다.
    // 유리함수 고르기에서 그 변형이 또 유리함수가 되는 일을 막는다.
    final variants = choiceVariants(answer);
    if (!lockChoices) {
      // 보기가 모자라면 정답·오답의 수를 조금씩 바꾼 같은 꼴의 보기로 채운다.
      // '0', '없다' 같은 맥락 없는 보기는 넣지 않는다.
      for (final v in variants) {
        tryAdd(v);
      }
      for (final d in distractors) {
        for (final v in choiceVariants(_tidyChoice(d))) {
          tryAdd(v);
        }
      }
      var filler = 2;
      while (opts.length < optionCount) {
        // 수가 하나도 없는 문장 보기에서만 쓰는 마지막 수단.
        tryAdd('$answer ($filler)');
        filler++;
      }
    }
    // 정답이 혼자 가장 긴 보기라면, 정답과 길이가 비슷한 변형 보기로 하나를 바꾼다.
    if (!lockChoices && _isUniqueLongest(opts, 0)) {
      for (final v in variants) {
        final t = _tidyChoice(v);
        if (t.length >= answer.length && !keys.contains(choiceValueKey(t))) {
          keys
            ..remove(choiceValueKey(opts.last))
            ..add(choiceValueKey(t));
          opts[opts.length - 1] = t;
          break;
        }
      }
    }
    final shuffled = [...opts]..shuffle(_random);
    final buf = StringBuffer(_tidyText(question).trimRight())
      ..writeln()
      ..writeln('(답: 번호만 1~$optionCount)');
    for (var i = 0; i < shuffled.length; i++) {
      buf.writeln('${i + 1}. ${shuffled[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '${shuffled.indexOf(answer) + 1}',
      explanation: _wrapExplanation(
        question,
        answer,
        _fnTidy ? _fnCasualize(_tidyText(explanation)) : _tidyText(explanation),
      ),
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
      geometryExtras: graph,
    );
  }

  /// 유리 칸: 그래프 위 식이 정답과 같으면(정답 안에 그대로 들어 있으면) 식을 숨긴다.
  GeometryDiagramExtras? _hideLeakingLabel(
    GeometryDiagramExtras? g,
    String answer,
  ) {
    if (!_tidyMinus || g == null || g.labels.isEmpty) return g;
    String norm(String t) =>
        _tidyChoice(t).replaceAll(' ', '').replaceAll('y=', '');
    final label = norm(g.labels.first);
    if (label.isEmpty || !norm(answer).contains(label)) return g;
    return GeometryDiagramExtras(
      kind: g.kind,
      labels: ['', ...g.labels.skip(1)],
      markedSides: g.markedSides,
      markedAngles: g.markedAngles,
      centerAngle: g.centerAngle,
      inscribedAngle: g.inscribedAngle,
      highlightOption: g.highlightOption,
      showHeightLine: g.showHeightLine,
      role: g.role,
    );
  }

  bool _isUniqueLongest(List<String> options, int index) {
    final len = options[index].length;
    for (var i = 0; i < options.length; i++) {
      if (i != index && options[i].length >= len) return false;
    }
    return true;
  }

  String _tidyText(String raw) => tidyMathNotation(raw, unifyMinus: _tidyMinus);

  /// 남은 습니다체를 반말로 바꾼다. '입니다'는 받침에 따라 '이야'/'야'.
  String _fnCasualize(String raw) {
    var text = raw;
    const replacements = <String, String>{
      '아닙니다': '아니야',
      '않습니다': '않아',
      '있습니다': '있어',
      '없습니다': '없어',
      '같습니다': '같아',
      '나옵니다': '나와',
      '만납니다': '만나',
      '생깁니다': '생겨',
      '골랐습니다': '골랐어',
      '나왔습니다': '나왔어',
      '들어갑니다': '들어가',
      '들어옵니다': '들어와',
      '줄어듭니다': '줄어들어',
      '정해집니다': '정해져',
      '겹칩니다': '겹쳐',
      '다릅니다': '달라',
      '바뀝니다': '바뀌어',
      '나뉩니다': '나뉘어',
      '가집니다': '가져',
      '갖습니다': '가져',
      '고릅니다': '골라',
      '남습니다': '남아',
      '냅니다': '내',
      '갑니다': '가',
      '듭니다': '들어',
      '맞습니다': '맞아',
      '아니다': '아니야',
      '이다': '이야',
      '어깁니다': '어겨',
      '작습니다': '작아',
      '커집니다': '커져',
      '납니다': '나',
      '봅니다': '봐',
      '됩니다': '돼',
      '합니다': '해',
    };
    for (final entry in replacements.entries) {
      text = text.replaceAll(entry.key, entry.value);
    }
    return text.replaceAllMapped(RegExp(r'(.?)입니다'), (m) {
      final prev = m[1]!;
      if (prev.isEmpty) return '이야';
      final u = prev.codeUnitAt(0);
      final vowelEnd =
          (u >= 0xAC00 && u <= 0xD7A3 && (u - 0xAC00) % 28 == 0) ||
          '2459'.contains(prev);
      return '$prev${vowelEnd ? '야' : '이야'}';
    });
  }

  String _tidyChoice(String raw) => tidyMathNotation(
    reduceStandaloneFractions(tidyMathNotation(raw, unifyMinus: _tidyMinus)),
    unifyMinus: _tidyMinus,
  );

  /// 문제 수치가 살아 있는 풀이를 공통 2단 틀로 정리한다.
  String _solve(
    String ask,
    String look,
    List<String> steps,
    String end,
    String trap,
  ) {
    final numbered = <String>[];
    const marks = ['①', '②'];
    for (final step in steps.where((step) => step.trim().isNotEmpty).take(2)) {
      numbered.add('${marks[numbered.length]} $step');
    }
    final endText = _fnCasualize(
      end.trim(),
    ).replaceAll('아니다', '아니야').replaceAll('이다', '이야');
    var conclusion = RegExp(r'[.!?]$').hasMatch(endText)
        ? endText
        : RegExp(r'(야|아|어|해|돼|지|네|그래)$').hasMatch(endText)
        ? '$endText.'
        : '$endText야.';
    conclusion = conclusion.replaceAll('아니다야', '아니야').replaceAll('이다야', '이야');
    numbered.add('③ 따라서 $conclusion');
    numbered.add('※ $trap');
    return DualPaneText.encode(
      '【이 문제 풀이】\n묻는 것: $ask\n볼 것: $look',
      numbered.join('\n'),
      polish: false,
    );
  }

  /// 기존 해설의 실제 수치·식을 보존하면서 풀이 틀을 붙인다.
  String _wrapExplanation(String question, String correct, String explanation) {
    final raw = explanation.trim();
    if (!_fnTidy || raw.contains('【이 문제 풀이】')) {
      return raw;
    }
    final parsed = DualPaneText.tryParse(raw);
    final ask = question
        .split('\n')
        .first
        .replaceFirst(RegExp(r'\s*\(답:.*\)$'), '');
    final look = parsed?.left ?? '보기의 조건과 계산 결과';
    final detail = parsed?.right ?? raw;
    return _solve(
      ask,
      look,
      ['문제의 조건을 확인해.', detail],
      correct,
      '계산한 값과 보기의 조건을 마지막으로 비교해.',
    );
  }

  String _fmtAqp(int a, int p, int q) {
    final den = p == 0
        ? 'x'
        : p > 0
        ? '(x-$p)'
        : '(x+${-p})';
    final head = a == 1
        ? '1/$den'
        : a == -1
        ? '-1/$den'
        : '$a/$den';
    if (q == 0) return head;
    if (q > 0) return '$head+$q';
    return '$head$q';
  }

  String _fmtSqrt(int a, int p, int q) {
    final ins = p == 0
        ? 'x'
        : p > 0
        ? 'x-$p'
        : 'x+${-p}';
    final root = p == 0 ? '√x' : '√($ins)';
    final head = a == 1
        ? root
        : a == -1
        ? '-$root'
        : '$a$root';
    if (q == 0) return head;
    if (q > 0) return '$head+$q';
    return '$head$q';
  }

  int _nzA({bool allowNeg = true}) {
    final mag = 1 + _random.nextInt(5); // 1..5
    if (!allowNeg || _random.nextBool()) return mag;
    return -mag;
  }

  int _pos([int hi = 6]) => 1 + _random.nextInt(hi);

  int _shift() {
    final v = 1 + _random.nextInt(5);
    return _random.nextBool() ? v : -v;
  }

  // ── 유리식 ────────────────────────────────────────────────

  MathProblem _ratExprDef(int index) {
    if (index.isOdd) return _ratMissingValue(index);
    return _ratClassificationProblem(index);
    /* Legacy single-expression variants are kept below for reference.
    final p = 1 + _random.nextInt(4);
    final q = p + 1 + _random.nextInt(3);
    final a = 2 + _random.nextInt(4);
    switch (index % 9) {
      case 0:
        return _mc(
          question: '다음 중 유리식인 것은?',
          correct: '(x+$p)/(x-$q)',
          distractors: ['√(x+$p)', 'x²+√x', 'sin x', '√x / $p'],
          explanation: DualPaneText.encode(
            '유리식\n= 다항÷다항',
            '(x+$p)/(x-$q) 는 다항식을 다항식으로 나눈 식이야.',
          ),
        );
      case 1:
        return _mc(
          question: '유리함수의 일반적인 형태는?',
          correct: '다항/다항 꼴의 함수',
          distractors: ['루트만 있는 함수', '삼각함수만', '지수함수만', '항상 직선'],
          explanation: DualPaneText.encode(
            '유리함수 = 유리식',
            '다항을 다항으로 나눈 식으로 정의된 함수야.',
          ),
        );
      case 2:
        return _mc(
          question: 'y=$a/x 에 대한 설명으로 옳은 것은?',
          correct: '유리함수이다',
          distractors: ['무리함수이다', '다항함수이다', '정의역이 모든 실수', '점근선이 없다'],
          explanation: DualPaneText.encode('$a/x 유리함수', 'x≠0, 점근선은 축이야.'),
          graph: _graphAqp(a, 0, 0),
        );
      case 3:
        return _mc(
          question: '다음 중 유리식이 아닌 것은?',
          correct: '√(x²+$p)',
          distractors: ['(${a}x+$p)/$q', 'x/(x+$p)', '$a', '(x²-1)/(x-1)'],
          explanation: DualPaneText.encode(
            '√ → 무리식',
            '근호 안에 문자가 있으면 유리식이 아니야.',
          ),
        );
      case 4:
        return _mc(
          question: 'y=(x-$p)/(x-$q) 의 정의역은?',
          correct: 'x≠$q',
          distractors: ['모든 실수', 'x≠$p', 'x>$q', 'x=$q'],
          explanation: DualPaneText.encode('분모 ≠ 0', 'x=$q 이면 분모가 0이 돼.'),
        );
      case 5:
        return _mc(
          question: '상수 $a 는 유리식인가?',
          correct: '유리식이다 (다항÷1)',
          distractors: ['무리식이다', '함수가 아니다', '정의역이 없다', '점근선이 있다'],
          explanation: DualPaneText.encode('$a = $a/1', '상수도 다항식이므로 유리식이야.'),
        );
      case 6:
        return _mc(
          question: 'y=(${a}x+$p)/(x-$q) 가 정의되지 않는 x는?',
          correct: '$q',
          distractors: ['$p', '0', '${-q}', '${q + 1}'],
          explanation: DualPaneText.encode(
            '분모 = 0',
            'x=$q 이면 분모가 0이라 함숫값이 정해지지 않아.',
          ),
        );
      case 7:
        final d = 2 + _random.nextInt(3);
        final k = 1 + _random.nextInt(4);
        final numer = k * d;
        final xv = p + d;
        final wrong = <String>[];
        for (final v in [k + 1, k + 2, numer, numer + 1, xv, p]) {
          final s = '$v';
          if (s != '$k' && !wrong.contains(s)) wrong.add(s);
          if (wrong.length == 4) break;
        }
        return _mc(
          question: 'y=$numer/(x-$p) 에서 x=$xv 일 때 함숫값은?',
          correct: '$k',
          distractors: wrong,
          explanation: DualPaneText.encode(
            '분모 $d',
            'x=$xv 이면 분모가 $d 이므로 y=$numer/$d=$k 이야. x=$p 에서는 함숫값이 정해지지 않아.',
          ),
        );
      case 8:
        return _mc(
          question: '√(x+$p) 와 (x+$a)/(x-$q) 중 유리식은?',
          correct: '(x+$a)/(x-$q)만 유리식',
          distractors: [
            '√(x+$p)만 유리식이라고 한다',
            '둘 다 유리식이라고 한다',
            '둘 다 유리식이 아니라고 한다',
            '(x+$a)/(x-$q)만 무리식이다',
          ],
          explanation: DualPaneText.encode(
            '다항÷다항 = 유리식',
            '(x+$a)/(x-$q) 는 유리식이야. 근호 안에 문자가 있으면 무리식이야.',
          ),
        );
    }
    throw StateError('H-FN-01'); */
  }

  /// 값이 없는 식은 분모가 정확히 0인 a/0을 품은 식이다.
  /// 0/a는 0이고, a/(0+c)는 분모가 c라 값이 있다. 한 문항에 값이 없는 보기는 하나만 둔다.
  MathProblem _ratMissingValue(int index) {
    final a = 2 + index % 5;
    final c = 1 + index % 4;
    final kind = index % 3;
    final zeroOver = '0/($a+$c)';
    final overShift = '$a/(0+$c)';
    final zeroPlus = '(0/$a)+$c';
    final plain = '$a/$c';
    final bare = '$a/0';
    final barePlus = '($a/0)+$c';
    final correct = kind == 1 ? barePlus : bare;
    final distractors = kind == 1
        ? [zeroPlus, overShift, zeroOver, plain]
        : kind == 0
        ? [zeroOver, overShift, zeroPlus, plain]
        : [zeroPlus, overShift, zeroOver, '$c/$a'];
    final right = kind == 1
        ? '${barePlus}은 먼저 ${bare}을 만나. 분모가 0이라 뒤에 ${c}를 더해도 값이 없어. '
              '${zeroPlus}은 0+$c라 ${c}이야. ${overShift}은 분모가 ${c}이야. '
              '${zeroOver}은 0이야.'
        : '${bare}은 분모가 0이라 몫이 없어. '
              '${zeroOver}은 0이야. ${overShift}은 분모가 ${c}라 값이 있어. '
              '${zeroPlus}은 0+$c라 ${c}이야. '
              '0이 보여도, 나눗셈의 분모가 0인 곳만 값이 없어.';
    return _mc(
      question: [
        '수 $a, $c와 0으로 만든 식들이다. 다음 중 값이 존재하지 않는 것은?',
        '$a, $c, 0을 써서 나눗셈 식을 만들었다. 다음 중 값이 존재하지 않는 것은?',
        '0과 $a, $c${_rEul(c)} 넣은 식이 있다. 다음 중 값이 존재하지 않는 것은?',
      ][kind],
      correct: correct,
      distractors: distractors,
      explanation: DualPaneText.encode('분모가 0인지 보기', right),
    );
  }

  MathProblem _ratClassificationProblem(int index) {
    final a = 1 + index % 6;
    final b = 2 + index % 5;
    final c = 1 + index % 4;
    final d = c + 1 + index % 3;
    final examples =
        <({String expression, bool rational, bool fraction, bool polynomial})>[
          (
            expression: 'x²+${_cx(a)}x+$b',
            rational: true,
            fraction: false,
            polynomial: true,
          ),
          (
            expression: '(x+$c)/(x−$d)',
            rational: true,
            fraction: true,
            polynomial: false,
          ),
          (
            expression: '1/(x²+$a)',
            rational: true,
            fraction: true,
            polynomial: false,
          ),
          (
            expression: '${_cx(a)}x−$b',
            rational: true,
            fraction: false,
            polynomial: true,
          ),
          (
            expression: '√(x+$c)',
            rational: false,
            fraction: false,
            polynomial: false,
          ),
          (
            expression: '2ˣ+$c',
            rational: false,
            fraction: false,
            polynomial: false,
          ),
          (
            expression: 'sin x+$a',
            rational: false,
            fraction: false,
            polynomial: false,
          ),
          (
            expression: '(x²−$b)/(x+$c)',
            rational: true,
            fraction: true,
            polynomial: false,
          ),
        ];
    final targetIndex = index % 5;
    final target = switch (targetIndex) {
      0 => '유리식',
      1 => '분수식',
      2 => '다항식',
      3 => '분수식 또는 다항식',
      _ => '유리식 또는 다항식',
    };
    final matches = examples.where((item) {
      return switch (targetIndex) {
        0 => item.rational,
        1 => item.fraction,
        2 => item.polynomial,
        3 => item.fraction || item.polynomial,
        _ => item.rational || item.polynomial,
      };
    }).length;
    final question = targetIndex == 0
        ? '문항 ${index + 1}. 다음 중 유리식은 몇 개인가?'
        : '문항 ${index + 1}. 다음 중 $target인 식의 개수는?';
    final suffix = index % 7 == 0
        ? '\n분모가 0이 되는 수가 보여도, 이 식이 유리식인지는 적힌 모양으로 봐.'
        : '';
    final listed = [
      for (var i = 0; i < examples.length; i++)
        '${const ['①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧'][i]} ${examples[i].expression}',
    ].join('\n');
    final distractors = [
      '${matches + 1}개',
      '${matches + 2}개',
      '${matches - 1 > 0 ? matches - 1 : matches + 3}개',
      '${matches + 3}개',
    ];
    return _mc(
      question: '$question\n$listed$suffix',
      correct: '$matches개',
      distractors: distractors,
      explanation: DualPaneText.encode(
        '유리식은 다항식÷다항식\n'
            '분모에 문자가 남으면 분수식',
        '$target인 식을 세면 $matches개야.\n'
            '근호, 지수, 삼각이 들어간 식은 다항식을 다항식으로 나눈 꼴이 아니어서 유리식이 아니야.',
      ),
    );
  }

  // ── 유리함수 ──────────────────────────────────────────────

  MathProblem _ratFind(int index) {
    final a = 1 + index % 5;
    final p = 1 + (index ~/ 5) % 4;
    final b = 1 + (index ~/ 3) % 4;
    final base = 2 + index % 4;
    final shift = 1 + (index ~/ 2) % 4;
    late final String correct;
    late final String reason;
    switch (index % 4) {
      case 0:
        if ((index ~/ 4).isEven) {
          correct = 'y=$a/(x−$p)';
          reason =
              '분자 $a${_jo(a, '과', '와')} 분모 x−$p${_jo(p, '이', '가')} 모두 다항식이야.';
        } else {
          correct = 'y=(x²+$b)/(x+$p)';
          reason =
              '분자 x²+$b${_jo(b, '과', '와')} 분모 x+$p${_jo(p, '이', '가')} 모두 다항식이야.';
        }
      case 1:
        correct = 'y=(2x+$b)/(x−$p)';
        reason =
            '분자 2x+$b${_jo(b, '과', '와')} 분모 x−$p${_jo(p, '이', '가')} 모두 다항식이야.';
      case 2:
        correct = 'y=x²−$a';
        reason = '다항식 y=x²−$a은 y=(x²−$a)/1로 나타낼 수 있으므로 유리함수야.';
      default:
        correct = 'y=${_cx(-a)}x+$b';
        reason = '일차식 y=${_cx(-a)}x+$b도 y=(${_cx(-a)}x+$b)/1로 나타낼 수 있는 유리함수야.';
    }
    final fourth = index.isEven
        ? (index % 4 == 0 ? 'y=|x+$b|' : 'y=|x|+$shift')
        : (index % 3 == 0 ? 'y=tan x' : 'y=sin(x−$p)');
    final distractors = <String>[
      index.isEven ? 'y=√(x+$shift)' : 'y=√(x²+$b)',
      index % 3 == 0 ? 'y=$baseˣ' : 'y=$baseˣ+$b',
      index % 5 == 0 ? 'y=log(x+$shift)' : 'y=ln(x+$p)',
      fourth,
    ];
    return _mc(
      question: '다음 중 유리함수인 것을 골라.',
      correct: correct,
      distractors: distractors,
      lockChoices: true,
      explanation: DualPaneText.encode(
        '다항식 ÷ 다항식',
        '$reason '
            '분모가 0이 되는 값이 있으면 그 값은 정의역에서 제외해.',
      ),
    );
  }

  /// H-FN-03 그래프 보고 식 고르기: 오른쪽 그래프(식은 숨김)에 맞는 식을 고른다.
  /// 보기는 점근선 부호, p·q, 분자 부호만 살짝 틀린 유리식이다.
  MathProblem _ratGraphPick(int index) {
    const as = [2, -3, 4, -2, 3, -4, 6, -1];
    const centers = [
      (1, 2),
      (-2, 1),
      (3, -1),
      (-1, -3),
      (2, 3),
      (-3, 2),
      (1, -2),
      (4, 1),
    ];
    final a = as[index % as.length];
    final (p, q) = centers[(index ~/ 3 + index) % centers.length];
    final mx = p + 1;
    final my = q + a;
    final correct = 'y=${_fmtAqp(a, p, q)}';
    return _mc(
      question:
          '오른쪽 유리함수의 그래프는 점근선이 x=$p, y=$q이고 점 ($mx, $my)${_jo(my, '을', '를')} 지난다. '
          '이 그래프의 식으로 알맞은 것은?',
      correct: correct,
      distractors: [
        'y=${_fmtAqp(a, -p, q)}',
        'y=${_fmtAqp(a, p, -q)}',
        'y=${_fmtAqp(-a, p, q)}',
        'y=${_fmtAqp(a, q, p)}',
      ],
      lockChoices: true,
      explanation: _radEx(
        'y=a/${_xpar(p)}${_plus(q)}',
        '점근선이 x=$p, y=$q${_jo(q, '이라서', '라서')} y=a/${_xpar(p)}${_plus(q)} 꼴이야. '
            '점 ($mx, $my)${_jo(my, '을', '를')} 넣으면 $my=a/1${_plus(q)}에서 a=$a${_jo(a, '이야', '야')}.',
      ),
      graph: _graphAqpMark(a, p, q, mx, my),
    );
  }

  MathProblem _ratTranslation(int index) {
    // p, q의 조합을 넓혀 같은 점근선 문제의 반복을 피한다.
    final p = index % 8 - 3;
    final q = index ~/ 8 % 7 - 3;
    const as = [2, -2, 3, -1, 4, -3, 1, -4];
    final a = as[index ~/ 3 % as.length];
    // 식을 숨긴 그래프 읽기: 점근선과 표시 점으로 식·정의역·치역을 읽는다.
    if (index % 3 == 1) return _ratReadEquation(a, p, q);
    if (index % 3 == 2) return _ratReadDomainRange(a, p, q);
    final correct = 'x=$p, y=$q';
    return _mc(
      question: 'y=${_fmtAqp(a, p, q)} 의 점근선은?',
      correct: correct,
      distractors: [
        'x=$q, y=$p',
        'x=${-p}, y=$q',
        'x=$p, y=${-q}',
        'x=${-p}, y=${-q}',
      ],
      explanation: DualPaneText.encode(
        'x=$p, y=$q',
        '분모 ${_xm(p)}가 0이 되는 x=$p에서는 값이 없으니 수직점근선이 x=$p야. '
            '${_fmtAqp(a, p, 0)}는 0이 되지 않으므로 y는 $q에 다가가기만 해서 수평점근선은 y=$q야.',
      ),
      graph: _graphAqp(a, p, q),
    );
  }

  /// 식을 숨긴 유리함수 그래프 + 표시 점. markedSides: [aqp, a, p, q, mx, my]
  GeometryDiagramExtras _graphAqpMark(int a, int p, int q, int mx, int my) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      role: GeometryDiagramRole.essential,
      labels: const ['', 'teach'],
      markedSides: ['aqp', '$a', '$p', '$q', '$mx', '$my'],
    );
  }

  /// 표시 점: 중심에서 오른쪽 1칸 (화면 안에 들어오면), 아니면 왼쪽 1칸.
  (int, int) _aqpMarkPoint(int a, int p, int q) {
    final right = (p + 1, a + q);
    if (right.$1 <= 5 && right.$2.abs() <= 5) return right;
    return (p - 1, q - a);
  }

  MathProblem _ratReadEquation(int a, int p, int q) {
    final (mx, my) = _aqpMarkPoint(a, p, q);
    final gap = mx - p; // ±1
    return _mc(
      question:
          '오른쪽은 y=a/(x-p)+q 꼴인 유리함수의 그래프이고, 그래프는 점 ($mx, $my)도 지난다. 이 함수의 식은?',
      correct: 'y=${_fmtAqp(a, p, q)}',
      distractors: [
        'y=${_fmtAqp(-a, p, q)}',
        'y=${_fmtAqp(a, -p, q)}',
        'y=${_fmtAqp(a, p, q == 0 ? 1 : -q)}',
        'y=${_fmtAqp(a > 0 ? a + 1 : a - 1, p, q)}',
        'y=${_fmtAqp(a, q, p)}',
      ],
      explanation: _radEx(
        '점근선 x=$p, y=$q\n점 ($mx, $my)',
        '두 점근선이 x=$p, ${_j('y=$q', '이라서', '라서')} ${_ro('y=a/${_xpar(p)}${_plus(q)}')} 둘 수 있어. '
            '${_j('점 ($mx, $my)', '을', '를')} 넣으면 ${_j('$my=${gap == 1 ? 'a' : '-a'}${_plus(q)}', '이라서', '라서')} ${_j('a=$a', '이야', '야')}. '
            '그래서 식은 ${_j('y=${_fmtAqp(a, p, q)}', '이야', '야')}.',
      ),
      graph: _graphAqpMark(a, p, q, mx, my),
    );
  }

  MathProblem _ratReadDomainRange(int a, int p, int q) {
    final (mx, my) = _aqpMarkPoint(a, p, q);
    return _mc(
      question: '오른쪽 유리함수의 그래프는 점 ($mx, $my)도 지난다. 이 함수의 정의역과 치역은?',
      correct: '정의역 x≠$p, 치역 y≠$q',
      distractors: [
        '정의역 x≠$q, 치역 y≠$p',
        '정의역 x≠$p, 치역 y≠$my',
        '정의역 실수 전체, 치역 y≠$q',
        '정의역 x≠$p, 치역 y>$q',
        '정의역 x≠$mx, 치역 y≠$q',
      ],
      explanation: _radEx(
        '${_j('x=$p', '은', '는')} 빼고, ${_j('y=$q', '은', '는')} 안 나와',
        '수직점근선 x=$p에서는 함숫값이 없으니 정의역은 ${_j('x≠$p', '이야', '야')}. '
            '곡선은 수평점근선 y=$q에 다가가기만 하고 닿지 않으니 치역은 ${_j('y≠$q', '이야', '야')}. '
            '${_j('점 ($mx, $my)', '은', '는')} 그래프 위의 한 점일 뿐 치역의 경계가 아니야.',
      ),
      graph: _graphAqpMark(a, p, q, mx, my),
    );
  }

  /// y=a/(x−p)+q 그래프가 지나는 사분면 번호(1~4)를 표본으로 구한다.
  List<int> _aqpQuadrants(int a, int p, int q) {
    final found = <int>{};
    for (var i = -4000; i <= 4000; i++) {
      final x = i / 50;
      if ((x - p).abs() < 1e-6 || x == 0) continue;
      final y = a / (x - p) + q;
      if (y.abs() < 1e-9) continue;
      found.add(x > 0 ? (y > 0 ? 1 : 4) : (y > 0 ? 2 : 3));
    }
    return found.toList()..sort();
  }

  String _quadText(List<int> qs) => '제${qs.join(', ')}사분면';

  MathProblem _ratReadQuadrants(int index) {
    const as = [1, -1, 2, -2, 3, -3, 4, -4];
    final a = as[index ~/ 3 % as.length];
    final p = _random.nextInt(5) - 2;
    final q = _random.nextInt(5) - 2;
    final (mx, my) = _aqpMarkPoint(a, p, q);
    final quads = _aqpQuadrants(a, p, q);
    final pool = <List<int>>[
      [1, 3],
      [2, 4],
      [1, 2, 3],
      [1, 2, 4],
      [1, 3, 4],
      [2, 3, 4],
      [1, 2, 3, 4],
      [1, 2],
      [3, 4],
    ];
    final key = quads.join(',');
    final others = [
      for (final c in pool)
        if (c.join(',') != key) _quadText(c),
    ]..shuffle(_random);
    final side = a > 0 ? '오른쪽 위·왼쪽 아래' : '왼쪽 위·오른쪽 아래';
    return _mc(
      question: '오른쪽은 점 ($mx, $my)도 지나는 유리함수의 그래프이다. 이 그래프가 지나는 사분면을 모두 고른 것은?',
      correct: _quadText(quads),
      distractors: others.take(4).toList(),
      lockChoices: true,
      explanation: _radEx(
        '중심 ($p, $q), $side',
        '두 점근선이 만나는 ${_j('($p, $q)', '을', '를')} 중심으로, 곡선은 $side에 있어. '
            '각 곡선이 x축·y축을 넘는지 따라가 보면 ${_quadText(quads)}을 지나. '
            '식을 몰라도 점근선과 점 하나로 판단할 수 있어.',
      ),
      graph: _graphAqpMark(a, p, q, mx, my),
    );
  }

  MathProblem _ratQuadrantCondition(int index) {
    if (index % 3 == 2) return _ratReadQuadrants(index);
    const ps = [-1, 1, 2, 3];
    const qs = [-3, -2, -1, 1, 2, 3];
    final p = ps[_random.nextInt(ps.length)];
    final q = qs[_random.nextInt(qs.length)];
    final x = p + 2; // x와 p의 차는 2, x는 양수
    final threshold = -2 * q;
    final correct = 'a>$threshold';
    return _mc(
      question:
          'y=a/${_factor(p)}${q > 0 ? '+$q' : '$q'}의 그래프가 x=$x인 점에서 제1사분면에 있기 위한 a의 조건은?',
      correct: correct,
      distractors: [
        'a<$threshold',
        'a>${-threshold}',
        'a<${-threshold}',
        'a>${threshold + 2}',
      ],
      explanation: DualPaneText.encode(
        'a/2${q > 0 ? '+$q' : '$q'}>0',
        'x=$x>0이므로 y>0이기만 하면 제1사분면이야. '
            'x=$x${_rEul(x)} 넣으면 y=a/2${q > 0 ? '+$q' : '$q'}이고, 이 값이 양수이려면 a>$threshold야.',
      ),
      graph: _graphAqp(2, p, q),
    );
  }

  MathProblem _ratInverse(int index) {
    if (index % 3 == 1) return _ratInverseFormula(index);
    if (index % 3 == 2) return _ratSymmetry(index);
    // 12개의 중심을 각각 일치/불일치로 만들어 24개 회차를 채운다.
    final p = (index - 1) % 12 - 6;
    final same = (index - 1) ~/ 12 == 0;
    final q = same ? p : p + 1;
    final correct = same ? 'p=q=$p 이므로 역함수와 일치' : 'p≠q 이므로 역함수와 일치하지 않음';
    return _mc(
      question: 'y=${_fmtAqp(2, p, q)} 는 역함수와 일치하는가?',
      correct: correct,
      distractors: [
        same ? 'p≠q 이므로 역함수와 일치하지 않음' : 'p=q 이므로 역함수와 일치',
        'a>0 이므로 언제나 역함수와 일치',
        'a≠1 이므로 역함수와 일치하지 않음',
        '중심이 원점이 아니므로 판단할 수 없음',
      ],
      explanation: DualPaneText.encode(
        '중심 ($p, $q)',
        '역함수의 그래프는 원래 그래프를 y=x에 대칭시킨 것이고, 중심 ($p, $q)는 ($q, $p)로 옮겨 가. '
            '${same ? '두 값이 같아 중심이 그대로이므로 역함수와 일치해.' : '$p≠$q라 중심이 달라지므로 일치하지 않아.'}',
      ),
      graph: _graphAqp(2, p, q),
    );
  }

  MathProblem _ratInverseFormula(int index) {
    const as = [2, -2, 3, -3, 1, -1, 4, -4];
    final a = as[index ~/ 3 % as.length];
    final p = _random.nextInt(7) - 3;
    var q = _random.nextInt(7) - 3;
    if (q == p) q = p == 3 ? -3 : p + 1;
    final f = _fmtAqp(a, p, q);
    final inv = _fmtAqp(a, q, p);
    return _mc(
      question: 'y=$f 의 역함수는?',
      correct: 'y=$inv',
      distractors: [
        'y=$f',
        'y=${_fmtAqp(-a, q, p)}',
        'y=${_fmtAqp(a, -q, -p)}',
        'y=${_fmtAqp(a, q, -p)}',
        'y=${_fmtAqp(a, -p, -q)}',
      ],
      explanation: _radEx(
        'x와 y 바꾸기\n중심 ($p, $q) → ($q, $p)',
        'x와 y를 바꾸면 x=$a/${p == 0 ? 'y' : '(${_ym(p)})'}${_plus(q)}이고, 정리하면 ${_j('${_xm(q)}=$a/${p == 0 ? 'y' : '(${_ym(p)})'}', '이야', '야')}. '
            '그래서 ${_ym(p)}=$a/${_xpar(q)}이고 역함수는 ${_j('y=$inv', '이야', '야')}. '
            '중심이 ($p, $q)에서 ${_ro('($q, $p)')} 바뀌고 a는 그대로야.',
      ),
      graph: _graphAqp(a, p, q),
    );
  }

  MathProblem _ratSymmetry(int index) {
    const as = [2, -3, 1, -2, 3, -1, 4, -4];
    final a = as[index ~/ 3 % as.length];
    var p = _random.nextInt(7) - 3;
    if (p == 0) p = 2;
    final q = _random.nextInt(7) - 3;
    final f = _fmtAqp(a, p, q);
    final kind = index ~/ 3 % 3;
    if (kind == 0) {
      return _mc(
        question: 'y=$f 의 그래프는 어떤 점에 대하여 대칭인가?',
        correct: '점 ($p, $q)',
        distractors: [
          '점 ($q, $p)',
          '점 (${-p}, $q)',
          '점 ($p, ${-q})',
          '점 (0, 0)',
          '점 (${-p}, ${-q})',
        ],
        explanation: _radEx(
          '대칭의 중심 = 점근선의 교점',
          'y=$a/x의 그래프는 원점에 대하여 대칭이야. '
              '이 그래프를 평행이동하면 원점이 두 점근선의 교점 ${_ro('($p, $q)')} 옮겨 가니 대칭의 중심도 ${_j('($p, $q)', '이야', '야')}.',
        ),
        graph: _graphAqp(a, p, q),
      );
    }
    final slope = kind == 1 ? 1 : -1;
    final b = q - slope * p;
    final otherB = q + slope * p; // 기울기 −slope 인 진짜 대칭축의 절편
    return _mc(
      question: 'y=$f 의 그래프의 대칭축인 직선으로 옳은 것은?',
      correct: 'y=${_linStr(slope, b)}',
      distractors: [
        'y=${_linStr(slope, otherB)}',
        'y=${_linStr(-slope, b)}',
        'x=$p',
        'y=$q',
        'y=${_linStr(slope, -b)}',
      ],
      explanation: _radEx(
        '중심 ($p, $q), 기울기 ±1',
        '유리함수의 그래프는 중심 ${_j('($p, $q)', '을', '를')} 지나고 기울기가 1, −1인 두 직선에 대하여 대칭이야. '
            '기울기가 $slope인 쪽은 y=${slope == 1 ? '' : '-'}(${_xm(p)})${_plus(q)}, 곧 ${_j('y=${_linStr(slope, b)}', '이야', '야')}. '
            '점근선 x=$p, y=$q는 대칭축이 아니야.',
      ),
      graph: _graphAqp(a, p, q),
    );
  }

  MathProblem _ratLineIntersection(int index) {
    // k=m·t² 로 잡아 교점이 정수 좌표 두 개가 되게 한다.
    const pairs = [
      (1, 1),
      (1, 2),
      (2, 1),
      (1, 3),
      (3, 1),
      (2, 2),
      (-1, 1),
      (-1, 2),
      (-2, 1),
      (3, 2),
      (-3, 1),
    ];
    const centers = [
      (0, 0),
      (1, 1),
      (-1, 2),
      (2, -1),
      (0, 1),
      (1, 0),
      (-2, -1),
    ];
    final (m, t) = pairs[index % pairs.length];
    final (p, q) = centers[index ~/ pairs.length % centers.length];
    final k = m * t * t;
    final line = _linStr(m, q - m * p);
    String pt(int x, int y) => '($x, $y)';
    final a1 = pt(p - t, q - m * t), a2 = pt(p + t, q + m * t);
    return _mc(
      question: 'y=${_fmtAqp(k, p, q)} 와 직선 y=$line 의 교점은?',
      correct: '$a1, $a2',
      distractors: [
        '${pt(p - t, q + m * t)}, ${pt(p + t, q - m * t)}',
        '$a2 한 점',
        '${pt(p, q)} 한 점',
        '교점이 없다',
        '${pt(-t, -m * t)}, ${pt(t, m * t)}',
      ],
      explanation: _radEx(
        '${_xsq(p)}=${t * t}',
        '직선은 중심 ${_j('($p, $q)', '을', '를')} 지나니까 ${_ro('y=${_cx(m)}${_xpar(p)}${_plus(q)}')} 볼 수 있어. '
            '두 식을 같게 놓으면 ${_j('$k/${_xpar(p)}=${_cx(m)}${_xpar(p)}', '이라', '라')} ${_j('${_xsq(p)}=${t * t}', '이야', '야')}. '
            '그래서 x=${p - t}, ${p + t}이고 직선에 넣으면 교점은 ${_j('$a1, $a2', '이야', '야')}. 둘 다 ${_j('x≠$p', '이라', '라')} 그대로 교점이야.',
      ),
      graph: _graphAqp(k, p, q),
    );
  }

  MathProblem _ratLineCondition(int index) {
    const ks = [1, -2, 3, -1, 2, -3, 4, -4];
    const centers = [(0, 0), (1, 2), (-1, 1), (2, -1), (0, -2), (-2, 0)];
    final k = ks[index % ks.length];
    final (p, q) = centers[index ~/ ks.length % centers.length];
    final f = _fmtAqp(k, p, q);
    final qs = q == 0 ? '' : (q > 0 ? '+$q' : '$q');
    final through = p == 0 ? 'mx$qs' : 'm(${_xm(p)})$qs';
    if (index.isEven) {
      return _mc(
        question: 'y=$f 와 직선 y=$through 가 서로 다른 두 점에서 만나기 위한 m의 조건은?',
        correct: k > 0 ? 'm>0' : 'm<0',
        distractors: [k > 0 ? 'm<0' : 'm>0', 'm=0', 'm≠0', '모든 실수 m'],
        lockChoices: true,
        explanation: _radEx(
          '${_xsq(p)}=$k/m',
          '두 식을 같게 놓으면 ${_j('$k/${_xpar(p)}=m${_xpar(p)}', '이라', '라')} ${_xsq(p)}=$k/m이야. '
              '서로 다른 두 실근이 나오려면 $k/m>0이어야 하니 ${k > 0 ? 'm>0' : 'm<0'}이야. '
              'm=0이면 직선이 수평점근선이라 만나지 않아.',
        ),
        graph: _graphAqp(k, p, q),
      );
    }
    final m = (index ~/ 2).isEven ? 1 : -2;
    final count = m * k > 0 ? 2 : 0;
    final line = _linStr(m, q - m * p);
    return _mc(
      question: 'y=$f 와 직선 y=$line 의 교점의 개수는?',
      correct: '$count개',
      distractors: [
        for (final c in [0, 1, 2, 3, 4])
          if (c != count) '$c개',
      ],
      lockChoices: true,
      explanation: _radEx(
        '${_xsq(p)}=${_sfrac(k, m)}',
        '직선은 중심 ${_j('($p, $q)', '을', '를')} 지나. 두 식을 같게 놓으면 ${_j('${_xsq(p)}=${_sfrac(k, m)}', '이야', '야')}. '
            '${count == 2 ? '우변이 양수라 해가 두 개, 교점도 2개야.' : '우변이 음수라 실수해가 없어서 만나지 않아.'}',
      ),
      graph: _graphAqp(k, p, q),
    );
  }

  MathProblem _ratWordProblem(int index) {
    // 실제 내신·모의고사형: 상황을 먼저 읽고, 유리함수의 식·정의역·
    // 점근선·부등식 해석을 함께 판단하게 한다.
    final variant = index ~/ 4;
    switch (index % 4) {
      case 0:
        // 소금물 농도: 식을 세운 뒤 특정 농도가 되는 양과 극한을 함께 판단한다.
        const pairs = [
          (10, 40),
          (10, 50),
          (20, 50),
          (20, 80),
          (30, 100),
          (15, 60),
          (25, 100),
          (12, 60),
          (18, 90),
          (22, 88),
          (14, 70),
          (16, 80),
        ];
        final (salt, water) = pairs[variant % pairs.length];
        final added = water - 2 * salt; // y=50일 때의 x
        final rem = 100 * (water - salt);
        final expression = 'y=100(x+$salt)/(x+$water)';
        return _mc(
          question:
              '소금 ${salt}g이 녹아 있는 소금물 ${water}g에 소금 xg을 더한다. '
              'x>0일 때 농도를 y%라 하면 $expression이다.\n'
              '다음 설명 중 옳은 것은?',
          correct: 'x=$added일 때 y=50%이고, x가 커질수록 y는 100%에 가까워진다.',
          distractors: [
            'x=$added일 때 y=50%이고, y는 x가 커질수록 0%에 가까워진다.',
            'x=0도 정의역에 포함되고, x가 커질수록 y는 0%에 가까워진다.',
            'y=100%가 되는 양의 x가 있어서 농도는 100%가 될 수 있다.',
            '수직점근선은 x=$water이고, x가 커질수록 y는 50%에 가까워진다.',
          ],
          explanation: _radEx(
            'y=100−$rem/(x+$water), x>0',
            '분자를 분모에 맞추면 $expression=100−$rem/(x+$water)${_jo(water, '이야', '야')}. '
                'y=50을 넣으면 x=$added${_jo(added, '이', '가')} 나오고, x가 커질수록 뒤의 분수가 0에 가까워져서 y는 100에 가까워져. '
                'x=−$water에서는 분모가 0이지만 x>0이라 상관없어.',
          ),
          graph: _graphAqp(-rem, -water, 100),
        );
      case 1:
        // 공동 비용: 자연수 조건과 부등식의 해를 함께 묻는다.
        const peopleOptions = [
          20,
          30,
          40,
          50,
          60,
          75,
          90,
          100,
          120,
          150,
          200,
          300,
        ];
        final people = peopleOptions[variant % peopleOptions.length];
        final fee = 3 * people;
        return _mc(
          question:
              '어떤 모임의 버스 대여료는 $fee만 원이고, 입장료는 1인당 2만 원이다. '
              'x명이 참가할 때 한 사람이 내는 금액을 y만 원이라 하자. '
              'x는 $people명 이상인 자연수이고 y=$fee/x+2일 때, 다음 설명 중 옳은 것은?',
          correct: 'y≤5를 만족하는 최소의 x는 $people이다.',
          distractors: [
            'y≤5를 만족하는 최소의 x는 ${people - 5}이다.',
            'x가 커질수록 y는 2보다 작아진다.',
            'x=0에서도 y의 값이 정해지므로 정의역에 포함된다.',
            'x가 커질수록 y는 무한히 커진다.',
          ],
          explanation: _radEx(
            'y=$fee/x+2, x≥$people',
            'y≤5에 넣으면 $fee/x+2≤5, 즉 $fee/x≤3이야. '
                'x>0이라 x≥$people이고, 최솟값은 $people${_jo(people, '이야', '야')}. '
                'x가 커질수록 y는 2에 가까워지지만 2보다 작아지지는 않아.',
          ),
          graph: _graphAqp(fee, 0, 2),
        );
      case 2:
        // 속력과 소요 시간: 반비례량에 고정 시간이 더해지는 상황이다.
        const distances = [
          90,
          100,
          120,
          140,
          160,
          180,
          210,
          240,
          270,
          300,
          360,
          420,
        ];
        final distance = distances[variant % distances.length];
        final rest = 1 + variant % 3;
        final limit = rest + 2;
        final minSpeed = distance ~/ (limit - rest);
        return _mc(
          question:
              '자동차가 ${distance}km를 시속 x km로 달리고, 출발 전 준비 시간으로 $rest시간이 걸린다. '
              '전체 소요 시간을 y시간이라 하면 y=$distance/x+$rest (x>0)이다.\n'
              '전체 소요 시간이 $limit시간 이하가 되기 위한 속력의 조건으로 옳은 것은?',
          correct: 'x≥$minSpeed',
          distractors: ['x≤$minSpeed', 'x>$rest', 'x<$minSpeed', '모든 양의 실수 x'],
          explanation: _radEx(
            '$distance/x+$rest≤$limit',
            '전체 시간이 $limit시간 이하라서 $distance/x+$rest≤$limit${_jo(limit, '이야', '야')}. '
                'x>0에서 $distance/x≤${limit - rest}이니까 x≥$minSpeed${_jo(minSpeed, '이야', '야')}. '
                '속력이 커질수록 전체 시간은 $rest시간에 가까워져.',
          ),
          graph: _graphAqp(distance, 0, rest),
        );
      default:
        // 제작 비용: 고정비와 개당 변동비를 합친 평균 비용 문제이다.
        const setups = [
          12000,
          15000,
          18000,
          20000,
          24000,
          30000,
          36000,
          42000,
          48000,
          54000,
          60000,
          72000,
        ];
        final setup = setups[variant % setups.length];
        const unit = 300;
        const target = 600;
        final minCount = setup ~/ (target - unit);
        return _mc(
          question:
              '상품을 x개 제작할 때 고정 비용은 $setup원, 상품 1개당 추가 비용은 $unit원이다. '
              '상품 1개당 평균 비용을 y원이라 하면 y=$setup/x+$unit (x는 자연수)이다.\n'
              '평균 비용이 $target원 이하가 되기 위한 x의 최솟값은?',
          correct: '$minCount개',
          distractors: [
            '${minCount - 10}개',
            '${minCount + 10}개',
            '${minCount * 2}개',
            '$unit개',
          ],
          explanation: _radEx(
            '$setup/x+$unit≤$target',
            '평균 비용 조건을 세우면 $setup/x+$unit≤$target${_jo(target, '이야', '야')}. '
                '$setup/x≤${target - unit}이고 x>0이라 x≥$minCount, 그래서 최솟값은 $minCount개야. '
                'x가 커질수록 평균 비용은 $unit원에 가까워져.',
          ),
          graph: _graphAqp(setup, 0, unit),
        );
    }
  }

  MathProblem _ratComprehensive(int index) {
    // 매번 수를 바꿔 내는 종합 문항: 기본형·점근선·절편·사분면·통분·겹침·
    // 역함수·교점·m 조건·부분분수를 고르게 섞는다.
    final kind = index % 10;
    final v = index ~/ 10 + _random.nextInt(6);
    switch (kind) {
      case 0:
        const ks = [6, -4, 8, -6, 3, -2, 5, -8];
        final k = ks[v % ks.length];
        final quad = k > 0 ? '제1·3사분면' : '제2·4사분면';
        final other = k > 0 ? '제2·4사분면' : '제1·3사분면';
        return _mc(
          question: 'y=$k/x의 설명으로 옳은 것은?',
          correct: '${_ro('xy=$k')} 일정하고 $quad을 지난다',
          distractors: [
            '${_ro('xy=$k')} 일정하고 $other을 지난다',
            '점근선은 x=$k, y=0이다',
            '모든 실수 x에서 정의된다',
            '원점 (0, 0)을 지난다',
          ],
          explanation: _radEx(
            'xy=$k',
            '양변에 x를 곱하면 xy=$k${_jo(k, '이야', '야')}. '
                '$k${k > 0 ? '>0이라 x, y의 부호가 같아서 $quad' : '<0이라 x, y의 부호가 달라서 $quad'}을 지나.',
          ),
          graph: _graphAqp(k, 0, 0, showFormula: false),
        );
      case 1:
        const as = [2, -3, 4, -1, 3, -2];
        const cs = [(3, -1), (-2, 1), (1, 4), (4, 2), (-3, -2), (2, -3)];
        final a = as[v % as.length];
        final (p, q) = cs[(v + 1) % cs.length];
        final f = _fmtAqp(a, p, q);
        return _mc(
          question: 'y=$f의 점근선으로 옳은 것은?',
          correct: '수직점근선 x=$p, 수평점근선 y=$q',
          distractors: [
            '수직점근선 x=${-p}, 수평점근선 y=$q',
            '수직점근선 x=$q, 수평점근선 y=$p',
            '수직점근선 x=$p, 수평점근선 y=${-q}',
            '수직점근선 x=0, 수평점근선 y=0',
          ],
          explanation: _radEx(
            'x=$p, y=$q',
            '분모가 0이 되는 x=$p${_jo(p, '이', '가')} 수직점근선, 뒤에 더한 $q${_jo(q, '이', '가')} 수평점근선이야.',
          ),
          graph: _graphAqp(a, p, q, showFormula: false),
        );
      case 2:
        const sets = [
          (2, 1, 1),
          (3, 1, -1),
          (4, 2, -1),
          (2, -1, 1),
          (6, -3, 1),
          (-6, 2, 1),
        ];
        final (a, p, q) = sets[v % sets.length];
        final f = _fmtAqp(a, p, q);
        final xi = p - a ~/ q;
        final yi = q - a ~/ p;
        return _mc(
          question: 'y=$f의 x절편과 y절편으로 옳은 것은?',
          correct: 'x절편 ($xi, 0), y절편 (0, $yi)',
          distractors: [
            'x절편 ($yi, 0), y절편 (0, $xi)',
            'x절편 (${-xi}, 0), y절편 (0, ${-yi})',
            'x절편 ($p, 0), y절편 (0, $q)',
            '두 절편이 모두 없다',
          ],
          explanation: _radEx(
            'y=0, x=0 대입',
            'y=0을 넣으면 x=$xi, x=0을 넣으면 y=$yi${_jo(yi, '이야', '야')}. '
                '절편은 점근선 위치가 아니라 직접 대입해서 구해.',
          ),
          graph: _graphAqp(a, p, q, showFormula: false),
        );
      case 3:
        const ps = [1, 2, -1, 3];
        const qs = [2, 3, 1, 4];
        final p = ps[v % ps.length];
        final q = qs[(v + 1) % qs.length];
        final t = p + 2;
        final bound = -2 * q;
        return _mc(
          question: 'y=a/${_xpar(p)}+$q 위의 x=$t인 점이 제1사분면에 있기 위한 a의 조건은?',
          correct: 'a>$bound',
          distractors: [
            'a<$bound',
            'a≥${bound + 1}',
            'a>${-q}',
            'a와 관계없이 항상 성립',
          ],
          explanation: _radEx(
            'a/2+$q>0',
            'x=$t>0이니까 y>0이기만 하면 제1사분면이야. '
                'x=$t${_rEul(t)} 넣으면 y=a/2+$q이고, 이 값이 양수이려면 a>$bound${_jo(bound, '이야', '야')}.',
          ),
          graph: _graphAqp(2, p, q, showFormula: false),
        );
      case 4:
        const bs = [1, 3, -1, 5, 2, -3];
        const ps = [3, 1, 2, 4, -1, -2];
        final b = bs[v % bs.length];
        final p = ps[(v + 2) % ps.length];
        final r = b + 2 * p;
        final rr = r == 0 ? 1 : r;
        final bb = rr - 2 * p;
        final num = '2x${_plus(bb)}';
        return _mc(
          question: 'y=($num)/${_xpar(p)}을 y=a/(x−p)+q 꼴로 바꾼 것은?',
          correct: 'y=${_fmtAqp(rr, p, 2)}',
          distractors: [
            'y=${_fmtAqp(2, p, rr)}',
            'y=${_fmtAqp(rr, -p, 2)}',
            'y=${_fmtAqp(bb, p, 2)}',
            'y=${_fmtAqp(rr, p, 0)}',
          ],
          explanation: _radEx(
            '$num=2${_xpar(p)}${_plus(rr)}',
            '분자를 ${_ro('2${_xpar(p)}${_plus(rr)}')} 나누어 쓰면 y=${_fmtAqp(rr, p, 2)}${_jo(2, '이야', '야')}. '
                '거꾸로 이 식을 통분하면 원래 식으로 돌아와.',
          ),
          graph: _graphAqp(rr, p, 2, showFormula: false),
        );
      case 5:
        const as = [2, -3, 4, 1, -2, 3];
        final a = as[v % as.length];
        final p = 1 + v % 3;
        final q = 2 + v % 2;
        final p2 = p + 3;
        final q2 = q - 4;
        return _mc(
          question: 'y=${_fmtAqp(a, p, q)}을 평행이동해서 완전히 겹칠 수 있는 식은?',
          correct: 'y=${_fmtAqp(a, p2, q2)}',
          distractors: [
            'y=${_fmtAqp(a + (a > 0 ? 1 : -1), p2, q2)}',
            'y=${_fmtAqp(-a, p2, q2)}',
            'y=${_fmtAqp(2 * a, p, q)}',
            'y=${_fmtAqp(-a, p, q)}',
          ],
          explanation: _radEx(
            'a=$a 같음',
            '평행이동은 점근선 x=p, y=q만 옮기고 a는 그대로 둬. '
                'a=$a${_jo(a, '이', '가')} 같은 식만 완전히 겹칠 수 있어.',
          ),
          graph: _graphAqp(a, p2, q2, showFormula: false),
        );
      case 6:
        const as = [2, 3, -1, 4, -2, 5];
        final a = as[v % as.length];
        final c = 1 + v % 4;
        final f = _fmtAqp(a, c, c);
        return _mc(
          question: 'y=$f의 그래프가 역함수의 그래프와 일치하는 이유는?',
          correct: '두 점근선의 교점 ($c, $c)${_jo(c, '이', '가')} 직선 y=x 위에 있기 때문',
          lockChoices: true,
          distractors: [
            'a=$a이기 때문',
            '그래프가 y축에 대칭이기 때문',
            '그래프가 원점을 지나기 때문',
            '점근선이 하나뿐이기 때문',
          ],
          explanation: _radEx(
            'p=q=$c',
            '역함수는 그래프를 y=x에 대칭이동한 거야. 중심 ($c, $c)${_jo(c, '이', '가')} y=x 위에 있으면 대칭이동해도 제자리라서 일치해.',
          ),
          graph: _graphAqp(a, c, c, showFormula: false),
        );
      case 7:
        const rs = [1, 2, 3];
        final r = rs[v % rs.length];
        final k = r * r;
        return _mc(
          question: 'y=$k/x와 y=x의 교점은?',
          correct: '(−$r, −$r), ($r, $r)',
          distractors: [
            '(0, 0) 한 점',
            '교점이 없다',
            '($r, $r) 한 점',
            '(−$r, $r), ($r, −$r)',
          ],
          explanation: _radEx(
            '$k/x=x',
            '두 식을 같게 놓으면 x²=$k${_jo(k, '이라서', '라서')} x=±$r${_jo(r, '이야', '야')}. '
                'y=x에 넣으면 두 교점이 나와.',
          ),
          graph: _graphAqp(k, 0, 0, showFormula: false),
        );
      case 8:
        const ks = [1, -2, 3, -4, 5, -3];
        final k = ks[v % ks.length];
        final cond = k > 0 ? 'm>0' : 'm<0';
        return _mc(
          question: 'y=$k/x와 y=mx가 서로 다른 두 점에서 만나기 위한 m의 조건은?',
          correct: cond,
          distractors: [k > 0 ? 'm<0' : 'm>0', 'm=0', 'm≠0', '모든 실수 m'],
          lockChoices: true,
          explanation: _radEx(
            'mx²=$k',
            '두 식을 같게 놓으면 mx²=$k${_jo(k, '이야', '야')}. '
                'x²=$k/m이 양수여야 해가 두 개라서 $cond야.',
          ),
          graph: _graphAqp(k, 0, 0, showFormula: false),
        );
      default:
        final r = 1 + v % 4;
        final s = r + 1;
        final c = 1 + (v ~/ 4) % 3;
        return _mc(
          question: '$c/(${_xpar(r)}${_xpar(s)})를 부분분수로 바르게 나타낸 것은?',
          correct: '$c/${_xpar(s)}−$c/${_xpar(r)}',
          distractors: [
            '$c/${_xpar(r)}−$c/${_xpar(s)}',
            '$c/${_xpar(r)}+$c/${_xpar(s)}',
            '1/${_xpar(s)}−1/${_xpar(r)}',
            '${c * 2}/${_xpar(s)}−$c/${_xpar(r)}',
          ],
          explanation: _radEx(
            '1/(AB)=(1/(B−A))(1/A−1/B)',
            '두 분모의 차가 1이라서 $c/(${_xpar(r)}${_xpar(s)})=$c/${_xpar(s)}−$c/${_xpar(r)}${_jo(r, '이야', '야')}. '
                '오른쪽을 통분하면 원래 식이 돼서 확인할 수 있어.',
          ),
        );
    }
  }

  /// 음수는 −로, 식 안에 들어갈 음수는 괄호로 감싼다.
  String _rsg(int v) => v < 0 ? '−${-v}' : '$v';
  String _rpar(int v) => v < 0 ? '(−${-v})' : '$v';

  /// 수 뒤에 붙는 조사: 끝자리 읽기의 받침(0 영, 1 일, 3 삼, 6 육, 7 칠, 8 팔)으로 고른다.
  bool _rBatchim(int v) => const {0, 1, 3, 6, 7, 8}.contains(v.abs() % 10);
  String _rEul(int v) => _rBatchim(v) ? '을' : '를';
  String _rIga(int v) => _rBatchim(v) ? '이' : '가';
  String _rIeyo(int v) => _rBatchim(v) ? '이야' : '야';

  /// H-FN-04 기본형 y=a/x: 점근선·원점·사분면·정의역·대입·a 구하기.
  MathProblem _ratBaseKx(int index) {
    final a = const [2, 3, 4, 6][_random.nextInt(4)];
    final sign = _random.nextBool() ? 1 : -1;
    final sa = sign * a;
    switch (index % 6) {
      case 0:
        return _mc(
          question: 'y=${_rsg(sa)}/x 의 그래프의 점근선은?',
          correct: 'x=0, y=0',
          distractors: ['x=$a, y=0', 'x=0, y=$a', 'x=$a, y=$a', 'x=${-a}, y=0'],
          explanation: DualPaneText.encode(
            '점근선 x=0, y=0',
            'x=0은 분모를 0으로 만들어 넣을 수 없고, x에 어떤 수를 넣어도 y는 0이 되지 않아. '
                '그래서 곡선은 두 좌표축에 다가가기만 하고, 점근선은 x=0, y=0이야.',
          ),
        );
      case 1:
        return _mc(
          question: 'y=${_rsg(sa)}/x 의 그래프에 대한 설명으로 옳은 것은?',
          correct: '원점을 지나지 않는다',
          distractors: [
            '원점을 지난다',
            'x=0일 때 y=0이다',
            'y의 값이 0이 될 수 있다',
            '정의역은 실수 전체이다',
          ],
          explanation: DualPaneText.encode(
            'x=0은 넣을 수 없음',
            '원점을 지나려면 x=0을 넣을 수 있어야 해. '
                '그런데 x=0은 분모를 0으로 만들어 정의역에서 빠지니, 곡선은 원점을 지나지 않아.',
          ),
        );
      case 2:
        final quadrant = sign > 0 ? '제1사분면, 제3사분면' : '제2사분면, 제4사분면';
        final others = [
          '제1사분면, 제3사분면',
          '제2사분면, 제4사분면',
          '제1사분면, 제2사분면',
          '제3사분면, 제4사분면',
          '제1사분면, 제4사분면',
        ]..remove(quadrant);
        return _mc(
          question: 'y=${_rsg(sa)}/x 의 그래프가 지나는 사분면은?',
          correct: quadrant,
          distractors: others,
          explanation: DualPaneText.encode(
            sign > 0 ? 'xy=$a>0 → 부호가 같음' : 'xy=−$a<0 → 부호가 반대',
            sign > 0
                ? 'xy=$a>0이라서 x와 y의 부호가 같아. '
                      '그래서 x>0이면 y>0, x<0이면 y<0이라 제1사분면과 제3사분면에 있어.'
                : 'xy=−$a<0이라서 x와 y의 부호가 반대야. '
                      '그래서 x<0이면 y>0, x>0이면 y<0이라 제2사분면과 제4사분면에 있어.',
          ),
        );
      case 3:
        return _mc(
          question: 'y=${_rsg(sa)}/x 의 정의역은?',
          correct: 'x≠0인 실수 전체',
          distractors: ['실수 전체', 'x>0인 실수 전체', 'x≠$a인 실수 전체', 'x≥0인 실수 전체'],
          explanation: DualPaneText.encode(
            '분모 x≠0',
            '분모가 0이 되면 계산할 수 없어. '
                '분모 x를 0으로 만드는 x=0만 빼면 되니까 정의역은 x≠0인 실수 전체야.',
          ),
        );
      case 4:
        final big = const [6, 8, 12][_random.nextInt(3)];
        final divisors = [
          for (var d = 2; d < big; d++)
            if (big % d == 0) d,
        ];
        final sb = sign * big;
        final x =
            (_random.nextBool() ? 1 : -1) *
            divisors[_random.nextInt(divisors.length)];
        final y = sb ~/ x;
        return _mc(
          question: 'y=${_rsg(sb)}/x 에서 x=${_rsg(x)} 일 때 y의 값은?',
          correct: _rsg(y),
          distractors: [_rsg(-y), _rsg(sb * x), _rsg(y + 1), _rsg(y - 1)],
          explanation: DualPaneText.encode(
            'x=${_rsg(x)} 대입',
            'x=${_rsg(x)}${_rEul(x)} 넣으면 y=${_rsg(sb)}/${_rpar(x)}=${_rsg(y)}${_rIeyo(y)}. '
                '그래서 곡선은 점 (${_rsg(x)}, ${_rsg(y)})${_rEul(y)} 지나.',
          ),
          graph: _graphAqp(sb, 0, 0),
        );
      default:
        final x = (_random.nextBool() ? 1 : -1) * (2 + _random.nextInt(3));
        final y = (_random.nextBool() ? 1 : -1) * (2 + _random.nextInt(3));
        final k = x * y;
        final added = x + y != 0 ? x + y : y - x;
        return _mc(
          question:
              'y=a/x 의 그래프가 점 (${_rsg(x)}, ${_rsg(y)})${_rEul(y)} 지날 때, 상수 a의 값은?',
          correct: _rsg(k),
          distractors: [_rsg(-k), _rsg(added), _rsg(k + 1), _rsg(k - 1)],
          explanation: DualPaneText.encode(
            'xy=a',
            '점이 곡선 위에 있으니 x=${_rsg(x)}, y=${_rsg(y)}${_rEul(y)} 넣어도 식이 맞아야 해. '
                'y=a/x에서 xy=a이므로 a=${_rpar(x)}×${_rpar(y)}=${_rsg(k)}${_rIeyo(k)}.',
          ),
          graph: _graphAqp(k, 0, 0, showFormula: false),
        );
    }
  }

  /// H-FN-04 기본형 y=a/x: a의 크기와 부호가 바꾸는 것.
  MathProblem _ratScaleA(int index) {
    final a = 2 + _random.nextInt(5); // 2..6
    switch (index % 6) {
      case 0:
        return _mc(
          question: 'y=$a/x 의 그래프를 y=1/x 의 그래프와 비교한 설명으로 옳은 것은?',
          correct: '원점에서 더 멀리 벌어진다',
          distractors: [
            '원점에 더 가까이 붙는다',
            '오른쪽으로 $a만큼 이동한다',
            '위쪽으로 $a만큼 이동한다',
            '제2·4사분면으로 옮겨 간다',
          ],
          explanation: DualPaneText.encode(
            'x=1 → 1과 $a',
            'x=1을 넣으면 y=1/x는 1, y=$a/x는 $a${_rIeyo(a)}. '
                '같은 x에서 |y|가 $a배라서 곡선이 원점에서 더 멀리 벌어지고, 점근선은 그대로야.',
          ),
          graph: _graphAqp(a, 0, 0),
        );
      case 1:
        final pool = [1, 2, 3, 4, 5, 6]..shuffle(_random);
        final picked = pool.take(5).toList();
        final best = picked.reduce(max);
        String curve(int v) => 'y=${_rsg((_random.nextBool() ? 1 : -1) * v)}/x';
        final correct = curve(best);
        return _mc(
          question: '다음 중 그래프가 원점에서 가장 멀리 벌어진 것은?',
          correct: correct,
          distractors: [
            for (final v in picked)
              if (v != best) curve(v),
          ],
          explanation: DualPaneText.encode(
            '|y|=|a|/|x|',
            '같은 x에서 |y|=|a|/|x|라서 |a|가 클수록 더 멀리 벌어져. '
                '|a|가 가장 큰 $correct가 정답이고, a의 부호는 방향만 바꿔.',
          ),
        );
      case 2:
        final m = 2 + _random.nextInt(2);
        return _mc(
          question: 'y=a/x 에서 a를 $m배로 바꾸면, 같은 x에서 |y|는 어떻게 되는가?',
          correct: '$m배가 된다',
          distractors: [
            '1/$m배가 된다',
            '변하지 않는다',
            '${m * m}배가 된다',
            '${m + 1}배가 된다',
          ],
          explanation: DualPaneText.encode(
            '|y|=|a|/|x|',
            'x가 같으면 |y|=|a|/|x|는 |a|에 비례해. '
                '그래서 a를 $m배 하면 |y|도 $m배가 되고, 곡선이 원점에서 더 멀리 벌어져.',
          ),
        );
      case 3:
        final sign = _random.nextBool() ? 1 : -1;
        final rest = [1, 2, 3, 4, 5, 6]
          ..remove(a)
          ..shuffle(_random);
        return _mc(
          question: '다음 중 그래프가 y=${_rsg(sign)}/x 와 같은 사분면에 있는 것은?',
          correct: 'y=${_rsg(sign * a)}/x',
          distractors: [for (final v in rest.take(4)) 'y=${_rsg(-sign * v)}/x'],
          explanation: DualPaneText.encode(
            sign > 0 ? 'a>0 → 제1·3사분면' : 'a<0 → 제2·4사분면',
            sign > 0
                ? '곡선이 놓이는 사분면은 a의 부호가 정해. '
                      'y=1/x는 a>0이라 제1·3사분면이니, a가 양수인 y=$a/x가 같은 사분면에 있어.'
                : '곡선이 놓이는 사분면은 a의 부호가 정해. '
                      'y=−1/x는 a<0이라 제2·4사분면이니, a가 음수인 y=−$a/x가 같은 사분면에 있어.',
          ),
        );
      case 4:
        final sign = _random.nextBool() ? 1 : -1;
        final sa = sign * a;
        return _mc(
          question: '점 (1, ${_rsg(sa)})${_rEul(sa)} 지나는 y=a/x 꼴의 그래프는?',
          correct: 'y=${_rsg(sa)}/x',
          distractors: [
            'y=${_rsg(-sa)}/x',
            'y=${_rsg(sign)}/x',
            'y=${_rsg(sa * 2)}/x',
            'y=${_rsg(sa + sign)}/x',
          ],
          explanation: DualPaneText.encode(
            'x=1 → y=a',
            'y=a/x에 x=1을 넣으면 y=a야. '
                '점 (1, ${_rsg(sa)})${_rEul(sa)} 지나는 건 a=${_rsg(sa)}일 때뿐이니, 그래프는 y=${_rsg(sa)}/x야.',
          ),
        );
      default:
        final b = 3 + _random.nextInt(3); // 3..5
        final c = 1 + _random.nextInt(b - 1);
        return _mc(
          question:
              'y=a/x (a>0) 의 그래프가 y=$b/x 의 그래프보다 원점에 더 가깝게 붙어 있다. '
              'a의 값이 될 수 있는 것은?',
          correct: '$c',
          distractors: ['$b', '${b + 1}', '${b + 2}', '−$c'],
          explanation: DualPaneText.encode(
            '0<a<$b',
            '원점에서 벌어진 정도는 |a|가 정해. '
                'a>0이면서 y=$b/x보다 덜 벌어지려면 a는 0보다 크고 $b보다 작아야 하니 a=$c${_rIga(c)} 될 수 있어.',
          ),
        );
    }
  }

  /// (mx+n)/(x-p) = m + rem/(x-p), rem = n + m·p.
  MathProblem _ratDivideItem(int kind) {
    final m = 1 + _random.nextInt(4);
    var rem = 1 + _random.nextInt(5);
    if (rem == m) rem = m == 4 ? 5 : m + 1;
    var pv = 1 + _random.nextInt(4);
    if (pv == m) pv = pv == 4 ? 1 : pv + 1;
    final n = rem - m * pv;
    final numStr = '${_cx(m)}x${n > 0 ? '+$n' : (n < 0 ? '$n' : '')}';
    final given = '($numStr)/(x-$pv)';
    final standard = '$m+$rem/(x-$pv)';
    if (kind == 0) {
      return _mc(
        question: '$given 를 표준형으로 고치면?',
        correct: standard,
        distractors: [
          '$rem+$m/(x-$pv)',
          '$rem/(x-$pv)',
          '$m+$rem/(x+$pv)',
          '$m-$rem/(x-$pv)',
        ],
        explanation: _radEx(
          '몫 $m, 나머지 $rem',
          '나누면 $given=$standard${_jo(pv, '이야', '야')}. q=$m, a=$rem이고 수직점근선은 x=$pv${_rIeyo(pv)}.',
        ),
        graph: _graphAqp(rem, pv, m, showFormula: false),
      );
    }
    final yAlt = m + 1 == rem ? m + 2 : m + 1;
    return _mc(
      question: '$given 의 수평점근선은?',
      correct: 'y=$m',
      distractors: ['y=$rem', 'x=$pv', 'y=$yAlt', 'x=$m'],
      explanation: _radEx(
        '표준형 $standard',
        '나누면 $standard${_jo(pv, '이야', '야')}. 수평점근선은 y=$m이고 치역은 y≠$m${_rIeyo(m)}.',
      ),
      graph: _graphAqp(rem, pv, m, showFormula: false),
    );
  }

  MathProblem _ratAsymptote(int index) {
    const as = [2, -3, 1, -2, 3, -1, 4, -4];
    const centers = [(1, 2), (-1, 0), (2, -1), (0, 1), (-2, 3), (3, -2)];
    final a = as[index % as.length];
    final (p, q) = centers[(index ~/ 5 + index) % centers.length];
    final f = _fmtAqp(a, p, q);
    switch (index % 5) {
      case 0:
        return _mc(
          question: 'y=$f 의 점근선 쌍으로 옳은 것은?',
          correct: 'x=$p, y=$q',
          distractors: [
            'x=${-p}, y=$q',
            'x=$p, y=${-q}',
            'x=$q, y=${p == q ? p + 1 : p}',
            'x=$a, y=$q',
          ],
          explanation: _radEx(
            '점근선 x=$p, y=$q',
            '분모가 0이 되는 x=$p${_jo(p, '이', '가')} 수직점근선이고, 뒤에 더한 $q${_jo(q, '이', '가')} 수평점근선이야. '
                'a는 곡선의 방향과 벌어진 정도만 바꿔.',
          ),
          graph: _graphAqp(a, p, q, showFormula: false),
        );
      case 1:
        return _mc(
          question: 'y=$f 의 수직점근선과 수평점근선의 교점은?',
          correct: '($p, $q)',
          distractors: ['($q, $p)', '(${-p}, $q)', '($p, ${-q})', '(0, 0)'],
          explanation: _radEx(
            '중심 ($p, $q)',
            '두 점근선 x=$p, y=$q${_jo(q, '이', '가')} 만나는 점이 중심이야. '
                '중심은 그래프 위의 점이 아니라 대칭의 기준점이야.',
          ),
          graph: _graphAqp(a, p, q, showFormula: false),
        );
      case 2:
        return _ratDivideItem(0);
      case 3:
        final other = p == q ? q + 2 : p;
        return _mc(
          question: 'y=$f 의 치역으로 옳은 것은?',
          correct: 'y≠$q',
          distractors: ['y>$q', 'y<$q', 'y≠$other', 'y=$q'],
          explanation: _radEx(
            '수평점근선 y=$q',
            'y=$f에서 뒤의 분수는 0이 될 수 없어서 y는 $q${_jo(q, '이', '가')} 될 수 없어. '
                '그래서 치역은 y≠$q${_jo(q, '이야', '야')}.',
          ),
          graph: _graphAqp(a, p, q, showFormula: false),
        );
      default:
        return _ratDivideItem(1);
    }
  }

  String _factor(int root) {
    if (root == 0) return 'x';
    if (root > 0) return '(x-$root)';
    return '(x+${-root})';
  }

  String _quadratic(int a, int b, int c) {
    final terms = <String>[];
    if (a != 0) {
      terms.add(
        a == 1
            ? 'x²'
            : a == -1
            ? '−x²'
            : '${a}x²',
      );
    }
    if (b != 0) {
      final sign = b > 0 ? '+' : '−';
      final value = b.abs() == 1 ? 'x' : '${b.abs()}x';
      terms.add('$sign$value');
    }
    if (c != 0) {
      terms.add(c > 0 ? '+$c' : '−${c.abs()}');
    }
    if (terms.isEmpty) return '0';
    final joined = terms.join();
    // 첫 항의 + 는 쓰지 않는다 (예: +2x−1 → 2x−1).
    return joined.startsWith('+') ? joined.substring(1) : joined;
  }

  String _frac(String numer, int u, int v) {
    final n = numer.trim();
    // 분자가 수 하나면 괄호 없이 쓴다: (3)/((x−2)(x−1)) → 3/((x−2)(x−1))
    final bare = RegExp(r'^[−-]?\d+$').hasMatch(n);
    return '${bare ? n : '($n)'}/(${_factor(u)}${_factor(v)})';
  }

  /// 두 분수식을 하나의 수식으로 표시할 때는 각 분수를 독립된 항으로
  /// 묶는다. 공백 없이 `…/…−…/…`처럼 이어 쓰면 수식 렌더러가 두 번째
  /// 항의 부호를 분자에 포함된 단항 부호로 오인할 수 있다.
  String _rationalBinary({
    required String leftNumerator,
    required String leftDenominator,
    required String operator,
    required String rightNumerator,
    required String rightDenominator,
  }) =>
      '${_rationalPart(leftNumerator, leftDenominator)} $operator '
      '${_rationalPart(rightNumerator, rightDenominator)}';

  String _rationalPart(String numerator, String denominator) {
    String group(String value) {
      final trimmed = value.trim();
      // 이미 하나의 괄호 묶음인 인수(x−a)는 그대로 두고,
      // 두 인수의 곱처럼 여러 덩어리인 분모만 한 번 더 감싼다.
      final singleGroup = RegExp(r'^\([^()]*\)$').hasMatch(trimmed);
      return singleGroup ? trimmed : '($trimmed)';
    }

    // 분자가 수 하나(또는 x 하나)면 괄호 없이 쓴다: (1)/(x−3) → 1/(x−3)
    final bare = RegExp(r'^(\d+|x)$').hasMatch(numerator.trim());
    return '${bare ? numerator.trim() : group(numerator)}/${group(denominator)}';
  }

  (int, int) _twoPoles() {
    final u = 1 + _random.nextInt(4);
    var v = 1 + _random.nextInt(4);
    if (v == u) v = u == 4 ? 1 : u + 1;
    return (u, v);
  }

  MathProblem _ratArith(int index, {String? typeId}) {
    final poles = _twoPoles();
    final u = poles.$1;
    final v = poles.$2;
    final selected = RationalAdditionPractice.parseTypeIds(typeId);
    final caseIndex = selected.isEmpty
        ? index % RationalAdditionPractice.types.length
        : RationalAdditionPractice.caseIndex(
            selected[(index - 1) % selected.length],
          );
    switch (caseIndex) {
      case 0:
        final numer = _quadratic(2, 3 - u - v, -v - 2 * u);
        final correct = _frac(numer, u, v);
        return _mc(
          question:
              '${_rationalBinary(leftNumerator: 'x+1', leftDenominator: _factor(u), operator: '+', rightNumerator: 'x+2', rightDenominator: _factor(v))} 를 통분하면? (x≠$u, x≠$v)',
          correct: correct,
          distractors: [
            _frac(_quadratic(2, 3 - u - v, v + 2 * u), u, v),
            _frac(_quadratic(1, 3 - u - v, -v - 2 * u), u, v),
            _frac(_quadratic(-2, 3 - u - v, -v - 2 * u), u, v),
            '($numer)/${_factor(u)}',
          ],
          explanation: _radEx(
            correct,
            '분모를 ${_ro('${_factor(u)}${_factor(v)}')} 맞춰. '
            '분자는 ${_j('(x+1)${_factor(v)}+(x+2)${_factor(u)}', '을', '를')} 전개한 $numer${_jo(numer, '이야', '야')}. '
            'x=$u, x=$v는 원래 분모가 0이라 빼야 해.',
          ),
        );
      case 1:
        // (x+1)(x−v)−(x+2)(x−u) = (u−v−1)x + (2u−v)
        final numer = _quadratic(0, u - v - 1, 2 * u - v);
        final correct = _frac(numer, u, v);
        return _mc(
          question:
              '${_rationalBinary(leftNumerator: 'x+1', leftDenominator: _factor(u), operator: '−', rightNumerator: 'x+2', rightDenominator: _factor(v))} 를 통분하면? (x≠$u, x≠$v)',
          correct: correct,
          distractors: [
            // 뒤 항의 부호를 하나만 바꾼 실수들
            _frac(_quadratic(0, u - v + 1, 2 * u - v), u, v),
            _frac(_quadratic(0, u - v - 1, -2 * u - v), u, v),
            _frac(_quadratic(2, 3 - u - v, -v - 2 * u), u, v),
            _frac(_quadratic(0, -1, v - 2 * u), u, v),
          ],
          explanation: _radEx(
            correct,
            '분자는 ${_j('(x+1)${_factor(v)}−(x+2)${_factor(u)}', '을', '를')} 계산한 $numer${_jo(numer, '이야', '야')}. '
            '분모는 ${_factor(u)}${_factor(v)}이고, x=$u, x=$v는 빼야 해.',
          ),
        );
      case 2:
        final correct = '2/${_factor(u)}';
        return _mc(
          question:
              '${_rationalBinary(leftNumerator: _factor(v), leftDenominator: '${_factor(u)}${_factor(v)}', operator: '+', rightNumerator: '1', rightDenominator: _factor(u))} 를 간단히 하면?',
          correct: correct,
          distractors: [
            '2/${_factor(v)}',
            '1/${_factor(u)}',
            '${_factor(v)}/${_factor(u)}',
            '1',
          ],
          explanation: _radEx(
            correct,
            '첫 번째 분수에서 ${_j(_factor(v), '이', '가')} 약분되어 ${_j('1/${_factor(u)}', '이', '가')} 돼. '
            '두 항을 더하면 ${_j(correct, '이야', '야')}. '
            '단 x=$u, x=$v는 원래 분모가 0이라 빼야 해.',
          ),
        );
      case 3:
        // (x+1)+(x−v) = 2x+(1−v)
        final numerator = _quadratic(0, 2, 1 - v);
        final correct = _frac(numerator, u, v);
        return _mc(
          question:
              '${_rationalBinary(leftNumerator: 'x+1', leftDenominator: '${_factor(u)}${_factor(v)}', operator: '+', rightNumerator: '1', rightDenominator: _factor(u))} 를 통분하면?',
          correct: correct,
          distractors: [
            _frac(_quadratic(0, 2, 1 + v), u, v),
            _frac(_quadratic(0, 1, 1), u, v),
            '2/${_factor(u)}',
            _frac(_quadratic(0, 2, 1 - u), u, v),
          ],
          explanation: _radEx(
            correct,
            '분모를 ${_ro('${_factor(u)}${_factor(v)}')} 맞추면 분자는 '
            '(x+1)+${_factor(v)}=$numerator${_jo(numerator, '이야', '야')}. '
            '이 분자는 ${_factor(u)}${_jo(u, '이나', '나')} ${_ro(_factor(v))} 약분되지 않아서 그대로 둬.',
          ),
        );
      case 4:
        return _mc(
          question: '1/${_factor(u)}+2/${_factor(v)} 에서 제외해야 하는 x는?',
          correct: '$u 와 $v',
          distractors: ['$u 만', '$v 만', '0 만', '${u + v} 만'],
          explanation: _radEx(
            'x≠$u, x≠$v',
            '두 분모가 0이 되는 x=$u, x=$v${_jo(v, '을', '를')} 모두 빼야 해. 통분한 뒤에도 이 조건은 그대로야.',
          ),
        );
      default:
        // (x−v)+2(x−u) = 3x−(v+2u)
        final numer = _quadratic(0, 3, -v - 2 * u);
        return _mc(
          question: '1/${_factor(u)}+2/${_factor(v)} 의 통분한 분자는?',
          correct: numer,
          distractors: [
            _quadratic(0, 3, -2 * v - u),
            _quadratic(0, 2, -v - u),
            _quadratic(0, 3, v + 2 * u),
            _quadratic(0, 3, -u - v),
          ],
          explanation: _radEx(
            numer,
            '공통분모 ${_factor(u)}${_factor(v)}에 맞추면 분자는 '
            '${_factor(v)}+2${_factor(u)}=$numer${_jo(numer, '이', '가')} 돼.',
          ),
        );
    }
  }

  MathProblem _ratMulDiv(int index, {String? typeId}) {
    final (u, v) = _twoPoles();
    final selected = RationalArithmeticPractice.parseTypeIds(typeId);
    final caseIndex = selected.isEmpty
        ? index % RationalArithmeticPractice.types.length
        : RationalArithmeticPractice.caseIndex(
            selected[(index - 1) % selected.length],
          );
    switch (caseIndex) {
      case 0:
        final w = u == 4 ? 1 : u + 1;
        final correct = '${_factor(u)}/${_factor(w)}';
        return _mc(
          question:
              '${_factor(u)}/${_factor(v)}·${_factor(v)}/${_factor(w)} 를 간단히 하면?',
          correct: correct,
          distractors: [
            '${_factor(v)}/${_factor(w)}',
            '${_factor(u)}/${_factor(v)}',
            '${_factor(w)}/${_factor(u)}',
            '1',
          ],
          explanation: DualPaneText.encode(
            correct,
            '${_factor(v)}가 분자와 분모에서 약분돼. 단 약분하기 전 분모가 0이 되는 x=$v, x=$w는 제외해야 해.',
          ),
        );
      case 1:
        final correct = '((x+1)(x+2))/(${_factor(u)}${_factor(v)})';
        return _mc(
          question: '(x+1)/${_factor(u)}·(x+2)/${_factor(v)} 를 간단히 하면?',
          correct: correct,
          distractors: [
            '(x+1)/${_factor(u)}${_factor(v)}',
            '((x+1)(x+2))/${_factor(u)}',
            '${_factor(u)}${_factor(v)}/((x+1)(x+2))',
            '1',
          ],
          explanation: DualPaneText.encode(
            correct,
            '분자끼리, 분모끼리 곱해. 공통인수가 없으므로 더 약분하지 않아.',
          ),
        );
      case 2:
        final correct = 'x/${_factor(v)}';
        return _mc(
          question:
              '(x/${_factor(u)})÷((x−$v)/${_factor(u)}) 를 간단히 하면? (x≠$u, x≠$v)',
          correct: correct,
          distractors: [
            'x/${_factor(u)}',
            '${_factor(v)}/x',
            '(x−$v)/${_factor(u)}',
            '1',
          ],
          explanation: DualPaneText.encode(
            correct,
            '나누는 식을 뒤집어 곱하면 (x/${_factor(u)})·(${_factor(u)}/(x−$v))가 돼. '
            '${_factor(u)}가 약분되어 $correct가 남아.',
          ),
        );
      case 3:
        final correct = '((x+1)${_factor(v)})/(${_factor(u)}(x+2))';
        return _mc(
          question: '((x+1)/${_factor(u)})÷((x+2)/${_factor(v)}) 를 간단히 하면?',
          correct: correct,
          distractors: [
            '((x+1)${_factor(u)})/(${_factor(v)}(x+2))',
            '((x+2)${_factor(v)})/(${_factor(u)}(x+1))',
            '1',
            '${_factor(u)}/${_factor(v)}',
          ],
          explanation: DualPaneText.encode(
            correct,
            '나누는 분수를 뒤집어 곱하면 (x+1)/${_factor(u)}·${_factor(v)}/(x+2)가 돼. '
            '따라서 분자는 (x+1)${_factor(v)}, 분모는 ${_factor(u)}(x+2)이야.',
          ),
        );
      case 4:
        final correct = '(x+1)/${_factor(u)}';
        return _mc(
          question: '((x−$v)/(${_factor(u)}${_factor(v)}))·(x+1) 를 간단히 하면?',
          correct: correct,
          distractors: [
            '(x+1)/${_factor(v)}',
            '(${_factor(u)}${_factor(v)})/(x+1)',
            'x+1',
            '1/${_factor(u)}',
          ],
          explanation: DualPaneText.encode(
            correct,
            '분모 ${_factor(u)}${_factor(v)}에서 ${_factor(v)}가 약분돼. '
            '남는 식은 (x+1)/${_factor(u)}이야.',
          ),
        );
      default:
        return _mc(
          question: '(x+1)÷((x+1)/${_factor(u)}) 를 간단히 하면?',
          correct: _factor(u),
          distractors: ['1/${_factor(u)}', 'x+1', '${_factor(u)}/(x+1)', '1'],
          explanation: DualPaneText.encode(
            _factor(u),
            '나누는 분수를 뒤집어 (x+1)·${_factor(u)}/(x+1)로 만들면 x+1이 약분돼. '
            '단 원래 분모가 0이 되는 x=$u와, 나누는 식이 0이 되는 x=−1은 제외해야 해.',
          ),
        );
    }
  }

  MathProblem _ratPartial(int index, {String? typeId}) {
    final r = 1 + _random.nextInt(4);
    final s = r + 1;
    final c = 1 + _random.nextInt(3);
    final expr = '$c/(${_factor(r)}${_factor(s)})';
    final split = '-$c/${_factor(r)}+$c/${_factor(s)}';
    final selected = PartialFractionPractice.parseTypeIds(typeId);
    final caseIndex = selected.isEmpty
        ? index % PartialFractionPractice.types.length
        : PartialFractionPractice.typeForId(
            selected[(index - 1) % selected.length],
          ).caseIndex;
    switch (caseIndex) {
      case 0:
        return _mc(
          question: '$expr 를 부분분수로 올바르게 변형한 것은?',
          correct: split,
          distractors: [
            '$c/${_factor(r)}-$c/${_factor(s)}',
            '-$c/${_factor(s)}+$c/${_factor(r)}',
            '$c/${_factor(r)}+$c/${_factor(s)}',
            '1/${_factor(r)}+1/${_factor(s)}',
          ],
          explanation: _radEx(
            split,
            '양변에 ${_j('${_factor(r)}${_factor(s)}', '을', '를')} 곱하고 x=$r, x=$s${_rEul(s)} 대입하면 '
            'A=${-c}, B=$c${_rIga(c)} 돼. 그래서 올바른 부분분수는 $split${_jo(split, '이야', '야')}.',
          ),
        );
      case 1:
        return _mc(
          question: '다음 부분분수 공식 중 옳은 것은? (A≠B, A≠0, B≠0)',
          correct: '1/(AB)=(1/(B−A))·(1/A−1/B)',
          distractors: [
            '1/(AB)=(1/(B+A))·(1/A+1/B)',
            '1/(AB)=(1/(B−A))·(1/A+1/B)',
            '1/(AB)=(1/(A−B))·(1/A−1/B)',
            '1/(AB)=(1/(B−A))·(A−B)',
          ],
          explanation: _radEx(
            '1/(AB)=(1/(B−A))·(1/A−1/B)',
            '괄호 안을 통분하면 (B−A)/(AB)가 되고, 앞의 1/(B−A)와 약분되어 '
                '1/(AB)가 돼. 그래서 이 공식이 맞아.',
          ),
        );
      case 2:
        // 끝항이 1/(1·2), 1/(2·3)과 겹치지 않도록 3 이상에서 끝낸다.
        final r2 = r + 2;
        final s2 = r2 + 1;
        return _mc(
          question: '부분분수의 합 1/(1·2)+1/(2·3)+⋯+1/(${r2}·${s2})의 값은?',
          correct: '1−1/$s2',
          distractors: ['1+1/$s2', '1/$s2', '1−1/$r2', '1/$r2−1/$s2'],
          explanation: _radEx(
            '1−1/$s2',
            '각 항을 1/(k(k+1))=1/k−1/(k+1)로 바꾸면 '
                '(1−1/2)+(1/2−1/3)+⋯+(1/$r2−1/$s2)${_jo(s2, '이', '가')} 돼. '
                '중간 항이 지워져서 1−1/$s2${_rIeyo(s2)}.',
          ),
        );
      case 3:
        return _mc(
          question: '$expr = A/${_factor(r)}+B/${_factor(s)} 일 때 A와 B는?',
          correct: 'A=${-c}, B=$c',
          distractors: ['A=$c, B=${-c}', 'A=0, B=$c', 'A=$c, B=0', 'A=1, B=1'],
          explanation: _radEx(
            'A=${-c}, B=$c',
            '양변에 ${_j('${_factor(r)}${_factor(s)}', '을', '를')} 곱하면 '
                '$c=A(x−$s)+B(x−$r)${_rIeyo(r)}. x=$r, x=$s${_rEul(s)} 차례로 대입하면 '
                'A=${-c}, B=$c${_rIeyo(c)}.',
          ),
        );
      case 4:
        return _mc(
          question: '$expr를 부분분수로 바꾸어도 제외해야 하는 x의 값은?',
          correct: 'x≠$r, x≠$s',
          distractors: ['x≠$r', 'x≠$s', 'x≠0', '제외할 값이 없다'],
          explanation: _radEx(
            'x≠$r, x≠$s',
            '부분분수로 바꿔도 원래 분모가 0이 되는 x=$r, x=$s는 '
                '정의역에서 빼야 해.',
          ),
        );
      default:
        final n = 3 + _random.nextInt(3);
        final denominator = n + 1;
        return _mc(
          question: '부분분수의 합 1/(1·2)+1/(2·3)+⋯+1/($n·$denominator)의 값은?',
          correct: '$n/$denominator',
          distractors: ['1/$denominator', '1/$n', '$denominator/$n', '1'],
          explanation: _radEx(
            '$n/$denominator',
            '1/(k(k+1))=1/k−1/(k+1)을 쓰면 중간 항이 모두 지워져. '
                '그래서 1−1/$denominator=$n/$denominator${_rIeyo(denominator)}.',
          ),
        );
    }
  }

  ({int a, int p, int q, int x, int y}) _quadSample() {
    for (var n = 0; n < 40; n++) {
      final p = 1 + _random.nextInt(3);
      const steps = [1, 2, -1, -2];
      final d = steps[_random.nextInt(steps.length)];
      final x = p + d;
      if (x == 0) continue;
      final mag = d.abs() * (1 + _random.nextInt(2));
      final a = _random.nextBool() ? mag : -mag;
      if (a % d != 0) continue;
      final q = _random.nextInt(5) - 2;
      final y = a ~/ d + q;
      if (y == 0 || x.abs() > 6 || y.abs() > 8) continue;
      return (a: a, p: p, q: q, x: x, y: y);
    }
    return (a: 2, p: 2, q: 3, x: 1, y: 1);
  }

  MathProblem _ratQuadrant(int index) {
    final sample = _quadSample();
    final a = sample.a;
    final p = sample.p;
    final q = sample.q;
    final x = sample.x;
    final y = sample.y;
    final f = _fmtAqp(a, p, q);
    final name = rationalQuadrantName(x, y);
    final others = [
      for (final label in ['제1사분면', '제2사분면', '제3사분면', '제4사분면', '축'])
        if (label != name) label,
    ];
    switch (index % 4) {
      case 0:
        return _mc(
          question: 'y=$f 에서 x=$x 인 점은 어느 사분면인가?',
          correct: name,
          distractors: others.take(4).toList(),
          explanation: DualPaneText.encode(
            '($x, $y) · $name',
            'x=$x 를 넣으면 y=$a/($x-$p)+$q=$y 이야. '
                'x와 y의 부호로 보면 $name 이야. '
                'a의 부호만으로 사분면을 정하지 않아.',
          ),
          graph: _graphAqp(a, p, q),
        );
      case 1:
        return _mc(
          question: 'y=$f 의 그래프가 지나는 점으로 옳은 것은?',
          correct: '($x, $y) · $name',
          distractors: [
            '($x, ${y + 1}) · ${rationalQuadrantName(x, y + 1)}',
            '($p, $q) · 점근선의 교점',
            '(${x + 1}, $y) · ${rationalQuadrantName(x + 1, y)}',
            '($x, ${-y}) · ${rationalQuadrantName(x, -y)}',
          ],
          explanation: DualPaneText.encode(
            '($x, $y)',
            'x=$x 이면 y=$y 이야. 점 ($x, $y)는 $name 에 있어. '
                '점근선의 교점 ($p, $q)는 그래프 위의 점이 아니야.',
          ),
          graph: _graphAqp(a, p, q),
        );
      case 2:
        return _mc(
          question: 'y=$f 에 대한 설명으로 옳은 것은?',
          correct: '점 ($x, $y)는 $name 에 있다',
          distractors: [
            'a의 부호만으로 제1·제3사분면만 지난다',
            '점 ($p, $q)도 그래프 위에 있다',
            '정의역은 모든 실수이다',
            '모든 사분면을 같은 길이로 지난다',
          ],
          explanation: DualPaneText.encode(
            name,
            'x=$x 일 때 y=$y 이므로 점 ($x, $y)는 $name 이야. '
            'a=${a > 0 ? "양수" : "음수"}여도, 이동한 뒤에는 축의 부호로 사분면을 판단해.',
          ),
          graph: _graphAqp(a, p, q),
        );
      default:
        return _mc(
          question: 'y=$f 에서 점 ($x, $y)의 사분면은?',
          correct: name,
          distractors: others.take(4).toList(),
          explanation: DualPaneText.encode(
            name,
            '($x, $y)의 x부호와 y부호가 $name 을 정해. '
            '점근선 교점을 기준으로 한 곡선의 방향과는 다른 말이야.',
          ),
          graph: _graphAqp(a, p, q),
        );
    }
  }

  ({int a, int p, int q}) _bothIntercept() {
    for (var n = 0; n < 40; n++) {
      const qs = [1, 2, -1, -2];
      const ts = [1, 2, -1, -2];
      final q = qs[_random.nextInt(qs.length)];
      final t = ts[_random.nextInt(ts.length)];
      final a = q * t;
      final ps = [
        for (final p in [1, 2, 3, -1, -2])
          if (a % p == 0) p,
      ];
      if (ps.isEmpty) continue;
      final p = ps[_random.nextInt(ps.length)];
      final xi = rationalXIntercept(a, p, q);
      final yi = rationalYIntercept(a, p, q);
      if (xi == null || yi == null) continue;
      if (xi.abs() > 8 || yi.abs() > 8) continue;
      return (a: a, p: p, q: q);
    }
    return (a: 2, p: 1, q: 1);
  }

  MathProblem _ratIntercept(int index) {
    switch (index % 6) {
      case 0:
        final s = _bothIntercept();
        final xi = rationalXIntercept(s.a, s.p, s.q)!;
        final f = _fmtAqp(s.a, s.p, s.q);
        return _mc(
          question: 'y=$f 의 x절편은?',
          correct: '($xi, 0)',
          distractors: ['(${xi + 1}, 0)', '(${s.p}, 0)', '(0, $xi)', '없다'],
          explanation: DualPaneText.encode(
            '($xi, 0)',
            'y=${_fmtAqp(s.a, s.p, s.q)} 에서 y=0 이면 '
                'x=${_subStep(s.p, s.a, s.q)}=$xi 이야. '
                'x절편은 ($xi, 0) 이야.',
          ),
          graph: _graphAqp(s.a, s.p, s.q),
        );
      case 1:
        final s = _bothIntercept();
        final yi = rationalYIntercept(s.a, s.p, s.q)!;
        final f = _fmtAqp(s.a, s.p, s.q);
        return _mc(
          question: 'y=$f 의 y절편은?',
          correct: '(0, $yi)',
          distractors: ['(0, ${yi + 1})', '(0, ${s.q})', '($yi, 0)', '없다'],
          explanation: DualPaneText.encode(
            '(0, $yi)',
            'x=0 을 넣으면 y=${_subStep(s.q, s.a, s.p)}=$yi 이야. '
                'y절편은 (0, $yi) 이야. 수직점근선이 x=0 이 아니라서 넣을 수 있어.',
          ),
          graph: _graphAqp(s.a, s.p, s.q),
        );
      case 2:
        final p = 1 + _random.nextInt(3);
        final t = 1 + _random.nextInt(3);
        final a = p * t;
        final f = _fmtAqp(a, p, 0);
        final yi = rationalYIntercept(a, p, 0)!;
        return _mc(
          question: 'y=$f 의 절편으로 옳은 것은?',
          correct: 'x절편은 없고 y절편은 (0, $yi)',
          distractors: [
            'x절편 ($p, 0), y절편 없음',
            '두 절편이 모두 있다',
            '두 절편이 모두 없다',
            'x절편 (0, 0) 만 있다',
          ],
          explanation: DualPaneText.encode(
            'q=0 → x절편 없음',
            '수평점근선이 y=0 이라 y는 0이 되지 않아. x절편이 없어. '
                'x=0 이면 y=${p == 1 ? '$yi' : '-$a/$p=$yi'} 이므로 y절편은 (0, $yi) 이야.',
          ),
          graph: _graphAqp(a, p, 0),
        );
      case 3:
        final q = 1 + _random.nextInt(3);
        final t = 1 + _random.nextInt(3);
        final a = q * t;
        final f = _fmtAqp(a, 0, q);
        final xi = rationalXIntercept(a, 0, q)!;
        return _mc(
          question: 'y=$f 의 절편으로 옳은 것은?',
          correct: 'y절편은 없고 x절편은 ($xi, 0)',
          distractors: [
            'y절편 (0, $q), x절편 없음',
            '두 절편이 모두 있다',
            '두 절편이 모두 없다',
            'y절편 (0, 0) 만 있다',
          ],
          explanation: DualPaneText.encode(
            'p=0 → y절편 없음',
            '수직점근선이 x=0 이라 x=0 을 넣을 수 없어. y절편이 없어. '
                'y=0 이면 x=${q == 1 ? '$xi' : '-$a/$q=$xi'} 이므로 x절편은 ($xi, 0) 이야.',
          ),
          graph: _graphAqp(a, 0, q),
        );
      case 4:
        final k = 1 + _random.nextInt(4);
        return _mc(
          question: 'y=$k/x 의 절편으로 옳은 것은?',
          correct: 'x절편도 y절편도 없다',
          distractors: [
            'x절편 ($k, 0) 만 있다',
            'y절편 (0, $k) 만 있다',
            '원점에서 두 축과 만난다',
            'x절편 (1, 0), y절편 (0, 1)',
          ],
          explanation: DualPaneText.encode(
            'p=0, q=0',
            '수평점근선이 y=0 이라 x절편이 없고, 수직점근선이 x=0 이라 y절편도 없어.',
          ),
          graph: _graphAqp(k, 0, 0),
        );
      default:
        final s = _bothIntercept();
        final xi = rationalXIntercept(s.a, s.p, s.q)!;
        final yi = rationalYIntercept(s.a, s.p, s.q)!;
        final f = _fmtAqp(s.a, s.p, s.q);
        return _mc(
          question: 'y=$f 의 x절편과 y절편은?',
          correct: '($xi, 0), (0, $yi)',
          distractors: [
            '(${s.p}, 0), (0, ${s.q})',
            '(0, $xi), ($yi, 0)',
            '둘 다 없다',
            '($xi, $yi) 한 점',
          ],
          explanation: DualPaneText.encode(
            '($xi, 0), (0, $yi)',
            'y=0 에서 x=${_subStep(s.p, s.a, s.q)}=$xi 이야. '
                'x=0 에서 y=${_subStep(s.q, s.a, s.p)}=$yi 이야.',
          ),
          graph: _graphAqp(s.a, s.p, s.q),
        );
    }
  }

  /// base − n/d 를 약분·부호 정리해 적는다. (예: 1−(−1)/1 → 1+1, 0−6/2 → −3)
  String _subStep(int base, int n, int d) {
    final f = _sfrac(n, d);
    if (base == 0) return f.startsWith('-') ? f.substring(1) : '-$f';
    return f.startsWith('-') ? '$base+${f.substring(1)}' : '$base-$f';
  }

  /// 정수 분수 n/d 를 약분하고 부호를 앞에 둔다. d=1이면 정수.
  String _sfrac(int n, int d) {
    var nn = d < 0 ? -n : n;
    var dd = d.abs();
    final g = _gcd(nn.abs(), dd);
    if (g > 1) {
      nn ~/= g;
      dd ~/= g;
    }
    if (dd == 1) return '$nn';
    return nn < 0 ? '-${-nn}/$dd' : '$nn/$dd';
  }

  /// 일차항 계수: 1 → '', −1 → '-', 그 밖은 그대로.
  String _cx(int c) => c == 1 ? '' : (c == -1 ? '-' : '$c');

  /// x−v 를 부호 정리해 적는다. v=0이면 x.
  String _xm(int v) => v == 0 ? 'x' : (v > 0 ? 'x-$v' : 'x+${-v}');

  /// 식·좌표 끝 글자의 받침 여부 (수는 읽는 소리, x·y는 받침 없음, ²는 '제곱').
  bool _tailBatchim(String t) {
    for (var i = t.length - 1; i >= 0; i--) {
      final ch = t[i];
      if (ch == ')' || ch == ' ' || ch == '(') continue;
      final d = int.tryParse(ch);
      if (d != null) return const {0, 1, 3, 6, 7, 8}.contains(d);
      if (ch == '²') return true;
      final code = ch.codeUnitAt(0);
      if (code >= 0xAC00 && code <= 0xD7A3) return (code - 0xAC00) % 28 != 0;
      return ch == 'm' || ch == 'n' || ch == 'l';
    }
    return false;
  }

  /// t 뒤에 조사를 붙인다. (받침 있을 때, 없을 때)
  String _j(String t, String withB, String noB) =>
      '$t${_tailBatchim(t) ? withB : noB}';

  /// 분모·인수로 쓰는 x−v: v=0이면 x, 아니면 괄호.
  String _xpar(int v) => v == 0 ? 'x' : '(${_xm(v)})';

  /// (x−v)²
  String _xsq(int v) => v == 0 ? 'x²' : '(${_xm(v)})²';

  /// y−v
  String _ym(int v) => v == 0 ? 'y' : (v > 0 ? 'y-$v' : 'y+${-v}');

  /// +q 꼴 덧붙임 (0이면 빈칸).
  String _plus(int v) => v == 0 ? '' : (v > 0 ? '+$v' : '$v');

  /// '(으)로': 받침이 ㄹ(1·7·8)이거나 없으면 '로'.
  String _ro(String t) {
    final last = RegExp(r'\d(?=[)\s]*$)').firstMatch(t)?.group(0);
    if (last != null) {
      return const {'0', '3', '6'}.contains(last) ? '$t으로' : '$t로';
    }
    return _j(t, '으로', '로');
  }

  /// y=mx+b 의 우변.
  String _linStr(int m, int b) =>
      '${_cx(m)}x${b > 0 ? '+$b' : (b < 0 ? '$b' : '')}';

  String _moveWords(int h, int k) {
    final hWord = h > 0 ? '오른쪽 $h' : '왼쪽 ${-h}';
    final kWord = k > 0 ? '위 $k' : '아래 ${-k}';
    return '$hWord, $kWord';
  }

  MathProblem _ratOverlap(int index) {
    final a = 1 + _random.nextInt(4);
    final p = _random.nextInt(5) - 2;
    final q = _random.nextInt(5) - 2;
    final h = 1 + _random.nextInt(3);
    final k = 1 + _random.nextInt(3);
    final from = _fmtAqp(a, p, q);
    switch (index % 6) {
      case 0:
        final to = _fmtAqp(a, p + h, q + k);
        return _mc(
          question: 'y=$from 를 ${_moveWords(h, k)} 옮긴 식은?',
          correct: 'y=$to',
          distractors: [
            'y=${_fmtAqp(a, p - h, q + k)}',
            'y=${_fmtAqp(a, p + h, q - k)}',
            'y=${_fmtAqp(a + 1, p + h, q + k)}',
            'y=${_fmtAqp(-a, p + h, q + k)}',
          ],
          explanation: DualPaneText.encode(
            'y=$to',
            '오른쪽 $h 은 p를 $h 더해 ${p + h} 이 돼. '
                '위 $k 은 q를 $k 더해 ${q + k} 이 돼. a=$a 는 그대로야.',
          ),
          graph: _graphAqp(a, p + h, q + k),
        );
      case 1:
        final b = a == 4 ? 2 : a + 1;
        return _mc(
          question: 'y=$from 와 y=${_fmtAqp(b, p, q)} 의 관계로 옳은 것은?',
          correct: '점근선은 같고 완전히 겹치지 않는다',
          distractors: [
            'a, p, q가 모두 같아 겹친다',
            '수평점근선만 서로 다르다',
            '수직점근선만 서로 다르다',
            '정의역이 서로 달라 겹친다',
          ],
          explanation: DualPaneText.encode(
            'a가 달라',
            '수직점근선 x=$p 와 수평점근선 y=$q 는 같아. '
                'a가 $a 와 $b 로 다르면 같은 x에서 수평점근선까지의 거리가 달라 전체가 겹치지 않아.',
          ),
          graph: _graphAqp(a, p, q),
        );
      case 2:
        final targetP = p + h;
        final targetQ = q - k;
        final target = _fmtAqp(a, targetP, targetQ);
        return _mc(
          question: 'y=$from 를 옮겨 y=$target 와 완전히 겹치게 하려면?',
          correct: _moveWords(h, -k),
          distractors: [
            _moveWords(-h, k),
            _moveWords(h, k),
            _moveWords(-h, -k),
            'a를 ${a + 1}로 바꾼다',
          ],
          explanation: DualPaneText.encode(
            _moveWords(h, -k),
            'p는 $p 에서 $targetP 로 가므로 이동은 $h 이야. '
            'q는 $q 에서 $targetQ 로 가므로 이동은 ${-k} 이야. a는 $a 로 같아.',
          ),
          graph: _graphAqp(a, targetP, targetQ),
        );
      case 3:
        return _mc(
          question: 'y=$from 를 평행이동해 자기 자신과 완전히 겹치려면?',
          correct: 'p와 q를 그대로 둔다',
          distractors: [
            '오른쪽으로 1만 옮긴다',
            '위로 1만 옮긴다',
            'a의 부호를 바꾼다',
            '점근선을 축으로 되돌린다',
          ],
          explanation: DualPaneText.encode(
            '이동 (0, 0)',
            '옮기면 p와 q가 변해. a, p, q가 모두 같아야 겹치므로, '
                '자기 자신과 겹치는 이동은 제자리뿐이야.',
          ),
          graph: _graphAqp(a, p, q),
        );
      case 4:
        return _mc(
          question: 'y=$from 를 오른쪽 $h, 아래 $k 옮기면 p와 q는?',
          correct: 'p=${p + h}, q=${q - k}',
          distractors: [
            'p=${p - h}, q=${q - k}',
            'p=${p + h}, q=${q + k}',
            'p=${p + h + 1}, q=${q - k}',
            'p=$p, q=$q',
          ],
          explanation: DualPaneText.encode(
            'p=${p + h}, q=${q - k}',
            '오른쪽 이동은 p를 $h 더해. 아래 이동은 q를 $k 빼. a=$a 는 변하지 않아.',
          ),
          graph: _graphAqp(a, p + h, q - k),
        );
      default:
        final same = _fmtAqp(a, p + h, q + k);
        return _mc(
          question: 'y=$from 와 y=$same 가 완전히 겹치려면 같은 값은?',
          correct: 'a가 같고 p, q를 맞춘다',
          distractors: [
            '점근선만 같으면 된다',
            'a의 부호만 같으면 된다',
            '한 점만 공유하면 된다',
            '정의역만 같으면 된다',
          ],
          explanation: DualPaneText.encode(
            'a, p, q',
            '두 식의 a는 이미 $a 로 같아. '
                'p를 ${p + h}, q를 ${q + k} 로 옮기면 그래프 전체가 겹쳐. '
                '점근선만 같거나 한 점만 같으면 전체가 겹친 것이 아니야.',
          ),
          graph: _graphAqp(a, p + h, q + k),
        );
    }
  }

  // ── 무리식·무리함수 ──────────────────────────────────────

  // 무리 공용: 근호 안 x−p, 꼬리 +q 를 부호에 맞게 적는다 (+0, +-q, x--p 금지).
  String _radIn(int p) => p == 0
      ? 'x'
      : p > 0
      ? 'x-$p'
      : 'x+${-p}';

  String _radTail(int q) => q == 0
      ? ''
      : q > 0
      ? '+$q'
      : '$q';

  /// 해설은 친구 반말로 둔다. 습니다체로 되돌리지 않는다.
  String _radEx(String left, String right) =>
      DualPaneText.encode(left, right, polish: false);

  /// 숫자·식 뒤 조사: 끝 숫자 읽기(영·일·삼·육·칠·팔·십)에 받침이 있으면 앞 형태.
  String _jo(Object v, String withBatchim, String without) {
    var s = '$v';
    while (s.endsWith(')')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.isEmpty) return without;
    final c = s[s.length - 1];
    return '013678'.contains(c) ? withBatchim : without;
  }

  MathProblem _radExprDef(int index) {
    final p = 1 + _random.nextInt(4);
    final t = 2 + _random.nextInt(3);
    switch (index % 5) {
      case 0:
        return _mc(
          question: '다음 중 무리식인 것은?',
          correct: '√(x+$p)',
          distractors: ['(x+$p)/2', 'x²+$p', '√$p', '(x²-1)/(x+1)'],
          explanation: _radEx(
            '근호 안에 문자\n→ 무리식',
            '√(x+$p)는 근호 안에 문자 x가 있으니까 무리식이야. '
                '√$p처럼 근호 안이 숫자뿐이면 그냥 수이고, '
                '나머지는 다항식이나 유리식이야.',
          ),
        );
      case 1:
        return _mc(
          question: '다음 중 무리함수는?',
          correct: 'y=√x',
          distractors: ['y=1/x', 'y=x²', 'y=2x+1', 'y=√2·x'],
          explanation: _radEx(
            'y=√x',
            'y=√x는 근호 안에 x가 있는 무리식으로 정한 함수라서 무리함수야. '
                'y=√2·x는 √2가 그냥 계수라서 일차함수야.',
          ),
          graph: _graphSqrt(1, 0, 0),
        );
      case 2:
        return _mc(
          question: '√(x-$p) 의 값이 실수가 되도록 하는 x의 값의 범위는?',
          correct: 'x≥$p',
          distractors: ['x>$p', 'x≤$p', '모든 실수', 'x≠$p'],
          explanation: _radEx(
            'x-$p≥0',
            '실수 범위에서 음수의 제곱근은 없으니까 근호 안이 0 이상이어야 해. '
                'x-$p≥0을 풀면 x≥$p이고, x=$p일 때도 √0=0이라 포함돼.',
          ),
          graph: _graphSqrt(1, p, 0),
        );
      case 3:
        final x = t * t - p;
        return _mc(
          question: '√(x+$p) 에 x=$x 를 대입한 값은?',
          correct: '$t',
          distractors: ['${t * t}', '${t + 1}', '$p', '${t - 1}'],
          explanation: _radEx(
            '√(${t * t})=$t',
            'x=$x${_jo(x, '을', '를')} 넣으면 근호 안이 $x+$p=${t * t}${_jo(t * t, '이 돼', '가 돼')}. '
                '${t * t}=$t²이니까 √${t * t}=$t${_jo(t, '이야', '야')}.',
          ),
          graph: _graphSqrt(1, -p, 0),
        );
      default:
        return _mc(
          question: 'y=$t√(x-$p) 의 정의역은?',
          correct: 'x≥$p',
          distractors: ['x≥${t * p}', '모든 실수', 'x≠$p', 'x≤$p'],
          explanation: _radEx(
            '근호 안 x-$p≥0',
            '정의역은 근호 안이 0 이상인 x야. '
                '앞에 곱한 $t는 함숫값만 바꾸고 근호 안에는 영향을 주지 않아. '
                '그래서 x-$p≥0, 즉 x≥$p${_jo(p, '이야', '야')}.',
          ),
          graph: _graphSqrt(t, p, 0),
        );
    }
  }

  MathProblem _radExprDomain(int index) {
    final p = 1 + _random.nextInt(5); // 1..5 (x-0 같은 표기 방지)
    final f = _fmtSqrt(1, p, 0);
    switch (index % 4) {
      case 0:
        return _mc(
          question: 'y=$f 의 정의역은?',
          correct: 'x≥$p',
          distractors: ['x>$p', 'x≤$p', 'x≠$p', '모든 실수'],
          explanation: _radEx(
            'x-$p≥0',
            '근호 안이 0 이상이어야 하니까 x-$p≥0이야. '
                '이걸 풀면 정의역은 x≥$p${_jo(p, '이야', '야')}.',
          ),
          graph: _graphSqrt(1, p, 0),
        );
      case 1:
        return _mc(
          question: 'y=$f 의 그래프가 시작하는 점의 x좌표는?',
          correct: '$p',
          distractors: ['0', '${p + 1}', '${-p}', '${p * p}'],
          explanation: _radEx(
            '근호 안=0 → x=$p',
            '그래프는 근호 안이 0이 되는 곳에서 시작해. '
                'x-$p=0에서 x=$p이고, 이때 y=0이라 시작점은 ($p, 0)이야.',
          ),
          graph: _graphSqrt(1, p, 0),
        );
      case 2:
        return _mc(
          question: '다음 중 y=$f 의 정의역에 속하는 x의 값은?',
          correct: '$p',
          distractors: ['${p - 1}', '${p - 2}', '${-p}', '${p - 3}'],
          explanation: _radEx(
            '정의역 x≥$p',
            '정의역은 x≥$p${_jo(p, '이야', '야')}. '
                '등호가 있으니까 x=$p도 들어가(√0=0). '
                '$p보다 작은 수는 근호 안이 음수가 돼서 안 돼.',
          ),
          graph: _graphSqrt(1, p, 0),
        );
      default:
        final t = 2 + _random.nextInt(4);
        final x = p + t * t;
        return _mc(
          question: 'y=$f 에서 x=$x 일 때 y의 값은?',
          correct: '$t',
          distractors: ['${t * t}', '${p + t}', '$p', '${t + 1}'],
          explanation: _radEx(
            '√($x-$p)=√${t * t}',
            'x=$x${_jo(x, '을', '를')} 넣으면 근호 안은 $x-$p=${t * t}${_jo(t * t, '이야', '야')}. '
                '${t * t}=$t²이니까 y=$t${_jo(t, '이야', '야')}.',
          ),
          graph: _graphSqrt(1, p, 0),
        );
    }
  }

  MathProblem _radBaseSqrt(int index) {
    final t = 2 + _random.nextInt(10); // 2..11
    final sq = t * t;
    switch (index % 8) {
      case 0:
        return _mc(
          question: 'y=√x 그래프의 시작점은? (오른쪽 참고)',
          correct: '(0, 0)',
          distractors: ['(1, 0)', '(0, 1)', '(1, 1)', '없음'],
          explanation: _radEx(
            '√0=0',
            '정의역이 x≥0이니까 가장 왼쪽 점은 x=0일 때야. '
                '√0=0이라 그래프는 원점 (0, 0)에서 시작해.',
          ),
          graph: _graphSqrt(1, 0, 0),
        );
      case 1:
        return _mc(
          question: 'y=√x 의 그래프가 지나는 사분면은?',
          correct: '제1사분면',
          distractors: ['제2사분면', '제3사분면', '제4사분면', '모든 사분면'],
          explanation: _radEx(
            'x≥0, y≥0',
            '정의역이 x≥0이고 √x는 항상 0 이상이라 y≥0이야. '
                'x, y가 모두 0 이상이니까 그래프는 원점에서 제1사분면으로만 뻗어.',
          ),
          graph: _graphSqrt(1, 0, 0),
        );
      case 2:
        return _mc(
          question: 'y=1/x 와 y=√x 의 그래프를 비교한 설명으로 옳은 것은?',
          correct: 'y=1/x 는 점근선이 있고, y=√x 는 시작점이 있다',
          distractors: [
            '둘 다 점근선이 있다',
            '둘 다 원점을 지난다',
            'y=√x 의 정의역은 모든 실수이다',
            'y=1/x 는 시작점이 있다',
          ],
          explanation: _radEx(
            '점근선 vs 시작점',
            'y=1/x는 x축, y축에 한없이 가까워지는 점근선이 있어. '
                'y=√x는 점근선이 없고, 원점에서 시작해 한쪽으로만 뻗어.',
          ),
          graph: _graphSqrt(1, 0, 0),
        );
      case 3:
        return _mc(
          question: 'y=√x 의 정의역과 치역은?',
          correct: '정의역 x≥0, 치역 y≥0',
          distractors: [
            '정의역 모든 실수, 치역 y≥0',
            '정의역 x≥0, 치역 모든 실수',
            '정의역 x>0, 치역 y>0',
            '정의역 x≠0, 치역 y≠0',
          ],
          explanation: _radEx(
            '근호 안 ≥0, √(…)≥0',
            '근호 안 x가 0 이상이어야 하니까 정의역은 x≥0이야. '
                '제곱근 값은 음수가 될 수 없으니까 치역은 y≥0이야.',
          ),
          graph: _graphSqrt(1, 0, 0),
        );
      case 4:
        return _mc(
          question: '함수 y=√x 에서 x=$sq 일 때 y의 값은?',
          correct: '$t',
          distractors: ['$sq', '${2 * t}', '${t + 1}', '0'],
          explanation: _radEx(
            '√$sq=$t',
            '$sq=$t²이고 $t>0이니까 √$sq=$t${_jo(t, '이야', '야')}. '
                '제곱근은 양수 쪽 하나만 나와.',
          ),
          graph: _graphSqrt(1, 0, 0),
        );
      case 5:
        return _mc(
          question: 'y=√x 의 그래프가 점 ($sq, k) 를 지날 때 k의 값은?',
          correct: '$t',
          distractors: ['$sq', '${t + 1}', '${2 * t}', '${-t}'],
          explanation: _radEx(
            'k=√$sq',
            '점이 그래프 위에 있으면 좌표를 식에 넣었을 때 성립해. '
                'k=√$sq=$t${_jo(t, '이야', '야')}. y=√x는 음수가 나오지 않으니까 -$t은 아니야.',
          ),
          graph: _graphSqrt(1, 0, 0),
        );
      case 6:
        final wrong = <String>[];
        for (final v in [t, t + 1, sq + 1, 2 * t, sq * t]) {
          final s = '$v';
          if (s != '$sq' && !wrong.contains(s)) wrong.add(s);
          if (wrong.length == 4) break;
        }
        return _mc(
          question: 'y=√x=$t 일 때 x의 값은?',
          correct: '$sq',
          distractors: wrong,
          explanation: _radEx(
            '양변 제곱',
            '√x=$t의 양변을 제곱하면 x=$t²=$sq${_jo(sq, '이야', '야')}. '
                '확인해 보면 √$sq=$t이니까 맞아.',
          ),
          graph: _graphSqrt(1, 0, 0),
        );
      case 7:
        final wrong = <String>[];
        for (final v in [t, sq + 1, 2 * sq, t + sq, 2 * t]) {
          final s = '$v';
          if (s != '$sq' && !wrong.contains(s)) wrong.add(s);
          if (wrong.length == 4) break;
        }
        return _mc(
          question: '함수 y=√x 의 함숫값이 $t${_jo(t, '이', '가')} 되는 x의 값은?',
          correct: '$sq',
          distractors: wrong,
          explanation: _radEx(
            '√x=$t',
            '함숫값이 $t${_jo(t, '이라는', '라는')} 건 √x=$t${_jo(t, '이라는', '라는')} 뜻이야. '
                '양변을 제곱하면 x=$sq${_jo(sq, '이야', '야')}.',
          ),
          graph: _graphSqrt(1, 0, 0),
        );
    }
    throw StateError('H-FN-14');
  }

  MathProblem _radScaleA(int index) {
    final a = 2 + _random.nextInt(5); // 2..6
    final t = 2 + _random.nextInt(5); // 2..6
    final sq = t * t;
    switch (index % 6) {
      case 0:
        return _mc(
          question: 'y=$a√x 의 그래프는 y=√x 의 그래프와 비교하면?',
          correct: '같은 x에서 y값이 $a배 (더 가파름)',
          distractors: ['오른쪽으로 $a만큼 이동', '위로 $a만큼 이동', '정의역이 x≥$a', 'x축 대칭'],
          explanation: _radEx(
            'y값 × $a',
            '같은 x에서 y=$a√x의 값은 √x의 $a배야. '
                '그래서 세로로 늘어나 더 가파르고, 시작점과 정의역 x≥0은 그대로야.',
          ),
          graph: _graphSqrt(a, 0, 0),
        );
      case 1:
        return _mc(
          question: 'y=-$a√x 의 그래프에 대한 설명으로 옳은 것은?',
          correct: 'y=$a√x 의 그래프를 x축에 대하여 대칭이동한 것',
          distractors: [
            'y=$a√x 의 그래프를 y축에 대하여 대칭이동한 것',
            '정의역이 x≤0',
            '치역이 y≥0',
            '제2사분면을 지난다',
          ],
          explanation: _radEx(
            'y값 부호만 반대',
            '같은 x에서 y값의 부호만 반대가 되니까 x축에 대하여 대칭이야. '
                '정의역은 x≥0 그대로이고, 치역은 y≤0이라 제4사분면을 지나.',
          ),
          graph: _graphSqrt(-a, 0, 0),
        );
      case 2:
        return _mc(
          question: 'a>0 인 y=a√x 에서 a의 값이 커지면?',
          correct: '같은 x에서 y값이 커져 더 가파르다',
          distractors: ['시작점이 오른쪽으로 간다', '정의역이 좁아진다', '점근선이 생긴다', '시작점이 사라진다'],
          explanation: _radEx(
            '세로로 늘어남',
            'a는 √x에 곱해지는 수라서 a가 커지면 y값이 커져. '
                '근호 안은 그대로라 시작점 (0, 0)과 정의역 x≥0은 바뀌지 않아.',
          ),
          graph: _graphSqrt(a, 0, 0),
        );
      case 3:
        return _mc(
          question: 'y=$a√x 에서 x=$sq 일 때 y의 값은?',
          correct: '${a * t}',
          distractors: ['$t', '${a * sq}', '${a + t}', '$sq'],
          explanation: _radEx(
            'y=$a·√$sq',
            '√$sq=$t이니까 y=$a×$t=${a * t}${_jo(a * t, '이야', '야')}. '
                '근호를 먼저 계산한 다음 a를 곱해.',
          ),
          graph: _graphSqrt(a, 0, 0),
        );
      case 4:
        return _mc(
          question: 'y=a√x 의 그래프가 점 ($sq, ${a * t}) 을 지날 때 상수 a의 값은?',
          correct: '$a',
          distractors: ['$t', '${a * t}', '${a + 1}', '$sq'],
          explanation: _radEx(
            '${a * t}=a·$t',
            '점의 좌표를 넣으면 ${a * t}=a√$sq${_jo(sq, '이야', '야')}. '
                '√$sq=$t이니까 ${a * t}=${t}a, 그래서 a=$a${_jo(a, '이야', '야')}.',
          ),
          graph: _graphSqrt(a, 0, 0),
        );
      default:
        return _mc(
          question: 'y=-$a√x 에서 x=$sq 일 때 y의 값은?',
          correct: '${-a * t}',
          distractors: ['${a * t}', '$t', '${-t}', '0'],
          explanation: _radEx(
            'y=-$a·√$sq',
            '√$sq=$t이니까 y=-$a×$t=${-a * t}${_jo(-a * t, '이야', '야')}. '
                'a가 음수라서 함숫값도 음수가 나와.',
          ),
          graph: _graphSqrt(-a, 0, 0),
        );
    }
  }

  MathProblem _radShiftP(int index) {
    final p = _pos(5);
    final right = _fmtSqrt(1, p, 0); // √(x-p)
    final left = _fmtSqrt(1, -p, 0); // √(x+p)
    switch (index % 5) {
      case 0:
        return _mc(
          question: 'y=$right 의 그래프의 시작점은? (그래프 참고)',
          correct: '($p, 0)',
          distractors: ['(0, $p)', '($p, $p)', '(0, 0)', '(-$p, 0)'],
          explanation: _radEx(
            'x-$p=0 → x=$p',
            '그래프는 근호 안이 0이 되는 곳에서 시작해. '
                'x=$p일 때 y=0이니까 시작점은 ($p, 0)이야. '
                'y=√x를 오른쪽으로 $p만큼 옮긴 거야.',
          ),
          graph: _graphSqrt(1, p, 0),
        );
      case 1:
        return _mc(
          question: 'y=$right 의 정의역은?',
          correct: 'x≥$p',
          distractors: ['x>$p', 'x≤$p', 'x≥-$p', '모든 실수'],
          explanation: _radEx(
            'x-$p≥0',
            '근호 안이 0 이상이어야 하니까 x-$p≥0이야. '
                '그래서 정의역은 x≥$p${_jo(p, '이야', '야')}.',
          ),
          graph: _graphSqrt(1, p, 0),
        );
      case 2:
        final t = 2 + _random.nextInt(3); // 2,3,4
        final x = p + t * t;
        return _mc(
          question: 'y=$right 에서 x=$x 일 때 y의 값은?',
          correct: '$t',
          distractors: ['${t * t}', '${t + 1}', '$p', '$x'],
          explanation: _radEx(
            '√($x-$p)=√${t * t}',
            'x=$x${_jo(x, '을', '를')} 넣으면 근호 안이 $x-$p=${t * t}${_jo(t * t, '이야', '야')}. '
                '${t * t}=$t²이니까 y=$t${_jo(t, '이야', '야')}.',
          ),
          graph: _graphSqrt(1, p, 0),
        );
      case 3:
        return _mc(
          question: 'y=$left 의 그래프의 시작점은?',
          correct: '(-$p, 0)',
          distractors: ['($p, 0)', '(0, -$p)', '(0, $p)', '(-$p, -$p)'],
          explanation: _radEx(
            'x+$p=0 → x=-$p',
            '근호 안 x+$p가 0이 되는 x=-$p에서 시작해. '
                '그래서 시작점은 (-$p, 0)이고, y=√x를 왼쪽으로 $p만큼 옮긴 거야. '
                '"+$p이니까 오른쪽"이 아니라는 데 주의해.',
          ),
          graph: _graphSqrt(1, -p, 0),
        );
      case 4:
        return _mc(
          question: 'y=$left 의 정의역은?',
          correct: 'x≥-$p',
          distractors: ['x≥$p', 'x≤-$p', 'x≠-$p', 'x>-$p'],
          explanation: _radEx(
            'x+$p≥0',
            'x+$p≥0을 풀면 x≥-$p${_jo(p, '이야', '야')}. '
                '시작점 x=-$p도 √0=0이라 정의역에 들어가.',
          ),
          graph: _graphSqrt(1, -p, 0),
        );
    }
    throw StateError('H-FN-16');
  }

  MathProblem _radShiftQ(int index) {
    final q = _shift();
    final t = 2 + _random.nextInt(6);
    final sq = t * t;
    final f = _fmtSqrt(1, 0, q); // √x+q / √x-|q|
    final up = q > 0 ? '위로 $q' : '아래로 ${-q}';
    switch (index % 6) {
      case 0:
        return _mc(
          question: 'y=$f 의 그래프의 시작점은?',
          correct: '(0, $q)',
          distractors: ['($q, 0)', '(0, 0)', '($q, $q)', '(0, ${-q})'],
          explanation: _radEx(
            'x=0 → y=$q',
            '근호 안 x가 0일 때 시작하니까 x=0을 넣으면 y=0${_radTail(q)}=$q${_jo(q, '이야', '야')}. '
                'y=√x를 $up만큼 옮겨서 시작점이 (0, $q)${_jo(q, '이 돼', '가 돼')}.',
          ),
          graph: _graphSqrt(1, 0, q),
        );
      case 1:
        return _mc(
          question: 'y=$f 의 정의역은?',
          correct: 'x≥0',
          distractors: ['x≥$q', 'x≥${-q}', '모든 실수', 'x>0'],
          explanation: _radEx(
            '근호 안은 그대로 x',
            '상수를 더하거나 빼는 건 그래프를 위아래로만 옮겨. '
                '근호 안은 여전히 x라서 정의역은 x≥0 그대로야.',
          ),
          graph: _graphSqrt(1, 0, q),
        );
      case 2:
        return _mc(
          question: 'y=$f 에서 x=$sq 일 때 y의 값은?',
          correct: '${t + q}',
          distractors: ['$t', '${sq + q}', '${t - q}', '$sq'],
          explanation: _radEx(
            '√$sq${_radTail(q)}',
            '√$sq=$t이니까 y=$t${_radTail(q)}=${t + q}${_jo(t + q, '이야', '야')}. '
                '근호를 먼저 계산하고 상수를 더해.',
          ),
          graph: _graphSqrt(1, 0, q),
        );
      case 3:
        return _mc(
          question: 'y=√x 의 그래프를 y축 방향으로 $q만큼 평행이동한 그래프의 식은?',
          correct: 'y=$f',
          distractors: [
            'y=${_fmtSqrt(1, q, 0)}',
            'y=${_fmtSqrt(1, -q, 0)}',
            'y=${_fmtSqrt(1, 0, -q)}',
            'y=$q√x',
          ],
          explanation: _radEx(
            'y값에 $q 더하기',
            'y축 방향 이동은 모든 y값에 $q${_jo(q, '을', '를')} 더하는 거야. '
                '그래서 y=√x${_radTail(q)}${_jo(_radTail(q), '이야', '야')}. '
                '근호 안을 바꾸면 좌우 이동이 돼.',
          ),
          graph: _graphSqrt(1, 0, q),
        );
      case 4:
        return _mc(
          question: 'y=$f 의 치역은?',
          correct: 'y≥$q',
          distractors: ['y≤$q', 'y≥0', 'x≥0', 'y≥${-q}'],
          explanation: _radEx(
            '√x≥0 → y≥$q',
            '√x는 항상 0 이상이니까 √x${_radTail(q)}의 값은 $q 이상이야. '
                '그래서 치역은 y≥$q${_jo(q, '이야', '야')}.',
          ),
          graph: _graphSqrt(1, 0, q),
        );
      case 5:
        final g = _fmtSqrt(-1, 0, q);
        return _mc(
          question: 'y=$g 의 치역은?',
          correct: 'y≤$q',
          distractors: ['y≥$q', 'y≤0', 'x≥0', 'y≤${-q}'],
          explanation: _radEx(
            '-√x≤0 → y≤$q',
            '-√x는 항상 0 이하야. '
                '여기에 $q${_jo(q, '을', '를')} 더하면 $q 이하가 되니까 치역은 y≤$q${_jo(q, '이야', '야')}.',
          ),
          graph: _graphSqrt(-1, 0, q),
        );
    }
    throw StateError('H-FN-17');
  }

  MathProblem _radStandard(int index) {
    final a = _nzA();
    final p = _shift();
    final q = _shift();
    final f = _fmtSqrt(a, p, q);
    final dir = a > 0 ? '위' : '아래';
    switch (index % 6) {
      case 0:
        return _mc(
          question: 'y=$f 의 그래프의 시작점은?',
          correct: '($p, $q)',
          distractors: ['($q, $p)', '(${-p}, $q)', '($p, 0)', '(0, $q)'],
          explanation: _radEx(
            '근호 안=0 → x=$p',
            '근호 안 ${_radIn(p)}가 0이 되는 x=$p에서 시작해. '
                '이때 근호 부분이 0이니까 y=$q이고, 시작점은 ($p, $q)${_jo(q, '이야', '야')}.',
          ),
          graph: _graphSqrt(a, p, q),
        );
      case 1:
        return _mc(
          question: 'y=$f 의 정의역은?',
          correct: 'x≥$p',
          distractors: ['x>$p', 'x≤$p', 'x≥${-p}', '모든 실수'],
          explanation: _radEx(
            '${_radIn(p)}≥0',
            '정의역은 근호 안이 0 이상인 x야. '
                '${_radIn(p)}≥0을 풀면 x≥$p이고, a와 q는 정의역에 영향을 주지 않아.',
          ),
          graph: _graphSqrt(a, p, q),
        );
      case 2:
        return _mc(
          question: 'y=$f 의 치역은?',
          correct: a > 0 ? 'y≥$q' : 'y≤$q',
          distractors: [
            a > 0 ? 'y≤$q' : 'y≥$q',
            a > 0 ? 'y≥$p' : 'y≤$p',
            '모든 실수',
            'y≥0',
          ],
          explanation: _radEx(
            'a=$a ${a > 0 ? '>' : '<'} 0',
            '시작점의 y좌표가 $q${_jo(q, '이야', '야')}. '
                'a${a > 0 ? '>' : '<'}0이니까 그래프는 시작점에서 $dir로 뻗어서 '
                '치역은 ${a > 0 ? 'y≥$q' : 'y≤$q'}${_jo(a > 0 ? 'y≥$q' : 'y≤$q', '이야', '야')}.',
          ),
          graph: _graphSqrt(a, p, q),
        );
      case 3:
        return _mc(
          question: 'y=$f 의 시작점과 그래프가 뻗는 방향은?',
          correct: '시작점 ($p, $q), 오른쪽 $dir',
          distractors: [
            '시작점 ($q, $p), 오른쪽 $dir',
            '시작점 ($p, $q), 오른쪽 ${a > 0 ? '아래' : '위'}',
            '시작점 (${-p}, $q), 오른쪽 $dir',
            '시작점 ($p, 0), 오른쪽 $dir',
          ],
          explanation: _radEx(
            '시작점 ($p, $q), a=$a',
            '근호 안이 0이 되는 x=$p에서 y=$q이라 시작점은 ($p, $q)${_jo(q, '이야', '야')}. '
                '근호 안 x의 계수가 양수라 오른쪽으로 뻗고, '
                'a${a > 0 ? '>' : '<'}0이라 $dir로 향해.',
          ),
          graph: _graphSqrt(a, p, q),
        );
      case 4:
        final t = 2 + _random.nextInt(3);
        final xv = p + t * t;
        final yv = a * t + q;
        return _mc(
          question: 'y=$f 에서 x=$xv 일 때 y의 값은?',
          correct: '$yv',
          distractors: ['${a * t}', '${t + q}', '${a * t * t + q}', '${-yv}'],
          explanation: _radEx(
            '근호 안=${t * t}',
            'x=$xv${_jo(xv, '을', '를')} 넣으면 근호 안이 ${t * t}이고 √${t * t}=$t${_jo(t, '이야', '야')}. '
                '그래서 y=$a×$t${_radTail(q)}=$yv${_jo(yv, '이야', '야')}.',
          ),
          graph: _graphSqrt(a, p, q),
        );
      default:
        return _mc(
          question: '표준형 y=a√(x-p)+q 에서 p가 하는 역할은?',
          correct: '좌우 이동 (시작점의 x좌표)',
          distractors: ['상하 이동 (시작점의 y좌표)', '세로로 늘이기', '수직 점근선의 위치', '그래프의 방향'],
          explanation: _radEx(
            'p: 좌우, q: 상하, a: 모양',
            'p는 근호 안에 들어가서 시작점의 x좌표와 정의역 x≥p를 정해. '
                'q는 위아래 이동, a는 가파른 정도와 방향을 정해. '
                '무리함수에는 점근선이 없어.',
          ),
          graph: _graphSqrt(1, 2, 1),
        );
    }
  }

  MathProblem _radStartDomain(int index) {
    final k = index % 7;
    if (k == 5) return _radReadDomainRange();
    if (k == 6) return _radReadSigns();
    final p = _shift();
    final q = _shift();
    switch (index % 5) {
      case 4:
        // √(mx+b): x 계수로 묶어야 시작점이 보인다. b는 m의 배수.
        const ms = [2, 3, 4, -2, -3, -1];
        final m = ms[_random.nextInt(ms.length)];
        final b = -m * p; // m(x-p) = mx + b
        final mStr = m == 1 ? '' : (m == -1 ? '-' : '$m');
        final inner = '${mStr}x${_radTail(b)}';
        final f = 'y=√($inner)${_radTail(q)}';
        final sign = m > 0 ? '≥' : '≤';
        final opp = m > 0 ? '≤' : '≥';
        return _mc(
          question: '$f 의 정의역은?',
          correct: 'x$sign$p',
          distractors: ['x$sign${-b}', 'x$sign$b', 'x$sign${-p}', 'x$opp$p'],
          explanation: _radEx(
            '√($mStr(${_radIn(p)}))',
            '근호 안이 0이 되는 x가 시작점이야. '
                '$inner=0을 풀면 x=$p이고, 묶으면 √($mStr(${_radIn(p)})) 꼴이라서 '
                '근호 안 상수 $b${_jo(b, '을', '를')} 그대로 읽으면 안 돼. '
                'x의 계수가 ${m > 0 ? '양수라 오른쪽' : '음수라 왼쪽'}으로 뻗으니까 '
                '정의역은 x$sign$p${_jo(p, '이야', '야')}.',
          ),
        );
      case 0:
        final f = _fmtSqrt(1, p, q);
        return _mc(
          question: 'y=$f 의 정의역과 시작점은?',
          correct: '정의역 x≥$p, 시작점 ($p, $q)',
          distractors: [
            '정의역 x≥$q, 시작점 ($q, $p)',
            '정의역 x≥${-p}, 시작점 (${-p}, $q)',
            '정의역 x≤$p, 시작점 ($p, $q)',
            '정의역 x≥$p, 시작점 ($p, 0)',
          ],
          explanation: _radEx(
            '${_radIn(p)}=0 → x=$p',
            '근호 안 ${_radIn(p)}≥0에서 정의역은 x≥$p${_jo(p, '이야', '야')}. '
                'x=$p일 때 근호 부분이 0이라 y=$q, 시작점은 ($p, $q)${_jo(q, '이야', '야')}.',
          ),
          graph: _graphSqrt(1, p, q),
        );
      case 1:
        final f = _fmtSqrt(1, p, q);
        return _mc(
          question: 'y=$f 의 치역은?',
          correct: 'y≥$q',
          distractors: ['y≤$q', 'y≥$p', 'x≥$p', 'y≥${-q}'],
          explanation: _radEx(
            'a=1>0, 시작 y=$q',
            '√(${_radIn(p)})의 값은 0 이상이니까 여기에 $q${_jo(q, '을', '를')} 더한 값은 $q 이상이야. '
                '그래서 치역은 y≥$q${_jo(q, '이야', '야')}.',
          ),
          graph: _graphSqrt(1, p, q),
        );
      case 2:
        final f = _fmtSqrt(-1, p, q);
        return _mc(
          question: 'y=$f 의 치역은?',
          correct: 'y≤$q',
          distractors: ['y≥$q', 'y≤$p', 'x≥$p', 'y≤${-q}'],
          explanation: _radEx(
            'a=-1<0, 시작 y=$q',
            '-√(${_radIn(p)})는 0 이하야. '
                '여기에 $q${_jo(q, '을', '를')} 더하면 $q 이하가 되니까 치역은 y≤$q${_jo(q, '이야', '야')}.',
          ),
          graph: _graphSqrt(-1, p, q),
        );
      default:
        final up = _random.nextBool();
        final f = _fmtSqrt(up ? 1 : -1, p, q);
        return _mc(
          question: 'y=$f 의 그래프는 시작점에서 어느 방향으로 벌어지나?',
          correct: up ? '오른쪽 위' : '오른쪽 아래',
          distractors: [
            up ? '오른쪽 아래' : '오른쪽 위',
            up ? '왼쪽 위' : '왼쪽 아래',
            up ? '왼쪽 아래' : '왼쪽 위',
            '양쪽으로 뻗는다',
          ],
          explanation: _radEx(
            up ? 'a>0 → 위' : 'a<0 → 아래',
            '근호 안 x의 계수가 양수라서 정의역이 x≥$p, 즉 오른쪽으로 뻗어. '
            '${up ? 'a>0이라 y값이 시작점보다 커지니까 위로' : 'a<0이라 y값이 시작점보다 작아지니까 아래로'} 향해.',
          ),
          graph: _graphSqrt(up ? 1 : -1, p, q),
        );
    }
  }

  MathProblem _radEqToGraph(int index) {
    if (index % 5 == 4) return _radReadQuadrants();
    final p = _pos(5);
    final q = _shift();
    final aAbs = 2 + _random.nextInt(3); // 2..4
    switch (index % 4) {
      case 0:
        final f = _fmtSqrt(-1, p, q);
        return _mc(
          question: 'y=$f 의 그래프에 대한 설명으로 옳은 것은? (오른쪽 참고)',
          correct: '시작점 ($p, $q)에서 오른쪽 아래로 뻗는다',
          distractors: [
            '시작점 ($q, $p)에서 오른쪽 위로 뻗는다',
            '점근선 x=$p 를 가진다',
            '정의역은 모든 실수이다',
            '시작점 ($p, $q)에서 오른쪽 위로 뻗는다',
          ],
          explanation: _radEx(
            'a=-1<0, 시작점 ($p, $q)',
            '근호 안이 0이 되는 x=$p에서 y=$q이라 시작점은 ($p, $q)${_jo(q, '이야', '야')}. '
                'a<0이라 그래프는 오른쪽 아래로 뻗고, 무리함수라서 점근선은 없어.',
          ),
          graph: _graphSqrt(-1, p, q),
        );
      case 1:
        final f = _fmtSqrt(1, -p, 0);
        return _mc(
          question: 'y=$f 의 그래프는 y=√x 의 그래프를 어떻게 평행이동한 것인가?',
          correct: 'x축 방향으로 -$p만큼',
          distractors: [
            'x축 방향으로 $p만큼',
            'y축 방향으로 $p만큼',
            'y축 방향으로 -$p만큼',
            '평행이동이 아니다',
          ],
          explanation: _radEx(
            'x+$p=x-(-$p)',
            '√(x+$p)=√(x-(-$p))이니까 p=-$p${_jo(p, '이야', '야')}. '
                '그래서 x축 방향으로 -$p만큼, 즉 왼쪽으로 $p만큼 옮긴 그래프야.',
          ),
          graph: _graphSqrt(1, -p, 0),
        );
      case 2:
        return _mc(
          question: 'y=$aAbs√x 의 그래프에 대한 설명으로 옳은 것은?',
          correct: '원점에서 시작하고 y=√x 보다 가파르다',
          distractors: [
            '시작점이 ($aAbs, 0)이다',
            '점근선 y=$aAbs 를 가진다',
            '제4사분면을 지난다',
            '정의역이 x≥$aAbs 이다',
          ],
          explanation: _radEx(
            'a=$aAbs, p=0, q=0',
            '이동이 없으니까 원점에서 시작해. '
                'a=$aAbs>1이라 같은 x에서 y값이 √x의 $aAbs배가 되어 더 가파르게 올라가.',
          ),
          graph: _graphSqrt(aAbs, 0, 0),
        );
      default:
        final f = _fmtSqrt(-aAbs, p, 0);
        return _mc(
          question: 'y=$f 의 그래프에 대한 설명으로 옳은 것은?',
          correct: '시작점 ($p, 0)에서 오른쪽 아래로 뻗는다',
          distractors: [
            '시작점 (0, $p)에서 오른쪽 위로 뻗는다',
            '점근선 x=$p 를 가진다',
            '치역은 y≥0 이다',
            '정의역은 모든 실수이다',
          ],
          explanation: _radEx(
            'a=-$aAbs, p=$p, q=0',
            '근호 안이 0이 되는 x=$p에서 시작하고, 이때 y=0이야. '
                'a=-$aAbs<0이라 오른쪽 아래로 뻗고, 치역은 y≤0이야.',
          ),
          graph: _graphSqrt(-aAbs, p, 0),
        );
    }
  }

  MathProblem _radGraphToEq(int index) {
    final k = index % 7;
    if (k == 5) return _radReadValue();
    if (k == 6) return _radReadInterval();
    final aAbs = 1 + _random.nextInt(3); // 1..3
    final a = _random.nextBool() ? aAbs : -aAbs;
    final p = _shift();
    final q = _random.nextInt(5) - 2;
    final t = 2 + _random.nextInt(2); // 근호 안 = t² (4, 9)
    final xv = p + t * t;
    final yv = a * t + q;
    final f = _fmtSqrt(a, p, q);
    // 그래프 라벨에 식을 띄우지 않는다(정답 노출 방지).
    final graph = _graphSqrt(a, p, q, showFormula: false);
    final wrong = <String>[
      'y=${_fmtSqrt(a, -p, q)}',
      'y=${_fmtSqrt(-a, p, q)}',
      'y=${_fmtSqrt(a, p, q == 0 ? 1 : -q)}',
      'y=${_fmtSqrt(a > 0 ? a + 1 : a - 1, p, q)}',
    ];
    final why = _radEx(
      '시작점 → p, q\n한 점 → a',
      '시작점이 ($p, $q)${_jo(q, '이니까', '니까')} ${_ro('y=a√(${_radIn(p)})${_radTail(q)}')} 놓아. '
          '점 ($xv, $yv)${_jo(yv, '을', '를')} 넣으면 근호 안이 ${t * t}이라 $yv=${t}a${_radTail(q)}이고, a=$a${_jo(a, '이야', '야')}. '
          '그래서 y=$f${_jo(f, '이야', '야')}.',
    );
    switch (index % 5) {
      case 0:
        return _mc(
          question:
              '오른쪽 그래프는 점 ($p, $q)에서 시작하고 점 ($xv, $yv)${_jo(yv, '을', '를')} 지난다. 이 그래프의 식은?',
          correct: 'y=$f',
          distractors: wrong,
          explanation: why,
          graph: graph,
        );
      case 1:
        return _mc(
          question:
              'y=a√(x-p)+q 의 그래프가 점 ($p, $q)에서 시작하고 점 ($xv, $yv)${_jo(yv, '을', '를')} 지날 때, 이 함수의 식은?',
          correct: 'y=$f',
          distractors: wrong,
          explanation: why,
          graph: graph,
        );
      case 2:
        final g = _fmtSqrt(1, p, q);
        return _mc(
          question: 'y=√x 의 그래프를 x축 방향으로 $p만큼, y축 방향으로 $q만큼 평행이동한 그래프의 식은?',
          correct: 'y=$g',
          distractors: [
            'y=${_fmtSqrt(1, -p, q)}',
            'y=${_fmtSqrt(1, p, q == 0 ? 1 : -q)}',
            'y=${_fmtSqrt(-1, p, q)}',
            'y=${_fmtSqrt(1, q, p)}',
          ],
          explanation: _radEx(
            'p=$p, q=$q',
            'x축 방향으로 $p만큼 옮기면 x 대신 x-($p)${_jo(p, '을', '를')} 넣어서 √(${_radIn(p)})${_jo(_radIn(p), '이', '가')} 돼. '
                'y축 방향으로 $q만큼 옮기면 ${q == 0 ? '그대로' : '$q${_jo(q, '을', '를')} 더해'}. '
                '그래서 y=$g이고 시작점은 ($p, $q)${_jo(q, '이야', '야')}.',
          ),
          graph: _graphSqrt(1, p, q, showFormula: false),
        );
      case 3:
        final t2 = 2 + _random.nextInt(2); // 2,3
        final x2 = p + t2 * t2;
        final y2 = a * t2 + q;
        return _mc(
          question:
              'y=a√(${_radIn(p)})${_radTail(q)} 의 그래프가 점 ($x2, $y2)${_jo(y2, '을', '를')} 지날 때 상수 a의 값은?',
          correct: '$a',
          distractors: ['${-a}', '${a * t2}', '${a + 1}', '$y2'],
          explanation: _radEx(
            '$y2=a·√${t2 * t2}${_radTail(q)}',
            '점의 좌표를 넣으면 근호 안이 $x2${p > 0 ? '-$p' : '+${-p}'}=${t2 * t2}${_jo(t2 * t2, '이야', '야')}. '
                '√${t2 * t2}=$t2이니까 $y2=${t2}a${_radTail(q)}, 그래서 a=$a${_jo(a, '이야', '야')}.',
          ),
          graph: _graphSqrt(a, p, q, showFormula: false),
        );
      default:
        return _mc(
          question:
              '오른쪽 그래프의 시작점은 ($p, $q)이고 점 ($xv, $yv)${_jo(yv, '을', '를')} 지난다. y=a√(x-p)+q 에서 a+p+q 의 값은?',
          correct: '${a + p + q}',
          distractors: [
            '${-a + p + q}',
            '${a - p + q}',
            '${a + p - q}',
            '${a + p + q + 1}',
          ],
          explanation: _radEx(
            'p=$p, q=$q, a=$a',
            '시작점에서 p=$p, q=$q${_jo(q, '이야', '야')}. '
                '점 ($xv, $yv)${_jo(yv, '을', '를')} 넣으면 $yv=${t}a${_radTail(q)}이라 a=$a${_jo(a, '이야', '야')}. '
                '그래서 a+p+q=${a + p + q}${_jo(a + p + q, '이야', '야')}.',
          ),
          graph: graph,
        );
    }
  }

  // ── 무리: 그래프 읽기 (식 숨김) ─────────────────────────────

  String _radDom(int inner, int p) => inner > 0 ? 'x≥$p' : 'x≤$p';
  String _radRan(int al, int q) => al > 0 ? 'y≥$q' : 'y≤$q';

  /// 그래프 읽기용 무작위 설정: 시작점 (p,q) 0 아님, p≠q, 표시 점이 창(−6~6) 안.
  ({int al, int inner, int p, int q, int t}) _radReadSetup() {
    final inner = _random.nextBool() ? 1 : -1;
    final alAbs = 1 + _random.nextInt(2); // 1,2
    final al = _random.nextBool() ? alAbs : -alAbs;
    final t = alAbs == 1 ? 2 : 1;
    int p, q;
    do {
      p = (1 + _random.nextInt(2)) * (_random.nextBool() ? 1 : -1);
      q = (1 + _random.nextInt(2)) * (_random.nextBool() ? 1 : -1);
    } while (p == q);
    return (al: al, inner: inner, p: p, q: q, t: t);
  }

  String _radDirWord(int al, int inner) =>
      '${inner > 0 ? '오른쪽' : '왼쪽'} ${al > 0 ? '위' : '아래'}';

  /// H-FN-19: 그래프 → 정의역·치역
  MathProblem _radReadDomainRange() {
    final s = _radReadSetup();
    final mx = s.p + s.inner * s.t * s.t;
    final my = s.q + s.al * s.t;
    final dom = _radDom(s.inner, s.p);
    final ran = _radRan(s.al, s.q);
    return _mc(
      question:
          '오른쪽은 y=α√(a(x-p))+q 꼴인 무리함수의 그래프이고, '
          '그래프는 점 ($mx, $my)도 지난다. 이 함수의 정의역과 치역은?',
      correct: '정의역 $dom, 치역 $ran',
      distractors: [
        '정의역 ${_radDom(s.inner, s.q)}, 치역 ${_radRan(s.al, s.p)}',
        '정의역 ${_radDom(-s.inner, s.p)}, 치역 $ran',
        '정의역 $dom, 치역 ${_radRan(-s.al, s.q)}',
        '정의역 ${_radDom(s.inner, -s.p)}, 치역 ${_radRan(s.al, -s.q)}',
      ],
      explanation: _radEx(
        '시작점 (${s.p}, ${s.q})\n${_radDirWord(s.al, s.inner)}',
        '그래프는 시작점 (${s.p}, ${s.q})에서 ${_radDirWord(s.al, s.inner)}로 뻗어. '
            'x는 시작점에서 ${s.inner > 0 ? '오른쪽' : '왼쪽'}으로만 있으니까 정의역은 $dom, '
            'y는 시작점에서 ${s.al > 0 ? '위' : '아래'}로만 있으니까 치역은 $ran${_jo(s.q, '이야', '야')}. '
            '${s.al > 0 ? '점 ($mx, $my)도 그 범위 안에 있는지 확인해 봐.' : '아래로 뻗으니까 치역을 y≥${s.q}로 쓰면 틀려.'}',
      ),
      graph: _graphSqrt(
        s.al,
        s.p,
        s.q,
        showFormula: false,
        inner: s.inner,
        mark: [mx, my],
      ),
    );
  }

  /// H-FN-19: 그래프 → α, a 부호
  MathProblem _radReadSigns() {
    final s = _radReadSetup();
    final mx = s.p + s.inner * s.t * s.t;
    final my = s.q + s.al * s.t;
    String pat(int al, int inner) =>
        'α${al > 0 ? '>' : '<'}0, a${inner > 0 ? '>' : '<'}0';
    return _mc(
      question:
          '오른쪽 그래프는 y=α√(a(x-p))+q 꼴이고 점 ($mx, $my)${_rEul(my)} 지난다. '
          'α와 a의 부호로 옳은 것은?',
      correct: pat(s.al, s.inner),
      distractors: [
        pat(-s.al, s.inner),
        pat(s.al, -s.inner),
        pat(-s.al, -s.inner),
        'α=0, a${s.inner > 0 ? '>' : '<'}0',
      ],
      explanation: _radEx(
        '좌우 → a, 상하 → α',
        '그래프가 시작점에서 ${s.inner > 0 ? '오른쪽' : '왼쪽'}으로 뻗으니까 '
            '근호 안 계수 a는 ${s.inner > 0 ? '양수' : '음수'}야. '
            '시작점보다 ${s.al > 0 ? '위' : '아래'}로 가니까 바깥 계수 α는 '
            '${s.al > 0 ? '양수' : '음수'}야.',
      ),
      graph: _graphSqrt(
        s.al,
        s.p,
        s.q,
        showFormula: false,
        inner: s.inner,
        mark: [mx, my],
      ),
    );
  }

  /// 곡선이 지나는 사분면(축 위 점 제외)을 촘촘한 표본으로 구한다.
  List<int> _radQuadrants(int al, int inner, int p, int q) {
    final set = <int>{};
    for (var i = 1; i <= 4000; i++) {
      final t = i * 0.01; // √ 값 0~40
      final x = p + inner * t * t;
      final y = q + al * t;
      if (x == 0 || y == 0) continue;
      set.add(x > 0 ? (y > 0 ? 1 : 4) : (y > 0 ? 2 : 3));
    }
    return set.toList()..sort();
  }

  String _radQuadName(List<int> qs) => '제${qs.join('·')}사분면';

  /// H-FN-20: 그래프 → 지나는 사분면
  MathProblem _radReadQuadrants() {
    final s = _radReadSetup();
    final qs = _radQuadrants(s.al, s.inner, s.p, s.q);
    final correct = _radQuadName(qs);
    final wrong = <String>[];
    for (var k = 1; k <= 4; k++) {
      final alt = {...qs};
      if (!alt.remove(k)) alt.add(k);
      if (alt.isEmpty) continue;
      final name = _radQuadName(alt.toList()..sort());
      if (name != correct && !wrong.contains(name)) wrong.add(name);
    }
    final startQ = s.p > 0 ? (s.q > 0 ? 1 : 4) : (s.q > 0 ? 2 : 3);
    return _mc(
      question:
          '오른쪽은 점 (${s.p + s.inner * s.t * s.t}, ${s.q + s.al * s.t})${_rEul(s.q + s.al * s.t)} 지나는 '
          '무리함수의 그래프이다. 이 그래프가 지나는 사분면을 모두 고른 것은?',
      correct: correct,
      distractors: wrong,
      explanation: _radEx(
        '시작점 → 방향 → 축과 만남',
        '시작점 (${s.p}, ${s.q})은 제$startQ사분면에 있고, '
            '그래프는 ${_radDirWord(s.al, s.inner)}로 끝없이 뻗어. '
            '가는 길에 x축이나 y축을 넘을 때마다 사분면이 바뀌니까, '
            '그래프가 지나는 곳은 $correct야.',
      ),
      graph: _graphSqrt(
        s.al,
        s.p,
        s.q,
        showFormula: false,
        inner: s.inner,
        mark: [s.p + s.inner * s.t * s.t, s.q + s.al * s.t],
      ),
    );
  }

  /// H-FN-21: 그래프의 두 점 → 다른 x에서의 값
  MathProblem _radReadValue() {
    final s = _radReadSetup();
    final mx = s.p + s.inner * s.t * s.t;
    final my = s.q + s.al * s.t;
    const t2 = 3;
    final k = s.p + s.inner * t2 * t2;
    final ans = s.q + s.al * t2;
    return _mc(
      question:
          '오른쪽 무리함수의 그래프는 시작점과 점 ($mx, $my)${_rEul(my)} 지난다. '
          '이 그래프가 점 ($k, m)을 지날 때 m의 값은?',
      correct: '$ans',
      distractors: [
        '${s.q + s.al * t2 * t2}',
        '${s.q - s.al * t2}',
        '${ans + 1}',
        '${s.q + s.al * 2}',
        '${ans - 1}',
      ],
      explanation: _radEx(
        '시작점 (${s.p}, ${s.q})\n점 ($mx, $my) → α=${s.al}',
        '시작점에서 x가 ${s.t * s.t}만큼 갈 때 y가 ${s.al * s.t}만큼 변하니까 '
            '√ 값이 1 늘 때마다 y는 ${s.al}씩 변해. '
            'x=$k${_jo(k, '은', '는')} 시작점에서 9만큼 떨어져서 √9=3이니까 '
            'm=${s.q}+(${s.al})×3=$ans${_jo(ans, '이야', '야')}.',
      ),
      graph: _graphSqrt(
        s.al,
        s.p,
        s.q,
        showFormula: false,
        inner: s.inner,
        mark: [mx, my],
      ),
    );
  }

  /// H-FN-21: 그래프 → 구간에서의 치역(최대·최소)
  MathProblem _radReadInterval() {
    final s = _radReadSetup();
    // 구간: 시작점에서 √ 값이 1~2 인 x
    final x1 = s.p + s.inner * 1;
    final x2 = s.p + s.inner * 4;
    final lo = min(x1, x2), hi = max(x1, x2);
    final y1 = s.q + s.al * 1, y2 = s.q + s.al * 2;
    final ymin = min(y1, y2), ymax = max(y1, y2);
    final correct = '$ymin≤y≤$ymax';
    final w1 = s.q + s.al, w4 = s.q + 4 * s.al; // t² 로 착각
    return _mc(
      question:
          '오른쪽은 시작점이 (${s.p}, ${s.q})인 무리함수의 그래프이다. '
          '$lo≤x≤$hi 일 때 y의 값의 범위는?',
      correct: correct,
      distractors: [
        '${min(s.q, ymin)}≤y≤${max(s.q, ymax)}',
        '${min(w1, w4)}≤y≤${max(w1, w4)}',
        '$ymin≤y≤${ymax + 1}',
        '${ymin - 1}≤y≤$ymax',
        '$lo≤y≤$hi',
      ],
      explanation: _radEx(
        'x=$x1 → y=$y1\nx=$x2 → y=$y2',
        '그래프는 시작점 (${s.p}, ${s.q})에서 한 방향으로만 ${s.al > 0 ? '올라가' : '내려가'}니까 '
            '구간 양 끝에서 최대·최소가 나와. '
            '그래프에서 x=$x1일 때 y=$y1, x=$x2일 때 y=$y2이니까 '
            '범위는 $correct${_jo(ymax, '이야', '야')}.',
      ),
      graph: _graphSqrt(
        s.al,
        s.p,
        s.q,
        showFormula: false,
        inner: s.inner,
        mark: [x2, y2],
      ),
    );
  }

  MathProblem _radReview(int index) {
    switch (index % 4) {
      case 0:
        return _radStandard(index);
      case 1:
        return _radEqToGraph(index);
      case 2:
        return _radGraphToEq(index);
      default:
        // 그래프 읽기(식 숨김) 돌림
        return switch ((index ~/ 4) % 5) {
          0 => _radReadDomainRange(),
          1 => _radReadSigns(),
          2 => _radReadQuadrants(),
          3 => _radReadValue(),
          _ => _radReadInterval(),
        };
    }
  }

  // ── 지수와 로그 (H-FN-31~42) ─────────────────────────────

  String _bPow(int b, int e) => '$b${mmSup(e)}';

  MathProblem _expMeaningMore(int index) {
    final kind = index % 3;
    final b = 2 + (index % 5);
    final e = 2 + ((index ~/ 3) % 4);
    if (kind == 0) {
      final v = _powInt(b, e);
      final correct = '$v';
      return _mc(
        question: '$b${mmSup(e)} 의 값은?',
        correct: correct,
        distractors: _fourChoices(correct, [
          '${v + b}',
          '${_powInt(b, e - 1)}',
          '${v + 1}',
          '${b * e}',
        ]),
        explanation: '【거듭제곱】\n$b 를 $e 번 곱하면 $v 이야.',
      );
    }
    if (kind == 1) {
      final den = _powInt(b, e);
      final correct = '1/$den';
      return _mc(
        question: '$b⁻${mmSup(e)} 의 값은?',
        correct: correct,
        distractors: _fourChoices(correct, [
          '$den',
          '1/${den * b}',
          '−$den',
          '$b/$e',
        ]),
        explanation: '【음수 지수】\n$b⁻${mmSup(e)}=1/$b${mmSup(e)}=1/$den.',
      );
    }
    final mag = _powInt(b, e);
    final neg = e.isOdd;
    final correct = neg ? '−$mag' : '$mag';
    return _mc(
      question: '(−$b)${mmSup(e)} 의 값은?',
      correct: correct,
      distractors: _fourChoices(correct, [
        neg ? '$mag' : '−$mag',
        '−${mag + b}',
        '${mag + 1}',
        '$b',
      ]),
      explanation: neg
          ? '【홀수 제곱】\n(−$b) 를 $e 번 곱하면 −$mag 이야.'
          : '【짝수 제곱】\n(−$b) 를 $e 번 곱하면 $mag 이야.',
    );
  }

  MathProblem _expLawsMore(int index) {
    final b = 2 + (index % 4);
    final m = 1 + ((index ~/ 2) % 5);
    final n = 1 + ((index ~/ 3) % 5);
    final kind = index % 3;
    if (kind == 0) {
      final sum = m + n;
      final correct = _bPow(b, sum);
      return _mc(
        question: '$b${mmSup(m)} · $b${mmSup(n)} = ?',
        correct: correct,
        distractors: _fourChoices(correct, [
          _bPow(b, m * n == sum ? sum + 2 : m * n),
          _bPow(b, sum + 1),
          _bPow(b + 1, sum),
          _bPow(b, (m - n).abs() == sum ? sum + 3 : (m - n).abs()),
        ]),
        explanation: '【곱】\n같은 밑의 곱은 지수를 더해. $correct.',
      );
    }
    if (kind == 1) {
      final hi = m + n;
      final correct = _bPow(b, n);
      return _mc(
        question: '$b${mmSup(hi)} / $b${mmSup(m)} = ?',
        correct: correct,
        distractors: _fourChoices(correct, [
          _bPow(b, hi),
          _bPow(b, m),
          _bPow(b, hi + m),
          _bPow(b + 1, n),
        ]),
        explanation:
            '【몫】\n밑이 같으면 지수끼리 뺀다.\n$b${mmSup(hi)} / $b${mmSup(m)} = ${_bPow(b, hi - m)}.',
      );
    }
    final prod = m * n;
    final correct = _bPow(b, prod);
    return _mc(
      question: '($b${mmSup(m)})${mmSup(n)} = ?',
      correct: correct,
      distractors: _fourChoices(correct, [
        _bPow(b, m + n),
        _bPow(b, prod + 1),
        _bPow(b + 1, prod),
        _bPow(m, n),
      ]),
      explanation: '【거듭제곱의 거듭제곱】\n($b${mmSup(m)})${mmSup(n)}=$correct.',
    );
  }

  MathProblem _expRationalMore(int index) {
    final r = 2 + (index % 6);
    final n = 2 + ((index ~/ 6) % 2);
    final m = 1 + ((index ~/ 8) % 4);
    final base = _powInt(r, n);
    final value = _powInt(r, m);
    final correct = '$value';
    return _mc(
      question: '$base^{$m/$n} 의 값은?',
      correct: correct,
      distractors: _fourChoices(correct, [
        '$r',
        '$base',
        '${value + r}',
        '${m * n}',
      ]),
      explanation:
          '【유리수 지수】\n$base^{$m/$n}=($r${mmSup(n)})^{$m/$n}=$r${mmSup(m)}=$value.',
    );
  }

  MathProblem _expFnDefMore(int index) {
    final b = 2 + (index % 7);
    final k = (index ~/ 7) % 5 - 1;
    final kText = k < 0 ? '−1' : '$k';
    final correct = k < 0 ? '1/$b' : '${_powInt(b, k)}';
    return _mc(
      question: 'f(x)=$bˣ 일 때 f($kText)=?',
      correct: correct,
      distractors: _fourChoices(correct, [
        '$b',
        '${k.abs() + b}',
        k < 0 ? '−$b' : '1/$b',
        '${_powInt(b, k <= 0 ? 2 : k)}',
      ]),
      explanation: k < 0
          ? '【함숫값】\n$b⁻¹=1/$b. 정의역은 모든 실수이고 치역은 y>0 이야.'
          : '【함숫값】\n$b${mmSup(kText)}=$correct. 밑은 상수이고 지수가 변수야.',
    );
  }

  MathProblem _expFnGraphMore(int index) {
    final b = 2 + (index % 3);
    final p = (index ~/ 3) % 4;
    final q = (index ~/ 5) % 4;
    final expr = 'y=$b${mmSup(_shiftCore(p))}${_shiftTail(q)}';
    if (index % 2 == 0) {
      final correct = 'y=$q';
      return _mc(
        question: '$expr 의 수평점근선은?',
        correct: correct,
        distractors: _fourChoices(correct, [
          q == 0 ? 'y=1' : 'y=0',
          'x=$p',
          'y=${q + 1}',
          'x=0',
        ]),
        explanation: '【수평점근선】\n$expr 은 x가 한없이 작아지면 y=$q 에 가까워져.',
        graph: _graphExp(b, p, q),
      );
    }
    final y = 1 + q;
    final correct = '$y';
    return _mc(
      question: '$expr 에서 x=$p 일 때 함숫값은?',
      correct: correct,
      distractors: _fourChoices(correct, ['$q', '${y + 1}', '${y + b}', '0']),
      explanation: '【기준점】\nx=$p 이면 지수가 0이라 함숫값은 1+$q=$y 이야.',
      graph: _graphExp(b, p, q),
    );
  }

  MathProblem _expFnEqMore(int index) {
    final b = 2 + (index % 4);
    final add = 1 + ((index ~/ 4) % 5);
    final xAns = 1 + ((index ~/ 8) % 6);
    final right = xAns + add;
    final correct = '$xAns';
    return _mc(
      question: '$bˣ⁺${mmSup(add)}=$b${mmSup(right)} 이면 x=?',
      correct: correct,
      distractors: _fourChoices(correct, [
        '$right',
        '$add',
        '${xAns + 1}',
        '${xAns + b}',
      ]),
      explanation: '【밑이 같은 지수방정식】\n밑이 같으면 지수가 같아. x+$add=$right 이므로 x=$xAns.',
    );
  }

  MathProblem _logDefMore(int index) {
    final b = 2 + (index % 6);
    final e = 1 + ((index ~/ 6) % 5);
    final val = _powInt(b, e);
    final correct = '$e';
    return _mc(
      question: 'log_$b $val 의 값은?',
      correct: correct,
      distractors: _fourChoices(correct, [
        '$b',
        '$val',
        '${e + 1}',
        '${e + b}',
      ]),
      explanation: '【정의】\n$b${mmSup(e)}=$val 이므로 log_$b $val=$e.',
    );
  }

  MathProblem _logLawsMore(int index) {
    final b = 2 + (index % 4);
    final p = 1 + ((index ~/ 4) % 4);
    final q = 1 + ((index ~/ 6) % 4);
    final left = _powInt(b, p);
    final right = _powInt(b, q);
    final correct = '${p + q}';
    return _mc(
      question: 'log_$b $left + log_$b $right = ?',
      correct: correct,
      distractors: _fourChoices(correct, [
        '$p',
        '$q',
        '${p * q}',
        '${p + q + b}',
      ]),
      explanation:
          '【곱】\nlog_$b ($left·$right)=log_$b ${_powInt(b, p + q)}=${p + q}.',
    );
  }

  MathProblem _logChangeBaseMore(int index) {
    final n = 4 + (index % 36);
    final scaled = 3010 * n;
    final intPart = scaled ~/ 10000;
    final frac = (scaled % 10000).toString().padLeft(4, '0');
    if (index % 2 == 0) {
      final digits = intPart + 1;
      final correct = '$digits';
      return _mc(
        question: 'log 2≈0.3010 일 때 2${mmSup(n)} 의 자리수는?',
        correct: correct,
        distractors: _fourChoices(correct, [
          '$intPart',
          '${digits + 1}',
          '${digits - 1}',
          '$n',
        ]),
        explanation:
            '【자리수】\n'
            'log(2${mmSup(n)})=$n×0.3010=$intPart.$frac\n'
            '정수 부분 $intPart 이므로 자리수는 ${intPart + 1}.',
      );
    }
    final correct = '$intPart';
    return _mc(
      question: 'log 2≈0.3010 일 때 log(2${mmSup(n)}) 의 정수 부분은?',
      correct: correct,
      distractors: _fourChoices(correct, [
        '${intPart + 1}',
        '0.$frac',
        '${intPart + 2}',
        '$n',
      ]),
      explanation:
          '【정수 부분】\n'
          '$n×0.3010=$intPart.$frac\n'
          '정수 부분은 $intPart, 소수 부분은 0.$frac 이야.',
    );
  }

  MathProblem _logFnDefMore(int index) {
    final b = 2 + (index % 6);
    final e = 1 + ((index ~/ 6) % 5);
    final val = _powInt(b, e);
    final correct = '$e';
    return _mc(
      question: 'f(x)=log_$b x 일 때 f($val)=?',
      correct: correct,
      distractors: _fourChoices(correct, ['$b', '$val', '${e + 1}', '0']),
      explanation:
          '【함숫값】\n'
          '밑 $b 는 고정이고 진수 $val 이야. $b${mmSup(e)}=$val 이므로 f($val)=$e.',
    );
  }

  MathProblem _logFnGraphMore(int index) {
    final b = 2 + (index % 4);
    final kind = index % 3;
    if (kind == 0) {
      final k = 2 + ((index ~/ 3) % 24);
      final correct = '$k';
      return _mc(
        question: '$b^{log_$b $k} 의 값은?',
        correct: correct,
        distractors: _fourChoices(correct, ['${k + 1}', '${k - 1}', '$b', '0']),
        explanation:
            '【역관계】\n'
            '$b^{log_$b $k}=$k.\n'
            'y=$bˣ 의 역함수는 y=log_$b x 이고 y=x 에 대칭이야.',
        graph: _graphLog(b, 0, 0),
      );
    }
    if (kind == 1) {
      final p = (index ~/ 3) % 4;
      final correct = 'x=$p';
      final arg = _shiftCore(p);
      return _mc(
        question: 'y=log_$b ($arg) 의 수직점근선은?',
        correct: correct,
        distractors: _fourChoices(correct, [
          'y=$p',
          'x=${p + 1}',
          'y=0',
          'x=${p + 2}',
        ]),
        explanation: '【수직점근선】\n$arg=0 이면 수직점근선은 x=$p.',
        graph: _graphLog(b, p, 0),
      );
    }
    final p = (index ~/ 4) % 4;
    final q = (index ~/ 6) % 3;
    final correct = _pt(p + 1, q);
    return _mc(
      question: 'y=log_$b (${_shiftCore(p)})${_shiftTail(q)} 가 지나는 점은?',
      correct: correct,
      distractors: _fourChoices(correct, [
        _pt(p, q),
        _pt(p + 1, q + 1),
        _pt(1, 0),
        _pt(p, 1),
      ]),
      explanation: '【기준점】\n진수가 1이면 로그는 0이라 점 $correct 를 지나.',
      graph: _graphLog(b, p, q),
    );
  }

  MathProblem _expLogReviewMore(int index) {
    if (index % 2 == 0) {
      final k = 2 + (index % 28);
      final correct = '$k';
      return _mc(
        question: '2^{log_2 $k} + log_3 1 = ?',
        correct: correct,
        distractors: _fourChoices(correct, ['${k + 1}', '${k - 1}', '0', '1']),
        explanation: '【종합】\n2^{log_2 $k}=$k 이고 log_3 1=0 이므로 합은 $k.',
      );
    }
    final b = 2 + (index % 4);
    final m = 1 + ((index ~/ 4) % 5);
    final n = 1 + ((index ~/ 5) % 5);
    final correct = '$b${mmSup(m + n)}';
    return _mc(
      question: '$b${mmSup(m)} · $b${mmSup(n)} 을 한 거듭제곱으로 쓰면?',
      correct: correct,
      distractors: _fourChoices(correct, [
        '$b${mmSup(m * n)}',
        '$b${mmSup(m + n + 1)}',
        '${b + 1}${mmSup(m + n)}',
        '$b${mmSup((m - n).abs())}',
      ]),
      explanation: '【지수법칙】\n같은 밑의 곱은 지수의 합이야. $correct.',
    );
  }

  MathProblem _logEqMore(int index) {
    final b = 2 + (index % 4);
    final e = 1 + ((index ~/ 4) % 4);
    final c = 1 + ((index ~/ 9) % 6);
    final inside = _powInt(b, e);
    final x = inside + c;
    final correct = '$x';
    return _mc(
      question: 'log_$b (x−$c)=$e 의 해는? (진수 조건 확인)',
      correct: correct,
      distractors: _fourChoices(correct, [
        '$inside',
        '${inside - c}',
        '${b * e + c}',
        '${x + 1}',
      ]),
      explanation:
          '【로그방정식】\n'
          'x−$c=$b${mmSup(e)}=$inside 이므로 x=$x.\n'
          '진수 $inside>0 이라 검증을 통과해.',
    );
  }

  MathProblem _expLogIneqMore(int index) {
    final b = 2 + (index % 4);
    final k = 1 + ((index ~/ 4) % 8);
    if (index % 2 == 0) {
      final correct = '$b${mmSup(k + 2)} > $b${mmSup(k)}';
      return _mc(
        question: '$b${mmSup(k)} 와 $b${mmSup(k + 2)} 의 크기 비교로 옳은 것은?',
        correct: correct,
        distractors: _fourChoices(correct, [
          '$b${mmSup(k + 2)} < $b${mmSup(k)}',
          '$b${mmSup(k + 2)} = $b${mmSup(k)}',
          '$b${mmSup(k)} > $b${mmSup(k + 2)}',
          '비교 불가',
        ]),
        explanation: '【크기 비교】\n밑 $b>1 이면 지수가 큰 쪽이 커.',
      );
    }
    final correct = 'x>$k';
    return _mc(
      question: '$bˣ > $b${mmSup(k)} 이면 x의 범위는?',
      correct: correct,
      distractors: _fourChoices(correct, ['x<$k', 'x≥$k', 'x≤$k', 'x=$k']),
      explanation: '【지수부등식】\n밑 $b>1 이면 증가하므로 양변의 지수를 비교해 x>$k.',
    );
  }

  MathProblem _expLogShiftMore(int index) {
    final b = 2 + (index % 3);
    final p = 1 + ((index ~/ 3) % 4);
    final q = (index ~/ 5) % 4;
    final kind = index % 3;
    final expr = 'y=$b${mmSup(_shiftCore(p))}${_shiftTail(q)}';
    if (kind == 0) {
      final correct = 'y=$q';
      return _mc(
        question: '$expr 의 수평점근선은?',
        correct: correct,
        distractors: _fourChoices(correct, [
          q == 0 ? 'y=1' : 'y=0',
          'x=$p',
          'y=${q + 1}',
          'x=0',
        ]),
        explanation: '【이동】\n$expr 의 수평점근선은 y=$q 이야.',
        graph: _graphExp(b, p, q),
      );
    }
    if (kind == 1) {
      final arg = _shiftCore(p);
      final correct = 'x=$p';
      return _mc(
        question: 'y=log_$b ($arg) 의 수직점근선은?',
        correct: correct,
        distractors: _fourChoices(correct, [
          'x=0',
          'y=$p',
          'x=${p + 1}',
          'y=0',
        ]),
        explanation: '【이동】\n$arg=0 이면 수직점근선은 x=$p.',
        graph: _graphLog(b, p, 0),
      );
    }
    final y = 1 + q;
    final correct = '$y';
    return _mc(
      question: '$expr 에서 x=$p 일 때 함숫값은?',
      correct: correct,
      distractors: _fourChoices(correct, ['$q', '${y + 1}', '${y + b}', '0']),
      explanation: '【함숫값】\nx=$p 이면 지수가 0이라 함숫값은 $y 이야.',
      graph: _graphExp(b, p, q),
    );
  }

  MathProblem _expLogAdvancedMore(int index) {
    final kind = index % 3;
    if (kind == 0) {
      final c = 1 + (index % 6);
      final e = 1 + ((index ~/ 6) % 5);
      final pow = _powInt(2, e);
      final x = e + c;
      final correct = '$x';
      return _mc(
        question: '2ˣ⁻${mmSup(c)}=$pow 이면 x=?',
        correct: correct,
        distractors: _fourChoices(correct, ['$e', '$c', '${x + 1}', '$pow']),
        explanation: '【방정식】\n2ˣ⁻${mmSup(c)}=2${mmSup(e)} 이므로 x−$c=$e, x=$x.',
      );
    }
    if (kind == 1) {
      final n = 5 + (index % 24);
      final scaled = 3010 * n;
      final intPart = scaled ~/ 10000;
      final digits = intPart + 1;
      final correct = '$digits';
      return _mc(
        question: 'log 2≈0.3010 일 때 2${mmSup(n)} 의 자리수는?',
        correct: correct,
        distractors: _fourChoices(correct, [
          '$intPart',
          '${digits + 1}',
          '${digits - 1}',
          '$n',
        ]),
        explanation:
            '【자리수】\n'
            'log(2${mmSup(n)})=$n×0.3010 의 정수 부분은 $intPart.\n'
            '자리수는 ${intPart + 1}. 구한 뒤 자리수 공식을 검증해.',
      );
    }
    final b = 2 + (index % 4);
    final h = 3 + ((index ~/ 4) % 8);
    final correct = '$b${mmSup(h)}';
    return _mc(
      question: '매시간 $b 배가 될 때, 처음 1이면 $h 시간 후 양은?',
      correct: correct,
      distractors: _fourChoices(correct, [
        '${b + 1}${mmSup(h)}',
        '$b${mmSup(h + 1)}',
        '$h${mmSup(b)}',
        '${b * h}',
      ]),
      explanation: '【활용】\n매시간 $b 배이므로 $h 시간 후 $correct 이야.',
    );
  }

  // ── H-FN-31 지수1 (뜻·거듭제곱) 심화 ────────────────────

  MathProblem _expMeaning(int index) {
    if (index > 8 && index % 8 != 0) return _expMeaningMore(index);
    final b = 2 + (index % 4); // 2..5
    final e = 2 + (index % 3); // 2..4
    switch (index % 8) {
      case 0:
        return _mc(
          question: '2⁵ 의 값은?',
          correct: '32',
          distractors: ['10', '16', '25', '64'],
          explanation:
              '【거듭제곱】\n'
              '2를 5번 곱: 2·2·2·2·2=32.',
        );
      case 1:
        return _mc(
          question: 'a≠0 일 때 a⁰ 의 값은?',
          correct: '1',
          distractors: ['0', 'a', '∞', '정의 안 됨'],
          explanation:
              '【0제곱】\n'
              '0이 아닌 실수 a 에 대해 a⁰=1.',
        );
      case 2:
        return _mc(
          question: '3⁻² 와 같은 것은?',
          correct: '1/9',
          distractors: ['−9', '−6', '1/6', '9'],
          explanation:
              '【음수 지수】\n'
              'a⁻ⁿ=1/aⁿ → 1/3²=1/9.',
        );
      case 3:
        return _mc(
          question: '다음 중 밑이 2, 지수가 3 인 것은?',
          correct: '2³',
          distractors: ['3²', '2·3', '2+3', '23'],
          explanation:
              '【표기】\n'
              'aⁿ 에서 a=밑, n=지수.\n'
              '2³: 밑 2, 지수 3.',
        );
      case 4:
        return _mc(
          question: '(−2)³ 의 값은?',
          correct: '−8',
          distractors: ['8', '−6', '6', '1/8'],
          explanation:
              '【홀수 제곱】\n'
              '(−2)·(−2)·(−2)=−8.\n'
              '홀수 번 곱하면 음수.',
        );
      case 5:
        return _mc(
          question: '(−2)² 와 −2² 의 관계로 옳은 것은?',
          correct: '(−2)²=4, −2²=−4 (서로 다름)',
          distractors: ['둘 다 4', '둘 다 −4', '둘 다 −2', '정의 안 됨'],
          explanation:
              '【괄호 주의】\n'
              '(−2)²=4,  −2²=−(2²)=−4.',
        );
      case 6:
        return _mc(
          question: '${b}${mmSup(e)} 의 의미로 옳은 것은?',
          correct: '$b 를 $e 번 곱한 값',
          distractors: [
            '$b 와 $e 를 더한 값',
            '$e 를 $b 번 곱한 값',
            '$b 와 $e 를 곱한 값만',
            '항상 1',
          ],
          explanation:
              '【뜻】\n'
              'aⁿ 은 밑 a 를 n 번 곱한 것.',
        );
      default:
        return _mc(
          question: '(1/2)³ 의 값은?',
          correct: '1/8',
          distractors: ['1/6', '3/2', '1/2', '8'],
          explanation:
              '【분수 밑】\n'
              '(1/2)·(1/2)·(1/2)=1/8.',
        );
    }
  }

  // ── H-FN-32 지수2 (법칙) 심화 ────────────────────────────

  MathProblem _expLaws(int index) {
    if (index > 8 && index % 8 != 0) return _expLawsMore(index);
    switch (index % 8) {
      case 0:
        return _mc(
          question: '2³ · 2⁴ = ?',
          correct: '2⁷',
          distractors: ['2¹²', '4⁷', '2^{3/4}', '6⁷'],
          explanation:
              '【곱】\n'
              'aᵐ·aⁿ=aᵐ⁺ⁿ → 2³⁺⁴=2⁷.',
        );
      case 1:
        return _mc(
          question: '5⁷ / 5³ = ?',
          correct: '5⁴',
          distractors: ['5¹⁰', '5^{7/3}', '1', '5²¹'],
          explanation:
              '【몫】\n'
              'aᵐ/aⁿ=aᵐ⁻ⁿ → 5⁴.',
        );
      case 2:
        return _mc(
          question: '(3²)⁴ = ?',
          correct: '3⁸',
          distractors: ['3⁶', '9⁴', '3¹⁶', '6⁴'],
          explanation:
              '【거듭제곱】\n'
              '(aᵐ)ⁿ=aᵐⁿ → 3⁸.',
        );
      case 3:
        return _mc(
          question: '다음 중 옳은 지수법칙은?',
          correct: 'aᵐ · aⁿ = aᵐ⁺ⁿ',
          distractors: [
            'aᵐ + aⁿ = aᵐ⁺ⁿ',
            '(a+b)ⁿ = aⁿ + bⁿ',
            'aᵐ · aⁿ = aᵐⁿ',
            'aᵐ / aⁿ = aᵐ⁺ⁿ',
          ],
          explanation:
              '【법칙 판별】\n'
              '곱 → 지수 합.\n'
              '합의 거듭제곱은 일반적으로 분배 안 됨.',
        );
      case 4:
        return _mc(
          question: '(2·3)⁴ = ?',
          correct: '2⁴ · 3⁴',
          distractors: ['2⁴ + 3⁴', '5⁴', '2·3⁴', '6'],
          explanation:
              '【곱의 거듭제곱】\n'
              '(ab)ⁿ=aⁿ bⁿ.',
        );
      case 5:
        return _mc(
          question: '4³ · 4⁻¹ = ?',
          correct: '4²',
          distractors: ['4⁴', '4⁻³', '1', '4'],
          explanation:
              '【계산】\n'
              '4³⁺⁽⁻¹⁾=4²=16.',
        );
      case 6:
        return _mc(
          question: '2⁵ · 2⁻² · 2 = ?',
          correct: '2⁴',
          distractors: ['2³', '2⁵', '2⁶', '2⁻¹'],
          explanation:
              '【연쇄】\n'
              '2⁵⁻²⁺¹=2⁴=16.',
        );
      default:
        return _mc(
          question: '8 / 2³ 을 지수로 간단히 하면?',
          correct: '2⁰',
          distractors: ['2⁶', '2⁹', '2¹', '1/2'],
          explanation:
              '【밑 통일】\n'
              '2³ / 2³ = 2⁰ = 1.',
        );
    }
  }

  // ── H-FN-33 지수3 (근·유리수 지수) 심화 ─────────────────

  MathProblem _expRational(int index) {
    if (index > 8 && index % 8 != 0) return _expRationalMore(index);
    switch (index % 8) {
      case 0:
        return _mc(
          question: '√9 와 같은 지수는?',
          correct: '9^{1/2}',
          distractors: ['9²', '9⁻²', '1/9', '9^{1/9}'],
          explanation:
              '【제곱근】\n'
              '√a (a≥0) 를 지수로 쓰면\na^{1/2}.',
        );
      case 1:
        return _mc(
          question: '8^{2/3} 의 값은?',
          correct: '4',
          distractors: ['2', '16', '64', '1/4'],
          explanation:
              '【유리수 지수】\n'
              '(8^{1/3})² = 2² = 4.\n'
              '(또는 (8²)^{1/3}=64^{1/3}=4)',
        );
      case 2:
        return _mc(
          question: '27^{1/3} 의 값은?',
          correct: '3',
          distractors: ['9', '1/3', '27', '81'],
          explanation:
              '【세제곱근】\n'
              '3³=27 → 27^{1/3}=3.',
        );
      case 3:
        return _mc(
          question: 'a>0 일 때 a^{−1/2} = ?',
          correct: '1/√a',
          distractors: ['√a', '−√a', 'a²', '√(−a)'],
          explanation:
              '【음수 분수 지수】\n'
              'a^{−1/2}=1/a^{1/2}\n  = 1/√a.',
        );
      case 4:
        return _mc(
          question: '16^{3/4} 의 값은?',
          correct: '8',
          distractors: ['4', '2', '64', '12'],
          explanation:
              '【계산】\n'
              '(16^{1/4})³ = 2³ = 8.',
        );
      case 5:
        return _mc(
          question: 'a^{m/n} (a>0) 과 같은 것은?',
          correct: '(a^{1/n})ᵐ',
          distractors: ['aᵐ⁺ⁿ', 'aᵐ + aⁿ', '(a+n)ᵐ', 'n^{a/m}'],
          explanation:
              '【정의】\n'
              'a^{m/n}=(a^{1/n})ᵐ=(aᵐ)^{1/n}.',
        );
      case 6:
        return _mc(
          question: '9^{−1/2} 의 값은?',
          correct: '1/3',
          distractors: ['−3', '3', '−1/3', '9'],
          explanation:
              '【계산】\n'
              '9^{1/2}=3 → 9^{−1/2}=1/3.',
        );
      default:
        return _mc(
          question: '32^{2/5} 의 값은?',
          correct: '4',
          distractors: ['2', '8', '16', '1/4'],
          explanation:
              '【계산】\n'
              '(32^{1/5})² = 2² = 4.',
        );
    }
  }

  // ── H-FN-34 지수함수1 (정의) 심화 ─────────────────────────

  MathProblem _expFnDef(int index) {
    if (index > 8 && index % 8 != 0) return _expFnDefMore(index);
    switch (index % 8) {
      case 0:
        return _mc(
          question: '지수함수 f(x)=aˣ (a>0,a≠1) 의 정의역은?',
          correct: '모든 실수',
          distractors: ['x>0', 'x≥0', 'x≠0', 'x>1'],
          explanation:
              '【정의역】\n'
              '실수 x 전체에 대해 aˣ 가 정의돼.',
        );
      case 1:
        return _mc(
          question: 'y=2ˣ 의 치역은?',
          correct: 'y>0',
          distractors: ['모든 실수', 'y≥0', 'y≥1', 'y≥2'],
          explanation:
              '【치역】\n'
              '지수함수 값은 항상 양수 (0,∞).',
        );
      case 2:
        return _mc(
          question: 'y=aˣ 그래프가 반드시 지나는 점은?',
          correct: '(0,1)',
          distractors: ['(1,0)', '(0,0)', '(1,1)', '(a,0)'],
          explanation:
              '【기본 점】\n'
              'a⁰=1 이므로 (0,1).',
        );
      case 3:
        return _mc(
          question: '다음 중 지수함수 y=aˣ 의 밑이 될 수 없는 것은?',
          correct: 'a=1',
          distractors: ['a=2', 'a=1/2', 'a=3', 'a=10'],
          explanation:
              '【밑 조건】\n'
              'a>0, a≠1.\n'
              'a=1 이면 y=1 (상수함수).',
        );
      case 4:
        return _mc(
          question: 'f(x)=3ˣ 일 때 f(2)=?',
          correct: '9',
          distractors: ['6', '8', '27', '3'],
          explanation:
              '【함숫값】\n'
              'f(2)=3²=9.\n'
              '밑 3, 지수 2 를 대입해.',
        );
      case 5:
        return _mc(
          question: '지수함수 f(x)=aˣ 에 대한 설명으로 옳은 것은?',
          correct: '지수가 변수이고 밑 a 는 상수(a>0,a≠1)',
          distractors: [
            '밑이 변수이고 지수는 항상 2',
            '치역은 모든 실수',
            '정의역은 x>0',
            '반드시 (1,0) 을 지난다',
          ],
          explanation:
              '【정의】\n'
              'f(x)=aˣ: 밑 a 는 고정 상수,\n'
              '지수가 변수 x 이야 (a>0, a≠1).',
        );
      case 6:
        return _mc(
          question: 'f(x)=2ˣ 일 때 f(0), f(1), f(−1) 은?',
          correct: '1, 2, 1/2',
          distractors: ['0, 2, −2', '1, 1, 1', '2, 2, 2', '1, 1/2, 2'],
          explanation:
              '【대입】\n'
              '2⁰=1, 2¹=2, 2⁻¹=1/2.',
        );
      default:
        return _mc(
          question: 'y=(1/2)ˣ 에 대한 설명으로 옳은 것은?',
          correct: '지수함수이다 (밑 1/2, 0<밑<1)',
          distractors: ['밑이 1이므로 상수함수', '치역이 y≤0', '정의역이 x>0', '지수함수가 아니다'],
          explanation:
              '【0<a<1】\n'
              '밑 1/2 은 0과 1 사이 → 지수함수(감소).',
        );
    }
  }

  // ── H-FN-35 지수함수2 그래프 성질 심화 ────────────────────

  MathProblem _expFnGraph(int index) {
    if (index > 8 && index % 8 != 0) return _expFnGraphMore(index);
    return _withGraph(_expFnGraphFixed(index), _expGraphForWheel(index % 8));
  }

  MathProblem _expFnGraphFixed(int index) {
    switch (index % 8) {
      case 0:
        return _mc(
          question: 'a>1 일 때 y=aˣ 는?',
          correct: '증가함수',
          distractors: ['감소함수', '상수함수', '우함수', '기함수'],
          explanation:
              '【a>1】\n'
              '밑이 1보다 크면 x가 커질수록 aˣ 증가.',
        );
      case 1:
        return _mc(
          question: '0<a<1 일 때 y=aˣ 는?',
          correct: '감소함수',
          distractors: ['증가함수', '치역 y<0', '정의역 x>0', '점 (1,0) 통과'],
          explanation:
              '【0<a<1】\n'
              '밑이 0과 1 사이면 감소함수.',
        );
      case 2:
        return _mc(
          question: 'y=2ˣ 에서 x→−∞ 일 때 y는?',
          correct: '0에 한없이 가까워진다 (양수)',
          distractors: ['∞', '−∞', '2', '1'],
          explanation:
              '【점근】\n'
              'x축이 수평점근선, 위쪽(양수)에서 접근.',
        );
      case 3:
        return _mc(
          question: 'y=(1/2)ˣ 와 y=2ˣ 의 관계는?',
          correct: 'y축에 대하여 대칭',
          distractors: ['원점 대칭', 'x축 대칭', '일치', '수직'],
          explanation:
              '【대칭】\n'
              '(1/2)ˣ = 2⁻ˣ → y축 대칭.',
        );
      case 4:
        return _mc(
          question: 'y=aˣ 그래프가 x축과 만나는가?',
          correct: '만나지 않는다 (y>0)',
          distractors: ['(0,0)에서 만남', '(1,0)', '두 점에서 만남', '접한다'],
          explanation:
              '【치역】\n'
              '치역 (0,∞) 이므로 x축과 만나지 않음.',
        );
      case 5:
        return _mc(
          question: 'y=2ˣ 와 y=3ˣ (x>0) 에 대해 옳은 것은?',
          correct: '3ˣ 가 2ˣ 보다 크다 (가파름)',
          distractors: ['항상 2ˣ 가 더 크다', '두 그래프가 일치', '둘 다 감소', 'x축 아래에서 만남'],
          explanation:
              '【비교】\n'
              'x>0, 밑이 클수록 값이 커 더 가파름.',
        );
      case 6:
        return _mc(
          question: 'y=aˣ (a>1) 에서 x→∞ 일 때 y는?',
          correct: '∞ 로 발산',
          distractors: ['0', '1', 'a', '−∞'],
          explanation:
              '【증가】\n'
              'a>1 이면 x→∞ 일 때 y→∞.',
        );
      default:
        return _mc(
          question: '다음 중 y=aˣ 그래프의 공통점이 아닌 것은?',
          correct: '점 (1,0) 을 지난다',
          distractors: ['점 (0,1) 을 지난다', 'y>0', 'x축이 수평점근선', '정의역은 모든 실수'],
          explanation:
              '【공통】\n'
              '(0,1) 은 공통. (1,0) 은 로그 쪽 특징.',
        );
    }
  }

  // ── H-FN-36 지수방정식 (고2: 밑 통일·치환) ───────────────

  MathProblem _expFnEq(int index) {
    if (index > 10 && index % 10 != 0) return _expFnEqMore(index);
    switch (index % 10) {
      case 0:
        return _mc(
          question: '2ˣ⁺¹=2⁵ 이면 x=?',
          correct: '4',
          distractors: ['5', '6', '3', '1'],
          explanation:
              '【기본형】\n'
              '밑 같음 → x+1=5 → x=4.',
        );
      case 1:
        return _mc(
          question: '3²ˣ=3ˣ⁺³ 이면 x=?',
          correct: '3',
          distractors: ['2', '0', '1', '6'],
          explanation:
              '【지수 등식】\n'
              '2x=x+3 → x=3.',
        );
      case 2:
        return _mc(
          question: '4ˣ = 2⁶ 이면 x=?',
          correct: '3',
          distractors: ['6', '2', '4', '1'],
          explanation:
              '【밑 통일】\n'
              '(2²)ˣ=2²ˣ=2⁶ → 2x=6 → x=3.',
        );
      case 3:
        return _mc(
          question: '4ˣ = 8 이면 x=?',
          correct: '3/2',
          distractors: ['2', '3', '1', '4'],
          explanation:
              '【밑 통일】\n'
              '2²ˣ=2³ → 2x=3 → x=3/2.',
        );
      case 4:
        return _mc(
          question: '5ˣ=1 이면 x=?',
          correct: '0',
          distractors: ['1', '5', '−1', '해 없음'],
          explanation:
              '【특수값】\n'
              'a⁰=1 → x=0.',
        );
      case 5:
        return _mc(
          question: '9ˣ = 3⁴ 이면 x=?',
          correct: '2',
          distractors: ['4', '1', '8', '1/2'],
          explanation:
              '【밑 통일】\n'
              '3²ˣ=3⁴ → 2x=4 → x=2.',
        );
      case 6:
        // 치환: 4^x - 2^{x+1} - 8 = 0 → t=2^x, t^2 - 2t - 8=0 → t=4
        return _mc(
          question:
              '4ˣ − 2ˣ⁺¹ − 8 = 0 의 해는?\n'
              '(힌트: t=2ˣ 로 치환, t>0)',
          correct: 'x=2',
          distractors: ['x=1', 'x=3', 'x=4', 'x=0'],
          explanation:
              '【치환】\n'
              '4ˣ=(2ˣ)², 2ˣ⁺¹=2t\n'
              't²−2t−8=0 → (t−4)(t+2)=0\n'
              't=4 → 2ˣ=4 → x=2.',
        );
      case 7:
        return _mc(
          question: '2ˣ + 2ˣ⁺¹ = 24 이면 x=?',
          correct: '3',
          distractors: ['2', '4', '5', '1'],
          explanation:
              '【공통인수】\n'
              '2ˣ(1+2)=24 → 3·2ˣ=24\n'
              '2ˣ=8 → x=3.',
        );
      case 8:
        return _mc(
          question: '지수방정식 aᶠ⁽ˣ⁾=aᵍ⁽ˣ⁾ (a>0,a≠1) 이면?',
          correct: 'f(x)=g(x)',
          distractors: ['f(x)+g(x)=0', 'f(x)·g(x)=1', '항상 해 없음', 'f(x)=a'],
          explanation:
              '【정리】\n'
              '밑이 같으면 지수 비교.',
        );
      default:
        return _mc(
          question: '8ˣ = 2ˣ⁺⁶ 이면 x=?',
          correct: '3',
          distractors: ['2', '6', '1', '4'],
          explanation:
              '【밑 통일】\n'
              '(2³)ˣ=2³ˣ=2ˣ⁺⁶\n'
              '3x=x+6 → 2x=6 → x=3.',
        );
    }
  }

  // ── H-FN-37 로그1 뜻 심화 ───────────────────────────────

  MathProblem _logDef(int index) {
    if (index > 8 && index % 8 != 0) return _logDefMore(index);
    switch (index % 8) {
      case 0:
        return _mc(
          question: 'log_2 8 의 값은?',
          correct: '3',
          distractors: ['2', '4', '8', '1/3'],
          explanation:
              '【정의】\n'
              '2³=8 → log_2 8=3.',
        );
      case 1:
        return _mc(
          question: 'log_a M = x 의 뜻으로 옳은 것은?',
          correct: 'aˣ = M',
          distractors: ['a^M = x', 'xᵃ = M', 'Mˣ = a', 'a + x = M'],
          explanation:
              '【정의】\n'
              '로그는 지수 관계 aˣ=M 의 역 표기.',
        );
      case 2:
        return _mc(
          question: 'log_5 1 의 값은?',
          correct: '0',
          distractors: ['1', '5', '−1', '정의 안 됨'],
          explanation:
              '【기본값】\n'
              'a⁰=1 → log_a 1=0.',
        );
      case 3:
        return _mc(
          question: 'log_10 100 의 값은?',
          correct: '2',
          distractors: ['10', '100', '1', '0'],
          explanation:
              '【계산】\n'
              '10²=100 → log_10 100=2.',
        );
      case 4:
        return _mc(
          question: 'log_3 (1/9) 의 값은?',
          correct: '−2',
          distractors: ['2', '1/2', '−1/2', '9'],
          explanation:
              '【음수 로그】\n'
              '3⁻²=1/9 → log_3(1/9)=−2.',
        );
      case 5:
        return _mc(
          question: '로그 log_a M 에서 진수 M 의 조건은?',
          correct: 'M>0',
          distractors: ['M≥0', 'M≠0', 'M>1', 'M≥1'],
          explanation:
              '【진수】\n'
              '실수 로그에서 진수는 양수 M>0.',
        );
      case 6:
        return _mc(
          question: 'log_4 2 의 값은?',
          correct: '1/2',
          distractors: ['2', '4', '1/4', '−1/2'],
          explanation:
              '【계산】\n'
              '4^{1/2}=2 → log_4 2=1/2.',
        );
      default:
        return _mc(
          question: 'log_7 7 의 값은?',
          correct: '1',
          distractors: ['0', '7', '49', '1/7'],
          explanation:
              '【기본값】\n'
              'log_a a=1 (a¹=a).',
        );
    }
  }

  // ── H-FN-38 로그2 성질 심화 ─────────────────────────────

  MathProblem _logLaws(int index) {
    if (index > 8 && index % 8 != 0) return _logLawsMore(index);
    switch (index % 8) {
      case 0:
        return _mc(
          question: 'log_a (MN) = ? (M,N>0)',
          correct: 'log_a M + log_a N',
          distractors: [
            'log_a M · log_a N',
            'log_a M − log_a N',
            'log_a (M+N)',
            'M log_a N',
          ],
          explanation:
              '【곱】\n'
              '곱의 로그 = 로그의 합.',
        );
      case 1:
        return _mc(
          question: 'log_2 8 + log_2 4 = ?',
          correct: '5',
          distractors: ['12', '32', '2', '1'],
          explanation:
              '【계산】\n'
              '3+2=5. 또는 log_2 32=5.',
        );
      case 2:
        return _mc(
          question: 'log_a (Mᵏ) = ?',
          correct: 'k log_a M',
          distractors: [
            'log_a (kM)',
            'log_a M + k',
            '(log_a M)ᵏ',
            'log_a M / k',
          ],
          explanation:
              '【거듭제곱】\n'
              'log_a (Mᵏ)=k log_a M.',
        );
      case 3:
        return _mc(
          question: 'log_3 27 − log_3 3 = ?',
          correct: '2',
          distractors: ['3', '1', '9', '0'],
          explanation:
              '【몫】\n'
              '3−1=2. 또는 log_3 9=2.',
        );
      case 4:
        return _mc(
          question: '다음 중 옳지 않은 것은?',
          correct: 'log(M+N)=log M + log N',
          distractors: [
            'log(MN)=log M + log N',
            'log(M/N)=log M − log N',
            'log(Mᵏ)=k log M',
            'log 1 = 0',
          ],
          explanation:
              '【함정】\n'
              '합의 로그 ≠ 로그의 합.',
        );
      case 5:
        return _mc(
          question: 'log_2 (8³) = ?',
          correct: '9',
          distractors: ['3', '6', '24', '512'],
          explanation:
              '【거듭제곱】\n'
              '3 log_2 8 = 3·3 = 9.',
        );
      case 6:
        return _mc(
          question: 'log_5 √5 = ?',
          correct: '1/2',
          distractors: ['2', '5', '1', '√5'],
          explanation:
              '【계산】\n'
              'log_5 (5^{1/2}) = (1/2)·1 = 1/2.',
        );
      default:
        return _mc(
          question: 'log_2 3 + log_2 (2/3) = ?',
          correct: '1',
          distractors: ['0', '2', 'log_2 2', '3'],
          explanation:
              '【곱으로】\n'
              'log_2 (3·2/3) = log_2 2 = 1.',
        );
    }
  }

  // ── H-FN-39 밑 변환·상용로그 정수·소수·자리수 ─────────────

  MathProblem _logChangeBase(int index) {
    if (index > 12 && index % 12 != 0) return _logChangeBaseMore(index);
    switch (index % 12) {
      case 0:
        return _mc(
          question: 'log_a M = ? (밑 변환, 밑 b)',
          correct: 'log_b M / log_b a',
          distractors: [
            'log_b a / log_b M',
            'log_b (M/a)',
            'log_a b · log_b M',
            'log_b M · log_b a',
          ],
          explanation:
              '【밑 변환】\n'
              'log_a M = (log_b M)/(log_b a).',
        );
      case 1:
        return _mc(
          question: 'log_4 8 = ? (2를 밑으로)',
          correct: '3/2',
          distractors: ['2', '4', '1/2', '3'],
          explanation:
              '【계산】\n'
              'log_2 8 / log_2 4 = 3/2.',
        );
      case 2:
        return _mc(
          question: 'log_a b · log_b a = ?',
          correct: '1',
          distractors: ['0', 'a', 'b', 'ab'],
          explanation:
              '【역수】\n'
              'log_a b = 1/log_b a 이므로 곱은 1.',
        );
      case 3:
        return _mc(
          question: 'log 200 ≈ 2.3010 일 때 정수부분·소수부분은?',
          correct: '정수 2, 소수 0.3010',
          distractors: [
            '정수 3, 소수 0.3010',
            '정수 2, 소수 2.3010',
            '정수 0, 소수 2.3010',
            '정수 −2, 소수 0.3010',
          ],
          explanation:
              '【정수·소수 부분】\n'
              '2.3010 = 2 + 0.3010\n'
              '(0 ≤ 소수부분 < 1).',
        );
      case 4:
        return _mc(
          question: 'log 2≈0.3010 일 때 2¹⁰ 의 자리수는?',
          correct: '4',
          distractors: ['3', '5', '2', '10'],
          explanation:
              '【자연수 거듭제곱 자리수】\n'
              'log(2¹⁰)=10×0.3010=3.010\n'
              '정수부분 3 → 자리수 3+1=4.',
        );
      case 5:
        return _mc(
          question: 'log 3≈0.4771 일 때 3⁵ 의 자리수는?',
          correct: '3',
          distractors: ['2', '4', '5', '1'],
          explanation:
              '【자리수】\n'
              'log(3⁵)=2.3855 → 정수부분 2\n'
              '자리수 2+1=3.',
        );
      case 6:
        return _mc(
          question:
              'log 2≈0.3010 일 때 (1/2)¹⁰ 은\n'
              '소수점 아래 몇 번째 자리부터\n'
              '0이 아닌 숫자가 시작되는가?',
          correct: '4번째',
          distractors: ['3번째', '2번째', '5번째', '1번째'],
          explanation:
              '【0~1 소수 거듭제곱】\n'
              '−3.010=−4+0.990 → k=4\n'
              '10ᵗ·10⁻⁴ 꼴 → 소수점 아래 4자리.',
        );
      case 7:
        return _mc(
          question: 'N≥1 일 때 자리수 공식으로 옳은 것은? (log=log_10)',
          correct: '(log N 의 정수부분) + 1',
          distractors: [
            'log N 의 소수부분',
            'log N 의 정수부분',
            '(log N 의 소수부분) + 1',
            '10^{log N}',
          ],
          explanation:
              '【공식】\n'
              'N≥1 → 자리수 = 정수부분(log N)+1.',
        );
      case 8:
        return _mc(
          question: '상용로그 log 1000 의 값은? (log=log_10)',
          correct: '3',
          distractors: ['10', '1000', '1', '0'],
          explanation:
              '【상용로그】\n'
              '10³=1000 → log 1000=3.',
        );
      case 9:
        return _mc(
          question: 'log_2 5 를 상용로그로 쓰면?',
          correct: 'log 5 / log 2',
          distractors: [
            'log 2 / log 5',
            'log (5/2)',
            'log 5 · log 2',
            'log 10',
          ],
          explanation:
              '【밑 변환】\n'
              'log_2 5 = log_10 5 / log_10 2.',
        );
      case 10:
        return _mc(
          question:
              '0 < a < 1 이고 log(aⁿ)= −k + t\n'
              '(k 자연수, 0≤t<1) 일 때 aⁿ 은?',
          correct: '10ᵗ · 10⁻ᵏ  (1≤10ᵗ<10)',
          distractors: ['10ᵏ · 10ᵗ', 'k + t', '항상 1보다 큼', '자리수가 k+1'],
          explanation:
              '【소수 거듭제곱】\n'
              'aⁿ=10⁻ᵏ⁺ᵗ=10ᵗ·10⁻ᵏ.',
        );
      default:
        return _mc(
          question: 'log_8 2 = ? (2를 밑으로)',
          correct: '1/3',
          distractors: ['3', '2', '4', '1/2'],
          explanation:
              '【계산】\n'
              'log_2 2 / log_2 8 = 1/3.',
        );
    }
  }

  // ── H-FN-40 로그함수1 정의 심화 ─────────────────────────

  MathProblem _logFnDef(int index) {
    if (index > 8 && index % 8 != 0) return _logFnDefMore(index);
    switch (index % 8) {
      case 0:
        return _mc(
          question: 'y=log_a x (a>0,a≠1) 의 정의역은?',
          correct: 'x>0',
          distractors: ['모든 실수', 'x≥0', 'x≥1', 'x≠0'],
          explanation:
              '【정의역】\n'
              '진수 x>0.',
        );
      case 1:
        return _mc(
          question: 'y=log_2 x 가 지나는 점은?',
          correct: '(1,0)',
          distractors: ['(0,1)', '(0,0)', '(2,0)', '(1,1)'],
          explanation:
              '【기본 점】\n'
              'log_a 1=0 → (1,0).',
        );
      case 2:
        return _mc(
          question: 'y=log_a x 의 치역은?',
          correct: '모든 실수',
          distractors: ['y>0', 'y≥0', 'y>1', 'y≥1'],
          explanation:
              '【치역】\n'
              '로그는 실수 전체 값을 가져.',
        );
      case 3:
        return _mc(
          question: '로그함수 그래프의 수직점근선은?',
          correct: 'y축 (x=0)',
          distractors: ['x축', 'y=1', 'x=1', 'y=a'],
          explanation:
              '【점근】\n'
              'x→0+ 에서 |y|→∞ → x=0.',
        );
      case 4:
        return _mc(
          question: 'log_5 5 의 값은?',
          correct: '1',
          distractors: ['0', '5', '25', '1/5'],
          explanation:
              '【기본】\n'
              'log_a a=1.',
        );
      case 5:
        return _mc(
          question: 'f(x)=log_3 x 일 때 f(9)=?',
          correct: '2',
          distractors: ['3', '1', '9', '1/2'],
          explanation:
              '【함숫값】\n'
              '3²=9 → log_3 9=2.',
        );
      case 6:
        return _mc(
          question: '로그함수 f(x)=log_a x 에 대한 설명으로 옳은 것은?',
          correct: '진수가 변수이고 밑 a 는 상수(a>0,a≠1)',
          distractors: [
            '밑이 변수이고 진수는 항상 10',
            '정의역은 모든 실수',
            '치역은 y>0',
            '반드시 (0,1) 을 지난다',
          ],
          explanation:
              '【정의】\n'
              'log_a x: 밑은 고정이고, 진수가 변수 x 이야. 진수>0.',
        );
      default:
        return _mc(
          question: 'y=log_2 x 에서 f(1/4)=?',
          correct: '−2',
          distractors: ['2', '1/2', '4', '−1/2'],
          explanation:
              '【계산】\n'
              '2⁻²=1/4 → log_2(1/4)=−2.',
        );
    }
  }

  // ── H-FN-41 로그함수2 그래프·역관계 (같은 밑 역함수 이용) ──

  MathProblem _logFnGraph(int index) {
    if (index > 12 && index % 12 != 0) return _logFnGraphMore(index);
    return _withGraph(_logFnGraphFixed(index), _graphLog(2, 0, 0));
  }

  MathProblem _logFnGraphFixed(int index) {
    switch (index % 12) {
      case 0:
        return _mc(
          question: '밑이 같을 때 y=aˣ 의 역함수는?',
          correct: 'y=log_a x',
          distractors: ['y=a⁻ˣ', 'y=log_x a', 'y=1/aˣ', 'y=xᵃ'],
          explanation:
              '【같은 밑 역함수】\n'
              'f(x)=aˣ ⇔ f⁻¹(x)=log_a x.',
        );
      case 1:
        return _mc(
          question: 'y=2ˣ 와 y=log_2 x 의 그래프는?',
          correct: 'y=x 에 대하여 대칭 (역함수)',
          distractors: ['일치', 'x축 대칭', '평행', '직교'],
          explanation:
              '【역함수】\n'
              '같은 밑 지수·로그 → y=x 대칭.',
        );
      case 2:
        return _mc(
          question: 'a^{log_a 7} = ? (7>0)',
          correct: '7',
          distractors: ['a', '1', '0', 'log_a 7'],
          explanation:
              '【합성 항등】\n'
              'a^{log_a x}=x (x>0).',
        );
      case 3:
        return _mc(
          question: 'log_3 (3⁵) = ?',
          correct: '5',
          distractors: ['3', '15', '243', '1'],
          explanation:
              '【합성 항등】\n'
              'log_a (aˣ)=x.',
        );
      case 4:
        return _mc(
          question:
              '점 (3,8) 이 y=2ˣ 위의 점이면\n'
              'y=log_2 x 위의 대응점은?',
          correct: '(8,3)',
          distractors: ['(3,8)', '(8,2)', '(2,3)', '(3,2)'],
          explanation:
              '【역함수 점 대응】\n'
              '(p,q) on y=aˣ ⇔ (q,p) on y=log_a x.\n'
              '2³=8 → (8,3).',
        );
      case 5:
        return _mc(
          question: 'f(x)=5ˣ 의 역함수 f⁻¹(x)는?',
          correct: 'log_5 x',
          distractors: ['5⁻ˣ', 'log_x 5', 'x⁵', '1/5ˣ'],
          explanation:
              '【역함수 식】\n'
              '같은 밑 → f⁻¹(x)=log_5 x.',
        );
      case 6:
        return _mc(
          question: '2ˣ = 16 을 역함수 관계로 풀면 x=?',
          correct: 'log_2 16',
          distractors: ['log_16 2', '2¹⁶', '16/2', 'log_2 2'],
          explanation:
              '【방정식 변환】\n'
              'aˣ=b ⇔ x=log_a b (b>0).\n'
              'log_2 16=4.',
        );
      case 7:
        return _mc(
          question: 'log_2 (2⁻³) = ?',
          correct: '−3',
          distractors: ['3', '1/8', '−1/3', '8'],
          explanation:
              '【항등】\n'
              'log_a (aˣ)=x → −3.',
        );
      case 8:
        return _mc(
          question: '지수 y=aˣ 와 로그 y=log_a x 의 대응으로 옳은 것은?',
          correct: '정의역·치역이 서로 바뀐다',
          distractors: ['정의역이 같다', '둘 다 치역 y>0', '둘 다 (0,1) 통과', '점근선이 같다'],
          explanation:
              '【역함수 대응】\n'
              '지수: ℝ→(0,∞), 로그: (0,∞)→ℝ.',
        );
      case 9:
        return _mc(
          question: 'log_4 x = 1/2 를 역함수로 풀면 x=?',
          correct: '2',
          distractors: ['4', '1/2', '8', '1'],
          explanation:
              '【방정식 변환】\n'
              'log_a x=k ⇔ x=aᵏ\n'
              'x=4^{1/2}=2.',
        );
      case 10:
        return _mc(
          question: '3^{log_3 11} + log_3 (3²) 의 값은?',
          correct: '13',
          distractors: ['11', '2', '33', '5'],
          explanation:
              '【역함수 합성】\n'
              '3^{log_3 11}=11, log_3(3²)=2\n'
              '→ 11+2=13.',
        );
      default:
        return _mc(
          question: '다음 중 역함수 관계가 성립하는 쌍은? (같은 밑)',
          correct: 'y=3ˣ 와 y=log_3 x',
          distractors: [
            'y=3ˣ 와 y=log_2 x',
            'y=2ˣ 와 y=log_3 x',
            'y=3ˣ 와 y=3⁻ˣ',
            'y=log_3 x 와 y=log_x 3 만',
          ],
          explanation:
              '【같은 밑】\n'
              '밑이 같아야 aˣ 와 log_a x 가 역함수.',
        );
    }
  }

  // ── H-FN-42 지수로그 종합 심화 ───────────────────────────

  MathProblem _expLogReview(int index) {
    if (index > 8 && index % 8 != 0) return _expLogReviewMore(index);
    switch (index % 8) {
      case 0:
        return _expLaws(index);
      case 1:
        return _expFnEq(index);
      case 2:
        return _logDef(index);
      case 3:
        return _logLaws(index);
      case 4:
        return _logChangeBase(index);
      case 5:
        return _logFnGraph(index);
      case 6:
        return _mc(
          question: '다음 중 옳은 것은?',
          correct: 'aˣ = M ⇔ log_a M = x  (조건 하에)',
          distractors: [
            'log(M+N)=log M + log N',
            'aᵐ + aⁿ = aᵐ⁺ⁿ',
            '지수함수 치역은 모든 실수',
            '로그 정의역은 모든 실수',
          ],
          explanation:
              '【종합】\n'
              '지수·로그 정의의 동치 관계가 핵심.',
        );
      default:
        return _mc(
          question: '2^{log_2 9} + log_3 1 = ?',
          correct: '9',
          distractors: ['10', '1', '0', '3'],
          explanation:
              '【종합 계산】\n'
              '2^{log_2 9}=9, log_3 1=0 → 9+0=9.',
        );
    }
  }

  // ── H-FN-43 로그방정식 (진수·치환·밑 통일) ────────────────

  MathProblem _logEq(int index) {
    if (index > 12 && index % 12 != 0) return _logEqMore(index);
    switch (index % 12) {
      case 0:
        return _mc(
          question: 'log_2 (x−1) = 3 이면 x=?',
          correct: '9',
          distractors: ['7', '8', '4', '5'],
          explanation:
              '【기본형 log f = k】\n'
              'x−1=2³=8 → x=9 (진수 8>0).',
        );
      case 1:
        return _mc(
          question: 'log_5 (2x+1) = log_5 11 이면 x=?',
          correct: '5',
          distractors: ['11', '6', '4', '10'],
          explanation:
              '【진수 등식】\n'
              '2x+1=11 → x=5 (진수>0).',
        );
      case 2:
        return _mc(
          question: 'log_2 x + log_2 (x−2) = 3 의 해는? (진수 조건)',
          correct: 'x=4',
          distractors: ['x=2', 'x=−2', 'x=8', '해 없음'],
          explanation:
              '【성질+탈락】\n'
              'log_2 [x(x−2)]=3 → x(x−2)=8\n'
              'x²−2x−8=0 → x=4 또는 −2\n'
              'x=−2 탈락 → x=4.',
        );
      case 3:
        return _mc(
          question:
              '(log_2 x)² − 3 log_2 x + 2 = 0 의 해는?\n'
              '(힌트: t=log_2 x, x>0)',
          correct: 'x=2 또는 x=4',
          distractors: ['x=1 또는 x=2', 'x=4 만', 'x=2 만', '해 없음'],
          explanation:
              '【치환】\n'
              't²−3t+2=0 → (t−1)(t−2)=0\n'
              't=1,2 → log_2 x=1 또는 2 → x=2,4.',
        );
      case 4:
        return _mc(
          question:
              'log_2 x = log_4 (x+6) 의 해는?\n'
              '(밑 통일, 진수 조건)',
          correct: 'x=3',
          distractors: ['x=2', 'x=6', 'x=−2', 'x=4'],
          explanation:
              '【밑 통일】\n'
              'log_4(x+6)=(1/2)log_2(x+6)\n'
              '2 log_2 x = log_2(x+6) → x²=x+6\n'
              'x=3 (x=−2 탈락, x>0).',
        );
      case 5:
        return _mc(
          question: '로그방정식 풀이에서 반드시 할 일은?',
          correct: '진수 > 0 조건을 확인하고 해를 검증',
          distractors: ['밑을 1로 바꾼다', '진수를 무시한다', '항상 x>1 만 본다', '로그를 미분한다'],
          explanation:
              '【절차】\n'
              '조건 없이 구한 후보는 무연근일 수 있음.',
        );
      case 6:
        return _mc(
          question: 'log_4 (x+1) = 1/2 이면 x=?',
          correct: '1',
          distractors: ['2', '0', '3', '−1'],
          explanation:
              '【계산】\n'
              'x+1=4^{1/2}=2 → x=1 (진수 2>0).',
        );
      case 7:
        return _mc(
          question:
              'log_3 (x−1) + log_3 (x+1) = 1 의 해는?\n'
              '(진수 조건 고려)',
          correct: 'x=2',
          distractors: ['x=1', 'x=−2', 'x=√3', '해 없음'],
          explanation:
              '【성질】\n'
              'log_3[(x−1)(x+1)]=1\n'
              'x²−1=3 → x=±2, x>1 → x=2.',
        );
      case 8:
        return _mc(
          question: '(log_3 x)² = 4 이고 x>0 일 때 가능한 x는?',
          correct: 'x=9 또는 x=1/9',
          distractors: ['x=9 만', 'x=3 또는 9', 'x=81', 'x=1'],
          explanation:
              '【치환】\n'
              't=log_3 x, t²=4 → t=±2\n'
              'x=3²=9 또는 3⁻²=1/9.',
        );
      case 9:
        return _mc(
          question: 'log_10 x = 2 이면 x=?',
          correct: '100',
          distractors: ['10', '20', '1', '0.01'],
          explanation:
              '【상용】\n'
              'x=10²=100.',
        );
      case 10:
        return _mc(
          question: '다음 중 로그방정식으로 옳은 변형은? (진수>0)',
          correct: 'log_a f = log_a g  ⇒  f=g',
          distractors: [
            'log_a f = log_a g  ⇒  f+g=0',
            'log_a f = k  ⇒  f=k',
            'log_a f = k  ⇒  f=a+k',
            '항상 f=1',
          ],
          explanation:
              '【정리】\n'
              '같은 밑 로그 등식 → 진수 등식\n'
              'log_a f=k → f=aᵏ.',
        );
      default:
        return _mc(
          question: 'log_2 x = 2 log_2 3 이면 x=?',
          correct: '9',
          distractors: ['6', '3', '8', '1'],
          explanation:
              '【성질】\n'
              'log_2 x = log_2 (3²)=log_2 9 → x=9.',
        );
    }
  }

  // ── H-FN-44 크기비교·부등식·치환·양변 조건 ───────────────

  MathProblem _expLogIneq(int index) {
    if (index > 12 && index % 12 != 0) return _expLogIneqMore(index);
    switch (index % 12) {
      case 0:
        return _mc(
          question: '2⁵ 와 2³ 의 크기 비교로 옳은 것은?',
          correct: '2⁵ > 2³',
          distractors: ['2⁵ < 2³', '2⁵ = 2³', '비교 불가', '2⁵ ≤ 2³'],
          explanation:
              '【지수 크기비교 a>1】\n'
              '밑 2>1 이면 증가 → 2⁵ > 2³.',
        );
      case 1:
        return _mc(
          question: '(1/2)² 와 (1/2)⁵ 의 크기 비교로 옳은 것은?',
          correct: '(1/2)² > (1/2)⁵',
          distractors: [
            '(1/2)² < (1/2)⁵',
            '(1/2)² = (1/2)⁵',
            '비교 불가',
            '둘 다 음수',
          ],
          explanation:
              '【지수 크기비교 0<a<1】\n'
              '감소 → (1/2)² > (1/2)⁵.',
        );
      case 2:
        return _mc(
          question: 'log_2 16 과 log_2 8 의 크기 비교로 옳은 것은?',
          correct: 'log_2 16 > log_2 8',
          distractors: [
            'log_2 16 < log_2 8',
            'log_2 16 = log_2 8',
            '비교 불가',
            '둘 다 음수',
          ],
          explanation:
              '【로그 크기비교 a>1】\n'
              '증가 → 16>8 → log_2 16 > log_2 8.',
        );
      case 3:
        return _mc(
          question: 'log_{1/2} 4 와 log_{1/2} 8 의 크기 비교로 옳은 것은?',
          correct: 'log_{1/2} 4 > log_{1/2} 8',
          distractors: [
            'log_{1/2} 4 < log_{1/2} 8',
            'log_{1/2} 4 = log_{1/2} 8',
            '비교 불가',
            '둘 다 양수',
          ],
          explanation:
              '【로그 크기비교 0<a<1】\n'
              '감소 → log_{1/2} 4 > log_{1/2} 8.',
        );
      case 4:
        return _mc(
          question: '2ˣ > 2³ 이면?',
          correct: 'x>3',
          distractors: ['x<3', 'x≥3', 'x≤3', 'x=3'],
          explanation:
              '【지수부등식 a>1】\n'
              '밑>1 증가 → x>3.',
        );
      case 5:
        return _mc(
          question: 'log_2 (x−1) < 2 의 해는?',
          correct: '1<x<5',
          distractors: ['x<5', 'x>5', '0<x<5', 'x>1'],
          explanation:
              '【로그부등식+진수】\n'
              '0 < x−1 < 4 → 1 < x < 5.',
        );
      case 6:
        return _mc(
          question:
              '4ˣ − 5·2ˣ + 4 > 0 의 해는?\n'
              '(힌트: t=2ˣ >0)',
          correct: 'x<0 또는 x>2',
          distractors: ['0<x<2', 'x≤0 또는 x≥2', 'x>0', '모든 실수'],
          explanation:
              '【치환 부등식】\n'
              't²−5t+4>0 → (t−1)(t−4)>0\n'
              't<1 또는 t>4 → 2ˣ<1 또는 >4\n'
              '→ x<0 또는 x>2.',
        );
      case 7:
        return _mc(
          question: 'log_{1/2} x > log_{1/2} 4 이면? (x>0)',
          correct: '0<x<4',
          distractors: ['x>4', 'x≥4', 'x=4', 'x>1/2'],
          explanation:
              '【로그부등식 0<a<1】\n'
              '감소 → 반전 → 0<x<4.',
        );
      case 8:
        return _mc(
          question: '양변에 상용로그를 취해도 되는 경우는?',
          correct: '양변이 모두 양수일 때',
          distractors: ['한 변만 양수이면 된다', '항상 된다', '음수여도 된다', '0이 포함되어도 된다'],
          explanation:
              '【양변 log 조건】\n'
              '로그 진수는 양수 → 양변 >0 필요.\n'
              '밑>1 이면 부등호 유지.',
        );
      case 9:
        return _mc(
          question: '4ˣ < 8 을 밑 2로 통일한 뒤 해는?',
          correct: 'x<3/2',
          distractors: ['x>3/2', 'x<3', 'x>3', 'x≤2'],
          explanation:
              '【밑 통일 부등식】\n'
              '2²ˣ<2³ → 2x<3 → x<3/2.',
        );
      case 10:
        return _mc(
          question: '(1/2)ˣ < (1/2)³ 이면?',
          correct: 'x>3',
          distractors: ['x<3', 'x=3', 'x≤3', 'x≥0'],
          explanation:
              '【0<a<1】\n'
              '감소 → 반전 → x>3.',
        );
      default:
        return _mc(
          question: 'a>1 일 때 양변에 밑이 a인 지수를 취하면 부등호는?',
          correct: '방향이 유지된다',
          distractors: ['항상 반전된다', '해가 사라진다', '진수만 본다', '밑을 무시한다'],
          explanation:
              '【양변 지수】\n'
              'a>1 이면 증가함수 → 방향 유지.\n'
              '0<a<1 이면 반전.',
        );
    }
  }

  // ── H-FN-45 이동·대칭·교점 ───────────────────────────────

  MathProblem _expLogShift(int index) {
    if (index > 10 && index % 10 != 0) return _expLogShiftMore(index);
    return _withGraph(
      _expLogShiftFixed(index),
      _shiftGraphForWheel(index % 10),
    );
  }

  MathProblem _expLogShiftFixed(int index) {
    switch (index % 10) {
      case 0:
        return _mc(
          question: 'y=2ˣ⁻³ 은 y=2ˣ 를?',
          correct: '오른쪽으로 3 이동',
          distractors: ['왼쪽 3', '위 3', '아래 3', '신축 3'],
          explanation:
              '【이동】\n'
              'x−3 → 오른쪽 3.',
        );
      case 1:
        return _mc(
          question: 'y=3ˣ + 2 의 수평점근선은?',
          correct: 'y=2',
          distractors: ['y=0', 'x=2', 'y=3', 'x=0'],
          explanation:
              '【점근】\n'
              '위 이동 q=2 → 점근 y=2.',
        );
      case 2:
        return _mc(
          question: 'y=log_2 (x−1) 의 정의역은?',
          correct: 'x>1',
          distractors: ['x>0', 'x≥1', '모든 실수', 'x≠1'],
          explanation:
              '【진수】\n'
              'x−1>0 → x>1. 점근 x=1.',
        );
      case 3:
        return _mc(
          question: 'y=2⁻ˣ 와 y=2ˣ 의 관계는?',
          correct: 'y축에 대하여 대칭',
          distractors: ['x축 대칭', '원점 대칭', '일치', '평행'],
          explanation:
              '【대칭】\n'
              '2⁻ˣ=(1/2)ˣ → y=2ˣ 와 y축 대칭.',
        );
      case 4:
        return _mc(
          question: 'y=−log_2 x 는 y=log_2 x 를?',
          correct: 'x축에 대하여 대칭',
          distractors: ['y축 대칭', '원점 대칭', '오른쪽 이동', '위 이동'],
          explanation:
              '【부호】\n'
              '−f(x) 는 x축 대칭.',
        );
      case 5:
        return _mc(
          question: 'y=log_2 (1/x) (x>0) 과 같은 것은?',
          correct: 'y=−log_2 x',
          distractors: ['y=log_2 x', 'y=1/log_2 x', 'y=log_2 (−x)', 'y=2⁻ˣ'],
          explanation:
              '【성질】\n'
              'log(1/x)=−log x.',
        );
      case 6:
        return _mc(
          question: 'y=2ˣ 와 y=5 (상수) 의 교점 개수는?',
          correct: '1개',
          distractors: ['0개', '2개', '무한', '3개'],
          explanation:
              '【교점】\n'
              '치역 (0,∞) 이고 증가 → k>0 이면 교점 1개.',
        );
      case 7:
        return _mc(
          question: 'y=2ˣ 와 y=−1 의 교점 개수는?',
          correct: '0개',
          distractors: ['1개', '2개', '무한', '3개'],
          explanation:
              '【교점】\n'
              '2ˣ>0 이므로 y=−1 과 만나지 않음.',
        );
      case 8:
        return _mc(
          question: 'y=log_2 (x+2) 의 수직점근선은?',
          correct: 'x=−2',
          distractors: ['x=2', 'y=−2', 'x=0', 'y=0'],
          explanation:
              '【점근】\n'
              'x+2=0 → x=−2.',
        );
      default:
        return _mc(
          question: 'y=2ˣ 와 y=log_2 x 에 대한 설명으로 옳은 것은?',
          correct: '서로 역함수이고 y=x 에 대칭',
          distractors: ['그래프가 일치한다', '교점이 없다', '둘 다 (0,1) 통과', '정의역이 같다'],
          explanation:
              '【역·교점 개형】\n'
              '역함수 쌍 → y=x 대칭.\n'
              '교점은 개형으로 판단.',
        );
    }
  }

  // ── H-FN-46 실전 종합 ───────────────────────────────────

  MathProblem _expLogAdvancedReview(int index) {
    if (index > 12 && index % 12 != 0) return _expLogAdvancedMore(index);
    switch (index % 12) {
      case 0:
        return _logEq(index);
      case 1:
        return _expLogIneq(index);
      case 2:
        return _expLogShift(index);
      case 3:
        return _logChangeBase(index);
      case 4:
        return _mc(
          question: '실전 풀이 순서로 가장 알맞은 것은?',
          correct: '조건(진수·밑) → 변형 → 검증',
          distractors: ['검증 없이 답만', '그래프만 그린다', '항상 x>0 만 본다', '미분한다'],
          explanation:
              '【절차】\n'
              '조건 적기 → 식 변형 → 후보 확인.',
        );
      case 5:
        return _mc(
          question: '2ˣ⁻¹=8 이면 x=?',
          correct: '4',
          distractors: ['3', '2', '5', '1'],
          explanation:
              '【방정식】\n'
              '2ˣ⁻¹=2³ → x−1=3 → x=4.',
        );
      case 6:
        return _mc(
          question: 'log_2 (x+3) = 2 이고 진수 조건을 만족하는 x는?',
          correct: '1',
          distractors: ['−1', '4', '−3', '5'],
          explanation:
              '【로그방정식】\n'
              'x+3=4 → x=1 (>−3 만족).',
        );
      case 7:
        return _mc(
          question:
              '어떤 세균이 매시간 2배가 된다.\n'
              '처음 1마리일 때 10시간 후 마릿수는?',
          correct: '2¹⁰',
          distractors: ['10·2', '2·10', '10²', '20'],
          explanation:
              '【활용 · 지수증가】\n'
              '매시간 2배 → 10시간 후 2¹⁰.',
        );
      case 8:
        return _mc(
          question: 'log 2≈0.3010 일 때 2¹⁰ 의 자리수는?',
          correct: '4',
          distractors: ['3', '5', '2', '10'],
          explanation:
              '【자리수 복습】\n'
              '10×0.3010=3.010 → 정수 3\n'
              '자리수 4.',
        );
      case 9:
        return _mc(
          question: 'y=2ˣ 와 y=3 의 교점 개수는?',
          correct: '1개',
          distractors: ['0개', '2개', '무한', '없음'],
          explanation:
              '【교점】\n'
              '3>0, 지수 증가 → 교점 1개.',
        );
      case 10:
        return _mc(
          question: '다음 중 틀린 것은?',
          correct: '0<a<1 일 때 aᶠ < aᵍ ⇔ f < g',
          distractors: [
            'a>1 일 때 aᶠ < aᵍ ⇔ f < g',
            'log_a (MN)=log_a M+log_a N',
            'aˣ=M ⇔ log_a M=x',
            'log 진수는 양수',
          ],
          explanation:
              '【함정】\n'
              '0<a<1 이면 감소 → f>g 로 반전.',
        );
      default:
        return _mc(
          question:
              '물질의 양이 매 기간 절반이 될 때\n'
              'n 기간 후 남은 양(처음 1)은?',
          correct: '(1/2)ⁿ',
          distractors: ['2ⁿ', '1−n/2', 'n/2', '1/n'],
          explanation:
              '【활용 · 반감기형】\n'
              '매번 1/2 배 → (1/2)ⁿ.',
        );
    }
  }
}
