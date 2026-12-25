/// 4층 블록게임 대전모드 친구 초대(초대 코드 입력 없이 친구 목록에서 바로 부르기).
///
/// 서버(Firestore) 구조 — 학습 대결 `duelInvites`와 같은 모양(fromUid/toUid/status)으로 따로 둔다:
/// ```
/// blockPvpInvites/{방코드}_{받는uid}   PvpFriendInvite.toMap()
/// ```
/// - 문서 id를 「방 코드 + 받는 사람」으로 고정해 같은 방에서 같은 친구에게 겹쳐 보내지 않는다.
/// - 방장만 보낼 수 있고(대기 중 · 빈자리 있는 방), 받는 사람은 상태(status·respondedAtMs)만 바꾼다.
/// - 5분([kPvpInviteTtl])이 지나면 받는 쪽에서 띄우지 않는다.
/// 학습 대결 초대(`duelInvites`)와 섞지 않는 이유: 옛 버전 앱의 학습 대결 팝업이 블록게임 초대를 잘못 띄우지 않게.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_doc_store.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_firestore.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';

/// 초대가 살아 있는 시간.
const Duration kPvpInviteTtl = Duration(minutes: 5);

enum PvpInviteStatus {
  pending,
  accepted,
  declined,

  /// 방이 사라졌거나 가득 차서 쓸 수 없게 된 초대.
  cancelled;

  static PvpInviteStatus fromName(Object? v) => values.firstWhere(
    (s) => s.name == v,
    orElse: () => PvpInviteStatus.cancelled,
  );
}

class PvpFriendInvite {
  const PvpFriendInvite({
    required this.id,
    required this.roomCode,
    required this.fromUid,
    required this.fromName,
    required this.toUid,
    this.toName = '',
    required this.settings,
    required this.status,
    required this.createdAtMs,
    required this.expiresAtMs,
    this.respondedAtMs,
  });

  final String id;
  final String roomCode;
  final String fromUid;
  final String fromName;
  final String toUid;
  final String toName;
  final PvpMatchSettings settings;
  final PvpInviteStatus status;
  final int createdAtMs;
  final int expiresAtMs;
  final int? respondedAtMs;

  PvpMatchMode get mode => settings.mode;

  bool isExpired(int nowMs) => nowMs >= expiresAtMs;

  /// 받는 쪽이 아직 수락/거절할 수 있는지.
  bool isActionable(int nowMs) =>
      status == PvpInviteStatus.pending && !isExpired(nowMs);

  static String docId(String roomCode, String toUid) =>
      '${normalizePvpCode(roomCode)}_$toUid';

  PvpFriendInvite copyWith({PvpInviteStatus? status, int? respondedAtMs}) =>
      PvpFriendInvite(
        id: id,
        roomCode: roomCode,
        fromUid: fromUid,
        fromName: fromName,
        toUid: toUid,
        toName: toName,
        settings: settings,
        status: status ?? this.status,
        createdAtMs: createdAtMs,
        expiresAtMs: expiresAtMs,
        respondedAtMs: respondedAtMs ?? this.respondedAtMs,
      );

  PvpDoc toMap() => {
    'roomCode': roomCode,
    'fromUid': fromUid,
    'fromName': fromName,
    'toUid': toUid,
    'toName': toName,
    'mode': settings.mode.id,
    'settings': settings.toMap(),
    'status': status.name,
    'createdAtMs': createdAtMs,
    'expiresAtMs': expiresAtMs,
    'respondedAtMs': respondedAtMs,
  };

  static PvpFriendInvite? fromMap(String id, Object? raw) {
    if (raw is! Map || raw['roomCode'] is! String || raw['toUid'] is! String)
      return null;
    int i(String k) => (raw[k] as num?)?.toInt() ?? 0;
    return PvpFriendInvite(
      id: id,
      roomCode: raw['roomCode'] as String,
      fromUid: (raw['fromUid'] as String?) ?? '',
      fromName: (raw['fromName'] as String?) ?? '친구',
      toUid: raw['toUid'] as String,
      toName: (raw['toName'] as String?) ?? '',
      settings: PvpMatchSettings.fromMap(raw['settings']),
      status: PvpInviteStatus.fromName(raw['status']),
      createdAtMs: i('createdAtMs'),
      expiresAtMs: i('expiresAtMs'),
      respondedAtMs: (raw['respondedAtMs'] as num?)?.toInt(),
    );
  }
}

