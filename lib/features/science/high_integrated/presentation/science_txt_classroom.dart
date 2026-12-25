import 'dart:math';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/features/social/presentation/revised_classroom_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/exam/range_mock.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/worksheet_export/learning_tree_actions.dart';
import 'package:morpheusmath/features/worksheet_export/src/model/worksheet_model.dart';
import '../data/high_int_science_progress.dart';
import 'science_txt_worksheet.dart';

import 'spectrum_assessment.dart';
import 'stars_assessment.dart';
import 'planet_assessment.dart';
import 'science_assessment_menu.dart';
import 'science1_assessment_txt.dart';
import 'science2_assessment_json.dart';
import 'science_material_type_screen.dart';
import 'science1_unit_map.dart';
import '../../presentation/science_classroom_palette.dart';
import '../../presentation/science_math_unit_map.dart';
import 'science1_learning_popup.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart'
    show registerSocialConceptFigures;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_lab.dart';

class ScienceTxtClassroom extends StatefulWidget {
  const ScienceTxtClassroom({
    super.key,
    required this.grade,
    this.fixedGrade = false,
  });
  final int grade;
  final bool fixedGrade;

  @override
  State<ScienceTxtClassroom> createState() => _ScienceTxtClassroomState();
}

class _ScienceTxtClassroomState extends State<ScienceTxtClassroom> {
  Future<ScienceTxtCatalog>? _catalog;
  Map<String, ScienceUnitAssessment> _banks = const {};
  late int _grade = widget.grade;

  bool _checkingPass = false;

  bool _loadingMock = false;
  SharedPreferences? _legacyPrefs;

  bool _legacyStarted(String passId) {
    final prefs = _legacyPrefs;
    return prefs != null &&
        ((prefs.getBool(HighIntSciKeys.concept(passId)) ?? false) ||
            (prefs.getInt(HighIntSciKeys.set(passId, 1)) ?? 0) > 0 ||
            (prefs.getInt(HighIntSciKeys.set(passId, 2)) ?? 0) > 0 ||
            (prefs.getInt(HighIntSciKeys.game(passId)) ?? 0) > 0);
  }

  Future<void> _readLegacyProgress() async {
    try {
      _legacyPrefs = await SharedPreferences.getInstance();
    } on Exception {
      // Missing local progress must never waive an access check.
    }
  }

  Future<void> _openRangeMock(
    ScienceTxtCatalog catalog,
    List<ElemLessonPlan> plans,
    int grade,
  ) async {
    if (_loadingMock || plans.isEmpty) return;
    _loadingMock = true;
    final bundle = DefaultAssetBundle.of(context);
    try {
      final pools = <String, Map<MockBand, List<AssessmentItem>>>{};
      final currentBanks = _banks;
      if (grade == 1) {
        for (final plan in plans) {
          final id = plan.unitId;
          final bank = _readyAssessmentFor(id, currentBanks);
          if (bank == null ||
              !bank.ready(AssessmentMode.practice1) ||
              !bank.ready(AssessmentMode.practice2)) {
            continue;
          }
          final direct = _science1DirectItems[id] ?? const <int>{};
          pools[id] = {
            MockBand.low: [
              for (final (i, q) in bank.one.indexed)
                if (direct.contains(i + 1)) q,
            ],
            MockBand.middle: [
              for (final (i, q) in bank.one.indexed)
                if (!direct.contains(i + 1)) q,
            ],
            MockBand.high: bank.two,
          };
        }
      } else {
        final loaded = await Future.wait([
          for (final plan in plans)
            if (catalog.science2Assessments.contains(plan.unitId))
              _loadScience2MockUnit(bundle, plan.unitId),
        ]);
        for (final (id, bank) in loaded) {
          if (bank != null) {
            pools[id] = {
              MockBand.low: bank.evidence,
              MockBand.middle: bank.first,
              MockBand.high: bank.second,
            };
          }
        }
      }
      if (!mounted || grade != _grade) return;
      final units = [
        for (final plan in plans)
          if (pools.containsKey(plan.unitId))
            MockUnit(id: plan.unitId, label: plan.title),
      ];
      if (units.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('출제 가능한 단원이 아직 없어요.')));
        return;
      }
      Map<MockBand, List<AssessmentItem>> collect(Set<String> selected) {
        final seen = <String>{};
        return {
          for (final band in MockBand.values)
            band: [
              for (final unit in units)
                if (selected.contains(unit.id))
                  for (final item in pools[unit.id]![band]!)
                    if (item.options.length == 5 &&
                        item.correctOption != null &&
                        item.correctOption! >= 0 &&
                        item.correctOption! < item.options.length &&
                        seen.add(item.id))
                      item,
            ],
        };
      }

