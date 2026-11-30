import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/features/duel/data/duel_online_bands.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/domain/duel_answer_mode.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/duel/domain/duel_online_presence.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/features/duel/domain/duel_rating.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';

final duelRepositoryProvider = Provider<DuelRepository>((ref) {
  return DuelRepository(
    ref.watch(cloudSyncServiceProvider),
    onWinnerRefund: (amount, roomId) => ref
        .read(gamificationRepositoryProvider)
        .addStars(
          StarKind.yellow,
          amount,
          category: StarLedgerCategory.refund,
          labelKo: '학습 대결 1등 환급',
          contentId: roomId,
        ),
  );
});

class DuelRepository {
  DuelRepository(this._sync, {this.onWinnerRefund});

  final CloudSyncService _sync;

  /// 온라인 대결 1등에게 준비 때 낸 노랑 별을 돌려준다(별은 기기 지갑에 있다).
  final Future<void> Function(int amount, String roomId)? onWinnerRefund;

  FirebaseFirestore? get _db =>
      FirebaseBootstrap.isReady ? FirebaseFirestore.instance : null;

  User? get _user =>
      FirebaseBootstrap.isReady ? FirebaseAuth.instance.currentUser : null;

  bool get isAvailable =>
      _sync.isCloudAvailable && _db != null && _user != null;

  String? get myUid => _user?.uid;

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _db!.collection('duelRooms');

  CollectionReference<Map<String, dynamic>> get _invites =>
      _db!.collection('duelInvites');

  final Set<String> _expiring = {};

  static const int minQuestionCount = 10;
  static const int maxQuestionCount = 50;

  /// 방 만들기 화면에서 고를 수 있는 문항 수.
  static const List<int> questionCountOptions =
      DuelOnlineSettings.questionCountOptions;

