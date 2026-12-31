/// 4층 휴게실 블록깨기(무한 모드) 규칙. 화면과 분리된 순수 로직이다.
///
/// - 8×8 보드에 손패 3개 중 하나를 골라 놓는다(돌려 놓기 가능).
/// - 같은 색이 상하좌우로 4칸 이상 이어지면 한꺼번에 깨진다(덩어리 여러 개도 함께).
///   놓을 때마다 연속으로 깨면 콤보가 오르고, 못 깨면 콤보가 0으로 돌아간다.
/// - 일정 턴마다 장애물이 생긴다. 초반엔 바위(내구도 1), 중반부터 강철(내구도 2)이
///   섞이고, 판이 길어질수록 간격은 짧아지고 개수·강철 비중은 늘어난다.
///   바로 옆 칸이 깨지면 장애물은 1피해(바위는 부서지고 강철은 금이 간다).
/// - 호롱 등불 블록이 깨지면 주변 3×3 칸이 함께 사라진다(장애물에는 1피해).
/// - 직접 놓아 깬 블록만 통합 스킬 게이지(1~3단계)를 채운다. 스킬로 깬 칸은 0.
/// - 어떤 손패도 놓을 곳이 없고 손패 바꾸기도, 쓸 수 있는 스킬도 없으면 끝난다.
library;

import 'dart:math' as math;

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';

/// 보드 칸 값.
abstract final class LoungeBlockCell {
  static const int empty = 0;

  /// 색 블록은 1..[LoungeBlockRules.colorCount].
  ///
  /// 바위(내구도 1). 예전 '돌 블록'과 같은 값이라 기존 기록과 호환된다.
  static const int stone = 9;

  /// 강철(내구도 2).
  static const int steel = 10;

  /// 금이 간 강철(내구도 1).
  static const int crackedSteel = 11;

  static bool isColor(int v) => v >= 1 && v <= LoungeBlockRules.colorCount;
  static bool isObstacle(int v) =>
      v == stone || v == steel || v == crackedSteel;

  /// 남은 내구도(색 블록 1, 빈칸 0).
  static int durability(int v) => switch (v) {
    empty => 0,
    steel => 2,
    _ => 1,
  };
}

abstract final class LoungeBlockRules {
  static const int boardSize = 8;
  static const int colorCount = 5;
  static const int handSize = 3;

  /// 새 손패에 나오는 네 번째·다섯 번째 색이 열리는 점수.
  static const int colorUnlockScore4 = 10000;
  static const int colorUnlockScore5 = 30000;

  /// 현재 점수에서 새로 나오는 색 가짓수(최대 [colorCount]).
  static int spawnColorCount(int score) {
    if (score >= colorUnlockScore5) return colorCount;
    if (score >= colorUnlockScore4) return 4;
    return 3;
  }

  /// 같은 색이 이만큼 이어지면 깨진다.
  static const int minGroup = 4;

  static const int pointsPerBlock = 100;
  static const int pointsPerBonusBlock = 50;

  /// 강철에 금이 갈 때 점수.
  static const int pointsPerCrack = 25;

  /// 스킬 점수(단계 배율을 곱한다).
  static const int skillPointsPerBlock = 60;
  static const int skillPointsPerObstacle = 120;
  static const int skillPointsPerCrack = 40;

  /// 장애물이 생기는 기본 간격(턴).
  static const int baseStoneInterval = 5;

  /// 등불 블록 기본 확률(칸마다).
  static const double baseLanternChance = 0.04;

  /// Per-cell lantern chance for upgrade levels 0-5 (maximum 15%).
  static double lanternChanceForLevel(int level) =>
      const [baseLanternChance, 0.06, 0.08, 0.10, 0.12, 0.15][level.clamp(0, 5)];

  /// 웨이브를 묶는 단위. 5웨이브마다 한 단계씩 어려워진다.
  static const int waveStep = 5;

  /// 장애물 간격이 어떤 경우에도 이보다 짧아지지 않는 하한(턴).
  static const int minStoneInterval = 3;

  /// 한 번에 생기는 장애물 개수(5웨이브마다 +1, 최대 5개).
  /// 1~5웨이브 1개 · 6~10웨이브 2개 · 11~15웨이브 3개 · 16~20웨이브 4개 · 21웨이브~ 5개.
  static int stonesForWave(int wave) => math.min(5, 1 + (wave - 1) ~/ waveStep);

  /// 웨이브에서 장애물이 강철로 나올 확률(1~5웨이브는 바위만, 6웨이브부터 25%에서
  /// 웨이브마다 +5%p, 18웨이브에서 상한 85%).
  static double steelChanceForWave(int wave) => wave <= waveStep
      ? 0
      : math.min(0.85, 0.25 + (wave - waveStep - 1) * 0.05);

  /// 웨이브가 오를수록 짧아지는 장애물 간격. [base]는 강화가 반영된 기본 간격.
  /// 5웨이브마다 1턴씩 줄지만 [minStoneInterval](3턴)보다 짧아지지 않는다.
  /// 기본 5턴이면 1~5웨이브 5턴 · 6~10웨이브 4턴 · 11웨이브~ 3턴 고정.
  static int intervalForWave(int wave, int base) {
    final floor = math.max(minStoneInterval, base - 2);
    return math.max(floor, base - (wave - 1) ~/ waveStep);
  }

  /// 콤보 보너스 비율. 2콤보부터 콤보마다 10%씩, 강화 배율을 곱한다.
  static double comboRate(int combo, {double boost = 1}) {
    if (combo < 2) return 0;
    return 0.1 * (combo - 1) * boost;
  }

