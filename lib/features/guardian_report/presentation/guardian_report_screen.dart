import 'package:flutter/material.dart';
import 'guardian_report_dialog_theme.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_children_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_pin_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_report_service.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_extras.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_recent_homework_panel.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_homework_repository.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_pin_gate.dart';
import 'package:morpheusmath/features/guardian_report/presentation/wrong_check_screen.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_score_policy.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_quadrant_chart.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/learning_status/presentation/learning_status_radar_chart.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_developer_preview_sample.dart';
import 'package:morpheusmath/features/guardian_report/presentation/developer_guardian_preview.dart';

/// 선생님 학생관리에서 분석 리포트로 넘기는 담당 학생 한 명.
class TeacherReportStudent {
  const TeacherReportStudent({
    required this.uid,
    required this.name,
    this.inviteCode = '',
    this.progress,
    this.grade,
  });

  /// 학생관리 목록의 학생 연결([FriendLink])로부터 만든다.
  factory TeacherReportStudent.fromFriend(FriendLink friend, {String? name}) {
    final shown = name?.trim();
    return TeacherReportStudent(
      uid: friend.uid,
      name: shown != null && shown.isNotEmpty ? shown : friend.displayName,
      inviteCode: friend.inviteCode,
      progress: friend.progress,
      grade: gradeFromId(friend.progress.entranceExam?.gradeId),
    );
  }

  final String uid;
  final String name;
  final String inviteCode;

  /// 학생관리 목록에 이미 동기화된 진도 요약(클라우드 조회 실패 시 대신 사용).
  final ProgressSummary? progress;

  /// 입학시험 기록 등으로 확인된 학년. 모르면 null.
  final LearnerGradeChoice? grade;

  static LearnerGradeChoice? gradeFromId(String? gradeId) {
    final g = LearnerGradeChoice.tryParse(gradeId);
    return g == null || g == LearnerGradeChoice.none ? null : g;
  }

  GuardianChildProfile toProfile({DateTime? now}) => GuardianChildProfile(
        id: 'teacher-$uid',
        name: name,
        // 학년을 모르면 순차 추천 기본값으로 중1을 쓴다(칩에는 '학년 미확인').
        grade: grade ?? LearnerGradeChoice.m1,
        inviteCode: inviteCode.isEmpty ? null : inviteCode,
        createdAt: now ?? DateTime.now(),
        remoteUid: uid,
      );
}

/// 보호자 학습 분석 리포트 + 최대 3명 다자녀 성적표 화면(/guardian-report).
///
/// [teacherStudents]를 주면 선생님 학생관리 열람 모드로 동작한다.
/// 보호자 PIN·자녀 슬롯(자녀 추가·해금)을 쓰지 않고, 담당 학생을 전환하며
/// 보호자와 같은 3탭 분석(성적·도형 / 진단·습관 / 최근학습·숙제)을 보여 준다.
class GuardianReportScreen extends ConsumerStatefulWidget {
  const GuardianReportScreen({
    super.key,
    this.clock,
    this.bypassPinForTest = false,
    this.teacherStudents,
    this.initialTeacherStudentUid,
    this.developerPreview = false,
  });

  /// 선생님 열람 모드 진입: 담당 학생 목록과 처음 보여 줄 학생.
  const GuardianReportScreen.teacher({
    super.key,
    required List<TeacherReportStudent> students,
    String? initialStudentUid,
    this.clock,
  })  : bypassPinForTest = false,
        teacherStudents = students,
        initialTeacherStudentUid = initialStudentUid,
        developerPreview = false;

  /// 개발자 보호자 체험 모드.
  ///
  /// 보호자 PIN을 묻지 않고, 체험용 샘플 자녀(메모리 전용)와 이미 등록된 자녀를
  /// 함께 보여 준다. 자녀 자동 생성·추가·수정·삭제, PIN 변경, 숙제 전송처럼
  /// 저장되는 동작은 하지 않으며, 개발자 계정이 아니면 내용을 보여 주지 않는다.
  const GuardianReportScreen.developerPreview({
    super.key,
    this.clock,
  })  : bypassPinForTest = false,
        teacherStudents = null,
        initialTeacherStudentUid = null,
        developerPreview = true;

  final DateTime? clock;
  final bool bypassPinForTest;
  final List<TeacherReportStudent>? teacherStudents;
  final String? initialTeacherStudentUid;

  /// 개발자 보호자 체험 모드 여부.
  final bool developerPreview;

  @override
  ConsumerState<GuardianReportScreen> createState() =>
      _GuardianReportScreenState();
}

class _GuardianReportScreenState extends ConsumerState<GuardianReportScreen> {
  bool _unlocked = false;
  bool _loading = true;
  bool _showPreviousYear = false;
  List<GuardianChildProfile> _children = const [];
  String? _selectedChildId;
  GuardianChildReport? _report;
  StatusSubject _selectedSubject = StatusSubject.math;

  /// 핸드폰(좁은 세로) 화면의 탭: 0 성적·도형, 1 진단·습관, 2 최근학습·숙제.
  int _phoneTab = 0;
  List<GuardianHomeworkRecord> _homework = const [];

  /// 선생님 담당 학생 중 학년을 확인하지 못한 학생 id.
  final Set<String> _gradeUnknownIds = <String>{};

  DateTime get _now => widget.clock ?? DateTime.now();

  bool get _teacherMode => widget.teacherStudents != null;

  bool get _previewMode => widget.developerPreview;

  /// 자녀 목록을 바꾸지 않는 열람 모드(선생님·개발자 체험).
  bool get _readOnlyChildren => _teacherMode || _previewMode;

  bool get _previewAllowed =>
      !_previewMode ||
      AdminConfig.isAdminFromPrefs(ref.read(sharedPreferencesProvider));

  @override
  void initState() {
    super.initState();
    // 선생님 모드는 로그인한 선생님 본인 화면이라 보호자 PIN을 묻지 않는다.
    _unlocked = widget.bypassPinForTest || _teacherMode || _previewMode;
    if (_unlocked) {
      _loadChildrenAndReport();
    }
  }

