/// 대전모드 서버 프로토콜(방 · 함정 패킷 · 보드 스냅숏 · 결과).
///
/// 서버(Firestore) 구조 — `FirestorePvpRoomService`:
/// ```
/// blockPvpRooms/{code}                 방 문서: 설정·상태·두 선수·준비·시작 시각·결과
/// blockPvpRooms/{code}/traps/{id}      함정 패킷(보낸 쪽 → 받는 쪽, 타일 목록)
/// blockPvpRooms/{code}/boards/{uid}    선수별 보드 스냅숏(상대 실시간 미니 화면용)
/// ```
/// 오프라인·테스트·AI 연습은 같은 인터페이스의 `InMemoryPvpRoomService`를 쓴다.
library;

import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';

/// 방 상태.
enum PvpRoomStatus {
  /// 상대를 기다리는 중(초대 코드 공유).
  waiting,

  /// 둘 다 준비 완료 → [PvpRoomState.startAtMs]에 시작(3초 카운트다운).
  playing,

  /// 끝남(결과 두 개가 모였거나 한쪽이 나감).
  finished;

  static PvpRoomStatus fromName(Object? v) => values.firstWhere(
    (s) => s.name == v,
    orElse: () => PvpRoomStatus.waiting,
  );
}

class PvpRoomPlayer {
  const PvpRoomPlayer({
    required this.uid,
    required this.name,
    this.ready = false,
    this.statsLabel = '',
    this.skillProtocol = 0,
  });

  final String uid;
  final String name;
  final bool ready;
  final String statsLabel;
  final int skillProtocol;

  PvpRoomPlayer copyWith({bool? ready}) => PvpRoomPlayer(
    uid: uid,
    name: name,
    ready: ready ?? this.ready,
    statsLabel: statsLabel,
    skillProtocol: skillProtocol,
  );

  Map<String, Object?> toMap() => {
    'uid': uid,
    'name': name,
    'ready': ready,
    'statsLabel': statsLabel,
    if (skillProtocol > 0) 'skillProtocol': skillProtocol,
  };

  static PvpRoomPlayer? fromMap(Object? raw) {
    if (raw is! Map || raw['uid'] is! String) return null;
    return PvpRoomPlayer(
      uid: raw['uid'] as String,
      name: (raw['name'] as String?) ?? '',
      ready: raw['ready'] == true,
      statsLabel: (raw['statsLabel'] as String?) ?? '',
      skillProtocol: (raw['skillProtocol'] as num?)?.toInt() ?? 0,
    );
  }
}

/// 한 선수의 경기 결과(서버에 올린다).
class PvpPlayerResult {
  const PvpPlayerResult({
    required this.uid,
    required this.score,
    required this.maxCombo,
    required this.trapsSent,
    this.trapsOffset = 0,
    this.trapsReceived = 0,
    required this.ko,
  });

  final String uid;
  final int score;
  final int maxCombo;
  final int trapsSent;
  final int trapsOffset;
  final int trapsReceived;
  final bool ko;

  Map<String, Object?> toMap() => {
    'uid': uid,
    'score': score,
    'maxCombo': maxCombo,
    'trapsSent': trapsSent,
    'trapsOffset': trapsOffset,
    'trapsReceived': trapsReceived,
    'ko': ko,
  };

  static PvpPlayerResult? fromMap(Object? raw) {
    if (raw is! Map || raw['uid'] is! String) return null;
    int i(String k) => (raw[k] as num?)?.toInt() ?? 0;
    return PvpPlayerResult(
      uid: raw['uid'] as String,
      score: i('score'),
      maxCombo: i('maxCombo'),
      trapsSent: i('trapsSent'),
      trapsOffset: i('trapsOffset'),
      trapsReceived: i('trapsReceived'),
      ko: raw['ko'] == true,
    );
  }
}

class PvpRoomState {
  const PvpRoomState({
    required this.code,
    required this.settings,
    required this.status,
    required this.host,
    this.guest,
    this.startAtMs,
    this.results = const {},
  });

  /// 초대 코드(= 방 문서 id).
  final String code;
  final PvpMatchSettings settings;
  final PvpRoomStatus status;
  final PvpRoomPlayer host;
  final PvpRoomPlayer? guest;
  final int? startAtMs;
  final Map<String, PvpPlayerResult> results;

  bool get full => guest != null;
  bool get bothReady => host.ready && (guest?.ready ?? false);
  bool get ruleCompatible =>
      settings.rule == PvpBattleRule.combo ||
      (host.skillProtocol == 1 && guest?.skillProtocol == 1);

  PvpRoomPlayer? player(String uid) =>
      host.uid == uid ? host : (guest?.uid == uid ? guest : null);

