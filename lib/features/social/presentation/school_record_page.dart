import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/integration/revised_science_3f.dart';
import 'package:morpheusmath/features/social/integration/revised_social_3f.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/purchase_recorder.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_teacher_summary.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/presentation/teacher_student_insight_panel.dart';
import 'package:morpheusmath/features/social/domain/homework_send_cost.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_screen.dart';

class SchoolRecordPage extends ConsumerStatefulWidget {
  const SchoolRecordPage({
    super.key,
    required this.friend,
    required this.onAssign,
    required this.onChangeRelation,
    this.displayNameOverride,
    this.analysisStudents,
  });
  final FriendLink friend;
  final Future<void> Function(FriendLink) onAssign;
  final Future<void> Function(FriendLink) onChangeRelation;
  final String? displayNameOverride;

  /// 선생님 담당 학생 목록(리포트에서 학생 전환용). 없으면 이 학생만 보여 준다.
  final List<FriendLink>? analysisStudents;
  @override
  ConsumerState<SchoolRecordPage> createState() => _SchoolRecordPageState();
}

class _ResendDeadlineDialog extends StatefulWidget {
  const _ResendDeadlineDialog({required this.initialDeadline});

  final DateTime initialDeadline;

  @override
  State<_ResendDeadlineDialog> createState() => _ResendDeadlineDialogState();
}

class _ResendDeadlineDialogState extends State<_ResendDeadlineDialog> {
  late DateTime _deadline;

  @override
  void initState() {
    super.initState();
    _deadline = widget.initialDeadline;
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      initialDate: _deadline,
      helpText: '새 제출기한을 선택하세요',
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
      helpText: '마감 시간을 선택하세요',
    );
    if (!mounted || time == null) return;
    setState(() {
      _deadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  String _label(DateTime value) =>
      '${value.year}.${value.month.toString().padLeft(2, '0')}.${value.day.toString().padLeft(2, '0')} '
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('숙제 재전송'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('제출기한만 새로 정한 뒤 같은 숙제를 다시 보냅니다.'),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _pickDeadline,
            icon: const Icon(Icons.event),
            label: Text('제출기한: ${_label(_deadline)}'),
          ),
          const SizedBox(height: 6),
          const Text('기본값은 2일 뒤 자정입니다.', style: TextStyle(fontSize: 12)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _deadline),
          child: const Text('전송'),
        ),
      ],
    );
  }
}

class _SchoolRecordPageState extends ConsumerState<SchoolRecordPage> {
  late final Stream<CloudUserProfile?> _profile;
  late final Stream<List<FriendLink>> _links;
  late final Stream<List<HomeworkAssignment>> _homework;
  bool _busy = false;
  final Map<String, String> _titles = {
    for (final level in allSkillLevels) level.id: level.titleKo,
    for (final level in grammarBasicUnit1Levels) level.id: level.titleKo,
    for (final level in PhysicsForest.allLevels) level.id: level.titleKo,
    for (final level in HistoryForest.allLevels) level.id: level.titleKo,
    for (final level in KoreanGrammarForest.allLevels) level.id: level.titleKo,
  };

  Future<void> _loadWordTitles() async {
    try {
      final themes = await wordRepository.loadThemes();
      if (mounted) {
        setState(() {
          for (final theme in themes) {
            _titles[theme.id] = theme.nameKo;
          }
        });
      }
    } catch (_) {
      /* Existing identifiers remain available offline. */
    }
  }

  @override
  void initState() {
    super.initState();
    _loadWordTitles();
    final friends = ref.read(friendRepositoryProvider);
    _profile = friends.watchProfile(widget.friend.uid);
    _links = friends.watchFriends();
    _homework = ref
        .read(assignmentRepositoryProvider)
        .watchStudentHomework(widget.friend.uid);
  }