  /// 한 번에 4칸보다 많이 깨면 칸마다 5% 더.
  static double sameTurnRate(int removed) =>
      removed > minGroup ? 0.05 * (removed - minGroup) : 0;
}

class LoungeBlockPos {
  const LoungeBlockPos(this.x, this.y);
  final int x;
  final int y;

  @override
  bool operator ==(Object other) =>
      other is LoungeBlockPos && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x,$y)';
}

/// 손패 하나. 칸 좌표는 왼쪽 위가 (0,0)이 되도록 맞춘다.
class LoungeBlockPiece {
  LoungeBlockPiece({
    required List<LoungeBlockPos> cells,
    required this.colors,
    List<bool>? lanterns,
  }) : assert(cells.length == colors.length),
       cells = _normalize(cells),
       lanterns = lanterns ?? List<bool>.filled(cells.length, false);

  final List<LoungeBlockPos> cells;
  final List<int> colors;
  final List<bool> lanterns;

  int get width => cells.fold(0, (m, c) => math.max(m, c.x)) + 1;
  int get height => cells.fold(0, (m, c) => math.max(m, c.y)) + 1;

  static List<LoungeBlockPos> _normalize(List<LoungeBlockPos> cells) {
    if (cells.isEmpty) return const [];
    final minX = cells.map((c) => c.x).reduce(math.min);
    final minY = cells.map((c) => c.y).reduce(math.min);
    return [for (final c in cells) LoungeBlockPos(c.x - minX, c.y - minY)];
  }

  /// 시계 방향으로 90° 돌린다. 색·등불은 칸을 따라간다.
  LoungeBlockPiece rotated() {
    final h = height;
    return LoungeBlockPiece(
      cells: [for (final c in cells) LoungeBlockPos(h - 1 - c.y, c.x)],
      colors: colors,
      lanterns: lanterns,
    );
  }

  /// 같은 모양(위치·색)인지. 돌린 모양 중복을 거를 때 쓴다.
  String get signature {
    final parts = <String>[
      for (var i = 0; i < cells.length; i++)
        '${cells[i].x},${cells[i].y},${colors[i]}',
    ]..sort();
    return parts.join('|');
  }

  /// 모양 틀(ColorBurst 생존 모드의 조각 모양을 참고). 십자(+) 5칸은 손패에 나오지 않는다.
  static const List<List<LoungeBlockPos>> shapes = [
    // 정사각 4칸
    [
      LoungeBlockPos(0, 0),
      LoungeBlockPos(1, 0),
      LoungeBlockPos(0, 1),
      LoungeBlockPos(1, 1),
    ],
    // L 4칸
    [
      LoungeBlockPos(0, 0),
      LoungeBlockPos(0, 1),
      LoungeBlockPos(0, 2),
      LoungeBlockPos(1, 2),
    ],
    // T 4칸
    [
      LoungeBlockPos(0, 0),
      LoungeBlockPos(1, 0),
      LoungeBlockPos(2, 0),
      LoungeBlockPos(1, 1),
    ],
    // Z 4칸
    [
      LoungeBlockPos(0, 0),
      LoungeBlockPos(1, 0),
      LoungeBlockPos(1, 1),
      LoungeBlockPos(2, 1),
    ],
    // ㄱ 3칸
    [LoungeBlockPos(0, 0), LoungeBlockPos(0, 1), LoungeBlockPos(1, 1)],
    // 막대 2칸
    [LoungeBlockPos(0, 0), LoungeBlockPos(1, 0)],
    // 한 칸
    [LoungeBlockPos(0, 0)],
  ];

  /// 모양별 뽑힐 비중(작은 조각이 조금 더 자주 나온다).
  static const List<int> shapeWeights = [3, 3, 3, 3, 4, 4, 2];
}

/// 강화가 플레이에 주는 값.
class LoungeBlockBoosts {
  const LoungeBlockBoosts({
    this.stoneIntervalBonus = 0,
    this.comboBoost = 1,
    this.lanternChance = LoungeBlockRules.baseLanternChance,
    this.shuffles = 1,
    this.hints = 1,
    this.skillChargeRate = 1,
    this.comboSkillChargeBoost = 1,
    this.skillsEnabled = true,
  });

  /// 장애물 간격에 더하는 턴.
  final int stoneIntervalBonus;

  /// 콤보 보너스에 곱하는 배율.
  final double comboBoost;

  /// 칸마다 등불 블록이 될 확률.
  final double lanternChance;

  /// 한 판에 쓸 수 있는 손패 바꾸기 횟수.
  final int shuffles;

  /// 한 판에 쓸 수 있는 힌트 횟수.
  final int hints;

  /// 스킬 게이지 충전 배율.
  final double skillChargeRate;

  /// 2콤보 이상일 때 스킬 게이지 충전에 곱하는 배율.
  final double comboSkillChargeBoost;

  /// 장착한 스킬이 하나라도 있는지(없으면 게이지가 차도 판을 이어 가지 않는다).
  final bool skillsEnabled;
}

/// 한 번 깨질 때(연쇄 한 단계)의 기록. 연출에 쓴다.
class LoungeBlockClearStep {
  const LoungeBlockClearStep({
    required this.combo,
    required this.cleared,
    required this.colors,
    required this.points,
    this.cracked = const [],
  });

  final int combo;
  final List<LoungeBlockPos> cleared;

  /// [cleared]와 같은 순서의 칸 값(색 1..5, 바위 9, 강철 10, 금 간 강철 11).
  final List<int> colors;
  final int points;