  PvpRoomPlayer? opponentOf(String uid) =>
      host.uid == uid ? guest : (guest?.uid == uid ? host : null);

  Map<String, Object?> toMap() => {
    'code': code,
    'settings': settings.toMap(),
    'status': status.name,
    'host': host.toMap(),
    'guest': guest?.toMap(),
    'startAtMs': startAtMs,
    'results': {for (final e in results.entries) e.key: e.value.toMap()},
  };

  static PvpRoomState? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final host = PvpRoomPlayer.fromMap(raw['host']);
    if (host == null) return null;
    final rs = raw['results'];
    final code = (raw['code'] as String?) ?? '';
    final settings = PvpMatchSettings.fromMap(raw['settings']);
    return PvpRoomState(
      code: code,
      // 구버전 클라이언트가 문서를 다시 써도 스킬 방을 콤보 방으로 바꾸지 않는다.
      settings: code.startsWith('0')
          ? settings.copyWith(rule: PvpBattleRule.skills)
          : settings,
      status: PvpRoomStatus.fromName(raw['status']),
      host: host,
      guest: PvpRoomPlayer.fromMap(raw['guest']),
      startAtMs: (raw['startAtMs'] as num?)?.toInt(),
      results: {
        if (rs is Map)
          for (final e in rs.entries)
            if (PvpPlayerResult.fromMap(e.value) != null)
              e.key.toString(): PvpPlayerResult.fromMap(e.value)!,
      },
    );
  }
}

/// 함정 패킷: 콤보가 끊긴 순간 보낸 쪽이 서버에 올리고, 받는 쪽이 구독해 예고 바에 쌓는다.
class PvpTrapPacket {
  const PvpTrapPacket({
    required this.id,
    required this.roomCode,
    required this.fromUid,
    required this.toUid,
    required this.seq,
    required this.tiles,
    required this.combo,
    this.offset = 0,
    this.sentAtMs = 0,
  });

  final String id;
  final String roomCode;
  final String fromUid;
  final String toUid;

  /// 보낸 쪽 기준 순번(1부터). 받는 쪽은 이 순서로 쌓는다.
  final int seq;

  /// 함정 타일 목록(벽돌 9 · 금속 10).
  final List<int> tiles;

  /// 공격을 만든 콤보 수.
  final int combo;

  /// 보내기 전 내 예고 바에서 상쇄한 양(연출용).
  final int offset;
  final int sentAtMs;

  int get count => tiles.length;

  Map<String, Object?> toMap() => {
    'id': id,
    'roomCode': roomCode,
    'fromUid': fromUid,
    'toUid': toUid,
    'seq': seq,
    'tiles': tiles,
    'combo': combo,
    'offset': offset,
    'sentAtMs': sentAtMs,
  };

  static PvpTrapPacket? fromMap(Object? raw) {
    if (raw is! Map || raw['id'] is! String) return null;
    final tiles = raw['tiles'];
    return PvpTrapPacket(
      id: raw['id'] as String,
      roomCode: (raw['roomCode'] as String?) ?? '',
      fromUid: (raw['fromUid'] as String?) ?? '',
      toUid: (raw['toUid'] as String?) ?? '',
      seq: (raw['seq'] as num?)?.toInt() ?? 0,
      tiles: tiles is List
          ? [for (final t in tiles) (t as num).toInt()]
          : const [],
      combo: (raw['combo'] as num?)?.toInt() ?? 0,
      offset: (raw['offset'] as num?)?.toInt() ?? 0,
      sentAtMs: (raw['sentAtMs'] as num?)?.toInt() ?? 0,
    );
  }
}

/// 상대 실시간 미니 화면용 보드 스냅숏. 8×8 칸은 64글자 문자열(칸 값 0~11을 0-9,a,b)로 줄인다.
class PvpBoardSnapshot {
  const PvpBoardSnapshot({
    required this.uid,
    required this.cells,
    required this.score,
    required this.combo,
    required this.pendingTraps,
    this.pendingPreview = const [],
    this.maxCombo = 0,
    this.trapsSent = 0,
    this.trapsOffset = 0,
    this.trapsReceived = 0,
    this.alive = true,
    this.rev = 0,
    this.skillProtocol = 0,
    this.skillStage = 0,
    this.skillCastCount = 0,
    this.lastSkillKind = '',
    this.lastSkillStage = 0,
  });

  final String uid;
  final String cells;
  final int score;
  final int combo;
  final int pendingTraps;

  /// 예고 바 앞쪽 최대 12개.
  final List<int> pendingPreview;
  final int maxCombo;
  final int trapsSent;
  final int trapsOffset;
  final int trapsReceived;
  final bool alive;
  final int rev;

