import 'dart:math';

import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 매개변수 하나(정수 범위 또는 후보 목록).
class ScienceParamVariable {
  ScienceParamVariable.intRange(
    this.name, {
    required int min,
    required int max,
    int step = 1,
  }) : options = [for (var v = min; v <= max; v += step) v];

  ScienceParamVariable.oneOf(this.name, List<Object> values)
      : options = List.unmodifiable(values);

  final String name;

  /// 가능한 값 전부(전수 검사에 쓴다).
  final List<Object> options;

  Object sample(Random random) => options[random.nextInt(options.length)];
}

/// 뽑힌 변수 값 한 세트.
class ScienceParamValues {
  ScienceParamValues(Map<String, Object> values)
      : _values = Map.unmodifiable(values);

  final Map<String, Object> _values;

  Object operator [](String name) {
    final v = _values[name];
    if (v == null) throw ArgumentError('변수 $name 이(가) 없다');
    return v;
  }

  int n(String name) => this[name] as int;

  String s(String name) => this[name] as String;

  Map<String, Object> get asMap => _values;

  /// 정렬된 `이름=값` 문자열. 조합이 같은지 비교하는 데 쓴다.
  String get signature {
    final keys = _values.keys.toList()..sort();
    return keys.map((k) => '$k=${_values[k]}').join(',');
  }

  @override
  String toString() => signature;
}

/// 오답 규칙 하나: 오개념 하나가 만드는 틀린 보기.
class ScienceWrongRule {
  ScienceWrongRule({
    required this.tag,
    required this.build,
    required this.note,
    this.alwaysInclude = false,
  });

  /// 오개념 태그(예: `반대쪽인데 더함`).
  final String tag;

  /// 이 값 세트에서 만들어지는 틀린 보기. 해당 없으면 null.
  final String? Function(ScienceParamValues v) build;

  /// 이 오답이 뽑혔을 때 해설에 붙는 한 줄(왜 아닌지).
  final String Function(ScienceParamValues v) note;

  /// true면 보기가 만들어질 때 항상 포함한다(예: 방향만 반대인 보기).
  final bool alwaysInclude;
}

/// 매개변수형(생성형) 문항 틀.
///
/// 변수 값을 뽑아 질문·정답·오답·해설·도형 사양을 같은 값으로 만든다.
/// 정답과 오답은 코드 규칙으로 계산하므로 값마다 손으로 쓸 필요가 없다.
class ScienceParamTemplate implements ScienceItemSource {
  ScienceParamTemplate({
    required this.slotId,
    required this.variables,
    required this.question,
    required this.correct,
    required this.explain,
    required this.wrongRules,
    this.constraint,
    this.diagram,
    this.choiceCount = 4,
    this.explainWrongCount = 1,
    this.explainAllWrong = false,
    this.mixNumberFormat = false,
    this.tables,
    this.maxAttempts = 200,
    this.sceneAsset,
    this.imageAsset,
  });

  static const int minWhyLength = 40;
  static const int maxWhyLength = 130;

  @override
  final String slotId;
  final List<ScienceParamVariable> variables;

  /// 값 세트가 쓸 수 있는지 판정(예: 두 힘이 같지 않을 것). null이면 모두 허용.
  final bool Function(ScienceParamValues v)? constraint;

  final String Function(ScienceParamValues v) question;

  /// 정답 보기 문장(말로 쓴 규칙을 코드로 옮긴 것).
  final String Function(ScienceParamValues v) correct;

  /// 해설: 이유 → 계산 → 답의 뜻. 정답 보기 문장을 받아 쓸 수 있다.
  final String Function(ScienceParamValues v, String correctText) explain;
  final List<ScienceWrongRule> wrongRules;
  final ScienceDiagramSpec Function(ScienceParamValues v)? diagram;

  @override
  final int choiceCount;
  final int explainWrongCount;

  /// true면 정답 설명만 해설로 두고, 뽑힌 오답마다 「틀린 이유」([ScienceWrongRule.note])를 붙인다.
  final bool explainAllWrong;

  /// true면 숫자로 시작하는 보기에서 정답만 정수이거나 정답만 소수로 튀지 않게 고른다
  /// (오답에 정수와 소수가 모두 들어간다). 정답에 「약」이 없으면 오답에서도 뗀다.
  final bool mixNumberFormat;

  /// 문제에 딸린 표(값 세트마다 만든다). 문제 영역에 표로 그린다.
  final List<ScienceTheoryTable> Function(ScienceParamValues v)? tables;
  final int maxAttempts;
  final String? sceneAsset;
  final String? imageAsset;

  @override
  String get kindLabel => 'param';

  bool accepts(ScienceParamValues v) => constraint == null || constraint!(v);

