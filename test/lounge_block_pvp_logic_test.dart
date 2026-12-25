// 블록게임 대전모드(PvP) 규칙·서버 프로토콜 단위 테스트.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_doc_store.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_entry.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_firestore.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_memory.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_match.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_launch.dart';

const _st = LoungeBlockCell.stone;

LoungeBlockPiece one(int color) => LoungeBlockPiece(cells: const [LoungeBlockPos(0, 0)], colors: [color]);
LoungeBlockPiece bar2(int color) =>
    LoungeBlockPiece(cells: const [LoungeBlockPos(0, 0), LoungeBlockPos(1, 0)], colors: [color, color]);

List<List<int>> emptyBoard() => List.generate(8, (_) => List.filled(8, 0));

/// 아래 세 줄에 「3칸 + 빈칸」 덩어리를 깔아 둔 보드. 1·2·3·4색 한 칸씩 놓으면 4콤보까지 이어진다.
LoungePvpBoard comboBoard({PvpPlayerStats stats = const PvpPlayerStats(), int rows = 3}) {
  final b = emptyBoard();
  for (var i = 0; i < rows; i++) {
    final y = 7 - i;
    b[y][0] = i + 1;
    b[y][1] = i + 1;
    b[y][2] = i + 1;
  }
  return LoungePvpBoard.fromState(
    colorCount: 4,
    board: b,
    hand: [one(1), one(2), one(3)],
    stats: stats,
    random: math.Random(7),
  );
}

/// 콤보를 [rows]번 잇는다(줄마다 4번째 칸을 채움).
void runCombo(LoungePvpBoard b, int rows) {
  for (var i = 0; i < rows; i++) {
    b.hand[0] = one(i + 1);
    final r = b.place(0, 3, 7 - i)!;
    expect(r.cleared, isTrue, reason: '${i + 1}번째 배치는 깨져야 함');
    expect(r.comboEnded, isFalse);
    expect(r.outgoing, isEmpty, reason: '콤보가 이어지는 동안은 함정을 보내지 않는다');
  }
}

/// 깨지지 않는 배치(콤보 끊기).
PvpMoveResult breakCombo(LoungePvpBoard b, {int x = 7}) {
  b.hand[0] = one(4);
  return b.place(0, x, 0)!;
}

