import 'package:flutter_test/flutter_test.dart';

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';

List<List<int>> _board() => List.generate(
  LoungeBlockRules.boardSize,
  (_) => List.filled(LoungeBlockRules.boardSize, LoungeBlockCell.empty),
);

LoungeBlockPiece _single(int color, {bool lantern = false}) => LoungeBlockPiece(
  cells: const [LoungeBlockPos(0, 0)],
  colors: [color],
  lanterns: [lantern],
);

LoungeBlockEngine _engine(
  List<List<int>> board, {
  int score = 0,
  int? turnsUntilStones,
  bool lantern = false,
  double skillCharge = 0,
}) => LoungeBlockEngine.fromState(
  board: board,
  hand: [
    _single(1, lantern: lantern),
    _single(2),
    _single(3),
  ],
  turnsUntilStones: turnsUntilStones,
  skillCharge: skillCharge,
)..score = score;

List<List<int>> _three() => _board()
  ..[0][0] = 1
  ..[0][1] = 1
  ..[0][2] = 1;

void main() {
  for (final (score, bonus) in [
    (0, 3000),
    (LoungeBlockRules.colorUnlockScore4, 4000),
    (LoungeBlockRules.colorUnlockScore5, 5000),
    (LoungeBlockRules.colorUnlockScore4 - 1, 3000),
    (LoungeBlockRules.colorUnlockScore5 - 1, 4000),
  ]) {
    test('starting score $score yields a single $bonus clean bonus', () {
      final engine = _engine(_three(), score: score);
      final result = engine.place(0, 3, 0)!;
      expect(result.steps.single.points, 400);
      expect(result.cleanBonus, bonus);
      expect(result.gained, 400 + bonus);
      expect(engine.score, score + result.gained);
      expect(engine.blocksCleared, 4);
      final next = engine.place(1, 7, 7)!;
      expect(next.cleanBonus, 0);
      expect(engine.score, score + result.gained);
    });
  }

  test('empty start, invalid placement and a no-clear move earn nothing', () {
    final engine = _engine(_board());
    expect(engine.score, 0);
    expect(engine.place(0, -1, 0), isNull);
    expect(engine.score, 0);
    expect(engine.place(0, 0, 0)!.cleanBonus, 0);
    expect(engine.score, 0);
  });

  test('distant tiles and surviving cracked steel block the clean bonus', () {
    final distant = _engine(_three()..[7][7] = 2);
    expect(distant.place(0, 3, 0)!.cleanBonus, 0);
    final steel = _engine(_three()..[1][0] = LoungeBlockCell.steel);
    expect(steel.place(0, 3, 0)!.cleanBonus, 0);
    expect(steel.cellAt(0, 1), LoungeBlockCell.crackedSteel);
  });

  test('counts the board after lantern and obstacle damage finish', () {
    final engine = _engine(
      _three()
        ..[1][4] = 2
        ..[1][0] = LoungeBlockCell.stone,
      lantern: true,
    );
    final result = engine.place(0, 3, 0)!;
    expect(result.cleanBonus, 3000);
    expect(result.gained, 3500);
    expect(engine.blocksCleared, 6);
  });

  test('a skill that empties the board does not earn a placement bonus', () {
    final engine = _engine(
      _board()..[0][0] = 1,
      skillCharge: LoungeSkillRules.stageSize,
    );
    final result = engine.castSkill(
      LoungeSkillKind.red,
      target: const LoungeBlockPos(0, 0),
    )!;
    expect(engine.cellAt(0, 0), LoungeBlockCell.empty);
    expect(engine.score, result.gained);
    expect(engine.score, lessThan(3000));
  });

  test(
    'an already emptied board earns the bonus before scheduled obstacles',
    () {
      final engine = _engine(_three(), turnsUntilStones: 1);
      final result = engine.place(0, 3, 0)!;
      expect(result.cleanBonus, 3000);
      expect(result.spawnedStones, isNotEmpty);
      expect(engine.score, 3400);
    },
  );
}