      final title = '통합과학$grade 모의시험';
      final selection = await showRangeMockSetup(
        context,
        title: title,
        units: units,
        capacity: (ids) {
          final all = collect(ids);
          return MockQuota(
            low: all[MockBand.low]!.length,
            middle: all[MockBand.middle]!.length,
            high: all[MockBand.high]!.length,
          );
        },
        detail: grade == 1
            ? '하: 실전 1 직접 확인 · 중: 실전 1 자료 적용 · 상: 실전 2. 상 문항을 넣으면 선택한 단원의 학습 이용권을 확인해요.'
            : '하: 자료해석 · 중: 실전 1 · 상: 실전 2. 상 문항을 넣으면 선택한 단원의 학습 이용권을 확인해요.',
      );
      if (!mounted || selection == null || grade != _grade) return;
      if (selection.quota.total <= 0 ||
          !units.map((u) => u.id).toSet().containsAll(selection.unitIds)) {
        return;
      }
      final candidates = collect(selection.unitIds);
      if (MockBand.values.any(
        (b) =>
            selection.quota.forBand(b) < 0 ||
            candidates[b]!.length < selection.quota.forBand(b),
      )) {
        return;
      }
      if (selection.quota.high > 0) {
        final subject = LearningPassSubjects.highIntegratedScience(grade);
        final accessIds = selection.unitIds
            .map(integratedSciencePassUnitOf)
            .toSet();
        if (accessIds.any((id) => id == null || !subject.containsUnit(id))) {
          return;
        }
        await _readLegacyProgress();
        if (!mounted || grade != _grade) return;
        if (!await _allowMockHard(subject, accessIds.nonNulls, grade)) return;
      }
      if (!mounted || grade != _grade) return;
      final rng = Random();
      final selected = [
        for (final band in MockBand.values)
          ...(candidates[band]!..shuffle(rng)).take(
            selection.quota.forBand(band),
          ),
      ]..shuffle(rng);
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => AssessmentScreen(
            heading: title,
            wrongNoteSubject: LearningPassSubjects.highIntegratedScience(
              grade,
            ).id,
            timeLimit: Duration(minutes: 2 * selected.length),
            unit:
                '선택 단원 ${selection.unitIds.length}개 · 하 ${selection.quota.low} / 중 ${selection.quota.middle} / 상 ${selection.quota.high}',
            mode: AssessmentMode.practice2,
            items: List.unmodifiable(grade == 2 ? selected.map((q) => shuffledScience2Options(q, rng)) : selected),
          ),
        ),
      );
    } finally {
      _loadingMock = false;
    }
  }

  Future<bool> _allowMockHard(
    LearningPassSubject subject,
    Iterable<String> ids,
    int grade,
  ) async {
    for (final id in ids) {
      if (!mounted || grade != _grade) return false;
      final allowed = await ensureLearningPassUnit(
        context,
        subject: subject,
        unitId: id,
        started: _legacyStarted(id),
        accent: const Color(0xFF30659B),
      );
      if (!allowed) return false;
    }
    return true;
  }

  Future<void> _openStudy(ElemLessonPlan plan, VoidCallback open) async {
    if (_checkingPass) return;
    final grade = _grade;
    final id = integratedSciencePassUnitOf(plan.unitId);
    final subject = LearningPassSubjects.highIntegratedScience(grade);
    if (id == null || !subject.containsUnit(id)) return;
    _checkingPass = true;
    try {
      await _readLegacyProgress();
      final started = _legacyStarted(id);
      if (!mounted || grade != _grade) return;
      final allowed = await ensureLearningPassUnit(
        context,
        subject: subject,
        unitId: id,
        started: started,
      );
      if (mounted && grade == _grade && allowed) open();
    } finally {
      _checkingPass = false;
    }
  }

  Future<List<WorksheetUnitSpec>> _worksheetUnits(
    BuildContext sourceContext,
    ScienceTxtCatalog catalog,
    List<ElemLessonPlan> plans,
    int grade,
  ) async {
    final bundle = DefaultAssetBundle.of(sourceContext);
    final currentBanks = _banks;
    return Future.wait([
      for (final plan in plans)
        () async {
          final id = plan.unitId;
          final pools = <(WorksheetDifficulty, String, List<AssessmentItem>)>[];
          if (grade == 1) {
            final bank = _readyAssessmentFor(id, currentBanks);
            if (bank != null) {
              final direct = _science1DirectItems[id] ?? const <int>{};
              pools.addAll([
                (
                  WorksheetDifficulty.easy,
                  '실전 1 · 직접 확인',
                  [
                    for (final (i, q) in bank.one.indexed)
                      if (direct.contains(i + 1)) q,
                  ],
                ),
                (
                  WorksheetDifficulty.normal,
                  '실전 1 · 자료 적용',
                  [
                    for (final (i, q) in bank.one.indexed)
                      if (!direct.contains(i + 1)) q,
                  ],
                ),
                (WorksheetDifficulty.hard, '실전 2', bank.two),
              ]);
            }
          } else if (catalog.science2Assessments.contains(id)) {
            final (_, bank) = await _loadScience2MockUnit(bundle, id);
            if (bank != null) {
              pools.addAll([
                (WorksheetDifficulty.easy, '자료해석', bank.evidence),
                (WorksheetDifficulty.normal, '실전 1', bank.first),
                (WorksheetDifficulty.hard, '실전 2', bank.second),
              ]);
            }
          }
          var recap = '';
          if (catalog.finalSummaries.contains(id)) {
            try {
              recap = await bundle.loadString(finalScienceSummaryPath(id));
            } on FlutterError {
              // A missing recap does not hide the rest of the course.
            }
          }
          return integratedScienceWorksheet(
            plan,
            grade: grade,
            recap: recap,
            infographic: catalog.finalInfographics.contains(id)
                ? finalScienceInfographicPath(id)
                : null,
            pools: pools,
          );
        }(),
    ]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _catalog ??= _load(DefaultAssetBundle.of(context));
  }

  Future<ScienceTxtCatalog> _load(AssetBundle bundle) async {
    final catalog = await loadScienceTxtCatalog(bundle);
    if (!widget.fixedGrade || widget.grade == 1) {
      _banks = await loadScience1AssessmentBanks(bundle);
    }
    await _readLegacyProgress();
    return catalog;
  }

  void _openConcept(
    BuildContext context,
    ScienceTxtCatalog catalog,
    ElemLessonPlan plan,
  ) {
    registerScienceExperimentPage();
    registerSocialConceptFigures();
    final authored = withScienceExperiments(plan, catalog.experimentDesigns);
    final hasRecap = catalog.finalSummaries.contains(plan.unitId);
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (routeContext) => ElemStepConceptView(
          title: authored.title,
          plan: authored,
          accumulateDialogue: true,
          wrapChoices: true,
          stepPicker: true,
          showRightScale: MediaQuery.sizeOf(routeContext).width >= 620,
          finishLabel: hasRecap ? '핵심정리 보기' : '단원 목록으로 돌아가기',
          onFinish: () {
            classroomResult(routeContext, 'science', plan.unitId, 'concept')(
              1,
              1,
            );
            final navigator = Navigator.of(routeContext);
            if (hasRecap) {
              navigator.pushReplacement<void, void>(
                _summaryRoute(
                  routeContext,
                  catalog,
                  plan.unitId,
                  plan.title,
                  _banks,
                ),
              );
            } else {
              navigator.pop();
            }
          },
        ),
      ),
    );
  }

  Future<void> _openLearningSelection(
    ScienceTxtCatalog catalog,
    ElemLessonPlan plan,
  ) async {
    final id = plan.unitId;
    final bank = _readyAssessmentFor(id, _banks);
    final choice = await showScience1LearningPopup(
      context: context,
      id: id,
      title: plan.title,
      assessment: bank,
      hasSummary: catalog.finalSummaries.contains(id),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case Science1LearningChoice.concept:
        _openConcept(context, catalog, plan);
      case Science1LearningChoice.summary:
        Navigator.of(
          context,
        ).push<void>(_summaryRoute(context, catalog, id, plan.title, _banks));
      case Science1LearningChoice.ox:
      case Science1LearningChoice.practice1:
      case Science1LearningChoice.practice2:
        if (bank != null) {
          final mode = science1Choices.firstWhere((v) => v.$1 == choice).$2;
          _openAssessmentMode(context, bank, mode, unitId: id);
        }
    }
  }

  void _openAssessmentMode(
    BuildContext context,
    ScienceUnitAssessment assessment,
    AssessmentMode mode, {
    required String unitId,
  }) {
    final selected = assessment.select(mode);
    if (selected.isEmpty) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AssessmentScreen(
          unit: assessment.title,
          wrongNoteSubject: LearningPassSubjects.highIntegratedScience(1).id,
          mode: mode,
          items: List.unmodifiable(selected),
          onCompleted: classroomResult(context, 'science', unitId, mode.name),
        ),
      ),
    );
  }

  Future<void> _openScience2Stage(
    ElemLessonPlan plan,
    int index,
    String label,
  ) async {
    final (_, data) = await _loadScience2MockUnit(
      DefaultAssetBundle.of(context),
      plan.unitId,
    );
    if (!mounted) return;
    if (data == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('이 단계의 문제를 열지 못했어요.')));
      return;
    }
    final (mode, items) = switch (index) {
      0 => (AssessmentMode.ox, data.ox),
      1 => (AssessmentMode.practice1, data.evidence),
      2 => (AssessmentMode.practice1, data.first),
      _ => (AssessmentMode.practice2, data.second),
    };
    final random = Random();
    final selected = items.map((q) => shuffledScience2Options(q, random)).toList()
      ..shuffle(random);
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AssessmentScreen(
          unit: plan.title,
          wrongNoteSubject: LearningPassSubjects.highIntegratedScience(2).id,
          mode: mode,
          items: selected,
          heading: label,
          onCompleted: classroomResult(
            context,
            'science',
            plan.unitId,
            const ['ox', 'evidence', 'practice1', 'practice2'][index],
          ),
        ),
      ),
    );
  }

  bool get _canPreviewMaterialTypes {
    final prefs = _legacyPrefs;
    return !kReleaseMode &&
        prefs != null &&
        AdminConfig.isAdminFromPrefs(prefs);
  }

  bool _showsMaterialType(String id) =>
      scienceMaterialTypeUnits.contains(id) &&
      (approvedScienceMaterialTypeUnits.contains(id) ||
          _canPreviewMaterialTypes);

  Future<void> _openMaterialType(ElemLessonPlan plan) async {
    try {
      await _readLegacyProgress();
      if (!mounted || !_showsMaterialType(plan.unitId)) return;
      final data = await loadMaterialTypeLesson(
        DefaultAssetBundle.of(context),
        plan.unitId,
      );
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => ScienceMaterialTypeScreen(lesson: data),
        ),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('자료 유형을 열지 못했어요.')));
    }
  }

  Widget _science2Map(ScienceTxtCatalog catalog, List<ElemLessonPlan> plans) {
    const stages = [
      ('ox', '개념 OX'),
      ('data', '자료해석'),
      ('practice1', '실전문제 1'),
      ('practice2', '실전문제 2'),
    ];
    return ScienceMathUnitMap(
      key: const ValueKey('science2-math-map'),
      id: 'science-txt-list-2',
      units: [for (final plan in plans) _science2Unit(catalog, plan, stages)],
    );
  }

  ScienceMathMapUnit _science2Unit(
    ScienceTxtCatalog catalog,
    ElemLessonPlan plan,
    List<(String, String)> stages,
  ) {
    final id = plan.unitId;
    final number = int.parse(id.substring(5));
    final counts = science2ExpectedCounts(id);
    final hasAssessment = catalog.science2Assessments.contains(id);
    final hasSummary = catalog.finalSummaries.contains(id);
    return ScienceMathMapUnit(
      id: id,
      title: plan.title,
      number: number,
      section: switch (number) {
        <= 9 => 'Ⅰ. 변화와 다양성',
        <= 15 => 'Ⅱ. 환경과 에너지',
        _ => 'Ⅲ. 과학과 미래 사회',
      },
      onTap: () => _openStudy(plan, () => _openConcept(context, catalog, plan)),
      stages: [
        ScienceMathMapStage(
          'science2-map-$id-concept',
          '개념 대화',
          '호롱이와 학습',
          () => _openStudy(plan, () => _openConcept(context, catalog, plan)),
        ),
        for (final (i, (key, label)) in stages.indexed)
          ScienceMathMapStage(
            'science2-map-$id-$key',
            label,
            hasAssessment ? '${counts[i]}문항' : '준비 중',
            () => _openStudy(plan, () => _openScience2Stage(plan, i, label)),
            available: hasAssessment,
          ),
        if (_showsMaterialType(id))
          ScienceMathMapStage(
            'science2-map-$id-material-types',
            scienceMaterialTypeLabel,
            approvedScienceMaterialTypeUnits.contains(id)
                ? '자료 읽기 · OX · 분석'
                : '개발 검수 중',
            () => approvedScienceMaterialTypeUnits.contains(id)
                ? _openStudy(plan, () => _openMaterialType(plan))
                : _openMaterialType(plan),
            reviewDraft: !approvedScienceMaterialTypeUnits.contains(id),
          ),
        ScienceMathMapStage(
          'science-summary-open-$id',
          '핵심정리',
          hasSummary ? '정리 자료' : '준비 중',
          () => _openStudy(
            plan,
            () => Navigator.of(context).push<void>(
              _summaryRoute(context, catalog, id, plan.title, _banks),
            ),
          ),
          available: hasSummary,
        ),
      ],
      extra: Column(
        children: [
          if (hasAssessment)
            IconButton(
              key: ValueKey('science-assessment-$id'),
              tooltip: '문제 연습 목록',
              icon: const Icon(Icons.fact_check_outlined),
              onPressed: () => _openStudy(
                plan,
                () => _openUnitAssessment(context, id, plan.title, _banks),
              ),
            ),
          if (id == 'SCI2-05')
            IconButton(
              key: const ValueKey('science-redox-lab'),
              tooltip: '금속의 반응성 실험',
              icon: const Icon(Icons.science_outlined),
              onPressed: () => _openStudy(
                plan,
                () => context.push<void>(AppRoutes.scienceRedoxLab),
              ),
            ),
        ],
      ),
    );
  }

  Widget _treeActions(
    BuildContext context,
    ScienceTxtCatalog catalog,
    List<ElemLessonPlan> plans,
    int grade,
  ) {
    final actions = LearningTreeActions(
      key: ValueKey('science-actions-$grade'),
      subject: LearningPassSubjects.highIntegratedScience(grade),
      passUnitIdOf: integratedSciencePassUnitOf,
      unitStarted: (_, id) =>
          _legacyStarted(integratedSciencePassUnitOf(id) ?? id),
      mockKey: ValueKey('science-range-mock-$grade'),
      onMockExam: () => _openRangeMock(catalog, plans, grade),
      accent: const Color(0xFF30659B),
      loadUnits: (ctx) => _worksheetUnits(ctx, catalog, plans, grade),
    );
    try {
      ProviderScope.containerOf(context, listen: false);
      return actions;
    } on StateError {
      // Standalone classroom hosts do not always furnish an app-level scope.
      return ProviderScope(child: actions);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ScienceClassroomPalette.background,
    appBar: ScienceClassroomPalette.appBar(
      Text(
        widget.fixedGrade ? '통합과학${widget.grade} · 새 대화 수업' : '통합과학 · 새 대화 수업',
      ),
    ),
    body: SafeArea(
      child: FutureBuilder<ScienceTxtCatalog>(
        future: _catalog,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('과학 원고를 불러오지 못했어요. 기존 수업은 계속 이용할 수 있어요.'),
            );
          }
          final catalog = snapshot.data;
          if (catalog == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final plans = catalog.plans
              .where((p) => p.unitId.startsWith('SCI$_grade-'))
              .toList();
          return Column(
            children: [
              if (!widget.fixedGrade)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final grade in [1, 2])
                        ChoiceChip(
                          key: ValueKey('science-txt-grade-$grade'),
                          label: Text('통합과학$grade'),
                          selected: _grade == grade,
                          onSelected: (_) => setState(() => _grade = grade),
                        ),
                    ],
                  ),
                ),
              if (plans.isNotEmpty)
                _treeActions(context, catalog, plans, _grade),
              if (catalog.invalidLessons > 0)
                Text('불러올 수 없는 원고 ${catalog.invalidLessons}개는 목록에서 제외했어요.'),
              Expanded(
                child: plans.isEmpty
                    ? const Center(child: Text('등록된 새 원고가 없어요.'))
                    : _grade == 1
                    ? Science1UnitMap(
                        plans: plans,
                        assessmentOf: (id) => _readyAssessmentFor(id, _banks),
                        hasSummary: catalog.finalSummaries.contains,
                        openUnit: (plan) => _openStudy(
                          plan,
                          () => _openLearningSelection(catalog, plan),
                        ),
                        openConcept: (plan) => _openStudy(
                          plan,
                          () => _openConcept(context, catalog, plan),
                        ),
                        openAssessment: (bank, mode) => _openAssessmentMode(
                          context,
                          bank,
                          mode,
                          unitId:
                              plans
                                  .where(
                                    (plan) => identical(
                                      _readyAssessmentFor(plan.unitId, _banks),
                                      bank,
                                    ),
                                  )
                                  .firstOrNull
                                  ?.unitId ??
                              '',
                        ),
                        openAssessmentForUnit: (plan, bank, mode) => _openStudy(
                          plan,
                          () => _openAssessmentMode(
                            context,
                            bank,
                            mode,
                            unitId: plan.unitId,
                          ),
                        ),
                        openSummary: (plan) => _openStudy(
                          plan,
                          () => Navigator.of(context).push<void>(
                            _summaryRoute(
                              context,
                              catalog,
                              plan.unitId,
                              plan.title,
                              _banks,
                            ),
                          ),
                        ),
                      )
                    : _science2Map(catalog, plans),
              ),
            ],
          );
        },
      ),
    ),
  );
}

