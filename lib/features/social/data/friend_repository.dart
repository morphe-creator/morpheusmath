import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/services/display_name_helper.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/inbox_notifications.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';

final friendRepositoryProvider = Provider<FriendRepository>((ref) {
  return FriendRepository(
    ref.watch(cloudSyncServiceProvider),
    ref.watch(sharedPreferencesProvider),
  );
});

/// 친구 요청·수락·관계(친구/선생·학생)·진도 메일.
class FriendRepository {
  FriendRepository(
    this._sync,
    this._prefs, {
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestoreOverride = firestore,
       _authOverride = auth;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;

  final CloudSyncService _sync;
  final SharedPreferences _prefs;

  FirebaseFirestore? get _db =>
      _firestoreOverride ??
      (FirebaseBootstrap.isReady ? FirebaseFirestore.instance : null);

  User? get _user =>
      _authOverride?.currentUser ??
      (FirebaseBootstrap.isReady ? FirebaseAuth.instance.currentUser : null);

  bool get isAvailable => _sync.isCloudAvailable;

  Future<String?> myInviteCode() async {
    final cached = _sync.cachedInviteCode;
    if (_sync.isCloudAvailable) {
      try {
        final ensured = await _sync.ensureUserProfile();
        if (ensured != null && ensured.isNotEmpty) return ensured;
      } catch (_) {
        // fall through to cache / doc read
      }
    }
    final uid = _user?.uid;
    final db = _db;
    if (uid == null || db == null) return cached;
    final snap = await db.collection('users').doc(uid).get();
    final code = snap.data()?['inviteCode']?.toString();
    if (code != null && code.isNotEmpty) return code;
    return cached;
  }

  /// 아이디코드 또는 구글 이메일로 관계 요청 보내기.
  Future<String?> sendRequestByInviteCode(
    String code, {
    RelationOffer relation = RelationOffer.friend,
  }) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '클라우드 로그인 필요';

    final target = await _sync.fetchByInviteCodeOrEmail(code);
    if (target == null) {
      return code.contains('@') ? '이메일을 찾을 수 없습니다' : '아이디코드를 찾을 수 없습니다';
    }
    return _sendConnectionRequest(target.uid, relation);
  }

  Future<String?> sendRelationChange(String otherUid, RelationOffer relation) =>
      _sendConnectionRequest(otherUid, relation, requireExisting: true);

  Future<String?> _sendConnectionRequest(
    String targetUid,
    RelationOffer relation, {
    bool requireExisting = false,
  }) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '클라우드 로그인 필요';
    if (targetUid == me.uid) return '자기 자신은 추가할 수 없습니다';
    Map<String, dynamic>? current;
    final existing = await db
        .collection('friendships')
        .where('uids', arrayContains: me.uid)
        .get();
    for (final d in existing.docs) {
      final uids =
          (d.data()['uids'] as List?)?.map((e) => e.toString()).toList() ?? [];
      if (uids.contains(targetUid) && d.data()['status'] == 'accepted') {
        current = d.data();
        break;
      }
    }

    if (requireExisting && current == null) return '연결된 상대만 관계를 변경할 수 있습니다';
    if (current != null) {
      final currentOffer = current['relation'] != 'teacher_student'
          ? RelationOffer.friend
          : current['teacherUid'] == me.uid
          ? RelationOffer.iAmTeacher
          : RelationOffer.iAmStudent;
      if (currentOffer == relation) return '이미 같은 관계로 연결되어 있습니다';
    }

    final outgoing = await db
        .collection('friendRequests')
        .where('fromUid', isEqualTo: me.uid)
        .get();
    if (outgoing.docs.any(
      (d) => d.data()['toUid'] == targetUid && d.data()['status'] == 'pending',
    )) {
      return '이미 요청을 보냈습니다';
    }
    final incoming = await incomingRequests();
    if (incoming.any((r) => r.fromUid == targetUid)) {
      return '상대가 보낸 신청이 있습니다. 우편함에서 수락해 주세요.';
    }

    await db.collection('friendRequests').add({
      'fromUid': me.uid,
      'toUid': targetUid,
      'fromName': resolveDisplayName(_prefs, user: me),
      'status': 'pending',
      'relationOffer': relation.wire,
      'kind': current == null ? 'connection' : 'relation_change',
      if (current != null)
        'baseRelation': {
          'relation': current['relation'] ?? 'friend',
          'teacherUid': _uidField(current['teacherUid']),
          'studentUid': _uidField(current['studentUid']),
          'version': _versionField(
            current['updatedAt'] ?? current['createdAt'],
          ),
        },
      'createdAt': DateTime.now().toIso8601String(),
    });
    return null;
  }