  Future<void> _loadChildrenAndReport({String? selectChildId}) async {
    if (_teacherMode) {
      await _loadTeacherStudentsAndReport(selectChildId: selectChildId);
      return;
    }
    if (_previewMode) {
      await _loadPreviewChildrenAndReport(selectChildId: selectChildId);
      return;
    }
    setState(() => _loading = true);
    final childRepo = ref.read(guardianChildrenRepositoryProvider);
    final list = await childRepo.ensureDefaultLocalChild(now: _now);
    final targetId = selectChildId ??
        (_selectedChildId != null && list.any((c) => c.id == _selectedChildId)
            ? _selectedChildId
            : list.first.id);
    final activeChild = list.firstWhere((c) => c.id == targetId);

    CloudSyncService? cloud;
    try {
      cloud = ref.read(cloudSyncServiceProvider);
    } catch (_) {
      cloud = null;
    }

    final report = await ref
        .read(guardianReportServiceProvider)
        .loadReportForChild(activeChild, now: _now, cloudSync: cloud);

    final homework = ref
        .read(guardianHomeworkRepositoryProvider)
        .forChild(activeChild.id);

    if (!mounted) return;
    setState(() {
      _children = list;
      _homework = homework;
      _selectedChildId = activeChild.id;
      _report = report;
      _showPreviousYear = false;
      _loading = false;
    });
  }

  Future<void> _loadTeacherStudentsAndReport({String? selectChildId}) async {
    setState(() => _loading = true);
    final students = widget.teacherStudents ?? const <TeacherReportStudent>[];
    final list = [for (final s in students) s.toProfile(now: _now)];
    if (list.isEmpty) {
      if (!mounted) return;
      setState(() {
        _children = const [];
        _report = null;
        _loading = false;
      });
      return;
    }
    final initialUid = widget.initialTeacherStudentUid;
    final preferred = selectChildId ??
        _selectedChildId ??
        (initialUid == null ? null : 'teacher-$initialUid');
    final activeChild = preferred != null && list.any((c) => c.id == preferred)
        ? list.firstWhere((c) => c.id == preferred)
        : list.first;
    final student = students.firstWhere(
      (s) => 'teacher-${s.uid}' == activeChild.id,
      orElse: () => students.first,
    );

    CloudSyncService? cloud;
    try {
      cloud = ref.read(cloudSyncServiceProvider);
    } catch (_) {
      cloud = null;
    }
    final service = ref.read(guardianReportServiceProvider);
    var report = await service.loadReportForChild(
      activeChild,
      now: _now,
      cloudSync: cloud,
    );
    final fallback = student.progress;
    final remoteMsg = report.remoteStatusMessageKo ?? '';
    final remoteFailed =
        remoteMsg.isNotEmpty && !remoteMsg.startsWith('원격 연동됨');
    if (fallback != null && (remoteFailed || !report.hasAnyLearningData)) {
      final fromList = service.buildRemoteReportFromProgress(
        activeChild,
        fallback,
        clock: _now,
        displayName: student.name,
      );
      if (fromList.hasAnyLearningData || remoteFailed) {
        report = fromList;
      }
    }

    final homework =
        ref.read(guardianHomeworkRepositoryProvider).forChild(activeChild.id);

    if (!mounted) return;
    setState(() {
      _children = list;
      _homework = homework;
      _selectedChildId = activeChild.id;
      _report = report;
      _showPreviousYear = false;
      _loading = false;
      _gradeUnknownIds
        ..clear()
        ..addAll([
          for (final s in students)
            if (s.grade == null) 'teacher-${s.uid}',
        ]);
    });
  }

  /// 개발자 체험: 샘플 자녀 + 이미 등록된 자녀(읽기만, 자동 생성 없음).
  Future<void> _loadPreviewChildrenAndReport({String? selectChildId}) async {
    setState(() => _loading = true);
    final registered = ref.read(guardianChildrenRepositoryProvider).loadAll();
    final list = <GuardianChildProfile>[
      ...developerGuardianSampleChildren(now: _now),
      ...registered,
    ];
    final preferred = selectChildId ?? _selectedChildId;
    final activeChild = preferred != null && list.any((c) => c.id == preferred)
        ? list.firstWhere((c) => c.id == preferred)
        : list.first;

    GuardianChildReport report;
    var homework = const <GuardianHomeworkRecord>[];
    final sample = developerGuardianSampleReport(activeChild, now: _now);
    if (sample != null) {
      report = sample;
    } else {
      CloudSyncService? cloud;
      try {
        cloud = ref.read(cloudSyncServiceProvider);
      } catch (_) {
        cloud = null;
      }
      report = await ref
          .read(guardianReportServiceProvider)
          .loadReportForChild(activeChild, now: _now, cloudSync: cloud);
      homework = ref
          .read(guardianHomeworkRepositoryProvider)
          .forChild(activeChild.id);
    }

    if (!mounted) return;
    setState(() {
      _children = list;
      _homework = homework;
      _selectedChildId = activeChild.id;
      _report = report;
      _showPreviousYear = false;
      _loading = false;
    });
  }

