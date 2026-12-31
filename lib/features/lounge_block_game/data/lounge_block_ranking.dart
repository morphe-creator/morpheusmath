/// 휴게실 블록깨기 무한 모드 랭킹보드.
///
/// - 로그인·Firebase가 준비되면 Firestore `loungeBlockRankings/{uid}`에 최고 점수를 올린다.
/// - 오프라인·비로그인·테스트에서는 기기 기록([StorageKeys.loungeBlockRankingV1])만 쓰고,
///   마지막으로 받아 온 보드를 보여 준다(앱이 멈추거나 깨지지 않게).
library;

import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

/// 랭킹 한 줄(학생 한 명의 최고 기록).
class LoungeBlockRankEntry {
  const LoungeBlockRankEntry({
    required this.uid,
    required this.name,
    required this.bestScore,
    this.characterId,
    this.backgroundId,
    this.frameId,
    this.maxCombo = 0,
    this.updatedAtMs = 0,
  });

  final String uid;
  final String name;
  final int bestScore;
  final String? characterId;
  final String? backgroundId;
  final String? frameId;
  final int maxCombo;
  final int updatedAtMs;

  LoungeBlockRankEntry copyWith({
    String? name,
    int? bestScore,
    String? characterId,
    String? backgroundId,
    String? frameId,
    int? maxCombo,
    int? updatedAtMs,
  }) =>
      LoungeBlockRankEntry(
        uid: uid,
        name: name ?? this.name,
        bestScore: bestScore ?? this.bestScore,
        characterId: characterId ?? this.characterId,
        backgroundId: backgroundId ?? this.backgroundId,
        frameId: frameId ?? this.frameId,
        maxCombo: maxCombo ?? this.maxCombo,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );

  Map<String, Object?> toMap() => {
        'uid': uid,
        'name': name,
        'bestScore': bestScore,
        if (characterId != null) 'characterId': characterId,
        if (backgroundId != null) 'backgroundId': backgroundId,
        if (frameId != null) 'frameId': frameId,
        'maxCombo': maxCombo,
        'updatedAt': updatedAtMs,
      };

  static LoungeBlockRankEntry? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final uid = raw['uid'];
    final score = raw['bestScore'];
    if (uid is! String || uid.isEmpty || score is! num) return null;
    String? s(String k) => raw[k] is String && (raw[k] as String).isNotEmpty
        ? raw[k] as String
        : null;
    final name = (s('name') ?? '').trim();
    return LoungeBlockRankEntry(
      uid: uid,
      name: name.isEmpty ? '이름 없는 학생' : name,
      bestScore: score.toInt(),
      characterId: s('characterId'),
      backgroundId: s('backgroundId'),
      frameId: s('frameId'),
      maxCombo: raw['maxCombo'] is num ? (raw['maxCombo'] as num).toInt() : 0,
      updatedAtMs: raw['updatedAt'] is num ? (raw['updatedAt'] as num).toInt() : 0,
    );
  }
}

/// 높은 점수 → 먼저 세운 기록 순.
int compareLoungeBlockRank(LoungeBlockRankEntry a, LoungeBlockRankEntry b) {
  final s = b.bestScore.compareTo(a.bestScore);
  if (s != 0) return s;
  return a.updatedAtMs.compareTo(b.updatedAtMs);
}

/// 지금 학생(이름·프로필 사진 조각).
class LoungeBlockPlayer {
  const LoungeBlockPlayer({
    required this.uid,
    required this.name,
    this.characterId,
    this.backgroundId,
    this.frameId,
  });

  final String uid;
  final String name;
  final String? characterId;
  final String? backgroundId;
  final String? frameId;

  static const localUid = 'local-me';
}

/// 원격 랭킹(Firestore 등). 테스트에서는 가짜로 바꿔 끼운다.
abstract class LoungeBlockRemoteRanking {
  /// 최고 점수를 올린다(서버 값보다 낮으면 점수는 그대로 두고 이름·사진만 갱신).
  Future<void> submit(LoungeBlockRankEntry entry);

  Future<List<LoungeBlockRankEntry>> top(int limit);
}

class FirestoreLoungeBlockRanking implements LoungeBlockRemoteRanking {
  FirestoreLoungeBlockRanking(this._db);

  static const collection = 'loungeBlockRankings';

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection(collection);