// One-based marks from the SCI1 practice 1 banks: direct recognition/reading.
const _science1DirectItems = <String, Set<int>>{
  'SCI1-01': {1, 4},
  'SCI1-02': {4, 5},
  'SCI1-03': {3, 5},
  'SCI1-04': {3, 4},
  'SCI1-05': {1, 3},
  'SCI1-06': {2, 5},
  'SCI1-07': {1, 4},
  'SCI1-08': {1, 3},
  'SCI1-09': {1, 4},
  'SCI1-10': {4, 5},
  'SCI1-11': {3, 4},
  'SCI1-12': {1, 3},
  'SCI1-13': {1, 5},
  'SCI1-14': {1, 2},
  'SCI1-15': {1, 2},
  'SCI1-16': {1, 2},
  'SCI1-17': {1, 3},
  'SCI1-18': {2, 3},
  'SCI1-19': {1, 2},
  'SCI1-20': {1, 3},
  'SCI1-21': {4, 5},
  'SCI1-22': {1, 2},
  'SCI1-23': {1, 2},
  'SCI1-24': {1, 2},
  'SCI1-25': {1, 2},
};

Future<(String, Science2Banks?)> _loadScience2MockUnit(
  AssetBundle bundle,
  String id,
) async {
  try {
    return (id, await loadScience2Assessment(bundle, id));
  } on FormatException {
    return (id, null);
  } on FlutterError {
    return (id, null);
  }
}