void main() {
  group('경기 설정', () {
    test('3분=180초, 5분=300초, 시계 표시', () {
      expect(PvpTimeLimit.min3.seconds, 180);
      expect(PvpTimeLimit.min5.seconds, 300);
      expect(pvpClock(PvpTimeLimit.min3.duration), '3:00');
      expect(pvpClock(PvpTimeLimit.min5.duration), '5:00');
      expect(pvpClock(const Duration(milliseconds: 6200)), '0:07');
      expect(pvpClock(Duration.zero), '0:00');
    });

    test('설정은 서버 문서로 왕복된다', () {
      const s = PvpMatchSettings(mode: PvpMatchMode.ranked, timeLimit: PvpTimeLimit.min5, colors: PvpColorCount.four);
      expect(PvpMatchSettings.fromMap(s.toMap()), s);
      expect(PvpMatchSettings.fromMap(null), const PvpMatchSettings());
    });

    for (final colors in PvpColorCount.values) {
      test('${colors.label}: 새 타일 색이 1..${colors.count}에서 고르게 나온다', () {
        final b = LoungePvpBoard(colorCount: colors.count, random: math.Random(42));
        final counts = <int, int>{};
        var total = 0;
        for (var i = 0; i < 4000; i++) {
          for (final c in b.newPiece().colors) {
            counts[c] = (counts[c] ?? 0) + 1;
            total++;
          }
        }
        expect(counts.keys.toSet(), {for (var c = 1; c <= colors.count; c++) c});
        for (final v in counts.values) {
          expect(v / total, closeTo(1 / colors.count, 0.03));
        }
      });
    }
  });

  group('콤보 · 함정 전송', () {
    test('공격량 표: 1콤보 0, 2→1, 3→2, 4→4, 5→6, 8 이상 12', () {
      expect([for (var c = 0; c <= 9; c++) PvpRules.trapsForCombo(c)], [0, 0, 1, 2, 4, 6, 8, 10, 12, 12]);
      expect(PvpRules.trapTiles(5), [_st, _st, LoungeBlockCell.steel, _st, _st]);
    });

    test('clear-size trap thresholds and attack cap', () {
      expect(
        [for (var n = 4; n <= 12; n++) PvpRules.crackedTrapsForClear(n)],
        [0, 0, 1, 1, 2, 2, 3, 3, 4],
      );
      expect(PvpRules.attackWithClearBonus(13, 4), 14);
    });

    test('large clears add only cracked steel, accumulate, then reset', () {
      final g = emptyBoard();
      for (final x in [0, 1, 2, 4, 5]) {
        g[7][x] = 1;
      }
      for (final x in [0, 1, 2, 4, 5, 6]) {
        g[3][x] = 2;
      }
      g[2][3] = 2;
      final b = LoungePvpBoard.fromState(
        colorCount: 3,
        board: g,
        hand: [one(1), one(2), one(3)],
      );
      final first = b.place(0, 3, 7)!;
      expect(first.steps.single.cleared.length, 6);
      expect(b.chainAttack, 1);
      expect(first.outgoing, isEmpty);
      b.hand[0] = one(2);
      final second = b.place(0, 3, 3)!;
      expect(second.steps.single.cleared.length, 8);
      expect(b.chainAttack, 4); // 2-combo base 1, bonus 1+2.
      final end = breakCombo(b);
      expect(end.outgoing, [_st, ...List.filled(3, LoungeBlockCell.crackedSteel)]);
      expect(end.attack, 4);
      expect(b.chainAttack, 0);
      expect(b.trapsSent, 4);
      expect(breakCombo(b, x: 5).outgoing, isEmpty);
    });

    test('bonus-only attack cancels one incoming trap and sends the rest', () {
      final g = emptyBoard();
      for (final x in [0, 1, 2, 4, 5, 6]) {
        g[7][x] = 1;
      }
      g[6][3] = 1;
      final b = LoungePvpBoard.fromState(
        colorCount: 3,
        board: g,
        hand: [one(1), one(2), one(3)],
      );
      b.receive(PvpIncomingTrap(packetId: 'incoming', tiles: [_st]));
      final clear = b.place(0, 3, 7)!;
      expect(clear.steps.single.cleared.length, 8);
      expect(b.combo, 1);
      expect(b.chainAttack, 2);
      final end = breakCombo(b);
      expect(end.attack, 2);
      expect(end.offset, 1);
      expect(end.outgoing, [LoungeBlockCell.crackedSteel]);
      expect(end.dropped, isEmpty);
      final receiver = LoungePvpBoard.fromState(
        colorCount: 3,
        board: emptyBoard(),
        hand: [one(1), one(2), one(3)],
      );
      receiver.receive(PvpIncomingTrap(packetId: 'bonus', tiles: end.outgoing));
      final drop = receiver.place(0, 0, 0)!;
      expect(drop.droppedCodes, [LoungeBlockCell.crackedSteel]);
      final p = drop.dropped.single;
      expect(receiver.cellAt(p.x, p.y), LoungeBlockCell.crackedSteel);
      expect(LoungeBlockCell.durability(receiver.cellAt(p.x, p.y)), 1);
    });

    test('two five-cell clears do not produce any size bonus', () {
      final g = emptyBoard();
      for (final x in [0, 1, 3, 4]) {
        g[7][x] = 1;
        g[6][x] = 2;
      }
      final b = LoungePvpBoard.fromState(
        colorCount: 3,
        board: g,
        hand: [one(1), one(2), one(3)],
      );
      b.place(0, 2, 7);
      b.hand[0] = one(2);
      b.place(0, 2, 6);
      expect(breakCombo(b).outgoing, [_st]);
    });

    test('콤보가 이어지는 동안은 게이지만 쌓이고, 끊기는 순간에만 함정이 나간다', () {
      final b = comboBoard();
      b.hand[0] = one(1);
      final r1 = b.place(0, 3, 7)!;
      expect(r1.cleared, isTrue);
      expect(b.combo, 1);
      expect(b.chainAttack, 0);
      b.hand[0] = one(2);
      b.place(0, 3, 6);
      expect(b.combo, 2);
      expect(b.chainAttack, 1);
      b.hand[0] = one(3);
      final r3 = b.place(0, 3, 5)!;
      expect(r3.comboEnded, isFalse);
      expect(r3.outgoing, isEmpty);
      expect(b.combo, 3);
      expect(b.chainAttack, 2);
      expect(b.trapsSent, 0);

      final end = breakCombo(b);
      expect(end.comboEnded, isTrue);
      expect(end.endedCombo, 3);
      expect(end.attack, 2);
      expect(end.outgoing, [_st, _st]);
      expect(b.trapsSent, 2);
      expect(b.combo, 0);
      expect(b.chainAttack, 0);
      expect(b.maxCombo, 3);

      // 콤보 없이 또 못 깨면 아무것도 나가지 않는다.
      final again = breakCombo(b, x: 5);
      expect(again.comboEnded, isFalse);
      expect(again.outgoing, isEmpty);
    });

    test('받은 함정은 예고 바에 쌓이고, 콤보 중에는 떨어지지 않는다', () {
      final b = comboBoard();
      expect(b.receive(PvpIncomingTrap(packetId: 'p1', tiles: PvpRules.trapTiles(3))), isTrue);
      expect(
        b.receive(PvpIncomingTrap(packetId: 'p1', tiles: PvpRules.trapTiles(3))),
        isFalse,
        reason: '같은 패킷은 한 번만',
      );
      expect(b.pendingTraps, 3);
      b.hand[0] = one(1);
      final r = b.place(0, 3, 7)!;
      expect(r.dropped, isEmpty);
      expect(b.pendingTraps, 3);
    });

    test('맞콤보로 예고 바를 먼저 상쇄하고, 남은 함정은 깨지 못한 배치 끝에 보드로 떨어진다', () {
      final b = comboBoard();
      b.receive(PvpIncomingTrap(packetId: 'p1', tiles: PvpRules.trapTiles(3)));
      runCombo(b, 3); // 3콤보 → 공격 2
      final end = breakCombo(b);
      expect(end.attack, 2);
      expect(end.offset, 2);
      expect(end.outgoing, isEmpty, reason: '상쇄로 다 써서 보낼 게 없다');
      expect(end.dropped.length, 1, reason: '상쇄 못 한 1개는 투하');
      expect(b.pendingTraps, 0);
      expect(b.trapsOffset, 2);
      expect(b.trapsDropped, 1);
      final p = end.dropped.single;
      expect(LoungeBlockCell.isObstacle(b.cellAt(p.x, p.y)), isTrue);
    });

    test('상쇄하고 남은 공격만 상대에게 역전송한다', () {
      final b = comboBoard(rows: 4);
      b.hand[0] = one(1);
      b.receive(PvpIncomingTrap(packetId: 'p1', tiles: PvpRules.trapTiles(1)));
      runCombo(b, 4); // 4콤보 → 공격 4
      final end = breakCombo(b);
      expect(end.attack, 4);
      expect(end.offset, 1);
      expect(end.outgoing.length, 3);
      expect(b.pendingTraps, 0);
      expect(end.dropped, isEmpty);
    });

    test('한 번 투하는 dropCap까지, 나머지는 예고 바에 남는다', () {
      final b = LoungePvpBoard.fromState(colorCount: 3, board: emptyBoard(), hand: [one(1), one(2), one(3)]);
      b.receive(PvpIncomingTrap(packetId: 'big', tiles: PvpRules.trapTiles(10)));
      final r = b.place(0, 0, 0)!;
      expect(r.dropped.length, PvpRules.baseDropCap);
      expect(b.pendingTraps, 10 - PvpRules.baseDropCap);
      final steel = r.droppedCodes.where((c) => c == LoungeBlockCell.steel).length;
      expect(steel, 2, reason: '세 번째마다 금속');
    });

    test('함정이 떨어질 빈칸이 없으면 KO', () {
      final g = List.generate(8, (_) => List.filled(8, _st));
      g[0][0] = 0;
      g[0][1] = 0;
      final b = LoungePvpBoard.fromState(colorCount: 3, board: g, hand: [one(1), one(2), one(3)]);
      b.receive(PvpIncomingTrap(packetId: 'x', tiles: PvpRules.trapTiles(3)));
      final r = b.place(0, 0, 0)!;
      expect(r.ko, isTrue);
      expect(b.ko, isTrue);
    });

    test('놓을 곳이 없고 손패 바꾸기도 없으면 즉시 KO', () {
      final g = List.generate(8, (_) => List.filled(8, _st));
      g[3][3] = 0;
      final b = LoungePvpBoard.fromState(
        colorCount: 3,
        board: g,
        hand: [one(1), bar2(2), bar2(3)],
        stats: const PvpPlayerStats(shuffles: 0),
      );
      expect(b.hasAnyMove, isTrue);
      final r = b.place(0, 3, 3)!;
      expect(r.ko, isTrue);
      expect(b.place(1, 0, 0), isNull, reason: 'KO 뒤에는 놓을 수 없다');
    });
  });

  group('일반전 / 친선전 스펙', () {
    const mine = LoungeBlockUpgradeLevels({
      LoungeBlockUpgrade.comboBoost: 5,
      LoungeBlockUpgrade.helper: 2,
      LoungeBlockUpgrade.lantern: 1,
      LoungeBlockUpgrade.stoneDelay: 4,
    });

    test('일반전은 내 능력치 강화가 반영된다', () {
      final s = PvpPlayerStats.resolve(PvpMatchMode.ranked, mine);
      expect(s.attackRate, closeTo(1.30, 1e-9));
      expect(s.scoreComboBoost, closeTo(2.25, 1e-9));
      expect(s.lanternChance, closeTo(0.06, 1e-9));
      expect(s.shuffles, 3);
      expect(s.dropCap, 4);
      expect(s.attackFor(4), 5); // 4 × 1.3 = 5.2 → 5
      expect(s.attackFor(1), 0);
    });

    test('친선전·AI 연습은 강화와 상관없이 양쪽 같은 표준 스펙', () {
      final a = PvpPlayerStats.resolve(PvpMatchMode.friendly, mine);
      final b = PvpPlayerStats.resolve(PvpMatchMode.friendly, const LoungeBlockUpgradeLevels());
      final c = PvpPlayerStats.resolve(PvpMatchMode.practiceAi, mine);
      for (final x in [b, c]) {
        expect(x.toMap(), a.toMap());
      }
      expect(a.label, '표준 스펙');
      expect(a.lanternChance, closeTo(0.06, 1e-9));
      expect(a.attackRate, closeTo(1.12, 1e-9));
      expect(a.shuffles, 3);
      expect(a.dropCap, 5);
    });

    test('lantern progression is shared and capped at 15%', () {
      const expected = [0.04, 0.06, 0.08, 0.10, 0.12, 0.15];
      for (var level = 0; level <= 5; level++) {
        final upgrades = LoungeBlockUpgradeLevels({
          LoungeBlockUpgrade.lantern: level,
        });
        final chance = expected[level];
        expect(upgrades.toBoosts().lanternChance, closeTo(chance, 1e-9));
        expect(PvpPlayerStats.resolve(PvpMatchMode.ranked, upgrades).lanternChance,
            closeTo(chance, 1e-9));
        expect(PvpPlayerStats.resolve(PvpMatchMode.friendly, upgrades).lanternChance,
            closeTo(0.06, 1e-9));
        expect(PvpPlayerStats.resolve(PvpMatchMode.practiceAi, upgrades).lanternChance,
            closeTo(0.06, 1e-9));
        expect(LoungeBlockUpgrade.lantern.effectLabel(level),
            '등불 ${(chance * 100).round()}%');
      }
    });

    test('일반전 강화 차이는 같은 콤보의 공격량 차이로 이어진다', () {
      final strong = PvpPlayerStats.resolve(PvpMatchMode.ranked, mine);
      final base = PvpPlayerStats.resolve(PvpMatchMode.ranked, const LoungeBlockUpgradeLevels());
      expect(base.attackFor(6), 8);
      expect(strong.attackFor(6), 10);
    });

    test('입장료: 일반전 구슬 1, 친선전·AI 연습 무료, 개발자 무료', () {
      expect(pvpEntryCost(PvpMatchMode.ranked), 1);
      expect(pvpEntryCost(PvpMatchMode.friendly), 0);
      expect(pvpEntryCost(PvpMatchMode.practiceAi), 0);
      expect(pvpEntryLabel(PvpMatchMode.ranked, adminFree: false), '구슬 1개');
      expect(pvpEntryLabel(PvpMatchMode.friendly, adminFree: false), '무료');
      expect(pvpEntryLabel(PvpMatchMode.ranked, adminFree: true), '개발자 무료');
    });
  });

  group('승패 판정', () {
    test('KO가 먼저, 아니면 점수, 같으면 무승부', () {
      expect(pvpJudge(myScore: 100, oppScore: 9000, myKo: false, oppKo: true), PvpOutcome.win);
      expect(pvpJudge(myScore: 9000, oppScore: 100, myKo: true, oppKo: false), PvpOutcome.lose);
      expect(pvpJudge(myScore: 500, oppScore: 400, myKo: false, oppKo: false), PvpOutcome.win);
      expect(pvpJudge(myScore: 400, oppScore: 500, myKo: false, oppKo: false), PvpOutcome.lose);
      expect(pvpJudge(myScore: 400, oppScore: 400, myKo: false, oppKo: false), PvpOutcome.draw);
    });
  });

  group('서버 프로토콜 (인메모리)', () {
    Future<(PvpMatchController, PvpMatchController, InMemoryPvpRoomService, InMemoryPvpRoomService)> pair(
      PvpMatchSettings settings, {
      LoungePvpBoard? a,
      LoungePvpBoard? b,
    }) async {
      final server = PvpMemoryServer(random: math.Random(3), nowMs: () => 1000);
      final sa = InMemoryPvpRoomService(server, 'A');
      final sb = InMemoryPvpRoomService(server, 'B');
      final room = await sa.createRoom(settings: settings, displayName: '가람');
      await sb.joinByCode(room.code.toLowerCase(), displayName: '나래');
      await sa.setReady(room.code, true);
      var r = server.rooms[room.code]!;
      expect(r.status, PvpRoomStatus.waiting, reason: '한 명만 준비');
      await sb.setReady(room.code, true);
      r = server.rooms[room.code]!;
      expect(r.status, PvpRoomStatus.playing);
      expect(r.startAtMs, 1000 + PvpRules.countdownSeconds * 1000);
      final ca = PvpMatchController(
        settings: settings,
        service: sa,
        roomCode: room.code,
        opponentUid: 'B',
        board: a ?? LoungePvpBoard(colorCount: settings.colors.count, random: math.Random(1)),
      );
      final cb = PvpMatchController(
        settings: settings,
        service: sb,
        roomCode: room.code,
        opponentUid: 'A',
        board: b ?? LoungePvpBoard(colorCount: settings.colors.count, random: math.Random(1)),
      );
      await ca.start();
      await cb.start();
      await pumpEventQueue();
      return (ca, cb, sa, sb);
    }

    test('콤보 종료 → 함정 패킷이 서버를 거쳐 상대 예고 바에 쌓이고, 보드 스냅숏이 상대 미니 화면으로 간다', () async {
      final (ca, cb, _, _) = await pair(const PvpMatchSettings(), a: comboBoard());
      expect(cb.opponent, isNotNull);
      for (var i = 0; i < 3; i++) {
        ca.board.hand[0] = one(i + 1);
        await ca.place(0, 3, 7 - i);
      }
      await pumpEventQueue();
      expect(cb.board.pendingTraps, 0, reason: '콤보 중에는 아무것도 안 감');
      expect(cb.opponent!.combo, 3, reason: '상대 화면에 내 콤보가 실시간으로 보인다');
      ca.board.hand[0] = one(4);
      await ca.place(0, 7, 0);
      await pumpEventQueue();
      expect(ca.sentPackets.single.tiles.length, 2);
      expect(ca.sentPackets.single.toUid, 'B');
      expect(cb.board.pendingTraps, 2);
      expect(cb.receivedPackets.single.combo, 3);
      expect(cb.lastIncoming!.count, 2);
      expect(ca.opponent!.pendingTraps, 2, reason: '상대 예고 바도 스냅숏으로 보인다');
      expect(PvpBoardSnapshot.decodeBoard(cb.opponent!.cells), ca.board.boardSnapshot);
      ca.dispose();
      cb.dispose();
    });

    test('3분 경기: 시간이 끝나면 점수로 승패, 5분 경기는 300초', () async {
      final (ca, cb, sa, _) = await pair(const PvpMatchSettings(), a: comboBoard());
      ca.board.hand[0] = one(1);
      await ca.place(0, 3, 7);
      await pumpEventQueue();
      expect(ca.remaining, const Duration(minutes: 3));
      ca.tick(const Duration(seconds: 179));
      cb.tick(const Duration(seconds: 179));
      expect(ca.finished, isFalse);
      ca.tick(const Duration(seconds: 1));
      cb.tick(const Duration(seconds: 1));
      await pumpEventQueue();
      expect(ca.finished, isTrue);
      expect(ca.endReason, PvpEndReason.timeUp);
      expect(ca.outcome, PvpOutcome.win);
      expect(cb.outcome, PvpOutcome.lose);
      expect(await ca.place(1, 0, 0), isNull, reason: '끝난 뒤에는 못 놓는다');
      final room = await sa.watchRoom(ca.roomCode).first;
      expect(room.status, PvpRoomStatus.finished);
      expect(room.results.length, 2);

      final (c5, d5, _, _) = await pair(const PvpMatchSettings(timeLimit: PvpTimeLimit.min5));
      c5.tick(const Duration(seconds: 299));
      expect(c5.finished, isFalse);
      c5.tick(const Duration(seconds: 1));
      expect(c5.finished, isTrue);
      expect(c5.outcome, PvpOutcome.draw, reason: '0:0 동점');
      for (final c in [ca, cb, c5, d5]) {
        c.dispose();
      }
    });

    test('상대 보드가 KO되면 곧바로 KO 승', () async {
      final (ca, cb, _, _) = await pair(const PvpMatchSettings());
      await cb.forfeit();
      await pumpEventQueue();
      expect(ca.finished, isTrue);
      expect(ca.endReason, PvpEndReason.ko);
      expect(ca.outcome, PvpOutcome.win);
      expect(cb.outcome, PvpOutcome.lose);
      ca.dispose();
      cb.dispose();
    });

    test('가득 찬 방·없는 방은 들어갈 수 없다', () async {
      final server = PvpMemoryServer(random: math.Random(1));
      final a = InMemoryPvpRoomService(server, 'A');
      final room = await a.createRoom(settings: const PvpMatchSettings(), displayName: 'a');
      await InMemoryPvpRoomService(server, 'B').joinByCode(room.code, displayName: 'b');
      expect(() => InMemoryPvpRoomService(server, 'C').joinByCode(room.code, displayName: 'c'), throwsStateError);
      expect(() => InMemoryPvpRoomService(server, 'C').joinByCode('ZZZZZZ', displayName: 'c'), throwsStateError);
      expect(room.code.length, kPvpCodeLength);
    });

    test('스냅숏·패킷·방 문서 직렬화 왕복', () {
      final board = emptyBoard()
        ..[0][0] = LoungeBlockCell.steel
        ..[1][1] = LoungeBlockCell.crackedSteel
        ..[7][7] = 4;
      final s = PvpBoardSnapshot(
        uid: 'u',
        cells: PvpBoardSnapshot.encodeBoard(board),
        score: 10,
        combo: 2,
        pendingTraps: 3,
        pendingPreview: const [9, 9, 10],
        rev: 5,
      );
      final back = PvpBoardSnapshot.fromMap(s.toMap())!;
      expect(back.board, board);
      expect(back.pendingPreview, [9, 9, 10]);
      const p = PvpTrapPacket(id: 'A-1', roomCode: 'R', fromUid: 'A', toUid: 'B', seq: 1, tiles: [9, 10], combo: 3);
      expect(PvpTrapPacket.fromMap(p.toMap())!.tiles, [9, 10]);
    });

    test('AI 모의 대전: 같은 인메모리 서버로 함정을 주고받으며 끝까지 진행된다', () async {
      final setup = await createPvpPracticeMatch(
        settings: const PvpMatchSettings(mode: PvpMatchMode.practiceAi, colors: PvpColorCount.three),
        myName: '나',
        seed: 11,
      );
      final me = PvpAiOpponent(controller: setup.controller, random: math.Random(5), skill: 0.9);
      await setup.controller.start();
      await setup.ai.controller.start();
      for (var i = 0; i < 400 && !setup.controller.finished; i++) {
        await me.step();
        await setup.ai.step();
        setup.controller.tick(const Duration(milliseconds: 450));
        setup.ai.controller.tick(const Duration(milliseconds: 450));
        await pumpEventQueue();
      }
      expect(setup.controller.finished, isTrue);
      final total = setup.controller.board.trapsSent + setup.ai.board.trapsSent;
      expect(total, greaterThan(0), reason: '양쪽 중 누군가는 함정을 보냈어야 함');
      expect(setup.controller.receivedPackets.length, setup.ai.controller.sentPackets.length);
      final sum = setup.controller.summary();
      expect(sum.me.score, setup.controller.board.score);
      setup.controller.dispose();
      setup.ai.controller.dispose();
    });
  });

  group('서버 프로토콜 (Firestore 문서 구조 · 메모리 문서 저장소)', () {
    test('방 만들기 → 코드 입장 → 준비 → 함정 패킷·스냅숏·결과', () async {
      final db = MemoryPvpDocStore();
      final a = FirestorePvpRoomService(db, 'uidA', random: math.Random(9), nowMs: () => 5000);
      final b = FirestorePvpRoomService(db, 'uidB', nowMs: () => 5000);
      final room = await a.createRoom(
        settings: const PvpMatchSettings(mode: PvpMatchMode.ranked, colors: PvpColorCount.four),
        displayName: '가람',
      );
      final doc = await db.get('blockPvpRooms/${room.code}');
      expect(doc, isNotNull);
      expect(doc!['settings'], {'mode': 'ranked', 'seconds': 180, 'colors': 4});
      expect(doc['status'], 'waiting');

      final joined = await b.joinByCode(room.code, displayName: '나래');
      expect(joined.guest!.uid, 'uidB');
      await a.setReady(room.code, true);
      await b.setReady(room.code, true);
      final playing = await a.watchRoom(room.code).first;
      expect(playing.status, PvpRoomStatus.playing);
      expect(playing.startAtMs, 8000);

      final got = <PvpTrapPacket>[];
      final sub = b.watchIncomingTraps(room.code).listen(got.add);
      final seenByA = <PvpBoardSnapshot>[];
      final sub2 = a.watchOpponentSnapshot(room.code).listen(seenByA.add);
      await a.sendTraps(
        PvpTrapPacket(
          id: 'uidA-1',
          roomCode: room.code,
          fromUid: 'uidA',
          toUid: 'uidB',
          seq: 1,
          tiles: const [9, 9, 10],
          combo: 4,
        ),
      );
      await b.sendTraps(
        PvpTrapPacket(
          id: 'uidB-1',
          roomCode: room.code,
          fromUid: 'uidB',
          toUid: 'uidA',
          seq: 1,
          tiles: const [9],
          combo: 2,
        ),
      );
      await b.pushSnapshot(
        room.code,
        PvpBoardSnapshot(uid: 'uidB', cells: PvpBoardSnapshot.emptyCells, score: 300, combo: 1, pendingTraps: 3),
      );
      await a.pushSnapshot(
        room.code,
        PvpBoardSnapshot(uid: 'uidA', cells: PvpBoardSnapshot.emptyCells, score: 100, combo: 0, pendingTraps: 0),
      );
      await pumpEventQueue();
      expect(got.map((p) => p.id), ['uidA-1'], reason: 'B는 자기에게 온 패킷만 받는다');
      expect(got.single.tiles, [9, 9, 10]);
      expect(seenByA.last.uid, 'uidB');
      expect(seenByA.last.score, 300);

      await a.submitResult(
        room.code,
        const PvpPlayerResult(uid: 'uidA', score: 100, maxCombo: 2, trapsSent: 3, ko: false),
      );
      await b.submitResult(
        room.code,
        const PvpPlayerResult(uid: 'uidB', score: 300, maxCombo: 4, trapsSent: 1, ko: false),
      );
      final done = await a.watchRoom(room.code).first;
      expect(done.status, PvpRoomStatus.finished);
      expect(done.results['uidB']!.maxCombo, 4);
      await sub.cancel();
      await sub2.cancel();
    });

    test('Firestore 위에서도 두 진행기가 콤보 종료 함정을 주고받는다', () async {
      final db = MemoryPvpDocStore();
      final sa = FirestorePvpRoomService(db, 'A', random: math.Random(2));
      final sb = FirestorePvpRoomService(db, 'B');
      final room = await sa.createRoom(settings: const PvpMatchSettings(), displayName: 'a');
      await sb.joinByCode(room.code, displayName: 'b');
      final ca = PvpMatchController(
        settings: room.settings,
        service: sa,
        roomCode: room.code,
        opponentUid: 'B',
        board: comboBoard(),
      );
      final cb = PvpMatchController(
        settings: room.settings,
        service: sb,
        roomCode: room.code,
        opponentUid: 'A',
        board: LoungePvpBoard(colorCount: 3, random: math.Random(1)),
      );
      await ca.start();
      await cb.start();
      for (var i = 0; i < 3; i++) {
        ca.board.hand[0] = one(i + 1);
        await ca.place(0, 3, 7 - i);
      }
      ca.board.hand[0] = one(4);
      await ca.place(0, 7, 0);
      await pumpEventQueue();
      expect(cb.board.pendingTraps, 2);
      expect(ca.opponent?.pendingTraps, 2);
      ca.dispose();
      cb.dispose();
    });

    test('토너먼트 경기 방은 정해진 코드로 만들고, 두 번째 사람은 같은 방에 들어간다', () async {
      final db = MemoryPvpDocStore();
      final a = FirestorePvpRoomService(db, 'A');
      final b = FirestorePvpRoomService(db, 'B');
      final r1 = await a.createRoom(settings: const PvpMatchSettings(), displayName: 'a', fixedCode: 'TOURN01');
      final r2 = await b.createRoom(settings: const PvpMatchSettings(), displayName: 'b', fixedCode: 'TOURN01');
      expect(r1.code, 'TOURN01');
      expect(r2.code, 'TOURN01');
      expect(r2.host.uid, 'A');
      expect(r2.guest!.uid, 'B');
    });
  });
}
