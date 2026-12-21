import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/iq_lab/data/generators/iq_generators.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_curated_items.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';

typedef Partition = int Function(int row, int col);

/// Checks only what a player can see. Palette colors are categorical labels,
/// not ordinal numbers; no generator mode, seed or answer enters the solver.
bool _hasCategoricalPattern<T>(List<T> values) {
  final projections = <Partition>[
    (_, _) => 0,
    (r, _) => r,
    (_, c) => c,
    for (final k in [1, 2]) (r, c) => (r + k * c) % 3,
  ];
  return projections.any((project) {
    final assigned = <int, T>{};
    for (var i = 0; i < values.length; i++) {
      final group = project(i ~/ 3, i % 3);
      if (assigned.containsKey(group) && assigned[group] != values[i]) {
        return false;
      }
      assigned[group] = values[i];
    }
    return true;
  });
}

bool _hasRotationPattern(List<IqGlyph> board) {
  const directional = {'triangle', 'arrow', 'lblock'};
  for (var r = 0; r < 4; r++) {
    for (var c = 0; c < 4; c++) {
      for (var start = 0; start < 4; start++) {
        var matches = true;
        for (var i = 0; i < 9 && matches; i++) {
          final cell = board[i];
          if (!directional.contains(cell.shape)) continue;
          final expected = (start + r * (i ~/ 3) + c * (i % 3)) % 4;
          matches = !cell.mirrored && expected == cell.turns;
        }
        if (matches) return true;
      }
    }
  }
  return false;
}

bool _hasMarkPattern(List<IqGlyph> board) =>
    <Partition>[(_, _) => 0, (_, c) => c % 2, (r, c) => (r + c) % 2].any(
      (mark) => [
        for (var i = 0; i < 9; i++)
          (board[i].mark != 0 ? 1 : 0) == mark(i ~/ 3, i % 3),
      ].every((ok) => ok),
    );

List<int> _solveMatrix(IqItem item) {
  final figure = item.visual!;
  final correct = <int>[];
  for (var j = 0; j < item.choices.length; j++) {
    final option = item.choiceVisuals![j]!.cells.single!;
    final board = [
      for (var i = 0; i < figure.cells.length; i++)
        i == figure.promptIndex ? option : figure.cells[i]!,
    ];
    if (_hasCategoricalPattern(board.map((g) => g.shape).toList()) &&
        _hasCategoricalPattern(board.map((g) => g.fill).toList()) &&
        _hasRotationPattern(board) &&
        _hasMarkPattern(board)) {
      correct.add(j);
    }
  }
  return correct;
}

void main() {
  test('행렬의 색 번호를 모르고 풀어도 네 보기 중 하나만 맞는다', () {
    final issues = <String>[];
    final cases = [
      for (final item in IqCuratedItems.all())
        if (item.typeId == 'matrix' &&
            RegExp(r'^curated-matrix-[1-5]-[1-3]$').hasMatch(item.id))
          item,
      for (var level = 1; level <= 8; level++)
        for (var seed = 1; seed <= 400; seed++)
          const MatrixGenerator().generate(seed: seed, difficulty: level),
    ];
    for (final item in cases) {
      final solved = _solveMatrix(item);
      if (solved.length != 1 || solved.first != item.answerIndex) {
        issues.add('${item.id}: $solved != ${item.answerIndex}');
      }
    }
    expect(
      issues,
      isEmpty,
      reason: '${issues.length} issues: ${issues.take(25).join('; ')}',
    );
  });

  test('상급 숫자 규칙이 일정하거나 1 차이의 등차수열로 퇴화하지 않는다', () {
    for (var level = 5; level <= 8; level++) {
      for (var seed = 1; seed <= 400; seed++) {
        final item = const NumberRuleGenerator().generate(
          seed: seed,
          difficulty: level,
        );
        final seq = [
          for (final token in item.stem.split('\n').last.split(','))
            if (int.tryParse(token.trim()) case final number?) number,
        ];
        final steps = {
          for (var i = 1; i < seq.length; i++) seq[i] - seq[i - 1],
        };
        expect(steps.length, greaterThan(1), reason: item.id);
      }
    }
  });

  test('상급 다른 것 찾기: 정답 재배치와 무관하게 가운데 점으로 구별 가능하다', () {
    for (var level = 5; level <= 8; level++) {
      for (var seed = 1; seed <= 120; seed++) {
        final item = const OddOneGenerator().generate(
          seed: seed,
          difficulty: level,
        );
        for (var position = 0; position < 4; position++) {
          final shifted = item.withAnswerAt(position);
          final board = shifted.visual!.cells;
          expect(
            [
              for (var j = 0; j < 4; j++)
                if (board[j]!.mark == 0) j,
            ],
            [position],
            reason: item.id,
          );
        }
      }
    }
  });
}
