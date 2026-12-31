import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:morpheusmath/features/guardian_report/data/wrong_check_collector.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 학생 문항별 오답을 담당 선생님·허용된 보호자에게만 보여 주기 위한 서버 공유.
///
/// 저장 위치:
/// - users/{학생}/sharedWrongNotes/{meta|cN} : 오답 목록 사본(조각 문서)
/// - users/{학생}/wrongCheckViewers/{보호자} : 학생이 허용한 보호자
/// - users/{학생}/wrongCheckViewerRequests/{보호자} : 보호자의 열람 요청
///
/// 읽기는 보안 규칙에서 본인, 현재 연결된 담당 선생님(teacher_student),
/// 학생이 허용한 보호자만 가능하다. 친구·다른 학생은 읽을 수 없고,
/// 연결이 끊기거나 허용이 취소되면 바로 읽을 수 없다.
/// 기존 privateProgress 는 건드리지 않는다.
class WrongCheckSharePaths {
  static const notes = 'sharedWrongNotes';
  static const viewers = 'wrongCheckViewers';
  static const requests = 'wrongCheckViewerRequests';
  static const metaDoc = 'meta';
  static String chunkDoc(int i) => 'c$i';
}

enum WrongCheckRemoteStatus {
  /// 서버 사본을 읽었다.
  ok,

  /// 읽을 권한은 있지만 학생이 아직 오답을 올리지 않았다.
  notUploaded,

  /// 보호자: 자녀가 아직 열람을 허용하지 않았다.
  needsApproval,

  /// 선생님: 학생과의 연결이 끊겼거나 담당 관계가 아니다.
  notLinked,

  /// 보안 규칙이 아직 배포되지 않았거나 서버에 닿지 못했다.
  unavailable,
}

class WrongCheckRemoteResult {
  const WrongCheckRemoteResult(this.status, [this.problems = const []]);

  final WrongCheckRemoteStatus status;
  final List<WrongCheckProblem> problems;
}

/// 오답 목록을 서버 문서로 나누고 되돌리는 순수 변환.
class WrongCheckShareCodec {
  /// 조각 하나에 담는 JSON 크기 상한(문서 1MiB 제한보다 훨씬 작게).
  static const int maxChunkChars = 180000;

  /// 한 학생이 올릴 수 있는 최대 문항 수.
  static const int maxItems = 1500;
  static const int maxChunks = 40;

  static Map<String, dynamic> encodeItem(WrongCheckProblem p) => {
        'k': _clip(p.key, 300),
        's': _clip(p.subjectKo, 40),
        't': _clip(p.typeId, 160),
        'tt': _clip(p.typeTitle, 160),
        'q': _clip(p.question, 1500),
        if (p.answer.trim().isNotEmpty) 'a': _clip(p.answer, 600),
        if (p.choices.isNotEmpty)
          'c': [for (final c in p.choices.take(8)) _clip(c, 300)],
        if (p.at != null) 'at': p.at!.millisecondsSinceEpoch,
        if (p.wrongCount != 1) 'n': p.wrongCount,
      };

  static WrongCheckProblem? decodeItem(Object? raw) {
    if (raw is! Map) return null;
    final k = (raw['k'] ?? '').toString();
    final q = (raw['q'] ?? '').toString();
    if (k.isEmpty || q.trim().isEmpty) return null;
    final at = raw['at'];
    return WrongCheckProblem(
      key: k,
      subjectKo: (raw['s'] ?? '').toString(),
      typeId: (raw['t'] ?? '').toString(),
      typeTitle: (raw['tt'] ?? '').toString(),
      question: q,
      answer: (raw['a'] ?? '').toString(),
      choices: [
        for (final c in (raw['c'] is List ? raw['c'] as List : const []))
          c.toString(),
      ],
      at: at is num ? DateTime.fromMillisecondsSinceEpoch(at.toInt()) : null,
      wrongCount: (raw['n'] as num?)?.toInt() ?? 1,
    );
  }