ScienceUnitAssessment? _readyAssessmentFor(
  String unitId,
  Map<String, ScienceUnitAssessment> banks,
) => switch (unitId) {
  'SCI1-06' => spectrumAssessment,
  'SCI1-07' => starAssessment,
  'SCI1-08' => planetAssessment,
  _ => banks[unitId],
};

bool _hasAssessmentMenu(String unitId) => unitId.startsWith('SCI1-');

void _openUnitAssessment(
  BuildContext context,
  String unitId,
  String title,
  Map<String, ScienceUnitAssessment> banks,
) {
  if (unitId.startsWith('SCI2-')) {
    final future = loadScience2Assessment(
      DefaultAssetBundle.of(context),
      unitId,
    );
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Science2AssessmentMenu(title: title, banks: future),
      ),
    );
    return;
  }
  if (!_hasAssessmentMenu(unitId)) return;
  final assessment =
      _readyAssessmentFor(unitId, banks) ??
      ScienceUnitAssessment(
        title: title,
        caption: '이 단원의 문제를 준비하고 있어요. 개념 대화와 핵심정리는 이용할 수 있어요.',
        ox: const [],
        one: const [],
        two: const [],
      );
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => ScienceAssessmentMenu(assessment: assessment),
    ),
  );
}

Route<void> _summaryRoute(
  BuildContext context,
  ScienceTxtCatalog catalog,
  String id,
  String title,
  Map<String, ScienceUnitAssessment> banks,
) {
  final bundle = DefaultAssetBundle.of(context);
  return MaterialPageRoute<void>(
    builder: (context) => _ScienceTxtSummary(
      id: id,
      banks: banks,
      title: title,
      hasImage: catalog.finalInfographics.contains(id),
      raw: bundle.loadString(finalScienceSummaryPath(id)),
      hasAssessmentTwo: catalog.science2Assessments.contains(id),
    ),
  );
}

