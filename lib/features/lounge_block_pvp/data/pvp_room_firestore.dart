/// Firestore 대전 서버. 기존 학습 대결(`duelRooms`)과 같은 방식으로 방 문서 + 하위 컬렉션을 쓴다.
///
/// ```
/// blockPvpRooms/{code}               PvpRoomState.toMap() + updatedAt
/// blockPvpRooms/{code}/traps/{id}    PvpTrapPacket.toMap()   (toUid로 받는 쪽만 구독)
/// blockPvpRooms/{code}/boards/{uid}  PvpBoardSnapshot.toMap() (상대 실시간 미니 화면)
/// ```
/// 저장소는 [PvpDocStore] 포트로 받는다(앱: [CloudPvpDocStore], 테스트: [MemoryPvpDocStore]).
/// 보안 규칙 제안은 PC 패키지 `MANIFEST.md`에 적어 두었다(방 참가자만 읽기/쓰기, 보드는 본인 uid만 쓰기).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_doc_store.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';

class FirestorePvpRoomService implements PvpRoomService {
  FirestorePvpRoomService(
    this._store,
    this.myUid, {
    math.Random? random,
    int Function()? nowMs,
  }) : _random = random ?? math.Random(),
       _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  /// 앱에서 쓰는 Cloud Firestore 연결.
  factory FirestorePvpRoomService.cloud(FirebaseFirestore db, String uid) =>
      FirestorePvpRoomService(CloudPvpDocStore(db), uid);

  final PvpDocStore _store;
  final math.Random _random;
  final int Function() _nowMs;

  @override
  final String myUid;

  @override
  bool get isAvailable => myUid.isNotEmpty;

  static const String collection = 'blockPvpRooms';

  static String roomPath(String code) =>
      '$collection/${normalizePvpCode(code)}';

  String _newCode() => String.fromCharCodes([
    for (var i = 0; i < kPvpCodeLength; i++)
      kPvpCodeAlphabet.codeUnitAt(_random.nextInt(kPvpCodeAlphabet.length)),
  ]);

  PvpRoomState _parse(PvpDoc? data) {
    final s = PvpRoomState.fromMap(data);
    if (s == null) throw StateError('방을 찾을 수 없어요.');
    return s;
  }

  PvpDoc _write(PvpRoomState s) => {...s.toMap(), 'updatedAt': _nowMs()};

  @override
  Future<PvpRoomState> createRoom({
    required PvpMatchSettings settings,
    required String displayName,
    String statsLabel = '',
    String? fixedCode,
  }) async {
    for (var attempt = 0; attempt < 8; attempt++) {
      final base = fixedCode != null ? normalizePvpCode(fixedCode) : _newCode();
      final code = settings.rule == PvpBattleRule.skills ? '0$base' : base;
      final created = await _store.transaction<PvpRoomState?>((tx) async {
        if (await tx.get(roomPath(code)) != null) return null;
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
        tx.set(roomPath(code), {..._write(s), 'createdAt': _nowMs()});
        return s;
      });
      if (created != null) return created;
      if (fixedCode != null)
        return joinByCode(
          code,
          displayName: displayName,
          statsLabel: statsLabel,
          expectedRule: settings.rule,
        );
    }
    throw StateError('방 코드를 만들지 못했어요. 다시 시도해 주세요.');
  }

  @override
  Future<PvpRoomState> joinByCode(
    String code, {
    required String displayName,
    String statsLabel = '',
    PvpBattleRule expectedRule = PvpBattleRule.combo,
  }) {
    final path = roomPath(code);
    return _store.transaction<PvpRoomState>((tx) async {
      final r = _parse(await tx.get(path));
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
      tx.set(path, _write(s));
      return s;
    });
  }

  @override
  Future<void> setReady(String code, bool ready) {
    final path = roomPath(code);
    return _store.transaction<void>((tx) async {
      final r = _parse(await tx.get(path));
      if (ready && !r.ruleCompatible)
        throw StateError('스킬전은 두 선수 모두 앱 업데이트가 필요해요.');
      final host = r.host.uid == myUid ? r.host.copyWith(ready: ready) : r.host;
      final guest = r.guest?.uid == myUid
          ? r.guest!.copyWith(ready: ready)
          : r.guest;
      final start =
          host.ready &&
          (guest?.ready ?? false) &&
          r.status == PvpRoomStatus.waiting;
      tx.set(
        path,
        _write(
          PvpRoomState(
            code: r.code,
            settings: r.settings,
            status: start ? PvpRoomStatus.playing : r.status,
            host: host,
            guest: guest,
            startAtMs: start
                ? _nowMs() + PvpRules.countdownSeconds * 1000
                : r.startAtMs,
            results: r.results,
          ),
        ),
      );
    });
  }

  @override
  Stream<PvpRoomState> watchRoom(String code) => _store
      .watchDoc(roomPath(code))
      .map(PvpRoomState.fromMap)
      .where((s) => s != null)
      .cast<PvpRoomState>();

  @override
  Future<void> sendTraps(PvpTrapPacket packet) => _store.set(
    '${roomPath(packet.roomCode)}/traps/${packet.id}',
    packet.toMap(),
  );

  /// where 하나만 쓴다(복합 색인 불필요). 순서는 seq로 클라이언트에서 맞춘다.
  @override
  Stream<PvpTrapPacket> watchIncomingTraps(String code) => _store
      .watchChanges(
        '${roomPath(code)}/traps',
        whereField: 'toUid',
        isEqualTo: myUid,
        addedOnly: true,
      )
      .expand(
        (changes) =>
            [
                for (final c in changes) PvpTrapPacket.fromMap(c.$2),
              ].whereType<PvpTrapPacket>().toList()
              ..sort((a, b) => a.seq.compareTo(b.seq)),
      );

  @override
  Future<void> pushSnapshot(String code, PvpBoardSnapshot snapshot) =>
      _store.set('${roomPath(code)}/boards/${snapshot.uid}', snapshot.toMap());

  @override
  Stream<PvpBoardSnapshot> watchOpponentSnapshot(String code) => _store
      .watchChanges('${roomPath(code)}/boards')
      .expand(
        (changes) => [
          for (final c in changes)
            if (c.$1 != myUid) PvpBoardSnapshot.fromMap(c.$2),
        ].whereType<PvpBoardSnapshot>(),
      );

  @override
  Future<void> submitResult(String code, PvpPlayerResult result) {
    final path = roomPath(code);
    return _store.transaction<void>((tx) async {
      final r = _parse(await tx.get(path));
      final results = {...r.results, result.uid: result};
      tx.set(
        path,
        _write(
          PvpRoomState(
            code: r.code,
            settings: r.settings,
            status: results.length >= 2 ? PvpRoomStatus.finished : r.status,
            host: r.host,
            guest: r.guest,
            startAtMs: r.startAtMs,
            results: results,
          ),
        ),
      );
    });
  }

  @override
  Future<void> leave(String code) {
    final path = roomPath(code);
    return _store.transaction<void>((tx) async {
      final r = PvpRoomState.fromMap(await tx.get(path));
      if (r == null) return;
      final guestLeavesLobby =
          r.status == PvpRoomStatus.waiting && r.guest?.uid == myUid;
      tx.set(
        path,
        _write(
          PvpRoomState(
            code: r.code,
            settings: r.settings,
            status: guestLeavesLobby ? r.status : PvpRoomStatus.finished,
            host: guestLeavesLobby ? r.host.copyWith(ready: false) : r.host,
            guest: guestLeavesLobby ? null : r.guest,
            startAtMs: r.startAtMs,
            results: r.results,
          ),
        ),
      );
    });
  }
}
