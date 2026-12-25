// PvP skill charging/casting, old clients, random traps and board synchronization.
import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_memory.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_firestore.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_doc_store.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_match.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';

LoungeBlockPiece one(int color) =>
    LoungeBlockPiece(cells: const [LoungeBlockPos(0, 0)], colors: [color]);
List<List<int>> blank() => List.generate(8, (_) => List.filled(8, 0));
const center = LoungeBlockPos(3, 3);

LoungePvpBoard readyBoard({
  LoungeSkillKind kind = LoungeSkillKind.red,
  double charge = 180,
  int level = 2,
}) {
  final g = blank();
  g[3][3] = 1;
  g[3][4] = 2;
  g[4][3] = 3;
  g[4][4] = 2;
  g[3][2] = LoungeBlockCell.steel;
  return LoungePvpBoard.fromState(
    colorCount: 3,
    board: g,
    hand: [one(1), one(2), one(3)],
    equippedSkills: [LoungeEquippedSkill(kind, level)],
    skillCharge: charge,
  );
}

void main() {
  test('실제 배치로 깨진 블록만 충전하고 단계별 상한을 지킨다', () {
    final g = blank();
    for (var y = 0; y < 4; y++)
      for (var x = 0; x < 3; x++) {
        g[y][x] = y % 3 + 1;
      }
    // Different rows prevent accidental adjacent same-color groups.
    final board = LoungePvpBoard.fromState(
      colorCount: 3,
      board: g,
      hand: [one(1), one(2), one(3)],
    );
    expect(board.castSkill(0, target: center), isNull);
    for (var i = 0; i < 4; i++) {
      board.hand[0] = one(i % 3 + 1);
      expect(board.place(0, 3, i)!.cleared, isTrue);
    }
    expect(board.skillCharge, 128);
    expect(board.skillStage, 1);
    expect(board.skillSegment(0), 1);
    expect(board.skillSegment(1), closeTo(.28, .0001));
    board.hand[0] = one(2);
    expect(board.place(0, 7, 7)!.cleared, isFalse);
    expect(board.skillCharge, 128);
  });
  for (final kind in LoungeSkillKind.values) {
    test('${kind.name}: 스킬 발동과 게이지 소비, 손패·함정 및 충전 유지', () {
      final b = readyBoard(kind: kind, charge: 250);
      final hand = List.of(b.hand);
      b.receive(PvpIncomingTrap(packetId: 'p', tiles: [9, 10]));
      final preview = b.previewSkill(0, center);
      if (kind != LoungeSkillKind.orange) expect(preview, isNotEmpty);
      if (kind == LoungeSkillKind.blackHole) {
        expect(b.castSkill(0, target: center), isNull);
        expect(b.skillCharge, 250);
      }
      final r = b.castSkill(
        0,
        target: kind == LoungeSkillKind.orange ? null : center,
        dir: LoungeSkillDir.right,
      )!;
      expect(r.stage, 2);
      expect(b.skillCharge, 50);
      expect(b.score, r.gained);
      expect(r.area, isNotEmpty);
      expect(b.hand, hand);
      expect(b.pendingTiles, [9, 10]);
      expect(b.trapsSent, 0);
      expect(b.castSkill(0, target: center, dir: LoungeSkillDir.right), isNull);
      expect(b.skillCharge, 50);
    });
  }
  test('스킬 로드아웃 밖 요청, 보드 밖 요청, KO 모두 거절', () {
    final b = readyBoard();
    expect(b.castSkill(-1, target: center), isNull);
    expect(b.castSkill(1, target: center), isNull);
    expect(b.castSkill(0, target: const LoungeBlockPos(-1, 3)), isNull);
    expect(b.skillCharge, 180);
    b.ko = true;
    expect(b.castSkill(0, target: center), isNull);
  });

  test('함정은 100개 시드에서 모든 행에 무작위 배치하며 중복·기존칸 침범 없음', () {
    final rows = <int>{};
    final picks = <String>{};
    for (var seed = 0; seed < 100; seed++) {
      final g = blank();
      g[4][4] = 2;
      g[7][7] = 3;
      final b = LoungePvpBoard.fromState(
        colorCount: 3,
        board: g,
        hand: [one(1), one(2), one(3)],
        random: math.Random(seed),
      );
      b.receive(PvpIncomingTrap(packetId: 'p', tiles: PvpRules.trapTiles(6)));
      final r = b.place(0, 0, 0)!;
      expect(r.dropped.length, 6);
      expect(r.dropped.toSet().length, 6);
      for (final pos in r.dropped) {
        expect(pos.x, inInclusiveRange(0, 7));
        expect(pos.y, inInclusiveRange(0, 7));
        expect(g[pos.y][pos.x], 0);
        expect(pos, isNot(const LoungeBlockPos(0, 0)));
        rows.add(pos.y);
        expect(LoungeBlockCell.isObstacle(b.cellAt(pos.x, pos.y)), isTrue);
      }
      expect(b.cellAt(4, 4), 2);
      expect(b.cellAt(7, 7), 3);
      expect(b.cellAt(0, 0), 1);
      picks.add(r.dropped.toString());
    }
    expect(rows, {0, 1, 2, 3, 4, 5, 6, 7});
    expect(picks.length, greaterThan(50));
  });
  test('빈칸 부족이면 가능한 칸만 사용하고 KO 판정 유지', () {
    final g = List.generate(8, (_) => List.filled(8, 9));
    g[1][1] = 0;
    g[6][6] = 0;
    final b = LoungePvpBoard.fromState(
      colorCount: 3,
      board: g,
      hand: [one(1), one(2), one(3)],
    );
    b.receive(PvpIncomingTrap(packetId: 'p', tiles: [9, 10, 9]));
    final r = b.place(0, 1, 1)!;
    expect(r.dropped, [const LoungeBlockPos(6, 6)]);
    expect(r.ko, isTrue);
    expect(b.cellAt(1, 1), 1);
  });
  test('두 선수: 발동 후 상대 보드/점수/스킬 단계 동기화 및 중복 발동 방지', () async {
    final server = PvpMemoryServer(random: math.Random(2));
    final sa = InMemoryPvpRoomService(server, 'a'),
        sb = InMemoryPvpRoomService(server, 'b');
    final room = await sa.createRoom(
      settings: const PvpMatchSettings(rule: PvpBattleRule.skills),
      displayName: 'a',
    );
    await sb.joinByCode(
      room.code,
      displayName: 'b',
      expectedRule: PvpBattleRule.skills,
    );
    await sa.setReady(room.code, true);
    await sb.setReady(room.code, true);
    final a = PvpMatchController(
      settings: room.settings,
      service: sa,
      roomCode: room.code,
      opponentUid: 'b',
      board: readyBoard(),
    );
    final b = PvpMatchController(
      settings: room.settings,
      service: sb,
      roomCode: room.code,
      opponentUid: 'a',
      board: readyBoard(),
    );
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    await a.start();
    await b.start();
    await pumpEventQueue();
    expect(a.canUseSkill, isTrue);
    expect(b.canUseSkill, isTrue);
    final before = b.board.boardSnapshot;
    final r = await a.castSkill(0, target: center);
    expect(r, isNotNull);
    expect(await a.castSkill(0, target: center), isNull);
    await pumpEventQueue();
    expect(b.opponent!.board, a.board.boardSnapshot);
    expect(b.opponent!.score, a.board.score);
    expect(b.opponent!.skillCastCount, 1);
    expect(b.opponent!.lastSkillKind, 'red');
    expect(b.opponent!.lastSkillStage, 1);
    expect(b.opponent!.skillStage, 0);
    expect(b.board.boardSnapshot, before, reason: '상대 보드를 직접 변경하지 않는다');
    expect(b.opponentSkillAt, isNotNull);
  });
  test('호롱 AI가 충전된 스킬을 실제 발동하고 상대에 동기화한다', () async {
    final server = PvpMemoryServer();
    final sa = InMemoryPvpRoomService(server, 'a'),
        sb = InMemoryPvpRoomService(server, 'b');
    final room = await sa.createRoom(
      settings: const PvpMatchSettings(
        mode: PvpMatchMode.practiceAi,
        rule: PvpBattleRule.skills,
      ),
      displayName: 'a',
    );
    await sb.joinByCode(
      room.code,
      displayName: 'b',
      expectedRule: PvpBattleRule.skills,
    );
    await sa.setReady(room.code, true);
    await sb.setReady(room.code, true);
    final g = List.generate(
      8,
      (y) => List.generate(8, (x) => y == 7 ? 0 : (x + y) % 3 + 1),
    );
    final a = PvpMatchController(
      settings: room.settings,
      service: sa,
      roomCode: room.code,
      opponentUid: 'b',
      board: readyBoard(),
    );
    final b = PvpMatchController(
      settings: room.settings,
      service: sb,
      roomCode: room.code,
      opponentUid: 'a',
      board: LoungePvpBoard.fromState(
        colorCount: 3,
        board: g,
        hand: [one(1), one(2), one(3)],
        skillCharge: 180,
      ),
    );
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    await a.start();
    await b.start();
    await pumpEventQueue();
    expect(b.canUseSkill, isTrue);
    final ai = PvpAiOpponent(controller: b);
    expect(await ai.step(), isTrue);
    await pumpEventQueue();
    expect(b.skillCastCount, 1);
    expect(b.board.skillCharge, 80);
    expect(a.opponent?.lastSkillKind, 'red');
    expect(a.opponent?.board, b.board.boardSnapshot);
  });
  test('구버전 상대의 스냅숏은 스킬 발동을 막는다', () async {
    final server = PvpMemoryServer();
    final sa = InMemoryPvpRoomService(server, 'a'),
        sb = InMemoryPvpRoomService(server, 'b');
    final room = await sa.createRoom(
      settings: const PvpMatchSettings(rule: PvpBattleRule.skills),
      displayName: 'a',
    );
    await sb.joinByCode(
      room.code,
      displayName: 'b',
      expectedRule: PvpBattleRule.skills,
    );
    final a = PvpMatchController(
      settings: room.settings,
      service: sa,
      roomCode: room.code,
      opponentUid: 'b',
      board: readyBoard(),
    );
    addTearDown(a.dispose);
    await a.start();
    await sb.pushSnapshot(
      room.code,
      PvpBoardSnapshot(
        uid: 'b',
        cells: PvpBoardSnapshot.emptyCells,
        score: 0,
        combo: 0,
        pendingTraps: 0,
      ),
    );
    await pumpEventQueue();
    expect(a.skillsCompatible, isFalse);
    expect(await a.castSkill(0, target: center), isNull);
    expect(a.board.skillCharge, 180);
  });
  test('Firestore 문서 계약으로 스킬/보드 전송', () async {
    final store = MemoryPvpDocStore();
    final sa = FirestorePvpRoomService(store, 'a');
    final sb = FirestorePvpRoomService(store, 'b');
    final room = await sa.createRoom(
      settings: const PvpMatchSettings(rule: PvpBattleRule.skills),
      displayName: 'a',
    );
    await sb.joinByCode(
      room.code,
      displayName: 'b',
      expectedRule: PvpBattleRule.skills,
    );
    await sa.setReady(room.code, true);
    await sb.setReady(room.code, true);
    final a = PvpMatchController(
      settings: room.settings,
      service: sa,
      roomCode: room.code,
      opponentUid: 'b',
      board: readyBoard(),
    );
    final b = PvpMatchController(
      settings: room.settings,
      service: sb,
      roomCode: room.code,
      opponentUid: 'a',
      board: readyBoard(),
    );
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    await a.start();
    await b.start();
    await pumpEventQueue();
    expect(a.canUseSkill, isTrue);
    expect(await a.castSkill(0, target: center), isNotNull);
    await pumpEventQueue();
    final doc = await store.get('blockPvpRooms/${room.code}/boards/a');
    expect(doc?['skillCastCount'], 1);
    expect(b.opponent?.board, a.board.boardSnapshot);
    expect(b.opponent?.score, a.board.score);
  });
  test('콤보전 기본값 및 스킬 방 코드/직접 입장 분리', () async {
    final server = PvpMemoryServer(random: math.Random(8));
    final a = InMemoryPvpRoomService(server, 'a'),
        b = InMemoryPvpRoomService(server, 'b');
    final combo = await a.createRoom(
      settings: const PvpMatchSettings(),
      displayName: 'a',
    );
    expect(combo.settings.rule, PvpBattleRule.combo);
    expect(combo.code.length, 6);
    expect(combo.settings.toMap().containsKey('rule'), isFalse);
    final skill = await a.createRoom(
      settings: const PvpMatchSettings(rule: PvpBattleRule.skills),
      displayName: 'a',
    );
    expect(skill.code.startsWith('0'), isTrue);
    expect(skill.code.length, 7);
    await expectLater(
      b.joinByCode(skill.code, displayName: 'b'),
      throwsStateError,
    );
    await expectLater(
      b.joinByCode(
        combo.code,
        displayName: 'b',
        expectedRule: PvpBattleRule.skills,
      ),
      throwsStateError,
    );
    final joined = await b.joinByCode(
      skill.code,
      displayName: 'b',
      expectedRule: PvpBattleRule.skills,
    );
    expect(joined.ruleCompatible, isTrue);
    await a.setReady(skill.code, true);
    await b.setReady(skill.code, true);
    expect(server.rooms[skill.code]?.status, PvpRoomStatus.playing);
    await b.joinByCode(combo.code, displayName: 'b');
    final ca = PvpMatchController(
      settings: combo.settings,
      service: a,
      roomCode: combo.code,
      opponentUid: 'b',
      board: readyBoard(),
    );
    final cb = PvpMatchController(
      settings: combo.settings,
      service: b,
      roomCode: combo.code,
      opponentUid: 'a',
      board: readyBoard(),
    );
    addTearDown(ca.dispose);
    addTearDown(cb.dispose);
    await ca.start();
    await cb.start();
    await pumpEventQueue();
    expect(ca.canUseSkill, isFalse);
    expect(await ca.castSkill(0, target: center), isNull);
  });
  test('구버전이 스킬방 규칙을 지운 문서도 스킬방으로 인식하고 준비를 막는다', () async {
    final store = MemoryPvpDocStore();
    final a = FirestorePvpRoomService(store, 'a');
    final room = await a.createRoom(
      settings: const PvpMatchSettings(rule: PvpBattleRule.skills),
      displayName: 'a',
    );
    final path = FirestorePvpRoomService.roomPath(room.code);
    final doc = (await store.get(path))!;
    final legacy = {
      ...doc,
      'settings': const PvpMatchSettings().toMap(),
      'guest': const PvpRoomPlayer(uid: 'old', name: 'old').toMap(),
    };
    await store.set(path, legacy);
    final restored = await a.watchRoom(room.code).first;
    expect(restored.settings.rule, PvpBattleRule.skills);
    expect(restored.ruleCompatible, isFalse);
    await expectLater(a.setReady(room.code, true), throwsStateError);
    expect((await store.get(path))?['status'], 'waiting');
  });
  test('신규/구버전 스냅숏 직렬화', () {
    final old = PvpBoardSnapshot.fromMap({
      'uid': 'a',
      'cells': PvpBoardSnapshot.emptyCells,
    })!;
    expect(old.skillProtocol, 0);
    final newSnapshot = PvpBoardSnapshot(
      uid: 'a',
      cells: PvpBoardSnapshot.emptyCells,
      score: 12,
      combo: 2,
      pendingTraps: 0,
      skillProtocol: 1,
      skillStage: 2,
      skillCastCount: 3,
      lastSkillKind: 'blackHole',
      lastSkillStage: 3,
    );
    final copy = PvpBoardSnapshot.fromMap(newSnapshot.toMap())!;
    expect(copy.toMap(), newSnapshot.toMap());
  });
}