  Widget _buildTeacherEmpty() {
    return const Center(
      key: ValueKey('teacher-report-empty'),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          '등록된 담당 학생이 없어요.\n학생관리에서 학생을 연결하면 진도·상태분석 리포트를 볼 수 있어요.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF1D3557),
            fontWeight: FontWeight.w700,
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Future<void> _onAddChildPressed() async {
    final childRepo = ref.read(guardianChildrenRepositoryProvider);
    if (!childRepo.canAddMore) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('자녀는 최대 3명까지 등록할 수 있어요 (3/3).')),
      );
      return;
    }
    if (!childRepo.hasFreeUnlockedSlot) {
      await _openUnlockSlotDialog();
      return;
    }
    await _openAddOrEditChildDialog();
  }

  /// 잠긴 다음 슬롯을 만능별로 영구 해금하는 확인 다이얼로그.
  Future<void> _openUnlockSlotDialog() async {
    final childRepo = ref.read(guardianChildrenRepositoryProvider);
    final nextSlot = childRepo.nextLockedSlotIndex;
    final cost = childRepo.nextUnlockCost;
    if (nextSlot == null || cost == null) return;
    final balance = childRepo.universalStarBalance();

    final confirmed = await showGuardianReportDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        key: const ValueKey('guardian-unlock-slot-dialog'),
        title: Text('$nextSlot번째 자녀 슬롯 해금'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$nextSlot번째 자녀 슬롯을 만능별 $cost개로 영구 해금할까요?',
              key: const ValueKey('guardian-unlock-slot-message'),
            ),
            const SizedBox(height: 8),
            Text(
              '현재 보유 만능별: $balance개',
              key: const ValueKey('guardian-unlock-slot-balance'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              '한 번 해금하면 자녀를 삭제했다가 다시 추가해도 다시 결제하지 않아요.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          FilledButton(
            key: const ValueKey('guardian-unlock-slot-confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('만능별 $cost개로 해금'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final result = await childRepo.unlockNextSlot(
      ref.read(gamificationRepositoryProvider),
    );
    if (!mounted) return;
    switch (result) {
      case GuardianSlotUnlockResult.unlocked:
      case GuardianSlotUnlockResult.alreadyUnlocked:
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$nextSlot번째 자녀 슬롯을 영구 해금했어요.')),
        );
        await _openAddOrEditChildDialog();
      case GuardianSlotUnlockResult.insufficientStars:
        await _showInsufficientStarsDialog(cost);
      case GuardianSlotUnlockResult.maxReached:
        break;
    }
  }

  Future<void> _showInsufficientStarsDialog(int cost) async {
    final balance =
        ref.read(guardianChildrenRepositoryProvider).universalStarBalance();
    final goShop = await showGuardianReportDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        key: const ValueKey('guardian-insufficient-stars-dialog'),
        title: const Text('만능별이 부족해요'),
        content: Text(
          '현재 보유 만능별 $balance개 / 필요 만능별 $cost개\n'
          '만능별이 부족해 슬롯을 해금하지 않았고, 보유 만능별은 차감되지 않았어요.\n'
          '학습으로 만능별을 모으거나 매점에서 충전할 수 있어요.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('닫기'),
          ),
          FilledButton(
            key: const ValueKey('guardian-go-shop-btn'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('매점으로 이동'),
          ),
        ],
      ),
    );
    if (goShop != true || !mounted) return;
    try {
      context.push(AppRoutes.shop);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('로비의 매점에서 만능별을 충전할 수 있어요.')),
      );
    }
  }

  Future<void> _openAddOrEditChildDialog({GuardianChildProfile? editing}) async {
    final childRepo = ref.read(guardianChildrenRepositoryProvider);
    if (editing == null && !childRepo.canAddMore) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('자녀는 최대 3명까지 등록할 수 있어요 (3/3).')),
      );
      return;
    }
    if (editing == null && !childRepo.hasFreeUnlockedSlot) {
      await _openUnlockSlotDialog();
      return;
    }

    final nameCtrl = TextEditingController(text: editing?.name ?? '');
    final codeCtrl = TextEditingController(text: editing?.inviteCode ?? '');
    final memoCtrl = TextEditingController(text: editing?.memo ?? '');
    var grade = editing?.grade ?? LearnerGradeChoice.m1;
    // 추가 자녀는 항상 아이디코드로 연동한다. 현재 기기 연동은 1번(기기) 자녀 수정에서만.
    final allowLocal = editing?.isLocalDevice ?? false;
    var isLocal = allowLocal;
    final codeRequired = !allowLocal;
    var lookingUp = false;
    String? codeError;
    String? lookupMessage;

    Future<void> lookup(StateSetter setLocal) async {
      final code = codeCtrl.text.trim();
      if (code.isEmpty) {
        setLocal(() => codeError = '자녀의 모페스쿨 아이디코드를 입력해 주세요.');
        return;
      }
      setLocal(() {
        lookingUp = true;
        lookupMessage = null;
        codeError = null;
      });
      CloudSyncService? cloud;
      try {
        cloud = ref.read(cloudSyncServiceProvider);
      } catch (_) {
        cloud = null;
      }
      if (cloud == null) {
        setLocal(() {
          lookingUp = false;
          lookupMessage = '지금은 조회할 수 없어요. 아이디코드 등록은 그대로 진행할 수 있어요.';
        });
        return;
      }
      try {
        final profile = await cloud
            .fetchByInviteCodeOrEmail(code)
            .timeout(const Duration(seconds: 8));
        if (profile == null) {
          setLocal(() {
            lookingUp = false;
            lookupMessage =
                '해당 아이디코드의 학생을 찾지 못했어요. 코드를 다시 확인하거나, 코드만으로 등록할 수 있어요.';
          });
          return;
        }
        final remoteName = profile.displayName.trim();
        setLocal(() {
          lookingUp = false;
          if (remoteName.isNotEmpty && nameCtrl.text.trim().isEmpty) {
            nameCtrl.text = remoteName;
            lookupMessage = '원격에서 찾은 이름 "$remoteName"을(를) 넣었어요. 별칭으로 바꿀 수 있어요.';
          } else if (remoteName.isNotEmpty) {
            lookupMessage = '원격 이름: $remoteName (별칭을 그대로 써도 돼요)';
          } else {
            lookupMessage = '학생을 찾았어요. 이름 또는 별칭을 입력해 주세요.';
          }
        });
      } catch (_) {
        setLocal(() {
          lookingUp = false;
          lookupMessage =
              '오프라인이거나 조회에 실패했어요. 아이디코드 등록은 그대로 진행할 수 있어요.';
        });
      }
    }

    final saved = await showGuardianReportDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(editing == null ? '자녀 추가' : '자녀 정보 수정'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 340,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!isLocal) ...[
                    TextField(
                      key: const ValueKey('child-code-input'),
                      controller: codeCtrl,
                      decoration: InputDecoration(
                        labelText: codeRequired
                            ? '자녀의 모페스쿨 아이디코드 (필수)'
                            : '모페스쿨 아이디코드 (선택)',
                        hintText: '예: 자녀 계정의 아이디코드',
                        errorText: codeError,
                      ),
                      onChanged: (_) {
                        if (codeError != null) setLocal(() => codeError = null);
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        key: const ValueKey('child-code-lookup-btn'),
                        onPressed: lookingUp ? null : () => lookup(setLocal),
                        icon: lookingUp
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.search_rounded, size: 16),
                        label: const Text('아이디코드 조회'),
                      ),
                    ),
                    if (lookupMessage != null)
                      Text(
                        lookupMessage!,
                        key: const ValueKey('child-code-lookup-message'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF475569),
                        ),
                      ),
                    const SizedBox(height: 6),
                  ],
                  TextField(
                    key: const ValueKey('child-name-input'),
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: '이름 또는 별칭',
                      hintText: '예: 민수',
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '학년 선택',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final g in KoreanAcademicYear.schoolOrder)
                        ChoiceChip(
                          label: Text(g.labelKo, style: const TextStyle(fontSize: 11.5)),
                          selected: g == grade,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => setLocal(() => grade = g),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (allowLocal)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text('현재 기기 학습 기록 연동', style: TextStyle(fontSize: 13)),
                      value: isLocal,
                      onChanged: (v) => setLocal(() => isLocal = v),
                    ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: memoCtrl,
                    decoration: const InputDecoration(
                      labelText: '보호자 메모 (선택)',
                      hintText: '예: 수학 도형 집중 관리',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('취소'),
            ),
            FilledButton(
              key: const ValueKey('child-save-btn'),
              onPressed: () async {
                final code = codeCtrl.text.trim();
                if (!isLocal && codeRequired && code.isEmpty) {
                  setLocal(() => codeError = '자녀의 모페스쿨 아이디코드를 입력해 주세요.');
                  return;
                }
                if (!isLocal &&
                    code.isNotEmpty &&
                    childRepo.isInviteCodeRegistered(
                      code,
                      exceptChildId: editing?.id,
                    )) {
                  setLocal(() => codeError = '이미 등록된 아이디코드예요.');
                  return;
                }
                if (nameCtrl.text.trim().isEmpty) {
                  setLocal(() => lookupMessage = '이름 또는 별칭을 입력해 주세요.');
                  return;
                }
                try {
                  if (editing == null) {
                    await childRepo.addChild(
                      name: nameCtrl.text,
                      grade: grade,
                      inviteCode: isLocal ? null : code,
                      isLocalDevice: isLocal,
                      memo: memoCtrl.text,
                      now: _now,
                    );
                  } else {
                    await childRepo.updateChild(
                      editing.copyWith(
                        name: nameCtrl.text.trim(),
                        grade: grade,
                        inviteCode: isLocal ? null : code,
                        clearInviteCode: isLocal || code.isEmpty,
                        isLocalDevice: isLocal,
                        memo: memoCtrl.text.trim(),
                      ),
                    );
                  }
                } on GuardianInviteCodeException catch (e) {
                  setLocal(() => codeError = e.message);
                  return;
                } on GuardianSlotLockedException catch (e) {
                  if (ctx.mounted) Navigator.pop(ctx, false);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.message)),
                    );
                  }
                  return;
                }
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      await _loadChildrenAndReport();
    }
  }

  Future<void> _openHomeworkSheet() async {
    final report = _report;
    if (report == null) return;
    final sent = await showGuardianHomeworkSheet(
      context,
      child: report.child,
      now: _now,
      teacherMode: _teacherMode,
      previewOnly: _previewMode,
    );
    if (!sent || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${report.child.name}에게 숙제를 보냈어요.')),
    );
    await _loadChildrenAndReport(selectChildId: report.child.id);
  }

  Future<void> _confirmDeleteChild(GuardianChildProfile child) async {
    final ok = await showGuardianReportDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('자녀 프로필 삭제'),
        content: Text('${child.name} 프로필을 목록에서 삭제할까요? (앱의 학습 기록 자체는 삭제되지 않아요.)'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(guardianChildrenRepositoryProvider).removeChild(child.id);
    await _loadChildrenAndReport();
  }

  Future<void> _openPinChangeDialog() async {
    final curCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final repo = ref.read(guardianPinRepositoryProvider);
    final ok = await showGuardianReportDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('보호자 PIN 변경'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: curCtrl,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: const InputDecoration(labelText: '현재 PIN (4자리)'),
            ),
            TextField(
              controller: newCtrl,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: const InputDecoration(labelText: '새 PIN (4자리)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () async {
              if (!GuardianPinRepository.isValidPinFormat(newCtrl.text)) return;
              final changed = await repo.changePin(
                currentPin: curCtrl.text,
                newPin: newCtrl.text,
              );
              if (ctx.mounted) Navigator.pop(ctx, changed);
            },
            child: const Text('변경'),
          ),
        ],
      ),
    );
    if (!mounted || ok == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? '보호자 PIN을 변경했어요.' : '현재 PIN이 일치하지 않아요.'),
      ),
    );
  }

  Future<void> _confirmResetPin() async {
    final ok = await showGuardianReportDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('보호자 PIN 초기화'),
        content: const Text('PIN 잠금을 초기화하고 다음 진입 시 새로 설정할까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('초기화'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(guardianPinRepositoryProvider).resetPin();
    if (!mounted) return;
    setState(() => _unlocked = false);
  }

  /// 상단 「로비로」: 개발자 체험이면 체험 화면을 모두 닫고, 아니면 로비로 돌아간다.
  void _goToLobby() {
    if (_previewMode) {
      exitDeveloperGuardianPreview(context);
      return;
    }
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    try {
      context.go(AppRoutes.intro);
    } catch (_) {
      // 라우터가 없는 화면(테스트 등)에서는 더 할 일이 없다.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1D3557)),
        scaffoldBackgroundColor: const Color(0xFFF6F3EC),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F3EC),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1D3557),
          foregroundColor: Colors.white,
          title: Text(
            _teacherMode ? '학생 진도·상태분석 리포트' : '보호자 학습 분석 리포트',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16.5),
          ),
          actions: [
            if (!_teacherMode && (!_previewMode || _previewAllowed))
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(
                  child: OutlinedButton.icon(
                    key: const ValueKey('guardian-report-lobby-btn'),
                    onPressed: _goToLobby,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 16),
                    label: const Text(
                      '로비로',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            if (_unlocked && !_readOnlyChildren)
              PopupMenuButton<String>(
                icon: const Icon(Icons.lock_outline_rounded),
                tooltip: 'PIN 설정',
                onSelected: (v) {
                  if (v == 'change') _openPinChangeDialog();
                  if (v == 'reset') _confirmResetPin();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'change', child: Text('PIN 변경')),
                  PopupMenuItem(value: 'reset', child: Text('PIN 초기화')),
                ],
              ),
          ],
        ),
        body: _previewMode && !_previewAllowed
            ? const Center(
                key: ValueKey('dev-guardian-preview-denied'),
                child: Text('개발자 계정에서만 볼 수 있어요.'),
              )
            : Column(
          children: [
            Expanded(
              child: SafeArea(
          top: true,
          child: !_unlocked
              ? GuardianPinGate(
                  onUnlocked: () {
                    setState(() => _unlocked = true);
                    _loadChildrenAndReport();
                  },
                )
              : _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _report == null
                      ? (_teacherMode
                          ? _buildTeacherEmpty()
                          : const Center(child: CircularProgressIndicator()))
                      : _buildUnlockedBody(_report!),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnlockedBody(GuardianChildReport report) {
    final childRepoForBar = ref.read(guardianChildrenRepositoryProvider);
    final unlockedSlots = childRepoForBar.unlockedSlots;
    final canAdd = _children.length < GuardianChildrenRepository.maxChildren;
    final String addLabel;
    if (!canAdd) {
      addLabel = '3/3';
    } else if (_children.length < unlockedSlots) {
      addLabel = '자녀 추가 (${_children.length}/$unlockedSlots)';
    } else {
      addLabel = '슬롯 해금 (만능별 ${childRepoForBar.nextUnlockCost}개)';
    }
    final activeChild = report.child;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 640;
        final isPhone = constraints.maxWidth < 720;
        final isShort = constraints.maxHeight < 420;
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 14 : 10,
            vertical: isShort ? 6 : 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 상단 다자녀 전환 바 (최대 3명)
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final c in _children) ...[
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: InputChip(
                                key: ValueKey('guardian-child-chip-${c.id}'),
                                label: Text(
                                  _gradeUnknownIds.contains(c.id)
                                      ? '${c.name} (학년 미확인)'
                                      : '${c.name} (${c.grade.labelKo})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: c.id == activeChild.id
                                        ? Colors.white
                                        : const Color(0xFF1D3557),
                                  ),
                                ),
                                selected: c.id == activeChild.id,
                                selectedColor: const Color(0xFF1D3557),
                                backgroundColor: Colors.white,
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    _loadChildrenAndReport(selectChildId: c.id),
                                onDeleted: !_readOnlyChildren && _children.length > 1
                                    ? () => _confirmDeleteChild(c)
                                    : null,
                                deleteIconColor: c.id == activeChild.id
                                    ? Colors.white70
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                          if (_readOnlyChildren)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Text(
                                _previewMode
                                    ? '등록 자녀 ${_children.where((c) => !isDeveloperGuardianSampleChild(c)).length}명'
                                    : '담당 학생 ${_children.length}명',
                                key: ValueKey(_previewMode
                                    ? 'dev-guardian-preview-child-count'
                                    : 'teacher-report-student-count'),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            )
                          else ...[
                          OutlinedButton.icon(
                            key: const ValueKey('guardian-add-child-btn'),
                            onPressed: canAdd ? _onAddChildPressed : null,
                            style: OutlinedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                            ),
                            icon: const Icon(Icons.person_add_alt_1_rounded, size: 15),
                            label: Text(
                              addLabel,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: '현재 자녀 수정',
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                _openAddOrEditChildDialog(editing: activeChild),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                          ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  OutlinedButton.icon(
                    key: const ValueKey('wrong-check-entry-btn'),
                    onPressed: () {
                      final learners = _teacherMode
                          ? teacherWrongCheckLearners(
                              students: widget.teacherStudents ??
                                  const <TeacherReportStudent>[],
                              prefs: ref.read(sharedPreferencesProvider),
                              currentUid: () {
                                try {
                                  return ref
                                      .read(cloudSyncServiceProvider)
                                      .currentUid;
                                } catch (_) {
                                  return null;
                                }
                              }(),
                            )
                          : parentWrongCheckLearners(_children);
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => WrongCheckScreen(
                            teacherMode: _teacherMode,
                            learners: learners,
                            initialLearnerId: _teacherMode
                                ? 'teacher-${activeChild.remoteUid ?? ''}'
                                : activeChild.id,
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1D3557),
                    ),
                    icon: const Icon(Icons.fact_check_outlined, size: 15),
                    label: Text(
                      _teacherMode ? '학생 오답 체크하기' : '자녀 오답 체크하기',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (report.previousYearReport != null && !isPhone) ...[
                    const SizedBox(width: 6),
                    OutlinedButton.icon(
                      key: const ValueKey('guardian-prev-year-btn'),
                      onPressed: () => setState(
                        () => _showPreviousYear = !_showPreviousYear,
                      ),
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        backgroundColor: _showPreviousYear
                            ? const Color(0xFF1D3557)
                            : Colors.white,
                        foregroundColor: _showPreviousYear
                            ? Colors.white
                            : const Color(0xFF1D3557),
                      ),
                      icon: const Icon(Icons.history_edu_rounded, size: 15),
                      label: Text(
                        _showPreviousYear ? '현재 성적표' : '전년도 통지표',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (report.remoteStatusMessageKo != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Text(
                    report.remoteStatusMessageKo!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                ),
              ],
              if (isPhone &&
                  report.previousYearReport != null &&
                  !(_showPreviousYear)) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    key: const ValueKey('guardian-prev-year-btn-phone'),
                    onPressed: () => setState(() => _showPreviousYear = true),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1D3557),
                    ),
                    icon: const Icon(Icons.history_edu_rounded, size: 15),
                    label: const Text(
                      '전년도 통지표',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
              SizedBox(height: isShort ? 4 : 10),
              Expanded(
                child: _showPreviousYear && report.previousYearReport != null
                    ? _GuardianPreviousYearCard(
                        prev: report.previousYearReport!,
                        onBack: () => setState(() => _showPreviousYear = false),
                      )
                    : _buildSectionTabs(
                        report,
                        twoColumns: isWide,
                        compact: isShort,
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 모든 화면 크기(가로모드 원칙): 자녀 선택 바 아래 3개 탭으로 서로 다른 정보를 나눠 보여 준다.
  /// [twoColumns]이면 탭 안을 좌우 2단으로, 아니면 1단으로 배치한다.
  Widget _buildSectionTabs(
    GuardianChildReport report, {
    required bool twoColumns,
    required bool compact,
  }) {
    final tabs = <(IconData, String)>[
      (Icons.hexagon_outlined, '성적·도형'),
      (Icons.insights_rounded, '진단·습관'),
      (Icons.history_edu_rounded, '최근학습·숙제'),
    ];
    void selectSubject(StatusSubject s) => setState(() => _selectedSubject = s);
    final gap = compact ? 8.0 : 10.0;

    final reportCard = _ReportCardTable(
      report: report,
      selectedSubject: _selectedSubject,
      onSelectSubject: selectSubject,
      compact: compact && twoColumns,
      gradeUnknown: _gradeUnknownIds.contains(report.child.id),
    );
    final radarCard = GuardianRadarCard(
      report: report,
      selectedSubject: _selectedSubject,
      onSelectSubject: selectSubject,
    );
    final quadrant = _QuadrantSectionCard(report: report);
    final daily = _DailyFocusCard(report: report);
    final preference = _PreferenceAndAxesCard(
      report: report,
      selectedSubject: _selectedSubject,
    );
    final coaching = _CoachingCard(
      messages: report.coachingMessages,
      titleKo: _teacherMode ? '학생 학습 코칭 요약' : '보호자 학습 코칭 요약',
    );
    final List<Widget> left;
    final List<Widget> right;
    switch (_phoneTab) {
      case 1:
        left = [quadrant, daily];
        right = [preference, coaching];
      case 2:
        left = [];
        right = [];
      default:
        left = [reportCard];
        right = [radarCard];
    }

    Widget column(List<Widget> items) => ListView(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) SizedBox(height: gap),
              items[i],
            ],
          ],
        );

    final Widget body;
    if (_phoneTab == 2) {
      body = GuardianRecentHomeworkPanel(
        key: ValueKey('guardian-recent-hw-panel-${report.child.id}'),
        report: report,
        homework: _homework,
        now: _now,
        twoColumns: twoColumns,
        onOpenSequentialSheet: _openHomeworkSheet,
        onHomeworkSent: () =>
            _loadChildrenAndReport(selectChildId: report.child.id),
        teacherMode: _teacherMode,
        previewOnly: _previewMode,
      );
    } else if (twoColumns) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 11, child: column(left)),
          SizedBox(width: gap),
          Expanded(flex: 11, child: column(right)),
        ],
      );
    } else {
      // 좁은 세로 폭: 1단. 성적·도형 탭은 레이더를 먼저 보여 준다.
      final items = _phoneTab == 0
          ? <Widget>[radarCard, reportCard]
          : <Widget>[...left, ...right];
      body = column(items);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const ValueKey('guardian-phone-tabs'),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2DDD0)),
          ),
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: InkWell(
                    key: ValueKey('guardian-phone-tab-$i'),
                    borderRadius: BorderRadius.circular(9),
                    onTap: () => setState(() => _phoneTab = i),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: compact ? 5 : 7),
                      decoration: BoxDecoration(
                        color: _phoneTab == i
                            ? const Color(0xFF1D3557)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              tabs[i].$1,
                              size: 14,
                              color: _phoneTab == i
                                  ? Colors.white
                                  : const Color(0xFF1D3557),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tabs[i].$2,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _phoneTab == i
                                    ? Colors.white
                                    : const Color(0xFF1D3557),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: compact ? 6 : 8),
        Expanded(
          child: KeyedSubtree(
            key: ValueKey('guardian-phone-tab-body-$_phoneTab'),
            child: body,
          ),
        ),
      ],
    );
  }
}


