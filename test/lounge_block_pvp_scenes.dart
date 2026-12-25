// 대전모드 위젯 테스트·16:9 미리보기가 함께 쓰는 장면(실제 서버 프로토콜을 거쳐 만든다).
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_memory.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_tournament_service.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_match.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';

LoungeBlockPiece pvpOne(int color) =>
    LoungeBlockPiece(cells: const [LoungeBlockPos(0, 0)], colors: [color]);

LoungeBlockPiece _piece(List<(int, int)> cells, List<int> colors) =>
    LoungeBlockPiece(
      cells: [for (final c in cells) LoungeBlockPos(c.$1, c.$2)],
      colors: colors,
    );

/// 같은 색이 이웃하지 않는 무늬(덩어리가 생기지 않는다).
int _deco(int x, int y) => ((x + 2 * y) % 4) + 1;

class PvpBattleScene {
  PvpBattleScene(this.me, this.rival, this.server);
  final PvpMatchController me;
  final PvpMatchController rival;
  final PvpMemoryServer server;
}

/// 대전 중간 장면: 내가 3콤보로 함정 2개를 보냈고, 상대가 4콤보 맞콤보(상쇄 2 + 역전송 2)와
/// 5콤보(함정 6개)를 보내 내 예고 바에 8개가 쌓인 상태에서, 내가 다시 2콤보를 잇는 중.
Future<PvpBattleScene> buildPvpBattleScene({
  String myName = '모페학생',
  String rivalName = '하린',
  PvpBattleRule rule = PvpBattleRule.combo,
}) async {
  final settings = PvpMatchSettings(
    rule: rule,
    mode: PvpMatchMode.friendly,
    timeLimit: PvpTimeLimit.min3,
    colors: PvpColorCount.four,
  );
  final server = PvpMemoryServer(random: math.Random(20261203), nowMs: () => 0);
  final sa = InMemoryPvpRoomService(server, 'me');
  final sb = InMemoryPvpRoomService(server, 'rival');
  final room = await sa.createRoom(
    settings: settings,
    displayName: myName,
    statsLabel: '표준 스펙',
  );
  await sb.joinByCode(room.code, displayName: rivalName, expectedRule: rule);
  await sa.setReady(room.code, true);
  await sb.setReady(room.code, true);

  // 내 보드.
  final a = List.generate(8, (_) => List.filled(8, 0));
  for (var x = 0; x < 8; x++) {
    a[0][x] = x.isEven ? _deco(x, 0) : 0;
    a[1][x] = _deco(x, 1);
  }
  a[1][3] = 0;
  const rows = [
    [0, 0, 4, 0, 0, 2, 0, 0],
    [0, 3, 4, 0, 1, 2, 2, 0],
    [9, 3, 2, 0, 1, 1, 3, 0],
    [2, 4, 10, 1, 4, 3, 3, 0],
    [1, 1, 1, 0, 2, 1, 2, 0],
    [3, 3, 3, 0, 4, 4, 4, 0],
  ];
  for (var i = 0; i < rows.length; i++) {
    a[2 + i] = [...rows[i]];
  }
  final stats = PvpPlayerStats.friendlyStandard;
  final myBoard = LoungePvpBoard.fromState(
    colorCount: 4,
    board: a,
    hand: [
      _piece([(0, 0), (1, 0), (1, 1)], [2, 3, 3]),
      _piece([(0, 0), (0, 1), (0, 2), (1, 2)], [1, 4, 4, 2]),
      _piece([(0, 0), (1, 0)], [3, 1]),
    ],
    stats: stats,
    random: math.Random(5),
  );

  // 상대 보드.
  final b = List.generate(8, (_) => List.filled(8, 0));
  for (var y = 0; y < 4; y++) {
    for (var x = 3; x < 8; x++) {
      b[y][x] = _deco(x, y);
    }
  }
  b[2][5] = 9;
  b[3][6] = 10;
  for (var i = 0; i < 4; i++) {
    final y = 7 - i;
    b[y][0] = i + 1;
    b[y][1] = i + 1;
    b[y][2] = i + 1;
  }
  final rivalBoard = LoungePvpBoard.fromState(
    colorCount: 4,
    board: b,
    hand: [pvpOne(1), pvpOne(2), pvpOne(3)],
    stats: stats,
    random: math.Random(6),
  );

  final me = PvpMatchController(
    settings: settings,
    service: sa,
    roomCode: room.code,
    opponentUid: 'rival',
    board: myBoard,
    myName: myName,
    opponentName: rivalName,
  );
  final rival = PvpMatchController(
    settings: settings,
    service: sb,
    roomCode: room.code,
    opponentUid: 'me',
    board: rivalBoard,
    myName: rivalName,
    opponentName: myName,
  );
  await me.start();
  await rival.start();
  await pumpEventQueue();

  Future<void> tick(int s) async {
    me.tick(Duration(seconds: s));
    rival.tick(Duration(seconds: s));
    await pumpEventQueue();
  }

  // 1) 내 3콤보 → 끊기 → 함정 2개 전송.
  await tick(31);
  myBoard.hand[0] = pvpOne(1);
  await me.place(0, 3, 6);
  myBoard.hand[0] = pvpOne(3);
  await me.place(0, 3, 7);
  myBoard.hand[0] = pvpOne(4);
  await me.place(0, 7, 7);
  myBoard.hand[0] = pvpOne(2);
  await me.place(0, 3, 1); // 깨지지 않는 자리 → 콤보 끊김
  await pumpEventQueue();

  // 2) 상대 4콤보 → 내 함정 2 상쇄 → 2개 역전송, 이어서 5콤보급 공격 6개.
  await tick(42);
  for (var i = 0; i < 4; i++) {
    rivalBoard.hand[0] = pvpOne(i + 1);
    await rival.place(0, 3, 7 - i);
  }
  rivalBoard.hand[0] = pvpOne(4);
  await rival.place(0, 0, 0);
  await tick(18);
  await sb.sendTraps(
    PvpTrapPacket(
      id: 'rival-9',
      roomCode: room.code,
      fromUid: 'rival',
      toUid: 'me',
      seq: 9,
      tiles: PvpRules.trapTiles(6),
      combo: 5,
      sentAtMs: me.elapsed.inMilliseconds,
    ),
  );
  await pumpEventQueue();

  // 3) 내가 다시 콤보를 잇는 중(2콤보, 끊기면 공격 1).
  await tick(17);
  myBoard.hand[0] = pvpOne(1);
  await me.place(0, 4, 2);
  myBoard.hand[0] = pvpOne(2);
  await me.place(0, 6, 2);
  myBoard.hand[0] = _piece([(0, 0), (1, 0), (1, 1)], [2, 3, 3]);
  await pumpEventQueue();
  return PvpBattleScene(me, rival, server);
}