  /// 금이 가기만 한 강철(부서지지 않음).
  final List<LoungeBlockPos> cracked;

  /// 강철을 끝내 부순 칸이 있는지.
  bool get brokeSteel => colors.contains(LoungeBlockCell.crackedSteel);
}

class LoungeBlockMoveResult {
  const LoungeBlockMoveResult({
    required this.steps,
    required this.gained,
    required this.spawnedStones,
    required this.gameOver,
    this.spawnedCodes = const [],
    this.chargeGained = 0,
    this.cleanBonus = 0,
  });

  final List<LoungeBlockClearStep> steps;
  final int gained;

  /// 이번 배치로 보드를 모두 비웠을 때 얻은 추가 점수([gained]에 포함).
  final int cleanBonus;
  final List<LoungeBlockPos> spawnedStones;

  /// [spawnedStones]와 같은 순서의 장애물 값(바위 9 / 강철 10).
  final List<int> spawnedCodes;
  final bool gameOver;

  /// 이번 수로 찬 스킬 게이지.
  final double chargeGained;

  int get chain => steps.length;
}

/// 스킬 한 번의 결과. 연출에 쓴다.
class LoungeSkillResult {
  const LoungeSkillResult({
    required this.kind,
    required this.level,
    required this.stage,
    required this.target,
    required this.dir,
    required this.area,
    required this.destroyed,
    required this.destroyedCodes,
    required this.cracked,
    required this.converted,
    required this.convertColor,
    required this.sparkCenters,
    this.chainArms = const [],
    required this.chain,
    required this.skillPoints,
    required this.bonusPoints,
    required this.gained,
    required this.gameOver,
  });

  final LoungeSkillKind kind;
  final int level;
  final int stage;
  final LoungeBlockPos? target;
  final LoungeSkillDir? dir;

  /// 연출 범위(닿은 칸 전부).
  final List<LoungeBlockPos> area;
  final List<LoungeBlockPos> destroyed;
  final List<int> destroyedCodes;
  final List<LoungeBlockPos> cracked;
  final List<LoungeBlockPos> converted;
  final int convertColor;

  /// 주황 유성이 떨어진 칸.
  final List<LoungeBlockPos> sparkCenters;

  /// 번개 연쇄의 각 타격 지점 십자 팔 길이(0, 1, 2). sparkCenters와 순서가 같다.
  final List<int> chainArms;

  /// 색을 바꾼 뒤 이어서 깨진 연쇄(초록·핑크).
  final List<LoungeBlockClearStep> chain;
  final int skillPoints;
  final int bonusPoints;
  final int gained;
  final bool gameOver;

  bool get brokeSteel =>
      destroyedCodes.contains(LoungeBlockCell.steel) ||
      destroyedCodes.contains(LoungeBlockCell.crackedSteel) ||
      chain.any((s) => s.brokeSteel);
}

class LoungeBlockHint {
  const LoungeBlockHint({
    required this.handIndex,
    required this.rotations,
    required this.x,
    required this.y,
    required this.expectedClear,
  });

  final int handIndex;
  final int rotations;
  final int x;
  final int y;
  final int expectedClear;
}

/// A solo Speed run uses elapsed monotonic time, never a wall-clock date.
/// [fromElapsed] lets tests supply exact boundary times without waiting.
class LoungeBlockSpeedRun {
  LoungeBlockSpeedRun() : _elapsed = (Stopwatch()..start()).readElapsed;
  LoungeBlockSpeedRun.fromElapsed(this._elapsed);

  static const duration = Duration(seconds: 180);
  final Duration Function() _elapsed;
  Duration get elapsed => _elapsed();
  LoungeBlockSpeedPhase get phase => phaseAt(elapsed);

  static LoungeBlockSpeedPhase phaseAt(Duration elapsed) {
    if (elapsed >= duration) return LoungeBlockSpeedPhase.finished;
    if (elapsed >= const Duration(seconds: 150)) {
      return LoungeBlockSpeedPhase.finalRush;
    }
    if (elapsed >= const Duration(seconds: 90)) {
      return LoungeBlockSpeedPhase.four;
    }
    return LoungeBlockSpeedPhase.three;
  }

  int get remainingSeconds => math.max(
    0,
    (duration.inMicroseconds - elapsed.inMicroseconds + 999999) ~/ 1000000,
  );
}

extension on Stopwatch {
  Duration readElapsed() => elapsed;
}

enum LoungeBlockSpeedPhase {
  three(3, 1),
  four(4, 1),
  finalRush(5, 2),
  finished(5, 0);

  const LoungeBlockSpeedPhase(this.colors, this.multiplier);
  final int colors;
  final int multiplier;
}

class LoungeBlockEngine {
  LoungeBlockEngine({
    math.Random? random,
    this.speed,
    this.boosts = const LoungeBlockBoosts(),
  }) : _random = random ?? math.Random() {
    _board = _emptyGrid(0);
    _lantern = _emptyGrid(false);
    shufflesLeft = boosts.shuffles;
    hintsLeft = boosts.hints;
    _nextSpawnTurn = stoneInterval;
    hand = [for (var i = 0; i < LoungeBlockRules.handSize; i++) _newPiece()];
  }

