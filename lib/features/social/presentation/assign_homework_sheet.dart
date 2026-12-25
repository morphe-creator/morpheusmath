import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/purchase_recorder.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/core/services/teacher_paywall.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/domain/homework_send_cost.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';
import 'package:morpheusmath/features/social/presentation/high_homework_version_notice.dart';
import 'package:morpheusmath/features/social/presentation/math_homework_catalog.dart';

const _kLabelBlack = Color(0xFF111111);

/// 교무실·친구 화면 공용 숙제 전송 시트.
///
/// 학생 1명당 노란별 1개. 같은 학생에게 단원을 여러 개 보내도 1개다.
/// 선생님 구독·관리자는 빼지 않는다.
/// [onAssigned] 는 전송 버튼 1번이 성공했을 때만 1번 호출된다.
Future<void> showAssignHomeworkSheet({
  required BuildContext context,
  required List<FriendLink> candidates,
  FriendLink? initiallySelected,
  Future<void> Function(int assignmentCount)? onAssigned,
}) {
  assert(candidates.isNotEmpty, '숙제 대상 학생 후보가 필요합니다.');
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFFF4F0E6),
    constraints: const BoxConstraints(maxWidth: double.infinity),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => AssignHomeworkSheet(
      candidates: candidates,
      initiallySelected: initiallySelected,
      onAssigned: onAssigned,
    ),
  );
}

class AssignHomeworkSheet extends ConsumerStatefulWidget {
  const AssignHomeworkSheet({
    super.key,
    required this.candidates,
    this.initiallySelected,
    this.onAssigned,
  });

  final List<FriendLink> candidates;
  final FriendLink? initiallySelected;
  final Future<void> Function(int assignmentCount)? onAssigned;

  @override
  ConsumerState<AssignHomeworkSheet> createState() =>
      _AssignHomeworkSheetState();
}

class _AssignHomeworkSheetState extends ConsumerState<AssignHomeworkSheet> {
  HomeworkSubject _subject = HomeworkSubject.math;
  MathHomeworkMode? _mathMode = MathHomeworkMode.byCenter;
  String? _mathGroupId;
  List<HomeworkTreeNode> _mathGradeRoots = const [];
  List<HomeworkTreeNode> _mathConceptRoots = const [];
  List<HomeworkTreeNode> _mathCenterRoots = const [];
  final Set<String> _selectedStudentUids = {};
  Set<String> _selectedStageIds = {};
  Map<String, String> _leafTitles = {};
  List<HomeworkTreeNode> _roots = const [];
  bool _loadingTree = false;
  bool _busy = false;
  int _step = 0;
  DateTime? _deadline;

  String? _error;
  int _loadVersion = 0;
  int _sentVersion = 0;
  List<HomeworkAssignment>? _sentHomework;
  bool _sentLoading = true;
  bool _sentFailed = false;
  bool _useMinScore = false;
  int _minScore = 80;

  @override
  void initState() {
    super.initState();
    final initial = widget.initiallySelected;
    if (initial != null && widget.candidates.any((c) => c.uid == initial.uid)) {
      _selectedStudentUids.add(initial.uid);
    } else if (widget.candidates.length == 1) {
      _selectedStudentUids.add(widget.candidates.first.uid);
    }
    _loadTree();
    _loadSentHomework();
  }

  Future<void> _loadSentHomework() async {
    final version = ++_sentVersion;
    try {
      final list = await ref.read(assignmentRepositoryProvider).listSentByMe();
      if (!mounted || version != _sentVersion) return;
      setState(() {
        _sentHomework = list;
        _sentLoading = false;
        _sentFailed = false;
      });
    } catch (_) {
      if (!mounted || version != _sentVersion) return;
      setState(() {
        _sentLoading = false;
        _sentFailed = true;
      });
    }
  }

  String _recentHomeworkLine() {
    if (_sentLoading && _sentHomework == null) {
      return '최근 숙제 : 확인 중…';
    }
    if (_sentFailed && _sentHomework == null) {
      return '최근 숙제 : 확인하지 못했어요.';
    }
    return recentHomeworkCaption(
      latestHomeworkTitlesForSubject(_sentHomework ?? const [], _subject),
    );
  }

