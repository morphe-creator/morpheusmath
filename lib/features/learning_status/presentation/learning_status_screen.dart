import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/profile/data/user_profile_role_repository.dart';
import 'package:morpheusmath/features/learning_status/data/learning_status_service.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/learning_status/presentation/learning_status_radar_chart.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

/// 단독 경로(/learning-status)용 생활기록부 · 학습 스테이터스 화면.
class LearningStatusScreen extends StatelessWidget {
  const LearningStatusScreen({super.key, this.clock});

  final DateTime? clock;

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
          title: const Text(
            '생활기록부 · 학습 스테이터스',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
        ),
        body: SafeArea(
          child: LearningStatusView(clock: clock),
        ),
      ),
    );
  }
}

/// 생활기록부 본문 위젯(단독 화면과 탭 화면 공용).
class LearningStatusView extends ConsumerStatefulWidget {
  const LearningStatusView({super.key, this.clock});

  /// 테스트용 기준 시각(null이면 DateTime.now()).
  final DateTime? clock;

  @override
  ConsumerState<LearningStatusView> createState() => _LearningStatusViewState();
}

class _LearningStatusViewState extends ConsumerState<LearningStatusView> {
  LearnerGradeChoice _selectedGrade = LearnerGradeChoice.m1;
  StatusSubject _selectedSubject = StatusSubject.math;
  GradePromotionNotice? _promotionNotice;
  bool _showPreviousYear = false;
  bool _initialized = false;

  DateTime get _now => widget.clock ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _initGrade();
  }

  Future<void> _initGrade() async {
    final repo = ref.read(learnerGradeRepositoryProvider);
    final resolved = await repo.resolveCurrentGrade(now: _now);
    if (!mounted) return;
    setState(() {
      final g = resolved.grade;
      _selectedGrade = (g == null || g == LearnerGradeChoice.none)
          ? LearnerGradeChoice.m1
          : g;
      _promotionNotice = resolved.pendingNotice;
      _initialized = true;
    });
  }

  Future<void> _dismissNotice() async {
    await ref.read(learnerGradeRepositoryProvider).dismissPromotionNotice();
    if (!mounted) return;
    setState(() => _promotionNotice = null);
  }

  Future<void> _openGradePickerDialog() async {
    final chosen = await showDialog<LearnerGradeChoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('내 학년 변경'),
        content: SizedBox(
          width: 340,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in KoreanAcademicYear.schoolOrder)
                ChoiceChip(
                  label: Text(g.labelKo),
                  selected: g == _selectedGrade,
                  onSelected: (_) => Navigator.pop(ctx, g),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
        ],
      ),
    );
    if (chosen == null || !mounted) return;
    final repo = ref.read(learnerGradeRepositoryProvider);
    await repo.save(chosen, now: _now);
    await repo.dismissPromotionNotice();
    if (!mounted) return;
    setState(() {
      _selectedGrade = chosen;
      _promotionNotice = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Center(child: CircularProgressIndicator());
    }

    final service = ref.read(learningStatusServiceProvider);
    final status = service.computeForGrade(_selectedGrade, now: _now);
    final prevReport = service.loadPreviousYearReport(
      currentGrade: _selectedGrade,
      currentStatus: status,
      now: _now,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 640;
        final isShort = constraints.maxHeight < 420;
        final padH = isWide ? 14.0 : 10.0;
        final padV = isShort ? 6.0 : 10.0;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_promotionNotice != null) ...[
                _PromotionBanner(
                  notice: _promotionNotice!,
                  onDismiss: _dismissNotice,
                  onChangeGrade: _openGradePickerDialog,
                ),
                SizedBox(height: isShort ? 6 : 8),
              ],
              _TopGradeControlBar(
                selectedGrade: _selectedGrade,
                showPreviousYear: _showPreviousYear,
                hasPreviousYear: prevReport != null,
                onSelectGrade: (g) => setState(() {
                  _selectedGrade = g;
                  _showPreviousYear = false;
                }),
                isGuardianRole: ref.watch(userProfileRoleRepositoryProvider).loadSavedRole() == UserProfileRole.guardian,
                onOpenGuardianReport: () => context.push(AppRoutes.guardianReport),
                onTogglePreviousYear: () =>
                    setState(() => _showPreviousYear = !_showPreviousYear),
              ),
              SizedBox(height: isShort ? 6 : 10),
              Expanded(
                child: _showPreviousYear && prevReport != null
                    ? _PreviousYearReportBody(
                        report: prevReport,
                        onBackToCurrent: () =>
                            setState(() => _showPreviousYear = false),
                      )
                    : isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 11,
                                child: _RadarCard(
                                  status: status,
                                  selectedSubject: _selectedSubject,
                                  compact: isShort,
                                  onSelectSubject: (s) =>
                                      setState(() => _selectedSubject = s),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 12,
                                child: _RightDetailPane(
                                  status: status,
                                  selectedSubject: _selectedSubject,
                                  prevReport: prevReport,
                                  onSelectSubject: (s) =>
                                      setState(() => _selectedSubject = s),
                                  onOpenPreviousYear: prevReport == null
                                      ? null
                                      : () => setState(
                                          () => _showPreviousYear = true,
                                        ),
                                ),
                              ),
                            ],
                          )
                        : ListView(
                            children: [
                              SizedBox(
                                height: 290,
                                child: _RadarCard(
                                  status: status,
                                  selectedSubject: _selectedSubject,
                                  compact: true,
                                  onSelectSubject: (s) =>
                                      setState(() => _selectedSubject = s),
                                ),
                              ),
                              const SizedBox(height: 10),
                              _RightDetailPane(
                                status: status,
                                selectedSubject: _selectedSubject,
                                prevReport: prevReport,
                                shrinkWrap: true,
                                onSelectSubject: (s) =>
                                    setState(() => _selectedSubject = s),
                                onOpenPreviousYear: prevReport == null
                                    ? null
                                    : () => setState(
                                        () => _showPreviousYear = true,
                                      ),
                              ),
                            ],
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PromotionBanner extends StatelessWidget {
  const _PromotionBanner({
    required this.notice,
    required this.onDismiss,
    required this.onChangeGrade,
  });

  final GradePromotionNotice notice;
  final VoidCallback onDismiss;
  final VoidCallback onChangeGrade;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('grade-promotion-banner'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0A800)),
      ),
      child: Row(
        children: [
          const Icon(Icons.school_rounded, color: Color(0xFFB45309), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              notice.messageKo,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF5C3D0E),
              ),
            ),
          ),
          TextButton(
            onPressed: onChangeGrade,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              foregroundColor: const Color(0xFF1D3557),
            ),
            child: const Text('학년 변경'),
          ),
          FilledButton(
            onPressed: onDismiss,
            style: FilledButton.styleFrom(
              visualDensity: VisualDensity.compact,
              backgroundColor: const Color(0xFF1D3557),
            ),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }
}

