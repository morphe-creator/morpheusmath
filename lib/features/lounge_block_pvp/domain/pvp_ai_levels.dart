/// 「호롱이와 대결」 10단계(Lv.1~10). 레벨별 배치 속도·정확도·수 읽기와 최초 클리어 보상.
///
/// - Lv.8 = 기존 AI 연습과 똑같은 기준(1.5초에 한 수, skill 0.7, 기존 평가식 그대로).
/// - Lv.1~7: 더 느리고 실수가 있다(무작위 실수 / 상위 후보 중 고르기).
/// - Lv.9: 보강 평가(콤보 이어가기 가중치 + 보드 흩어짐·외톨이 빈칸 억제).
/// - Lv.10: Lv.9 평가 + 다음 손패 1수 앞 읽기 + 받은 함정이 있으면 상쇄용 연쇄 우선.
///   수 읽기는 보드 복사본(격자)에서만 계산하고 실제 보드·등불·손패는 건드리지 않는다.
library;

import 'dart:math' as math;

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_match.dart';

/// 최초 클리어 보상 재화.
enum PvpHorongRewardKind {
  /// 별빛 파편(강화용).
  shard('별빛 파편'),

  /// 호롱의 구슬(입장용).
  orb('호롱의 구슬');

  const PvpHorongRewardKind(this.label);
  final String label;
}

/// 후보 고르기 방식.
enum PvpHorongPick {
  /// 기존 AI 식 그대로(무작위 흔들림 포함 최고점).
  classic,

  /// 점수 순 상위 후보 중에서 고른다([PvpHorongLevel.pickWeights]).
  topCandidates,

  /// 보강 평가로 최고점(Lv.9).
  enhanced,

  /// 보강 평가 + 다음 손패 1수 앞 읽기(Lv.10).
  lookahead,
}

class PvpHorongLevel {
  const PvpHorongLevel({
    required this.level,
    required this.name,
    required this.intervalMs,
    required this.skill,
    required this.intro,
    required this.rewardKind,
    required this.rewardAmount,
    this.pick = PvpHorongPick.classic,
    this.blunderChance = 0,
    this.pickWeights = const [1],
  });

  /// 1~10.
  final int level;

  /// 「아기 호롱」 같은 단계 이름.
  final String name;

  /// 한 수 두는 간격(ms). 대전 화면 틱(250ms)의 배수.
  final int intervalMs;

  /// 기존 평가식의 skill(0..1).
  final double skill;

  /// 한 줄 소개.
  final String intro;

  final PvpHorongRewardKind rewardKind;
  final int rewardAmount;

  final PvpHorongPick pick;

  /// 아무 합법 자리에나 두는 실수 확률(0..1).
  final double blunderChance;

  /// [PvpHorongPick.topCandidates]: 1등·2등·3등… 후보를 고를 비중.
  final List<double> pickWeights;

  Duration get interval => Duration(milliseconds: intervalMs);

  /// 대전 화면·결과 화면에 쓰는 상대 이름.
  String get displayName => '호롱 Lv.$level';

  /// 「Lv.3 초보 호롱」.
  String get title => 'Lv.$level $name';

  /// 「별빛 파편 4개」.
  String get rewardLabel => '${rewardKind.label} $rewardAmount개';

  bool get isMax => level >= pvpHorongMaxLevel;
}

const int pvpHorongMaxLevel = 10;

