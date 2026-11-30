import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/data/math_study_plan_adapter.dart';
import 'package:morpheusmath/features/study_plan/data/study_plan_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_builder.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_diagnostic.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_recommender.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_diagnostic_screen.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_theme.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_unit_diagnostic_fee_dialog.dart';

class StudyPlanWizardScreen extends ConsumerStatefulWidget {
  const StudyPlanWizardScreen({
    super.key,
    this.editing = false,
    this.prefillGradeBand,
    this.prefillUnitIds,
    this.prefillStatuses,
    this.skipDiagnostic = false,
  });

  final bool editing;
  final GradeBand? prefillGradeBand;
  final List<String>? prefillUnitIds;
  final Map<String, StudyUnitStatus>? prefillStatuses;
  final bool skipDiagnostic;

  @override
  ConsumerState<StudyPlanWizardScreen> createState() =>
      _StudyPlanWizardScreenState();
}

class _StudyPlanWizardScreenState extends ConsumerState<StudyPlanWizardScreen> {
  static const _adapter = MathStudyPlanAdapter();
  var _step = 0;
  GradeBand? _grade;
  var _selected = <String>{};
  List<StudyPlanCatalogUnit> _catalog = const [];
  Map<String, StudyUnitStatus> _statuses = {};
  var _diagnosticSkipped = false;
  var _didDiagnostic = false;
  var _dailyMinutes = 20;
  var _weeks = 4;
  final _rest = <int>{DateTime.saturday, DateTime.sunday};
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final prefill = widget.prefillGradeBand;
    if (prefill != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final catalog = _adapter.catalog(
          gradeBand: prefill,
          clearedUnitIds: _cleared,
          unlockAll: _unlockAll,
        );
        setState(() {
          _grade = prefill;
          _catalog = catalog;
          _selected = {...?widget.prefillUnitIds};
          if (_selected.isEmpty) {
            _selected = recommendStudyPlanUnits(catalog: catalog).toSet();
          }
          _statuses = {...?widget.prefillStatuses};
          if (widget.skipDiagnostic) {
            _didDiagnostic = true;
            _diagnosticSkipped = false;
            _step = 3;
          }
        });
      });
    }
  }

  Set<String> get _cleared {
    return ref
        .read(trainingScoreRepositoryProvider)
        .getAllBestRecords()
        .keys
        .toSet();
  }

  bool get _unlockAll =>
      AdminConfig.isAdminFromPrefs(ref.read(sharedPreferencesProvider));

  void _applyGrade(GradeBand grade) {
    final catalog = _adapter.catalog(
      gradeBand: grade,
      clearedUnitIds: _cleared,
      unlockAll: _unlockAll,
    );
    setState(() {
      _grade = grade;
      _catalog = catalog;
      _selected = recommendStudyPlanUnits(catalog: catalog).toSet();
      _statuses = {};
      _didDiagnostic = false;
      _diagnosticSkipped = false;
    });
  }

  List<StudyPlanCatalogUnit> get _selectedUnits {
    final byId = {for (final u in _catalog) u.unitId: u};
    return [for (final id in _selected) byId[id] ?? _remedialUnit(id)];
  }

  StudyPlanCatalogUnit _remedialUnit(String id) {
    final level = findSkillLevel(id);
    return StudyPlanCatalogUnit(
      subjectId: MathStudyPlanAdapter.subject,
      unitId: id,
      title: level?.titleKo ?? id,
      groupId: 'remedial',
      groupTitle: '보충',
      implemented: level?.implemented ?? true,
      unlocked: true,
      cleared: false,
      isAdvanced: level?.isAdvanced ?? false,
      bestGrade: null,
    );
  }

  Future<void> _openAddSheet() async {
    final extras = selectableStudyPlanUnits(
      catalog: _catalog,
      alreadySelected: _selected,
    );
    if (extras.isEmpty || !mounted) return;
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: StudyPlanTheme.bgTop,
      builder: (context) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            const Text(
              '단원 추가',
              style: TextStyle(
                color: StudyPlanTheme.text,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            for (final unit in extras)
              ListTile(
                title: Text(
                  unit.title,
                  style: const TextStyle(color: StudyPlanTheme.text),
                ),
                subtitle: Text(
                  unit.groupTitle,
                  style: const TextStyle(color: StudyPlanTheme.muted),
                ),
                onTap: () => Navigator.pop(context, unit.unitId),
              ),
          ],
        );
      },
    );
    if (picked != null) {
      setState(() => _selected.add(picked));
    }
  }

  Future<void> _runDiagnostic({required bool skip}) async {
    if (skip) {
      setState(() {
        _statuses = statusesFromDiagnostic(
          subjectId: MathStudyPlanAdapter.subject,
          unitIds: _selected,
          scores: const {},
          now: DateTime.now(),
          skipped: true,
        );
        _diagnosticSkipped = true;
        _didDiagnostic = true;
        _step = 3;
      });
      return;
    }
    final charged = await confirmAndChargeStudyPlanUnitDiagnostic(
      context: context,
      ref: ref,
      subjectId: MathStudyPlanAdapter.subject,
    );
    if (!charged || !mounted) return;
    final result = await Navigator.of(context).push<StudyPlanDiagnosticResult>(
      MaterialPageRoute(
        builder: (_) => StudyPlanDiagnosticScreen(
          units: _selectedUnits,
          questionsPerUnit: diagnosticQuestionCount(
            unitCount: _selected.length,
          ),
        ),
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _statuses = statusesFromDiagnostic(
        subjectId: MathStudyPlanAdapter.subject,
        unitIds: _selected,
        scores: result.scores,
        now: DateTime.now(),
        skipped: result.skipped,
      );
      _diagnosticSkipped = result.skipped;
      _didDiagnostic = true;
      _step = 3;
    });
  }

  void _showPlanError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _savePlan() async {
    if (_saving) return;
    final grade = _grade;
    if (grade == null || _selected.isEmpty) {
      _showPlanError('학년과 단원을 먼저 골라 주세요.');
      return;
    }
    setState(() => _saving = true);
    try {
      if (!_didDiagnostic) {
        _statuses = statusesFromDiagnostic(
          subjectId: MathStudyPlanAdapter.subject,
          unitIds: _selected,
          scores: const {},
          now: DateTime.now(),
          skipped: true,
        );
        _diagnosticSkipped = true;
      }
      final now = DateTime.now();
      final start = studyDateOnly(now);
      final end = start.add(Duration(days: _weeks * 7 - 1));
      final wrongIds = ref
          .read(mathWrongRepositoryProvider)
          .loadAll()
          .map((r) => r.levelId)
          .where(_selected.contains)
          .toSet();
      final plan = composeStudyPlan(
        id: 'math-${start.millisecondsSinceEpoch}',
        subjectId: MathStudyPlanAdapter.subject,
        gradeBand: grade,
        dailyMinutes: _dailyMinutes,
        restWeekdays: Set<int>.of(_rest),
        startDate: start,
        endDate: end,
        selectedUnitIds: _selected.toList(),
        statuses: _statuses,
        clearedUnitIds: _cleared,
        now: now,
        unitIdsWithWrongNotes: wrongIds,
        diagnosticSkipped: _diagnosticSkipped,
      );
      await ref.read(studyPlanRepositoryProvider).save(plan);
      ref.read(studyPlanRefreshProvider.notifier).refresh();
      if (!mounted) return;
      if (widget.editing) {
        Navigator.of(context).pop();
        return;
      }
      // 진단 결과에서 마법사를 따로 연 경우에는 Gate가 없어서
      // setState만으로는 홈으로 바뀌지 않는다. 계획이 저장된 뒤
      // /study-plan으로 가면 Gate가 홈을 보여 준다.
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        context.go('/study-plan');
      } else if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showPlanError('계획을 만들지 못했어요. 다시 시도해 주세요.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MathDiagnosticPaperScaffold(
      title: widget.editing ? '계획 다시 설정' : '학습 계획 만들기',
      onBack: () {
        if (_step > 0) {
          setState(() => _step -= 1);
        } else {
          Navigator.of(context).maybePop();
        }
      },
      actions: [
        Text(
          '${_step + 1}/4',
          style: const TextStyle(color: StudyPlanTheme.muted),
        ),
      ],
      body: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: switch (_step) {
                0 => _GradeStep(grade: _grade, onSelect: _applyGrade),
                1 => _RangeStep(
                  units: _selectedUnits,
                  onRemove: (id) => setState(() => _selected.remove(id)),
                  onAdd: _openAddSheet,
                  onReroll: () {
                    final grade = _grade;
                    if (grade != null) _applyGrade(grade);
                  },
                ),
                2 => _DiagnosticIntroStep(
                  unitCount: _selected.length,
                  questionCount: diagnosticQuestionCount(
                    unitCount: _selected.length,
                  ),
                  onStart: () => _runDiagnostic(skip: false),
                  onSkip: () => _runDiagnostic(skip: true),
                ),
                _ => _ScheduleStep(
                  saving: _saving,
                  dailyMinutes: _dailyMinutes,
                  weeks: _weeks,
                  rest: _rest,
                  onMinutes: (v) => setState(() => _dailyMinutes = v),
                  onWeeks: (v) => setState(() => _weeks = v),
                  onToggleRest: (day) {
                    setState(() {
                      if (_rest.contains(day)) {
                        if (_rest.length < 6) _rest.remove(day);
                      } else {
                        _rest.add(day);
                      }
                    });
                  },
                  onSubmit: _savePlan,
                ),
              },
            ),
          ),
          if (_step < 2)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed:
                      (_step == 0 && _grade == null) ||
                          (_step == 1 && _selected.isEmpty)
                      ? null
                      : () => setState(() => _step += 1),
                  style: FilledButton.styleFrom(
                    backgroundColor: StudyPlanTheme.accent,
                    foregroundColor: StudyPlanTheme.onAccent,
                    disabledBackgroundColor: StudyPlanTheme.card,
                  ),
                  child: Text(_step == 0 ? '다음' : '진단으로'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GradeStep extends StatelessWidget {
  const _GradeStep({required this.grade, required this.onSelect});

  final GradeBand? grade;
  final ValueChanged<GradeBand> onSelect;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('grade'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          '학년을 고르면, 그 과정에 맞춰 단원을 추천해요.',
          style: TextStyle(color: StudyPlanTheme.muted, height: 1.4),
        ),
        const SizedBox(height: 16),
        for (final band in GradeBand.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ChoiceTile(
              label: switch (band) {
                GradeBand.elementary => '초등',
                GradeBand.middle => '중등',
                GradeBand.high => '고등',
              },
              selected: grade == band,
              onTap: () => onSelect(band),
            ),
          ),
      ],
    );
  }
}