class _ReportCardTable extends StatelessWidget {
  const _ReportCardTable({
    required this.report,
    required this.selectedSubject,
    required this.onSelectSubject,
    this.compact = false,
    this.gradeUnknown = false,
  });

  final GuardianChildReport report;
  final StatusSubject selectedSubject;
  final ValueChanged<StatusSubject> onSelectSubject;

  /// 선생님 담당 학생의 학년을 확인하지 못했을 때 '학년 미확인'으로 표시한다.
  final bool gradeUnknown;

  /// 세로 높이가 낮은 가로 화면: 여백을 줄여 과목별 줄이 더 많이 보이게 한다.
  final bool compact;

  String _gradeLetter(SubjectStatusSnapshot snap) {
    if (!snap.hasAnyStudy) return '측정 전';
    if (!snap.accuracyConfirmed) return '측정 중';
    final m = snap.completionPercent;
    if (m >= 90) return 'S';
    if (m >= 80) return 'A';
    if (m >= 65) return 'B';
    return 'C';
  }

  @override
  Widget build(BuildContext context) {
    final s = report.status;
    final delta = report.benchmarkDeltaPercent;
    return Container(
      key: const ValueKey('guardian-report-card-table'),
      padding: EdgeInsets.all(compact ? 8 : 12),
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
              Expanded(
                child: Text(
                  gradeUnknown
                      ? '${report.child.name} · 학년 미확인 성적표'
                      : '${report.child.name} · ${s.grade.labelKo} 성적표',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D3557),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: report.hasAnyLearningData
                      ? (delta >= 0
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFFEF3C7))
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  report.hasAnyLearningData
                      ? '권장 평균 대비 ${delta >= 0 ? '+' : ''}${delta.round()}%'
                      : '학습 기록 없음',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: report.hasAnyLearningData
                        ? (delta >= 0
                            ? const Color(0xFF166534)
                            : const Color(0xFFB45309))
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            report.hasAnyLearningData
                ? '6과목 종합 진도 ${s.overallProgressPercent.round()}% · 평균 정답률 ${s.overallAccuracyLabelKo} · 종합 완성도 ${s.overallCompletionPercent.round()}% (권장 ${s.benchmarkPercent.round()}%)'
                : '아직 학습 기록이 없어 모든 과목이 측정 전 상태예요.',
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 8),
          GuardianScoreBadges(
            status: s,
            isRemoteData: report.isRemoteData,
            compact: compact,
          ),
          SizedBox(height: compact ? 6 : 8),
          for (final subj in StatusSubject.values) ...[
            Builder(
              builder: (context) {
                final snap = s.subjects[subj]!;
                final selected = subj == selectedSubject;
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onSelectSubject(subj),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: compact ? 3 : 5,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? subj.accentColor.withValues(alpha: 0.08)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 42,
                          child: Text(
                            subj.labelKo,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: subj.accentColor,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: snap.hasAnyStudy
                                  ? (snap.completionPercent / 100.0)
                                      .clamp(0.0, 1.0)
                                  : 0.0,
                              minHeight: 7,
                              color: subj.accentColor,
                              backgroundColor: const Color(0xFFECEFF3),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                          snap.hasAnyStudy
                              ? '진도 ${snap.progressPercent.round()}% · 정답 ${snap.accuracyConfirmed ? '${snap.reportAccuracyPercent.round()}%' : snap.accuracyLabelKo} · 완성 ${snap.completionPercent.round()}%'
                              : '측정 전',
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF475569),
                          ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 42,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          decoration: BoxDecoration(
                            color: snap.hasAnyStudy
                                ? subj.accentColor.withValues(alpha: 0.14)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _gradeLetter(snap),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: snap.hasAnyStudy
                                  ? subj.accentColor
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// 보호자 성적표 안의 컴팩트 요약 배지: 진도율 · 평균 정답률 · 종합 완성도.
/// 육각형 레이더와 같은 색을 써서 레이더 범례와 바로 대응된다.
class GuardianScoreBadges extends StatelessWidget {
  const GuardianScoreBadges({
    super.key,
    required this.status,
    this.isRemoteData = false,
    this.compact = false,
  });

  final GradeLearningStatus status;
  final bool isRemoteData;
  final bool compact;

  static const _ink = Color(0xFF1D3557);

  @override
  Widget build(BuildContext context) {
    final studied = status.totalStudiedUnits;
    final confirmed = status.overallAccuracyConfirmed;
    final repeatNote = status.anyRepeatCountKnown
        ? ''
        : ' · S등급은 반복 기록 없음 → 1회 기준(${(GuardianScorePolicy.sRepeatOnceFactor * 100).round()}%) 반영';
    return Container(
      key: const ValueKey('guardian-score-gauges'),
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F6F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2DDD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _ScoreBadge(
                  key: const ValueKey('guardian-gauge-progress'),
                  labelKo: '진도율',
                  valueText: '${status.overallProgressPercent.round()}%',
                  fraction: status.overallProgressPercent / 100.0,
                  color: GuardianRadarColors.progress,
                  captionKo: '학습 단원 $studied개',
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ScoreBadge(
                  key: const ValueKey('guardian-gauge-accuracy'),
                  labelKo: '평균 정답률',
                  valueText: confirmed
                      ? '${status.overallReportAccuracyPercent.round()}%'
                      : (studied <= 0 ? '측정 전' : '측정 중'),
                  fraction: confirmed
                      ? status.overallReportAccuracyPercent / 100.0
                      : 0.0,
                  color: GuardianRadarColors.accuracy,
                  captionKo: studied <= 0
                      ? '${GuardianScorePolicy.minUnitsForAccuracy}단원 이상 필요'
                      : confirmed
                          ? '반복 보정 반영'
                          : '($studied/${GuardianScorePolicy.minUnitsForAccuracy}단원)',
                  pending: !confirmed,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ScoreBadge(
                  key: const ValueKey('guardian-gauge-completion'),
                  labelKo: '종합 완성도',
                  valueText: studied <= 0
                      ? '측정 전'
                      : '${status.overallCompletionPercent.round()}%',
                  fraction: status.overallCompletionPercent / 100.0,
                  color: GuardianRadarColors.completion,
                  captionKo: confirmed ? '진도율 × 정답률' : '정답률 측정 중 · 참고용',
                ),
              ),
            ],
          ),
          if (!compact) const SizedBox(height: 5),
          if (!compact)
            Text(
            '종합 완성도 = 진도율 × 반복 보정 평균 정답률. 평균 정답률은 과목별 '
            '${GuardianScorePolicy.minUnitsForAccuracy}단원 이상 학습해야 확정돼요$repeatNote'
            '${isRemoteData ? ' · 원격 기록은 반복 횟수를 알 수 없어 1회 기준' : ''}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10.5,
              height: 1.3,
              color: Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({
    super.key,
    required this.labelKo,
    required this.valueText,
    required this.fraction,
    required this.color,
    required this.captionKo,
    this.pending = false,
  });

  final String labelKo;
  final String valueText;
  final double fraction;
  final Color color;
  final String captionKo;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    labelKo,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valueText,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: GuardianScoreBadges._ink,
              ),
            ),
          ),
          const SizedBox(height: 3),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pending ? 0.0 : fraction.clamp(0.0, 1.0),
              minHeight: 5,
              color: color,
              backgroundColor: pending
                  ? color.withValues(alpha: 0.18)
                  : const Color(0xFFE6EAF0),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              captionKo,
              maxLines: 1,
              style: const TextStyle(fontSize: 10, color: Color(0xFF475569)),
            ),
          ),
        ],
      ),
    );
  }
}