class _TopGradeControlBar extends StatelessWidget {
  const _TopGradeControlBar({
    required this.selectedGrade,
    required this.showPreviousYear,
    required this.hasPreviousYear,
    required this.onSelectGrade,
    required this.isGuardianRole,
    required this.onOpenGuardianReport,
    required this.onTogglePreviousYear,
  });

  final LearnerGradeChoice selectedGrade;
  final bool showPreviousYear;
  final bool hasPreviousYear;
  final ValueChanged<LearnerGradeChoice> onSelectGrade;
  final bool isGuardianRole;
  final VoidCallback onOpenGuardianReport;
  final VoidCallback onTogglePreviousYear;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final g in KoreanAcademicYear.schoolOrder) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      key: ValueKey('grade-pill-${g.id}'),
                      label: Text(
                        g.labelKo,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: g == selectedGrade
                              ? Colors.white
                              : const Color(0xFF1D3557),
                        ),
                      ),
                      selected: g == selectedGrade,
                      selectedColor: const Color(0xFF1D3557),
                      backgroundColor: Colors.white,
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onSelected: (_) => onSelectGrade(g),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 6), OutlinedButton.icon(key: const ValueKey('open-guardian-report-btn'), onPressed: onOpenGuardianReport, style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact, backgroundColor: isGuardianRole ? const Color(0xFFD97706) : Colors.white, foregroundColor: isGuardianRole ? Colors.white : const Color(0xFF1D3557), side: BorderSide(color: isGuardianRole ? const Color(0xFFD97706) : const Color(0xFF1D3557)), padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6)), icon: const Icon(Icons.lock_outline_rounded, size: 15), label: const Text('보호자 리포트', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700))), if (hasPreviousYear) ...[
          const SizedBox(width: 8),
          OutlinedButton.icon(
            key: const ValueKey('toggle-previous-year-report'),
            onPressed: onTogglePreviousYear,
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              backgroundColor:
                  showPreviousYear ? const Color(0xFF1D3557) : Colors.white,
              foregroundColor:
                  showPreviousYear ? Colors.white : const Color(0xFF1D3557),
              side: const BorderSide(color: Color(0xFF1D3557)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            icon: const Icon(Icons.history_edu_rounded, size: 16),
            label: Text(
              showPreviousYear ? '현재 학년 보기' : '전년도 통지표',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ],
    );
  }
}

