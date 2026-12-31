import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_developer_preview_sample.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:morpheusmath/features/guardian_report/data/wrong_check_collector.dart';
import 'package:morpheusmath/features/guardian_report/data/wrong_check_share_sync.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/teacher_roster_tags.dart';
import 'package:morpheusmath/features/social/domain/homework_bulk_plan.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _navy = Color(0xFF1D3557);
const _bg = Color(0xFFF6F3EC);
const _line = Color(0xFFD6D0C2);

/// 오답 체크 대상 한 명(선생님의 담당 학생 또는 보호자의 자녀).
class WrongCheckLearner {
  const WrongCheckLearner({
    required this.id,
    required this.name,
    required this.gradeLabel,
    required this.gradeOrder,
    required this.localRecords,
    this.unavailableReason,
    this.progress,
    this.remoteUid,
    this.inviteCode,
  });

  final String id;
  final String name;

  /// '중1' 등. 모르면 '학년 미확인'.
  final String gradeLabel;
  final int gradeOrder;

  /// 이 기기에 저장된 오답노트가 이 학습자의 기록인지.
  final bool localRecords;

  /// 문항별 오답을 볼 수 없을 때의 이유.
  final String? unavailableReason;
  final ProgressSummary? progress;
  final String? remoteUid;
  final String? inviteCode;

  WrongCheckLearner copyWith({ProgressSummary? progress}) => WrongCheckLearner(
        id: id,
        name: name,
        gradeLabel: gradeLabel,
        gradeOrder: gradeOrder,
        localRecords: localRecords,
        unavailableReason: unavailableReason,
        progress: progress ?? this.progress,
        remoteUid: remoteUid,
        inviteCode: inviteCode,
      );
}

int wrongCheckGradeOrder(String? gradeId) {
  const order = [
    'e1', 'e2', 'e3', 'e4', 'e5', 'e6', //
    'm1', 'm2', 'm3', 'h1', 'h2', 'h3',
  ];
  final i = order.indexOf(gradeId ?? '');
  return i < 0 ? 99 : i;
}

String _gradeLabelOf(String? gradeId) {
  final g = LearnerGradeChoice.tryParse(gradeId);
  if (g == null || g == LearnerGradeChoice.none) return '학년 미확인';
  return g.labelKo;
}

/// 선생님: 담당 학생 목록을 오답 체크 대상으로 바꾼다.
///
/// 학년은 선생님이 학생관리에서 붙인 학년 표시를 먼저 쓰고, 없으면 입학시험 기록의 학년.
/// 문항별 오답노트는 이 기기 기록의 소유 계정이 그 학생일 때만 그 학생의 것으로 본다.
List<WrongCheckLearner> teacherWrongCheckLearners({
  required List<TeacherReportStudent> students,
  required SharedPreferences prefs,
  String? currentUid,
}) {
  Map<String, ({SchoolGrade? grade, String group})> tags = const {};
  final teacherUid = currentUid?.trim() ?? '';
  if (teacherUid.isNotEmpty) {
    try {
      tags = TeacherRosterTags(prefs, teacherUid: teacherUid).load();
    } catch (_) {
      tags = const {};
    }
  }
  final owner = localProgressOwnerUid(prefs);
  return [
    for (final s in students)
      () {
        final tagGrade = tags[s.uid]?.grade?.wire;
        final gradeId = tagGrade ?? s.grade?.id;
        final local = owner != null && owner == s.uid;
        return WrongCheckLearner(
          id: 'teacher-${s.uid}',
          name: s.name,
          gradeLabel: _gradeLabelOf(gradeId),
          gradeOrder: wrongCheckGradeOrder(gradeId),
          localRecords: local,
          progress: s.progress,
          remoteUid: s.uid,
          unavailableReason: local
              ? null
              : '서버에 올라온 학생 오답을 아직 불러오지 못했어요.',
        );
      }(),
  ];
}