  /// 테스트·재현용: 보드와 손패를 직접 정한다.
  LoungeBlockEngine.fromState({
    required List<List<int>> board,
    required List<LoungeBlockPiece> hand,
    List<List<bool>>? lanterns,
    math.Random? random,
    this.speed,
    this.boosts = const LoungeBlockBoosts(),
    this.skillCharge = 0,
    int turns = 0,
    this.wave = 1,
    int? turnsUntilStones,
  }) : _random = random ?? math.Random(1) {
    this.turns = turns;
    _board = [
      for (final r in board) [...r],
    ];
    _lantern = lanterns == null
        ? _emptyGrid(false)
        : [
            for (final r in lanterns) [...r],
          ];
    shufflesLeft = boosts.shuffles;
    hintsLeft = boosts.hints;
    _nextSpawnTurn = turnsUntilStones == null
        ? stoneInterval
        : turns + math.max(1, turnsUntilStones);
    this.hand = [...hand];
  }

  final math.Random _random;
  final LoungeBlockBoosts boosts;
  final LoungeBlockSpeedRun? speed;

  late List<List<int>> _board;
  late List<List<bool>> _lantern;
  late List<LoungeBlockPiece> hand;
  late int _nextSpawnTurn;

  int score = 0;
  int combo = 0;
  int maxCombo = 0;
  int turns = 0;
  int wave = 1;
  int blocksCleared = 0;
  late int shufflesLeft;
  late int hintsLeft;
  bool _finished = false;
  bool get gameOver =>
      _finished || speed?.phase == LoungeBlockSpeedPhase.finished;

  /// 통합 스킬 게이지(0..[LoungeSkillRules.stageSize]×3).
  double skillCharge = 0;

  static const int n = LoungeBlockRules.boardSize;

  int cellAt(int x, int y) => _board[y][x];
  bool lanternAt(int x, int y) => _lantern[y][x];
  List<List<int>> get boardSnapshot => [
    for (final r in _board) [...r],
  ];
  List<List<bool>> get lanternSnapshot => [
    for (final r in _lantern) [...r],
  ];

  /// 강화가 반영된 기본 장애물 간격.
  int get stoneInterval =>
      LoungeBlockRules.baseStoneInterval + boosts.stoneIntervalBonus;

  /// 지금 웨이브의 장애물 간격(판이 길어질수록 짧아진다).
  int get currentInterval =>
      LoungeBlockRules.intervalForWave(wave, stoneInterval);

  /// 다음 장애물까지 남은 턴(1이면 이번에 놓으면 장애물이 생긴다).
  int get turnsUntilStones => math.max(1, _nextSpawnTurn - turns);

  /// 다음 웨이브에 강철이 나올 확률.
  double get steelChance => LoungeBlockRules.steelChanceForWave(wave);

  // ---------- 스킬 게이지 ----------

  static const double _maxCharge =
      LoungeSkillRules.stageSize * LoungeSkillRules.maxStage;

  /// 쓸 수 있는 단계(0~3).
  int get skillStage => math.min(
    LoungeSkillRules.maxStage,
    skillCharge ~/ LoungeSkillRules.stageSize,
  );

  /// 다음 단계까지 채운 비율(3단계면 1).
  double get skillStageProgress {
    if (skillStage >= LoungeSkillRules.maxStage) return 1;
    return (skillCharge % LoungeSkillRules.stageSize) /
        LoungeSkillRules.stageSize;
  }

  /// 게이지 전체 비율(0..1).
  double get skillGaugeRatio => (skillCharge / _maxCharge).clamp(0.0, 1.0);

  bool get canUseSkill => boosts.skillsEnabled && skillStage >= 1 && !gameOver;

  static List<List<T>> _emptyGrid<T>(T v) =>
      List.generate(n, (_) => List<T>.filled(n, v));

  bool _in(int x, int y) => x >= 0 && y >= 0 && x < n && y < n;

  LoungeBlockPiece _newPiece({int? colorCount}) {
    final total = LoungeBlockPiece.shapeWeights.fold(0, (a, b) => a + b);
    var roll = _random.nextInt(total);
    var idx = 0;
    for (var i = 0; i < LoungeBlockPiece.shapeWeights.length; i++) {
      roll -= LoungeBlockPiece.shapeWeights[i];
      if (roll < 0) {
        idx = i;
        break;
      }
    }
    final shape = LoungeBlockPiece.shapes[idx];
    final nColors =
        colorCount ??
        speed?.phase.colors ??
        LoungeBlockRules.spawnColorCount(score);
    final colors = [
      for (var i = 0; i < shape.length; i++) 1 + _random.nextInt(nColors),
    ];
    final lanterns = [
      for (var i = 0; i < shape.length; i++)
        _random.nextDouble() < boosts.lanternChance,
    ];
    var piece = LoungeBlockPiece(
      cells: shape,
      colors: colors,
      lanterns: lanterns,
    );
    final turnsToRotate = _random.nextInt(4);
    for (var i = 0; i < turnsToRotate; i++) {
      piece = piece.rotated();
    }
    return piece;
  }

  bool canPlace(LoungeBlockPiece piece, int ax, int ay) {
    for (final c in piece.cells) {
      final x = ax + c.x;
      final y = ay + c.y;
      if (!_in(x, y) || _board[y][x] != LoungeBlockCell.empty) return false;
    }
    return true;
  }

  /// 손패 [index]를 시계 방향으로 돌린다.
  void rotateHand(int index) {
    if (gameOver) return;
    hand[index] = hand[index].rotated();
  }

  bool _pieceFitsAnywhere(LoungeBlockPiece piece) {
    var p = piece;
    for (var r = 0; r < 4; r++) {
      for (var y = 0; y < n; y++) {
        for (var x = 0; x < n; x++) {
          if (canPlace(p, x, y)) return true;
        }
      }
      p = p.rotated();
    }
    return false;
  }