  Future<void> _loadTree() async {
    final version = ++_loadVersion;
    final subject = _subject;
    setState(() {
      _loadingTree = true;
      _selectedStageIds = {};
      _leafTitles = {};
      _error = null;
      if (_subject != HomeworkSubject.math) {
        _mathMode = null;
        _mathGroupId = null;
      }
    });
    try {
      final roots = await HomeworkCurriculumTrees.forSubject(subject);
      final isMath = subject == HomeworkSubject.math;
      final gradeRoots = isMath
          ? MathHomeworkCatalog.byGrade()
          : const <HomeworkTreeNode>[];
      final conceptRoots = isMath
          ? MathHomeworkCatalog.byConcept()
          : const <HomeworkTreeNode>[];
      final centerRoots = isMath
          ? MathHomeworkCatalog.byCenter()
          : const <HomeworkTreeNode>[];
      if (!mounted || version != _loadVersion) return;
      setState(() {
        _roots = roots;
        _mathGradeRoots = gradeRoots;
        _mathConceptRoots = conceptRoots;
        _mathCenterRoots = centerRoots;
        _leafTitles = {
          ...HomeworkCurriculumTrees.leafTitles(roots),
          ...HomeworkCurriculumTrees.leafTitles(gradeRoots),
          ...HomeworkCurriculumTrees.leafTitles(conceptRoots),
          ...HomeworkCurriculumTrees.leafTitles(centerRoots),
        };
        _loadingTree = false;
      });
    } catch (_) {
      if (mounted && version == _loadVersion) {
        setState(() {
          _loadingTree = false;
          _error = '단원 트리를 불러오지 못했어요. 과목을 다시 골라 주세요.';
        });
      }
    }
  }

  bool _teacherPaid() {
    final email =
        ref.read(googleAccountProvider)?.email ??
        ref.read(googleAuthServiceProvider).currentAccount?.email;
    return TeacherEntitlement.homeworkSendSkipsStars(
      email,
      ref.read(sharedPreferencesProvider),
    );
  }

  String? _email() =>
      ref.read(googleAccountProvider)?.email ??
      ref.read(googleAuthServiceProvider).currentAccount?.email;

  bool _withinRecipientLimit(int count) => TeacherEntitlement.canSendHomeworkTo(
    _email(),
    ref.read(sharedPreferencesProvider),
    recipientCount: count,
  );

  Future<void> _toggleStudent(FriendLink s) async {
    if (!_selectedStudentUids.contains(s.uid) &&
        !_withinRecipientLimit(_selectedStudentUids.length + 1)) {
      await TeacherPaywall.show(
        context: context,
        ref: ref,
        headline: TeacherPaywall.limitHeadline,
      );
      if (!mounted || !_withinRecipientLimit(_selectedStudentUids.length + 1)) {
        return;
      }
    }
    setState(() {
      if (_selectedStudentUids.contains(s.uid)) {
        _selectedStudentUids.remove(s.uid);
      } else {
        _selectedStudentUids.add(s.uid);
        _error = null;
      }
    });
  }

  void _nudgeMinScore(int delta) {
    final next = (_minScore + delta).clamp(0, 100);
    if (next == _minScore) return;
    setState(() => _minScore = next);
  }

