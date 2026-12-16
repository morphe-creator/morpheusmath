/// 친구 8인 토너먼트 서버. 대기실(8명 모으기) → 방장이 시드로 대진 생성 → 경기 결과 보고.
///
/// Firestore: `blockPvpTournaments/{code}` = {code, hostUid, settings, players:[{id,name}], bracket}
/// 각 경기는 일반 1:1 방(`blockPvpRooms/{pvpTournamentRoomCode(code, slot)}`)에서 치른다.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_doc_store.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_tournament.dart';

/// 토너먼트 경기 하나의 1:1 방 코드(토너먼트 코드 + 경기 번호).
String pvpTournamentRoomCode(String code, PvpTournamentSlot slot) =>
    '${normalizePvpCode(code)}${(slot.index + 1).toString().padLeft(2, '0')}';

class PvpTournamentLobby {
  const PvpTournamentLobby({
    required this.code,
    required this.hostUid,
    required this.settings,
    required this.players,
    this.bracket,
  });

  final String code;
  final String hostUid;
  final PvpMatchSettings settings;
  final List<PvpTournamentPlayer> players;
  final PvpTournament? bracket;

  bool get full => players.length >= PvpTournament.size;

  Map<String, Object?> toMap() => {
    'code': code,
    'hostUid': hostUid,
    'settings': settings.toMap(),
    'players': [for (final p in players) p.toMap()],
    'bracket': bracket?.toMap(),
  };

  static PvpTournamentLobby fromMap(Map<Object?, Object?> m) => PvpTournamentLobby(
    code: m['code'] as String,
    hostUid: m['hostUid'] as String,
    settings: PvpMatchSettings.fromMap(m['settings']),
    players: [
      for (final p in (m['players'] as List? ?? const [])) PvpTournamentPlayer.fromMap(p as Map<Object?, Object?>),
    ],
    bracket: m['bracket'] is Map ? PvpTournament.fromMap(m['bracket'] as Map<Object?, Object?>) : null,
  );

  PvpTournamentLobby copyWith({List<PvpTournamentPlayer>? players, PvpTournament? bracket}) => PvpTournamentLobby(
    code: code,
    hostUid: hostUid,
    settings: settings,
    players: players ?? this.players,
    bracket: bracket ?? this.bracket,
  );
}

abstract class PvpTournamentService {
  String get myUid;
  Future<PvpTournamentLobby> create({required String name, required PvpMatchSettings settings});
  Future<PvpTournamentLobby> join(String code, {required String name, String? asUid});
  Stream<PvpTournamentLobby> watch(String code);

  /// 방장이 8명이 모였을 때 무작위 대진(2:2:2:2)을 만든다.
  Future<PvpTournamentLobby> start(String code, {required int seed});
  Future<PvpTournamentLobby> report(
    String code,
    PvpTournamentSlot slot, {
    required String winner,
    int scoreA = 0,
    int scoreB = 0,
  });
}

PvpTournamentLobby _joined(PvpTournamentLobby t, String uid, String name) {
  if (t.players.any((p) => p.id == uid)) return t;
  if (t.full) throw StateError('이미 8명이 모였어요.');
  if (t.bracket != null) throw StateError('이미 시작한 토너먼트예요.');
  return t.copyWith(
    players: [
      ...t.players,
      PvpTournamentPlayer(id: uid, name: name),
    ],
  );
}

PvpTournamentLobby _started(PvpTournamentLobby t, String myUid, int seed) {
  if (t.hostUid != myUid) throw StateError('방장만 시작할 수 있어요.');
  if (!t.full) throw StateError('8명이 모여야 시작할 수 있어요(지금 ${t.players.length}명).');
  return t.bracket != null ? t : t.copyWith(bracket: PvpTournament.seeded(t.players, seed: seed));
}

PvpTournamentLobby _reported(PvpTournamentLobby t, PvpTournamentSlot slot, String winner, int a, int b) {
  final br = t.bracket;
  if (br == null) throw StateError('아직 대진이 없어요.');
  final copy = PvpTournament.fromMap(br.toMap());
  copy.report(slot, winner: winner, scoreA: a, scoreB: b);
  return t.copyWith(bracket: copy);
}

String _code(math.Random r) =>
    String.fromCharCodes([for (var i = 0; i < 5; i++) kPvpCodeAlphabet.codeUnitAt(r.nextInt(kPvpCodeAlphabet.length))]);