  /// 손패 중 하나라도 (돌려서라도) 놓을 수 있는지.
  bool get hasAnyMove => hand.any(_pieceFitsAnywhere);

  /// 손패를 새로 뽑는다(횟수 차감).
  bool shuffleHand() {
    if (shufflesLeft <= 0 || gameOver) return false;
    shufflesLeft -= 1;
    hand = [for (var i = 0; i < LoungeBlockRules.handSize; i++) _newPiece()];
    _checkGameOver();
    return true;
  }

  /// 판을 스스로 끝낸다(그만하기).
  void finish() => _finished = true;

  void _checkGameOver() {
    if (!hasAnyMove && shufflesLeft <= 0 && !canUseSkill) _finished = true;
  }

  /// 손패 [index]를 (ax, ay)에 놓는다. 놓을 수 없으면 null.
  LoungeBlockMoveResult? place(int index, int ax, int ay) {
    final phase = speed?.phase;
    if (_finished ||
        phase == LoungeBlockSpeedPhase.finished ||
        index < 0 ||
        index >= hand.length)
      return null;
    final piece = hand[index];
    if (!canPlace(piece, ax, ay)) return null;
    final turnColorCount =
        phase?.colors ?? LoungeBlockRules.spawnColorCount(score);
    final multiplier = phase?.multiplier ?? 1;
    for (var i = 0; i < piece.cells.length; i++) {
      final c = piece.cells[i];
      _board[ay + c.y][ax + c.x] = piece.colors[i];
      _lantern[ay + c.y][ax + c.x] = piece.lanterns[i];
    }
    hand[index] = _newPiece(colorCount: turnColorCount);
    turns += 1;

    final steps = _resolveChain(multiplier: multiplier);
    if (steps.isEmpty) combo = 0;
    // 점수로 색이 열리기 전, 이번 배치의 색 가짓수를 기준으로 한다.
    // 새 웨이브의 장애물을 만들기 전에 이번 배치의 삭제 결과를 판정한다.
    final cleanBonus =
        steps.isNotEmpty &&
            _board.every((row) => row.every((v) => v == LoungeBlockCell.empty))
        ? turnColorCount * 1000 * multiplier
        : 0;
    score += cleanBonus;
    final gained = steps.fold(cleanBonus, (a, s) => a + s.points);

    // 직접 놓아 깬 칸만 게이지를 채운다.
    final clearedNow = steps.fold(0, (a, s) => a + s.cleared.length);
    final before = skillCharge;
    skillCharge = math.min(
      _maxCharge,
      skillCharge +
          clearedNow *
              LoungeSkillRules.chargePerBlock *
              boosts.skillChargeRate *
              (combo >= 2 ? boosts.comboSkillChargeBoost : 1),
    );

    var spawned = const <LoungeBlockPos>[];
    var spawnedCodes = const <int>[];
    if (turns >= _nextSpawnTurn) {
      final (pos, codes) = _spawnObstacles(
        LoungeBlockRules.stonesForWave(wave),
        LoungeBlockRules.steelChanceForWave(wave),
      );
      spawned = pos;
      spawnedCodes = codes;
      wave += 1;
      _nextSpawnTurn = turns + currentInterval;
    }
    _checkGameOver();
    return LoungeBlockMoveResult(
      steps: steps,
      gained: gained,
      cleanBonus: cleanBonus,
      spawnedStones: spawned,
      spawnedCodes: spawnedCodes,
      gameOver: gameOver,
      chargeGained: skillCharge - before,
    );
  }

  (List<LoungeBlockPos>, List<int>) _spawnObstacles(
    int count,
    double steelChance,
  ) {
    final empties = <LoungeBlockPos>[
      for (var y = 0; y < n; y++)
        for (var x = 0; x < n; x++)
          if (_board[y][x] == LoungeBlockCell.empty) LoungeBlockPos(x, y),
    ]..shuffle(_random);
    final picked = empties.take(count).toList();
    final codes = <int>[];
    for (final p in picked) {
      final code = steelChance > 0 && _random.nextDouble() < steelChance
          ? LoungeBlockCell.steel
          : LoungeBlockCell.stone;
      _board[p.y][p.x] = code;
      _lantern[p.y][p.x] = false;
      codes.add(code);
    }
    return (picked, codes);
  }