/// Lv.1~10 표. Lv.8은 기존 AI(1500ms · skill 0.7)와 같다.
const List<PvpHorongLevel> pvpHorongLevels = [
  PvpHorongLevel(
    level: 1,
    name: '아기 호롱',
    intervalMs: 3500,
    skill: 0.15,
    blunderChance: 0.25,
    intro: '느긋하게 두고 자주 엉뚱한 곳에 놓아요. 첫 도전 상대!',
    rewardKind: PvpHorongRewardKind.shard,
    rewardAmount: 2,
  ),
  PvpHorongLevel(
    level: 2,
    name: '꾸벅 호롱',
    intervalMs: 3000,
    skill: 0.25,
    blunderChance: 0.18,
    intro: '졸면서 둬요. 깨질 자리도 가끔 놓쳐요.',
    rewardKind: PvpHorongRewardKind.shard,
    rewardAmount: 3,
  ),
  PvpHorongLevel(
    level: 3,
    name: '초보 호롱',
    intervalMs: 2750,
    skill: 0.35,
    blunderChance: 0.12,
    intro: '같은 색끼리 붙이는 법을 막 배웠어요.',
    rewardKind: PvpHorongRewardKind.shard,
    rewardAmount: 4,
  ),
  PvpHorongLevel(
    level: 4,
    name: '호기심 호롱',
    intervalMs: 2500,
    skill: 0.45,
    pick: PvpHorongPick.topCandidates,
    pickWeights: [1, 1, 1],
    intro: '좋아 보이는 자리 셋 중 아무 데나 골라요.',
    rewardKind: PvpHorongRewardKind.shard,
    rewardAmount: 5,
  ),
  PvpHorongLevel(
    level: 5,
    name: '연습생 호롱',
    intervalMs: 2250,
    skill: 0.5,
    pick: PvpHorongPick.topCandidates,
    pickWeights: [0.5, 0.3, 0.2],
    intro: '좋은 자리 두세 곳 중에서 꽤 잘 골라요.',
    rewardKind: PvpHorongRewardKind.shard,
    rewardAmount: 6,
  ),
  PvpHorongLevel(
    level: 6,
    name: '성실한 호롱',
    intervalMs: 2000,
    skill: 0.55,
    pick: PvpHorongPick.topCandidates,
    pickWeights: [0.75, 0.25],
    intro: '거의 최선을 두지만 가끔 차선을 골라요.',
    rewardKind: PvpHorongRewardKind.shard,
    rewardAmount: 8,
  ),
  PvpHorongLevel(
    level: 7,
    name: '똑똑한 호롱',
    intervalMs: 1750,
    skill: 0.6,
    pick: PvpHorongPick.topCandidates,
    pickWeights: [0.92, 0.08],
    intro: '깨지는 자리를 놓치지 않아요. 실수가 드물어요.',
    rewardKind: PvpHorongRewardKind.shard,
    rewardAmount: 10,
  ),
  PvpHorongLevel(
    level: 8,
    name: '호롱 도전자',
    intervalMs: 1500,
    skill: 0.7,
    intro: '지금까지의 호롱 AI와 같은 실력이에요.',
    rewardKind: PvpHorongRewardKind.orb,
    rewardAmount: 1,
  ),
  PvpHorongLevel(
    level: 9,
    name: '호롱 고수',
    intervalMs: 1100,
    skill: 0.9,
    pick: PvpHorongPick.enhanced,
    intro: '콤보를 이어 가고 보드를 깔끔하게 정리해요.',
    rewardKind: PvpHorongRewardKind.orb,
    rewardAmount: 2,
  ),
  PvpHorongLevel(
    level: 10,
    name: '호롱 달인',
    intervalMs: 800,
    skill: 1.0,
    pick: PvpHorongPick.lookahead,
    intro: '다음 수까지 읽고, 받은 함정은 연쇄로 먼저 막아요.',
    rewardKind: PvpHorongRewardKind.orb,
    rewardAmount: 3,
  ),
];

/// [level](1~10)의 정의. 범위 밖이면 가장 가까운 단계.
PvpHorongLevel pvpHorongLevel(int level) =>
    pvpHorongLevels[(level.clamp(1, pvpHorongMaxLevel)) - 1];

typedef PvpAiMove = (int hand, int rot, int x, int y);

/// 레벨에 맞춰 둘 자리를 고른다. 둘 곳이 없으면 null.
PvpAiMove? pvpHorongChooseMove(LoungePvpBoard board, math.Random random, PvpHorongLevel level) {
  if (level.blunderChance > 0 && random.nextDouble() < level.blunderChance) {
    final legal = _legalMoves(board);
    if (legal.isEmpty) return null;
    return legal[random.nextInt(legal.length)];
  }
  switch (level.pick) {
    case PvpHorongPick.classic:
      return pvpAiChooseMove(board, random, skill: level.skill);
    case PvpHorongPick.topCandidates:
      return _pickTop(board, random, level);
    case PvpHorongPick.enhanced:
      return _pickEnhanced(board, lookahead: false);
    case PvpHorongPick.lookahead:
      return _pickEnhanced(board, lookahead: true);
  }
}

// ---------------- 내부 계산 ----------------

