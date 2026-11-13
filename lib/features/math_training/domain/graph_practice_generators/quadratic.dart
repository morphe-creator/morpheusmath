import 'dart:math';

import '../graph_lab_models.dart';
import '../graph_practice_models.dart';

class QuadraticGraphPracticeGenerator {
  static const int minimumBankSize = 20;

  static List<GraphPracticeItem> generate({
    int setIndex = 0,
    GraphPracticeType? type,
    int count = minimumBankSize,
  }) {
    if (count < 1) return const [];
    final all = <GraphPracticeItem>[
      ..._buildBank(GraphPracticeType.graphChoice, setIndex),
      ..._buildBank(GraphPracticeType.explanationChoice, setIndex),
    ];
    final filtered = type == null
        ? all
        : all.where((item) => item.type == type).toList();
    final random = Random(_seed(setIndex, type));
    filtered.shuffle(random);
    return filtered.take(min(count, filtered.length)).toList(growable: false);
  }

  static List<GraphPracticeItem> _buildBank(
    GraphPracticeType type,
    int setIndex,
  ) {
    final scenarios = _scenarios;
    final random = Random(_seed(setIndex, type));
    final items = <GraphPracticeItem>[];
    for (var i = 0; i < scenarios.length; i++) {
      final scenario = scenarios[(i + setIndex) % scenarios.length];
      final item = type == GraphPracticeType.graphChoice
          ? _graphItem(scenario, i, random)
          : _explanationItem(scenario, i, random);
      if (GraphPracticeValidator.isValid(item)) items.add(item);
    }
    if (type == GraphPracticeType.explanationChoice &&
        !GraphPracticeValidator.isLengthBiasAcceptable(items)) {
      throw StateError(
        'Quadratic explanation choices have a length bias: '
        '${GraphPracticeValidator.lengthBiasRates(items)}',
      );
    }
    if (items.length < minimumBankSize) {
      throw StateError(
        'Quadratic $type bank produced ${items.length}, expected at least '
        '$minimumBankSize.',
      );
    }
    return items;
  }

  static GraphPracticeItem _graphItem(
    _QuadraticScenario scenario,
    int index,
    Random random,
  ) {
    final distractors = scenario.distractors;
    final choices = <GraphLabParams>[scenario.after, ...distractors];
    final order = List<int>.generate(choices.length, (i) => i)..shuffle(random);
    final answerIndex = order.indexOf(0);
    return GraphPracticeItem(
      id: 'quadratic-a-${index + 1}',
      kind: GraphLabKind.quadratic,
      type: GraphPracticeType.graphChoice,
      before: scenario.before,
      after: scenario.after,
      prompt: '${scenario.before.equation(GraphLabKind.quadratic)}에서 '
          '${scenario.changePrompt} 어떤 그래프가 될까?',
      choices: [
        for (final i in order) GraphPracticeChoice.graph(choices[i]),
      ],
      answerIndex: answerIndex,
      explanation: scenario.explanation,
    );
  }

  static GraphPracticeItem _explanationItem(
    _QuadraticScenario scenario,
    int index,
    Random random,
  ) {
    final answer = scenario.correctExplanation;
    final choices = <String>[answer, ...scenario.explanationDistractors];
    _balanceExplanationLengths(choices);
    final order = List<int>.generate(choices.length, (i) => i)..shuffle(random);
    return GraphPracticeItem(
      id: 'quadratic-b-${index + 1}',
      kind: GraphLabKind.quadratic,
      type: GraphPracticeType.explanationChoice,
      before: scenario.before,
      after: scenario.after,
      prompt: '${scenario.before.equation(GraphLabKind.quadratic)}에서 '
          '${scenario.changePrompt} 그래프는 어떻게 변할까?',
      choices: [
        for (final i in order) GraphPracticeChoice.text(choices[i]),
      ],
      answerIndex: order.indexOf(0),
      explanation: scenario.explanation,
    );
  }

  static int _seed(int setIndex, GraphPracticeType? type) =>
      0x51A7C0 + setIndex * 7919 + (type?.index ?? 3) * 104729;