  Future<void> _openAnalysisReport(
    FriendLink friend,
    String name,
    CloudUserProfile? profile,
  ) async {
    var roster = widget.analysisStudents ?? const <FriendLink>[];
    if (roster.isEmpty) {
      try {
        roster = await ref.read(friendRepositoryProvider).listMyStudents();
      } catch (_) {
        roster = const <FriendLink>[];
      }
    }
    if (!roster.any((s) => s.uid == friend.uid)) {
      roster = [friend, ...roster];
    }
    final students = [
      for (final s in roster)
        TeacherReportStudent(
          uid: s.uid,
          name: s.uid == friend.uid ? name : s.displayName,
          inviteCode: s.inviteCode.isNotEmpty
              ? s.inviteCode
              : (s.uid == friend.uid ? profile?.inviteCode ?? '' : ''),
          progress: s.uid == friend.uid ? (profile?.progress ?? s.progress) : s.progress,
          grade: TeacherReportStudent.gradeFromId(
            (s.uid == friend.uid ? (profile?.progress ?? s.progress) : s.progress)
                .entranceExam
                ?.gradeId,
          ),
        ),
    ];
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GuardianReportScreen.teacher(
          students: students,
          initialStudentUid: friend.uid,
        ),
      ),
    );
  }

  Future<void> _cancel(HomeworkAssignment task) async {
    setState(() => _busy = true);
    try {
      final error = await ref
          .read(assignmentRepositoryProvider)
          .cancel(task.id);
      if (mounted && error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('숙제 취소에 실패했습니다. 다시 시도해 주세요.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend(HomeworkAssignment task) async {
    final deadline = await showDialog<DateTime>(
      context: context,
      builder: (_) =>
          _ResendDeadlineDialog(initialDeadline: defaultHomeworkDeadline()),
    );
    if (deadline == null || !mounted) return;
    final email =
        ref.read(googleAccountProvider)?.email ??
        ref.read(googleAuthServiceProvider).currentAccount?.email;
    final teacherPaid = TeacherEntitlement.homeworkSendSkipsStars(
      email,
      ref.read(sharedPreferencesProvider),
    );
    final wallet = ref.read(gamificationRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final spent = await HomeworkStarCharge.spend(
      wallet: wallet,
      teacherPaid: teacherPaid,
      studentCount: 1,
    );
    if (!mounted) {
      if (spent > 0) await HomeworkStarCharge.refund(wallet, spent);
      return;
    }
    if (spent < 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('노란별이 모자랍니다. 1개가 필요한데 지금 ${wallet.yellowStars}개 있습니다.'),
        ),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final error = await ref
          .read(assignmentRepositoryProvider)
          .resendHomework(task, deadlineAt: deadline);
      if (error != null) {
        await HomeworkStarCharge.refund(wallet, spent);
      } else {
        await PurchaseRecorder(
          ref.read(sharedPreferencesProvider),
        ).recordHomeworkSend(studentCount: 1, starsCharged: spent);
        ref.read(cloudSyncServiceProvider).flushPushNow(reason: 'homework');
      }
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(error ?? '숙제를 다시 보냈습니다.')),
        );
      }
    } catch (_) {
      await HomeworkStarCharge.refund(wallet, spent);
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('숙제 재전송에 실패했습니다. 다시 시도해 주세요.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.read(cloudSyncServiceProvider).currentUid ?? '';
    return Theme(
      data: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF214D46)),
        scaffoldBackgroundColor: const Color(0xFFF4F0E6),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('학생관리 · 생활기록부'),
          // 밝은 종이색 배경에서 전역 다크 테마의 흰 글씨·아이콘이 묻히지 않게 한다.
          backgroundColor: const Color(0xFFF4F0E6),
          foregroundColor: const Color(0xFF214D46),
          iconTheme: const IconThemeData(color: Color(0xFF214D46)),
          titleTextStyle: const TextStyle(
            color: Color(0xFF214D46),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        body: StreamBuilder<List<FriendLink>>(
          stream: _links,
          builder: (context, links) {
            if (links.hasError) {
              return const Center(
                child: Text('관계 정보를 확인하지 못했습니다. 뒤로 가서 다시 열어 주세요.'),
              );
            }
            final matches = links.data
                ?.where((f) => f.uid == widget.friend.uid)
                .toList();
            if (matches != null && matches.isEmpty) {
              return const Center(child: Text('현재 연결된 상대가 아닙니다.'));
            }
            final friend = matches?.first ?? widget.friend;
            final isTeacher = links.hasData && friend.isMyStudent(uid);
            return StreamBuilder<CloudUserProfile?>(
              stream: _profile,
              builder: (context, profile) {
                if (profile.hasError) {
                  return const Center(
                    child: Text('학습 기록을 불러오지 못했습니다. 연결 상태를 확인해 주세요.'),
                  );
                }
                final progress = profile.data?.progress ?? friend.progress;
                final name =
                    widget.displayNameOverride?.trim().isNotEmpty == true
                    ? widget.displayNameOverride!.trim()
                    : profile.data?.displayName ?? friend.displayName;
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: const Color(0xFF214D46),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MORPHE SCHOOL · 학습 생활기록부',
                            style: TextStyle(
                              color: Color(0xFFD8E5C7),
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            friend.relationLabelFor(uid) +
                                (friend.inviteCode.isEmpty
                                    ? ''
                                    : ' · 아이디코드 ${friend.inviteCode}'),
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              if (isTeacher)
                                FilledButton.tonalIcon(
                                  onPressed: _busy
                                      ? null
                                      : () => widget.onAssign(friend),
                                  icon: const Icon(Icons.assignment_add),
                                  label: const Text('숙제 전송'),
                                ),
                              if (isTeacher)
                                FilledButton.icon(
                                  key: const ValueKey(
                                    'teacher-open-analysis-report',
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF214D46),
                                  ),
                                  onPressed: _busy
                                      ? null
                                      : () => _openAnalysisReport(
                                            friend,
                                            name,
                                            profile.data,
                                          ),
                                  icon: const Icon(Icons.insights_rounded),
                                  label: const Text('진도·상태분석 리포트'),
                                ),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: _busy || !links.hasData
                                    ? null
                                    : () => widget.onChangeRelation(friend),
                                child: const Text('관계 변경 신청'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _paper(
                      '01  학습 개요',
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '누적 XP ${progress.totalXp}  ·  연속 학습 ${progress.streak}일',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            progress.updatedAt == null
                                ? '아직 동기화된 기록이 없습니다.'
                                : '마지막 동기화  ${_date(progress.updatedAt!)}',
                          ),
                          const Text(
                            '학생 앱에서 동기화된 단원별 최고 기록입니다. 점수 없는 과목은 기록 없음으로 표시합니다.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _entranceExamPaper(
                      progress.entranceExam,
                      memoryOrbCount: progress.memoryOrbCount,
                    ),
                    const SizedBox(height: 16),
                    _paper(
                      '02  과목별 학습 기록',
                      Column(
                        children: [
                          for (final entry in progress.subjects.entries)
                            ExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              title: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                entry.value.levelsCompleted == 0
                                    ? '동기화된 학습 기록 없음'
                                    : '학습 ${entry.value.levelsCompleted}단원 · 최고 기록 평균 ${entry.value.bestAvgScore}점',
                              ),
                              children: [
                                for (final record in entry.value.recentLevels)
                                  ListTile(
                                    dense: true,
                                    title: Text(
                                      _titles[record.levelId] ??
                                          RevisedScience3F.titleFor(
                                            record.levelId,
                                          ) ??
                                          RevisedSocial3F.titleFor(
                                            record.levelId,
                                          ) ??
                                          record.levelId,
                                    ),
                                    subtitle: record.at == null
                                        ? null
                                        : Text(_date(record.at!)),
                                    trailing: Text(
                                      record.score == null
                                          ? '점수 없음'
                                          : '${record.score}점${record.grade == null ? '' : ' · ${record.grade}'}',
                                    ),
                                  ),
                                if (entry.value.levelsCompleted >
                                    entry.value.recentLevels.length)
                                  const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text(
                                      '최고 점수 순으로 최대 50개 단원을 표시합니다.',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    TeacherStudentInsightPanel(
                      studentUid: friend.uid,
                      progress: progress,
                      canAssign: isTeacher,
                    ),
                    if (isTeacher) ...[
                      const SizedBox(height: 16),
                      StreamBuilder<List<HomeworkAssignment>>(
                        stream: _homework,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return _paper(
                              '03  숙제 기록',
                              const Text('숙제를 불러오지 못했습니다. 다시 열어 주세요.'),
                            );
                          }
                          if (!snapshot.hasData) {
                            return _paper(
                              '03  숙제 기록',
                              const LinearProgressIndicator(),
                            );
                          }
                          final tasks = snapshot.data!;
                          final completed = tasks
                              .where(
                                (task) =>
                                    task.status == HomeworkStatus.completed,
                              )
                              .length;
                          final failed = tasks
                              .where(
                                (task) =>
                                    task.status == HomeworkStatus.missing ||
                                    (task.status == HomeworkStatus.completed &&
                                        task.minScore != null &&
                                        task.completedScore != null &&
                                        task.completedScore! < task.minScore!),
                              )
                              .length;
                          final stats = Text(
                            '총 ${tasks.length} · 완료 $completed · 실패 $failed',
                            style: const TextStyle(
                              color: Color(0xFF214D46),
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          );
                          final body = tasks.isEmpty
                              ? const Text(
                                  '아직 보낸 숙제가 없습니다. 위의 숙제 전송에서 학생·과목·단원·제출기한을 설정하세요.',
                                )
                              : Column(
                                  children: [
                                    for (final task in tasks)
                                      ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(task.titleKo),
                                        subtitle: Text(
                                          '${task.subject.labelKo} · ${task.status.labelKo}'
                                          '${task.assignedAt == null ? '' : '\n${_date(task.assignedAt!)}'}'
                                          '${task.deadlineAt == null ? '' : '\n제출기한 ${_date(task.deadlineAt!)}'}'
                                          '${task.completedScore == null ? '' : ' · ${task.completedScore}점'}',
                                        ),
                                        trailing: Wrap(
                                          spacing: 4,
                                          children: [
                                            if (task.status ==
                                                    HomeworkStatus.completed &&
                                                task.minScore != null &&
                                                task.completedScore != null &&
                                                task.completedScore! <
                                                    task.minScore!)
                                              TextButton(
                                                onPressed: _busy
                                                    ? null
                                                    : () => _resend(task),
                                                child: const Text('숙제 재전송'),
                                              ),
                                            if (task.status ==
                                                HomeworkStatus.assigned)
                                              TextButton(
                                                onPressed: _busy
                                                    ? null
                                                    : () => _cancel(task),
                                                child: const Text('취소'),
                                              ),
                                          ],
                                        ),
                                      ),
                                  ],
                                );
                          return _paper('03  숙제 기록', body, trailing: stats);
                        },
                      ),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _entranceExamPaper(
    EntranceExamTeacherSummary? summary, {
    int memoryOrbCount = 0,
  }) {
    final rows = summary?.subjects ?? const <EntranceExamTeacherSubject>[];
    return _paper(
      '입학시험',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            summary?.gradeLabel == null
                ? '원서 학년이 아직 동기화되지 않았습니다.'
                : '원서 학년  ${summary!.gradeLabel}',
          ),
          if (memoryOrbCount > 0) ...[
            const SizedBox(height: 4),
            Text('기억의 구슬  $memoryOrbCount개'),
          ],
          const SizedBox(height: 8),
          if (rows.isEmpty)
            const Text('아직 동기화된 입학 진단이 없습니다.')
          else
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.labelKo,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      row.completed
                          ? '${row.score}점 · ${row.verdictLabel ?? ''}'
                                '${row.completedAt == null ? '' : ' · ${_date(row.completedAt!)}'}'
                          : '진단 전',
                    ),
                    if (row.completed && row.weakAreas.isNotEmpty)
                      Text(
                        '약한 영역  ${row.weakAreas.join(', ')}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    if (row.completed && row.startStepLabel != null)
                      Text(
                        '시작 단계  ${row.startStepLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _paper(String title, Widget child, {Widget? trailing}) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFD6D0C2)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF214D46),
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              Flexible(child: trailing),
            ],
          ],
        ),
        const Divider(height: 28),
        Material(type: MaterialType.transparency, child: child),
      ],
    ),
  );
  String _date(DateTime d) =>
      '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
