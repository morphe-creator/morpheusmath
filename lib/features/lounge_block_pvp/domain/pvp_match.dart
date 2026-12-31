/// 대전 한 판 진행기. 내 보드([LoungePvpBoard]) + 서버([PvpRoomService]) + 제한시간을 묶는다.
///
/// - 배치 → 콤보가 끊기면 남은 공격을 함정 패킷으로 서버에 올린다(`sendTraps`).
/// - 서버에서 온 함정 패킷은 예고 바에 쌓는다(`watchIncomingTraps` → `board.receive`).
/// - 행동마다 내 보드 스냅숏을 서버에 올리고(`pushSnapshot`), 상대 스냅숏을 구독해 미니 화면에 쓴다.
/// - 「호롱이와 대결」(AI 연습)은 같은 진행기를 AI 쪽에도 하나 더 만들어 인메모리 서버로 붙인다([PvpAiOpponent]).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';

import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_ai_levels.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';

/// 공격·상쇄·투하 연출용 이벤트.
class PvpAttackEvent {
  const PvpAttackEvent({
    required this.count,
    required this.combo,
    this.offset = 0,
    required this.at,
    this.incoming = false,
  });

  /// 보낸(또는 받은) 함정 수.
  final int count;
  final int combo;

  /// 상쇄한 양.
  final int offset;

  /// 경기 시작 뒤 경과 시간.
  final Duration at;

  /// true면 상대에게서 받은 것.
  final bool incoming;
}

class PvpMatchSummary {
  const PvpMatchSummary({
    required this.settings,
    required this.outcome,
    required this.reason,
    required this.me,
    required this.opponent,
    required this.myName,
    required this.opponentName,
    required this.elapsed,
  });

  final PvpMatchSettings settings;
  final PvpOutcome outcome;
  final PvpEndReason reason;
  final PvpPlayerResult me;
  final PvpPlayerResult opponent;
  final String myName;
  final String opponentName;
  final Duration elapsed;
}

class PvpMatchController extends ChangeNotifier {
  PvpMatchController({
    required this.settings,
    required this.service,
    required this.roomCode,
    required this.opponentUid,
    required this.board,
    this.myName = '나',
    this.opponentName = '상대',
  }) {
    // 같은 방의 두 선수가 같은 번개 난수 씨앗을 쓴다.
    if (roomCode.isNotEmpty) {
      var h = 23;
      for (final c in roomCode.codeUnits) {
        h = (h * 31 + c) % 2147483646;
      }
      board.lightningSeed = h;
    }
  }

  final PvpMatchSettings settings;
  final PvpRoomService service;
  final String roomCode;
  final String opponentUid;
  final LoungePvpBoard board;
  final String myName;
  final String opponentName;

  Duration elapsed = Duration.zero;
  bool started = false;
  bool finished = false;
  PvpOutcome? outcome;
  PvpEndReason? endReason;

  /// 서버에서 받은 상대 보드(실시간 미니 화면).
  PvpBoardSnapshot? opponent;

  /// 마지막으로 보낸 공격 / 받은 공격(연출).
  PvpAttackEvent? lastSent;
  PvpAttackEvent? lastIncoming;

  /// 마지막 배치 결과(연출).
  PvpMoveResult? lastMove;
  LoungeSkillResult? lastSkill;
  int skillCastCount = 0;
  Duration? opponentSkillAt;
  bool get skillsCompatible =>
      settings.rule == PvpBattleRule.skills && opponent?.skillProtocol == 1;
  bool get canUseSkill =>
      started && !finished && skillsCompatible && board.canUseSkill;

  final List<PvpTrapPacket> sentPackets = [];
  final List<PvpTrapPacket> receivedPackets = [];

  int _seq = 0;
  int _rev = 0;
  bool _disposed = false;
  final List<StreamSubscription<Object?>> _subs = [];

  Duration get limit => settings.timeLimit.duration;
  Duration get remaining {
    final r = limit - elapsed;
    return r.isNegative ? Duration.zero : r;
  }