  /// 문항 목록을 조각 문자열 목록으로 나눈다.
  static List<String> chunk(List<WrongCheckProblem> problems) {
    final chunks = <String>[];
    var current = <Map<String, dynamic>>[];
    var size = 2;
    final seen = <String>{};
    for (final p in problems) {
      if (seen.length >= maxItems) break;
      if (!seen.add(p.key)) continue;
      final item = encodeItem(p);
      final len = jsonEncode(item).length + 1;
      if (current.isNotEmpty && size + len > maxChunkChars) {
        chunks.add(jsonEncode(current));
        if (chunks.length >= maxChunks) return chunks;
        current = <Map<String, dynamic>>[];
        size = 2;
      }
      current.add(item);
      size += len;
    }
    if (current.isNotEmpty && chunks.length < maxChunks) {
      chunks.add(jsonEncode(current));
    }
    return chunks;
  }

  static List<WrongCheckProblem> decodeChunks(Iterable<String> chunks) {
    final out = <WrongCheckProblem>[];
    for (final c in chunks) {
      try {
        final list = jsonDecode(c);
        if (list is! List) continue;
        for (final raw in list) {
          final p = decodeItem(raw);
          if (p != null) out.add(p);
        }
      } catch (_) {
        // 깨진 조각은 건너뛴다.
      }
    }
    return out;
  }

  /// 내용이 같으면 다시 쓰지 않도록 비교하는 지문.
  static String fingerprint(List<String> chunks) {
    var h = 0x811c9dc5;
    for (final c in chunks) {
      for (final u in c.codeUnits) {
        h ^= u;
        h = (h * 0x01000193) & 0xffffffff;
      }
    }
    return '${chunks.length}-${h.toRadixString(16)}';
  }

  static String _clip(String s, int max) =>
      s.length <= max ? s : s.substring(0, max);
}

/// 학생 기기: 이 기기의 오답노트를 서버 공유 사본으로 올린다.
class WrongCheckShareUploader {
  WrongCheckShareUploader({
    required FirebaseFirestore db,
    required SharedPreferences prefs,
    required String uid,
  })  : _db = db,
        _prefs = prefs,
        _uid = uid;

  final FirebaseFirestore _db;
  final SharedPreferences _prefs;
  final String _uid;

  static bool _running = false;
  static DateTime? _lastDeniedAt;

  String get _hashKey => 'wrong_check_share_hash_v1.$_uid';

  CollectionReference<Map<String, dynamic>> get _notes => _db
      .collection('users')
      .doc(_uid)
      .collection(WrongCheckSharePaths.notes);

  /// 바뀐 내용이 있을 때만 쓴다. 실패해도 예외를 밖으로 내지 않는다.
  /// 반환: 실제로 서버에 썼으면 true.
  Future<bool> uploadIfChanged() async {
    if (_running) return false;
    final denied = _lastDeniedAt;
    if (denied != null &&
        DateTime.now().difference(denied) < const Duration(minutes: 30)) {
      return false;
    }
    // 다른 계정의 기록이 이 기기에 남아 있으면 올리지 않는다.
    final owner = localProgressOwnerUid(_prefs);
    if (owner != _uid) return false;
    _running = true;
    try {
      final problems = await LocalWrongCheckCollector(_prefs).collectResolved();
      final chunks = WrongCheckShareCodec.chunk(problems);
      final fp = WrongCheckShareCodec.fingerprint(chunks);
      if (_prefs.getString(_hashKey) == fp) return false;

      final metaRef = _notes.doc(WrongCheckSharePaths.metaDoc);
      final meta = await metaRef
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 10));
      final oldCount = (meta.data()?['chunkCount'] as num?)?.toInt() ?? 0;
      if (meta.exists && meta.data()?['fingerprint'] == fp) {
        await _prefs.setString(_hashKey, fp);
        return false;
      }
      final batch = _db.batch();
      for (var i = 0; i < chunks.length; i++) {
        batch.set(_notes.doc(WrongCheckSharePaths.chunkDoc(i)), {
          'index': i,
          'payload': chunks[i],
        });
      }
      for (var i = chunks.length; i < oldCount && i < 60; i++) {
        batch.delete(_notes.doc(WrongCheckSharePaths.chunkDoc(i)));
      }
      batch.set(metaRef, {
        'version': 1,
        'chunkCount': chunks.length,
        'itemCount': problems.length,
        'fingerprint': fp,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      });
      await batch.commit().timeout(const Duration(seconds: 20));
      await _prefs.setString(_hashKey, fp);
      return true;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') _lastDeniedAt = DateTime.now();
      debugPrint('WrongCheckShareUploader: ${e.code}');
      return false;
    } catch (e) {
      debugPrint('WrongCheckShareUploader: $e');
      return false;
    } finally {
      _running = false;
    }
  }
}

