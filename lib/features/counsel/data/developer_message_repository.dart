import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';

/// 교무실 「교장선생님에게 쪽지」를 담는 Firestore 컬렉션.
const developerMessagesCollection = 'developer_messages';

/// 쪽지 본문 최대 글자 수(보안 규칙과 같게 유지).
const developerMessageMaxBodyLength = 4000;

final developerMessageRepositoryProvider = Provider<DeveloperMessageRepository>(
  (ref) {
    return DeveloperMessageRepository();
  },
);

class DeveloperMessageException implements Exception {
  const DeveloperMessageException(this.code, [this.message]);

  /// not_signed_in, firebase_unavailable, empty_body, too_long, send_failed
  final String code;
  final String? message;

  String get messageKo => switch (code) {
    'not_signed_in' => '구글 계정으로 로그인한 뒤 보내 주세요.',
    'firebase_unavailable' => '지금은 서버에 연결할 수 없어요.',
    'empty_body' => '내용을 적어 주세요.',
    'too_long' => '쪽지는 $developerMessageMaxBodyLength자 이하로 적어 주세요.',
    _ => message ?? '쪽지를 보내지 못했어요.',
  };

  @override
  String toString() => 'DeveloperMessageException($code)';
}

class DeveloperMessage {
  const DeveloperMessage({
    required this.id,
    required this.senderUid,
    required this.nickname,
    required this.grade,
    required this.appVersion,
    required this.createdAt,
    required this.body,
    required this.read,
    this.senderEmail = '',
    this.reply = '',
    this.repliedAt,
  });

  final String id;
  final String senderUid;
  final String senderEmail;
  final String nickname;
  final String grade;
  final String appVersion;
  final DateTime createdAt;
  final String body;
  final bool read;
  final String reply;
  final DateTime? repliedAt;

  bool get hasReply => reply.trim().isNotEmpty;

  String get preview {
    final t = body.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (t.length <= 48) return t;
    return '${t.substring(0, 48)}…';
  }

  factory DeveloperMessage.fromMap(String id, Map<String, Object?> raw) {
    return DeveloperMessage(
      id: id,
      senderUid: '${raw['senderUid'] ?? ''}',
      senderEmail: '${raw['senderEmail'] ?? ''}',
      nickname: '${raw['nickname'] ?? ''}'.trim(),
      grade: '${raw['grade'] ?? ''}'.trim(),
      appVersion: '${raw['appVersion'] ?? ''}'.trim(),
      createdAt:
          parseDeveloperMessageTime(raw['createdAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      body: '${raw['body'] ?? ''}',
      read: raw['read'] == true,
      reply: '${raw['reply'] ?? ''}',
      repliedAt: parseDeveloperMessageTime(raw['repliedAt']),
    );
  }

  factory DeveloperMessage.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return DeveloperMessage.fromMap(
      doc.id,
      Map<String, Object?>.from(doc.data() ?? const {}),
    );
  }
}

DateTime? parseDeveloperMessageTime(Object? raw) {
  if (raw == null) return null;
  if (raw is DateTime) return raw.toUtc();
  if (raw is Timestamp) return raw.toDate().toUtc();
  if (raw is String) return DateTime.tryParse(raw)?.toUtc();
  return null;
}

/// 쪽지 시각을 한국 시간 짧은 표기로 보여 준다.
String formatDeveloperMessageTimeKo(DateTime? time) {
  if (time == null) return '';
  final k = time.toUtc().add(const Duration(hours: 9));
  String p(int n) => n.toString().padLeft(2, '0');
  return '${k.year}.${p(k.month)}.${p(k.day)} ${p(k.hour)}:${p(k.minute)}';
}

class DeveloperMessageRepository {
  DeveloperMessageRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    String? Function()? currentUid,
    String? Function()? currentEmail,
  }) : _firestoreOverride = firestore,
       _authOverride = auth,
       _currentUid = currentUid,
       _currentEmail = currentEmail;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;
  final String? Function()? _currentUid;
  final String? Function()? _currentEmail;

  FirebaseFirestore? get _db =>
      _firestoreOverride ??
      (FirebaseBootstrap.isReady ? FirebaseFirestore.instance : null);

  String? get _uid {
    if (_currentUid != null) return _currentUid();
    final user = _authOverride != null
        ? _authOverride.currentUser
        : (FirebaseBootstrap.isReady
              ? FirebaseAuth.instance.currentUser
              : null);
    return user?.uid;
  }

  String? get _email {
    if (_currentEmail != null) return _currentEmail();
    final user = _authOverride != null
        ? _authOverride.currentUser
        : (FirebaseBootstrap.isReady
              ? FirebaseAuth.instance.currentUser
              : null);
    return user?.email;
  }

  CollectionReference<Map<String, dynamic>>? get _col {
    final db = _db;
    if (db == null) return null;
    return db.collection(developerMessagesCollection);
  }

  /// 학생이 교장선생님에게 쪽지를 남긴다.
  Future<String> send({
    required String body,
    required String nickname,
    required String grade,
    required String appVersion,
    String? senderEmail,
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      throw const DeveloperMessageException('empty_body');
    }
    if (trimmed.length > developerMessageMaxBodyLength) {
      throw const DeveloperMessageException('too_long');
    }
    final uid = _uid?.trim() ?? '';
    if (uid.isEmpty) {
      throw const DeveloperMessageException('not_signed_in');
    }
    final col = _col;
    if (col == null) {
      throw const DeveloperMessageException('firebase_unavailable');
    }
    final email = (senderEmail ?? _email ?? '').trim();
    try {
      final doc = await col.add({
        'senderUid': uid,
        'senderEmail': email,
        'nickname': nickname.trim(),
        'grade': grade.trim(),
        'appVersion': appVersion.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'body': trimmed,
        'read': false,
      });
      return doc.id;
    } catch (e) {
      throw DeveloperMessageException('send_failed', e.toString());
    }
  }

  Query<Map<String, dynamic>> _listQuery() {
    final col = _col;
    if (col == null) {
      throw const DeveloperMessageException('firebase_unavailable');
    }
    return col.orderBy('createdAt', descending: true);
  }

  Future<List<DeveloperMessage>> list({int limit = 200}) async {
    final snap = await _listQuery().limit(limit).get();
    return [for (final doc in snap.docs) DeveloperMessage.fromDoc(doc)];
  }

  Stream<List<DeveloperMessage>> watch({int limit = 200}) {
    final col = _col;
    if (col == null) {
      return Stream.error(
        const DeveloperMessageException('firebase_unavailable'),
      );
    }
    return _listQuery().limit(limit).snapshots().map((snap) {
      return [for (final doc in snap.docs) DeveloperMessage.fromDoc(doc)];
    });
  }

  Future<int> unreadCount() async {
    final col = _col;
    if (col == null) {
      throw const DeveloperMessageException('firebase_unavailable');
    }
    final snap = await col.where('read', isEqualTo: false).get();
    return snap.docs.length;
  }

  Future<void> markRead(String id, {bool read = true}) async {
    final col = _col;
    if (col == null) {
      throw const DeveloperMessageException('firebase_unavailable');
    }
    await col.doc(id).update({'read': read});
  }

  /// 개발자가 남기는 답장·메모. 학생 화면에는 아직 보여 주지 않는다.
  Future<void> saveReply(String id, String reply) async {
    final col = _col;
    if (col == null) {
      throw const DeveloperMessageException('firebase_unavailable');
    }
    final trimmed = reply.trim();
    await col.doc(id).update({
      'reply': trimmed,
      'repliedAt': trimmed.isEmpty ? null : FieldValue.serverTimestamp(),
    });
  }
}
