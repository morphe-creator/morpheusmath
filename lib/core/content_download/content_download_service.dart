import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';

import 'content_download_policy.dart';

/// 서버 파일 받기(Storage) + 기록(Firestore) + 기기 캐시. 과목 공통.
class ContentDownloadService {
  ContentDownloadService({
    FirebaseStorage? storage,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseStorage _storage;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String? get uid => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _recordRef(
    String uid,
    ContentFile f,
  ) =>
      _firestore
          .collection('users')
          .doc(uid)
          .collection('contentDownloads')
          .doc(f.recordId);

  /// 서버 파일의 sha256(업로드 도구가 메타데이터에 넣음)과 크기.
  Future<({String sha, int size})> serverInfo(ContentFile f) async {
    final meta = await _storage.ref(f.remotePath).getMetadata();
    final sha = meta.customMetadata?['sha256'];
    if (sha == null || sha.isEmpty) {
      throw StateError('서버 파일 정보가 없습니다: ${f.remotePath}');
    }
    return (sha: sha, size: meta.size ?? -1);
  }

  Future<ContentDownloadRecord?> readRecord(ContentFile f) async {
    final u = uid;
    if (u == null) throw StateError('로그인이 필요합니다.');
    final snap = await _recordRef(u, f).get();
    final d = snap.data();
    if (d == null) return null;
    return ContentDownloadRecord(
      sha: (d['sha'] as String?) ?? '',
      count: (d['count'] as num?)?.toInt() ?? 0,
      paidCount: (d['paidCount'] as num?)?.toInt() ?? 0,
    );
  }

  /// 받은 뒤 기록. 처음이면 만들고, 아니면 횟수를 1 올린다.
  Future<void> writeRecord(
    ContentFile f, {
    required String sha,
    required ContentDownloadRecord? previous,
    required bool paid,
  }) async {
    final u = uid;
    if (u == null) return;
    if (FamilyAccessPolicy.isRestrictedAge &&
        !FamilyAccessPolicy.onlineDataAllowedFor(u)) {
      return;
    }
    final ref = _recordRef(u, f);
    final now = FieldValue.serverTimestamp();
    if (previous == null) {
      await ref.set({
        'firstAt': now,
        'lastAt': now,
        'count': 1,
        'paidCount': 0,
        'sha': sha,
      });
    } else {
      await ref.update({
        'lastAt': now,
        'count': previous.count + 1,
        'paidCount': previous.paidCount + (paid ? 1 : 0),
        'sha': sha,
      });
    }
  }

  // ── 기기 캐시 ──────────────────────────────────────────────

  Future<File> _cacheFile(ContentFile f) async {
    final base = await getApplicationSupportDirectory();
    final parts = ['content_cache', ...f.remotePath.split('/')];
    return File([base.path, ...parts].join(Platform.pathSeparator));
  }

  /// 캐시 파일과 함께 저장한 sha(파일이 없거나 크기가 다르면 null).
  Future<String?> cachedSha(ContentFile f, {int? expectedSize}) async {
    final file = await _cacheFile(f);
    final shaFile = File('${file.path}.sha256');
    if (!await file.exists() || !await shaFile.exists()) return null;
    if (expectedSize != null &&
        expectedSize >= 0 &&
        await file.length() != expectedSize) {
      return null;
    }
    return (await shaFile.readAsString()).trim();
  }

  Future<File> cachedFile(ContentFile f) => _cacheFile(f);

  /// 서버에서 내려받아 캐시에 둔다. 크기가 맞지 않으면 실패.
  Future<File> download(ContentFile f, {required String sha, int? size}) async {
    final file = await _cacheFile(f);
    await file.parent.create(recursive: true);
    final tmp = File('${file.path}.part');
    if (await tmp.exists()) await tmp.delete();
    await _storage.ref(f.remotePath).writeToFile(tmp);
    if (size != null && size >= 0 && await tmp.length() != size) {
      await tmp.delete();
      throw StateError('받은 파일 크기가 맞지 않습니다.');
    }
    if (await file.exists()) await file.delete();
    await tmp.rename(file.path);
    await File('${file.path}.sha256').writeAsString(sha, flush: true);
    return file;
  }
}
