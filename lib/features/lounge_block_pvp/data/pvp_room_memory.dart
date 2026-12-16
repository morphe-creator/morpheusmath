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

  String newCode() {
    while (true) {
      final code = String.fromCharCodes([
        for (var i = 0; i < kPvpCodeLength; i++) kPvpCodeAlphabet.codeUnitAt(_random.nextInt(kPvpCodeAlphabet.length)),
      ]);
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
    if (fixedCode != null && server.rooms.containsKey(normalizePvpCode(fixedCode))) {
      return joinByCode(fixedCode, displayName: displayName, statsLabel: statsLabel);
    }
    final code = fixedCode != null ? normalizePvpCode(fixedCode) : server.newCode();
    final s = PvpRoomState(
      code: code,
      settings: settings,
      status: PvpRoomStatus.waiting,
      host: PvpRoomPlayer(uid: myUid, name: displayName, statsLabel: statsLabel),
    );
    server.traps[code] = [];
    server.boards[code] = {};
    server._put(s);
    return s;
  }

  @override
  Future<PvpRoomState> joinByCode(String code, {required String displayName, String statsLabel = ''}) async {
    final r = _room(code);
    if (r.host.uid == myUid || r.guest?.uid == myUid) return r;
    if (r.full || r.status != PvpRoomStatus.waiting) {
      throw StateError('이미 가득 찬 방이에요.');
    }
    final s = PvpRoomState(
      code: r.code,
      settings: r.settings,
      status: r.status,
      host: r.host,
      guest: PvpRoomPlayer(uid: myUid, name: displayName, statsLabel: statsLabel),
    );
    server._put(s);
    return s;
  }

  @override
  Future<void> setReady(String code, bool ready) async {
    final r = _room(code);
    final host = r.host.uid == myUid ? r.host.copyWith(ready: ready) : r.host;
    final guest = r.guest?.uid == myUid ? r.guest!.copyWith(ready: ready) : r.guest;
    final both = host.ready && (guest?.ready ?? false);
    final start = both && r.status == PvpRoomStatus.waiting;
    server._put(
      PvpRoomState(
        code: r.code,
        settings: r.settings,
        status: start ? PvpRoomStatus.playing : r.status,
        host: host,
        guest: guest,
        startAtMs: start ? server.nowMs() + PvpRules.countdownSeconds * 1000 : r.startAtMs,
        results: r.results,
      ),
    );
  }

  @override
  Stream<PvpRoomState> watchRoom(String code) async* {
    final c = normalizePvpCode(code);
    final cur = server.rooms[c];
    if (cur != null) yield cur;
    yield* server._roomEvents.stream.where((s) => s.code == c);
  }

  @override
  Future<void> sendTraps(PvpTrapPacket packet) async {
    final list = server.traps.putIfAbsent(packet.roomCode, () => []);
    if (list.any((p) => p.id == packet.id)) return;
    list.add(packet);
    server._trapEvents.add(packet);
  }

  @override
  Stream<PvpTrapPacket> watchIncomingTraps(String code) async* {
    final c = normalizePvpCode(code);
    final existing = [...?server.traps[c]]..sort((a, b) => a.seq.compareTo(b.seq));
    for (final p in existing) {
      if (p.toUid == myUid) yield p;
    }
    yield* server._trapEvents.stream.where((p) => p.roomCode == c && p.toUid == myUid);
  }

  @override
  Future<void> pushSnapshot(String code, PvpBoardSnapshot snapshot) async {
    final c = normalizePvpCode(code);
    server.boards.putIfAbsent(c, () => {})[snapshot.uid] = snapshot;
    server._boardEvents.add((c, snapshot));
  }

  @override
  Stream<PvpBoardSnapshot> watchOpponentSnapshot(String code) async* {
    final c = normalizePvpCode(code);
    for (final s in [...?server.boards[c]?.values]) {
      if (s.uid != myUid) yield s;
    }
    yield* server._boardEvents.stream.where((e) => e.$1 == c && e.$2.uid != myUid).map((e) => e.$2);
  }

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
        PvpRoomState(code: r.code, settings: r.settings, status: r.status, host: r.host.copyWith(ready: false)),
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
