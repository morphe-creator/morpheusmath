/// 인메모리 대전 서버. 오프라인 테스트·AI 연습·박스 하네스에서 Firestore 대신 쓴다.
/// 한 [PvpMemoryServer]를 여러 [InMemoryPvpRoomService](선수마다 하나)가 나눠 쓰면
/// 실제 서버처럼 방·함정 패킷·보드 스냅숏이 오간다.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';

class PvpMemoryServer {
  PvpMemoryServer({math.Random? random, int Function()? nowMs})
    : _random = random ?? math.Random(),
      nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final math.Random _random;
  final int Function() nowMs;

  final Map<String, PvpRoomState> rooms = {};
  final Map<String, List<PvpTrapPacket>> traps = {};
  final Map<String, Map<String, PvpBoardSnapshot>> boards = {};
  final _roomEvents = StreamController<PvpRoomState>.broadcast();
  final _trapEvents = StreamController<PvpTrapPacket>.broadcast();
  final _boardEvents = StreamController<(String, PvpBoardSnapshot)>.broadcast();

  String newCode({bool skills = false}) {
    while (true) {
      final base = String.fromCharCodes([
        for (var i = 0; i < kPvpCodeLength; i++)
          kPvpCodeAlphabet.codeUnitAt(_random.nextInt(kPvpCodeAlphabet.length)),
      ]);
      final code = skills ? '0$base' : base;
      if (!rooms.containsKey(code)) return code;
    }
  }

  void _put(PvpRoomState s) {
    rooms[s.code] = s;
    _roomEvents.add(s);
  }

  Future<void> dispose() async {
    await _roomEvents.close();
    await _trapEvents.close();
    await _boardEvents.close();
  }
}

class InMemoryPvpRoomService implements PvpRoomService {
  InMemoryPvpRoomService(this.server, this.myUid);

  final PvpMemoryServer server;

  @override
  final String myUid;

  @override
  bool get isAvailable => true;

  PvpRoomState _room(String code) {
    final r = server.rooms[normalizePvpCode(code)];
    if (r == null) throw StateError('방을 찾을 수 없어요.');
    return r;
  }

  @override
  Future<PvpRoomState> createRoom({
    required PvpMatchSettings settings,
    required String displayName,
    String statsLabel = '',
    String? fixedCode,
  }) async {
    final skills = settings.rule == PvpBattleRule.skills;
    final base = fixedCode == null ? null : normalizePvpCode(fixedCode);
    final fixed = base == null
        ? null
        : skills
        ? '0$base'
        : base;
    if (fixed != null && server.rooms.containsKey(fixed)) {
      return joinByCode(
        fixed,
        displayName: displayName,
        statsLabel: statsLabel,
        expectedRule: settings.rule,
      );
    }
    final code = fixed ?? server.newCode(skills: skills);
    final s = PvpRoomState(
      code: code,
      settings: settings,
      status: PvpRoomStatus.waiting,
      host: PvpRoomPlayer(
        uid: myUid,
        name: displayName,
        statsLabel: statsLabel,
        skillProtocol: 1,
      ),
    );
    server.traps[code] = [];
    server.boards[code] = {};
    server._put(s);
    return s;
  }

  @override
  Future<PvpRoomState> joinByCode(
    String code, {
    required String displayName,
    String statsLabel = '',
    PvpBattleRule expectedRule = PvpBattleRule.combo,
  }) async {
    final r = _room(code);
    if (r.settings.rule != expectedRule)
      throw StateError('이 방은 ${r.settings.rule.label}이에요. 경기 방식을 변경해 주세요.');
    if (expectedRule == PvpBattleRule.skills && r.host.skillProtocol != 1)
      throw StateError('방장의 앱 업데이트가 필요해요.');
    if (r.host.uid == myUid || r.guest?.uid == myUid) return r;
    if (r.full || r.status != PvpRoomStatus.waiting) {
      throw StateError('이미 가득 찬 방이에요.');
    }
    final s = PvpRoomState(
      code: r.code,
      settings: r.settings,
      status: r.status,
      host: r.host,
      guest: PvpRoomPlayer(
        uid: myUid,
        name: displayName,
        statsLabel: statsLabel,
        skillProtocol: 1,
      ),
    );
    server._put(s);
    return s;
  }