  static void _balanceExplanationLengths(List<String> choices) {
    final answerLength = choices.first.replaceAll(' ', '').length;
    final otherLengths = [
      for (var i = 1; i < choices.length; i++)
        choices[i].replaceAll(' ', '').length,
    ];
    final longestOther = otherLengths.reduce(max);
    if (answerLength > longestOther) {
      choices[1] = '꼭짓점의 위치와 폭은 그대로이고 열린 방향만 바뀐다';
    }
    final shortestOther = otherLengths.reduce(min);
    if (answerLength < shortestOther) {
      choices[choices.length - 1] = '모양만 바뀐다';
    }
  }
}

class GraphPracticeValidator {
  static const _sampleStep = 0.25;
  static const _epsilon = 1e-9;

  static bool isValid(GraphPracticeItem item) {
    if (item.kind != GraphLabKind.quadratic || item.choices.length != 4) {
      return false;
    }
    if (item.answerIndex < 0 || item.answerIndex >= item.choices.length) {
      return false;
    }
    if (item.type == GraphPracticeType.explanationChoice) {
      return item.choices.every((choice) => choice.isText);
    }
    final choices = [
      for (final choice in item.choices)
        if (choice.params != null) choice.params!,
    ];
    if (choices.length != 4 || !_allDifferent(choices)) return false;
    if (_curveDistance(item.before, item.after).max < 1) return false;
    if (choices.any((choice) => _curveDistance(_reference, choice).max < 1)) {
      return false;
    }
    if (!_choicesAreDistinct(choices)) return false;
    return true;
  }

  static bool _allDifferent(List<GraphLabParams> choices) {
    for (var i = 0; i < choices.length; i++) {
      for (var j = i + 1; j < choices.length; j++) {
        if (_curveDistance(choices[i], choices[j]).max < 1) return false;
      }
    }
    return true;
  }

  static bool _choicesAreDistinct(List<GraphLabParams> choices) {
    for (var i = 0; i < choices.length; i++) {
      for (var j = i + 1; j < choices.length; j++) {
        final distance = _curveDistance(choices[i], choices[j]);
        if (distance.max < 1 || distance.average < 0.4) return false;
      }
    }
    return true;
  }

  static bool isLengthBiasAcceptable(List<GraphPracticeItem> items) {
    final rates = lengthBiasRates(items);
    return rates.$1 <= 0.30 && rates.$2 <= 0.20;
  }

  static (double longestCorrect, double shortestCorrect) lengthBiasRates(
    List<GraphPracticeItem> items,
  ) {
    if (items.isEmpty) return (0, 0);
    var longestCorrect = 0;
    var comparable = 0;
    var shortestCorrect = 0;
    var shortestComparable = 0;
    for (final item in items) {
      final lengths = [
        for (final choice in item.choices) choice.text!.replaceAll(' ', '').length,
      ];
      final longest = lengths.reduce(max);
      final shortest = lengths.reduce(min);
      final longestIndexes = [
        for (var i = 0; i < lengths.length; i++)
          if (lengths[i] == longest) i,
      ];
      final shortestIndexes = [
        for (var i = 0; i < lengths.length; i++)
          if (lengths[i] == shortest) i,
      ];
      if (longestIndexes.length == 1) {
        comparable++;
        if (longestIndexes.single == item.answerIndex) longestCorrect++;
      }
      if (shortestIndexes.length == 1) {
        shortestComparable++;
        if (shortestIndexes.single == item.answerIndex) shortestCorrect++;
      }
    }
    final longestRate = comparable == 0 ? 0.0 : longestCorrect / comparable;
    final shortestRate = shortestComparable == 0
        ? 0.0
        : shortestCorrect / shortestComparable;
    return (longestRate, shortestRate);
  }

  static _CurveDistance _curveDistance(
    GraphLabParams left,
    GraphLabParams right,
  ) {
    var max = 0.0;
    var total = 0.0;
    var count = 0;
    for (var x = -8.0; x <= 8.0 + _epsilon; x += _sampleStep) {
      final difference = (left.eval(GraphLabKind.quadratic, x) -
              right.eval(GraphLabKind.quadratic, x))
          .abs();
      if (difference > max) max = difference;
      total += difference;
      count++;
    }
    return _CurveDistance(max, total / count);
  }