  @override
  Future<void> submit(LoungeBlockRankEntry entry) async {
    final ref = _col.doc(entry.uid);
    final snap = await ref.get();
    final prev = LoungeBlockRankEntry.fromMap(snap.data());
    final best = prev == null || entry.bestScore > prev.bestScore
        ? entry
        : entry.copyWith(
            bestScore: prev.bestScore,
            maxCombo: prev.maxCombo,
            updatedAtMs: prev.updatedAtMs,
          );
    await ref.set(best.toMap());
  }

  @override
  Future<List<LoungeBlockRankEntry>> top(int limit) async {
    final q = await _col.orderBy('bestScore', descending: true).limit(limit).get();
    return [
      for (final d in q.docs) ?LoungeBlockRankEntry.fromMap(d.data()),
    ];
  }
}

class LoungeBlockSubmitResult {
  const LoungeBlockSubmitResult({
    required this.isNewBest,
    required this.bestScore,
    required this.synced,
  });

  final bool isNewBest;
  final int bestScore;

  /// 서버에 올렸으면 true. 오프라인이면 기기에만 남는다.
  final bool synced;
}

class LoungeBlockBoard {
  const LoungeBlockBoard({
    required this.entries,
    required this.me,
    required this.myRank,
    required this.online,
  });

  /// 정렬된 상위 기록.
  final List<LoungeBlockRankEntry> entries;
  final LoungeBlockRankEntry? me;

  /// 1부터. 보드 안에 없으면 null.
  final int? myRank;

  /// 서버에서 방금 받아 왔으면 true(아니면 기기에 남은 보드).
  final bool online;
}

class LoungeBlockRankingRepository {
  LoungeBlockRankingRepository({
    required SharedPreferences prefs,
    required this.player,
    this.remote,
    this.timeout = const Duration(seconds: 5),
    DateTime Function()? clock,
  })  : _prefs = prefs,
        _clock = clock ?? DateTime.now;

  final SharedPreferences _prefs;
  final LoungeBlockPlayer Function() player;
  final LoungeBlockRemoteRanking? remote;
  final Duration timeout;
  final DateTime Function() _clock;

  static const int boardLimit = 30;

  Map<String, Object?> _raw() {
    final s = _prefs.getString(StorageKeys.loungeBlockRankingV1);
    if (s == null || s.isEmpty) return {};
    try {
      final v = jsonDecode(s);
      return v is Map ? v.cast<String, Object?>() : {};
    } on FormatException {
      return {};
    }
  }

  Future<void> _write(Map<String, Object?> v) =>
      _prefs.setString(StorageKeys.loungeBlockRankingV1, jsonEncode(v));

  /// 기기에 남은 내 최고 기록.
  LoungeBlockRankEntry? get myLocalBest => LoungeBlockRankEntry.fromMap(_raw()['me']);

  int get myBestScore => myLocalBest?.bestScore ?? 0;

  List<LoungeBlockRankEntry> get _cache => [
        if (_raw()['cache'] is List)
          for (final e in _raw()['cache'] as List) ?LoungeBlockRankEntry.fromMap(e),
      ];

  LoungeBlockRankEntry _meEntry(int score, int maxCombo) {
    final p = player();
    return LoungeBlockRankEntry(
      uid: p.uid,
      name: p.name,
      bestScore: score,
      characterId: p.characterId,
      backgroundId: p.backgroundId,
      frameId: p.frameId,
      maxCombo: maxCombo,
      updatedAtMs: _clock().millisecondsSinceEpoch,
    );
  }

  /// 한 판이 끝나면 부른다. 기기 기록을 먼저 고치고, 되면 서버에도 올린다.
  Future<LoungeBlockSubmitResult> submitRun({
    required int score,
    required int maxCombo,
  }) async {
    final prev = myLocalBest;
    final isNewBest = prev == null || score > prev.bestScore;
    final fresh = _meEntry(score, maxCombo);
    final mine = isNewBest
        ? fresh
        : fresh.copyWith(
            bestScore: prev.bestScore,
            maxCombo: prev.maxCombo,
            updatedAtMs: prev.updatedAtMs,
          );
    final raw = _raw()..['me'] = mine.toMap();
    await _write(raw);

    var synced = false;
    final r = remote;
    if (r != null && mine.uid != LoungeBlockPlayer.localUid) {
      try {
        await r.submit(mine).timeout(timeout);
        synced = true;
      } catch (e) {
        debugPrint('LoungeBlockRanking.submit offline: $e');
      }
    }
    return LoungeBlockSubmitResult(
      isNewBest: isNewBest && score > 0,
      bestScore: mine.bestScore,
      synced: synced,
    );
  }