/// 보호자: 연결된 자녀 목록을 오답 체크 대상으로 바꾼다.
///
/// 「현재 기기 학습 기록 연동」 자녀만 이 기기의 오답노트를 그 자녀의 기록으로 본다.
List<WrongCheckLearner> parentWrongCheckLearners(
  List<GuardianChildProfile> children,
) {
  return [
    for (final c in children)
      () {
        final sample = isDeveloperGuardianSampleChild(c);
        final local = c.isLocalDevice && !sample;
        final remote = !local &&
            ((c.remoteUid ?? '').trim().isNotEmpty ||
                (c.inviteCode ?? '').trim().isNotEmpty);
        String? reason;
        if (!local) {
          reason = sample
              ? '이 자녀의 오답 기록이 아직 없어요.'
              : remote
                  ? '서버에 올라온 자녀 오답을 아직 불러오지 못했어요.'
                  : '현재 기기 연동 또는 모페스쿨 아이디코드를 연결하면 학습 기록을 불러와요.';
        }
        final gradeId =
            c.grade == LearnerGradeChoice.none ? null : c.grade.id;
        return WrongCheckLearner(
          id: c.id,
          name: c.name,
          gradeLabel: _gradeLabelOf(gradeId),
          gradeOrder: wrongCheckGradeOrder(gradeId),
          localRecords: local,
          unavailableReason: reason,
          remoteUid: remote ? c.remoteUid : null,
          inviteCode: remote ? c.inviteCode : null,
        );
      }(),
  ];
}

class _ProblemGroup {
  _ProblemGroup(this.problem);

  final WrongCheckProblem problem;
  final List<String> learnerNames = [];
}

class _WeakGroup {
  _WeakGroup(this.unit);

  final WrongCheckWeakUnit unit;
  final List<String> learnerNames = [];
}

/// 선생님 「학생 오답 체크하기」 · 보호자 「자녀 오답 체크하기」 화면.
///
/// 선생님은 담당 학생을 학년별로, 보호자는 자녀별로 틀린 문제를 모아 본다.
/// 문제와 유형을 골라 두면 시험 대비용 선택 목록으로 정리해 볼 수 있다.
/// 숙제나 메시지는 보내지 않고, 저장된 기록도 바꾸지 않는다.
class WrongCheckScreen extends ConsumerStatefulWidget {
  const WrongCheckScreen({
    super.key,
    required this.teacherMode,
    required this.learners,
    this.initialLearnerId,
    this.localProblemsOverride,
    this.remoteLoaderOverride,
    this.viewerUidOverride,
  });

  final bool teacherMode;
  final List<WrongCheckLearner> learners;
  final String? initialLearnerId;

  /// 테스트용: 이 기기 오답노트 대신 쓸 목록.
  final List<WrongCheckProblem>? localProblemsOverride;

  /// 테스트용: 서버 공유 오답 조회 대신 쓸 함수.
  final Future<WrongCheckRemoteResult> Function(WrongCheckLearner learner)?
      remoteLoaderOverride;

  /// 테스트용: 현재 로그인한 보호자 uid.
  final String? viewerUidOverride;

  @override
  ConsumerState<WrongCheckScreen> createState() => _WrongCheckScreenState();
}

class _WrongCheckScreenState extends ConsumerState<WrongCheckScreen> {
  late List<WrongCheckLearner> _learners = widget.learners;
  List<WrongCheckProblem> _local = const [];
  bool _loading = true;

  /// 학습자 id → 서버에서 읽은 공유 오답.
  final Map<String, List<WrongCheckProblem>> _remote = {};

  /// 학습자 id → 서버 오답을 보여 줄 수 없을 때의 안내.
  final Map<String, String> _remoteReason = {};

  /// 보호자 열람 승인을 기다리는 자녀 id → 자녀 uid.
  final Map<String, String> _needsApproval = {};
  final Set<String> _requested = {};

  /// 선생님: 선택한 학년 이름. 보호자: 선택한 자녀 id.
  String? _selected;
  String? _subjectFilter;

  final Set<String> _pickedProblems = {};
  final Set<String> _pickedTypes = {};
  final Set<String> _pickedWeak = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = ref.read(sharedPreferencesProvider);
    _local = widget.localProblemsOverride ??
        await LocalWrongCheckCollector(prefs).collectResolved();