  List<FriendRequest> _pendingRequests(
    QuerySnapshot<Map<String, dynamic>> snap,
  ) {
    final requests = snap.docs
        .map((d) => FriendRequest.fromDoc(d.id, d.data()))
        .where((r) => r.status == FriendRequestStatus.pending)
        .toList();
    requests.sort(
      (a, b) => (b.createdAt ?? DateTime(1970)).compareTo(
        a.createdAt ?? DateTime(1970),
      ),
    );
    return requests;
  }

  Future<List<FriendRequest>> incomingRequests() async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return const [];
    return _pendingRequests(
      await db
          .collection('friendRequests')
          .where('toUid', isEqualTo: me.uid)
          .get(),
    );
  }

  Stream<List<FriendRequest>> watchIncomingRequests() {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return Stream.value(const []);
    return db
        .collection('friendRequests')
        .where('toUid', isEqualTo: me.uid)
        .snapshots()
        .map(_pendingRequests);
  }

  Stream<List<FriendLink>> watchFriends() {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return Stream.value(const []);
    return db
        .collection('friendships')
        .where('uids', arrayContains: me.uid)
        .snapshots()
        .asyncMap((_) => listFriends());
  }

  Stream<CloudUserProfile?> watchProfile(String uid) {
    final db = _db;
    if (db == null) return Stream.value(null);
    return db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map(
          (d) => d.exists ? CloudUserProfile.fromMap(d.id, d.data()!) : null,
        );
  }

  Future<void> acceptRequest(String requestId) =>
      _respondToRequest(requestId, true);

  Future<void> rejectRequest(String requestId) =>
      _respondToRequest(requestId, false);

  Future<void> _respondToRequest(String requestId, bool accept) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) throw StateError('로그인이 필요합니다.');
    final requestRef = db.collection('friendRequests').doc(requestId);

    String? friendshipDocId;
    if (accept) {
      final peek = await requestRef.get();
      if (!peek.exists) throw StateError('신청이 삭제되었습니다.');
      final peekReq = FriendRequest.fromDoc(peek.id, peek.data()!);
      final pair = [peekReq.fromUid, peekReq.toUid]..sort();
      friendshipDocId = '${pair[0]}_${pair[1]}';
      if (peekReq.isRelationChange) {
        friendshipDocId = await _resolveFriendshipDocId(
          db,
          me.uid,
          peekReq.fromUid == me.uid ? peekReq.toUid : peekReq.fromUid,
          preferredId: friendshipDocId,
        );
        if (friendshipDocId == null) {
          throw StateError('연결된 관계를 찾지 못했습니다. 새로고침 후 다시 시도해 주세요.');
        }
      }
    }

    await db.runTransaction((transaction) async {
      final snap = await transaction.get(requestRef);
      if (!snap.exists) throw StateError('신청이 삭제되었습니다.');
      final request = FriendRequest.fromDoc(snap.id, snap.data()!);
      if (request.toUid != me.uid) throw StateError('받은 신청만 처리할 수 있습니다.');
      if (request.status != FriendRequestStatus.pending) {
        if (request.status ==
            (accept
                ? FriendRequestStatus.accepted
                : FriendRequestStatus.rejected)) {
          return;
        }
        throw StateError('이미 처리된 신청입니다.');
      }
      if (accept) {
        final data = request.acceptedFriendship(me.uid);
        final pair = data['uids'] as List<String>;
        final docId = friendshipDocId ?? pair.join('_');
        final friendshipRef = db.collection('friendships').doc(docId);
        if (request.isRelationChange) {
          final existing = await transaction.get(friendshipRef);
          final current = existing.data();
          if (!_baseRelationMatches(current, request.baseRelation)) {
            throw StateError('관계가 변경되었습니다. 새 관계 변경 신청을 보내 주세요.');
          }
          data['createdAt'] = current?['createdAt'] ?? data['createdAt'];
          data['updatedAt'] = DateTime.now().toIso8601String();
        }
        transaction.set(friendshipRef, data);
      }
      // 관계 생성과 신청 상태 변경은 함께 성공하거나 함께 취소된다.
      transaction.update(requestRef, {
        'status': accept ? 'accepted' : 'rejected',
        'respondedAt': DateTime.now().toIso8601String(),
      });
    });
  }

  /// null / 누락 / '' 를 같은 빈 값으로 본다.
  static String _uidField(dynamic v) {
    if (v == null) return '';
    return v.toString();
  }

  static String _versionField(dynamic v) {
    if (v == null) return '';
    if (v is Timestamp) {
      return v.toDate().toIso8601String();
    }
    return v.toString();
  }

  bool _baseRelationMatches(
    Map<String, dynamic>? current,
    Map<String, dynamic> base,
  ) {
    if (current == null || current['status'] != 'accepted') return false;
    if ((current['relation'] ?? 'friend').toString() !=
        (base['relation'] ?? 'friend').toString()) {
      return false;
    }
    if (_uidField(current['teacherUid']) != _uidField(base['teacherUid'])) {
      return false;
    }
    if (_uidField(current['studentUid']) != _uidField(base['studentUid'])) {
      return false;
    }
    final liveVersion = _versionField(
      current['updatedAt'] ?? current['createdAt'],
    );
    final snapVersion = _versionField(base['version']);
    return liveVersion == snapVersion;
  }

  /// 정렬 uid 문서가 없으면 uids 쿼리로 실제 문서를 찾는다.
  Future<String?> _resolveFriendshipDocId(
    FirebaseFirestore db,
    String myUid,
    String otherUid, {
    String? preferredId,
  }) async {
    if (preferredId != null) {
      final preferred = await db
          .collection('friendships')
          .doc(preferredId)
          .get();
      if (preferred.exists && preferred.data()?['status'] == 'accepted') {
        return preferredId;
      }
    }
    final q = await db
        .collection('friendships')
        .where('uids', arrayContains: myUid)
        .get();
    for (final d in q.docs) {
      final data = d.data();
      if (data['status'] != 'accepted') continue;
      final uids =
          (data['uids'] as List?)?.map((e) => e.toString()).toList() ?? [];
      if (uids.contains(otherUid)) return d.id;
    }
    return null;
  }

  Future<List<FriendLink>> listFriends() async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return const [];

    final q = await db
        .collection('friendships')
        .where('uids', arrayContains: me.uid)
        .get();

    final out = <FriendLink>[];
    for (final d in q.docs) {
      final data = d.data();
      if (data['status'] != 'accepted') continue;
      final uids =
          (data['uids'] as List?)?.map((e) => e.toString()).toList() ?? [];
      final other = uids.firstWhere((u) => u != me.uid, orElse: () => '');
      if (other.isEmpty) continue;
      final profile = await _sync.fetchUser(other);
      if (profile == null) continue;
      final relRaw = (data['relation'] ?? 'friend').toString();
      final relation = relRaw == 'teacher_student'
          ? FriendshipRelation.teacherStudent
          : FriendshipRelation.friend;
      out.add(
        FriendLink(
          uid: profile.uid,
          displayName: profile.displayName,
          email: profile.email,
          photoUrl: profile.photoUrl,
          progress: profile.progress,
          relation: relation,
          teacherUid: data['teacherUid']?.toString(),
          studentUid: data['studentUid']?.toString(),
          inviteCode: profile.inviteCode,
        ),
      );
    }
    out.sort((a, b) => a.displayName.compareTo(b.displayName));
    return out;
  }

  /// 내가 선생님인 학생 목록.
  Future<List<FriendLink>> listMyStudents() async {
    final me = _user;
    if (me == null) return const [];
    final all = await listFriends();
    return all.where((f) => f.isMyStudent(me.uid)).toList();
  }

  /// 일방 관계 단절. friendship 삭제 + 양쪽 pending 신청 정리.
  /// 상대는 친구 화면 새로고침 시 목록에서 사라진다.
  Future<void> leaveFriendship(String otherUid) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) {
      throw StateError('로그인이 필요합니다.');
    }
    if (otherUid.isEmpty || otherUid == me.uid) {
      throw StateError('잘못된 상대입니다.');
    }

    final fid = await _resolveFriendshipDocId(db, me.uid, otherUid);
    if (fid != null) {
      await db.collection('friendships').doc(fid).delete();
    }

    // 재신청이 막히지 않도록 양쪽 pending 요청 삭제.
    final outgoing = await db
        .collection('friendRequests')
        .where('fromUid', isEqualTo: me.uid)
        .where('toUid', isEqualTo: otherUid)
        .get();
    final incoming = await db
        .collection('friendRequests')
        .where('fromUid', isEqualTo: otherUid)
        .where('toUid', isEqualTo: me.uid)
        .get();
    final batch = db.batch();
    var n = 0;
    for (final d in [...outgoing.docs, ...incoming.docs]) {
      if (d.data()['status'] == 'pending') {
        batch.delete(d.reference);
        n++;
      }
    }
    if (n > 0) await batch.commit();
  }

  Future<void> removeFriend(String otherUid) => leaveFriendship(otherUid);

  /// 선택한 사람에게 진도 상황 메일 전송.
  Future<String?> sendProgressMail({
    required String toUid,
    String? note,
  }) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '클라우드 로그인 필요';
    if (toUid == me.uid) return '자기 자신에게는 보낼 수 없습니다';

    await _sync.pushAll();
    final progress = _sync.buildLocalProgress();
    final name = resolveDisplayName(_prefs, user: me);
    final subject = note?.trim().isNotEmpty == true
        ? note!.trim()
        : '$name 님의 진도 상황';

    await db.collection('progressMails').add({
      'fromUid': me.uid,
      'toUid': toUid,
      'fromName': name,
      'subject': subject,
      'progress': progress.toMap(),
      'read': false,
      'createdAt': DateTime.now().toIso8601String(),
    });
    return null;
  }

  Future<List<ProgressMail>> listInbox() async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return const [];
    final q = await db
        .collection('progressMails')
        .where('toUid', isEqualTo: me.uid)
        .get();
    final list = q.docs
        .map((d) => ProgressMail.fromDoc(d.id, d.data()))
        .toList();
    list.sort((a, b) {
      final at = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bt = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bt.compareTo(at);
    });
    return list;
  }

  Future<List<ProgressMail>> listSent() async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return const [];
    final q = await db
        .collection('progressMails')
        .where('fromUid', isEqualTo: me.uid)
        .get();
    final list = q.docs
        .map((d) => ProgressMail.fromDoc(d.id, d.data()))
        .toList();
    list.sort((a, b) {
      final at = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bt = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bt.compareTo(at);
    });
    return list;
  }

  Future<void> markMailRead(String mailId) async {
    final db = _db;
    if (db == null) return;
    await db.collection('progressMails').doc(mailId).update({'read': true});
  }

  Future<bool> isAdmin() async {
    return AdminConfig.isAdminEmail(_user?.email);
  }

  /// 아이디코드로 만능 별 선물. 관리자(admins/{uid})만 Firestore 규칙상 성공.
  Future<String?> sendOmniGift({
    required String inviteCode,
    required int redStars,
    String? message,
  }) async {
    try {
      final me = _user;
      final db = _db;
      if (me == null || db == null) return '클라우드 로그인 필요';
      if (redStars < 1 || redStars > 9999) return '별은 1~9999개';
      final target = await _sync.fetchByInviteCodeOrEmail(inviteCode);
      if (target == null) {
        return inviteCode.contains('@') ? '이메일을 찾을 수 없습니다' : '아이디코드를 찾을 수 없습니다';
      }
      if (target.uid == me.uid) return '자기 자신에게는 보낼 수 없습니다';
      final name = resolveDisplayName(_prefs, user: me);
      final subject = (message != null && message.trim().isNotEmpty)
          ? message.trim()
          : '만능 별 $redStars개';
      await db.collection('giftMails').add({
        'fromUid': me.uid,
        'toUid': target.uid,
        'fromName': name,
        'subject': subject,
        'redStars': redStars,
        'claimed': false,
        'createdAt': DateTime.now().toIso8601String(),
      });
      return null;
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') return '별 보내기 권한이 없습니다.';
      if (error.code == 'unavailable') return '네트워크가 불안정합니다. 다시 시도해 주세요.';
      return '별 보내기에 실패했습니다. 다시 시도해 주세요.';
    } catch (_) {
      return '별 보내기에 실패했습니다. 다시 시도해 주세요.';
    }
  }

  Future<List<GiftMail>> listGiftInbox() async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return const [];
    final q = await db
        .collection('giftMails')
        .where('toUid', isEqualTo: me.uid)
        .get();
    final list = q.docs.map((d) => GiftMail.fromDoc(d.id, d.data())).toList();
    list.sort((a, b) {
      final at = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bt = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bt.compareTo(at);
    });
    return list;
  }

  /// 수령 표시. 이미 받은 우편이면 0.
  Future<int> markGiftClaimed(String mailId) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return 0;
    final ref = db.collection('giftMails').doc(mailId);
    final snap = await ref.get();
    if (!snap.exists) return 0;
    final data = snap.data()!;
    if (data['toUid']?.toString() != me.uid) return 0;
    if (data['claimed'] == true) return 0;
    final amount = (data['redStars'] as num?)?.toInt() ?? 0;
    if (amount <= 0) return 0;
    await ref.update({
      'claimed': true,
      'claimedAt': DateTime.now().toIso8601String(),
    });
    return amount;
  }

  /// 받은 신청 + 받지 않은 선물 + 읽지 않은 진도 메일 개수.
  Future<int> countUnreadNotifications({
    Set<String> locallyClaimed = const {},
  }) async {
    if (_user == null || _db == null) return 0;
    final incoming = await incomingRequests();
    final mails = await listInbox();
    final gifts = await listGiftInbox();
    return InboxNotifications.total(
      incomingRequests: incoming.length,
      unclaimedGifts: gifts
          .where(
            (g) => InboxNotifications.isUnclaimedGift(
              g,
              locallyClaimed: locallyClaimed,
            ),
          )
          .length,
      unreadMails: mails.where((m) => !m.read).length,
    );
  }

  Future<String?> deleteProgressMail(String mailId) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '클라우드 로그인 필요';
    final ref = db.collection('progressMails').doc(mailId);
    final snap = await ref.get();
    if (!snap.exists) return null;
    final data = snap.data()!;
    final toUid = data['toUid']?.toString();
    final fromUid = data['fromUid']?.toString();
    if (toUid != me.uid && fromUid != me.uid) {
      return '이 우편을 지울 수 없습니다';
    }
    await ref.delete();
    return null;
  }

  Future<String?> deleteGiftMail(
    String mailId, {
    Set<String> locallyClaimed = const {},
  }) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '클라우드 로그인 필요';
    final ref = db.collection('giftMails').doc(mailId);
    final snap = await ref.get();
    if (!snap.exists) return null;
    final data = snap.data()!;
    final toUid = data['toUid']?.toString();
    final fromUid = data['fromUid']?.toString();
    if (toUid != me.uid && fromUid != me.uid) {
      return '이 우편을 지울 수 없습니다';
    }
    final gift = GiftMail.fromDoc(mailId, data);
    if (!InboxNotifications.canDeleteGift(
      gift,
      locallyClaimed: locallyClaimed,
    )) {
      return '아직 받지 않은 선물은 지울 수 없습니다';
    }
    await ref.delete();
    return null;
  }

  /// 읽은 진도 메일과 이미 받은 선물만 저장소에서 지운다.
  Future<int> deleteReadInbox({Set<String> locallyClaimed = const {}}) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return 0;
    final plan = InboxBulkPlan.readOnly(
      mails: await listInbox(),
      gifts: await listGiftInbox(),
      locallyClaimed: locallyClaimed,
    );
    final result = await deleteInboxItems(
      mailIds: plan.mailIds,
      giftIds: plan.giftIds,
      locallyClaimed: locallyClaimed,
    );
    return result.deleted;
  }

  /// 고른 우편을 batch로 한 번에 지운다.
  /// 내 우편함(toUid가 나)에 있는 것만 지우고, 받지 않은 선물은 서버 상태를
  /// 다시 확인해서 남겨 둔다.
  Future<InboxBulkDeleteResult> deleteInboxItems({
    Iterable<String> mailIds = const [],
    Iterable<String> giftIds = const [],
    Set<String> locallyClaimed = const {},
  }) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return const InboxBulkDeleteResult();
    final wantMail = mailIds.toSet();
    final wantGift = giftIds.toSet();
    final mails = wantMail.isEmpty ? <ProgressMail>[] : await listInbox();
    final gifts = wantGift.isEmpty ? <GiftMail>[] : await listGiftInbox();
    final deleteMailIds = <String>[
      for (final m in mails)
        if (wantMail.contains(m.id)) m.id,
    ];
    final deleteGiftIds = <String>[];
    var skipped = 0;
    for (final g in gifts) {
      if (!wantGift.contains(g.id)) continue;
      if (InboxNotifications.canBulkDeleteGift(
        g,
        locallyClaimed: locallyClaimed,
      )) {
        deleteGiftIds.add(g.id);
      } else {
        skipped++;
      }
    }
    final refs = <DocumentReference<Map<String, dynamic>>>[
      for (final id in deleteMailIds) db.collection('progressMails').doc(id),
      for (final id in deleteGiftIds) db.collection('giftMails').doc(id),
    ];
    var i = 0;
    while (i < refs.length) {
      final batch = db.batch();
      final end = (i + 450) < refs.length ? (i + 450) : refs.length;
      for (final ref in refs.sublist(i, end)) {
        batch.delete(ref);
      }
      await batch.commit();
      i = end;
    }
    return InboxBulkDeleteResult(
      deletedMailIds: deleteMailIds,
      deletedGiftIds: deleteGiftIds,
      skippedUnclaimed: skipped,
    );
  }

  /// 계정 삭제: 나와 관련된 소셜·우편 문서 전부 제거.
  FirebaseFirestore? get _deletionDb {
    final override = _firestoreOverride;
    if (override != null) return override;
    if (!FirebaseBootstrap.isInitialized) return null;
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  User? get _deletionUser {
    final override = _authOverride?.currentUser;
    if (override != null) return override;
    if (!FirebaseBootstrap.isInitialized) return null;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// 계정 삭제: 나와 관련된 소셜·우편 문서 전부 제거.
  /// 동의 게이트와 무관하게 현재 로그인 UID의 문서만 지운다.
  /// 실행할 수 없으면 성공으로 넘기지 않는다.
  Future<void> deleteMySocialData({String? expectedUid}) async {
    final me = _deletionUser;
    final db = _deletionDb;
    if (me == null || db == null) {
      throw StateError('친구·우편 데이터를 지울 수 없어 계정 삭제를 보류했습니다. 다시 시도해 주세요.');
    }
    final uid = expectedUid ?? me.uid;
    if (_deletionUser?.uid != uid) {
      throw StateError('계정이 바뀌어 계정 삭제를 보류했습니다. 다시 시도해 주세요.');
    }

    void ensureUid() {
      if (_deletionUser?.uid != uid) {
        throw StateError('Account changed during deletion');
      }
    }

    Future<void> deleteByQuery(Query<Map<String, dynamic>> query) async {
      while (true) {
        ensureUid();
        final snap = await query
            .limit(200)
            .get(const GetOptions(source: Source.server));
        ensureUid();
        if (snap.docs.isEmpty) break;
        final batch = db.batch();
        for (final doc in snap.docs) {
          batch.delete(doc.reference);
        }
        ensureUid();
        await batch.commit();
        ensureUid();
        if (snap.docs.length < 200) break;
      }
    }

    await deleteByQuery(
      db.collection('friendRequests').where('fromUid', isEqualTo: uid),
    );
    await deleteByQuery(
      db.collection('friendRequests').where('toUid', isEqualTo: uid),
    );
    await deleteByQuery(
      db.collection('friendships').where('uids', arrayContains: uid),
    );
    await deleteByQuery(
      db.collection('progressMails').where('fromUid', isEqualTo: uid),
    );
    await deleteByQuery(
      db.collection('progressMails').where('toUid', isEqualTo: uid),
    );
    await deleteByQuery(
      db.collection('giftMails').where('fromUid', isEqualTo: uid),
    );
    await deleteByQuery(
      db.collection('giftMails').where('toUid', isEqualTo: uid),
    );
    await deleteByQuery(
      db.collection('assignments').where('teacherUid', isEqualTo: uid),
    );
    await deleteByQuery(
      db.collection('assignments').where('studentUid', isEqualTo: uid),
    );
  }
}