/// 인메모리 토너먼트 서버 본체(여러 선수 클라이언트가 나눠 쓴다).
class PvpTournamentMemoryHub {
  final Map<String, PvpTournamentLobby> store = {};
  final events = StreamController<PvpTournamentLobby>.broadcast();
}

class InMemoryPvpTournamentService implements PvpTournamentService {
  InMemoryPvpTournamentService(this.myUid, {math.Random? random, PvpTournamentMemoryHub? hub})
    : _random = random ?? math.Random(),
      hub = hub ?? PvpTournamentMemoryHub();

  @override
  final String myUid;
  final math.Random _random;
  final PvpTournamentMemoryHub hub;
  Map<String, PvpTournamentLobby> get _store => hub.store;

  PvpTournamentLobby _put(PvpTournamentLobby t) {
    _store[t.code] = t;
    hub.events.add(t);
    return t;
  }

  PvpTournamentLobby _get(String code) => _store[normalizePvpCode(code)] ?? (throw StateError('토너먼트를 찾을 수 없어요.'));

  @override
  Future<PvpTournamentLobby> create({required String name, required PvpMatchSettings settings}) async {
    var code = _code(_random);
    while (_store.containsKey(code)) {
      code = _code(_random);
    }
    return _put(
      PvpTournamentLobby(
        code: code,
        hostUid: myUid,
        settings: settings,
        players: [PvpTournamentPlayer(id: myUid, name: name)],
      ),
    );
  }

  @override
  Future<PvpTournamentLobby> join(String code, {required String name, String? asUid}) async =>
      _put(_joined(_get(code), asUid ?? myUid, name));

  @override
  Stream<PvpTournamentLobby> watch(String code) async* {
    final c = normalizePvpCode(code);
    final cur = _store[c];
    if (cur != null) yield cur;
    yield* hub.events.stream.where((t) => t.code == c);
  }

  @override
  Future<PvpTournamentLobby> start(String code, {required int seed}) async => _put(_started(_get(code), myUid, seed));

  @override
  Future<PvpTournamentLobby> report(
    String code,
    PvpTournamentSlot slot, {
    required String winner,
    int scoreA = 0,
    int scoreB = 0,
  }) async => _put(_reported(_get(code), slot, winner, scoreA, scoreB));
}

class FirestorePvpTournamentService implements PvpTournamentService {
  FirestorePvpTournamentService(this._store, this.myUid, {math.Random? random}) : _random = random ?? math.Random();

  factory FirestorePvpTournamentService.cloud(FirebaseFirestore db, String uid) =>
      FirestorePvpTournamentService(CloudPvpDocStore(db), uid);

  final PvpDocStore _store;
  final math.Random _random;
  @override
  final String myUid;

  static const String collection = 'blockPvpTournaments';

  static String _path(String code) => '$collection/${normalizePvpCode(code)}';

  Future<PvpTournamentLobby> _update(String code, PvpTournamentLobby Function(PvpTournamentLobby) f) =>
      _store.transaction((tx) async {
        final data = await tx.get(_path(code));
        if (data == null) throw StateError('토너먼트를 찾을 수 없어요.');
        final next = f(PvpTournamentLobby.fromMap(data));
        tx.set(_path(code), next.toMap());
        return next;
      });

  @override
  Future<PvpTournamentLobby> create({required String name, required PvpMatchSettings settings}) async {
    for (var i = 0; i < 8; i++) {
      final code = _code(_random);
      final t = PvpTournamentLobby(
        code: code,
        hostUid: myUid,
        settings: settings,
        players: [PvpTournamentPlayer(id: myUid, name: name)],
      );
      final ok = await _store.transaction((tx) async {
        if (await tx.get(_path(code)) != null) return false;
        tx.set(_path(code), t.toMap());
        return true;
      });
      if (ok) return t;
    }
    throw StateError('토너먼트 코드를 만들지 못했어요.');
  }

  @override
  Future<PvpTournamentLobby> join(String code, {required String name, String? asUid}) =>
      _update(code, (t) => _joined(t, asUid ?? myUid, name));

  @override
  Stream<PvpTournamentLobby> watch(String code) =>
      _store.watchDoc(_path(code)).where((d) => d != null).map((d) => PvpTournamentLobby.fromMap(d!));

  @override
  Future<PvpTournamentLobby> start(String code, {required int seed}) => _update(code, (t) => _started(t, myUid, seed));

  @override
  Future<PvpTournamentLobby> report(
    String code,
    PvpTournamentSlot slot, {
    required String winner,
    int scoreA = 0,
    int scoreB = 0,
  }) => _update(code, (t) => _reported(t, slot, winner, scoreA, scoreB));
}
