import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_homework_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_recent_activity.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_sequential_homework.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/social/presentation/high_homework_version_notice.dart';
import 'package:morpheusmath/features/social/presentation/math_homework_catalog.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 최근 학습 기록을 날짜별로 묶어 보여 주는 카드.
class GuardianRecentActivityCard extends StatelessWidget {
  const GuardianRecentActivityCard({
    super.key,
    required this.activities,
    required this.now,
  });

  final List<GuardianRecentActivity> activities;
  final DateTime now;

  static Color subjectColor(StatusSubject s) => switch (s) {
        StatusSubject.math => const Color(0xFF1D4ED8),
        StatusSubject.science => const Color(0xFF047857),
        StatusSubject.social => const Color(0xFFB45309),
        StatusSubject.english => const Color(0xFF7C3AED),
        StatusSubject.korean => const Color(0xFFBE123C),
        StatusSubject.informatics => const Color(0xFF0F766E),
      };

  @override
  Widget build(BuildContext context) {
    final groups =
        GuardianRecentActivityCollector.groupByDay(activities, now: now);
    return Container(
      key: const ValueKey('guardian-recent-activity-card'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2DDD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.history_rounded, size: 16, color: Color(0xFF1D3557)),
              SizedBox(width: 6),
              Text(
                '최근 학습한 내용',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1D3557),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (groups.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                '최근 학습 기록이 아직 없어요',
                key: ValueKey('guardian-recent-empty'),
                style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
              ),
            )
          else
            for (final g in groups) ...[
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 4),
                child: Text(
                  g.headerKo,
                  key: ValueKey('guardian-recent-day-${g.dateKey}'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: g.undated
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF334155),
                  ),
                ),
              ),
              for (final item in g.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 38,
                        child: Text(
                          item.at == null
                              ? '-'
                              : GuardianRecentActivityCollector.clockLabel(
                                  item.at!,
                                ),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: subjectColor(item.subject)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.subject.labelKo,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: subjectColor(item.subject),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.titleKo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (item.resultKo.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            item.resultKo,
                            textAlign: TextAlign.right,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
        ],
      ),
    );
  }
}

/// 보낸 숙제 현황 카드.
class GuardianHomeworkStatusCard extends StatelessWidget {
  const GuardianHomeworkStatusCard({
    super.key,
    required this.child,
    required this.records,
    required this.onSend,
  });