  int get opponentScore => opponent?.score ?? 0;
  bool get opponentKo => opponent != null && !opponent!.alive;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// 서버 구독을 열고 첫 스냅숏을 올린다.
  Future<void> start() async {
    if (started) return;
    started = true;
    // 구버전 상대와의 대전에서는 한쪽만 스킬을 쓰지 않도록 한다.
    board.skillsEnabled = false;
    _subs.add(service.watchIncomingTraps(roomCode).listen(_onTraps));
    _subs.add(service.watchOpponentSnapshot(roomCode).listen(_onOpponent));
    await _push();
    _notify();
  }

  void _onTraps(PvpTrapPacket p) {
    if (finished ||
        p.toUid != service.myUid ||
        p.fromUid != opponentUid ||
        p.roomCode != roomCode)
      return;
    final added = board.receive(
      PvpIncomingTrap(packetId: p.id, tiles: p.tiles, combo: p.combo),
    );
    if (!added) return;
    receivedPackets.add(p);
    lastIncoming = PvpAttackEvent(
      count: p.count,
      combo: p.combo,
      at: elapsed,
      incoming: true,
    );
    unawaited(_push());
    _notify();
  }

  void _onOpponent(PvpBoardSnapshot s) {
    if (s.uid != opponentUid) return;
    if (opponent != null && s.rev <= opponent!.rev) return;
    if (s.skillCastCount > (opponent?.skillCastCount ?? 0))
      opponentSkillAt = elapsed;
    opponent = s;
    board.skillsEnabled = skillsCompatible;
    if (!s.alive && !finished) {
      unawaited(_finish(PvpEndReason.ko));
    }
    _notify();
  }

  PvpBoardSnapshot snapshot() => PvpBoardSnapshot(
    uid: service.myUid,
    cells: PvpBoardSnapshot.encodeBoard(board.boardSnapshot),
    score: board.score,
    combo: board.combo,
    pendingTraps: board.pendingTraps,
    pendingPreview: board.pendingTiles.take(12).toList(),
    maxCombo: board.maxCombo,
    trapsSent: board.trapsSent,
    trapsOffset: board.trapsOffset,
    trapsReceived: board.trapsReceived,
    alive: !board.ko,
    rev: ++_rev,
    skillProtocol: 1,
    skillStage: board.skillStage,
    skillCastCount: skillCastCount,
    lastSkillKind: lastSkill?.kind.id ?? '',
    lastSkillStage: lastSkill?.stage ?? 0,
  );

  Future<void> _push() => service.pushSnapshot(roomCode, snapshot());

  /// 시간을 [dt]만큼 흘린다. 제한시간이 끝나면 점수로 판정한다.
  void tick(Duration dt) {
    if (finished) return;
    elapsed += dt;
    if (elapsed >= limit) {
      elapsed = limit;
      unawaited(_finish(PvpEndReason.timeUp));
    }
    _notify();
  }

  /// 손패 [index]를 (x, y)에 놓는다.
  Future<PvpMoveResult?> place(int index, int x, int y) async {
    if (finished) return null;
    final r = board.place(index, x, y);
    if (r == null) return null;
    lastMove = r;
    if (r.outgoing.isNotEmpty) {
      _seq += 1;
      final packet = PvpTrapPacket(
        id: '${service.myUid}-$_seq',
        roomCode: roomCode,
        fromUid: service.myUid,
        toUid: opponentUid,
        seq: _seq,
        tiles: r.outgoing,
        combo: r.endedCombo,
        offset: r.offset,
        sentAtMs: elapsed.inMilliseconds,
      );
      sentPackets.add(packet);
      lastSent = PvpAttackEvent(
        count: r.outgoing.length,
        combo: r.endedCombo,
        offset: r.offset,
        at: elapsed,
      );
      await service.sendTraps(packet);
    } else if (r.offset > 0) {
      lastSent = PvpAttackEvent(
        count: 0,
        combo: r.endedCombo,
        offset: r.offset,
        at: elapsed,
      );
    }
    await _push();
    if (board.ko) await _finish(PvpEndReason.ko);
    _notify();
    return r;
  }

  /// 자신의 보드에만 발동한다. 상대에게는 보드/점수와 발동 요약을 동기화한다.
  Future<LoungeSkillResult?> castSkill(
    int index, {
    LoungeBlockPos? target,
    LoungeSkillDir? dir,
  }) async {
    if (!canUseSkill) return null;
    final result = board.castSkill(index, target: target, dir: dir);
    if (result == null) return null;
    lastSkill = result;
    skillCastCount++;
    _notify();
    await _push();
    if (board.ko) await _finish(PvpEndReason.ko);
    _notify();
    return result;
  }

