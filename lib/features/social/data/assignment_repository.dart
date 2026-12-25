import 'dart:async';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/display_name_helper.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/homework_bulk_plan.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_children_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_homework_repository.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

final assignmentRepositoryProvider = Provider<AssignmentRepository>((ref) {
  return AssignmentRepository(
    sync: ref.watch(cloudSyncServiceProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  );
});

/// 제출기한을 정하지 않았을 때 사용할 기본 제출기한.
/// 오늘을 기준으로 이틀 뒤 날짜의 자정(00:00)으로 설정한다.
DateTime defaultHomeworkDeadline([DateTime? now]) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  return today.add(const Duration(days: 2));
}

/// 선생님-학생 숙제 배정 · 완료 · 지도 메일 알림.
class AssignmentRepository {
  AssignmentRepository({
    required CloudSyncService sync,
    required SharedPreferences prefs,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _sync = sync,
       _prefs = prefs,
       _firestoreOverride = firestore,
       _authOverride = auth;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;
  final CloudSyncService _sync;
  final SharedPreferences _prefs;

  FirebaseFirestore? get _db =>
      _firestoreOverride ??
      (FirebaseBootstrap.isReady ? FirebaseFirestore.instance : null);

  User? get _user => _authOverride != null
      ? _authOverride.currentUser
      : (FirebaseBootstrap.isReady ? FirebaseAuth.instance.currentUser : null);

  bool get isAvailable => _sync.isCloudAvailable;

  /// 학생이 스테이지를 클리어했을 때 열린 숙제 완료 + 지도 메일.
  /// 보호자가 현재 기기 자녀에게 보낸 숙제(학생의 기존 숙제 목록에 함께 표시).
  List<HomeworkAssignment> _guardianLocalHomework() {
    final children = GuardianChildrenRepository(_prefs).loadAll();
    final records = GuardianHomeworkRepository(_prefs).localDeviceRecords(children);
    return [for (final r in records) r.toAssignment()];
  }

  List<HomeworkAssignment> _mergeGuardianLocal(List<HomeworkAssignment> cloud) {
    final local = _guardianLocalHomework();
    if (local.isEmpty) return cloud;
    final merged = [...cloud, ...local];
    merged.sort((a, b) => (b.assignedAt ?? DateTime(1970))
        .compareTo(a.assignedAt ?? DateTime(1970)));
    return merged;
  }

  Future<void> checkOpenAssignmentsAndNotify({
    required String stageId,
    required String subject,
    required int score,
  }) async {
    try {
      await GuardianHomeworkRepository(_prefs).markStageComplete(
        subjectWire: subject,
        stageId: stageId,
        score: score,
      );
    } catch (e) {
      debugPrint('GuardianHomework markStageComplete: $e');
    }
    if (!isAvailable) return;
    final me = _user;
    final db = _db;
    if (me == null || db == null || stageId.isEmpty) return;

    try {
      await expireOverdueAssignments();
      final q = await db
          .collection('assignments')
          .where('studentUid', isEqualTo: me.uid)
          .get();

      for (final doc in q.docs) {
        final data = doc.data();
        if (data['status'] != 'assigned' ||
            data['subject'] != subject ||
            data['stageId'] != stageId) {
          continue;
        }
        final minScore = (data['minScore'] as num?)?.toInt();
        if (minScore != null && score < minScore) continue;
        await markComplete(doc.id, score: score);
      }
    } catch (e, st) {
      debugPrint('AssignmentRepository.checkOpenAssignmentsAndNotify: $e\n$st');
    }
  }

  /// 여러 학생 × 여러 단원을 한 번에 배정. 인원 상한은 두지 않는다.
  Future<String?> assignHomeworkBatch({
    required List<String> studentUids,
    required HomeworkSubject subject,
    required List<({String stageId, String titleKo})> stages,
    int? minScore,
    DateTime? deadlineAt,
  }) async {
    if (studentUids.isEmpty) return '학생을 선택해 주세요';
    if (stages.isEmpty) return '보낼 숙제가 없어요';
    // 여러 숙제를 한 번에 만들 때는 모든 숙제에 같은 기본 기한을 적용한다.
    final effectiveDeadline = deadlineAt ?? defaultHomeworkDeadline();
    final unique = studentUids.toSet().toList(growable: false);
    if (unique.length != studentUids.length) {
      // 중복 uid 제거 후 진행
    }
    for (final uid in unique) {
      for (final stage in stages) {
        final err = await assignHomework(
          studentUid: uid,
          subject: subject,
          stageId: stage.stageId,
          titleKo: stage.titleKo,
          minScore: stage.stageId.isEmpty ? null : minScore,
          deadlineAt: effectiveDeadline,
        );
        if (err != null) return err;
      }
    }
    return null;
  }

  /// 한 번의 일괄 쓰기에 넣을 서로 다른 학생 수.
  /// 보안 규칙이 문서마다 학생 연결(friendships)을 읽는데, 일괄 쓰기 한 번에
  /// 읽을 수 있는 문서 수(20)를 넘지 않게 학생 10명씩 나눈다.
  static const bulkStudentsPerBatch = 10;

  /// 일괄 쓰기 한 번의 문서 수 상한(Firestore 500보다 여유 있게).
  static const bulkWritesPerBatch = 450;

  /// 학년별·일괄 숙제. 학생 연결을 먼저 모두 확인한 뒤 일괄 쓰기로 저장한다.
  /// 문서 모양은 [assignHomework]와 같다.
  Future<String?> assignHomeworkPlan(BulkHomeworkPlan plan) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '클라우드 로그인 필요';
    if (plan.studentCount == 0) return '학생을 선택해 주세요';
    if (plan.groupsMissingStages.isNotEmpty) {
      return '${plan.groupsMissingStages.first.label} 숙제를 골라 주세요';
    }
    if (!plan.deadlineAt.isAfter(DateTime.now())) {
      return '제출기한은 현재 시각 이후여야 합니다';
    }
    final minScore = plan.minScore;
    if (minScore != null && (minScore < 0 || minScore > 200)) {
      return '목표 점수는 0~200으로 지정하세요';
    }
    for (final g in plan.groups) {
      for (final st in g.stages) {
        final t = st.titleKo.trim();
        if (t.isEmpty) return '숙제 제목을 입력하세요';
        if (t.length > 120) return '제목은 120자 이내로 입력하세요';
      }
    }
    final students = plan.studentUids;
    if (students.contains(me.uid)) return '자기 자신에게는 숙제를 낼 수 없습니다';

    // 선생-학생 관계 확인(학생마다 한 번).
    final checks = await Future.wait([
      for (final uid in students)
        db.collection('friendships').doc(_pairId(me.uid, uid)).get(),
    ]);
    for (var i = 0; i < students.length; i++) {
      final snap = checks[i];
      if (!snap.exists) return '연결된 학생이 아닙니다';
      final f = snap.data() ?? {};
      if (f['status'] != 'accepted' ||
          f['relation'] != 'teacher_student' ||
          f['teacherUid']?.toString() != me.uid ||
          f['studentUid']?.toString() != students[i]) {
        return '선생님-학생 관계가 아닙니다';
      }
    }

    final payloads = plan.assignmentPayloads(
      teacherUid: me.uid,
      now: DateTime.now(),
    );
    for (final chunk in chunkBulkPayloads(payloads)) {
      final batch = db.batch();
      for (final p in chunk) {
        batch.set(db.collection('assignments').doc(), p);
      }
      await batch.commit();
    }
    return null;
  }

  static String _pairId(String a, String b) {
    final pair = [a, b]..sort();
    return '${pair[0]}_${pair[1]}';
  }

  /// 일괄 쓰기 묶음 나누기: 학생 [bulkStudentsPerBatch]명, 문서 [bulkWritesPerBatch]개 이하.
  @visibleForTesting
  static List<List<Map<String, dynamic>>> chunkBulkPayloads(
    List<Map<String, dynamic>> payloads,
  ) {
    final chunks = <List<Map<String, dynamic>>>[];
    var current = <Map<String, dynamic>>[];
    var students = <String>{};
    for (final p in payloads) {
      final uid = p['studentUid'].toString();
      final newStudent = !students.contains(uid);
      if (current.isNotEmpty &&
          ((newStudent && students.length >= bulkStudentsPerBatch) ||
              current.length >= bulkWritesPerBatch)) {
        chunks.add(current);
        current = [];
        students = {};
      }
      current.add(p);
      students.add(uid);
    }
    if (current.isNotEmpty) chunks.add(current);
    return chunks;
  }

  Future<String?> assignHomework({
    required String studentUid,
    required HomeworkSubject subject,
    required String stageId,
    required String titleKo,
    int? minScore,
    DateTime? deadlineAt,
  }) async {
    final effectiveDeadline = deadlineAt ?? defaultHomeworkDeadline();
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '클라우드 로그인 필요';
    if (studentUid == me.uid) return '자기 자신에게는 숙제를 낼 수 없습니다';
    if (titleKo.trim().isEmpty) return '숙제 제목을 입력하세요';
    if (titleKo.trim().length > 120) return '제목은 120자 이내로 입력하세요';
    if (minScore != null &&
        (stageId.isEmpty || minScore < 0 || minScore > 200)) {
      return '목표 점수는 단원 숙제에서 0~200으로 지정하세요';
    }
    if (!effectiveDeadline.isAfter(DateTime.now())) {
      return '제출기한은 현재 시각 이후여야 합니다';
    }

    // 선생-학생 관계 확인
    final pair = [me.uid, studentUid]..sort();
    final fid = '${pair[0]}_${pair[1]}';
    final friendship = await db.collection('friendships').doc(fid).get();
    if (!friendship.exists) return '연결된 학생이 아닙니다';
    final fdata = friendship.data() ?? {};
    if (fdata['status'] != 'accepted' ||
        fdata['relation'] != 'teacher_student' ||
        fdata['teacherUid']?.toString() != me.uid ||
        fdata['studentUid']?.toString() != studentUid) {
      return '선생님-학생 관계가 아닙니다';
    }

    final payload = <String, dynamic>{
      'teacherUid': me.uid,
      'studentUid': studentUid,
      'subject': subject.wire,
      'stageId': stageId,
      'titleKo': titleKo.trim(),
      'status': 'assigned',
      'minScore': ?minScore,
      'assignedAt': DateTime.now().toIso8601String(),
    };
    if (ElemHomework.isElemStage(stageId)) {
      payload['minAppVersion'] = ElemHomework.requiredVersionFor(stageId);
    }
    payload['deadlineAt'] = effectiveDeadline.toIso8601String();
    await db.collection('assignments').add(payload);
    return null;
  }

  /// 목표 점수에 미달한 숙제를 같은 내용으로 다시 보낸다.
  /// 제출기한만 새로 받고 목표 점수·학생·단원 정보는 원본을 유지한다.
  Future<String?> resendHomework(
    HomeworkAssignment original, {
    required DateTime deadlineAt,
  }) {
    return assignHomework(
      studentUid: original.studentUid,
      subject: original.subject,
      stageId: original.stageId,
      titleKo: original.titleKo,
      minScore: original.minScore,
      deadlineAt: deadlineAt,
    );
  }

  Future<List<HomeworkAssignment>> listMyHomework() async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return _guardianLocalHomework();
    await expireOverdueAssignments();
    final q = await db
        .collection('assignments')
        .where('studentUid', isEqualTo: me.uid)
        .get();
    final list = q.docs
        .map((d) => HomeworkAssignment.fromDoc(d.id, d.data()))
        .toList();
    list.sort((a, b) {
      final at = a.assignedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bt = b.assignedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bt.compareTo(at);
    });
    return _mergeGuardianLocal(list);
  }

