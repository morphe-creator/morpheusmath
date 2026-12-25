import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/homework_bulk_sender.dart';
import 'package:morpheusmath/features/social/data/teacher_roster_tags.dart';
import 'package:morpheusmath/features/social/domain/homework_bulk_plan.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/domain/homework_send_cost.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_grade_match.dart';
import 'package:morpheusmath/features/social/presentation/high_homework_version_notice.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';
import 'package:morpheusmath/features/social/presentation/math_homework_catalog.dart';

const _accent = Color(0xFF214D46);
const _paper = Color(0xFFF4F0E6);
const _line = Color(0xFFD9D0C0);
const _ink = Color(0xFF111111);
const _muted = Color(0xFF627168);

/// 앱 글꼴은 그대로 두고 숙제 시트와 같은 초록 계열 색만 입힌다.
ThemeData _bulkTheme(BuildContext context) {
  final base = Theme.of(context);
  return base.copyWith(
    colorScheme: ColorScheme.fromSeed(seedColor: _accent),
    scaffoldBackgroundColor: _paper,
    dialogTheme: base.dialogTheme.copyWith(backgroundColor: _paper),
  );
}

Widget _themed(BuildContext context, Widget child) =>
    Theme(data: _bulkTheme(context), child: child);

/// 단원 이름에 들어 있는 줄바꿈을 한 줄로.
String _oneLine(String s) => s.replaceAll(RegExp(r'\s*\n\s*'), ' ').trim();

/// 선생님 · 학생을 걸러 골라 학년에 맞는 숙제를 한꺼번에 보내는 화면.
///
/// 학년·반은 선생님이 학생마다 붙인다(선생님 기기에만 저장).
/// 보내기는 [HomeworkBulkSender] → [AssignmentRepository.assignHomeworkPlan]
/// (일괄 쓰기)로, 문서 모양은 기존 숙제 시트와 같다.
class TeacherBulkHomeworkScreen extends ConsumerStatefulWidget {
  const TeacherBulkHomeworkScreen({
    super.key,
    required this.students,
    required this.teacherUid,
    this.clock,
  });

  final List<FriendLink> students;
  final String teacherUid;

  /// 테스트용 현재 시각.
  final DateTime Function()? clock;

  @override
  ConsumerState<TeacherBulkHomeworkScreen> createState() =>
      _TeacherBulkHomeworkScreenState();
}

