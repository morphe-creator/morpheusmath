import 'dart:math';
import 'package:morpheusmath/features/iq_lab/data/generators/iq_generators.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_generator.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';

/// Four reasoning families with 4 fixed scenarios per advanced level.
abstract final class IqSupplementalItems {
  static final all = List<IqItem>.unmodifiable([
    for (var d = 6; d <= 8; d++)
      for (var i = 0; i < 4; i++) ...[
        _matrix(d, i),
        _series(d, i),
        _analogy(d, i),
        _number(d, i),
      ],
  ]);

  static Iterable<IqItem> forBucket(String type, int level) =>
      all.where((item) => item.typeId == type && item.difficulty == level);
}

const _labels = ['①', '②', '③', '④'];
IqItem _visual(
  String family,
  IqItemType type,
  int d,
  int i,
  String stem,
  String explanation,
  IqVisualSpec board,
  List<IqGlyph> choices,
) {
  final mixed = iqShuffleChoices(
    Random(d * 999 + i * 13 + family.length),
    choices,
    correct: 0,
  );
  return IqItem(
    id: 'curated-r2-$family-$d-${i + 1}',
    typeId: type.id,
    stem: stem,
    choices: _labels,
    answerIndex: mixed.answerIndex,
    explanationKo: explanation,
    visual: board,
    choiceVisuals: iqChoiceBoards(mixed.choices),
    difficulty: d,
    complexity: iqComplexity(d, 12 + i),
  );
}

IqItem _matrix(int d, int i) {
  final (s0, s1) = [
    ('circle', 'square'),
    ('square', 'diamond'),
    ('triangle', 'circle'),
    ('diamond', 'square'),
  ][i];
  final (c0, c1) = [(0, 1), (1, 2), (2, 4), (0, 3)][i];
  final v = [
    [1, 6, 7, 3, 2, 5],
    [2, 5, 6, 1, 7, 4],
    [4, 3, 1, 7, 7, 5],
    [5, 2, 3, 6, 2, 6],
  ][i];
  IqGlyph glyph(int key) =>
      iqG((key & 4) == 0 ? s0 : s1, (key & 2) == 0 ? c0 : c1, mark: key & 1);
  IqGlyph result(int a, int b) {
    final s = (d == 8 && (a & 1) == 0 ? b : a) & 4;
    final c = (d == 8 && (b & 1) != 0 ? a : b) & 2;
    final dot = switch (d) {
      6 => (a | b) & 1,
      7 => (a ^ b) & 1,
      _ => (a & b) & 1,
    };
    return glyph(s | c | dot);
  }

  final ans = result(v[4], v[5]);
  final stem = switch (d) {
    6 => '행마다 오른쪽 칸은 왼쪽의 모양과 가운데의 색을 가져옵니다.\n앞의 두 칸 중 하나라도 점이 있으면 점을 찍어요. 빈칸은?',
    7 =>
      '행마다 오른쪽 칸은 왼쪽의 모양과 가운데의 색을 가져옵니다.\n앞의 두 칸 중 딱 한 칸에만 점이 있으면 점을 찍어요. 빈칸은?',
    _ =>
      '오른쪽 칸은 왼쪽에서 모양, 가운데에서 색을 가져옵니다. 단, 왼쪽에 점이 없으면 가운데의 모양을, 가운데에 점이 있으면 왼쪽의 색을 써요.\n앞의 두 칸 모두 점이 있을 때만 점을 찍어요. 빈칸은?',
  };
  final leftDot = (v[4] & 1) != 0;
  final midDot = (v[5] & 1) != 0;
  final shapeFrom = d == 8 && !leftDot ? '가운데' : '왼쪽';
  final colorFrom = d == 8 && midDot ? '왼쪽' : '가운데';
  return _visual(
    'matrix-copy',
    IqItemTypes.matrix,
    d,
    i,
    stem,
    '마지막 행의 왼쪽 칸에는 점이 ${leftDot ? '있고' : '없고'}, 가운데 칸에는 ${midDot ? '있어요' : '없어요'}. '
        '$shapeFrom 칸의 모양과 $colorFrom 칸의 색을 가져오고 점은 ${ans.mark == 0 ? '찍지 않아요' : '찍어요'}.',
    IqVisualSpec(
      kind: 'grid',
      columns: 3,
      promptIndex: 8,
      cells: [
        for (var j = 0; j < 6; j += 2) ...[
          glyph(v[j]),
          glyph(v[j + 1]),
          j == 4 ? null : result(v[j], v[j + 1]),
        ],
      ],
    ),
    [
      ans,
      ans.copyWith(shape: ans.shape == s0 ? s1 : s0),
      ans.copyWith(fill: ans.fill == c0 ? c1 : c0),
      ans.copyWith(mark: 1 - ans.mark),
    ],
  );
}