/// 초대 시트에 보여 줄 친구 한 명.
class PvpInviteFriend {
  const PvpInviteFriend({
    required this.uid,
    required this.name,
    this.label = '친구',
  });
  final String uid;
  final String name;

  /// 친구 / 학생 / 선생님.
  final String label;
}

/// 친구 초대 서버. Firestore([CloudPvpDocStore])와 테스트([MemoryPvpDocStore])가 같은 코드를 쓴다.
class PvpFriendInviteService {
  PvpFriendInviteService(this._store, this.myUid, {int Function()? nowMs})
    : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  factory PvpFriendInviteService.cloud(FirebaseFirestore db, String uid) =>
      PvpFriendInviteService(CloudPvpDocStore(db), uid);

  final PvpDocStore _store;
  final int Function() _nowMs;
  final String myUid;

  static const String collection = 'blockPvpInvites';

  static String invitePath(String id) => '$collection/$id';

  int get nowMs => _nowMs();

  /// 방장이 대기방에서 친구를 부른다. 이미 살아 있는 초대가 있으면 [StateError].
  Future<PvpFriendInvite> sendInvite({
    required String roomCode,
    required String fromName,
    required PvpInviteFriend friend,
  }) async {
    if (myUid.isEmpty) throw StateError('로그인하면 친구를 초대할 수 있어요.');
    if (friend.uid.isEmpty || friend.uid == myUid)
      throw StateError('초대할 수 없는 상대예요.');
    final code = normalizePvpCode(roomCode);
    final id = PvpFriendInvite.docId(code, friend.uid);
    return _store.transaction<PvpFriendInvite>((tx) async {
      final room = PvpRoomState.fromMap(
        await tx.get(FirestorePvpRoomService.roomPath(code)),
      );
      if (room == null) throw StateError('방을 찾을 수 없어요.');
      if (room.host.uid != myUid) throw StateError('방장만 친구를 초대할 수 있어요.');
      if (room.status != PvpRoomStatus.waiting)
        throw StateError('이미 시작된 방이에요.');
      if (room.guest?.uid == friend.uid) throw StateError('이미 방에 들어온 친구예요.');
      if (room.full) throw StateError('방이 가득 찼어요.');
      final now = _nowMs();
      final old = PvpFriendInvite.fromMap(id, await tx.get(invitePath(id)));
      if (old != null && old.isActionable(now)) {
        throw StateError('${friend.name}님에게 이미 초대를 보냈어요.');
      }
      final invite = PvpFriendInvite(
        id: id,
        roomCode: code,
        fromUid: myUid,
        fromName: fromName,
        toUid: friend.uid,
        toName: friend.name,
        settings: room.settings,
        status: PvpInviteStatus.pending,
        createdAtMs: now,
        expiresAtMs: now + kPvpInviteTtl.inMilliseconds,
      );
      tx.set(invitePath(id), invite.toMap());
      return invite;
    });
  }

  /// 나에게 온 초대(새로 오거나 바뀐 것). 만료 여부는 받는 쪽에서 [PvpFriendInvite.isActionable]로 거른다.
  Stream<List<PvpFriendInvite>> watchIncoming() => _store
      .watchChanges(collection, whereField: 'toUid', isEqualTo: myUid)
      .map(
        (changes) => [
          for (final c in changes) PvpFriendInvite.fromMap(c.$1, c.$2),
        ].whereType<PvpFriendInvite>().toList(),
      );

  /// 내가 보낸 초대의 상태 변화(수락·거절 표시용).
  Stream<List<PvpFriendInvite>> watchSent() => _store
      .watchChanges(collection, whereField: 'fromUid', isEqualTo: myUid)
      .map(
        (changes) => [
          for (final c in changes) PvpFriendInvite.fromMap(c.$1, c.$2),
        ].whereType<PvpFriendInvite>().toList(),
      );