  final GuardianChildProfile child;
  final List<GuardianHomeworkRecord> records;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final inProgress =
        records.where((r) => r.status == HomeworkStatus.assigned).length;
    final done =
        records.where((r) => r.status == HomeworkStatus.completed).length;
    return Container(
      key: const ValueKey('guardian-homework-card'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2DDD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.send_rounded, size: 16, color: Color(0xFF1D3557)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${child.name}에게 보낸 숙제',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D3557),
                  ),
                ),
              ),
              FilledButton.icon(
                key: const ValueKey('guardian-send-homework-btn'),
                onPressed: onSend,
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.menu_book_rounded, size: 15),
                label: const Text('숙제 보내기', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '진행 중 $inProgress건 · 완료 $done건',
            key: const ValueKey('guardian-homework-counts'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          if (records.isEmpty)
            const Text(
              '아직 보낸 숙제가 없어요',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            )
          else
            for (final r in records.take(5))
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${r.subject.labelKo} · ${r.titleKo}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      r.status.labelKo,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: r.status == HomeworkStatus.completed
                            ? const Color(0xFF047857)
                            : const Color(0xFFB45309),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

/// 완료한 세부 학습 ID 모음(로컬 자녀는 기기 기록, 원격 자녀는 클라우드 최근 기록).
Set<String> guardianCompletedStageIds({
  required SharedPreferences prefs,
  required GuardianChildProfile child,
  Set<String> remoteCompleted = const {},
}) {
  if (!child.isLocalDevice) return remoteCompleted;
  final done = <String>{...remoteCompleted};
  done.addAll(TrainingScoreRepository(prefs).getAllBestRecords().keys);
  final school = SchoolRecordRepository(prefs).exportAll();
  for (final v in school.values) {
    if (v is Map) done.addAll(v.keys.map((k) => k.toString()));
  }
  return done;
}

/// 순차 진도 숙제 보내기 시트.
Future<bool> showGuardianHomeworkSheet(
  BuildContext context, {
  required GuardianChildProfile child,
  DateTime? now,
  bool teacherMode = false,
  bool previewOnly = false,
}) async {
  final sent = await showDialog<bool>(
    context: context,
    builder: (_) => GuardianHomeworkDialog(
      child: child,
      now: now,
      teacherMode: teacherMode,
      previewOnly: previewOnly,
    ),
  );
  return sent == true;
}

class GuardianHomeworkDialog extends ConsumerStatefulWidget {
  const GuardianHomeworkDialog({
    super.key,
    required this.child,
    this.now,
    this.teacherMode = false,
    this.previewOnly = false,
  });

  final GuardianChildProfile child;
  final DateTime? now;

  /// 개발자 보호자 체험: 숙제 전송을 저장·발송하지 않는다.
  final bool previewOnly;

  /// 선생님 학생관리에서 연 리포트: 안내 문구를 '학생' 기준으로 바꾼다.
  final bool teacherMode;

  @override
  ConsumerState<GuardianHomeworkDialog> createState() =>
      _GuardianHomeworkDialogState();
}

class _GuardianHomeworkDialogState
    extends ConsumerState<GuardianHomeworkDialog> {
  GuardianHomeworkSubjectChoice _subject = GuardianHomeworkSubjectChoice.math;
  int _count = 1;
  MathHomeworkMode _mathMode = MathHomeworkMode.byCenter;
  int _loadGeneration = 0;
  bool _loading = true;
  bool _sending = false;
  List<GuardianRecommendedUnit> _ordered = const [];
  GuardianHomeworkRecommendation? _rec;
  Set<String> _completed = {};
  Set<String> _open = {};
  String? _message;

  @override
  void initState() {
    super.initState();
    _reloadUnits();
  }

  Future<void> _reloadUnits() async {
    final generation = ++_loadGeneration;
    final subject = _subject;
    final mathMode = _mathMode;
    final prefs = ref.read(sharedPreferencesProvider);
    setState(() => _loading = true);
    final child = widget.child;
    final hwRepo = ref.read(guardianHomeworkRepositoryProvider);
    final remoteDone = <String>{};
    final knownUid = child.remoteUid?.trim() ?? '';
    if (!child.isLocalDevice &&
        (knownUid.isNotEmpty || (child.inviteCode ?? '').isNotEmpty)) {
      try {
        final cloud = ref.read(cloudSyncServiceProvider);
        final profile = await (knownUid.isNotEmpty
                ? cloud.fetchUser(knownUid)
                : cloud.fetchByInviteCodeOrEmail(child.inviteCode!))
            .timeout(const Duration(seconds: 8));
        if (profile != null) {
          final p = profile.progress;
          for (final list in [
            p.math.recentLevels,
            p.science.recentLevels,
            p.social.recentLevels,
            p.history.recentLevels,
            p.korean.recentLevels,
            p.koreanVocab.recentLevels,
            p.word.recentLevels,
            p.grammar.recentLevels,
          ]) {
            for (final e in list) {
              remoteDone.add(e.levelId);
            }
          }
        }
      } catch (_) {}
    }
    final completed = child.isLocalDevice
        ? guardianCompletedStageIds(
            prefs: prefs,
            child: child,
          )
        : remoteDone;
    final sent = hwRepo.forChild(child.id);
    final open = {
      for (final h in sent)
        if (h.status == HomeworkStatus.assigned) h.stageId,
    };
    for (final h in sent) {
      if (h.status == HomeworkStatus.completed) completed.add(h.stageId);
    }
    List<GuardianRecommendedUnit> ordered = const [];
    try {
      ordered = await GuardianSequentialHomeworkPlanner.orderedUnits(
        subject: subject,
        grade: child.grade,
        mathMode: mathMode,
      );
    } catch (_) {
      ordered = const [];
    }
    if (!mounted || generation != _loadGeneration) return;
    if (child.isLocalDevice && subject == GuardianHomeworkSubjectChoice.math && mathMode == MathHomeworkMode.byCenter) {
      final store = ElemProgressStore(prefs);
      for (final s in ordered.expand((u) => u.stages)) {
        final tree = ElemHomework.treeOf(s.stageId);
        if (tree != null && tree.stages.isNotEmpty && store.passed(tree.stages.first.id)) {
          completed.add(s.stageId);
        }
      }
    }
    setState(() {
      _ordered = ordered;
      _completed = completed;
      _open = open;
      _loading = false;
      _recompute();
    });
  }

  void _recompute() {
    _rec = GuardianSequentialHomeworkPlanner.recommend(
      subject: _subject,
      ordered: _ordered,
      completedStageIds: _completed,
      openHomeworkStageIds: _open,
      count: _count,
    );
  }

  Future<void> _send() async {
    final rec = _rec;
    final subject = _subject.homeworkSubject;
    if (_sending || _loading || rec == null || rec.units.isEmpty || subject == null) return;
    if (widget.previewOnly) {
      // 저장·발송 없이 닫고, 바깥에서 실제 보호자 화면과 같은 완료 안내를 띄운다.
      Navigator.pop(context, true);
      return;
    }
    if (!widget.child.isLocalDevice) {
      final compatible = await confirmHighHomeworkRecipientVersion(
        context,
        stageIds: rec.units.expand((unit) => unit.stages.map((stage) => stage.stageId)),
      );
      if (!compatible || !mounted) return;
    }
    setState(() {
      _sending = true;
      _message = null;
    });
    final child = widget.child;
    final who = widget.teacherMode ? '학생' : '자녀';
    final now = widget.now ?? DateTime.now();
    final stages = <({String stageId, String titleKo, String unitTitle})>[
      for (final u in rec.units)
        for (final s in u.stages)
          (stageId: s.stageId, titleKo: s.titleKo, unitTitle: u.titleKo),
    ];
    var remoteOk = false;
    String? remoteNote;
    if (!child.isLocalDevice) {
      final code = child.inviteCode?.trim() ?? '';
      final knownUid = child.remoteUid?.trim() ?? '';
      if (knownUid.isEmpty && code.isEmpty) {
        remoteNote = '$who의 아이디코드가 없어 원격으로 보낼 수 없어요.';
      } else {
        try {
          final cloud = ref.read(cloudSyncServiceProvider);
          if (!cloud.isCloudAvailable) {
            remoteNote = knownUid.isNotEmpty
                ? '로그인·온라인 연결 후 $who에게 숙제를 보낼 수 있어요.'
                : '로그인·온라인 연결 후 원격 $who에게 숙제를 보낼 수 있어요.';
          } else {
            final profile = knownUid.isNotEmpty
                ? null
                : await cloud
                    .fetchByInviteCodeOrEmail(code)
                    .timeout(const Duration(seconds: 8));
            if (knownUid.isEmpty && profile == null) {
              remoteNote = '아이디코드($code)에 해당하는 학생 계정을 찾지 못했어요.';
            } else {
              final err = await ref
                  .read(assignmentRepositoryProvider)
                  .assignHomeworkBatch(
                    studentUids: [knownUid.isNotEmpty ? knownUid : profile!.uid],
                    subject: subject,
                    stages: [
                      for (final s in stages)
                        (stageId: s.stageId, titleKo: s.titleKo),
                    ],
                  );
              if (err == null) {
                remoteOk = true;
              } else {
                remoteNote = '원격 $who에게 전달하지 못했어요: $err';
              }
            }
          }
        } catch (_) {
          remoteNote = '오프라인이거나 전송에 실패해 원격 $who에게 숙제를 보내지 못했어요.';
        }
      }
      if (!remoteOk) {
        if (!mounted) return;
        setState(() {
          _sending = false;
          _message = remoteNote;
        });
        return;
      }
    }

    final repo = ref.read(guardianHomeworkRepositoryProvider);
    await repo.addAll([
      for (var i = 0; i < stages.length; i++)
        GuardianHomeworkRecord(
          id: 'ghw-${now.microsecondsSinceEpoch}-$i',
          childId: child.id,
          subject: subject,
          stageId: stages[i].stageId,
          titleKo: stages[i].titleKo,
          unitTitleKo: stages[i].unitTitle,
          status: HomeworkStatus.assigned,
          assignedAt: now,
          deliveredRemotely: !child.isLocalDevice,
        ),
    ]);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final rec = _rec;
    final units = rec?.units ?? const <GuardianRecommendedUnit>[];
    return AlertDialog(
      key: const ValueKey('guardian-homework-dialog'),
      title: Text('${widget.child.name}에게 숙제 보내기'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '과목과 몇 단원을 보낼지만 고르면, ${widget.teacherMode ? '학생' : '자녀'}의 학년과 진도에 맞춰 다음 단원을 순서대로 골라 드려요.',
                style: TextStyle(fontSize: 12, color: Color(0xFF475569)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final s in GuardianHomeworkSubjectChoice.values)
                    ChoiceChip(
                      key: ValueKey('guardian-hw-subject-${s.name}'),
                      label: Text(
                        s.homeworkSubject == null
                            ? '${s.labelKo} (준비 중)'
                            : s.labelKo,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      selected: s == _subject,
                      visualDensity: VisualDensity.compact,
                      onSelected: _sending ? null : (_) {
                        setState(() => _subject = s);
                        _reloadUnits();
                      },
                    ),
                ],
              ),
              if (_subject == GuardianHomeworkSubjectChoice.math) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final mode in const [MathHomeworkMode.byCenter, MathHomeworkMode.byGrade, MathHomeworkMode.byConcept])
                      ChoiceChip(
                        key: ValueKey('guardian-hw-math-mode-${mode.name}'),
                        label: Text(mode.labelKo),
                        selected: mode == _mathMode,
                        visualDensity: VisualDensity.compact,
                        onSelected: _sending ? null : (_) {
                          setState(() => _mathMode = mode);
                          _reloadUnits();
                        },
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('보낼 단원 수', style: TextStyle(fontSize: 12)),
                  for (final n in GuardianSequentialHomeworkPlanner.countOptions)
                    ChoiceChip(
                      key: ValueKey('guardian-hw-count-$n'),
                      label: Text('$n단원', style: const TextStyle(fontSize: 11.5)),
                      selected: n == _count,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() {
                        _count = n;
                        _recompute();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (rec != null && units.isEmpty)
                Text(
                  rec.messageKo ?? '보낼 단원이 없어요.',
                  key: const ValueKey('guardian-hw-empty'),
                  style: const TextStyle(fontSize: 12.5),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '다음 ${units.length}개 단원 미리보기',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    for (var i = 0; i < units.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${i + 1}. ${units[i].titleKo} (학습 ${units[i].stages.length}개)',
                          key: ValueKey('guardian-hw-preview-$i'),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              if (_message != null) ...[
                const SizedBox(height: 8),
                Text(
                  _message!,
                  key: const ValueKey('guardian-hw-message'),
                  style: const TextStyle(fontSize: 12, color: Color(0xFFB91C1C)),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.pop(context, false),
          child: const Text('취소'),
        ),
        FilledButton(
          key: const ValueKey('guardian-hw-send-btn'),
          onPressed: _sending || _loading || units.isEmpty ? null : _send,
          child: Text(units.isEmpty
              ? '숙제 보내기'
              : '${units.length}개 단원 숙제 보내기'),
        ),
      ],
    );
  }
}