/// 보호자 리포트 6과목 육각형 레이더 카드: 진도율 · 평균 정답률 · 종합 완성도 + 권장 기준선.
class GuardianRadarCard extends StatelessWidget {
  const GuardianRadarCard({
    super.key,
    required this.report,
    required this.selectedSubject,
    required this.onSelectSubject,
  });

  final GuardianChildReport report;
  final StatusSubject selectedSubject;
  final ValueChanged<StatusSubject> onSelectSubject;

  @override
  Widget build(BuildContext context) {
    final s = report.status;
    final unconfirmed = [
      for (final subj in StatusSubject.values)
        if ((s.subjects[subj]?.completedCount ?? 0) > 0 &&
            !(s.subjects[subj]?.accuracyConfirmed ?? false))
          subj.labelKo,
    ];
    return Container(
      key: const ValueKey('guardian-radar-card'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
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
              const Expanded(
                child: Text(
                  '6과목 육각형 학습 도형',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D3557),
                  ),
                ),
              ),
              Text(
                '꼭짓점 숫자 = 종합 완성도',
                style: const TextStyle(fontSize: 10.5, color: Color(0xFF475569)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              const _RadarLegendItem(
                color: GuardianRadarColors.progress,
                labelKo: '진도율',
                style: _LegendStyle.solidFill,
              ),
              const _RadarLegendItem(
                color: GuardianRadarColors.accuracy,
                labelKo: '평균 정답률',
                style: _LegendStyle.dashed,
              ),
              const _RadarLegendItem(
                color: GuardianRadarColors.completion,
                labelKo: '종합 완성도',
                style: _LegendStyle.thick,
              ),
              _RadarLegendItem(
                color: GuardianRadarColors.benchmark,
                labelKo:
                    '권장 기준 ${s.benchmarkPercent.round()}%',
                style: _LegendStyle.dotted,
              ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 250,
            child: LearningStatusRadarChart(
              status: s,
              selectedSubject: selectedSubject,
              onSelectSubject: onSelectSubject,
              guardianMetrics: true,
            ),
          ),
          if (unconfirmed.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '속 빈 점(○): ${unconfirmed.join('·')} 평균 정답률은 '
              '${GuardianScorePolicy.minUnitsForAccuracy}단원 미만이라 미확정(참고용)이에요.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10.5, color: Color(0xFF475569)),
            ),
          ],
        ],
      ),
    );
  }
}