  Future<String> createRoom({
    required HomeworkSubject subject,
    required List<String> stageIds,
    required List<String> stageTitles,
    int maxPlayers = StarEconomy.duelMaxPlayers,
    int questionCount = StarEconomy.duelDefaultQuestionCount,
    int timeLimitMinutes = 5,
    int settleSeconds = DuelSettleLimit.defaultSeconds,
    String? characterId,
    String? backgroundId,
    String? frameId,
    DuelAnswerMode answerMode = DuelAnswerMode.choice,
  }) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) {
      throw StateError('클라우드 로그인이 필요합니다.');
    }
    final mode = DuelAnswerMode.effective(subject, answerMode);
    final stats = await loadMyStats();
    final count = questionCount.clamp(
      DuelRepository.minQuestionCount,
      DuelRepository.maxQuestionCount,
    );
    // 모든 참가자가 같은 순서를 보도록 방을 만들 때 한 번만 섞고 씨앗을 남긴다.
    final seed = Random().nextInt(0x7fffffff);
    final List<WordTheme> wordThemes = subject == HomeworkSubject.word
        ? await wordRepository.loadThemes()
        : const [];
    final koreanVocabularyEntries = subject == HomeworkSubject.koreanVocab
        ? await KoreanVocabularyTrainingRepository.load()
        : const <KoreanVocabularyTrainingEntry>[];
    final questions = DuelQuestionFactory.build(
      subject: subject,
      stageIds: stageIds,
      count: count,
      seed: seed,
      wordThemes: wordThemes,
      koreanVocabularyEntries: koreanVocabularyEntries,
      answerMode: mode,
    );
    if (questions.isEmpty) {
      throw StateError(
        '선택한 범위에서 대결 문항을 만들지 못했습니다. '
        '다른 단원이나 과목을 선택해 주세요.',
      );
    }
    if (questions.length < count) {
      throw StateError(
        '선택한 범위에서 ${mode.isHandwriting ? '필기로 낼 수 있는' : '만들 수 있는'} 문항은 ${questions.length}개입니다. '
        '문항 수를 줄이거나 범위를 더 선택해 주세요.',
      );
    }
    final name = _myName();
    final photo = me.photoURL;
    final now = DateTime.now();
    final host = DuelMember(
      uid: me.uid,
      displayName: name,
      photoUrl: photo,
      characterId: characterId,
      backgroundId: backgroundId,
      frameId: frameId,
      status: DuelMemberStatus.joined,
      stats: stats,
    );
    final doc = _rooms.doc();
    await doc.set({
      'hostUid': me.uid,
      'status': DuelRoomStatus.waiting.name,
      'subject': subject.wire,
      'stageIds': stageIds,
      'stageTitles': stageTitles,
      'questions': [for (final q in questions) q.toMap()],
      'settingsLocked': true,
      'maxPlayers': maxPlayers.clamp(2, StarEconomy.duelMaxPlayers),
      'questionCount': count,
      'shuffleSeed': seed,
      'timeLimitMinutes': timeLimitMinutes.clamp(2, 10),
      'settleSeconds': DuelSettleLimit.normalize(settleSeconds),
      'matchKind': DuelMatchKind.friend.name,
      'visibility': DuelRoomVisibility.invite.name,
      'startMode': DuelStartMode.auto.name,
      'answerMode': mode.wire,
      'memberUids': [me.uid],
      'members': {me.uid: host.toMap()},
      'createdAt': now.toIso8601String(),
      'winnerUids': <String>[],
    });
    return doc.id;
  }

  /// 온라인 채널 방. 문항은 `paper/current`에만 둔다.
  Future<String> createOnlineRoom({
    required DuelOnlineSettings settings,
    String? characterId,
    String? backgroundId,
    String? frameId,
  }) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) {
      throw StateError('클라우드 로그인이 필요합니다.');
    }
    if (!settings.isValid) {
      throw StateError('방 설정을 다시 확인해 주세요.');
    }
    final stats = await loadMyStats();
    final count = settings.questionCount;
    final seed = Random().nextInt(0x7fffffff);
    final questions = DuelOnlineBands.build(
      band: settings.band,
      count: count,
      seed: seed,
    );
    if (questions.length < count) {
      throw StateError(
        '이 채널에서 만들 수 있는 문항은 ${questions.length}개입니다. 문항 수를 줄여 주세요.',
      );
    }
    final now = DateTime.now();
    final host = DuelMember(
      uid: me.uid,
      displayName: _myName(),
      photoUrl: me.photoURL,
      characterId: characterId,
      backgroundId: backgroundId,
      frameId: frameId,
      status: DuelMemberStatus.joined,
      joinedAt: now,
      stats: stats,
    );
    final doc = _rooms.doc();
    await doc.set({
      'hostUid': me.uid,
      'status': DuelRoomStatus.waiting.name,
      'subject': HomeworkSubject.math.wire,
      'stageIds': DuelOnlineBands.stageIds(settings.band),
      'stageTitles': [settings.band.labelKo],
      'settingsLocked': true,
      'maxPlayers': settings.maxPlayers,
      'questionCount': count,
      'timeLimitMinutes': settings.timeLimitMinutes,
      'settleSeconds': settings.settleSeconds,
      'matchKind': DuelMatchKind.online.name,
      'visibility': DuelRoomVisibility.listed.name,
      'band': settings.band.name,
      'startMode': settings.startMode.name,
      'listTitle': settings.title,
      'listKey': settings.band.waitingListKey,
      'memberUids': [me.uid],
      'members': {me.uid: host.toMap()},
      'createdAt': now.toIso8601String(),
      'expiresAt': Timestamp.fromDate(now.add(DuelOnlineTiming.waitingTtl)),
      'winnerUids': <String>[],
    });
    try {
      await _paper(doc.id).set({
        'hostUid': me.uid,
        'shuffleSeed': seed,
        'questions': [for (final q in questions) q.toMap()],
      });
    } catch (error) {
      await doc.delete();
      if (error is FirebaseException && error.code == 'permission-denied') {
        throw StateError('온라인 방 저장 규칙이 아직 서버에 반영되지 않았습니다.');
      }
      rethrow;
    }
    return doc.id;
  }

  /// 같은 채널의 대기 방. 문항은 들어 있지 않다.
  /// 가득 찬 방은 이미 들어와 있는 사람만 다시 연다.
  Stream<List<DuelRoom>> watchOnlineRooms(DuelOnlineBand band) {
    final db = _db;
    if (db == null || _user == null) return Stream.value(const []);
    return _rooms
        .where('listKey', isEqualTo: band.waitingListKey)
        .snapshots()
        .map((q) {
          final rooms = [
            for (final d in q.docs) DuelRoom.fromDoc(d.id, d.data()),
          ];
          rooms.sort((a, b) {
            final at = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final bt = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return bt.compareTo(at);
          });
          final me = _user?.uid;
          final now = DateTime.now();
          _queueExpire(rooms, now);
          return [
            for (final room in rooms)
              if (room.visibleInOnlineList(me, now: now)) room,
          ];
        });
  }

  void _queueExpire(List<DuelRoom> rooms, DateTime now) {
    for (final room in rooms) {
      if (!room.isWaitingExpired(now)) continue;
      if (!_expiring.add(room.id)) continue;
      unawaited(
        _cancelExpired(room.id).whenComplete(() => _expiring.remove(room.id)),
      );
    }
  }

  Future<void> _cancelExpired(String roomId) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.runTransaction((tx) async {
        final ref = _rooms.doc(roomId);
        final snap = await tx.get(ref);
        final data = snap.data();
        if (!snap.exists || data == null) return;
        final room = DuelRoom.fromDoc(roomId, data);
        if (!room.isWaitingExpired(DateTime.now())) return;
        tx.update(ref, {
          'status': DuelRoomStatus.cancelled.name,
          'listKey': FieldValue.delete(),
        });
      });
    } on FirebaseException {
      // 규칙이 아직 없거나 이미 닫힌 방이다. 화면에서는 15분으로 숨긴다.
    }
  }

  /// 대기실을 닫을 때 자리에서 뺀다. 자동 방에 사람이 남으면 방장을 넘긴다.
  Future<String?> leaveOnlineRoom(String roomId) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '클라우드 로그인이 필요합니다.';
    try {
      final changed = await _commitOnline(
        roomId,
        (room) => DuelOnlinePresence.voluntaryLeave(room, me.uid),
      );
      if (changed) await _autoStartIfReady(roomId);
      return null;
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        return '방을 나가지 못했습니다. 서버 규칙이 아직 반영되지 않았을 수 있습니다.';
      }
      return '방을 나가지 못했습니다.';
    } on StateError catch (error) {
      return error.message;
    }
  }

  /// 열려 있는 대기실이 15분·준비 시간을 넘겼는지 보고, 넘겼으면 한 번만 고친다.
  Future<void> maintainOnlineLobby(DuelRoom room) async {
    if (room.matchKind != DuelMatchKind.online ||
        room.status != DuelRoomStatus.waiting) {
      return;
    }
    final now = DateTime.now();
    final plan = DuelOnlinePresence.sweepWaiting(room, now);
    var changed = false;
    if (plan != null) {
      try {
        changed = await _commitOnline(
          room.id,
          (fresh) => DuelOnlinePresence.sweepWaiting(fresh, now),
        );
      } on FirebaseException {
        return;
      }
    }
    final current = changed ? await _load(room.id) : room;
    await _autoStartIfReadyRoom(current);
  }

  Future<bool> _commitOnline(
    String roomId,
    DuelOnlineSweep? Function(DuelRoom room) planOf, {
    bool keepHost = false,
  }) async {
    final db = _db;
    if (db == null) return false;
    try {
      return await db.runTransaction((tx) async {
        final ref = _rooms.doc(roomId);
        final snap = await tx.get(ref);
        final data = snap.data();
        if (!snap.exists || data == null) return false;
        final room = DuelRoom.fromDoc(roomId, data);
        final plan = planOf(room);
        if (plan == null) return false;
        final applied = keepHost ? plan.withoutHost() : plan;
        final updates = _sweepUpdates(applied);
        if (updates.isEmpty) return false;
        tx.update(ref, updates);
        return true;
      });
    } on FirebaseException catch (error) {
      if (!keepHost && error.code == 'permission-denied') {
        return _commitOnline(roomId, planOf, keepHost: true);
      }
      rethrow;
    }
  }

  Map<String, dynamic> _sweepUpdates(DuelOnlineSweep plan) {
    if (plan.cancel) {
      return {
        'status': DuelRoomStatus.cancelled.name,
        'listKey': FieldValue.delete(),
      };
    }
    return {
      for (final uid in plan.releaseUids)
        'members.$uid.status': plan.releaseAs.name,
      if (plan.releaseUids.isNotEmpty)
        'memberUids': FieldValue.arrayRemove(plan.releaseUids),
      if (plan.nextHostUid != null) 'hostUid': plan.nextHostUid,
    };
  }

  Future<void> _autoStartIfReady(String roomId) async {
    try {
      await _autoStartIfReadyRoom(await _load(roomId));
    } catch (_) {}
  }

  Future<void> _autoStartIfReadyRoom(DuelRoom room) async {
    if (room.matchKind != DuelMatchKind.online) return;
    if (room.status != DuelRoomStatus.waiting) return;
    if (room.startMode == DuelStartMode.host) return;
    if (!room.allInRoomReady) return;
    await _beginPlay(room);
  }

  /// 초대 없이 빈 자리에 들어간다. 이미 안에 있으면 아무것도 하지 않는다.
  Future<String?> joinOnlineRoom({
    required String roomId,
    String? characterId,
    String? backgroundId,
    String? frameId,
  }) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '클라우드 로그인이 필요합니다.';
    try {
      final stats = await loadMyStats();
      await db.runTransaction((tx) async {
        final ref = _rooms.doc(roomId);
        final snap = await tx.get(ref);
        final data = snap.data();
        if (!snap.exists || data == null) {
          throw StateError('방을 찾지 못했습니다.');
        }
        final room = DuelRoom.fromDoc(roomId, data);
        if (room.members[me.uid]?.isInRoom == true) return;
        final block = room.blockOnlineJoin(me.uid);
        if (block != null) throw StateError(block);
        final member = DuelMember(
          uid: me.uid,
          displayName: _myName(),
          photoUrl: me.photoURL,
          characterId: characterId,
          backgroundId: backgroundId,
          frameId: frameId,
          status: DuelMemberStatus.joined,
          joinedAt: DateTime.now(),
          stats: stats,
        );
        tx.update(ref, {
          'members.${me.uid}': member.toMap(),
          'memberUids': FieldValue.arrayUnion([me.uid]),
        });
      });
      return null;
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        return '입장 규칙이 아직 서버에 반영되지 않았거나 방이 가득 찼습니다.';
      }
      return '방에 들어가지 못했습니다.';
    } on StateError catch (error) {
      return error.message;
    }
  }

  DocumentReference<Map<String, dynamic>> _paper(String roomId) =>
      _rooms.doc(roomId).collection('paper').doc('current');

  List<DuelQuestion> _questionsOf(dynamic raw) {
    if (raw is! List) return const [];
    return [
      for (final e in raw)
        if (e is Map) DuelQuestion.fromMap(Map<String, dynamic>.from(e)),
    ];
  }

  Stream<DuelRoom?> watchRoom(String roomId) {
    final db = _db;
    if (db == null) return Stream.value(null);
    return _rooms.doc(roomId).snapshots().asyncMap((snap) async {
      final data = snap.data();
      if (!snap.exists || data == null) return null;
      final room = DuelRoom.fromDoc(snap.id, data);
      if (room.questions.isNotEmpty || room.matchKind != DuelMatchKind.online) {
        return room;
      }
      try {
        final paper = await _paper(roomId).get();
        final questions = _questionsOf(paper.data()?['questions']);
        if (questions.isEmpty) return room;
        return room.withQuestions(questions);
      } catch (_) {
        return room;
      }
    });
  }

  Stream<List<DuelInvite>> watchMyInvites() {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return Stream.value(const []);
    return _invites
        .where('toUid', isEqualTo: me.uid)
        .snapshots()
        .map(
          (q) => [for (final d in q.docs) DuelInvite.fromDoc(d.id, d.data())],
        );
  }

  Future<void> inviteDirect({
    required String roomId,
    required FriendLink target,
  }) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) {
      throw StateError('클라우드 로그인이 필요합니다.');
    }
    final now = DateTime.now();
    final roomRef = _rooms.doc(roomId);
    final inviteRef = _invites.doc();
    final member = DuelMember(
      uid: target.uid,
      displayName: target.displayName,
      photoUrl: target.photoUrl,
      status: DuelMemberStatus.invited,
      invitedAt: now,
    );
    await db.runTransaction((tx) async {
      final snap = await tx.get(roomRef);
      final data = snap.data();
      if (!snap.exists || data == null) {
        throw StateError('방을 찾을 수 없습니다.');
      }
      final room = DuelRoom.fromDoc(snap.id, data);
      if (room.status != DuelRoomStatus.waiting) {
        throw StateError('이미 시작된 대결입니다.');
      }
      if (room.hostUid != me.uid) {
        throw StateError('방장만 친구를 직접 초대할 수 있습니다.');
      }
      if (room.isFull) {
        throw StateError('방이 가득 채워졌습니다.');
      }
      final existing = room.members[target.uid];
      if (existing != null && existing.occupiesSlot) {
        throw StateError('이미 초대했거나 방에 있는 상대입니다.');
      }
      tx.update(roomRef, {
        'members.${target.uid}': member.toMap(),
        'memberUids': FieldValue.arrayUnion([target.uid]),
      });
      tx.set(inviteRef, {
        'roomId': roomId,
        'fromUid': me.uid,
        'fromName': _myName(),
        'toUid': target.uid,
        'kind': DuelInviteKind.hostDirect.name,
        'status': DuelInviteStatus.pending.name,
        'createdAt': now.toIso8601String(),
      });
    });
  }

  /// 참가자가 자기 친구를 부르려면 개설자 동의가 먼저다.
  Future<void> askHostToInvite({
    required String roomId,
    required FriendLink target,
  }) async {
    final me = _user;
    if (me == null || _db == null) throw StateError('클라우드 로그인이 필요합니다.');
    final room = await _load(roomId);
    await _invites.add({
      'roomId': roomId,
      'fromUid': me.uid,
      'fromName': _myName(),
      'toUid': room.hostUid,
      'targetUid': target.uid,
      'targetName': target.displayName,
      'kind': 'guestAskHost',
      'status': DuelInviteStatus.hostConsent.name,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<String?> consentGuestInvite({
    required DuelInvite invite,
    required bool approve,
    FriendLink? target,
  }) async {
    if (!approve) {
      await _invites.doc(invite.id).update({
        'status': DuelInviteStatus.cancelled.name,
      });
      return null;
    }
    final room = await _load(invite.roomId);
    if (room.isFull) {
      await _invites.doc(invite.id).update({
        'status': DuelInviteStatus.roomFull.name,
      });
      return '방이 가득 채워졌습니다.';
    }
    final now = DateTime.now();
    final uid = invite.targetUid ?? '';
    if (uid.isEmpty) return '초대 대상이 없습니다.';
    final member = DuelMember(
      uid: uid,
      displayName: invite.targetName ?? '플레이어',
      photoUrl: target?.photoUrl,
      status: DuelMemberStatus.invited,
      invitedAt: now,
    );
    await _rooms.doc(invite.roomId).update({
      'members.$uid': member.toMap(),
      'memberUids': FieldValue.arrayUnion([uid]),
    });
    await _invites.doc(invite.id).update({
      'status': DuelInviteStatus.cancelled.name,
    });
    await _invites.add({
      'roomId': invite.roomId,
      'fromUid': room.hostUid,
      'fromName': room.members[room.hostUid]?.displayName ?? '개설자',
      'toUid': uid,
      'kind': 'hostDirect',
      'status': DuelInviteStatus.pending.name,
      'createdAt': now.toIso8601String(),
    });
    return null;
  }

  Future<String?> acceptInvite(
    DuelInvite invite, {
    String? characterId,
    String? backgroundId,
    String? frameId,
  }) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '로그인이 필요합니다.';
    final roomRef = _rooms.doc(invite.roomId);
    final inviteRef = _invites.doc(invite.id);
    final now = DateTime.now();
    final stats = await loadMyStats();
    await db.runTransaction((tx) async {
      final roomSnap = await tx.get(roomRef);
      final inviteSnap = await tx.get(inviteRef);
      final roomData = roomSnap.data();
      final inviteData = inviteSnap.data();
      if (!roomSnap.exists || roomData == null) {
        throw StateError('방을 찾을 수 없습니다.');
      }
      if (!inviteSnap.exists || inviteData == null) {
        throw StateError('초대를 찾을 수 없습니다.');
      }
      final currentInvite = DuelInvite.fromDoc(inviteSnap.id, inviteData);
      if (currentInvite.toUid != me.uid ||
          currentInvite.status != DuelInviteStatus.pending) {
        throw StateError('이미 처리된 초대입니다.');
      }
      final room = DuelRoom.fromDoc(roomSnap.id, roomData);
      final already = room.members[me.uid];
      final occupying = already != null && already.occupiesSlot;
      if (room.status != DuelRoomStatus.waiting) {
        throw StateError('이미 시작된 대결입니다.');
      }
      if (room.isFull && !occupying) {
        throw StateError('방이 가득 채워졌습니다.');
      }
      final joined =
          (already ??
                  DuelMember(
                    uid: me.uid,
                    displayName: _myName(),
                    photoUrl: me.photoURL,
                    characterId: characterId,
                    backgroundId: backgroundId,
                    frameId: frameId,
                    status: DuelMemberStatus.joined,
                  ))
              .copyWith(
                status: DuelMemberStatus.joined,
                characterId: characterId,
                backgroundId: backgroundId,
                frameId: frameId,
                stats: stats,
              );
      tx.update(roomRef, {
        'members.${me.uid}': joined.toMap(),
        'memberUids': FieldValue.arrayUnion([me.uid]),
      });
      tx.update(inviteRef, {
        'status': DuelInviteStatus.accepted.name,
        'respondedAt': now.toIso8601String(),
      });
    });
    return null;
  }

  Future<void> declineInvite(DuelInvite invite) async {
    await _invites.doc(invite.id).update({
      'status': DuelInviteStatus.declined.name,
      'respondedAt': DateTime.now().toIso8601String(),
    });
    final room = await _load(invite.roomId);
    if (room.members.containsKey(invite.toUid)) {
      await _rooms.doc(invite.roomId).update({
        'members.${invite.toUid}.status': DuelMemberStatus.declined.name,
      });
    }
  }

  Future<void> kick({required String roomId, required String uid}) async {
    final me = _user;
    final room = await _load(roomId);
    if (me == null || room.hostUid != me.uid) {
      throw StateError('개설자만 내보낼 수 있습니다.');
    }
    if (uid == room.hostUid) throw StateError('개설자는 내보낼 수 없습니다.');
    await _rooms.doc(roomId).update({
      'members.$uid.status': DuelMemberStatus.kicked.name,
      'memberUids': FieldValue.arrayRemove([uid]),
    });
  }

  Future<void> markReady(String roomId) async {
    final me = _user;
    if (me == null) throw StateError('로그인이 필요합니다.');
    final room = await _load(roomId);
    final member = room.members[me.uid];
    if (member == null) throw StateError('방에 없습니다.');
    await _rooms.doc(roomId).update({
      'members.${me.uid}.status': DuelMemberStatus.ready.name,
      'members.${me.uid}.readyAt': DateTime.now().toIso8601String(),
      'members.${me.uid}.ticketPaid': true,
    });
    final refreshed = await _load(roomId);
    if (refreshed.allInRoomReady &&
        refreshed.status == DuelRoomStatus.waiting &&
        refreshed.startMode != DuelStartMode.host) {
      await _beginPlay(refreshed);
    }
  }

  /// 방장 시작. 2명 이상이고 방 안 전원이 준비된 뒤에만 연다.
  Future<void> hostStart(String roomId) async {
    final me = _user;
    if (me == null) throw StateError('로그인이 필요합니다.');
    final room = await _load(roomId);
    if (room.hostUid != me.uid) throw StateError('방장만 시작할 수 있습니다.');
    if (room.startMode != DuelStartMode.host) {
      throw StateError('이 방은 전원이 준비되면 자동으로 시작합니다.');
    }
    if (room.status != DuelRoomStatus.waiting || !room.allInRoomReady) {
      throw StateError('두 명 이상이 모두 준비되면 시작할 수 있습니다.');
    }
    await _beginPlay(room);
  }

  Future<void> _beginPlay(DuelRoom room) async {
    await _rooms.doc(room.id).update({
      'status': DuelRoomStatus.playing.name,
      'listKey': FieldValue.delete(),
      for (final m in room.inRoom)
        'members.${m.uid}.status': DuelMemberStatus.playing.name,
    });
  }

  Future<void> submitResult({
    required String roomId,
    required int correctCount,
    required int elapsedMs,
  }) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return;
    final now = DateTime.now();
    await db.runTransaction((tx) async {
      final ref = _rooms.doc(roomId);
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) return;
      final room = DuelRoom.fromDoc(roomId, data);
      if (room.status == DuelRoomStatus.finished ||
          room.status == DuelRoomStatus.cancelled) {
        return;
      }
      final updates = <String, dynamic>{
        'members.${me.uid}.status': DuelMemberStatus.submitted.name,
        'members.${me.uid}.submittedAt': now.toIso8601String(),
        'members.${me.uid}.correctCount': correctCount,
        'members.${me.uid}.elapsedMs': elapsedMs,
      };
      if (room.firstSubmittedAt == null) {
        updates['firstSubmittedAt'] = now.toIso8601String();
      }
      final firstAt = room.firstSubmittedAt ?? now;
      final patched = DuelRoom.fromDoc(roomId, {
        ...data,
        'firstSubmittedAt': firstAt.toIso8601String(),
        'members': {
          ...data['members'] as Map,
          me.uid: {
            ...Map<String, dynamic>.from(
              (data['members'] as Map)[me.uid] as Map? ?? {},
            ),
            'status': DuelMemberStatus.submitted.name,
            'submittedAt': now.toIso8601String(),
            'correctCount': correctCount,
            'elapsedMs': elapsedMs,
          },
        },
      });
      _mergeFinish(updates, patched, now);
      tx.update(ref, updates);
    });
    await writeMyRecord(roomId);
  }

  /// 첫 제출 후 2분이 지나면 미제출자를 0점으로 처리하고 방을 닫는다.
  Future<void> maybeForceSettle(String roomId) async {
    final db = _db;
    if (db == null) return;
    final now = DateTime.now();
    await db.runTransaction((tx) async {
      final ref = _rooms.doc(roomId);
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) return;
      final room = DuelRoom.fromDoc(roomId, data);
      if (room.status != DuelRoomStatus.playing &&
          room.status != DuelRoomStatus.settling) {
        return;
      }
      if (!room.forceEndDue(now)) return;
      final updates = <String, dynamic>{};
      _mergeFinish(updates, room, now);
      if (updates.isNotEmpty) tx.update(ref, updates);
    });
    await writeMyRecord(roomId);
  }

  void _mergeFinish(
    Map<String, dynamic> updates,
    DuelRoom room,
    DateTime now,
  ) {
    if (!room.allSubmitted && !room.forceEndDue(now)) return;
    final settled = <DuelMember>[];
    for (final m in room.inRoom) {
      if (m.status == DuelMemberStatus.submitted) {
        settled.add(m);
        continue;
      }
      final elapsed = room.timeLimitMinutes * 60 * 1000;
      settled.add(
        m.copyWith(
          status: DuelMemberStatus.submitted,
          submittedAt: now,
          correctCount: 0,
          elapsedMs: elapsed,
          retired: true,
        ),
      );
      updates['members.${m.uid}.status'] = DuelMemberStatus.submitted.name;
      updates['members.${m.uid}.submittedAt'] = now.toIso8601String();
      updates['members.${m.uid}.correctCount'] = 0;
      updates['members.${m.uid}.elapsedMs'] = elapsed;
      updates['members.${m.uid}.retired'] = true;
    }
    final outcome = DuelOutcome.fromMembers(settled);
    updates['status'] = DuelRoomStatus.finished.name;
    updates['winnerUids'] = outcome.winnerUids;
    updates['resultKind'] = outcome.kind.name;
  }

  Future<void> expireStaleInvites(DuelRoom room) async {
    final now = DateTime.now();
    for (final m in room.members.values) {
      if (m.status != DuelMemberStatus.invited || m.invitedAt == null) {
        continue;
      }
      if (now.difference(m.invitedAt!).inSeconds <
          StarEconomy.duelInviteTimeoutSec) {
        continue;
      }
      await _rooms.doc(room.id).update({
        'members.${m.uid}.status': DuelMemberStatus.absent.name,
        'memberUids': FieldValue.arrayRemove([m.uid]),
      });
    }
  }

  Future<DuelRecord> loadMyRecord() async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return const DuelRecord();
    final snap = await db.collection('users').doc(me.uid).get();
    final data = snap.data();
    if (data == null || data['duelRecord'] is! Map) {
      return const DuelRecord();
    }
    return DuelRecord.fromMap(Map<String, dynamic>.from(data['duelRecord']));
  }

  /// 내 급수·최근 전적. 문서가 없으면 처음 점수(100점, 10급)다.
  Future<DuelStats> loadMyStats() async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return const DuelStats();
    try {
      final snap = await db.collection('users').doc(me.uid).get();
      return DuelStats.fromMap(snap.data()?['duelStats']);
    } catch (_) {
      return const DuelStats();
    }
  }

  /// 빠른 입장: 들어갈 수 있는 대기 방 중 방 안 평균 급수 점수가 내 점수와 가장 가까운 방.
  /// 같으면 사람이 더 많은 방, 그다음 먼저 만든 방을 고른다.
  static DuelRoom? pickQuickJoin(
    List<DuelRoom> rooms, {
    required String uid,
    required int myRating,
  }) {
    DuelRoom? best;
    double? bestGap;
    for (final room in rooms) {
      if (room.members[uid]?.isInRoom == true) continue;
      if (room.blockOnlineJoin(uid) != null) continue;
      final live = room.inRoom;
      if (live.isEmpty) continue;
      final avg =
          live.map((m) => m.rating).reduce((a, b) => a + b) / live.length;
      final gap = (avg - myRating).abs();
      final b = best;
      if (b == null ||
          gap < bestGap! ||
          (gap == bestGap && live.length > b.inRoom.length)) {
        best = room;
        bestGap = gap;
      }
    }
    return best;
  }

  String _myName() {
    final u = _user;
    final n = u?.displayName?.trim();
    if (n != null && n.isNotEmpty) return n;
    final e = u?.email?.trim();
    if (e != null && e.isNotEmpty) return e;
    return '학습자';
  }

  Future<DuelRoom> _load(String roomId) async {
    final snap = await _rooms.doc(roomId).get();
    final data = snap.data();
    if (!snap.exists || data == null) {
      throw StateError('방을 찾을 수 없습니다.');
    }
    return DuelRoom.fromDoc(snap.id, data);
  }

  /// 각 참가자가 자기 users 문서에만 전적을 기록한다.
  /// room.members.{uid}.recordWritten을 함께 갱신해 중복 기록을 막는다.
  Future<void> writeMyRecord(String roomId) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return;
    final roomRef = _rooms.doc(roomId);
    final userRef = db.collection('users').doc(me.uid);
    final refund = await db.runTransaction<int>((tx) async {
      final roomSnap = await tx.get(roomRef);
      final userSnap = await tx.get(userRef);
      final data = roomSnap.data();
      if (!roomSnap.exists || data == null) return 0;
      final room = DuelRoom.fromDoc(roomSnap.id, data);
      if (room.status != DuelRoomStatus.finished) return 0;
      final member = room.members[me.uid];
      if (member == null || member.recordWritten) return 0;
      final current = DuelRecord.fromMap(
        userSnap.data()?['duelRecord'] is Map
            ? Map<String, dynamic>.from(userSnap.data()!['duelRecord'] as Map)
            : null,
      );
      final outcome = DuelOutcome.fromMembers(room.inRoom);
      final next = switch (outcome.kind) {
        DuelRecordKind.draw => DuelRecord(
          wins: current.wins,
          losses: current.losses,
          draws: current.draws + 1,
        ),
        DuelRecordKind.win =>
          outcome.winnerUids.contains(me.uid)
              ? DuelRecord(
                  wins: current.wins + 1,
                  losses: current.losses,
                  draws: current.draws,
                )
              : DuelRecord(
                  wins: current.wins,
                  losses: current.losses + 1,
                  draws: current.draws,
                ),
        DuelRecordKind.loss => current,
      };
      final userUpdate = <String, dynamic>{'duelRecord': next.toMap()};
      final roomUpdate = <String, dynamic>{
        'members.${me.uid}.recordWritten': true,
      };
      var refundAmount = 0;
      final placement = DuelRating.placements(room.inRoom)[me.uid];
      // 온라인·친구 대결 모두 1등(공동 1등 포함)은 준비 때 낸 노랑 별을 돌려받는다.
      if (placement != null &&
          placement.rank == 1 &&
          !placement.retired &&
          member.ticketPaid &&
          !member.starRefunded) {
        refundAmount = StarEconomy.duelOnlineReadyYellowStarCost;
        roomUpdate['members.${me.uid}.starRefunded'] = true;
      }
      if (room.matchKind == DuelMatchKind.online) {
        // 급수는 온라인 대결에서만 오르내린다(친구끼리 점수를 주고받지 못하게).
        if (placement != null) {
          final stats = DuelStats.fromMap(userSnap.data()?['duelStats']);
          final entry = DuelMatchEntry(
            rank: placement.rank,
            players: placement.players,
            correct: member.correctCount,
            total: room.questionCount,
            elapsedMs: member.elapsedMs,
            delta: placement.delta,
            retired: placement.retired,
            at: DateTime.now(),
          );
          userUpdate['duelStats'] = stats.record(entry).toMap();
        }
      }
      tx.set(userRef, userUpdate, SetOptions(merge: true));
      tx.update(roomRef, roomUpdate);
      return refundAmount;
    });
    if (refund > 0) {
      await onWinnerRefund?.call(refund, roomId);
    }
  }
}