List<PvpAiMove> _legalMoves(LoungePvpBoard board) {
  final out = <PvpAiMove>[];
  for (var h = 0; h < board.hand.length; h++) {
    var piece = board.hand[h];
    for (var r = 0; r < 4; r++) {
      for (var y = 0; y < LoungePvpBoard.n; y++) {
        for (var x = 0; x < LoungePvpBoard.n; x++) {
          if (board.canPlace(piece, x, y)) out.add((h, r, x, y));
        }
      }
      piece = piece.rotated();
    }
  }
  return out;
}

/// 기존 평가식의 흔들림 없는 부분으로 줄 세운 뒤 상위 후보 중 비중대로 고른다.
PvpAiMove? _pickTop(LoungePvpBoard board, math.Random random, PvpHorongLevel level) {
  final scored = <(PvpAiMove, double)>[];
  for (var h = 0; h < board.hand.length; h++) {
    var piece = board.hand[h];
    for (var r = 0; r < 4; r++) {
      for (var y = 0; y < LoungePvpBoard.n; y++) {
        for (var x = 0; x < LoungePvpBoard.n; x++) {
          if (!board.canPlace(piece, x, y)) continue;
          final (cleared, adj) = board.evaluate(piece, x, y);
          final s = cleared * 10 * level.skill +
              adj * 1.5 +
              y * 0.2 +
              random.nextDouble() * (2 - level.skill);
          scored.add(((h, r, x, y), s));
        }
      }
      piece = piece.rotated();
    }
  }
  if (scored.isEmpty) return null;
  scored.sort((a, b) => b.$2.compareTo(a.$2));
  final weights = level.pickWeights;
  final n = math.min(weights.length, scored.length);
  final total = weights.take(n).fold(0.0, (a, b) => a + b);
  var roll = random.nextDouble() * total;
  for (var i = 0; i < n; i++) {
    roll -= weights[i];
    if (roll <= 0) return scored[i].$1;
  }
  return scored[n - 1].$1;
}

const int _empty = LoungeBlockCell.empty;
const int _n = LoungePvpBoard.n;

bool _inGrid(int x, int y) => x >= 0 && y >= 0 && x < _n && y < _n;

bool _canPlaceOn(List<List<int>> g, LoungeBlockPiece piece, int ax, int ay) {
  for (final c in piece.cells) {
    final x = ax + c.x;
    final y = ay + c.y;
    if (!_inGrid(x, y) || g[y][x] != _empty) return false;
  }
  return true;
}

/// 격자 [g]에 놓고 바로 깨지는 덩어리를 지운 결과(등불·함정 파괴는 근사로 뺀다).
({List<List<int>> grid, int cleared, int adj}) _simulate(
  LoungePvpBoard board,
  List<List<int>> g,
  LoungeBlockPiece piece,
  int ax,
  int ay,
) {
  final next = [for (final row in g) [...row]];
  for (var i = 0; i < piece.cells.length; i++) {
    final c = piece.cells[i];
    next[ay + c.y][ax + c.x] = piece.colors[i];
  }
  var adj = 0;
  for (var i = 0; i < piece.cells.length; i++) {
    final c = piece.cells[i];
    for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
      final x = ax + c.x + dx;
      final y = ay + c.y + dy;
      if (_inGrid(x, y) && next[y][x] == piece.colors[i]) adj++;
    }
  }
  final groups = board.findGroups(next);
  var cleared = 0;
  for (final grp in groups) {
    cleared += grp.length;
    for (final p in grp) {
      next[p.y][p.x] = _empty;
    }
  }
  return (grid: next, cleared: cleared, adj: adj);
}

/// 보드 모양 읽기: 곧 깰 수 있는 덩어리(3칸·2칸, 빈칸과 맞닿음) · 색 조각 수 · 사방이 막힌 외톨이 빈칸.
({int ready3, int ready2, int fragments, int holes}) _shape(List<List<int>> g) {
  const dirs = [(1, 0), (-1, 0), (0, 1), (0, -1)];
  final seen = List.generate(_n, (_) => List<bool>.filled(_n, false));
  var ready3 = 0;
  var ready2 = 0;
  var fragments = 0;
  var holes = 0;
  for (var y = 0; y < _n; y++) {
    for (var x = 0; x < _n; x++) {
      final v = g[y][x];
      if (v == _empty) {
        var open = false;
        for (final (dx, dy) in dirs) {
          final nx = x + dx;
          final ny = y + dy;
          if (_inGrid(nx, ny) && g[ny][nx] == _empty) {
            open = true;
            break;
          }
        }
        if (!open) holes++;
        continue;
      }
      if (seen[y][x] || !LoungeBlockCell.isColor(v)) continue;
      fragments++;
      var size = 0;
      var touchesEmpty = false;
      final stack = [(x, y)];
      seen[y][x] = true;
      while (stack.isNotEmpty) {
        final (cx, cy) = stack.removeLast();
        size++;
        for (final (dx, dy) in dirs) {
          final nx = cx + dx;
          final ny = cy + dy;
          if (!_inGrid(nx, ny)) continue;
          final nv = g[ny][nx];
          if (nv == _empty) touchesEmpty = true;
          if (seen[ny][nx] || nv != v) continue;
          seen[ny][nx] = true;
          stack.add((nx, ny));
        }
      }
      if (touchesEmpty && size == 3) ready3++;
      if (touchesEmpty && size == 2) ready2++;
    }
  }
  return (ready3: ready3, ready2: ready2, fragments: fragments, holes: holes);
}