IqItem _series(int d, int i) {
  final (s0, s1) = [
    ('arrow', 'triangle'),
    ('triangle', 'arrow'),
    ('lblock', 'triangle'),
    ('arrow', 'lblock'),
  ][i];
  final steps = switch (d) {
    6 => [1, 1, 1],
    7 => [3, 3, 3],
    _ => [1, 2, 1],
  };
  IqGlyph at(int j) {
    final n = j ~/ 2;
    if (j.isOdd) return iqG(s1, 2, turns: [2, 1, 0, 3][i] + 2 * n, mark: n % 2);
    final turn = steps.take(n).fold<int>([0, 2, 3, 1][i], (a, b) => a + b);
    return iqG(s0, 1, turns: turn, mark: d >= 7 ? n % 2 : 0);
  }

  final ans = at(6);
  final exp = switch (d) {
    6 => '홀수 번째 도형끼리 보면 시계 방향으로 계속 90도 돌아요. 점은 없어요.',
    7 => '홀수 번째 도형끼리 보면 반시계 방향으로 90도씩 돌고 점도 번갈아 나타나요.',
    _ => '홀수 번째 도형은 시계 방향 90도와 180도 회전이 교대하고 점도 번갈아 나타나요. 이번에는 90도 차례예요.',
  };
  return _visual(
    'series-lanes',
    IqItemTypes.series,
    d,
    i,
    d == 8
        ? '홀수 자리에선 시계 방향 90도와 180도 회전이 번갈아 나옵니다. 다음 도형은?'
        : '홀수 자리끼리, 짝수 자리끼리 각각 살펴보세요. 다음 도형은?',
    exp,
    IqVisualSpec(
      kind: 'row',
      columns: 7,
      promptIndex: 6,
      cells: [for (var j = 0; j < 6; j++) at(j), null],
    ),
    [ans, ans.rotated(2), ans.copyWith(mark: 1 - ans.mark), at(5)],
  );
}

IqItem _analogy(int d, int i) {
  final v = [
    [
      iqG('arrow', 1),
      iqG('triangle', 2, turns: 1, mark: 1),
      iqG('lblock', 3, turns: 1),
    ],
    [
      iqG('lblock', 2, turns: 3, mark: 1),
      iqG('arrow', 1),
      iqG('triangle', 3, turns: 1, mark: 1),
    ],
    [
      iqG('triangle', 2, turns: 2, mark: 1),
      iqG('lblock', 1, turns: 2),
      iqG('arrow', 3, turns: 3),
    ],
    [
      iqG('arrow', 3, turns: 2),
      iqG('lblock', 2, turns: 1, mark: 1),
      iqG('triangle', 1),
    ],
  ][i];
  IqGlyph apply(IqGlyph g) {
    final moved = switch (d) {
      6 => g.rotated(1),
      7 => g.flippedHorizontal(),
      _ => g.rotated(1).flippedHorizontal(),
    };
    return moved.copyWith(mark: 1 - g.mark);
  }

  final ans = apply(v.last);
  final exp = switch (d) {
    6 => '시계 방향으로 90도 돌리고 점은 있으면 빼고 없으면 찍어요.',
    7 => '좌우를 뒤집고 점은 있으면 빼고 없으면 찍어요.',
    _ => '시계 방향으로 90도 돌린 다음 화면을 기준으로 좌우를 뒤집어요. 점은 있으면 빼고 없으면 찍어요.',
  };
  return _visual(
    'analogy-pairs',
    IqItemTypes.analogy,
    d,
    i,
    '위 두 줄에서 왼쪽 도형이 오른쪽처럼 바뀝니다.\n같은 방법으로 아래 빈칸을 채우세요.',
    exp,
    IqVisualSpec(
      kind: 'grid',
      columns: 2,
      promptIndex: 5,
      cells: [v[0], apply(v[0]), v[1], apply(v[1]), v[2], null],
    ),
    [ans, ans.rotated(1), ans.copyWith(mark: 1 - ans.mark), ans.rotated(2)],
  );
}

IqItem _number(int d, int i) {
  final v = [
    [(3, 2), (5, 1), (4, 3)],
    [(2, 1), (6, 4), (5, 2)],
    [(5, 3), (4, 1), (6, 2)],
    [(6, 1), (5, 3), (7, 2)],
  ][i];
  int f(int a, int b) => switch (d) {
    6 => a * b + (a - b),
    7 => (a + b) * (a - b),
    _ => a * a + (a - b) * b,
  };
  final (a, b) = v.last;
  final answer = f(a, b);
  final wrong = switch (d) {
    6 => [a * b, a * b - (a - b), a * b + (a + b)],
    7 => [a * a, a * a + b * b, (a - b) * (a - b)],
    _ => [a * a + a * b, a * a + (a - b), a * a + (a + b) * b],
  };
  final rule = switch (d) {
    6 => '두 수를 곱한 값에 두 수의 차를 더합니다.',
    7 => '두 수의 합과 차를 각각 구해 곱합니다.',
    _ => '왼쪽 수를 제곱한 뒤, 두 수의 차와 오른쪽 수를 곱한 값을 더합니다.',
  };
  final worked = switch (d) {
    6 => '$a×$b+($a−$b)',
    7 => '($a+$b)×($a−$b)',
    _ => '$a×$a+($a−$b)×$b',
  };
  final examples = v
      .take(2)
      .map((p) => '(${p.$1}, ${p.$2}) → ${f(p.$1, p.$2)}')
      .join('   /   ');
  final mixed = iqShuffleChoices(Random(d * 281 + i * 17), [
    answer,
    ...wrong,
  ], correct: 0);
  return IqItem(
    id: 'curated-r2-number-machine-$d-${i + 1}',
    typeId: IqItemTypes.numberRule.id,
    stem: '$rule\n$examples\n($a, $b) → □',
    choices: [for (final n in mixed.choices) '$n'],
    answerIndex: mixed.answerIndex,
    explanationKo: '빈칸은 $worked = $answer예요.',
    difficulty: d,
    complexity: iqComplexity(d, 12 + i),
  );
}
