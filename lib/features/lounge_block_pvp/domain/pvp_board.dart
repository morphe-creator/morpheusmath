/// 대전모드 한 선수의 보드. 블록게임(무한 모드)과 같은 8×8 · 손패 3개 · 같은 색 4칸 깨기 규칙에
/// 대전 전용 규칙(고정 색 수, 함정 예고 바, 콤보 종료 시 공격·상쇄·투하)을 더했다.
///
/// 무한 모드의 시간 경과 장애물(웨이브)과 스킬은 쓰지 않는다. 장애물은 오직 상대가 보낸 함정뿐이다.
library;

import 'dart:math' as math;

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';

/// 예고 바에 쌓인 함정 묶음 하나(서버에서 받은 패킷 하나와 같다).
class PvpIncomingTrap {
  PvpIncomingTrap({required this.packetId, required List<int> tiles, this.combo = 0}) : tiles = [...tiles];

  final String packetId;
  final List<int> tiles;
  final int combo;

  int get count => tiles.length;
}

/// 한 번 놓은 결과.
class PvpMoveResult {
  const PvpMoveResult({
    required this.steps,
    required this.gained,
    required this.comboEnded,
    required this.endedCombo,
    this.attack = 0,
    this.offset = 0,
    this.outgoing = const [],
    this.dropped = const [],
    this.droppedCodes = const [],
    this.ko = false,
  });

  final List<LoungeBlockClearStep> steps;
  final int gained;

  /// 이번 배치로 콤보(연속기)가 끊겼는지. 공격은 이때만 나간다.
  final bool comboEnded;

  /// 끊긴 콤보 수(끊기지 않았으면 0).
  final int endedCombo;

  /// 끊긴 콤보의 공격량(상쇄 전).
  final int attack;

  /// 내 예고 바에서 상쇄한 함정 수.
  final int offset;

  /// 상대에게 보낼 함정 타일 목록(상쇄 뒤 남은 양).
  final List<int> outgoing;

  /// 내 보드에 실제로 떨어진 함정 칸과 종류.
  final List<LoungeBlockPos> dropped;
  final List<int> droppedCodes;

  final bool ko;

  bool get cleared => steps.isNotEmpty;
}

class LoungePvpBoard {
  LoungePvpBoard({required this.colorCount, this.stats = const PvpPlayerStats(), math.Random? random})
    : _random = random ?? math.Random() {
    _board = _grid(0);
    _lantern = _grid(false);
    shufflesLeft = stats.shuffles;
    hand = [for (var i = 0; i < PvpRules.handSize; i++) newPiece()];
  }

  /// 테스트·미리보기용: 보드와 손패를 직접 정한다.
  LoungePvpBoard.fromState({
    required this.colorCount,
    required List<List<int>> board,
    required List<LoungeBlockPiece> hand,
    this.stats = const PvpPlayerStats(),
    math.Random? random,
    this.combo = 0,
    this.score = 0,
  }) : _random = random ?? math.Random(1) {
    _board = [
      for (final r in board) [...r],
    ];
    _lantern = _grid(false);
    shufflesLeft = stats.shuffles;
    this.hand = [...hand];
    maxCombo = combo;
    if (combo > 0) chainAttack = stats.attackFor(combo);
  }

  static const int n = PvpRules.boardSize;

  final int colorCount;
  final PvpPlayerStats stats;
  final math.Random _random;

  late List<List<int>> _board;
  late List<List<bool>> _lantern;
  late List<LoungeBlockPiece> hand;
  late int shufflesLeft;

  int score = 0;

  /// 지금 이어지고 있는 콤보(연쇄 단계마다 +1, 깨지 못한 배치에서 끊긴다).
  int combo = 0;
  int maxCombo = 0;

  /// 지금 콤보가 끊기면 나갈 공격량(상쇄 전).
  int chainAttack = 0;

  int placements = 0;
  int blocksCleared = 0;
  int trapsSent = 0;
  int trapsReceived = 0;
  int trapsOffset = 0;
  int trapsDropped = 0;
  bool ko = false;

  /// 함정 예고 바(먼저 온 것이 앞).
  final List<PvpIncomingTrap> incoming = [];
  final Set<String> _seenPackets = {};

  int get pendingTraps => incoming.fold(0, (a, t) => a + t.count);

  /// 예고 바에 쌓인 함정 타일을 순서대로 펼친 목록.
  List<int> get pendingTiles => [for (final t in incoming) ...t.tiles];

  int cellAt(int x, int y) => _board[y][x];
  bool lanternAt(int x, int y) => _lantern[y][x];
  List<List<int>> get boardSnapshot => [
    for (final r in _board) [...r],
  ];

  int get emptyCells => _board.fold(0, (a, r) => a + r.where((v) => v == 0).length);

  static List<List<T>> _grid<T>(T v) => List.generate(n, (_) => List<T>.filled(n, v));