  /// 랭킹보드. 서버가 안 되면 마지막 보드 + 내 기록으로 보여 준다.
  Future<LoungeBlockBoard> loadBoard({int limit = boardLimit}) async {
    var online = false;
    var list = _cache;
    final r = remote;
    if (r != null) {
      try {
        list = await r.top(limit).timeout(timeout);
        online = true;
        final raw = _raw()..['cache'] = [for (final e in list) e.toMap()];
        await _write(raw);
      } catch (e) {
        debugPrint('LoungeBlockRanking.top offline: $e');
      }
    }
    final p = player();
    var me = myLocalBest;
    if (me != null && me.uid != p.uid) {
      // 로그인 계정이 바뀌었으면 기기 기록을 지금 계정 이름으로 보여 준다.
      me = LoungeBlockRankEntry(
        uid: p.uid,
        name: p.name,
        bestScore: me.bestScore,
        characterId: p.characterId,
        backgroundId: p.backgroundId,
        frameId: p.frameId,
        maxCombo: me.maxCombo,
        updatedAtMs: me.updatedAtMs,
      );
    } else if (me != null) {
      me = me.copyWith(
        name: p.name,
        characterId: p.characterId,
        backgroundId: p.backgroundId,
        frameId: p.frameId,
      );
    }
    final byUid = <String, LoungeBlockRankEntry>{
      for (final e in list) e.uid: e,
    };
    if (me != null) {
      final server = byUid[me.uid];
      if (server == null || me.bestScore >= server.bestScore) {
        byUid[me.uid] = me;
      } else {
        me = server;
      }
    }
    final sorted = byUid.values.toList()..sort(compareLoungeBlockRank);
    final top = sorted.take(limit).toList();
    final myUid = me?.uid;
    final idx = myUid == null ? -1 : top.indexWhere((e) => e.uid == myUid);
    return LoungeBlockBoard(
      entries: top,
      me: me,
      myRank: idx < 0 ? null : idx + 1,
      online: online,
    );
  }
}

/// 지금 학생 정보(이름은 직접 정한 닉네임 → 구글 이름 → '나').
LoungeBlockPlayer loungeBlockPlayerFrom(
  SharedPreferences prefs,
  ProfileRepository profile, {
  String? signedInUid,
}) {
  final custom = prefs.getString(StorageKeys.customDisplayName)?.trim() ?? '';
  // 순위표·대결 상대에게 구글 이름이 보이지 않게 닉네임만 쓴다.
  final name = custom.isNotEmpty ? custom : '학습자';
  return LoungeBlockPlayer(
    uid: (FamilyAccessPolicy.onlineDuelAllowed && signedInUid != null && signedInUid.isNotEmpty)
        ? signedInUid
        : LoungeBlockPlayer.localUid,
    name: name,
    characterId: profile.resolvedCharacterId,
    backgroundId: profile.effectiveBackgroundId,
    frameId: profile.effectiveFrameId,
  );
}

String? _signedInUid() {
  if (!FirebaseBootstrap.isReady) return null;
  try {
    return FirebaseAuth.instance.currentUser?.uid;
  } catch (_) {
    return null;
  }
}

/// 테스트에서 덮어쓸 수 있는 원격 랭킹. 기본은 Firebase가 준비·로그인됐을 때만.
final loungeBlockRemoteRankingProvider = Provider<LoungeBlockRemoteRanking?>((ref) {
  if (_signedInUid() == null) return null;
  return FirestoreLoungeBlockRanking(FirebaseFirestore.instance);
});

/// 판이 끝나 기록이 바뀔 때마다 1씩 오른다. 휴게실 랭킹보드가 이것을 보고 새로 읽는다.
class LoungeBlockRankingRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final loungeBlockRankingRevisionProvider =
    NotifierProvider<LoungeBlockRankingRevision, int>(LoungeBlockRankingRevision.new);

/// 테스트에서 덮어쓸 수 있는 로그인 uid.
final loungeBlockSignedInUidProvider = Provider<String?>((ref) => _signedInUid());

final loungeBlockRankingRepositoryProvider =
    Provider<LoungeBlockRankingRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final profile = ref.watch(profileRepositoryProvider);
  final uid = ref.watch(loungeBlockSignedInUidProvider);
  return LoungeBlockRankingRepository(
    prefs: prefs,
    remote: ref.watch(loungeBlockRemoteRankingProvider),
    player: () => loungeBlockPlayerFrom(prefs, profile, signedInUid: uid),
  );
});