class _TeacherBulkHomeworkScreenState
    extends ConsumerState<TeacherBulkHomeworkScreen> {
  late final TeacherRosterTags _tagStore = TeacherRosterTags(
    ref.read(sharedPreferencesProvider),
    teacherUid: widget.teacherUid,
  );
  Map<String, ({SchoolGrade? grade, String group})> _tags = const {};
  Map<String, int> _openCounts = const {};

  RosterFilter _filter = const RosterFilter();
  final _search = TextEditingController();
  final Set<String> _selected = {};

  HomeworkSubject _subject = HomeworkSubject.math;
  List<HomeworkTreeNode> _subjectRoots = const [];
  Map<MathHomeworkMode, List<HomeworkTreeNode>> _mathRoots = const {};
  bool _loadingTree = false;
  int _treeVersion = 0;

  bool _perGrade = true;
  List<StagePick> _commonStages = const [];
  Map<SchoolGrade?, List<StagePick>> _stagesByGrade = const {};
  DateTime? _deadline;

  bool _busy = false;
  String? _error;

  DateTime get _now => widget.clock?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _tags = _tagStore.load();
    _loadOpenCounts();
    _loadTree();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadOpenCounts() async {
    try {
      final counts = await ref
          .read(homeworkBulkSenderProvider)
          .openHomeworkCounts();
      if (mounted) setState(() => _openCounts = counts);
    } catch (_) {
      // 숙제 개수를 못 읽어도 거르기·보내기는 그대로 쓴다.
    }
  }

  Future<void> _loadTree() async {
    final version = ++_treeVersion;
    final subject = _subject;
    setState(() {
      _loadingTree = true;
      _commonStages = const [];
      _stagesByGrade = const {};
      _error = null;
    });
    try {
      final roots = await HomeworkCurriculumTrees.forSubject(subject);
      final mathRoots = <MathHomeworkMode, List<HomeworkTreeNode>>{
        if (subject == HomeworkSubject.math)
          for (final mode in MathHomeworkMode.values)
            mode: MathHomeworkCatalog.rootsFor(mode),
      };
      if (!mounted || version != _treeVersion) return;
      setState(() {
        _subjectRoots = roots;
        _mathRoots = mathRoots;
        _loadingTree = false;
      });
    } catch (_) {
      if (!mounted || version != _treeVersion) return;
      setState(() {
        _loadingTree = false;
        _error = '단원 트리를 불러오지 못했어요. 과목을 다시 골라 주세요.';
      });
    }
  }

  List<RosterStudent> get _roster =>
      [
        for (final s in widget.students)
          RosterStudent(
            uid: s.uid,
            name: s.displayName,
            grade: _tags[s.uid]?.grade,
            group: _tags[s.uid]?.group ?? '',
            openHomework: _openCounts[s.uid] ?? 0,
            lastActiveAt: s.progress.updatedAt,
          ),
      ]..sort((a, b) {
        final g = compareGrades(a.grade, b.grade);
        return g != 0 ? g : a.name.compareTo(b.name);
      });

  List<RosterStudent> get _selectedStudents => [
    for (final s in _roster)
      if (_selected.contains(s.uid)) s,
  ];

  bool get _mixedGrades =>
      _selectedStudents.map((s) => s.grade).toSet().length > 1;

  bool get _useGradePlan => _perGrade && _mixedGrades;

  BulkHomeworkPlan _plan() {
    final deadline = _deadline ?? defaultHomeworkDeadline(_now);
    final students = _selectedStudents;
    if (_useGradePlan) {
      return BulkHomeworkPlan.byGrade(
        subject: _subject,
        students: students,
        stagesByGrade: _stagesByGrade,
        deadlineAt: deadline,
      );
    }
    final grades = students.map((s) => s.grade).toSet();
    final plan = BulkHomeworkPlan.same(
      subject: _subject,
      students: students,
      stages: _commonStages,
      deadlineAt: deadline,
    );
    if (grades.length != 1) return plan;
    // 한 학년만 골랐으면 그 학년 이름으로 보여 준다.
    final g = plan.groups.single;
    return BulkHomeworkPlan(
      subject: plan.subject,
      deadlineAt: plan.deadlineAt,
      groups: [
        BulkHomeworkGroup(
          grade: grades.single,
          label: gradeLabelKo(grades.single),
          studentUids: g.studentUids,
          stages: g.stages,
        ),
      ],
    );
  }

  // ───────────────────────── 학생 고르기 ─────────────────────────

  void _toggle(String uid, bool on) {
    setState(() {
      on ? _selected.add(uid) : _selected.remove(uid);
      _error = null;
    });
  }

  void _selectAllFiltered(List<RosterStudent> visible, bool on) {
    setState(() {
      for (final s in visible) {
        on ? _selected.add(s.uid) : _selected.remove(s.uid);
      }
      _error = null;
    });
  }

  void _selectGrade(SchoolGrade? grade) {
    setState(() {
      for (final s in _roster) {
        if (s.grade == grade) _selected.add(s.uid);
      }
      _error = null;
    });
  }

  Future<void> _editTags(RosterStudent s) async {
    final result = await showDialog<({SchoolGrade? grade, String group})>(
      context: context,
      builder: (ctx) => _themed(ctx, _TagDialog(student: s)),
    );
    if (result == null || !mounted) return;
    await _tagStore.save(s.uid, grade: result.grade, group: result.group);
    if (!mounted) return;
    setState(() => _tags = _tagStore.load());
  }

  // ───────────────────────── 숙제 고르기 ─────────────────────────

  ({List<HomeworkTreeNode> roots, bool matched}) _rootsFor(
    SchoolGrade? grade,
    MathHomeworkMode mode,
  ) {
    final base = _subject == HomeworkSubject.math
        ? (_mathRoots[mode] ?? const <HomeworkTreeNode>[])
        : _subjectRoots;
    return HomeworkGradeMatch.rootsFor(
      subject: _subject,
      grade: grade,
      subjectRoots: base,
      mathMode: mode,
      mathGradeRoots: _mathRoots[MathHomeworkMode.byGrade],
      mathModeRoots: base,
    );
  }

  Future<void> _pickStages({
    required String label,
    required SchoolGrade? grade,
    required bool gradeGroup,
  }) async {
    // 한 학년만 골랐으면 「모두 같은 숙제」도 그 학년 단원으로 좁힌다.
    var mode = MathHomeworkMode.byCenter;
    final current = gradeGroup
        ? (_stagesByGrade[grade] ?? const <StagePick>[])
        : _commonStages;
    var ids = {for (final s in current) s.stageId};
    final titles = {
      if (_subject == HomeworkSubject.math)
        for (final roots in _mathRoots.values)
          ...HomeworkCurriculumTrees.leafTitles(roots)
      else
        ...HomeworkCurriculumTrees.leafTitles(_subjectRoots),
      for (final s in current) s.stageId: s.titleKo,
    };
    final picked = await showDialog<Set<String>>(
      context: context,
      builder: (ctx) {
        final size = MediaQuery.sizeOf(ctx);
        return _themed(
          ctx,
          StatefulBuilder(
            builder: (ctx, setLocal) {
              final tree = _rootsFor(grade, mode);
              return Dialog(
                backgroundColor: _paper,
                insetPadding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: size.width * 0.86,
                  height: size.height * 0.86,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '$label · ${_subject.labelKo} 단원 고르기',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: _ink,
                          ),
                        ),
                        Text(
                          tree.matched
                              ? '$label에 맞는 단원만 보여 줘요.'
                              : '단원을 눌러 들어가 세부 진도를 체크해 주세요.',
                          style: const TextStyle(color: _muted, fontSize: 12),
                        ),
                        if (_subject == HomeworkSubject.math)
                          Wrap(
                            spacing: 6,
                            children: [
                              for (final option in const [
                                MathHomeworkMode.byCenter,
                                MathHomeworkMode.byGrade,
                                MathHomeworkMode.byConcept,
                              ])
                                ChoiceChip(
                                  key: ValueKey(
                                    'bulk-math-mode-${option.name}',
                                  ),
                                  label: Text(option.labelKo),
                                  selected: option == mode,
                                  onSelected: (_) =>
                                      setLocal(() => mode = option),
                                ),
                            ],
                          ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: HomeworkStageTreePicker(
                            key: ValueKey(mode),
                            roots: tree.roots,
                            selectedIds: ids,
                            onChanged: (next) => setLocal(() => ids = next),
                            rootLabel: tree.matched ? '$label 단원' : '단원 목록',
                            showUnitSelectAll: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              '${ids.length}개 선택',
                              style: const TextStyle(
                                color: _accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('취소'),
                            ),
                            const SizedBox(width: 6),
                            FilledButton(
                              key: const Key('bulk-stage-done'),
                              onPressed: () => Navigator.of(ctx).pop(ids),
                              child: const Text('이 단원으로'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    final stages = [
      for (final id in picked)
        StagePick(stageId: id, titleKo: titles[id] ?? id),
    ];
    setState(() {
      _error = null;
      if (gradeGroup) {
        _stagesByGrade = {..._stagesByGrade, grade: stages};
      } else {
        _commonStages = stages;
      }
    });
  }

  Future<void> _pickDeadline() async {
    final now = _now;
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

  static String _fmt(DateTime v) =>
      '${v.month}월 ${v.day}일 ${v.hour.toString().padLeft(2, '0')}:'
      '${v.minute.toString().padLeft(2, '0')}';

  // ───────────────────────── 보내기 ─────────────────────────

  Future<void> _review() async {
    if (_busy) return;
    if (_selected.isEmpty) {
      setState(() => _error = '학생을 한 명 이상 골라 주세요.');
      return;
    }
    final plan = _plan();
    final missing = plan.groupsMissingStages;
    if (missing.isNotEmpty) {
      setState(
        () => _error = missing.length == 1 && missing.first.grade == null
            ? '보낼 단원을 골라 주세요.'
            : '${missing.map((g) => g.label).join(', ')} 숙제를 골라 주세요.',
      );
      return;
    }
    if (!plan.deadlineAt.isAfter(_now)) {
      setState(() => _error = '제출기한을 현재 시각 이후로 설정해 주세요.');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => _themed(
        ctx,
        _ConfirmDialog(
          plan: plan,
          names: {for (final s in _roster) s.uid: s.name},
          costLine: HomeworkSendCost.previewKo(
            studentCount: plan.studentCount,
            teacherPaid: ref.read(homeworkBulkSenderProvider).teacherPaid,
          ),
          deadlineLabel: _fmt(plan.deadlineAt),
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final compatible = await confirmHighHomeworkRecipientVersion(
      context,
      stageIds: plan.groups.expand(
        (group) => group.stages.map((stage) => stage.stageId),
      ),
    );
    if (!compatible || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await ref.read(homeworkBulkSenderProvider).send(plan);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.of(context).pop(plan.assignmentCount);
  }

  // ───────────────────────── 화면 ─────────────────────────

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _bulkTheme(context),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: _paper,
          title: const Text(
            '숙제 일괄 전송',
            style: TextStyle(fontWeight: FontWeight.w800, color: _ink),
          ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final roster = _rosterCard();
              final plan = _planCard();
              if (c.maxWidth >= 720 || c.maxWidth > c.maxHeight * 1.3) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 3, child: roster),
                      const SizedBox(width: 14),
                      Expanded(flex: 2, child: plan),
                    ],
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 5, child: roster),
                    const SizedBox(height: 10),
                    Expanded(flex: 4, child: plan),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _frame({required Widget child, Key? key}) => Material(
    key: key,
    color: Colors.white.withValues(alpha: 0.7),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: _line),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );

  static const _label = TextStyle(
    fontWeight: FontWeight.w700,
    color: _ink,
    fontSize: 13,
  );

  Widget _rosterCard() {
    final roster = _roster;
    final now = _now;
    final visible = _filter.apply(roster, now);
    final grades = roster.map((s) => s.grade).toSet().toList()
      ..sort(compareGrades);
    final groups = {
      for (final s in roster)
        if (s.group.isNotEmpty) s.group,
    }.toList()..sort();
    final visibleSelected = visible.where((s) => _selected.contains(s.uid));
    final allState = visible.isEmpty || visibleSelected.isEmpty
        ? false
        : (visibleSelected.length == visible.length ? true : null);

    return _frame(
      key: const Key('bulk-roster'),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            sliver: SliverList.list(
              children: [
                TextField(
                  key: const Key('bulk-search'),
                  controller: _search,
                  onChanged: (v) =>
                      setState(() => _filter = _filter.copyWith(query: v)),
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search),
                    hintText: '학생 이름 찾기',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('학년', style: _label),
                    for (final g in grades)
                      FilterChip(
                        key: Key('bulk-filter-${g?.wire ?? 'none'}'),
                        label: Text(gradeLabelKo(g)),
                        visualDensity: VisualDensity.compact,
                        selected: g == null
                            ? _filter.includeNoGrade
                            : _filter.grades.contains(g),
                        onSelected: (on) => setState(() {
                          if (g == null) {
                            _filter = _filter.copyWith(includeNoGrade: on);
                          } else {
                            final next = {..._filter.grades};
                            on ? next.add(g) : next.remove(g);
                            _filter = _filter.copyWith(grades: next);
                          }
                        }),
                      ),
                  ],
                ),
                if (groups.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('반', style: _label),
                      ChoiceChip(
                        label: const Text('전체'),
                        visualDensity: VisualDensity.compact,
                        selected: _filter.group.isEmpty,
                        onSelected: (_) => setState(
                          () => _filter = _filter.copyWith(group: ''),
                        ),
                      ),
                      for (final g in groups)
                        ChoiceChip(
                          key: Key('bulk-class-$g'),
                          label: Text(g),
                          visualDensity: VisualDensity.compact,
                          selected: _filter.group == g,
                          onSelected: (_) => setState(
                            () => _filter = _filter.copyWith(group: g),
                          ),
                        ),
                    ],
                  ),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('상태', style: _label),
                    FilterChip(
                      key: const Key('bulk-filter-open'),
                      label: const Text('남은 숙제 있음'),
                      visualDensity: VisualDensity.compact,
                      selected: _filter.onlyOpenHomework,
                      onSelected: (on) => setState(
                        () => _filter = _filter.copyWith(onlyOpenHomework: on),
                      ),
                    ),
                    FilterChip(
                      key: const Key('bulk-filter-inactive'),
                      label: Text('${_filter.inactiveDays}일 넘게 쉼'),
                      visualDensity: VisualDensity.compact,
                      selected: _filter.onlyInactive,
                      onSelected: (on) => setState(
                        () => _filter = _filter.copyWith(onlyInactive: on),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('빠른 선택', style: _label),
                    for (final g in grades)
                      ActionChip(
                        key: Key('bulk-quick-${g?.wire ?? 'none'}'),
                        avatar: const Icon(Icons.group_add_outlined, size: 16),
                        label: Text(
                          '${gradeLabelKo(g)} 전체 '
                          '${roster.where((s) => s.grade == g).length}',
                        ),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _selectGrade(g),
                      ),
                  ],
                ),
                const Divider(height: 18),
                Row(
                  children: [
                    Checkbox(
                      key: const Key('bulk-select-all'),
                      tristate: true,
                      value: allState,
                      onChanged: visible.isEmpty
                          ? null
                          : (_) =>
                                _selectAllFiltered(visible, allState != true),
                    ),
                    Expanded(
                      child: Text(
                        '전체 선택 (보이는 ${visible.length}명)',
                        style: _label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '선택 ${_selected.length}명',
                      key: const Key('bulk-selected-count'),
                      style: const TextStyle(
                        color: _accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextButton(
                      onPressed: _selected.isEmpty
                          ? null
                          : () => setState(_selected.clear),
                      child: const Text('해제'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (visible.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  '조건에 맞는 학생이 없어요.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(4, 0, 8, 12),
              sliver: SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (context, i) => _studentRow(visible[i], now),
              ),
            ),
        ],
      ),
    );
  }

  String _activeLabel(DateTime? at, DateTime now) {
    if (at == null) return '접속 기록 없음';
    final days = now.difference(at).inDays;
    if (days <= 0) return '오늘 접속';
    return '$days일 전 접속';
  }

  Widget _studentRow(RosterStudent s, DateTime now) {
    final on = _selected.contains(s.uid);
    final meta = [
      gradeLabelKo(s.grade),
      if (s.group.isNotEmpty) s.group,
      '남은 숙제 ${s.openHomework}',
      _activeLabel(s.lastActiveAt, now),
    ].join(' · ');
    return ListTile(
      key: Key('bulk-student-${s.uid}'),
      dense: true,
      contentPadding: const EdgeInsets.only(left: 4),
      leading: Checkbox(
        value: on,
        onChanged: _busy ? null : (v) => _toggle(s.uid, v ?? false),
      ),
      title: Text(
        s.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Color(0xFF243B30),
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        meta,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: s.grade == null ? const Color(0xFFB0563A) : _muted,
          fontSize: 12,
        ),
      ),
      trailing: IconButton(
        key: Key('bulk-edit-${s.uid}'),
        tooltip: '학년·반 정하기',
        icon: const Icon(Icons.edit_outlined, size: 18, color: _muted),
        onPressed: _busy ? null : () => _editTags(s),
      ),
      onTap: _busy ? null : () => _toggle(s.uid, !on),
    );
  }

  Widget _planCard() {
    final selected = _selectedStudents;
    final byGrade = groupStudentsByGrade(selected);
    final mixed = _mixedGrades;
    final plan = _plan();
    final sender = ref.watch(homeworkBulkSenderProvider);
    final costLine = HomeworkSendCost.previewKo(
      studentCount: selected.length,
      teacherPaid: sender.teacherPaid,
    );

    final body = <Widget>[
      Text('받는 학생 ${selected.length}명', style: _label),
      const SizedBox(height: 4),
      if (selected.isEmpty)
        const Text(
          '왼쪽에서 학생을 골라 주세요. 「초3 전체」처럼 학년을 한 번에 고를 수 있어요.',
          style: TextStyle(color: _muted, fontSize: 12),
        )
      else
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final e in byGrade)
              Chip(
                visualDensity: VisualDensity.compact,
                label: Text('${gradeLabelKo(e.key)} ${e.value.length}명'),
              ),
          ],
        ),
      const SizedBox(height: 12),
      const Text('과목', style: _label),
      const SizedBox(height: 4),
      Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final s in HomeworkSubject.values)
            ChoiceChip(
              key: Key('bulk-subject-${s.wire}'),
              label: Text(s.labelKo),
              visualDensity: VisualDensity.compact,
              selected: _subject == s,
              onSelected: _busy
                  ? null
                  : (_) {
                      if (_subject == s) return;
                      setState(() => _subject = s);
                      _loadTree();
                    },
            ),
        ],
      ),
      if (mixed) ...[
        const SizedBox(height: 12),
        Wrap(
          key: const Key('bulk-mode'),
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final (value, icon, text) in const [
              (true, Icons.stairs_outlined, '학년별로 맞춰 보내기'),
              (false, Icons.groups_outlined, '모두 같은 숙제'),
            ])
              ChoiceChip(
                key: Key(value ? 'bulk-mode-grade' : 'bulk-mode-same'),
                avatar: Icon(icon, size: 16),
                label: Text(text),
                selected: _perGrade == value,
                onSelected: _busy
                    ? null
                    : (_) => setState(() {
                        _perGrade = value;
                        _error = null;
                      }),
              ),
          ],
        ),
      ],
      const SizedBox(height: 12),
      if (_loadingTree)
        const Center(child: CircularProgressIndicator())
      else if (selected.isNotEmpty)
        for (final g in plan.groups) _groupTile(g),
      const SizedBox(height: 6),
      OutlinedButton.icon(
        onPressed: _busy ? null : _pickDeadline,
        icon: const Icon(Icons.event),
        label: Text(
          _deadline == null
              ? '제출기한: 2일 뒤 자정 (바꾸기)'
              : '제출기한: ${_fmt(_deadline!)}',
        ),
      ),
      const SizedBox(height: 8),
      Text(
        costLine,
        style: const TextStyle(
          color: _accent,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            _error!,
            key: const Key('bulk-error'),
            style: const TextStyle(color: Colors.red),
          ),
        ),
    ];

    return _frame(
      key: const Key('bulk-plan'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              children: body,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: FilledButton.icon(
              key: const Key('bulk-send'),
              onPressed: _busy || selected.isEmpty ? null : _review,
              icon: _busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: Text(
                selected.isEmpty
                    ? '학생을 골라 주세요'
                    : '확인하고 보내기 · ${plan.studentCount}명',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupTile(BulkHomeworkGroup g) {
    final gradeGroup = _useGradePlan;
    final keyName = gradeGroup ? (g.grade?.wire ?? 'none') : 'all';
    final matched = _rootsFor(g.grade, MathHomeworkMode.byCenter).matched;
    final stages = g.stages;
    final preview = stages.isEmpty
        ? '아직 고르지 않았어요'
        : stages.length <= 2
        ? stages.map((s) => _oneLine(s.titleKo)).join(', ')
        : '${stages.take(2).map((s) => _oneLine(s.titleKo)).join(', ')} 외 ${stages.length - 2}개';
    final label = gradeGroup || g.grade != null ? g.label : '모두 같은 숙제';
    return Container(
      key: Key('bulk-group-$keyName'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      decoration: BoxDecoration(
        color: stages.isEmpty ? Colors.white : const Color(0xFFEAF3EF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: stages.isEmpty ? _line : const Color(0xFFB8D4C8),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label · ${g.studentUids.length}명',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: _accent,
                  ),
                ),
                Text(
                  preview,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: stages.isEmpty ? const Color(0xFFB0563A) : _muted,
                    fontSize: 12,
                  ),
                ),
                if (matched)
                  const Text(
                    '학년에 맞는 단원만 보여 줘요',
                    style: TextStyle(color: _muted, fontSize: 11),
                  ),
              ],
            ),
          ),
          TextButton.icon(
            key: Key('bulk-pick-$keyName'),
            onPressed: _busy || _loadingTree
                ? null
                : () => _pickStages(
                    label: gradeGroup || g.grade != null ? g.label : '모두',
                    grade: g.grade,
                    gradeGroup: gradeGroup,
                  ),
            icon: const Icon(Icons.checklist, size: 18),
            label: Text(stages.isEmpty ? '단원 고르기' : '바꾸기'),
          ),
        ],
      ),
    );
  }
}

/// 보내기 전 확인: 몇 명, 학년별로 무엇을 받는지.
const _confirmStageLines = 5;

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.plan,
    required this.names,
    required this.costLine,
    required this.deadlineLabel,
  });

  final BulkHomeworkPlan plan;
  final Map<String, String> names;
  final String costLine;
  final String deadlineLabel;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('bulk-confirm'),
      title: Text('${plan.studentCount}명에게 숙제 보내기'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${plan.subject.labelKo} · 숙제 ${plan.assignmentCount}건 · '
                '제출기한 $deadlineLabel',
                style: const TextStyle(color: _muted),
              ),
              const SizedBox(height: 10),
              for (final g in plan.groups)
                if (g.studentUids.isNotEmpty)
                  Container(
                    key: Key('bulk-confirm-${g.grade?.wire ?? g.label}'),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3EF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFB8D4C8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${g.label} 학생 ${g.studentUids.length}명',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: _accent,
                          ),
                        ),
                        Text(
                          g.studentUids.map((u) => names[u] ?? u).join(', '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: _muted),
                        ),
                        const SizedBox(height: 4),
                        for (final s in g.stages.take(_confirmStageLines))
                          Text(
                            '· ${_oneLine(s.titleKo)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: _ink),
                          ),
                        if (g.stages.length > _confirmStageLines)
                          Text(
                            '외 ${g.stages.length - _confirmStageLines}개 단원 · '
                            '학생마다 ${g.stages.length}건',
                            style: const TextStyle(fontSize: 12, color: _muted),
                          ),
                      ],
                    ),
                  ),
              Text(
                costLine,
                style: const TextStyle(
                  color: _accent,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('취소'),
        ),
        FilledButton.icon(
          key: const Key('bulk-confirm-send'),
          onPressed: () => Navigator.of(context).pop(true),
          icon: const Icon(Icons.send),
          label: const Text('보내기'),
        ),
      ],
    );
  }
}