enum _LegendStyle { solidFill, dashed, thick, dotted }

class _RadarLegendItem extends StatelessWidget {
  const _RadarLegendItem({
    required this.color,
    required this.labelKo,
    required this.style,
  });

  final Color color;
  final String labelKo;
  final _LegendStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(22, 8),
          painter: _LegendLinePainter(color: color, style: style),
        ),
        const SizedBox(width: 4),
        Text(
          labelKo,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1D3557),
          ),
        ),
      ],
    );
  }
}

class _LegendLinePainter extends CustomPainter {
  _LegendLinePainter({required this.color, required this.style});

  final Color color;
  final _LegendStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    if (style == _LegendStyle.solidFill) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(2),
        ),
        Paint()..color = color.withValues(alpha: 0.25),
      );
    }
    final paint = Paint()
      ..color = color
      ..strokeWidth = style == _LegendStyle.thick ? 3.0 : 2.0
      ..strokeCap = StrokeCap.round;
    if (style == _LegendStyle.dashed || style == _LegendStyle.dotted) {
      final dash = style == _LegendStyle.dotted ? 2.0 : 5.0;
      final gap = 3.0;
      var x = 0.0;
      while (x < size.width) {
        canvas.drawLine(
            Offset(x, y), Offset((x + dash).clamp(0.0, size.width), y), paint);
        x += dash + gap;
      }
    } else {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LegendLinePainter old) =>
      old.color != color || old.style != style;
}