  void rotate(int index) {
    board.rotateHand(index);
    _notify();
  }

  Future<bool> shuffle() async {
    final ok = board.shuffleHand();
    await _push();
    if (board.ko) await _finish(PvpEndReason.ko);
    _notify();
    return ok;
  }

  PvpPlayerResult myResult() => PvpPlayerResult(
    uid: service.myUid,
    score: board.score,
    maxCombo: board.maxCombo,
    trapsSent: board.trapsSent,
    trapsOffset: board.trapsOffset,
    trapsReceived: board.trapsReceived,
    ko: board.ko,
  );

  PvpPlayerResult opponentResult() => PvpPlayerResult(
    uid: opponentUid,
    score: opponent?.score ?? 0,
    maxCombo: opponent?.maxCombo ?? 0,
    trapsSent: opponent?.trapsSent ?? 0,
    trapsOffset: opponent?.trapsOffset ?? 0,
    trapsReceived: opponent?.trapsReceived ?? 0,
    ko: opponentKo,
  );

  Future<void> _finish(PvpEndReason reason) async {
    if (finished) return;
    finished = true;
    endReason = reason;
    outcome = pvpJudge(
      myScore: board.score,
      oppScore: opponentScore,
      myKo: board.ko,
      oppKo: opponentKo,
    );
    _notify();
    try {
      await service.submitResult(roomCode, myResult());
    } catch (e) {
      debugPrint('PvpMatchController.submitResult skipped: $e');
    }
  }

  /// 「그만하기」: 내가 KO로 진 것으로 처리한다.
  Future<void> forfeit() async {
    if (finished) return;
    board.ko = true;
    await _push();
    await _finish(PvpEndReason.ko);
  }

  PvpMatchSummary summary() => PvpMatchSummary(
    settings: settings,
    outcome: outcome ?? PvpOutcome.draw,
    reason: endReason ?? PvpEndReason.timeUp,
    me: myResult(),
    opponent: opponentResult(),
    myName: myName,
    opponentName: opponentName,
    elapsed: elapsed,
  );

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    super.dispose();
  }
}

/// 「호롱이와 대결」 상대 AI. 자기 보드·진행기를 갖고 같은 서버 인터페이스로 함정을 주고받는다.
///
/// [horongLevel]이 있으면 그 단계(Lv.1~10)의 평가·실수·수 읽기를 쓰고, 없으면 기존 [skill] 동작 그대로다.
class PvpAiOpponent {
  PvpAiOpponent({
    required this.controller,
    math.Random? random,
    this.skill = 0.8,
    this.horongLevel,
  }) : _random = random ?? math.Random();

  final PvpMatchController controller;
  final math.Random _random;

  /// 0..1. 높을수록 깨지는 자리를 잘 고른다.
  final double skill;

  /// 「호롱이와 대결」 단계(없으면 기존 AI).
  final PvpHorongLevel? horongLevel;

  LoungePvpBoard get board => controller.board;

  /// 한 수 둔다. 둘 곳이 없으면 손패를 바꾸고, 그래도 없으면 KO.
  Future<bool> step() async {
    if (controller.finished || board.ko) return false;
    if (controller.canUseSkill &&
        (board.emptyCells < 22 || !board.hasAnyMove)) {
      final target = pvpSkillTarget(board);
      if (target != null &&
          await controller.castSkill(0, target: target) != null)
        return true;
    }
    final move = chooseMove();
    if (move == null) {
      await controller.shuffle();
      return false;
    }
    final (index, rot, x, y) = move;
    for (var i = 0; i < rot; i++) {
      board.rotateHand(index);
    }
    return (await controller.place(index, x, y)) != null;
  }

  /// (손패, 회전 수, x, y).
  (int, int, int, int)? chooseMove() {
    final level = horongLevel;
    if (level == null) return pvpAiChooseMove(board, _random, skill: skill);
    return pvpHorongChooseMove(board, _random, level);
  }
}