  /// 제약을 만족하는 값 세트 하나를 무작위로 뽑는다.
  ScienceParamValues sampleValues(Random random) {
    for (var i = 0; i < maxAttempts; i++) {
      final v = ScienceParamValues({
        for (final variable in variables) variable.name: variable.sample(random),
      });
      if (accepts(v)) return v;
    }
    throw StateError('$slotId: 제약을 만족하는 값을 $maxAttempts번 안에 못 찾았다');
  }

  /// 제약을 만족하는 모든 값 세트(변수 범위가 작을 때 전수 검사용).
  Iterable<ScienceParamValues> allValueSets({int limit = 50000}) sync* {
    var total = 1;
    for (final variable in variables) {
      total *= variable.options.length;
    }
    if (total > limit) {
      throw StateError('$slotId: 값 조합 $total개가 한도 $limit개를 넘는다');
    }
    final current = <String, Object>{};
    Iterable<ScienceParamValues> walk(int index) sync* {
      if (index == variables.length) {
        final v = ScienceParamValues(Map.of(current));
        if (accepts(v)) yield v;
        return;
      }
      final variable = variables[index];
      for (final option in variable.options) {
        current[variable.name] = option;
        yield* walk(index + 1);
      }
    }

    yield* walk(0);
  }

  /// 이 값 세트에서 쓸 수 있는 오답 규칙 결과(정답과 같거나 중복인 것은 뺀다).
  List<MapEntry<ScienceWrongRule, String>> wrongCandidates(
    ScienceParamValues v,
  ) {
    final right = correct(v);
    final seen = <String>{right};
    final out = <MapEntry<ScienceWrongRule, String>>[];
    for (final rule in wrongRules) {
      final text = rule.build(v);
      if (text == null || text.trim().isEmpty) continue;
      if (!seen.add(text)) continue;
      out.add(MapEntry(rule, text));
    }
    return out;
  }

  /// 숫자로 시작하는 보기의 모양. 숫자로 시작하지 않으면 null.
  static ({bool approx, bool isInt})? numberShape(String text) {
    final m = RegExp(r'^(약 )?-?\d[\d,]*(\.\d+)?').firstMatch(text.trim());
    if (m == null) return null;
    return (approx: m.group(1) != null, isInt: m.group(2) == null);
  }

  /// 정답 모양에 맞춰 오답의 「약」을 맞춘다(정답에 없으면 떼고, 있으면 붙인다).
  static String harmonizeApprox(String wrong, String right) {
    final r = numberShape(right);
    final w = numberShape(wrong);
    if (r == null || w == null) return wrong;
    final t = wrong.trim();
    if (!r.approx && w.approx) return t.substring(2).trimLeft();
    if (r.approx && !w.approx) return '약 $t';
    return wrong;
  }

  /// 오답 모양이 정답을 가리지 않는지: 오답에 정수와 소수가 모두 있어야 한다.
  /// 숫자로 시작하지 않는 보기가 하나라도 있으면 검사하지 않는다(통과).
  static bool numberMixOk(String right, List<String> wrongs) {
    if (numberShape(right) == null) return true;
    final shapes = [for (final w in wrongs) numberShape(w)];
    if (shapes.any((s) => s == null)) return true;
    return shapes.any((s) => s!.isInt) && shapes.any((s) => !s!.isInt);
  }

  /// 값 세트를 직접 지정해 문항을 만든다(검산·재현용).
  ScienceMaterializedItem materializeWith(
    ScienceParamValues v,
    Random random, {
    int? seed,
  }) {
    final need = choiceCount - 1;
    final rightText = correct(v);
    final candidates = wrongCandidates(v);
    final required = [
      for (final c in candidates)
        if (c.key.alwaysInclude) c,
    ];
    final optional = [
      for (final c in candidates)
        if (!c.key.alwaysInclude) c,
    ]..shuffle(random);
    if (required.length > need || required.length + optional.length < need) {
      throw StateError('$slotId: 값 $v 에서 오답 $need개를 만들 수 없다');
    }
    var picked = [...required, ...optional.take(need - required.length)];
    if (mixNumberFormat) {
      final pick = need - required.length;
      final found = _mixedPick(rightText, required, optional, pick);
      if (found == null) {
        throw StateError('$slotId: 값 $v 에서 정수·소수가 섞인 오답을 만들 수 없다');
      }
      picked = found;
    }
    // 해설에 쓰는 오답은 규칙 순서를 따른다.
    picked.sort(
      (a, b) => wrongRules.indexOf(a.key).compareTo(wrongRules.indexOf(b.key)),
    );
    final entries = <_Entry>[
      _Entry(rightText, null, true),
      for (final p in picked)
        _Entry(
          mixNumberFormat ? harmonizeApprox(p.value, rightText) : p.value,
          p.key.note(v),
          false,
        ),
    ]..shuffle(random);
    final why = explainAllWrong
        ? explain(v, rightText)
        : [
            explain(v, rightText),
            for (final p in picked.take(explainWrongCount)) p.key.note(v),
          ].join(' ');
    return ScienceMaterializedItem(
      item: SciencePredictItem(
        id: slotId,
        question: question(v),
        choices: [for (final e in entries) e.text],
        correctIndex: entries.indexWhere((e) => e.isRight),
        why: why,
        imageAsset: imageAsset,
        sceneAsset: sceneAsset,
        tables: tables?.call(v) ?? const [],
        wrongReasons: explainAllWrong
            ? [for (final e in entries) e.isRight ? null : e.reason]
            : null,
      ),
      signature: v.signature,
      seed: seed,
      diagram: diagram?.call(v),
    );
  }