  /// 같은 색 4칸 이상 덩어리를 모두 찾는다.
  List<List<LoungeBlockPos>> findGroups() {
    final seen = _emptyGrid(false);
    final groups = <List<LoungeBlockPos>>[];
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (seen[y][x]) continue;
        final color = _board[y][x];
        if (!LoungeBlockCell.isColor(color)) {
          seen[y][x] = true;
          continue;
        }
        final group = <LoungeBlockPos>[];
        final stack = [LoungeBlockPos(x, y)];
        seen[y][x] = true;
        while (stack.isNotEmpty) {
          final cur = stack.removeLast();
          group.add(cur);
          for (final d in _dirs4) {
            final nx = cur.x + d.x;
            final ny = cur.y + d.y;
            if (!_in(nx, ny) || seen[ny][nx]) continue;
            if (_board[ny][nx] != color) continue;
            seen[ny][nx] = true;
            stack.add(LoungeBlockPos(nx, ny));
          }
        }
        if (group.length >= LoungeBlockRules.minGroup) groups.add(group);
      }
    }
    return groups;
  }

  static const List<LoungeBlockPos> _dirs4 = [
    LoungeBlockPos(1, 0),
    LoungeBlockPos(-1, 0),
    LoungeBlockPos(0, 1),
    LoungeBlockPos(0, -1),
  ];

  List<LoungeBlockClearStep> _resolveChain({required int multiplier}) {
    final steps = <LoungeBlockClearStep>[];
    while (true) {
      final groups = findGroups();
      if (groups.isEmpty) break;
      final matched = <LoungeBlockPos>{for (final g in groups) ...g};
      final extra = <LoungeBlockPos>{};
      final hitObstacles = <LoungeBlockPos>{};
      // 등불: 주변 3×3을 함께 지운다(연쇄로 다른 등불이 걸리면 그것도 터진다).
      // 장애물은 지우지 않고 1피해만 준다.
      final lanternQueue = [
        for (final p in matched)
          if (_lantern[p.y][p.x]) p,
      ];
      final fired = <LoungeBlockPos>{};
      while (lanternQueue.isNotEmpty) {
        final c = lanternQueue.removeLast();
        if (!fired.add(c)) continue;
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final x = c.x + dx;
            final y = c.y + dy;
            if (!_in(x, y) || _board[y][x] == LoungeBlockCell.empty) continue;
            final p = LoungeBlockPos(x, y);
            if (matched.contains(p)) continue;
            if (LoungeBlockCell.isObstacle(_board[y][x])) {
              hitObstacles.add(p);
              continue;
            }
            if (extra.add(p) && _lantern[y][x]) lanternQueue.add(p);
          }
        }
      }
      // 장애물: 깨진 칸 바로 옆 장애물은 1피해(한 단계에 한 번).
      for (final p in [...matched, ...extra]) {
        for (final d in _dirs4) {
          final x = p.x + d.x;
          final y = p.y + d.y;
          if (_in(x, y) && LoungeBlockCell.isObstacle(_board[y][x])) {
            hitObstacles.add(LoungeBlockPos(x, y));
          }
        }
      }
      final cracked = <LoungeBlockPos>[];
      for (final p in hitObstacles) {
        if (_board[p.y][p.x] == LoungeBlockCell.steel) {
          cracked.add(p);
        } else {
          extra.add(p);
        }
      }

      combo += 1;
      maxCombo = math.max(maxCombo, combo);
      final main = matched.length;
      final rate =
          1 +
          LoungeBlockRules.sameTurnRate(main) +
          LoungeBlockRules.comboRate(combo, boost: boosts.comboBoost);
      final points =
          ((main * LoungeBlockRules.pointsPerBlock * rate).round() +
              extra.length * LoungeBlockRules.pointsPerBonusBlock +
              cracked.length * LoungeBlockRules.pointsPerCrack) *
          multiplier;
      score += points;

      final cleared = [...matched, ...extra];
      final colors = [for (final p in cleared) _board[p.y][p.x]];
      for (final p in cleared) {
        _board[p.y][p.x] = LoungeBlockCell.empty;
        _lantern[p.y][p.x] = false;
      }
      for (final p in cracked) {
        _board[p.y][p.x] = LoungeBlockCell.crackedSteel;
      }
      blocksCleared += cleared.length;
      steps.add(
        LoungeBlockClearStep(
          combo: combo,
          cleared: cleared,
          colors: colors,
          points: points,
          cracked: cracked,
        ),
      );
    }
    return steps;
  }

  // ---------- 스킬 ----------

  /// 노랑·변환 스킬이 쓸 색. 고른 칸이 색이면 그 색, 아니면 보드에 가장 많은 색.
  int _skillColorFor(LoungeBlockPos? t) {
    if (t != null &&
        _in(t.x, t.y) &&
        LoungeBlockCell.isColor(_board[t.y][t.x])) {
      return _board[t.y][t.x];
    }
    final counts = List<int>.filled(LoungeBlockRules.colorCount + 1, 0);
    for (final r in _board) {
      for (final v in r) {
        if (LoungeBlockCell.isColor(v)) counts[v]++;
      }
    }
    var best = 1;
    for (var c = 2; c <= LoungeBlockRules.colorCount; c++) {
      if (counts[c] > counts[best]) best = c;
    }
    return best;
  }

  /// 번개 전용 난수. 다른 손패·장애물 난수를 소비하지 않는다.
  int? lightningSeed;
  int lightningCasts = 0;

  /// 장전한 스킬이 닿을 칸 미리보기(보드는 바꾸지 않는다). 주황은 무작위라 빈 목록.
  List<LoungeBlockPos> previewSkill(
    LoungeSkillKind kind, {
    required int level,
    required int stage,
    required LoungeBlockPos target,
    LoungeSkillDir? dir,
  }) {
    if (!_in(target.x, target.y) || stage < 1) return const [];
    switch (kind) {
      case LoungeSkillKind.orange:
        return const [];
      case LoungeSkillKind.yellow:
        return LoungeSkillRules.yellowPath(
          _board,
          target,
          LoungeSkillRules.yellowStrikes(level, stage),
        );
      default:
        return loungeSkillGeometry(
          kind,
          target: target,
          level: level,
          stage: stage,
          dir: dir,
        );
    }
  }

  /// 스킬을 쓴다. 게이지가 1단계 미만이거나, 칸이 필요한데 없거나, 판이 끝났으면 null.
  ///
  /// 지금 도달한 단계(1~3)를 모두 소비하고, 단계가 높을수록 범위·위력이 커진다.
  /// 스킬로 깬 칸은 게이지를 채우지 않는다.
  LoungeSkillResult? castSkill(
    LoungeSkillKind kind, {
    int level = 1,
    LoungeBlockPos? target,
    LoungeSkillDir? dir,
    // PvP resolves converted groups with its own combo/attack rules.
    bool resolveConversions = true,
  }) {
    final phase = speed?.phase;
    if (_finished ||
        phase == LoungeBlockSpeedPhase.finished ||
        !boosts.skillsEnabled)
      return null;
    final multiplier = phase?.multiplier ?? 1;
    final stage = skillStage;
    if (stage < 1) return null;
    final lv = level.clamp(1, LoungeSkillRules.maxLevel);
    final needsTarget = kind.targeting != LoungeSkillTargeting.instant;
    if (needsTarget && (target == null || !_in(target.x, target.y)))
      return null;
    final tgt = target ?? const LoungeBlockPos(0, 0);
    final d = kind == LoungeSkillKind.blackHole
        ? (dir ?? LoungeSkillDir.up)
        : null;

    skillCharge -= stage * LoungeSkillRules.stageSize;
    if (skillCharge < 0) skillCharge = 0;

    final dmg = LoungeSkillRules.obstacleDamage(lv, stage);
    final destroyed = <LoungeBlockPos>[];
    final destroyedCodes = <int>[];
    final cracked = <LoungeBlockPos>[];
    final converted = <LoungeBlockPos>[];
    final sparks = <LoungeBlockPos>[];
    final chainArms = <int>[];
    var area = <LoungeBlockPos>[];
    var convertColor = 0;
    var bonus = 0;

    void hit(LoungeBlockPos p, int damage) {
      if (!_in(p.x, p.y)) return;
      final v = _board[p.y][p.x];
      if (v == LoungeBlockCell.empty) return;
      if (destroyed.contains(p)) return;
      if (v == LoungeBlockCell.steel && damage < 2) {
        if (!cracked.contains(p)) cracked.add(p);
        return;
      }
      cracked.remove(p);
      destroyed.add(p);
      destroyedCodes.add(v);
    }

    switch (kind) {
      case LoungeSkillKind.red:
      case LoungeSkillKind.blue:
      case LoungeSkillKind.blackHole:
        area = loungeSkillGeometry(
          kind,
          target: tgt,
          level: lv,
          stage: stage,
          dir: d,
        );
        for (final p in area) {
          hit(p, dmg);
        }
      case LoungeSkillKind.yellow:
        final path = previewSkill(kind, level: lv, stage: stage, target: tgt).toList();
        var base = lightningSeed ?? 0;
        if (lightningSeed == null) {
          // 개인 모드: 현재 판 상태에서 씨앗을 만든다. 공용 난수는 쓰지 않는다.
          base = (1729 + turns * 31 + score * 17 + blocksCleared * 13) % 2147483646;
          for (final row in _board) {
            for (final v in row) {
              base = (base * 31 + v) % 2147483646;
            }
          }
        }
        var rng = (LoungeSkillRules.yellowSeedNormalize(base) + lightningCasts * 7919) %
                (LoungeSkillRules.yellowRngModulus - 1) +
            1;
        lightningCasts++;
        final virtual = <LoungeBlockPos, int>{};
        final hitArea = <LoungeBlockPos>{};
        var extra = 0;
        for (var i = 0; i < path.length; i++) {
          final c = path[i];
          rng = LoungeSkillRules.yellowNextSeed(rng);
          final arm = LoungeSkillRules.yellowArmForRoll(lv, stage, rng % 100);
          sparks.add(c);
          chainArms.add(arm);
          for (final p in LoungeSkillRules.yellowImpactCells(c, arm)) {
            hitArea.add(p);
            final v = virtual[p] ?? _board[p.y][p.x];
            if (v == LoungeBlockCell.empty) continue;
            if (v == LoungeBlockCell.steel && LoungeSkillRules.yellowMetalDamage(lv) < 2) {
              virtual[p] = LoungeBlockCell.crackedSteel;
            } else {
              virtual[p] = LoungeBlockCell.empty;
            }
          }
          if (arm == 2 && extra < LoungeSkillRules.yellowExtraBounces(lv)) {
            final extended = LoungeSkillRules.yellowPath(_board, tgt, path.length + 1, path);
            if (extended.length > path.length) {
              path.add(extended.last);
              extra++;
            }
          }
        }
        area = hitArea.toList();
        for (final p in area) {
          final original = _board[p.y][p.x];
          final after = virtual[p] ?? original;
          if (after == original) continue;
          if (after == LoungeBlockCell.empty) {
            destroyed.add(p);
            destroyedCodes.add(original);
          } else {
            cracked.add(p);
          }
        }
      case LoungeSkillKind.green:
        convertColor = _skillColorFor(tgt);
        area = loungeSkillGeometry(kind, target: tgt, level: lv, stage: stage);
        for (final p in area) {
          final v = _board[p.y][p.x];
          final canTurn =
              LoungeBlockCell.isColor(v) ||
              (lv >= 5 && v == LoungeBlockCell.stone);
          if (canTurn && v != convertColor) {
            _board[p.y][p.x] = convertColor;
            converted.add(p);
          }
        }
      case LoungeSkillKind.pink:
        convertColor = _skillColorFor(tgt);
        area = loungeSkillGeometry(kind, target: tgt, level: lv, stage: stage);
        for (final p in area) {
          final v = _board[p.y][p.x];
          if (LoungeBlockCell.isColor(v)) {
            if (v != convertColor) {
              _board[p.y][p.x] = convertColor;
              converted.add(p);
            }
          } else if (LoungeBlockCell.isObstacle(v)) {
            hit(p, dmg);
          }
        }
      case LoungeSkillKind.orange:
        final occupied = <LoungeBlockPos>[
          for (var y = 0; y < n; y++)
            for (var x = 0; x < n; x++)
              if (_board[y][x] != LoungeBlockCell.empty) LoungeBlockPos(x, y),
        ]..shuffle(_random);
        // 장애물을 조금 더 노린다(앞쪽으로).
        occupied.sort((a, b) {
          final oa = LoungeBlockCell.isObstacle(_board[a.y][a.x]) ? 0 : 1;
          final ob = LoungeBlockCell.isObstacle(_board[b.y][b.x]) ? 0 : 1;
          return oa - ob;
        });
        final count = LoungeSkillRules.orangeSparks(lv, stage);
        final cross = LoungeSkillRules.orangeCross(lv, stage);
        final hitArea = <LoungeBlockPos>{};
        for (final c in occupied.take(count)) {
          sparks.add(c);
          hitArea.add(c);
          if (cross) {
            for (final dd in _dirs4) {
              final p = LoungeBlockPos(c.x + dd.x, c.y + dd.y);
              if (_in(p.x, p.y)) hitArea.add(p);
            }
          }
        }
        area = hitArea.toList();
        for (final p in area) {
          hit(p, dmg);
        }
      case LoungeSkillKind.whiteHole:
        area = loungeSkillGeometry(kind, target: tgt, level: lv, stage: stage);
        final per = LoungeSkillRules.whiteHoleBonus(lv);
        for (final p in area) {
          final v = _board[p.y][p.x];
          if (LoungeBlockCell.isObstacle(v)) {
            hit(p, 2); // 정화: 강철도 한 번에.
          } else if (LoungeBlockCell.isColor(v)) {
            bonus += per;
          }
        }
        // 중심 칸은 정화의 빛으로 함께 사라진다.
        if (LoungeBlockCell.isColor(_board[tgt.y][tgt.x])) {
          hit(tgt, 2);
          bonus -= per;
        }
    }

    final rate = LoungeSkillRules.stageRate(stage);
    var raw = 0;
    for (final v in destroyedCodes) {
      raw += LoungeBlockCell.isObstacle(v)
          ? LoungeBlockRules.skillPointsPerObstacle
          : LoungeBlockRules.skillPointsPerBlock;
    }
    raw += cracked.length * LoungeBlockRules.skillPointsPerCrack;
    final skillPoints = (raw * rate).round() * multiplier;
    final bonusPoints = (bonus * rate).round() * multiplier;

    for (final p in destroyed) {
      _board[p.y][p.x] = LoungeBlockCell.empty;
      _lantern[p.y][p.x] = false;
    }
    for (final p in cracked) {
      _board[p.y][p.x] = LoungeBlockCell.crackedSteel;
    }
    blocksCleared += destroyed.length;
    score += skillPoints + bonusPoints;

    // 색이 바뀌면 이어서 깨질 수 있다(콤보는 오르지만 게이지는 채우지 않는다).
    final chain = converted.isEmpty || !resolveConversions
        ? const <LoungeBlockClearStep>[]
        : _resolveChain(multiplier: multiplier);
    final chainPoints = chain.fold(0, (a, s) => a + s.points);

    _checkGameOver();
    return LoungeSkillResult(
      kind: kind,
      level: lv,
      stage: stage,
      target: target,
      dir: d,
      area: area,
      destroyed: destroyed,
      destroyedCodes: destroyedCodes,
      cracked: cracked,
      converted: converted,
      convertColor: convertColor,
      sparkCenters: sparks,
      chainArms: chainArms,
      chain: chain,
      skillPoints: skillPoints,
      bonusPoints: bonusPoints,
      gained: skillPoints + bonusPoints + chainPoints,
      gameOver: gameOver,
    );
  }

  // ---------- 힌트 ----------

  /// 지금 가장 많이 깰 수 있는 자리를 알려 준다(횟수 차감). 깰 곳이 없으면
  /// 놓을 수 있는 아무 자리라도 알려 준다. 둘 다 없으면 null(횟수 그대로).
  LoungeBlockHint? useHint() {
    if (hintsLeft <= 0 || gameOver) return null;
    final h = bestMove();
    if (h == null) return null;
    hintsLeft -= 1;
    return h;
  }

  LoungeBlockHint? bestMove() {
    LoungeBlockHint? best;
    for (var i = 0; i < hand.length; i++) {
      var p = hand[i];
      final seen = <String>{};
      for (var r = 0; r < 4; r++) {
        if (seen.add(p.signature)) {
          for (var y = 0; y < n; y++) {
            for (var x = 0; x < n; x++) {
              if (!canPlace(p, x, y)) continue;
              final clear = _simulateClear(p, x, y);
              if (best == null || clear > best.expectedClear) {
                best = LoungeBlockHint(
                  handIndex: i,
                  rotations: r,
                  x: x,
                  y: y,
                  expectedClear: clear,
                );
              }
            }
          }
        }
        p = p.rotated();
      }
    }
    return best;
  }

  /// 놓았을 때 첫 단계에서 깨지는 같은 색 칸 수(보드는 바꾸지 않는다).
  int _simulateClear(LoungeBlockPiece p, int ax, int ay) {
    final saved = boardSnapshot;
    for (var i = 0; i < p.cells.length; i++) {
      _board[ay + p.cells[i].y][ax + p.cells[i].x] = p.colors[i];
    }
    final count = findGroups().fold(0, (a, g) => a + g.length);
    _board = saved;
    return count;
  }
}