  @override
  Future<void> setReady(String code, bool ready) async {
    final r = _room(code);
    if (ready && !r.ruleCompatible)
      throw StateError('스킬전은 두 선수 모두 앱 업데이트가 필요해요.');
    final host = r.host.uid == myUid ? r.host.copyWith(ready: ready) : r.host;
    final guest = r.guest?.uid == myUid
        ? r.guest!.copyWith(ready: ready)
        : r.guest;
    final both = host.ready && (guest?.ready ?? false);
    final start = both && r.status == PvpRoomStatus.waiting;
    server._put(
      PvpRoomState(
        code: r.code,
        settings: r.settings,
        status: start ? PvpRoomStatus.playing : r.status,
        host: host,
        guest: guest,
        startAtMs: start
            ? server.nowMs() + PvpRules.countdownSeconds * 1000
            : r.startAtMs,
        results: r.results,
      ),
    );
  }

  @override
  Stream<PvpRoomState> watchRoom(String code) => Stream.multi((out) {
    final c = normalizePvpCode(code);
    final sub = server._roomEvents.stream
        .where((s) => s.code == c)
        .listen(out.add, onError: out.addError, onDone: out.close);
    out.onCancel = sub.cancel;
    final cur = server.rooms[c];
    if (cur != null) out.add(cur);
  });

  @override
  Future<void> sendTraps(PvpTrapPacket packet) async {
    final list = server.traps.putIfAbsent(packet.roomCode, () => []);
    if (list.any((p) => p.id == packet.id)) return;
    list.add(packet);
    server._trapEvents.add(packet);
  }

  @override
  Stream<PvpTrapPacket> watchIncomingTraps(String code) => Stream.multi((out) {
    final c = normalizePvpCode(code);
    final sub = server._trapEvents.stream
        .where((p) => p.roomCode == c && p.toUid == myUid)
        .listen(out.add, onError: out.addError, onDone: out.close);
    out.onCancel = sub.cancel;
    final existing = [...?server.traps[c]]
      ..sort((a, b) => a.seq.compareTo(b.seq));
    for (final p in existing) {
      if (p.toUid == myUid) out.add(p);
    }
  });

  @override
  Future<void> pushSnapshot(String code, PvpBoardSnapshot snapshot) async {
    final c = normalizePvpCode(code);
    server.boards.putIfAbsent(c, () => {})[snapshot.uid] = snapshot;
    server._boardEvents.add((c, snapshot));
  }

  @override
  Stream<PvpBoardSnapshot> watchOpponentSnapshot(String code) => Stream.multi((
    out,
  ) {
    final c = normalizePvpCode(code);
    final sub = server._boardEvents.stream
        .where((e) => e.$1 == c && e.$2.uid != myUid)
        .listen((e) => out.add(e.$2), onError: out.addError, onDone: out.close);
    out.onCancel = sub.cancel;
    for (final s in [...?server.boards[c]?.values]) {
      if (s.uid != myUid) out.add(s);
    }
  });

  @override
  Future<void> submitResult(String code, PvpPlayerResult result) async {
    final r = _room(code);
    final results = {...r.results, result.uid: result};
    final done = results.length >= 2;
    server._put(
      PvpRoomState(
        code: r.code,
        settings: r.settings,
        status: done ? PvpRoomStatus.finished : r.status,
        host: r.host,
        guest: r.guest,
        startAtMs: r.startAtMs,
        results: results,
      ),
    );
  }

  @override
  Future<void> leave(String code) async {
    final r = server.rooms[normalizePvpCode(code)];
    if (r == null) return;
    if (r.status == PvpRoomStatus.waiting && r.guest?.uid == myUid) {
      server._put(
        PvpRoomState(
          code: r.code,
          settings: r.settings,
          status: r.status,
          host: r.host.copyWith(ready: false),
        ),
      );
      return;
    }
    server._put(
      PvpRoomState(
        code: r.code,
        settings: r.settings,
        status: PvpRoomStatus.finished,
        host: r.host,
        guest: r.guest,
        startAtMs: r.startAtMs,
        results: r.results,
      ),
    );
  }
}