  /// 초대를 다시 읽어 아직 수락할 수 있는지 확인한다.
  Future<PvpFriendInvite> _checkActionable(PvpFriendInvite invite) async {
    final cur = PvpFriendInvite.fromMap(
      invite.id,
      await _store.get(invitePath(invite.id)),
    );
    if (cur == null || cur.toUid != myUid) throw StateError('초대를 찾을 수 없어요.');
    if (cur.status != PvpInviteStatus.pending) throw StateError('이미 처리된 초대예요.');
    if (cur.isExpired(_nowMs())) throw StateError('초대 시간이 지났어요.');
    return cur;
  }

  Future<void> _setStatus(PvpFriendInvite invite, PvpInviteStatus status) =>
      _store.set(
        invitePath(invite.id),
        invite.copyWith(status: status, respondedAtMs: _nowMs()).toMap(),
      );

  /// 수락: 초대가 살아 있으면 [rooms]로 그 방에 들어가고 초대를 accepted로 바꾼다.
  /// 방이 없거나 가득 찼으면 초대를 cancelled로 바꾸고 [StateError]를 다시 던진다.
  Future<PvpRoomState> accept(
    PvpFriendInvite invite, {
    required PvpRoomService rooms,
    required String displayName,
    String statsLabel = '',
  }) async {
    final cur = await _checkActionable(invite);
    final PvpRoomState room;
    try {
      room = await rooms.joinByCode(
        cur.roomCode,
        displayName: displayName,
        statsLabel: statsLabel,
        expectedRule: cur.settings.rule,
      );
    } on StateError {
      await _setStatus(cur, PvpInviteStatus.cancelled);
      rethrow;
    }
    await _setStatus(cur, PvpInviteStatus.accepted);
    return room;
  }

  Future<void> decline(PvpFriendInvite invite) async {
    final cur =
        PvpFriendInvite.fromMap(
          invite.id,
          await _store.get(invitePath(invite.id)),
        ) ??
        invite;
    if (cur.status != PvpInviteStatus.pending) return;
    await _setStatus(cur, PvpInviteStatus.declined);
  }
}

/// 로그인 uid를 실시간으로 따라간다(앱 시작 뒤 로그인해도 초대를 받도록).
final pvpInviteAuthUidProvider = StreamProvider<String?>((ref) {
  if (!FirebaseBootstrap.isReady) return Stream.value(null);
  try {
    return FirebaseAuth.instance.authStateChanges().map((u) => u?.uid);
  } catch (_) {
    return Stream.value(null);
  }
});

/// 친구 초대 서버(로그인 안 했으면 null → 친구 초대 버튼·수신 팝업 비활성).
final pvpFriendInviteServiceProvider = Provider<PvpFriendInviteService?>((ref) {
  final uid = ref.watch(pvpInviteAuthUidProvider).value;
  if (uid == null || uid.isEmpty) return null;
  return PvpFriendInviteService.cloud(FirebaseFirestore.instance, uid);
});

/// 초대 시트에 띄울 친구 목록(기존 친구·사제 관계 목록을 그대로 쓴다).
final pvpInviteFriendsLoaderProvider =
    Provider<Future<List<PvpInviteFriend>> Function()>((ref) {
      return () async {
        final repo = ref.read(friendRepositoryProvider);
        final myUid = ref.read(pvpInviteAuthUidProvider).value ?? '';
        final friends = await repo.listFriends();
        return [
          for (final f in friends)
            PvpInviteFriend(
              uid: f.uid,
              name: f.displayName,
              label: f.relationLabelFor(myUid),
            ),
        ];
      };
    });

/// 지금 블록게임 대전 화면([LoungePvpBattleScreen])이 떠 있는지. 대전 화면이 열릴 때 [enter], 닫힐 때 [leave].
/// 화면을 바꿔 끼울 때(결과 → 다음 단계)처럼 잠깐 두 화면이 겹쳐도 맞게 세도록 개수로 센다.
class PvpBattlePresence {
  PvpBattlePresence._();

  static int _count = 0;
  static final ValueNotifier<int> _revision = ValueNotifier<int>(0);

  static bool get inBattle => _count > 0;

  /// 대전이 시작되거나 끝날 때 알려 준다.
  static Listenable get changes => _revision;

  static void enter() {
    _count++;
    _revision.value++;
  }

  static void leave() {
    if (_count > 0) _count--;
    _revision.value++;
  }

  /// 테스트에서 처음 상태로 되돌린다.
  @visibleForTesting
  static void resetForTest() {
    _count = 0;
  }
}