class _RangeStep extends StatelessWidget {
  const _RangeStep({
    required this.units,
    required this.onRemove,
    required this.onAdd,
    required this.onReroll,
  });

  final List<StudyPlanCatalogUnit> units;
  final ValueChanged<String> onRemove;
  final VoidCallback onAdd;
  final VoidCallback onReroll;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('range'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          '진도에 맞춰 미리 골랐어요. 단원을 빼거나 더할 수 있어요. 구현되어 있고 열려 있는 단원만 고를 수 있어요.',
          style: TextStyle(color: StudyPlanTheme.muted, height: 1.4),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            TextButton(onPressed: onReroll, child: const Text('다시 추천')),
            TextButton(onPressed: onAdd, child: const Text('단원 추가')),
          ],
        ),
        if (units.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Text(
              '고를 수 있는 단원이 아직 없어요. 수학 학습소에서 앞 단원을 먼저 열어 주세요.',
              style: TextStyle(color: StudyPlanTheme.danger, height: 1.4),
            ),
          ),
        for (final unit in units)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DecoratedBox(
              decoration: StudyPlanTheme.cardBox(),
              child: ListTile(
                title: Text(
                  unit.title,
                  style: const TextStyle(color: StudyPlanTheme.text),
                ),
                subtitle: Text(
                  unit.groupTitle,
                  style: const TextStyle(color: StudyPlanTheme.muted),
                ),
                trailing: IconButton(
                  onPressed: () => onRemove(unit.unitId),
                  icon: const Icon(Icons.close, color: StudyPlanTheme.muted),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DiagnosticIntroStep extends StatelessWidget {
  const _DiagnosticIntroStep({
    required this.unitCount,
    required this.questionCount,
    required this.onStart,
    required this.onSkip,
  });

  final int unitCount;
  final int questionCount;
  final VoidCallback onStart;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const ValueKey('diag'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '고른 $unitCount개 단원에서 각 $questionCount문항을 풀어 강함·보통·약함을 적어요. 건너뛰면 모두 보통으로 두고 계획을 만들어요.',
            style: const TextStyle(color: StudyPlanTheme.muted, height: 1.4),
          ),
          const Spacer(),
          FilledButton(
            onPressed: onStart,
            style: FilledButton.styleFrom(
              backgroundColor: StudyPlanTheme.accent,
              foregroundColor: StudyPlanTheme.onAccent,
            ),
            child: const Text('진단 시작'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onSkip,
            child: const Text(
              '건너뛰기',
              style: TextStyle(color: StudyPlanTheme.gold),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleStep extends StatelessWidget {
  const _ScheduleStep({
    required this.saving,
    required this.dailyMinutes,
    required this.weeks,
    required this.rest,
    required this.onMinutes,
    required this.onWeeks,
    required this.onToggleRest,
    required this.onSubmit,
  });

  final bool saving;
  final int dailyMinutes;
  final int weeks;
  final Set<int> rest;
  final ValueChanged<int> onMinutes;
  final ValueChanged<int> onWeeks;
  final ValueChanged<int> onToggleRest;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    const labels = {1: '월', 2: '화', 3: '수', 4: '목', 5: '금', 6: '토', 7: '일'};
    return ListView(
      key: const ValueKey('sched'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          '하루 학습량과 기간, 쉬는 요일을 정하면 계획을 만들어요. 약한 단원은 연습을 더, 강한 단원은 짧게 확인해요.',
          style: TextStyle(color: StudyPlanTheme.muted, height: 1.4),
        ),
        const SizedBox(height: 16),
        const Text(
          '하루 학습량',
          style: TextStyle(
            color: StudyPlanTheme.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final m in const [15, 20, 30, 40])
              ChoiceChip(
                label: Text('$m분'),
                selected: dailyMinutes == m,
                onSelected: (_) => onMinutes(m),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          '기간',
          style: TextStyle(
            color: StudyPlanTheme.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final w in const [2, 4, 8])
              ChoiceChip(
                label: Text('$w주'),
                selected: weeks == w,
                onSelected: (_) => onWeeks(w),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          '쉬는 요일',
          style: TextStyle(
            color: StudyPlanTheme.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final day in labels.keys)
              FilterChip(
                label: Text(labels[day]!),
                selected: rest.contains(day),
                onSelected: (_) => onToggleRest(day),
              ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: saving ? null : onSubmit,
          style: FilledButton.styleFrom(
            backgroundColor: StudyPlanTheme.accent,
            foregroundColor: StudyPlanTheme.onAccent,
          ),
          child: saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('계획 만들기'),
        ),
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: StudyPlanTheme.cardBox(
            border: selected ? StudyPlanTheme.accent : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? StudyPlanTheme.accent : StudyPlanTheme.text,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