class _RadarCard extends StatelessWidget {
  const _RadarCard({
    required this.status,
    required this.selectedSubject,
    required this.compact,
    required this.onSelectSubject,
  });

  final GradeLearningStatus status;
  final StatusSubject selectedSubject;
  final bool compact;
  final ValueChanged<StatusSubject> onSelectSubject;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 10 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2DDD0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D1D3557),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${status.grade.labelKo} 6과목 학습 밸런스',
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
                  color: const Color(0xFFF0F4F8),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '진도 ${status.overallProgressPercent.round()}% · 숙련 ${status.overallMasteryPercent.round()}%',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1D3557),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              const _LegendDot(
                color: Color(0xFF38A3A5),
                label: '진도율',
              ),
              const _LegendDot(
                color: Color(0xFF1D3557),
                label: '숙련도',
              ),
              _LegendDot(
                color: const Color(0xFFD97706),
                label: '${status.benchmarkLabelKo} (${status.benchmarkPercent.round()}%)',
                dashed: true,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: LearningStatusRadarChart(
              status: status,
              selectedSubject: selectedSubject,
              onSelectSubject: onSelectSubject,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    this.dashed = false,
  });

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: dashed ? 14 : 10,
          height: dashed ? 2.5 : 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(dashed ? 2 : 99),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF475569),
          ),
        ),
      ],
    );
  }
}

class _RightDetailPane extends StatelessWidget {
  const _RightDetailPane({
    required this.status,
    required this.selectedSubject,
    required this.prevReport,
    required this.onSelectSubject,
    this.onOpenPreviousYear,
    this.shrinkWrap = false,
  });

  final GradeLearningStatus status;
  final StatusSubject selectedSubject;
  final PreviousYearReportViewData? prevReport;
  final ValueChanged<StatusSubject> onSelectSubject;
  final VoidCallback? onOpenPreviousYear;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final subjectStatus = status.subjects[selectedSubject]!;
    final children = [
      _DiagnosticAxesCard(subjectStatus: subjectStatus),
      const SizedBox(height: 10),
      _SubjectCompletionListCard(
        status: status,
        selectedSubject: selectedSubject,
        onSelectSubject: onSelectSubject,
      ),
      const SizedBox(height: 10),
      _WeaknessSummaryCard(
        status: status,
        prevReport: prevReport,
        onOpenPreviousYear: onOpenPreviousYear,
      ),
    ];

    if (shrinkWrap) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }

    return ListView(
      children: children,
    );
  }
}

class _DiagnosticAxesCard extends StatelessWidget {
  const _DiagnosticAxesCard({required this.subjectStatus});

  final SubjectStatusSnapshot subjectStatus;