/// 학생 한 명의 학년·반 정하기.
class _TagDialog extends StatefulWidget {
  const _TagDialog({required this.student});

  final RosterStudent student;

  @override
  State<_TagDialog> createState() => _TagDialogState();
}

class _TagDialogState extends State<_TagDialog> {
  late SchoolGrade? _grade = widget.student.grade;
  late final _group = TextEditingController(text: widget.student.group);

  @override
  void dispose() {
    _group.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.student.name} 학년·반'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('학년', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final g in SchoolGrade.values)
                    ChoiceChip(
                      key: Key('bulk-tag-grade-${g.wire}'),
                      label: Text(g.labelKo),
                      selected: _grade == g,
                      onSelected: (_) => setState(() => _grade = g),
                    ),
                  ChoiceChip(
                    key: const Key('bulk-tag-grade-none'),
                    label: const Text(noGradeLabelKo),
                    selected: _grade == null,
                    onSelected: (_) => setState(() => _grade = null),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('bulk-tag-group'),
                controller: _group,
                maxLength: 20,
                decoration: const InputDecoration(
                  labelText: '반·모둠 (선택)',
                  hintText: '예: 2반, 토요반',
                ),
              ),
              const Text(
                '학년·반은 이 기기에만 저장돼요. 학생에게는 보이지 않아요.',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        FilledButton(
          key: const Key('bulk-tag-save'),
          onPressed: () =>
              Navigator.of(context).pop((grade: _grade, group: _group.text)),
          child: const Text('저장'),
        ),
      ],
    );
  }
}