class _DailyFocusCard extends StatelessWidget {
  const _DailyFocusCard({required this.report});

  final GuardianChildReport report;

  @override
  Widget build(BuildContext context) {
    final maxMin = report.dailyFocus7d.fold<int>(
      10,
      (m, d) => d.focusedMinutes > m ? d.focusedMinutes : m,
    );
    return Container(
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
              const Expanded(
                child: Text(
                  '최근 7일 집중 학습시간 · 풀이 속도',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D3557),
                  ),
                ),
              ),
              Text(
                report.avgSolveSeconds == null
                    ? '문항당 평균 측정 전'
                    : '문항당 ${report.avgSolveSeconds!.round()}초 (180초 컷)',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF475569),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 86,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final bar in report.dailyFocus7d)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          bar.focusedMinutes > 0 ? '${bar.focusedMinutes}분' : '-',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 16,
                          height: (bar.focusedMinutes / maxMin * 44.0)
                              .clamp(4.0, 44.0),
                          decoration: BoxDecoration(
                            color: bar.focusedMinutes > 0
                                ? const Color(0xFF2B8A8C)
                                : const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bar.weekdayKo,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ],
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

class _QuadrantSectionCard extends StatelessWidget {
  const _QuadrantSectionCard({required this.report});

  final GuardianChildReport report;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2DDD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '풀이시간 × 정답률 4분면 진단',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1D3557),
            ),
          ),
          const SizedBox(height: 8),
          GuardianQuadrantChart(points: report.quadrantPoints),
        ],
      ),
    );
  }
}