class _ScienceTxtSummary extends StatelessWidget {
  const _ScienceTxtSummary({
    required this.id,
    required this.title,
    required this.hasImage,
    required this.banks,
    required this.raw,
    this.hasAssessmentTwo = false,
  });
  final String id, title;
  final bool hasImage;
  final Map<String, ScienceUnitAssessment> banks;
  final Future<String> raw;

  final bool hasAssessmentTwo;
  String get imagePath => finalScienceInfographicPath(id);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('$title · 핵심정리')),
    body: SafeArea(
      child: FutureBuilder<String>(
        future: raw,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('핵심정리를 불러오지 못했어요.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snapshot.requireData.split('\n');
          final lines = id.startsWith('SCI2-') && all.first.length > 65
              ? all
              : all.skip(1);
          return ListView(
            key: ValueKey('science-summary-$id'),
            padding: const EdgeInsets.all(14),
            children: [
              if (_hasAssessmentMenu(id) || hasAssessmentTwo) ...[
                FilledButton.icon(
                  key: ValueKey('science-summary-assessment-$id'),
                  onPressed: () =>
                      _openUnitAssessment(context, id, title, banks),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(
                    _readyAssessmentFor(id, banks) == null && !hasAssessmentTwo
                        ? '평가 준비 상태 보기'
                        : 'OX·실전문제 풀기',
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (hasImage) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 430),
                          child: Image.asset(
                            imagePath,
                            fit: BoxFit.contain,
                            key: ValueKey('science-summary-webp-$id'),
                            errorBuilder: (_, _, _) =>
                                const Text('그림을 표시하지 못했어요. 아래 정리 글을 읽어 주세요.'),
                          ),
                        ),
                        TextButton.icon(
                          key: ValueKey('science-summary-full-$id'),
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (context) => Scaffold(
                                appBar: AppBar(title: Text('$title · 인포그래픽')),
                                body: SafeArea(
                                  child: InteractiveViewer(
                                    minScale: 0.75,
                                    maxScale: 5,
                                    child: Center(
                                      child: Image.asset(
                                        imagePath,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.open_in_full),
                          label: const Text('정리 그림 크게 보기'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              for (final line in lines)
                if (line.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Text(
                      line,
                      style: line.startsWith('[')
                          ? Theme.of(context).textTheme.titleMedium
                          : Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
            ],
          );
        },
      ),
    ),
  );
}