/// 표준 스킬(별빛 폭발)로 가장 많은 점유칸을 제거할 수 있는 위치.
LoungeBlockPos? pvpSkillTarget(LoungePvpBoard board) {
  if (!board.canUseSkill || board.equippedSkills.isEmpty) return null;
  LoungeBlockPos? best;
  var count = 0;
  for (var y = 0; y < LoungePvpBoard.n; y++) {
    for (var x = 0; x < LoungePvpBoard.n; x++) {
      final target = LoungeBlockPos(x, y);
      final occupied = board
          .previewSkill(0, target)
          .where((p) => board.cellAt(p.x, p.y) != 0)
          .length;
      if (occupied > count) {
        count = occupied;
        best = target;
      }
    }
  }
  return best;
}

/// AI가 둘 자리: (손패, 회전 수, x, y). 깨지는 칸 → 같은 색 이웃 → 아래쪽 순으로 고른다.
(int, int, int, int)? pvpAiChooseMove(
  LoungePvpBoard board,
  math.Random random, {
  double skill = 0.8,
}) {
  (int, int, int, int)? best;
  var bestScore = double.negativeInfinity;
  for (var h = 0; h < board.hand.length; h++) {
    var piece = board.hand[h];
    for (var r = 0; r < 4; r++) {
      for (var y = 0; y < LoungePvpBoard.n; y++) {
        for (var x = 0; x < LoungePvpBoard.n; x++) {
          if (!board.canPlace(piece, x, y)) continue;
          final (cleared, adj) = board.evaluate(piece, x, y);
          final s =
              cleared * 10 * skill +
              adj * 1.5 +
              y * 0.2 +
              random.nextDouble() * (2 - skill);
          if (s > bestScore) {
            bestScore = s;
            best = (h, r, x, y);
          }
        }
      }
      piece = piece.rotated();
    }
  }
  return best;
}

/// 서버 없이 AI 둘이 바로 겨루는 빠른 모의 경기(토너먼트에서 다른 친구 경기를 오프라인으로 채울 때).
class PvpQuickSimResult {
  const PvpQuickSimResult(this.a, this.b);
  final PvpPlayerResult a;
  final PvpPlayerResult b;
}

PvpQuickSimResult pvpQuickSim({
  required String aId,
  required String bId,
  required PvpMatchSettings settings,
  required int seed,
  int maxMoves = 0,
}) {
  final moves = maxMoves > 0 ? maxMoves : settings.timeLimit.seconds ~/ 3;
  final rnd = math.Random(seed);
  final a = LoungePvpBoard(
    colorCount: settings.colors.count,
    stats: PvpPlayerStats.friendlyStandard,
    random: math.Random(seed),
  );
  final b = LoungePvpBoard(
    colorCount: settings.colors.count,
    stats: PvpPlayerStats.friendlyStandard,
    random: math.Random(seed),
  );
  a.skillsEnabled = b.skillsEnabled = settings.rule == PvpBattleRule.skills;
  a.lightningSeed = b.lightningSeed = seed;
  var seq = 0;
  void play(LoungePvpBoard me, LoungePvpBoard other, String tag) {
    if (me.ko) return;
    if (me.canUseSkill && (me.emptyCells < 22 || !me.hasAnyMove)) {
      final target = pvpSkillTarget(me);
      if (target != null && me.castSkill(0, target: target) != null) return;
    }
    final m = pvpAiChooseMove(me, rnd, skill: 0.6 + rnd.nextDouble() * 0.4);
    if (m == null) {
      me.shuffleHand();
      return;
    }
    for (var i = 0; i < m.$2; i++) {
      me.rotateHand(m.$1);
    }
    final r = me.place(m.$1, m.$3, m.$4);
    if (r != null && r.outgoing.isNotEmpty) {
      other.receive(
        PvpIncomingTrap(
          packetId: '$tag-${++seq}',
          tiles: r.outgoing,
          combo: r.endedCombo,
        ),
      );
    }
  }

  for (var i = 0; i < moves && !a.ko && !b.ko; i++) {
    play(a, b, 'a');
    play(b, a, 'b');
  }
  PvpPlayerResult res(String id, LoungePvpBoard x) => PvpPlayerResult(
    uid: id,
    score: x.score,
    maxCombo: x.maxCombo,
    trapsSent: x.trapsSent,
    trapsOffset: x.trapsOffset,
    trapsReceived: x.trapsReceived,
    ko: x.ko,
  );
  return PvpQuickSimResult(res(aId, a), res(bId, b));
}