class _PreferenceAndAxesCard extends StatelessWidget {
  const _PreferenceAndAxesCard({
    required this.report,
    required this.selectedSubject,
  });

  final GuardianChildReport report;
  final StatusSubject selectedSubject;

  @override
  Widget build(BuildContext context) {
    final subjSnap = report.status.subjects[selectedSubject]!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2DDD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${selectedSubject.labelKo} 세부 진단 척도',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: selectedSubject.accentColor,
            ),
          ),
          const SizedBox(height: 6),
          for (final ax in subjSnap.axes)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: Text(
                      ax.spec.labelKo,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ax.score == null
                            ? 0
                            : (ax.score! / 100.0).clamp(0.0, 1.0),
                        minHeight: 7,
                        color: selectedSubject.accentColor,
                        backgroundColor: const Color(0xFFECEFF3),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    ax.score == null ? '측정 전' : '${ax.score!.round()}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: ax.score == null
                          ? const Color(0xFF64748B)
                          : const Color(0xFF1E293B),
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

class _CoachingCard extends StatelessWidget {
  const _CoachingCard({
    required this.messages,
    this.titleKo = '보호자 학습 코칭 요약',
  });

  final List<String> messages;
  final String titleKo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.support_agent_rounded, color: Color(0xFFB45309), size: 17),
              const SizedBox(width: 6),
              Text(
                titleKo,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF78350F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final msg in messages)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• $msg',
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: Color(0xFF451A03),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GuardianPreviousYearCard extends StatelessWidget {
  const _GuardianPreviousYearCard({
    required this.prev,
    required this.onBack,
  });

  final PreviousYearReportViewData prev;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2DDD0)),
      ),
      child: ListView(
        children: [
          Text(
            '${prev.academicYear}학년도 ${prev.grade.labelKo} ${prev.badgeLabelKo}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1D3557),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '전체 진도 ${prev.overallProgressPercent.round()}% · 전체 숙련도 ${prev.overallMasteryPercent.round()}%',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          for (final s in StatusSubject.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '${s.labelKo}: 진도 ${(prev.subjectProgress[s] ?? 0).round()}% · 숙련 ${(prev.subjectMastery[s] ?? 0).round()}%',
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: onBack,
              child: const Text('현재 성적표로 돌아가기'),
            ),
          ),
        ],
      ),
    );
  }
}