PvpMatchSummary buildPvpResultSummary({
  PvpBattleRule rule = PvpBattleRule.combo,
}) => PvpMatchSummary(
  settings: PvpMatchSettings(
    rule: rule,
    mode: PvpMatchMode.ranked,
    timeLimit: PvpTimeLimit.min3,
    colors: PvpColorCount.four,
  ),
  outcome: PvpOutcome.win,
  reason: PvpEndReason.timeUp,
  me: PvpPlayerResult(
    uid: 'me',
    score: 48250,
    maxCombo: 7,
    trapsSent: 31,
    trapsOffset: 12,
    trapsReceived: 19,
    ko: false,
  ),
  opponent: PvpPlayerResult(
    uid: 'rival',
    score: 39900,
    maxCombo: 5,
    trapsSent: 19,
    trapsOffset: 6,
    trapsReceived: 31,
    ko: false,
  ),
  myName: '모페학생',
  opponentName: '하린',
  elapsed: Duration(minutes: 3),
);

/// 다 끝난 친구 8인 토너먼트(나 = 'me').
Future<(InMemoryPvpTournamentService, PvpTournamentLobby)>
buildPvpTournamentScene({bool finished = true}) async {
  final hub = PvpTournamentMemoryHub();
  final me = InMemoryPvpTournamentService(
    'me',
    random: math.Random(3),
    hub: hub,
  );
  var t = await me.create(
    name: '모페학생',
    settings: const PvpMatchSettings(colors: PvpColorCount.four),
  );
  const names = ['서윤', '도윤', '하린', '지호', '민준', '예린', '시우'];
  for (var i = 0; i < names.length; i++) {
    t = await me.join(t.code, name: names[i], asUid: 'f${i + 1}');
  }
  t = await me.start(t.code, seed: 1203);
  final rounds = finished ? 3 : 2;
  for (var r = 1; r <= rounds; r++) {
    for (final m in t.bracket!.matchesOf(r)) {
      final sim = pvpQuickSim(
        aId: m.a,
        bId: m.b,
        settings: t.settings,
        seed: 1203 + m.slot.index,
        maxMoves: 30,
      );
      final meIn = m.involves('me');
      var sa = sim.a.score, sb = sim.b.score;
      if (meIn) {
        // 장면용: 내가 이긴 경기는 내 점수가 높게.
        final hi = math.max(sa, sb), lo = math.min(sa, sb);
        sa = m.a == 'me' ? hi : lo;
        sb = m.a == 'me' ? lo : hi;
      }
      final win = sa >= sb ? m.a : m.b;
      t = await me.report(t.code, m.slot, winner: win, scoreA: sa, scoreB: sb);
    }
  }
  return (me, t);
}