/// Lv.9 이상의 보강 평가(흔들림 없음).
///
/// - 콤보 중이면 또 깨는 수가 최우선(끊기면 그때 공격이 나가므로 길게 이을수록 강하다).
/// - 받은 함정이 예고 바에 있으면 깨는 수(상쇄용 연쇄)를 더 높게 본다.
/// - 깨지 않는 수는 다음 연쇄 재료(3칸·2칸 덩어리)를 만들고, 외톨이 빈칸·자잘한 조각은 피한다.
double _enhancedScore(
  ({List<List<int>> grid, int cleared, int adj}) sim, {
  required int combo,
  required int pendingTraps,
  required int y,
}) {
  var s = sim.adj * 1.0 + y * 0.05;
  if (sim.cleared > 0) {
    s += 8.0 + sim.cleared * 2.0;
    if (combo > 0) s += 25.0 + combo * 5.0;
    if (pendingTraps > 0) s += 6.0 + math.min(pendingTraps, 12) * 1.5;
  }
  final shape = _shape(sim.grid);
  s += shape.ready3 * 4.0 + shape.ready2 * 1.2 - shape.holes * 2.5 - shape.fragments * 0.3;
  return s;
}

PvpAiMove? _pickEnhanced(LoungePvpBoard board, {required bool lookahead}) {
  final base = board.boardSnapshot;
  final candidates = <(PvpAiMove, double, List<List<int>>, bool)>[];
  for (var h = 0; h < board.hand.length; h++) {
    var piece = board.hand[h];
    for (var r = 0; r < 4; r++) {
      for (var y = 0; y < _n; y++) {
        for (var x = 0; x < _n; x++) {
          if (!_canPlaceOn(base, piece, x, y)) continue;
          final sim = _simulate(board, base, piece, x, y);
          final s = _enhancedScore(sim, combo: board.combo, pendingTraps: board.pendingTraps, y: y);
          candidates.add(((h, r, x, y), s, sim.grid, sim.cleared > 0));
        }
      }
      piece = piece.rotated();
    }
  }
  if (candidates.isEmpty) return null;
  candidates.sort((a, b) => b.$2.compareTo(a.$2));
  if (!lookahead) return candidates.first.$1;

  // 1수 앞 읽기: 상위 후보마다, 남은 손패로 둘 수 있는 다음 최선 수를 더해 본다(복사한 격자에서만 계산).
  const top = 10;
  PvpAiMove? best;
  var bestTotal = double.negativeInfinity;
  for (final (move, score, grid, cleared) in candidates.take(top)) {
    final comboAfter = cleared ? board.combo + 1 : 0;
    var nextBest = -30.0; // 다음에 둘 곳이 없으면 큰 감점.
    for (var h = 0; h < board.hand.length; h++) {
      if (h == move.$1) continue;
      var piece = board.hand[h];
      for (var r = 0; r < 4; r++) {
        for (var y = 0; y < _n; y++) {
          for (var x = 0; x < _n; x++) {
            if (!_canPlaceOn(grid, piece, x, y)) continue;
            final sim = _simulate(board, grid, piece, x, y);
            final s = _enhancedScore(sim, combo: comboAfter, pendingTraps: board.pendingTraps, y: y);
            if (s > nextBest) nextBest = s;
          }
        }
        piece = piece.rotated();
      }
    }
    final total = score + nextBest * 0.6;
    if (total > bestTotal) {
      bestTotal = total;
      best = move;
    }
  }
  return best;
}