  Widget _scoreNudge({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: 36,
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFF214D46),
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(
          0xFF214D46,
        ).withValues(alpha: 0.28),
        disabledForegroundColor: Colors.white70,
        minimumSize: const Size(64, 48),
      ),
    );
  }

  /// 목표 점수는 키보드 없이, 숫자 위의 위·아래 버튼으로 5점씩 맞춘다.
  Widget _goalScoreControl() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                '목표 점수',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Switch(
              value: _useMinScore,
              onChanged: _busy
                  ? null
                  : (on) => setState(() => _useMinScore = on),
            ),
          ],
        ),
        Text(
          _useMinScore ? '5점씩 올리고 내립니다. 최대 100점.' : '끄면 점수 없이 보냅니다.',
          style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
        ),
        if (_useMinScore) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _scoreNudge(
                icon: Icons.keyboard_arrow_up,
                tooltip: '5점 올리기',
                onPressed: _busy || _minScore >= 100
                    ? null
                    : () => _nudgeMinScore(5),
              ),
              const SizedBox(width: 8),
              _scoreNudge(
                icon: Icons.keyboard_arrow_down,
                tooltip: '5점 내리기',
                onPressed: _busy || _minScore <= 0
                    ? null
                    : () => _nudgeMinScore(-5),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$_minScore',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Color(0xFF214D46),
              height: 1,
            ),
          ),
          const Text(
            '점',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ],
    );
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_selectedStudentUids.isEmpty) {
      setState(() => _error = '학생을 한 명 이상 골라 주세요.');
      return;
    }
    if (!_withinRecipientLimit(_selectedStudentUids.length)) {
      setState(() => _error = TeacherPaywall.limitHeadline);
      return;
    }

    if (_selectedStageIds.isEmpty) {
      setState(() => _error = '단원을 하나 이상 골라 주세요.');
      return;
    }
    final deadline = _deadline ?? defaultHomeworkDeadline();
    if (!deadline.isAfter(DateTime.now())) {
      setState(() => _error = '제출기한을 현재 시각 이후로 설정해 주세요.');
      return;
    }

    final int? minScore = _useMinScore ? _minScore : null;

    final stages = <({String stageId, String titleKo})>[];
    for (final id in _selectedStageIds) {
      stages.add((stageId: id, titleKo: _leafTitles[id] ?? id));
    }

    final compatible = await confirmHighHomeworkRecipientVersion(
      context,
      stageIds: stages.map((stage) => stage.stageId),
    );
    if (!compatible || !mounted) return;

    final studentCount = _selectedStudentUids.length;
    final teacherPaid = _teacherPaid();
    final wallet = ref.read(gamificationRepositoryProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    var spent = 0;
    var sent = false;
    try {
      spent = await HomeworkStarCharge.spend(
        wallet: wallet,
        teacherPaid: teacherPaid,
        studentCount: studentCount,
      );
      if (spent < 0) {
        final need = HomeworkSendCost.yellowStars(
          studentCount: studentCount,
          teacherPaid: false,
        );
        final have = wallet.yellowStars;
        if (mounted) {
          setState(() => _error = '노란별이 모자랍니다. $need개가 필요한데 지금 $have개 있습니다.');
        }
        return;
      }
      final err = await ref
          .read(assignmentRepositoryProvider)
          .assignHomeworkBatch(
            studentUids: _selectedStudentUids.toList(growable: false),
            subject: _subject,
            stages: stages,
            minScore: minScore,
            deadlineAt: deadline,
          );
      if (!mounted) {
        if (err != null) await HomeworkStarCharge.refund(wallet, spent);
        return;
      }
      if (err != null) {
        await HomeworkStarCharge.refund(wallet, spent);
        setState(() => _error = err);
        return;
      }
      sent = true;
      await PurchaseRecorder(
        ref.read(sharedPreferencesProvider),
      ).recordHomeworkSend(studentCount: studentCount, starsCharged: spent);
      if (!mounted) return;
      ref.read(cloudSyncServiceProvider).flushPushNow(reason: 'homework');
      final count = studentCount * stages.length;
      Navigator.of(context).pop();
      await widget.onAssigned?.call(count);
    } catch (_) {
      if (!sent) await HomeworkStarCharge.refund(wallet, spent);
      if (mounted) {
        setState(() => _error = '숙제를 보내지 못했어요. 잠시 후 다시 해 주세요.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final stageCount = _selectedStageIds.length;
    final total = _selectedStudentUids.length * stageCount;
    final email =
        ref.watch(googleAccountProvider)?.email ??
        ref.watch(googleAuthServiceProvider).currentAccount?.email;
    final teacherPaid = TeacherEntitlement.homeworkSendSkipsStars(
      email,
      ref.watch(sharedPreferencesProvider),
    );
    final costLine = HomeworkSendCost.previewKo(
      studentCount: _selectedStudentUids.length,
      teacherPaid: teacherPaid,
    );
    final yellowNow = ref.watch(gamificationRepositoryProvider).yellowStars;
    final canSend =
        !_busy &&
        _selectedStudentUids.isNotEmpty &&
        _selectedStageIds.isNotEmpty &&
        (_deadline == null || _deadline!.isAfter(DateTime.now()));

    final studentChips = Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final s in widget.candidates)
          FilterChip(
            label: Text(s.displayName),
            selected: _selectedStudentUids.contains(s.uid),
            onSelected: _busy ? null : (_) => _toggleStudent(s),
          ),
      ],
    );

    final subjectChips = Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final subject in HomeworkSubject.values)
          ChoiceChip(
            label: Text(subject.labelKo),
            selected: _subject == subject,
            onSelected: _busy
                ? null
                : (_) {
                    setState(() => _subject = subject);
                    _loadTree();
                  },
          ),
      ],
    );

    final stepTitles = ['학생 선택', '과목·학년·영역', '세부 진도', '제출기한'];
    final stageRoots = _visibleStageRoots();
    final stepContent = switch (_step) {
      0 => _wizardCard(
        title: '1단계 · 보낼 학생 선택',
        description: '숙제를 받을 학생을 체크해 주세요. 학생 1명당 노란별 1개가 필요합니다.',
        child: SingleChildScrollView(child: studentChips),
      ),
      1 => _wizardCard(
        title: '2단계 · 과목·학년·영역 설정',
        description: _subject == HomeworkSubject.math
            ? '수학은 학년별 또는 개념별을 고른 뒤 학년·영역을 눌러 주세요.'
            : '이번 숙제의 학습 과목을 하나 선택해 주세요.',
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              subjectChips,
              if (_subject == HomeworkSubject.math) _mathCurriculumSelector(),
            ],
          ),
        ),
      ),
      2 => _wizardCard(
        title: _subject == HomeworkSubject.math
            ? '3단계 · 수학 진도 설정'
            : '3단계 · 단원 설정',
        description: _subject == HomeworkSubject.math
            ? '단원을 눌러 들어가 세부 진도를 체크해 주세요. 단원 체크박스나 \'이 단원 전체 선택\'으로 한 번에 고를 수 있어.'
            : '학생이 학습할 단원을 선택해 주세요. 선택한 단원마다 숙제가 만들어집니다.',
        child: _loadingTree
            ? const Center(child: CircularProgressIndicator())
            : HomeworkStageTreePicker(
                key: ValueKey(
                  '${_subject.name}:${_mathMode?.name}:$_mathGroupId',
                ),
                roots: stageRoots,
                selectedIds: _selectedStageIds,
                onChanged: (ids) => setState(() => _selectedStageIds = ids),
                rootLabel: _subject == HomeworkSubject.math
                    ? _mathBreadcrumbRoot()
                    : '단원 목록',
                showUnitSelectAll: _subject == HomeworkSubject.math,
              ),
      ),
      _ => _wizardCard(
        title: '4단계 · 제출기한 설정',
        description: '제출기한은 필요할 때 설정하고, 목표 점수는 켜면 5점씩 맞춰 보낼 수 있어.',
        child: Scrollbar(
          child: SingleChildScrollView(
            key: const Key('assign_homework_options_scroll'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '제출기한을 설정해 주세요.',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '설정하지 않고 보내면 2일 뒤 자정으로 자동 설정돼.',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _pickDeadline,
                  icon: const Icon(Icons.event),
                  label: Text(
                    _deadline == null
                        ? '제출기한 선택 (선택 사항)'
                        : '제출기한: ${_formatDeadline(_deadline!)}',
                  ),
                ),
                const SizedBox(height: 12),
                _goalScoreControl(),
                const SizedBox(height: 12),
                Text(
                  '학생 ${_selectedStudentUids.length}명 · 단원 $stageCount개 · 총 $total건',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        ),
      ),
    };

    return Theme(
      data: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF214D46)),
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.92,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottomInset),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left (flex 3): step content. Right (flex 2): step info + buttons.
              Expanded(flex: 3, child: _cardFrame(stepContent.child)),
              const SizedBox(width: 14),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _stepIndicator(stepTitles),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '$costLine\n지금 노란별 $yellowNow개',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF214D46),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              stepContent.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _kLabelBlack,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              stepContent.description,
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 13,
                              ),
                            ),
                            if (_step == 3)
                              const Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Text(
                                  '기한을 정하지 않으면 2일 뒤 자정으로 자동 설정됩니다.',
                                  style: TextStyle(
                                    color: Color(0xFF214D46),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            if (_step == 2) ...[
                              const SizedBox(height: 8),
                              Text(
                                _recentHomeworkLine(),
                                style: const TextStyle(
                                  color: Color(0xFF214D46),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ],
                            if (_step >= 2 && _selectedStageIds.isNotEmpty)
                              _selectedStageSummary(),
                            if (_error != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  _error!,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (_step > 0)
                          OutlinedButton.icon(
                            onPressed: _busy
                                ? null
                                : () => setState(() => _step--),
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('이전'),
                          ),
                        const Spacer(),
                        FilledButton.icon(
                          onPressed: _busy
                              ? null
                              : _step == 3
                              ? (canSend ? _submit : null)
                              : _nextStep,
                          icon: Icon(
                            _step == 3 ? Icons.send : Icons.arrow_forward,
                          ),
                          label: Text(_step == 3 ? '숙제 보내기' : '다음'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ({String title, String description, Widget child}) _wizardCard({
    required String title,
    required String description,
    required Widget child,
  }) => (title: title, description: description, child: child);

  Widget _cardFrame(Widget child) {
    return Material(
      color: Colors.white.withValues(alpha: 0.7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFD9D0C0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    );
  }

  Widget _stepIndicator(List<String> titles) {
    return Row(
      children: [
        for (var i = 0; i < titles.length; i++) ...[
          CircleAvatar(
            radius: 14,
            backgroundColor: i <= _step
                ? const Color(0xFF214D46)
                : Colors.black12,
            child: Text(
              '${i + 1}',
              style: TextStyle(
                color: i <= _step ? Colors.white : Colors.black54,
              ),
            ),
          ),
          if (i < titles.length - 1)
            Expanded(
              child: Divider(
                color: i < _step ? const Color(0xFF214D46) : Colors.black12,
              ),
            ),
        ],
      ],
    );
  }

  void _nextStep() {
    if (_step == 0 && _selectedStudentUids.isEmpty) {
      setState(() => _error = '학생을 한 명 이상 체크해 주세요.');
      return;
    }
    if (_step == 1 &&
        _subject == HomeworkSubject.math &&
        (_mathMode == null || _selectedMathGroup() == null)) {
      setState(() => _error = '학년별/개념별/학습소별 중 하나를 고르고 학년이나 영역을 선택해 주세요.');
      return;
    }
    if (_step == 2 && _selectedStageIds.isEmpty) {
      setState(() => _error = '단원을 하나 이상 선택해 주세요.');
      return;
    }
    setState(() {
      _error = null;
      _step = (_step + 1).clamp(0, 3);
    });
  }

  List<HomeworkTreeNode> _mathGroups() => switch (_mathMode) {
    MathHomeworkMode.byGrade => _mathGradeRoots,
    MathHomeworkMode.byConcept => _mathConceptRoots,
    MathHomeworkMode.byCenter => _mathCenterRoots,
    null => const [],
  };

  HomeworkTreeNode? _selectedMathGroup() {
    for (final node in _mathGroups()) {
      if (node.id == _mathGroupId) return node;
    }
    return null;
  }

  String _mathBreadcrumbRoot() {
    final mode = _mathMode;
    final group = _selectedMathGroup();
    if (mode == null || group == null) return '단원 목록';
    return '${mode.labelKo} · ${group.titleKo}';
  }

  List<HomeworkTreeNode> _visibleStageRoots() {
    if (_subject != HomeworkSubject.math) return _roots;
    return _selectedMathGroup()?.children ?? const [];
  }

  int _selectedIn(HomeworkTreeNode node) =>
      node.leafIds.where(_selectedStageIds.contains).length;

  Widget _mathCurriculumSelector() {
    const accent = Color(0xFF214D46);
    final groups = _mathGroups();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        const Text(
          '수학 고르는 방법',
          style: TextStyle(fontWeight: FontWeight.w700, color: _kLabelBlack),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final mode in const [
              MathHomeworkMode.byCenter,
              MathHomeworkMode.byGrade,
              MathHomeworkMode.byConcept,
            ])
              ChoiceChip(
                label: Text(mode.labelKo),
                selected: _mathMode == mode,
                onSelected: _busy
                    ? null
                    : (_) => setState(() {
                        if (_mathMode == mode) return;
                        _mathMode = mode;
                        _mathGroupId = null;
                        _selectedStageIds = {};
                        _error = null;
                      }),
              ),
          ],
        ),
        if (_mathMode != null) ...[
          const SizedBox(height: 14),
          Text(
            switch (_mathMode!) {
              MathHomeworkMode.byGrade => '학년 · 과목',
              MathHomeworkMode.byConcept => '개념 영역',
              MathHomeworkMode.byCenter => '학습소 학년',
            },
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: _kLabelBlack,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            switch (_mathMode!) {
              MathHomeworkMode.byGrade =>
                '학년을 누르면 교과서 단원 순서대로 세부 진도를 고를 수 있어.',
              MathHomeworkMode.byConcept =>
                '영역을 누르면 개념별로 묶인 세부 진도를 고를 수 있어.',
              MathHomeworkMode.byCenter =>
                '학년을 누르면 새 학습소 단원을 고를 수 있어. 숙제는 새 학습소 화면에서 열려.',
            },
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
          ),
          const SizedBox(height: 6),
          for (final node in groups)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: node.id == _mathGroupId
                        ? accent
                        : const Color(0xFFD9D0C0),
                  ),
                ),
                leading: Icon(
                  node.id == _mathGroupId
                      ? Icons.check_circle
                      : Icons.menu_book_outlined,
                  color: node.id == _mathGroupId ? accent : Colors.black54,
                ),
                title: Text(
                  node.titleKo,
                  style: const TextStyle(color: _kLabelBlack),
                ),
                subtitle: Text(
                  '단원 ${node.children.length}개 · 세부 진도 ${node.leafIds.length}개'
                  '${_selectedIn(node) > 0 ? ' · ${_selectedIn(node)}개 선택' : ''}',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _busy
                    ? null
                    : () => setState(() {
                        if (_mathGroupId != node.id) {
                          _mathGroupId = node.id;
                          _selectedStageIds = {};
                        }
                        _error = null;
                        _step = 2;
                      }),
              ),
            ),
        ],
      ],
    );
  }

  Widget _selectedStageSummary() {
    final ids = _selectedStageIds.toList();
    if (ids.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3EF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFB8D4C8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '선택한 단원 ${ids.length}개',
            style: const TextStyle(
              color: Color(0xFF214D46),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: ids.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, index) {
                final id = ids[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2, right: 6),
                        child: Icon(
                          Icons.check_circle,
                          size: 15,
                          color: Color(0xFF438A6D),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          _leafTitles[id] ?? id,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF214D46),
                            fontSize: 12,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (ids.length > 8)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                '목록 안에서 스크롤할 수 있어.',
                style: TextStyle(fontSize: 11, color: Color(0xFF527066)),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      initialDate: _deadline ?? now.add(const Duration(days: 7)),
      helpText: '제출기한을 선택하세요',
    );
    if (!mounted || picked == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _deadline == null
          ? const TimeOfDay(hour: 23, minute: 59)
          : TimeOfDay.fromDateTime(_deadline!),
      helpText: '마감 시간을 선택하세요',
    );
    if (!mounted || time == null) return;
    setState(
      () => _deadline = DateTime(
        picked.year,
        picked.month,
        picked.day,
        time.hour,
        time.minute,
      ),
    );
  }

  String _formatDeadline(DateTime value) {
    return '${value.year}.${value.month.toString().padLeft(2, '0')}.${value.day.toString().padLeft(2, '0')} '
        '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
  }
}