  static const _reference = GraphLabParams(
    a: 1,
    p: 0,
    q: 0,
    quadShape: QuadraticShape.vertex,
  );
}

class _CurveDistance {
  const _CurveDistance(this.max, this.average);

  final double max;
  final double average;
}

class _QuadraticScenario {
  const _QuadraticScenario({
    required this.before,
    required this.after,
    required this.changePrompt,
    required this.explanation,
    required this.correctExplanation,
    required this.explanationDistractors,
    required this.distractors,
  });

  final GraphLabParams before;
  final GraphLabParams after;
  final String changePrompt;
  final String explanation;
  final String correctExplanation;
  final List<String> explanationDistractors;
  final List<GraphLabParams> distractors;
}

const _quadraticVertex = QuadraticShape.vertex;

final _scenarios = <_QuadraticScenario>[
  _scenario(GraphLabParams(a: .5, p: 0, q: 0), GraphLabParams(a: 2, p: 0, q: 0), 'a를 0.5에서 2로 바꾸면', '꼭짓점은 그대로이고 폭이 좁아진다', 'a가 커져 같은 x에서 y가 커집니다. x=1에서 0.5→2이므로 폭이 좁아집니다.'),
  _scenario(GraphLabParams(a: 2, p: 0, q: 1), GraphLabParams(a: .5, p: 0, q: 1), 'a를 2에서 0.5로 바꾸면', '꼭짓점은 그대로이고 폭이 넓어진다', 'a의 절댓값이 작아져 같은 x에서 y−q가 작아지므로 폭이 넓어집니다.'),
  _scenario(GraphLabParams(a: 1, p: -2, q: 0), GraphLabParams(a: 1, p: 2, q: 0), 'p를 -2에서 2로 바꾸면', '꼭짓점이 오른쪽으로 4만큼 이동한다', 'p는 꼭짓점의 x좌표입니다. -2→2이므로 오른쪽으로 4칸 이동합니다.'),
  _scenario(GraphLabParams(a: 1, p: 2, q: 1), GraphLabParams(a: 1, p: -1, q: 1), 'p를 2에서 -1로 바꾸면', '꼭짓점이 왼쪽으로 3만큼 이동한다', 'p가 2→-1이 되어 꼭짓점의 x좌표가 왼쪽으로 3칸 이동합니다.'),
  _scenario(GraphLabParams(a: 1, p: 0, q: -2), GraphLabParams(a: 1, p: 0, q: 2), 'q를 -2에서 2로 바꾸면', '꼭짓점이 위로 4만큼 이동한다', 'q는 꼭짓점의 y좌표입니다. -2→2이므로 그래프가 위로 4칸 이동합니다.'),
  _scenario(GraphLabParams(a: 1, p: 1, q: 2), GraphLabParams(a: 1, p: 1, q: -1), 'q를 2에서 -1로 바꾸면', '꼭짓점이 아래로 3만큼 이동한다', 'q가 2→-1이 되어 모양은 그대로이고 아래로 3칸 이동합니다.'),
  _scenario(GraphLabParams(a: 1, p: -1, q: 0), GraphLabParams(a: -1, p: -1, q: 0), 'a를 1에서 -1로 바꾸면', '꼭짓점은 그대로이고 아래로 열린다', 'a의 부호가 바뀌어 꼭짓점은 그대로 두고 그래프의 열린 방향만 뒤집힙니다.'),
  _scenario(GraphLabParams(a: -1, p: 2, q: 1), GraphLabParams(a: 1, p: 2, q: 1), 'a를 -1에서 1로 바꾸면', '꼭짓점은 그대로이고 위로 열린다', 'a의 부호가 양수가 되어 꼭짓점 (2,1)은 그대로, 그래프는 위로 열립니다.'),
  _scenario(GraphLabParams(a: .5, p: -1, q: 2), GraphLabParams(a: 2, p: -1, q: 2), 'a를 0.5에서 2로 바꾸면', '꼭짓점은 그대로이고 폭이 좁아진다', 'p,q는 그대로이고 |a|만 커졌으므로 꼭짓점은 고정된 채 폭이 좁아집니다.'),
  _scenario(GraphLabParams(a: 2, p: 1, q: -2), GraphLabParams(a: .5, p: 1, q: -2), 'a를 2에서 0.5로 바꾸면', '꼭짓점은 그대로이고 폭이 넓어진다', 'p,q는 그대로이고 |a|가 작아져 꼭짓점 주변의 폭이 넓어집니다.'),
  _scenario(GraphLabParams(a: 1, p: -3, q: 1), GraphLabParams(a: 1, p: 1, q: 1), 'p를 -3에서 1로 바꾸면', '꼭짓점이 오른쪽으로 4만큼 이동한다', 'p가 꼭짓점의 x좌표이므로 -3→1은 오른쪽 4칸 이동입니다.'),
  _scenario(GraphLabParams(a: 1, p: 3, q: -1), GraphLabParams(a: 1, p: -1, q: -1), 'p를 3에서 -1로 바꾸면', '꼭짓점이 왼쪽으로 4만큼 이동한다', 'p가 3→-1이 되어 꼭짓점이 왼쪽으로 4칸 이동하고 높이는 그대로입니다.'),
  _scenario(GraphLabParams(a: 1.5, p: 0, q: -3), GraphLabParams(a: 3, p: 0, q: -3), 'a를 1.5에서 3으로 바꾸면', '꼭짓점은 그대로이고 폭이 좁아진다', 'a의 절댓값이 커지면 같은 x에서 꼭짓점으로부터의 거리가 더 커져 폭이 좁아집니다.'),
  _scenario(GraphLabParams(a: 3, p: 0, q: 3), GraphLabParams(a: 1.5, p: 0, q: 3), 'a를 3에서 1.5로 바꾸면', '꼭짓점은 그대로이고 폭이 넓어진다', 'a의 절댓값이 작아져 같은 x에서의 높이 차가 줄어들므로 폭이 넓어집니다.'),
  _scenario(GraphLabParams(a: 1, p: -2, q: -3), GraphLabParams(a: 1, p: 0, q: -3), 'p를 -2에서 0으로 바꾸면', '꼭짓점이 오른쪽으로 2만큼 이동한다', 'p가 -2→0이 되어 꼭짓점이 오른쪽으로 2칸 이동합니다.'),
  _scenario(GraphLabParams(a: 1, p: 2, q: 3), GraphLabParams(a: 1, p: 0, q: 3), 'p를 2에서 0으로 바꾸면', '꼭짓점이 왼쪽으로 2만큼 이동한다', 'p가 2→0이 되어 꼭짓점이 왼쪽으로 2칸 이동합니다.'),
  _scenario(GraphLabParams(a: 1, p: -1, q: -3), GraphLabParams(a: 1, p: -1, q: 1), 'q를 -3에서 1로 바꾸면', '꼭짓점이 위로 4만큼 이동한다', 'q가 -3→1이 되어 그래프가 위로 4칸 이동합니다.'),
  _scenario(GraphLabParams(a: 1, p: 1, q: 3), GraphLabParams(a: 1, p: 1, q: -1), 'q를 3에서 -1로 바꾸면', '꼭짓점이 아래로 4만큼 이동한다', 'q가 3→-1이 되어 그래프가 아래로 4칸 이동합니다.'),
  _scenario(GraphLabParams(a: .5, p: 2, q: 0), GraphLabParams(a: 2, p: 2, q: 0), 'a를 0.5에서 2로 바꾸면', '꼭짓점은 그대로이고 폭이 좁아진다', 'a가 커져 꼭짓점에서 멀어질수록 y값이 더 빨리 커지므로 폭이 좁아집니다.'),
  _scenario(GraphLabParams(a: 2, p: -2, q: 0), GraphLabParams(a: .5, p: -2, q: 0), 'a를 2에서 0.5로 바꾸면', '꼭짓점은 그대로이고 폭이 넓어진다', 'a의 절댓값이 작아져 포물선이 꼭짓점 주변에서 더 넓게 펼쳐집니다.'),
  _scenario(GraphLabParams(a: 1, p: -2, q: 2), GraphLabParams(a: -1, p: -2, q: 2), 'a를 1에서 -1로 바꾸면', '꼭짓점은 그대로이고 아래로 열린다', 'a의 부호만 바뀌므로 꼭짓점 (-2,2)는 그대로이고 열린 방향이 뒤집힙니다.'),
  _scenario(GraphLabParams(a: -1, p: 1, q: -2), GraphLabParams(a: 1, p: 1, q: -2), 'a를 -1에서 1로 바꾸면', '꼭짓점은 그대로이고 위로 열린다', 'a가 음수에서 양수가 되어 꼭짓점 (1,-2)을 기준으로 위로 열립니다.'),
  _scenario(GraphLabParams(a: 1, p: 0, q: 3), GraphLabParams(a: 1, p: -3, q: 3), 'p를 0에서 -3으로 바꾸면', '꼭짓점이 왼쪽으로 3만큼 이동한다', 'p가 0→-3이 되어 꼭짓점이 왼쪽으로 3칸 이동합니다.'),
  _scenario(GraphLabParams(a: 1, p: 0, q: -3), GraphLabParams(a: 1, p: 3, q: -3), 'p를 0에서 3으로 바꾸면', '꼭짓점이 오른쪽으로 3만큼 이동한다', 'p가 0→3이 되어 꼭짓점이 오른쪽으로 3칸 이동합니다.'),
];