  /// 정수·소수가 섞이도록 선택 오답 [pick]개를 고른다. 모든 조합이 안 되면 null.
  List<MapEntry<ScienceWrongRule, String>>? _mixedPick(
    String right,
    List<MapEntry<ScienceWrongRule, String>> required,
    List<MapEntry<ScienceWrongRule, String>> optional,
    int pick,
  ) {
    bool ok(List<MapEntry<ScienceWrongRule, String>> chosen) {
      final texts = [for (final c in chosen) harmonizeApprox(c.value, right)];
      if ({right, ...texts}.length != texts.length + 1) return false;
      return numberMixOk(right, texts);
    }

    List<MapEntry<ScienceWrongRule, String>>? search(
      List<MapEntry<ScienceWrongRule, String>> chosen,
      int start,
    ) {
      if (chosen.length == required.length + pick) {
        return ok(chosen) ? chosen : null;
      }
      for (var i = start; i < optional.length; i++) {
        final found = search([...chosen, optional[i]], i + 1);
        if (found != null) return found;
      }
      return null;
    }

    return search([...required], 0);
  }

  @override
  ScienceMaterializedItem materialize(Random random, {int? seed}) {
    StateError? last;
    for (var i = 0; i < maxAttempts; i++) {
      final v = sampleValues(random);
      try {
        return materializeWith(v, random, seed: seed);
      } on StateError catch (e) {
        last = e;
      }
    }
    throw last ?? StateError('$slotId: 문항을 만들지 못했다');
  }

  @override
  List<String> validate() {
    final problems = <String>[];
    void add(String message) => problems.add('$slotId: $message');
    if (variables.isEmpty) add('변수가 없다');
    if (wrongRules.length < choiceCount - 1) add('오답 규칙이 부족하다');
    final names = <String>{};
    for (final variable in variables) {
      if (!names.add(variable.name)) add('변수 이름 중복 ${variable.name}');
      if (variable.options.isEmpty) add('변수 ${variable.name} 값 목록이 비었다');
    }
    if (problems.isNotEmpty) return problems;
    var count = 0;
    for (final v in allValueSets()) {
      count++;
      try {
        final m = materializeWith(v, Random(count));
        final item = m.item;
        if (item.choices.length != choiceCount) add('값 $v: 보기 수 ${item.choices.length}');
        if (item.choices.toSet().length != item.choices.length) add('값 $v: 보기 중복');
        if (item.correctIndex < 0 || item.correctIndex >= item.choices.length) {
          add('값 $v: 정답 위치 오류');
        }
        if (item.choices[item.correctIndex] != correct(v)) add('값 $v: 정답 문장 불일치');
        if (explainAllWrong) {
          if (item.why.length < 20 || item.why.length > maxWhyLength) {
            add('값 $v: 정답 설명 길이 ${item.why.length}');
          }
          final reasons = item.wrongReasons ?? const <String?>[];
          if (reasons.length != item.choices.length) add('값 $v: 틀린 이유 개수');
          for (var i = 0; i < reasons.length; i++) {
            if (i == item.correctIndex) continue;
            final r = reasons[i] ?? '';
            if (r.length < 10 || r.length > 110) add('값 $v: 틀린 이유 길이 ${r.length}');
          }
        } else if (item.why.length < minWhyLength ||
            item.why.length > maxWhyLength) {
          add('값 $v: 해설 길이 ${item.why.length}');
        }
        if (mixNumberFormat) {
          final wrongTexts = [
            for (var i = 0; i < item.choices.length; i++)
              if (i != item.correctIndex) item.choices[i],
          ];
          if (!numberMixOk(correct(v), wrongTexts)) {
            add('값 $v: 정답만 정수/소수로 튄다 $wrongTexts');
          }
        }
      } on StateError catch (e) {
        add(e.message);
      }
    }
    if (count == 0) add('제약을 만족하는 값이 없다');
    return problems;
  }
}

/// 보기 하나와 그 틀린 이유(섞기 전).
class _Entry {
  _Entry(this.text, this.reason, this.isRight);

  final String text;
  final String? reason;
  final bool isRight;
}