  /// 0=구버전(스킬 미지원). 같은 버전의 두 선수끼리만 발동을 허용한다.
  final int skillProtocol;
  final int skillStage;
  final int skillCastCount;
  final String lastSkillKind;
  final int lastSkillStage;

  static const int n = PvpRules.boardSize;

  static String encodeBoard(List<List<int>> board) => [
    for (final r in board)
      for (final v in r) v.toRadixString(16),
  ].join();

  static List<List<int>> decodeBoard(String cells) => List.generate(
    n,
    (y) => List.generate(n, (x) {
      final i = y * n + x;
      return i < cells.length ? (int.tryParse(cells[i], radix: 16) ?? 0) : 0;
    }),
  );

  static final String emptyCells = List.filled(n * n, '0').join();

  List<List<int>> get board => decodeBoard(cells);

  Map<String, Object?> toMap() => {
    'uid': uid,
    'cells': cells,
    'score': score,
    'combo': combo,
    'pendingTraps': pendingTraps,
    'pendingPreview': pendingPreview,
    'maxCombo': maxCombo,
    'trapsSent': trapsSent,
    'trapsOffset': trapsOffset,
    'trapsReceived': trapsReceived,
    'alive': alive,
    'rev': rev,
    'skillProtocol': skillProtocol,
    'skillStage': skillStage,
    'skillCastCount': skillCastCount,
    'lastSkillKind': lastSkillKind,
    'lastSkillStage': lastSkillStage,
  };

  static PvpBoardSnapshot? fromMap(Object? raw) {
    if (raw is! Map || raw['uid'] is! String) return null;
    int i(String k) => (raw[k] as num?)?.toInt() ?? 0;
    final pv = raw['pendingPreview'];
    return PvpBoardSnapshot(
      uid: raw['uid'] as String,
      cells: (raw['cells'] as String?) ?? emptyCells,
      score: i('score'),
      combo: i('combo'),
      pendingTraps: i('pendingTraps'),
      pendingPreview: pv is List
          ? [for (final t in pv) (t as num).toInt()]
          : const [],
      maxCombo: i('maxCombo'),
      trapsSent: i('trapsSent'),
      trapsOffset: i('trapsOffset'),
      trapsReceived: i('trapsReceived'),
      alive: raw['alive'] != false,
      rev: i('rev'),
      skillProtocol: i('skillProtocol'),
      skillStage: i('skillStage'),
      skillCastCount: i('skillCastCount'),
      lastSkillKind: (raw['lastSkillKind'] as String?) ?? '',
      lastSkillStage: i('lastSkillStage'),
    );
  }
}

/// 대전 방 서버. Firestore 구현과 인메모리 구현이 같은 계약을 지킨다.
abstract class PvpRoomService {
  /// 이 기기 선수의 uid.
  String get myUid;

  /// 서버를 쓸 수 있는지(Firestore는 로그인 필요, 인메모리는 늘 true).
  bool get isAvailable;

  /// 방을 만든다. [fixedCode]를 주면(토너먼트 경기) 그 코드로 만들고, 이미 있으면 그 방에 들어간다.
  Future<PvpRoomState> createRoom({
    required PvpMatchSettings settings,
    required String displayName,
    String statsLabel = '',
    String? fixedCode,
  });

  /// 초대 코드로 들어간다. 없거나 가득 찼으면 [StateError].
  Future<PvpRoomState> joinByCode(
    String code, {
    required String displayName,
    String statsLabel = '',
    PvpBattleRule expectedRule = PvpBattleRule.combo,
  });

  /// 준비 완료. 둘 다 준비되면 서버가 `playing` + 3초 뒤 시작 시각을 기록한다.
  Future<void> setReady(String code, bool ready);

  Stream<PvpRoomState> watchRoom(String code);

  /// 함정 패킷을 서버에 올린다(받는 쪽 [PvpTrapPacket.toUid]).
  Future<void> sendTraps(PvpTrapPacket packet);

  /// 나에게 온 함정 패킷(새로 도착한 것만, seq 순).
  Stream<PvpTrapPacket> watchIncomingTraps(String code);

  /// 내 보드 스냅숏을 서버에 올린다.
  Future<void> pushSnapshot(String code, PvpBoardSnapshot snapshot);

  /// 상대 보드 스냅숏(실시간 미니 화면).
  Stream<PvpBoardSnapshot> watchOpponentSnapshot(String code);

  Future<void> submitResult(String code, PvpPlayerResult result);

  Future<void> leave(String code);
}

/// 초대 코드 글자(헷갈리는 0·O·1·I 제외).
const String kPvpCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const int kPvpCodeLength = 6;

String normalizePvpCode(String raw) =>
    raw.trim().toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