_QuadraticScenario _scenario(
  GraphLabParams before,
  GraphLabParams after,
  String changePrompt,
  String correct,
  String explanation,
) {
  final pShift = after.p - before.p;
  final qShift = after.q - before.q;
  final aChanged = (after.a - before.a).abs() > 1e-9;
  final distractors = aChanged
      ? <GraphLabParams>[
          after.copyWith(a: -after.a),
          after.copyWith(q: after.q + 2),
          after.copyWith(p: after.p + 2),
        ]
      : pShift.abs() > 1e-9
      ? <GraphLabParams>[
          after.copyWith(p: before.p),
          after.copyWith(q: after.q + 2),
          after.copyWith(a: -after.a),
        ]
      : <GraphLabParams>[
          after.copyWith(q: before.q),
          after.copyWith(p: after.p + 2),
          after.copyWith(a: -after.a),
        ];
  final distractorTexts = aChanged
      ? <String>[
          '꼭짓점이 ${after.q > before.q ? '위' : '아래'}로 이동한다',
          '꼭짓점이 ${after.p > before.p ? '오른쪽' : '왼쪽'}으로 이동한다',
          '폭은 그대로이고 위치만 바뀐다',
        ]
      : pShift.abs() > 1e-9
      ? <String>[
          '꼭짓점이 ${pShift > 0 ? '왼쪽' : '오른쪽'}으로 ${pShift.abs()}만큼 이동한다',
          '꼭짓점이 위로 ${pShift.abs()}만큼 이동한다',
          '폭이 ${after.a.abs() > before.a.abs() ? '좁아' : '넓어'}진다',
        ]
      : <String>[
          '꼭짓점이 ${qShift > 0 ? '아래' : '위'}로 ${qShift.abs()}만큼 이동한다',
          '꼭짓점이 오른쪽으로 ${qShift.abs()}만큼 이동한다',
          '폭이 바뀌고 꼭짓점은 그대로다',
        ];
  return _QuadraticScenario(
    before: before.copyWith(quadShape: _quadraticVertex),
    after: after.copyWith(quadShape: _quadraticVertex),
    changePrompt: changePrompt,
    explanation: explanation,
    correctExplanation: correct,
    explanationDistractors: distractorTexts,
    distractors: [
      for (final params in distractors)
        params.copyWith(quadShape: _quadraticVertex),
    ],
  );
}