/// 선생님·보호자 기기: 학생·자녀의 공유 오답을 읽는다.
class WrongCheckShareReader {
  WrongCheckShareReader(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);

  Future<WrongCheckRemoteResult> read(
    String studentUid, {
    required bool teacherMode,
    String? viewerUid,
  }) async {
    final uid = studentUid.trim();
    if (uid.isEmpty) {
      return const WrongCheckRemoteResult(WrongCheckRemoteStatus.unavailable);
    }
    try {
      final base = _user(uid);
      final meta = await base
          .collection(WrongCheckSharePaths.notes)
          .doc(WrongCheckSharePaths.metaDoc)
          .get()
          .timeout(const Duration(seconds: 12));
      if (!meta.exists) {
        return const WrongCheckRemoteResult(WrongCheckRemoteStatus.notUploaded);
      }
      final count = (meta.data()?['chunkCount'] as num?)?.toInt() ?? 0;
      final chunks = <String>[];
      for (var i = 0; i < count && i < 60; i++) {
        final snap = await base
            .collection(WrongCheckSharePaths.notes)
            .doc(WrongCheckSharePaths.chunkDoc(i))
            .get()
            .timeout(const Duration(seconds: 12));
        final payload = snap.data()?['payload'];
        if (payload is String) chunks.add(payload);
      }
      return WrongCheckRemoteResult(
        WrongCheckRemoteStatus.ok,
        WrongCheckShareCodec.decodeChunks(chunks),
      );
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') {
        return const WrongCheckRemoteResult(WrongCheckRemoteStatus.unavailable);
      }
      if (teacherMode) {
        return const WrongCheckRemoteResult(WrongCheckRemoteStatus.notLinked);
      }
      // 보호자: 허용 문서가 없으면 승인 대기, 규칙 자체가 없으면 unavailable.
      final viewer = (viewerUid ?? '').trim();
      if (viewer.isEmpty) {
        return const WrongCheckRemoteResult(WrongCheckRemoteStatus.unavailable);
      }
      try {
        final grant = await _user(uid)
            .collection(WrongCheckSharePaths.viewers)
            .doc(viewer)
            .get()
            .timeout(const Duration(seconds: 12));
        return WrongCheckRemoteResult(grant.exists
            ? WrongCheckRemoteStatus.unavailable
            : WrongCheckRemoteStatus.needsApproval);
      } on FirebaseException {
        return const WrongCheckRemoteResult(WrongCheckRemoteStatus.unavailable);
      } catch (_) {
        return const WrongCheckRemoteResult(WrongCheckRemoteStatus.unavailable);
      }
    } catch (_) {
      return const WrongCheckRemoteResult(WrongCheckRemoteStatus.unavailable);
    }
  }

  /// 아이디코드로 자녀 uid 찾기(inviteIndex 는 로그인한 사용자가 읽을 수 있음).
  Future<String?> uidForInviteCode(String code) async {
    final key = code.trim().toUpperCase();
    if (key.isEmpty) return null;
    try {
      final idx = await _db
          .collection('inviteIndex')
          .doc(key)
          .get()
          .timeout(const Duration(seconds: 12));
      final uid = idx.data()?['uid']?.toString().trim();
      return uid == null || uid.isEmpty ? null : uid;
    } catch (_) {
      return null;
    }
  }

  /// 보호자: 자녀에게 오답 열람을 요청한다.
  Future<bool> requestGuardianAccess({
    required String studentUid,
    required String guardianUid,
    required String guardianName,
  }) async {
    if (studentUid.isEmpty || guardianUid.isEmpty || studentUid == guardianUid) {
      return false;
    }
    try {
      await _user(studentUid)
          .collection(WrongCheckSharePaths.requests)
          .doc(guardianUid)
          .set({
        'viewerUid': guardianUid,
        'viewerName': guardianName.length > 40
            ? guardianName.substring(0, 40)
            : guardianName,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      }).timeout(const Duration(seconds: 12));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 보호자: 자녀 연결을 지울 때 열람 허용·요청도 거둔다.
  Future<void> withdrawGuardianAccess({
    required String studentUid,
    required String guardianUid,
  }) async {
    for (final col in const [
      WrongCheckSharePaths.viewers,
      WrongCheckSharePaths.requests,
    ]) {
      try {
        await _user(studentUid)
            .collection(col)
            .doc(guardianUid)
            .delete()
            .timeout(const Duration(seconds: 8));
      } catch (_) {}
    }
  }
}

class WrongCheckViewerRequest {
  const WrongCheckViewerRequest({
    required this.viewerUid,
    required this.viewerName,
  });

  final String viewerUid;
  final String viewerName;
}

/// 학생 기기: 보호자 열람 요청 확인과 허용·거절.
class WrongCheckViewerGrants {
  WrongCheckViewerGrants({required FirebaseFirestore db, required String uid})
      : _db = db,
        _uid = uid;

  final FirebaseFirestore _db;
  final String _uid;

  DocumentReference<Map<String, dynamic>> get _me =>
      _db.collection('users').doc(_uid);

  Future<List<WrongCheckViewerRequest>> pendingRequests() async {
    try {
      final snap = await _me
          .collection(WrongCheckSharePaths.requests)
          .get()
          .timeout(const Duration(seconds: 10));
      return [
        for (final d in snap.docs)
          WrongCheckViewerRequest(
            viewerUid: d.id,
            viewerName: (d.data()['viewerName'] ?? '').toString(),
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<List<WrongCheckViewerRequest>> grantedViewers() async {
    try {
      final snap = await _me
          .collection(WrongCheckSharePaths.viewers)
          .get()
          .timeout(const Duration(seconds: 10));
      return [
        for (final d in snap.docs)
          WrongCheckViewerRequest(
            viewerUid: d.id,
            viewerName: (d.data()['viewerName'] ?? '').toString(),
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<bool> approve(WrongCheckViewerRequest r) async {
    try {
      final batch = _db.batch();
      batch.set(_me.collection(WrongCheckSharePaths.viewers).doc(r.viewerUid), {
        'viewerUid': r.viewerUid,
        'viewerName': r.viewerName,
        'grantedAt': DateTime.now().toUtc().toIso8601String(),
      });
      batch.delete(
          _me.collection(WrongCheckSharePaths.requests).doc(r.viewerUid));
      await batch.commit().timeout(const Duration(seconds: 12));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> decline(WrongCheckViewerRequest r) async {
    try {
      await _me
          .collection(WrongCheckSharePaths.requests)
          .doc(r.viewerUid)
          .delete()
          .timeout(const Duration(seconds: 12));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> revoke(String viewerUid) async {
    try {
      await _me
          .collection(WrongCheckSharePaths.viewers)
          .doc(viewerUid)
          .delete()
          .timeout(const Duration(seconds: 12));
      return true;
    } catch (_) {
      return false;
    }
  }
}
