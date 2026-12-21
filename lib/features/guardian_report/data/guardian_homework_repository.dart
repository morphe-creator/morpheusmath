import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

final guardianHomeworkRepositoryProvider = Provider<GuardianHomeworkRepository>(
  (ref) => GuardianHomeworkRepository(ref.watch(sharedPreferencesProvider)),
);

/// 보호자가 자녀에게 보낸 숙제 한 건.
class GuardianHomeworkRecord {
  const GuardianHomeworkRecord({
    required this.id,
    required this.childId,
    required this.subject,
    required this.stageId,
    required this.titleKo,
    required this.unitTitleKo,
    required this.status,
    required this.assignedAt,
    required this.deliveredRemotely,
    this.completedAt,
    this.completedScore,
    this.remoteAssignmentId,
  });

  final String id;
  final String childId;
  final HomeworkSubject subject;
  final String stageId;
  final String titleKo;
  final String unitTitleKo;
  final HomeworkStatus status;
  final DateTime assignedAt;
  final DateTime? completedAt;
  final int? completedScore;

  /// 원격 자녀에게 클라우드 숙제로 전달됐는지(로컬 자녀는 기기 숙제 목록으로 전달).
  final bool deliveredRemotely;
  final String? remoteAssignmentId;

  GuardianHomeworkRecord copyWith({
    HomeworkStatus? status,
    DateTime? completedAt,
    int? completedScore,
  }) {
    return GuardianHomeworkRecord(
      id: id,
      childId: childId,
      subject: subject,
      stageId: stageId,
      titleKo: titleKo,
      unitTitleKo: unitTitleKo,
      status: status ?? this.status,
      assignedAt: assignedAt,
      completedAt: completedAt ?? this.completedAt,
      completedScore: completedScore ?? this.completedScore,
      deliveredRemotely: deliveredRemotely,
      remoteAssignmentId: remoteAssignmentId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'childId': childId,
        'subject': subject.wire,
        'stageId': stageId,
        'titleKo': titleKo,
        'unitTitleKo': unitTitleKo,
        'status': status.wire,
        'assignedAt': assignedAt.toIso8601String(),
        if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
        if (completedScore != null) 'completedScore': completedScore,
        'deliveredRemotely': deliveredRemotely,
        if (remoteAssignmentId != null) 'remoteAssignmentId': remoteAssignmentId,
        'sender': 'guardian',
      };

  static GuardianHomeworkRecord? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString() ?? '';
    final childId = raw['childId']?.toString() ?? '';
    final assignedAt = DateTime.tryParse(raw['assignedAt']?.toString() ?? '');
    if (id.isEmpty || childId.isEmpty || assignedAt == null) return null;
    return GuardianHomeworkRecord(
      id: id,
      childId: childId,
      subject: HomeworkSubjectX.fromWire(raw['subject']?.toString()),
      stageId: raw['stageId']?.toString() ?? '',
      titleKo: raw['titleKo']?.toString() ?? '',
      unitTitleKo: raw['unitTitleKo']?.toString() ?? '',
      status: HomeworkStatusX.fromWire(raw['status']?.toString()),
      assignedAt: assignedAt,
      completedAt: DateTime.tryParse(raw['completedAt']?.toString() ?? ''),
      completedScore: (raw['completedScore'] as num?)?.toInt(),
      deliveredRemotely: raw['deliveredRemotely'] == true,
      remoteAssignmentId: raw['remoteAssignmentId']?.toString(),
    );
  }

  /// 학생의 기존 숙제 목록에 보여 줄 형태로 바꾼다.
  HomeworkAssignment toAssignment() => HomeworkAssignment(
        id: id,
        teacherUid: 'guardian',
        studentUid: 'local-device',
        subject: subject,
        stageId: stageId,
        titleKo: '[보호자] $titleKo',
        status: status,
        assignedAt: assignedAt,
        completedAt: completedAt,
        completedScore: completedScore,
      );
}

/// 보호자 숙제 저장소. 로컬 1번 자녀(현재 기기)의 숙제는 이 저장소가 곧 학생 숙제 목록이다.
class GuardianHomeworkRepository {
  GuardianHomeworkRepository(this._prefs);

  final SharedPreferences _prefs;

  List<GuardianHomeworkRecord> loadAll() {
    final raw = _prefs.getString(StorageKeys.guardianHomeworkV1);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (GuardianHomeworkRecord.fromJson(item) != null)
            GuardianHomeworkRecord.fromJson(item)!,
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveAll(List<GuardianHomeworkRecord> items) async {
    await _prefs.setString(
      StorageKeys.guardianHomeworkV1,
      jsonEncode([for (final i in items) i.toJson()]),
    );
  }

  /// 특정 자녀에게 보낸 숙제(최근 순).
  List<GuardianHomeworkRecord> forChild(String childId) {
    final list = loadAll().where((h) => h.childId == childId).toList()
      ..sort((a, b) => b.assignedAt.compareTo(a.assignedAt));
    return list;
  }

  Future<List<GuardianHomeworkRecord>> addAll(
    List<GuardianHomeworkRecord> items,
  ) async {
    final all = [...loadAll(), ...items];
    await _saveAll(all);
    return items;
  }

  /// 현재 기기 학생에게 보호자가 보낸 숙제.
  List<GuardianHomeworkRecord> localDeviceRecords(
    List<GuardianChildProfile> children,
  ) {
    final localIds = {
      for (final c in children)
        if (c.isLocalDevice) c.id,
    };
    if (localIds.isEmpty) return const [];
    return loadAll().where((h) => localIds.contains(h.childId)).toList();
  }

  /// 학생이 단원을 완료했을 때 보호자 숙제를 완료 처리한다.
  Future<int> markStageComplete({
    required String subjectWire,
    required String stageId,
    int? score,
    DateTime? now,
  }) async {
    if (stageId.isEmpty) return 0;
    final all = loadAll();
    var changed = 0;
    final next = <GuardianHomeworkRecord>[];
    for (final h in all) {
      final sameSubject = h.subject.wire == subjectWire ||
          (subjectWire == 'korean' && h.subject == HomeworkSubject.korean) ;
      if (h.status == HomeworkStatus.assigned &&
          h.stageId == stageId &&
          sameSubject &&
          !h.deliveredRemotely) {
        next.add(h.copyWith(
          status: HomeworkStatus.completed,
          completedAt: now ?? DateTime.now(),
          completedScore: score,
        ));
        changed++;
      } else {
        next.add(h);
      }
    }
    if (changed > 0) await _saveAll(next);
    return changed;
  }

  /// 원격 자녀 숙제 상태를 클라우드 목록으로 갱신한다.
  Future<void> syncRemoteStatuses(
    String childId,
    List<HomeworkAssignment> remote,
  ) async {
    if (remote.isEmpty) return;
    final byKey = <String, HomeworkAssignment>{};
    for (final r in remote) {
      byKey['${r.subject.wire}|${r.stageId}'] = r;
    }
    final all = loadAll();
    var changed = false;
    final next = <GuardianHomeworkRecord>[];
    for (final h in all) {
      final match = h.childId == childId && h.deliveredRemotely
          ? byKey['${h.subject.wire}|${h.stageId}']
          : null;
      if (match != null && match.status != h.status) {
        next.add(h.copyWith(
          status: match.status,
          completedAt: match.completedAt,
          completedScore: match.completedScore,
        ));
        changed = true;
      } else {
        next.add(h);
      }
    }
    if (changed) await _saveAll(next);
  }
}