  Future<List<HomeworkAssignment>> listStudentHomework(
    String studentUid,
  ) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return const [];
    final q = await db
        .collection('assignments')
        .where('teacherUid', isEqualTo: me.uid)
        .get();
    final list = q.docs
        .where((d) => d.data()['studentUid'] == studentUid)
        .map((d) => HomeworkAssignment.fromDoc(d.id, d.data()))
        .toList();
    list.sort((a, b) {
      final at = a.assignedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bt = b.assignedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bt.compareTo(at);
    });
    return list;
  }

  /// 이 선생님이 낸 숙제. 최근에 낸 순서로 온다.
  Future<List<HomeworkAssignment>> listSentByMe() async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return const [];
    final snap = await db
        .collection('assignments')
        .where('teacherUid', isEqualTo: me.uid)
        .get();
    return _parseHomework(snap);
  }

  List<HomeworkAssignment> _parseHomework(
    QuerySnapshot<Map<String, dynamic>> snap, {
    String? studentUid,
  }) {
    final items = snap.docs
        .where(
          (d) => studentUid == null || d.data()['studentUid'] == studentUid,
        )
        .map((d) => HomeworkAssignment.fromDoc(d.id, d.data()))
        .toList();
    items.sort(
      (a, b) => (b.assignedAt ?? DateTime(1970)).compareTo(
        a.assignedAt ?? DateTime(1970),
      ),
    );
    return items;
  }

  Stream<List<HomeworkAssignment>> watchMyHomework() {
    final me = _user;
    final db = _db;
    if (me == null || db == null) {
      return Stream.value(_guardianLocalHomework());
    }
    unawaited(expireOverdueAssignments());
    return db
        .collection('assignments')
        .where('studentUid', isEqualTo: me.uid)
        .snapshots()
        .map((s) => _mergeGuardianLocal(_parseHomework(s)));
  }

  /// 제출기한이 지난 미완료 숙제를 학생별로 미제출 처리한다.
  Future<void> expireOverdueAssignments() async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return;
    final now = DateTime.now();
    final snap = await db
        .collection('assignments')
        .where('studentUid', isEqualTo: me.uid)
        .where('status', isEqualTo: 'assigned')
        .get();
    final batch = db.batch();
    var changed = false;
    for (final doc in snap.docs) {
      final deadline = DateTime.tryParse(
        doc.data()['deadlineAt']?.toString() ?? '',
      );
      if (deadline != null && !deadline.isAfter(now)) {
        batch.update(doc.reference, {
          'status': 'missing',
          'missingAt': now.toIso8601String(),
        });
        changed = true;
      }
    }
    if (changed) await batch.commit();
  }

  Stream<List<HomeworkAssignment>> watchStudentHomework(String studentUid) {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return Stream.value(const []);
    return db
        .collection('assignments')
        .where('teacherUid', isEqualTo: me.uid)
        .snapshots()
        .map((s) => _parseHomework(s, studentUid: studentUid));
  }

  Future<String?> markComplete(String assignmentId, {int? score}) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '클라우드 로그인 필요';
    final assignmentRef = db.collection('assignments').doc(assignmentId);
    final mailRef = db.collection('progressMails').doc();
    final progress = _sync.buildLocalProgress();
    final name = resolveDisplayName(_prefs, user: me);
    return db.runTransaction<String?>((tx) async {
      final snap = await tx.get(assignmentRef);
      if (!snap.exists) return '숙제를 찾을 수 없습니다';
      final data = snap.data()!;
      if (data['studentUid'] != me.uid) return '본인 숙제만 완료할 수 있습니다';
      if (data['status'] != 'assigned') return '이미 처리된 숙제입니다';
      if ((data['stageId'] ?? '') != '' && score == null) {
        return '학습 단원을 완료해 주세요';
      }
      if (score != null && (score < 0 || score > 200)) return '점수 범위를 확인하세요';
      final minScore = (data['minScore'] as num?)?.toInt();
      if (minScore != null && score != null && score < minScore) {
        return '목표 점수에 도달하지 못했습니다';
      }
      final now = DateTime.now().toIso8601String();
      tx.update(assignmentRef, {
        'status': 'completed',
        'completedAt': now,
        'completedScore': ?score,
      });
      tx.set(mailRef, {
        'fromUid': me.uid,
        'toUid': data['teacherUid'],
        'fromName': name,
        'subject': '$name 님의 숙제 완료 · ${data['titleKo']}',
        'kind': 'assignmentComplete',
        'assignmentTitle': data['titleKo'],
        'assignmentSubject': data['subject'],
        'assignmentStageId': data['stageId'],
        'completedScore': ?score,
        'progress': progress.toMap(),
        'read': false,
        'createdAt': now,
      });
      return null;
    });
  }

  Future<String?> cancel(String assignmentId) async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return '클라우드 로그인 필요';
    final reference = db.collection('assignments').doc(assignmentId);
    return db.runTransaction<String?>((tx) async {
      final snap = await tx.get(reference);
      final data = snap.data();
      if (data == null) return '숙제를 찾을 수 없습니다';
      if (data['teacherUid'] != me.uid) return '선생님이 취소할 수 있습니다';
      if (data['status'] != 'assigned') return '이미 처리된 숙제입니다';
      tx.update(reference, {
        'status': 'cancelled',
        'cancelledAt': DateTime.now().toIso8601String(),
      });
      return null;
    });
  }

  /// 계정 삭제 시 호출 (FriendRepository.deleteMySocialData 와 함께).
  Future<void> deleteMyAssignments() async {
    final me = _user;
    final db = _db;
    if (me == null || db == null) return;

    Future<void> deleteByQuery(Query<Map<String, dynamic>> query) async {
      while (true) {
        final snap = await query.limit(200).get();
        if (snap.docs.isEmpty) break;
        var batch = db.batch();
        var n = 0;
        for (final d in snap.docs) {
          batch.delete(d.reference);
          n++;
          if (n >= 450) {
            await batch.commit();
            batch = db.batch();
            n = 0;
          }
        }
        if (n > 0) await batch.commit();
        if (snap.docs.length < 200) break;
      }
    }

    final uid = me.uid;
    await deleteByQuery(
      db.collection('assignments').where('teacherUid', isEqualTo: uid),
    );
    await deleteByQuery(
      db.collection('assignments').where('studentUid', isEqualTo: uid),
    );
  }
}
