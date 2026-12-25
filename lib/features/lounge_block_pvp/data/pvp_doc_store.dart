/// 대전 서버가 쓰는 문서 저장소 포트. 실제 앱은 Cloud Firestore([CloudPvpDocStore]),
/// 테스트·하네스는 같은 의미(트랜잭션·문서 구독·컬렉션 변경 구독·where 필터)의 [MemoryPvpDocStore]를 쓴다.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

typedef PvpDoc = Map<String, Object?>;

/// 컬렉션 변경 하나(문서 id, 내용).
typedef PvpDocChange = (String id, PvpDoc data);

abstract class PvpDocTx {
  Future<PvpDoc?> get(String path);
  void set(String path, PvpDoc data);
}

abstract class PvpDocStore {
  Future<PvpDoc?> get(String path);
  Future<void> set(String path, PvpDoc data);
  Future<T> transaction<T>(Future<T> Function(PvpDocTx tx) body);
  Stream<PvpDoc?> watchDoc(String path);

  /// [collectionPath] 아래 문서 중 새로 생기거나(그리고 [addedOnly]가 false면 바뀐) 것.
  /// [whereField]를 주면 그 필드 값이 [isEqualTo]인 문서만.
  Stream<List<PvpDocChange>> watchChanges(
    String collectionPath, {
    String? whereField,
    Object? isEqualTo,
    bool addedOnly = false,
  });
}

/// Cloud Firestore 구현(얇은 변환만).
class CloudPvpDocStore implements PvpDocStore {
  CloudPvpDocStore(this.db);
  final FirebaseFirestore db;

  @override
  Future<PvpDoc?> get(String path) async => (await db.doc(path).get()).data();

  @override
  Future<void> set(String path, PvpDoc data) => db.doc(path).set(data);

  @override
  Future<T> transaction<T>(Future<T> Function(PvpDocTx tx) body) =>
      db.runTransaction((tx) => body(_CloudTx(db, tx)));

  @override
  Stream<PvpDoc?> watchDoc(String path) =>
      db.doc(path).snapshots().map((s) => s.data());

  @override
  Stream<List<PvpDocChange>> watchChanges(
    String collectionPath, {
    String? whereField,
    Object? isEqualTo,
    bool addedOnly = false,
  }) {
    Query<Map<String, dynamic>> q = db.collection(collectionPath);
    if (whereField != null) q = q.where(whereField, isEqualTo: isEqualTo);
    return q.snapshots().map(
      (snap) => [
        for (final c in snap.docChanges)
          if (c.type == DocumentChangeType.added ||
              (!addedOnly && c.type == DocumentChangeType.modified))
            if (c.doc.data() != null) (c.doc.id, c.doc.data()!),
      ],
    );
  }
}

class _CloudTx implements PvpDocTx {
  _CloudTx(this.db, this.tx);
  final FirebaseFirestore db;
  final Transaction tx;

  @override
  Future<PvpDoc?> get(String path) async => (await tx.get(db.doc(path))).data();

  @override
  void set(String path, PvpDoc data) => tx.set(db.doc(path), data);
}

/// 인메모리 구현(테스트·하네스). 트랜잭션은 한 번에 하나씩 돌고 끝날 때 한꺼번에 반영된다.
class MemoryPvpDocStore implements PvpDocStore {
  final Map<String, PvpDoc> docs = {};
  final _changes = StreamController<(String, PvpDoc)>.broadcast();
  Future<void> _lock = Future.value();

  static String _parent(String path) =>
      path.substring(0, path.lastIndexOf('/'));
  static String _id(String path) => path.substring(path.lastIndexOf('/') + 1);

  PvpDoc _copy(PvpDoc d) => Map<String, Object?>.of(d);

  @override
  Future<PvpDoc?> get(String path) async =>
      docs[path] == null ? null : _copy(docs[path]!);

  void _write(String path, PvpDoc data) {
    docs[path] = _copy(data);
    _changes.add((path, _copy(data)));
  }

  @override
  Future<void> set(String path, PvpDoc data) async => _write(path, data);

  @override
  Future<T> transaction<T>(Future<T> Function(PvpDocTx tx) body) {
    final run = _lock.then((_) async {
      final tx = _MemTx(this);
      final out = await body(tx);
      for (final e in tx.writes.entries) {
        _write(e.key, e.value);
      }
      return out;
    });
    _lock = run.then((_) {}, onError: (_) {});
    return run;
  }

  @override
  Stream<PvpDoc?> watchDoc(String path) => Stream.multi((out) {
    final sub = _changes.stream
        .where((e) => e.$1 == path)
        .listen((e) => out.add(e.$2), onError: out.addError, onDone: out.close);
    out.onCancel = sub.cancel;
    out.add(docs[path] == null ? null : _copy(docs[path]!));
  });

  @override
  Stream<List<PvpDocChange>> watchChanges(
    String collectionPath, {
    String? whereField,
    Object? isEqualTo,
    bool addedOnly = false,
  }) => Stream.multi((out) {
    bool match(String path, PvpDoc d) =>
        _parent(path) == collectionPath &&
        (whereField == null || d[whereField] == isEqualTo);
    final seen = <String>{};
    // Subscribe before sending the first snapshot; async* yield/yield* leaves a gap.
    final sub = _changes.stream
        .where((e) => match(e.$1, e.$2))
        .listen(
          (e) {
            final added = seen.add(e.$1);
            if (added || !addedOnly) out.add([(_id(e.$1), e.$2)]);
          },
          onError: out.addError,
          onDone: out.close,
        );
    out.onCancel = sub.cancel;
    final initial = [
      for (final e in docs.entries)
        if (match(e.key, e.value)) (_id(e.key), _copy(e.value)),
    ];
    seen.addAll(initial.map((c) => '$collectionPath/${c.$1}'));
    out.add(initial);
  });
}

class _MemTx implements PvpDocTx {
  _MemTx(this.store);
  final MemoryPvpDocStore store;
  final Map<String, PvpDoc> writes = {};

  @override
  Future<PvpDoc?> get(String path) async =>
      writes[path] ??
      (store.docs[path] == null ? null : store._copy(store.docs[path]!));

  @override
  void set(String path, PvpDoc data) =>
      writes[path] = Map<String, Object?>.of(data);
}