  @override
  Widget build(BuildContext context) {
    final subj = subjectStatus.subject;
    return Container(
      key: const ValueKey('diagnostic-axes-card'),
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
              Icon(subj.icon, color: subj.accentColor, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${subj.labelKo} 세부 진단 척도',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: subj.accentColor,
                  ),
                ),
              ),
              Text(
                'S등급 ${subjectStatus.sGradeCount}개',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF475569),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final axis in subjectStatus.axes) ...[
            _AxisRow(axis: axis, accentColor: subj.accentColor),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _AxisRow extends StatelessWidget {
  const _AxisRow({required this.axis, required this.accentColor});

  final DiagnosticAxisScore axis;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final score = axis.score;
    return Row(
      children: [
        SizedBox(
          width: 98,
          child: Text(
            axis.spec.labelKo,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: score == null ? 0.0 : (score / 100.0).clamp(0.0, 1.0),
              minHeight: 8,
              color: axis.needsFocus ? const Color(0xFFD97706) : accentColor,
              backgroundColor: const Color(0xFFE9ECEF),
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (score == null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: const Text(
              '측정 전',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF64748B),
              ),
            ),
          )
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${score.round()}%',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: axis.needsFocus
                      ? const Color(0xFFB45309)
                      : const Color(0xFF1E293B),
                ),
              ),
              if (axis.needsFocus) ...[
                const SizedBox(width: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '집중 보강',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _SubjectCompletionListCard extends StatelessWidget {
  const _SubjectCompletionListCard({
    required this.status,
    required this.selectedSubject,
    required this.onSelectSubject,
  });

  final GradeLearningStatus status;
  final StatusSubject selectedSubject;
  final ValueChanged<StatusSubject> onSelectSubject;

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
          Text(
            '${status.grade.labelKo} 과목별 완성도',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1D3557),
            ),
          ),
          const SizedBox(height: 8),
          for (final subj in StatusSubject.values) ...[
            Builder(
              builder: (context) {
                final s = status.subjects[subj]!;
                final selected = subj == selectedSubject;
                return InkWell(
                  key: ValueKey('subject-row-${subj.id}'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onSelectSubject(subj),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected
                          ? subj.accentColor.withValues(alpha: 0.09)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(subj.icon, size: 16, color: subj.accentColor),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 44,
                          child: Text(
                            subj.labelKo,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: subj.accentColor,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: (s.masteryPercent / 100.0).clamp(0.0, 1.0),
                              minHeight: 7,
                              color: subj.accentColor,
                              backgroundColor: const Color(0xFFECEFF3),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '진도 ${s.progressPercent.round()}% · 숙련 ${s.masteryPercent.round()}%',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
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

class _WeaknessSummaryCard extends StatelessWidget {
  const _WeaknessSummaryCard({
    required this.status,
    required this.prevReport,
    this.onOpenPreviousYear,
  });

  final GradeLearningStatus status;
  final PreviousYearReportViewData? prevReport;
  final VoidCallback? onOpenPreviousYear;

  @override
  Widget build(BuildContext context) {
    final delta = prevReport?.masteryDeltaFromPrevious;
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
              const Icon(
                Icons.tips_and_updates_rounded,
                size: 17,
                color: Color(0xFFD97706),
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  '약점 보강 요약',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D3557),
                  ),
                ),
              ),
              if (delta != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: delta >= 0
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '작년 대비 ${delta >= 0 ? '+' : ''}${delta.round()}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: delta >= 0
                          ? const Color(0xFF166534)
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (status.weakUnits.isEmpty)
            const Text(
              '아직 보강이 필요한 단원이 없어요. 학습을 시작하면 약한 단원을 자동으로 찾아 알려 줄게요!',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Color(0xFF64748B),
              ),
            )
          else
            for (final w in status.weakUnits.take(3)) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: w.subject.accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        w.subject.labelKo,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: w.subject.accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${w.unitTitle} · ${w.reasonKo}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          if (prevReport != null && onOpenPreviousYear != null) ...[
            const Divider(height: 14),
            InkWell(
              onTap: onOpenPreviousYear,
              child: Row(
                children: [
                  const Icon(
                    Icons.history_edu_rounded,
                    size: 16,
                    color: Color(0xFF1D3557),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${prevReport!.academicYear}학년도 ${prevReport!.grade.labelKo} ${prevReport!.badgeLabelKo}에서 부족했던 부분 확인하기',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1D3557),
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PreviousYearReportBody extends StatelessWidget {
  const _PreviousYearReportBody({
    required this.report,
    required this.onBackToCurrent,
  });

  final PreviousYearReportViewData report;
  final VoidCallback onBackToCurrent;

  @override
  Widget build(BuildContext context) {
    final delta = report.masteryDeltaFromPrevious;
    return Container(
      key: const ValueKey('previous-year-report-view'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2DDD0)),
      ),
      child: ListView(
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: report.isArchivedReportCard
                      ? const Color(0xFF1D3557)
                      : const Color(0xFF475569),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  report.badgeLabelKo,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${report.academicYear}학년도 ${report.grade.labelKo} 학습 기록',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D3557),
                  ),
                ),
              ),
              if (delta != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: delta >= 0
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '작년 대비 ${delta >= 0 ? '+' : ''}${delta.round()}%',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: delta >= 0
                          ? const Color(0xFF166534)
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '전체 진도 ${report.overallProgressPercent.round()}% · 전체 숙련도 ${report.overallMasteryPercent.round()}%',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 10),
          for (final subj in StatusSubject.values) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Text(
                      subj.labelKo,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: subj.accentColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ((report.subjectMastery[subj] ?? 0) / 100.0)
                            .clamp(0.0, 1.0),
                        minHeight: 8,
                        color: subj.accentColor,
                        backgroundColor: const Color(0xFFECEFF3),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '진도 ${(report.subjectProgress[subj] ?? 0).round()}% · 숙련 ${(report.subjectMastery[subj] ?? 0).round()}%',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: 18),
          const Text(
            '부족했던 영역 · 복습 포인트',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1D3557),
            ),
          ),
          const SizedBox(height: 6),
          if (report.weakUnits.isEmpty)
            const Text(
              '전년도 기록 중 특별히 취약했던 단원이 없어요.',
              style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
            )
          else
            for (final w in report.weakUnits)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  '• [${w.subject.labelKo}] ${w.unitTitle} (${w.reasonKo})',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: onBackToCurrent,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1D3557),
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('현재 학년 스테이터스로 돌아가기'),
            ),
          ),
        ],
      ),
    );
  }
}