    // 보호자 원격 자녀: 동기화된 진도 요약을 불러와 낮은 점수 단원을 참고로 보여 준다.
    if (!widget.teacherMode) {
      CloudSyncService? cloud;
      try {
        cloud = ref.read(cloudSyncServiceProvider);
      } catch (_) {
        cloud = null;
      }
      if (cloud != null && cloud.isCloudAvailable) {
        final next = <WrongCheckLearner>[];
        for (final l in _learners) {
          if (l.localRecords || l.progress != null) {
            next.add(l);
            continue;
          }
          try {
            final uid = (l.remoteUid ?? '').trim();
            final code = (l.inviteCode ?? '').trim();
            CloudUserProfile? profile;
            if (uid.isNotEmpty) {
              profile = await cloud.fetchUser(uid);
            } else if (code.isNotEmpty) {
              profile = await cloud.fetchByInviteCodeOrEmail(code);
            }
            next.add(profile == null ? l : l.copyWith(progress: profile.progress));
          } catch (_) {
            next.add(l);
          }
        }
        _learners = next;
      }
    }

    await _loadRemote();

    if (widget.teacherMode) {
      final grades = _gradeLabels();
      final initial = widget.initialLearnerId == null
          ? null
          : _learners
              .where((l) => l.id == widget.initialLearnerId)
              .map((l) => l.gradeLabel)
              .firstOrNull;
      _selected = initial ?? (grades.isEmpty ? null : grades.first);
    } else {
      final initial = widget.initialLearnerId;
      _selected = initial != null && _learners.any((l) => l.id == initial)
          ? initial
          : (_learners.isEmpty ? null : _learners.first.id);
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }


  String? _viewerUid() {
    final o = widget.viewerUidOverride;
    if (o != null) return o;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  /// 이 기기 기록이 아닌 학생·자녀의 서버 공유 오답을 읽는다.
  Future<void> _loadRemote() async {
    _remote.clear();
    _remoteReason.clear();
    _needsApproval.clear();
    final override = widget.remoteLoaderOverride;
    WrongCheckShareReader? reader;
    if (override == null) {
      try {
        final cloud = ref.read(cloudSyncServiceProvider);
        if (!cloud.isCloudAvailable) return;
        reader = WrongCheckShareReader(FirebaseFirestore.instance);
      } catch (_) {
        return;
      }
    }
    final viewer = _viewerUid();
    for (final l in _learners) {
      if (l.localRecords) continue;
      if (!widget.teacherMode &&
          (l.remoteUid ?? '').trim().isEmpty &&
          (l.inviteCode ?? '').trim().isEmpty) {
        continue;
      }
      WrongCheckRemoteResult result;
      try {
        if (override != null) {
          result = await override(l);
        } else {
          var uid = (l.remoteUid ?? '').trim();
          if (uid.isEmpty && !widget.teacherMode) {
            uid = await reader!.uidForInviteCode(l.inviteCode ?? '') ?? '';
          }
          if (uid.isEmpty) {
            _remoteReason[l.id] = '연결된 계정을 찾지 못했어요.';
            continue;
          }
          _resolvedUid[l.id] = uid;
          result = await reader!.read(
            uid,
            teacherMode: widget.teacherMode,
            viewerUid: viewer,
          );
        }
      } catch (_) {
        result =
            const WrongCheckRemoteResult(WrongCheckRemoteStatus.unavailable);
      }
      switch (result.status) {
        case WrongCheckRemoteStatus.ok:
          _remote[l.id] = result.problems;
        case WrongCheckRemoteStatus.notUploaded:
          _remoteReason[l.id] =
              '아직 올라온 오답이 없어요. 학생 기기에서 앱을 한 번 열면 오답이 올라와요.';
        case WrongCheckRemoteStatus.needsApproval:
          _needsApproval[l.id] = _resolvedUid[l.id] ?? '';
          _remoteReason[l.id] = _requested.contains(l.id)
              ? '자녀 기기에서 보호자 열람 허용을 기다리고 있어요. 자녀가 앱을 열고 허용하면 오답이 보여요.'
              : '자녀의 오답을 보려면 자녀 기기에서 보호자 열람을 허용해야 해요.';
        case WrongCheckRemoteStatus.notLinked:
          _remoteReason[l.id] =
              '학생과의 연결이 끊겼거나, 오답 공유 준비가 아직 서버에 반영되지 않았어요.';
        case WrongCheckRemoteStatus.unavailable:
          _remoteReason[l.id] =
              '서버의 오답을 불러오지 못했어요. 로그인·인터넷 연결을 확인하거나, 오답 공유 설정이 서버에 반영된 뒤 다시 볼 수 있어요.';
      }
    }
  }

  final Map<String, String> _resolvedUid = {};

  Future<void> _requestAccess(WrongCheckLearner l) async {
    final viewer = _viewerUid();
    var uid = _needsApproval[l.id] ?? '';
    if (uid.isEmpty) uid = _resolvedUid[l.id] ?? '';
    if (viewer == null || viewer.isEmpty || uid.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('로그인·온라인 연결 후 요청할 수 있어요.')),
      );
      return;
    }
    if (FamilyAccessPolicy.isRestrictedAge &&
        !FamilyAccessPolicy.onlineDataAllowedFor(viewer)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('보호자 동의가 계정에 연결된 뒤 요청할 수 있어요.')),
      );
      return;
    }
    var ok = false;
    try {
      ok = await WrongCheckShareReader(FirebaseFirestore.instance)
          .requestGuardianAccess(
        studentUid: uid,
        guardianUid: viewer,
        guardianName: '보호자',
      );
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      if (ok) {
        _requested.add(l.id);
        _remoteReason[l.id] =
            '자녀 기기에서 보호자 열람 허용을 기다리고 있어요. 자녀가 앱을 열고 허용하면 오답이 보여요.';
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? '자녀에게 열람 요청을 보냈어요.'
          : '요청을 보내지 못했어요. 오답 공유 설정이 서버에 반영된 뒤 다시 시도해 주세요.'),
    ));
  }

  List<String> _gradeLabels() {
    final seen = <String, int>{};
    for (final l in _learners) {
      seen[l.gradeLabel] = l.gradeOrder;
    }
    final list = seen.keys.toList()
      ..sort((a, b) => seen[a]!.compareTo(seen[b]!));
    return list;
  }

  List<WrongCheckLearner> get _scopeLearners {
    if (widget.teacherMode) {
      return [for (final l in _learners) if (l.gradeLabel == _selected) l];
    }
    return [for (final l in _learners) if (l.id == _selected) l];
  }

  String get _scopeKey => '${widget.teacherMode ? 'g' : 'c'}:${_selected ?? ''}';

  @override
  Widget build(BuildContext context) {
    final title = widget.teacherMode ? '학생 오답 체크하기' : '자녀 오답 체크하기';
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: _navy),
        scaffoldBackgroundColor: _bg,
      ),
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _navy,
          foregroundColor: Colors.white,
          toolbarHeight: 46,
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16.5),
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _learners.isEmpty
                ? Center(
                    child: Text(
                      widget.teacherMode
                          ? '등록된 담당 학생이 없어요.\n학생관리에서 학생을 연결하면 오답을 모아 볼 수 있어요.'
                          : '등록된 자녀가 없어요.\n자녀를 연결하면 오답을 모아 볼 수 있어요.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF475569)),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, c) {
                      final narrow = c.maxWidth < 620;
                      final side = _buildSideList();
                      final main = _buildMain();
                      if (narrow) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(height: 64, child: side),
                            const Divider(height: 1, color: _line),
                            Expanded(child: main),
                            _buildBottomBar(),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(width: 168, child: side),
                                const VerticalDivider(width: 1, color: _line),
                                Expanded(child: main),
                              ],
                            ),
                          ),
                          _buildBottomBar(),
                        ],
                      );
                    },
                  ),
      ),
    );
  }

  Widget _buildSideList() {
    final items = <({String key, String label, String sub})>[];
    if (widget.teacherMode) {
      for (final g in _gradeLabels()) {
        final n = _learners.where((l) => l.gradeLabel == g).length;
        items.add((key: g, label: g, sub: '학생 $n명'));
      }
    } else {
      for (final l in _learners) {
        items.add((key: l.id, label: l.name, sub: l.gradeLabel));
      }
    }
    return Container(
      color: const Color(0xFFEFEAE0),
      child: LayoutBuilder(
        builder: (context, c) {
          // 세로 화면에서는 선택 목록이 위쪽의 넓고 낮은 띠에 놓이므로 가로로 늘어놓는다.
          final horizontal = c.maxWidth > c.maxHeight;
          final children = [
            if (!horizontal)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                child: Text(
                  widget.teacherMode ? '학년별' : '자녀별',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
            for (final it in items)
              Padding(
                padding: horizontal
                    ? const EdgeInsets.symmetric(horizontal: 4, vertical: 6)
                    : const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: _SideTile(
                  key: ValueKey('wrong-check-side-${it.key}'),
                  label: it.label,
                  sub: it.sub,
                  selected: _selected == it.key,
                  onTap: () => setState(() {
                    _selected = it.key;
                    _subjectFilter = null;
                  }),
                ),
              ),
          ];
          if (horizontal) {
            return ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              children: children,
            );
          }
          return ListView(children: children);
        },
      ),
    );
  }

  Widget _buildMain() {
    final scope = _scopeLearners;
    final groups = <String, _ProblemGroup>{};
    final weak = <String, _WeakGroup>{};
    final unavailable = <WrongCheckLearner>[];
    for (final l in scope) {
      final remote = _remote[l.id];
      if (l.localRecords || remote != null) {
        for (final p in l.localRecords ? _local : remote!) {
          final g = groups.putIfAbsent(p.key, () => _ProblemGroup(p));
          if (!g.learnerNames.contains(l.name)) g.learnerNames.add(l.name);
        }
      } else {
        unavailable.add(l);
        for (final u in weakUnitsFromProgress(l.progress)) {
          final g = weak.putIfAbsent(u.key, () => _WeakGroup(u));
          if (!g.learnerNames.contains(l.name)) g.learnerNames.add(l.name);
        }
      }
    }
    final problems = groups.values.toList()
      ..sort((a, b) {
        final byCount = b.learnerNames.length.compareTo(a.learnerNames.length);
        if (byCount != 0) return byCount;
        final at = (b.problem.at ?? DateTime(2000))
            .compareTo(a.problem.at ?? DateTime(2000));
        if (at != 0) return at;
        return a.problem.typeTitle.compareTo(b.problem.typeTitle);
      });

    final subjects = <String>{for (final g in problems) g.problem.subjectKo}
        .toList()
      ..sort();
    final visible = [
      for (final g in problems)
        if (_subjectFilter == null || g.problem.subjectKo == _subjectFilter) g,
    ];

    // 자주 틀린 유형: 틀린 문제 수 × 틀린 학생 수 순.
    final typeStats = <String, ({String subject, String title, int problems, int hits})>{};
    for (final g in problems) {
      final k = g.problem.typeKey;
      final prev = typeStats[k];
      typeStats[k] = (
        subject: g.problem.subjectKo,
        title: g.problem.typeTitle,
        problems: (prev?.problems ?? 0) + 1,
        hits: (prev?.hits ?? 0) + g.learnerNames.length,
      );
    }
    final types = typeStats.entries.toList()
      ..sort((a, b) {
        final h = b.value.hits.compareTo(a.value.hits);
        if (h != 0) return h;
        return b.value.problems.compareTo(a.value.problems);
      });
    final weakList = weak.values.toList()
      ..sort((a, b) {
        final n = b.learnerNames.length.compareTo(a.learnerNames.length);
        if (n != 0) return n;
        return a.unit.score.compareTo(b.unit.score);
      });

    final scopeTitle = widget.teacherMode
        ? '${_selected ?? ''} · 학생 ${scope.length}명'
        : scope.isEmpty
            ? ''
            : '${scope.first.name} (${scope.first.gradeLabel})';

    return ListView(
      key: const ValueKey('wrong-check-main-list'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      children: [
        Text(
          scopeTitle,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
        const SizedBox(height: 6),
        if (widget.teacherMode && scope.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final l in scope)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    backgroundColor:
                        l.localRecords ? const Color(0xFFDCFCE7) : Colors.white,
                    side: const BorderSide(color: _line),
                    label: Text(
                      l.localRecords ? '${l.name} · 이 기기 기록' : l.name,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  ),
              ],
            ),
          ),
        if (unavailable.isNotEmpty)
          Container(
            key: const ValueKey('wrong-check-unavailable'),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Text(
              [
                for (final l in unavailable)
                  widget.teacherMode
                      ? '${l.name}: ${_remoteReason[l.id] ?? l.unavailableReason ?? ''}'
                      : (_remoteReason[l.id] ?? l.unavailableReason ?? ''),
              ].join('\n'),
              style: const TextStyle(
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E3A8A),
              ),
            ),
          ),
        if (!widget.teacherMode)
          for (final l in unavailable)
            if (_needsApproval.containsKey(l.id) && !_requested.contains(l.id))
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton.icon(
                    key: ValueKey('wrong-check-request-${l.id}'),
                    onPressed: () => _requestAccess(l),
                    icon: const Icon(Icons.lock_open_rounded, size: 18),
                    label: const Text('자녀에게 오답 열람 요청'),
                  ),
                ),
              ),
        if (problems.isNotEmpty) ...[
          _SectionTitle(
            icon: Icons.leaderboard_rounded,
            text: widget.teacherMode ? '자주 틀린 유형' : '많이 틀린 유형',
          ),
          _cardGrid(context, [
            for (final t in types.take(8))
              _TypeRow(
              key: ValueKey('wrong-check-type-${t.key}'),
              subject: t.value.subject,
              title: t.value.title,
              detail: widget.teacherMode
                  ? '오답 ${t.value.problems}문제 · 틀린 횟수 ${t.value.hits}'
                  : '오답 ${t.value.problems}문제',
              selected: _pickedTypes.contains('$_scopeKey|${t.key}'),
              onChanged: (v) => setState(() {
                final k = '$_scopeKey|${t.key}';
                if (v) {
                  _pickedTypes.add(k);
                } else {
                  _pickedTypes.remove(k);
                }
              }),
              ),
          ]),
          const SizedBox(height: 8),
          _SectionTitle(
            icon: Icons.rule_rounded,
            text: '틀린 문제 ${problems.length}개',
          ),
          if (subjects.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: const Text('전체'),
                    visualDensity: VisualDensity.compact,
                    selected: _subjectFilter == null,
                    onSelected: (_) => setState(() => _subjectFilter = null),
                  ),
                  for (final s in subjects)
                    ChoiceChip(
                      label: Text(s),
                      visualDensity: VisualDensity.compact,
                      selected: _subjectFilter == s,
                      onSelected: (_) => setState(() => _subjectFilter = s),
                    ),
                ],
              ),
            ),
          _cardGrid(context, [
            for (final g in visible)
              _ProblemCard(
              key: ValueKey('wrong-check-problem-${g.problem.key}'),
              group: g,
              teacherMode: widget.teacherMode,
              selected:
                  _pickedProblems.contains('$_scopeKey|${g.problem.key}'),
              onChanged: (v) => setState(() {
                final k = '$_scopeKey|${g.problem.key}';
                if (v) {
                  _pickedProblems.add(k);
                } else {
                  _pickedProblems.remove(k);
                }
              }),
              ),
          ]),
        ] else if (unavailable.length < scope.length || scope.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Text(
              '저장된 오답이 없어요.',
              key: ValueKey('wrong-check-empty'),
              style: TextStyle(color: Color(0xFF475569)),
            ),
          ),
        if (weakList.isNotEmpty) ...[
          const SizedBox(height: 8),
          _SectionTitle(
            icon: Icons.insights_rounded,
            text: '참고: 동기화된 단원 기록 중 $kWrongCheckWeakScore점 미만 단원',
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Text(
              '문항별 오답이 아니라 단원 최고 점수 기록이에요. 시험 대비 유형을 고를 때 참고하세요.',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
            ),
          ),
          _cardGrid(context, [
            for (final w in weakList)
              _TypeRow(
              key: ValueKey('wrong-check-weak-${w.unit.key}'),
              subject: w.unit.subjectKo,
              title: w.unit.titleKo,
              detail: widget.teacherMode
                  ? '최고 ${w.unit.score}점 · ${w.learnerNames.length}명 (${w.learnerNames.join(', ')})'
                  : '최고 ${w.unit.score}점',
              selected: _pickedWeak.contains('$_scopeKey|${w.unit.key}'),
              onChanged: (v) => setState(() {
                final k = '$_scopeKey|${w.unit.key}';
                if (v) {
                  _pickedWeak.add(k);
                } else {
                  _pickedWeak.remove(k);
                }
              }),
              ),
          ]),
        ],
      ],
    );
  }


  /// 가로 화면에서는 카드를 왼쪽→오른쪽 2열로, 세로 화면에서는 1열로 쌓는다.
  /// 각 카드 높이는 내용에 맞추고, 홀수로 남는 마지막 카드는 한 칸 너비만 쓴다.
  Widget _cardGrid(BuildContext context, List<Widget> cards) {
    final size = MediaQuery.sizeOf(context);
    final twoColumns = size.width > size.height && size.width >= 560;
    if (!twoColumns) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: cards,
      );
    }
    const gap = 8.0;
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += 2) {
      rows.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: cards[i]),
          const SizedBox(width: gap),
          Expanded(
            child: i + 1 < cards.length ? cards[i + 1] : const SizedBox(),
          ),
        ],
      ));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  int get _pickedCount =>
      _pickedProblems.length + _pickedTypes.length + _pickedWeak.length;

  Widget _buildBottomBar() {
    return Material(
      color: Colors.white,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: _line)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '선택: 문제 ${_pickedProblems.length} · 유형 ${_pickedTypes.length + _pickedWeak.length}',
                key: const ValueKey('wrong-check-picked-count'),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: _navy,
                ),
              ),
            ),
            if (_pickedCount > 0)
              TextButton(
                onPressed: () => setState(() {
                  _pickedProblems.clear();
                  _pickedTypes.clear();
                  _pickedWeak.clear();
                }),
                child: const Text('선택 해제'),
              ),
            const SizedBox(width: 6),
            FilledButton.icon(
              key: const ValueKey('wrong-check-selection-btn'),
              onPressed: _pickedCount == 0 ? null : _showSelection,
              style: FilledButton.styleFrom(
                backgroundColor: _navy,
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.playlist_add_check_rounded, size: 18),
              label: const Text('시험 대비 선택 목록'),
            ),
          ],
        ),
      ),
    );
  }

  String _scopeLabelOf(String scopedKey) {
    final scope = scopedKey.split('|').first;
    final value = scope.substring(2);
    if (widget.teacherMode) return value;
    for (final l in _learners) {
      if (l.id == value) return l.name;
    }
    return value;
  }

  void _showSelection() {
    final lines = <({String scope, String kind, String text})>[];
    final allProblems = <String, WrongCheckProblem>{
      for (final p in _local) p.key: p,
    };
    for (final k in _pickedProblems) {
      final idx = k.indexOf('|', k.indexOf(':') + 1);
      final problemKey = k.substring(idx + 1);
      final p = allProblems[problemKey];
      lines.add((
        scope: _scopeLabelOf(k),
        kind: '문제',
        text: p == null
            ? problemKey
            : '[${p.subjectKo} · ${p.typeTitle}] ${p.question.replaceAll('\n', ' ')}',
      ));
    }
    for (final k in _pickedTypes) {
      final idx = k.indexOf('|', k.indexOf(':') + 1);
      final typeKey = k.substring(idx + 1);
      WrongCheckProblem? hit;
      for (final p in _local) {
        if (p.typeKey == typeKey) {
          hit = p;
          break;
        }
      }
      lines.add((
        scope: _scopeLabelOf(k),
        kind: '유형',
        text: hit == null ? typeKey : '${hit.subjectKo} · ${hit.typeTitle}',
      ));
    }
    for (final k in _pickedWeak) {
      final idx = k.indexOf('|', k.indexOf(':') + 1);
      final weakKey = k.substring(idx + 1);
      var text = weakKey;
      for (final l in _learners) {
        for (final u in weakUnitsFromProgress(l.progress)) {
          if (u.key == weakKey) text = '${u.subjectKo} · ${u.titleKo}';
        }
      }
      lines.add((scope: _scopeLabelOf(k), kind: '단원', text: text));
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('wrong-check-selection-dialog'),
        title: const Text('시험 대비 선택 목록'),
        content: SizedBox(
          width: 520,
          child: ListView(
            shrinkWrap: true,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  '고른 문제와 유형이에요. 나중에 이 목록으로 시험을 만들 때 쓸 수 있어요.',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF475569)),
                ),
              ),
              for (var i = 0; i < lines.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(right: 6, top: 1),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFEAE0),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${lines[i].scope} · ${lines[i].kind}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      Expanded(
                        child: elemMathText(
                          lines[i].text,
                          style: const TextStyle(fontSize: 13, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }
}

class _SideTile extends StatelessWidget {
  const _SideTile({
    super.key,
    required this.label,
    required this.sub,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _navy : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : _navy,
                ),
              ),
              Text(
                sub,
                style: TextStyle(
                  fontSize: 11,
                  color: selected ? Colors.white70 : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: _navy),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({
    super.key,
    required this.subject,
    required this.title,
    required this.detail,
    required this.selected,
    required this.onChanged,
  });

  final String subject;
  final String title;
  final String detail;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? const Color(0xFFFFF7E0) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected ? const Color(0xFFE0B84C) : _line,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: CheckboxListTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        controlAffinity: ListTileControlAffinity.leading,
        value: selected,
        onChanged: (v) => onChanged(v ?? false),
        title: Text(
          '$subject · $title',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(detail, style: const TextStyle(fontSize: 11.5)),
        ),
      ),
    );
  }
}