  bool _in(int x, int y) => x >= 0 && y >= 0 && x < n && y < n;

  /// 새 손패 한 개. 색은 1..[colorCount]에서 고르게 나온다.
  LoungeBlockPiece newPiece() {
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
    var piece = LoungeBlockPiece(
      cells: shape,
      colors: [for (var i = 0; i < shape.length; i++) 1 + _random.nextInt(colorCount)],
      lanterns: [for (var i = 0; i < shape.length; i++) _random.nextDouble() < stats.lanternChance],
    );
    final turns = _random.nextInt(4);
    for (var i = 0; i < turns; i++) {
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

  bool _fitsAnywhere(LoungeBlockPiece piece) {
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

  bool get hasAnyMove => hand.any(_fitsAnywhere);

  void rotateHand(int index) {
    if (ko || index < 0 || index >= hand.length) return;
    hand[index] = hand[index].rotated();
  }

  /// 손패를 새로 뽑는다(횟수 차감).
  bool shuffleHand() {
    if (ko || shufflesLeft <= 0) return false;
    shufflesLeft -= 1;
    hand = [for (var i = 0; i < PvpRules.handSize; i++) newPiece()];
    _checkKo();
    return true;
  }

  void _checkKo() {
    if (!hasAnyMove && shufflesLeft <= 0) ko = true;
  }

  /// 서버에서 받은 함정 패킷을 예고 바에 쌓는다(같은 패킷은 한 번만).
  bool receive(PvpIncomingTrap trap) {
    if (ko || trap.count == 0 || !_seenPackets.add(trap.packetId)) return false;
    incoming.add(trap);
    trapsReceived += trap.count;
    return true;
  }

  /// 예고 바 앞에서부터 [amount]개를 지운다(상쇄). 지운 개수를 돌려준다.
  int _offset(int amount) {
    var left = amount;
    while (left > 0 && incoming.isNotEmpty) {
      final head = incoming.first;
      final take = math.min(left, head.tiles.length);
      head.tiles.removeRange(0, take);
      left -= take;
      if (head.tiles.isEmpty) incoming.removeAt(0);
    }
    final done = amount - left;
    trapsOffset += done;
    return done;
  }

  /// 예고 바 앞에서부터 최대 [PvpPlayerStats.dropCap]개를 보드 빈칸에 떨어뜨린다.
  /// 빈칸이 모자라 다 떨어뜨리지 못하면 KO.
  (List<LoungeBlockPos>, List<int>) _drop() {
    final tiles = <int>[];
    while (tiles.length < stats.dropCap && incoming.isNotEmpty) {
      final head = incoming.first;
      tiles.add(head.tiles.removeAt(0));
      if (head.tiles.isEmpty) incoming.removeAt(0);
    }
    if (tiles.isEmpty) return (const [], const []);
    final empties = <LoungeBlockPos>[
      for (var y = 0; y < n; y++)
        for (var x = 0; x < n; x++)
          if (_board[y][x] == LoungeBlockCell.empty) LoungeBlockPos(x, y),
    ]..shuffle(_random);
    // 위쪽 줄부터 차오르도록(떨어지는 느낌) 같은 줄 안에서만 섞인 순서를 유지한다.
    empties.sort((a, b) => a.y.compareTo(b.y));
    final picked = <LoungeBlockPos>[];
    final codes = <int>[];
    for (var i = 0; i < tiles.length; i++) {
      if (i >= empties.length) {
        ko = true;
        break;
      }
      final p = empties[i];
      _board[p.y][p.x] = tiles[i];
      _lantern[p.y][p.x] = false;
      picked.add(p);
      codes.add(tiles[i]);
    }
    trapsDropped += picked.length;
    return (picked, codes);
  }

  /// 손패 [index]를 (ax, ay)에 놓는다. 놓을 수 없으면 null.
  PvpMoveResult? place(int index, int ax, int ay) {
    if (ko || index < 0 || index >= hand.length) return null;
    final piece = hand[index];
    if (!canPlace(piece, ax, ay)) return null;
    for (var i = 0; i < piece.cells.length; i++) {
      final c = piece.cells[i];
      _board[ay + c.y][ax + c.x] = piece.colors[i];
      _lantern[ay + c.y][ax + c.x] = piece.lanterns[i];
    }
    hand[index] = newPiece();
    placements += 1;

    final steps = _resolveChain();
    final gained = steps.fold(0, (a, s) => a + s.points);
    if (steps.isNotEmpty) {
      // 콤보가 이어지는 중: 공격 게이지만 쌓인다. 예고 바의 함정은 떨어지지 않는다.
      chainAttack = stats.attackFor(combo);
      _checkKo();
      return PvpMoveResult(steps: steps, gained: gained, comboEnded: false, endedCombo: 0, ko: ko);
    }

    // 깨지 못한 배치: 콤보가 있었다면 여기서 끊기고 공격이 나간다.
    final endedCombo = combo;
    final attack = endedCombo > 0 ? chainAttack : 0;
    var offset = 0;
    var outgoing = const <int>[];
    if (attack > 0) {
      offset = _offset(attack);
      final rest = attack - offset;
      if (rest > 0) {
        outgoing = PvpRules.trapTiles(math.min(PvpRules.maxSend + 2, rest));
        trapsSent += outgoing.length;
      }
    }
    combo = 0;
    chainAttack = 0;
    final (dropped, codes) = _drop();
    if (!ko) _checkKo();
    return PvpMoveResult(
      steps: const [],
      gained: 0,
      comboEnded: endedCombo > 0,
      endedCombo: endedCombo,
      attack: attack,
      offset: offset,
      outgoing: outgoing,
      dropped: dropped,
      droppedCodes: codes,
      ko: ko,
    );
  }

  /// 같은 색 4칸 이상 덩어리.
  List<List<LoungeBlockPos>> findGroups([List<List<int>>? grid]) {
    final g = grid ?? _board;
    final seen = _grid(false);
    final groups = <List<LoungeBlockPos>>[];
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (seen[y][x]) continue;
        final color = g[y][x];
        seen[y][x] = true;
        if (!LoungeBlockCell.isColor(color)) continue;
        final group = <LoungeBlockPos>[];
        final stack = [LoungeBlockPos(x, y)];
        while (stack.isNotEmpty) {
          final cur = stack.removeLast();
          group.add(cur);
          for (final d in _dirs4) {
            final nx = cur.x + d.x;
            final ny = cur.y + d.y;
            if (!_in(nx, ny) || seen[ny][nx] || g[ny][nx] != color) continue;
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

  List<LoungeBlockClearStep> _resolveChain() {
    final steps = <LoungeBlockClearStep>[];
    while (true) {
      final groups = findGroups();
      if (groups.isEmpty) break;
      final matched = <LoungeBlockPos>{for (final g in groups) ...g};
      final extra = <LoungeBlockPos>{};
      final hit = <LoungeBlockPos>{};
      final lanterns = [
        for (final p in matched)
          if (_lantern[p.y][p.x]) p,
      ];
      final fired = <LoungeBlockPos>{};
      while (lanterns.isNotEmpty) {
        final c = lanterns.removeLast();
        if (!fired.add(c)) continue;
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final x = c.x + dx;
            final y = c.y + dy;
            if (!_in(x, y) || _board[y][x] == LoungeBlockCell.empty) continue;
            final p = LoungeBlockPos(x, y);
            if (matched.contains(p)) continue;
            if (LoungeBlockCell.isObstacle(_board[y][x])) {
              hit.add(p);
              continue;
            }
            if (extra.add(p) && _lantern[y][x]) lanterns.add(p);
          }
        }
      }
      // 깨진 칸 바로 옆 함정(벽돌·금속)은 1피해: 벽돌은 부서지고 금속은 금이 간다.
      for (final p in [...matched, ...extra]) {
        for (final d in _dirs4) {
          final x = p.x + d.x;
          final y = p.y + d.y;
          if (_in(x, y) && LoungeBlockCell.isObstacle(_board[y][x])) {
            hit.add(LoungeBlockPos(x, y));
          }
        }
      }
      final cracked = <LoungeBlockPos>[];
      for (final p in hit) {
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
          1 + LoungeBlockRules.sameTurnRate(main) + LoungeBlockRules.comboRate(combo, boost: stats.scoreComboBoost);
      final points =
          (main * LoungeBlockRules.pointsPerBlock * rate).round() +
          extra.length * LoungeBlockRules.pointsPerBonusBlock +
          cracked.length * LoungeBlockRules.pointsPerCrack;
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
      steps.add(LoungeBlockClearStep(combo: combo, cleared: cleared, colors: colors, points: points, cracked: cracked));
    }
    return steps;
  }

  /// AI·힌트용: (ax, ay)에 놓았을 때 바로 깨지는 칸 수와 같은 색 이웃 수(보드는 바꾸지 않는다).
  (int cleared, int adjacency) evaluate(LoungeBlockPiece piece, int ax, int ay) {
    final g = boardSnapshot;
    for (var i = 0; i < piece.cells.length; i++) {
      final c = piece.cells[i];
      g[ay + c.y][ax + c.x] = piece.colors[i];
    }
    final cleared = findGroups(g).fold(0, (a, grp) => a + grp.length);
    var adj = 0;
    for (var i = 0; i < piece.cells.length; i++) {
      final c = piece.cells[i];
      for (final d in _dirs4) {
        final x = ax + c.x + d.x;
        final y = ay + c.y + d.y;
        if (_in(x, y) && g[y][x] == piece.colors[i]) adj++;
      }
    }
    return (cleared, adj);
  }
}