class _ProblemCard extends StatelessWidget {
  const _ProblemCard({
    super.key,
    required this.group,
    required this.teacherMode,
    required this.selected,
    required this.onChanged,
  });

  final _ProblemGroup group;
  final bool teacherMode;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = group.problem;
    final names = group.learnerNames;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFFFF7E0) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? const Color(0xFFE0B84C) : _line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => onChanged(!selected),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 10, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: selected,
                visualDensity: VisualDensity.compact,
                onChanged: (v) => onChanged(v ?? false),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 3,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${p.subjectKo} · ${p.typeTitle}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF475569),
                          ),
                        ),
                        if (teacherMode)
                          Container(
                            key: ValueKey('wrong-check-count-${p.key}'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: names.length >= 2
                                  ? const Color(0xFFFEE2E2)
                                  : const Color(0xFFEFEAE0),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${names.length}명 틀림 · ${names.join(', ')}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: names.length >= 2
                                    ? const Color(0xFFB91C1C)
                                    : const Color(0xFF475569),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    elemMathText(
                      p.question,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.4,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    if (p.choices.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: elemMathText(
                          [
                            for (var i = 0; i < p.choices.length; i++)
                              '${const ['①', '②', '③', '④', '⑤', '⑥'][i < 6 ? i : 5]} ${p.choices[i]}',
                          ].join('   '),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    if (p.answer.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '정답: ',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF15803D),
                              ),
                            ),
                            Expanded(
                              child: elemMathText(
                                p.answer,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF15803D),
                                ),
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
        ),
      ),
    );
  }
}
