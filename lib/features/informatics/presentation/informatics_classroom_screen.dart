import 'package:flutter/material.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/new_classroom_learning_pass.dart';
import 'package:morpheusmath/core/widgets/study_wrong_note_button.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/informatics/data/informatics_progress.dart';
import 'package:morpheusmath/features/informatics/data/informatics_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_export_launcher.dart';
import 'package:morpheusmath/features/informatics/data/informatics_catalog.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_concept_txt.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_course.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_practice_screen.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_concept_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart'
    show EyPaperCard;

class InformaticsClassroomScreen extends StatefulWidget {
  const InformaticsClassroomScreen({super.key});

  static const route = '/classroom/informatics';
  static const lobbyRoute = '/lobby/floor5';
  static const conceptAsset = InformaticsCatalog.pilotConcept;
  static const practiceAsset = InformaticsCatalog.pilotPractice;

  @override
  State<InformaticsClassroomScreen> createState() =>
      _InformaticsClassroomScreenState();
}

enum _ClassroomTab { information, aiMath, aiBasics }

class _InformaticsClassroomScreenState
    extends State<InformaticsClassroomScreen> {
  AssetBundle? _bundle;
  late Future<List<InformaticsCatalogEntry>> _catalog;
  Future<List<InformaticsCatalogEntry>>? _aiBasicsCatalog;
  final _vScroll = ScrollController();
  final _hScroll = ScrollController();
  InformaticsProgress? _progress;
  _ClassroomTab _activeTab = _ClassroomTab.information;

  @override
  void initState() {
    super.initState();
    _refreshProgress();
  }

  Future<void> _refreshProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) setState(() => _progress = InformaticsProgress(prefs));
    } catch (error) {
      debugPrint('Informatics progress: $error');
    }
  }

  @override
  void dispose() {
    _vScroll.dispose();
    _hScroll.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (!identical(bundle, _bundle)) {
      _bundle = bundle;
      _catalog = InformaticsCatalog.load(bundle);
      _aiBasicsCatalog = _activeTab == _ClassroomTab.aiBasics
          ? InformaticsCatalog.load(bundle, course: InformaticsCourse.aiBasics)
          : null;
    }
  }

  void _close() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go(InformaticsClassroomScreen.lobbyRoute);
    }
  }

  LearningPassSubject _passFor(
    InformaticsCourse course,
    List<InformaticsCatalogEntry> units,
  ) {
    final ids = [for (final u in units) u.id];
    final titles = {for (final u in units) u.id: u.title};
    final pass = course == InformaticsCourse.aiBasics
        ? aiBasicsPass(ids, titles)
        : informaticsPass(ids, titles);
    LearningPassCatalog.register(pass);
    return pass;
  }

  /// 1단원은 맛보기. 이후 단원은 단원 이용권이나 전단원 이용권이 있어야 연다.
  Future<bool> _gate(
    InformaticsCatalogEntry unit,
    List<InformaticsCatalogEntry> units,
  ) async {
    final pass = _passFor(unit.course, units);
    if (!pass.containsUnit(unit.id)) return true;
    final progress = _progress;
    final started =
        progress != null &&
        (progress.conceptDone(unit.id) ||
            InformaticsPracticeStage.values.any(
              (stage) => progress.best(unit.id, stage) != null,
            ));
    return ensureLearningPassUnit(
      context,
      subject: pass,
      unitId: unit.id,
      started: started,
    );
  }

  void _openUnit(
    InformaticsCatalogEntry unit, {
    bool concept = false,
    InformaticsPracticeStage? stage,
    List<InformaticsCatalogEntry>? units,
  }) async {
    if (units != null) {
      if (!await _gate(unit, units) || !mounted) return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _InformaticsUnitScreen(
          unit: unit,
          jumpToConcept: concept,
          jumpToStage: stage,
        ),
      ),
    );
    if (mounted) await _refreshProgress();
  }

  Widget _unitRow(
    InformaticsCatalogEntry unit,
    List<InformaticsCatalogEntry> units,
  ) {
    final stages = InformaticsPracticeStage.values;
    final hasPractice = unit.practice != null;
    final done = _progress?.conceptDone(unit.id) ?? false;
    return Padding(
      key: ValueKey('informatics-unit-row-${unit.id}'),
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElemUnitMapNode(
            keyPrefix: 'informatics-unit',
            id: unit.id,
            title: unit.title,
            index: unit.number,
            stars: null,
            showStars: false,
            onTap: () => _openUnit(unit, units: units),
          ),
          const ElemChainLink(),
          ElemSubunitNode(
            nodeKey: ValueKey('informatics-map-${unit.id}-concept'),
            label: '1',
            title: '개념 학습',
            passed: done ? 1 : 0,
            total: 1,
            finalState: ElemFinalState.none,
            statusText: done ? '학습 완료' : '학습 가능',
            onTap: () => _openUnit(unit, concept: true, units: units),
          ),
          for (final stage in stages) ...[
            if (_progress?.best(unit.id, stage) case final best?) ...[
              const ElemChainLink(),
              ElemSubunitNode(
                nodeKey: ValueKey('informatics-map-${unit.id}-${stage.name}'),
                label: '${stage.index + 2}',
                title: informaticsStageTitle(stage),
                passed: 1,
                total: 1,
                finalState: ElemFinalState.none,
                statusText: '최고 ${best.correct}/${best.total}',
                onTap: () => _openUnit(unit, stage: stage, units: units),
              ),
            ] else ...[
              const ElemChainLink(),
              ElemSubunitNode(
                nodeKey: ValueKey('informatics-map-${unit.id}-${stage.name}'),
                label: '${stage.index + 2}',
                title: informaticsStageTitle(stage),
                passed: 0,
                total: 1,
                finalState: ElemFinalState.none,
                available: hasPractice,
                statusText: hasPractice ? '풀이 가능' : '준비 중',
                onTap: () => _openUnit(unit, stage: stage, units: units),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _treeMap(
    List<InformaticsCatalogEntry> units,
    InformaticsCourse course,
  ) {
    final aiBasics = course == InformaticsCourse.aiBasics;
    final keyPrefix = aiBasics ? 'ai-basics' : 'informatics';
    const mapWidth =
        16 +
        ElemUnitMapNode.width +
        5 * (ElemChainLink.width + ElemSubunitNode.width);
    return LayoutBuilder(
      key: ValueKey('$keyPrefix-unit-list'),
      builder: (context, constraints) => Scrollbar(
        controller: _vScroll,
        thumbVisibility: true,
        child: SingleChildScrollView(
          key: PageStorageKey('$keyPrefix-map-vertical'),
          controller: _vScroll,
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
          child: Scrollbar(
            controller: _hScroll,
            thumbVisibility: true,
            notificationPredicate: (notification) =>
                notification.metrics.axis == Axis.horizontal,
            child: SingleChildScrollView(
              key: PageStorageKey('$keyPrefix-map-horizontal'),
              controller: _hScroll,
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: constraints.maxWidth > mapWidth
                      ? constraints.maxWidth
                      : mapWidth,
                  minHeight: constraints.maxHeight,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                      child: ElemPaneLabel(
                        '${course.heading} · ${units.length}개 단원',
                      ),
                    ),
                    for (final unit in units) _unitRow(unit, units),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _selectCourse(_ClassroomTab tab) {
    if (_activeTab == tab) return;
    setState(() {
      _activeTab = tab;
      if (tab == _ClassroomTab.aiBasics) {
        _aiBasicsCatalog ??= InformaticsCatalog.load(
          _bundle!,
          course: InformaticsCourse.aiBasics,
        );
      }
    });
  }

  void _backToInformation() => _selectCourse(_ClassroomTab.information);

  Widget _courseSwitch() => Padding(
    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
    child: Wrap(
      key: const ValueKey('floor5-course-switch'),
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final (tab, label, key) in const [
          (_ClassroomTab.information, '정보', 'floor5-course-informatics'),
          (_ClassroomTab.aiMath, '인공지능 수학', 'floor5-course-ai-math'),
          (_ClassroomTab.aiBasics, '인공지능 기초', 'floor5-course-ai-basics'),
        ])
          ChoiceChip(
            label: Text(label, key: ValueKey(key)),
            selected: _activeTab == tab,
            showCheckmark: false,
            onSelected: (_) => _selectCourse(tab),
            selectedColor: EyChrome.choiceSelected,
            backgroundColor: EyChrome.paperCard,
            labelStyle: const TextStyle(color: EyChrome.ink),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isInformation = _activeTab == _ClassroomTab.information;
    final course = _activeTab == _ClassroomTab.aiBasics
        ? InformaticsCourse.aiBasics
        : InformaticsCourse.information;
    return PopScope<Object?>(
      canPop: isInformation,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _activeTab != _ClassroomTab.information) {
          _backToInformation();
        }
      },
      child: _activeTab == _ClassroomTab.aiMath
          ? ElemCourseScreen(
              grade: 12,
              h3AiOnly: true,
              mapHeader: _courseSwitch(),
              onMapBack: _backToInformation,
            )
          : ElemPageScaffold(
              title: course.heading,
              onBack: isInformation ? _close : _backToInformation,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _courseSwitch(),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: StudyWrongNoteButton(subject: course.worksheetId, title: course.label, accent: EyChrome.ink),
                    ),
                  ),
                  Expanded(
                    child: FutureBuilder<List<InformaticsCatalogEntry>>(
                      key: ValueKey(course),
                      future: isInformation ? _catalog : _aiBasicsCatalog,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          debugPrint(
                            'Informatics catalogue: ${snapshot.error}',
                          );
                          return _Notice('${course.label} 단원 목록을 열지 못했어요.');
                        }
                        final catalog = snapshot.data;
                        if (catalog == null) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (catalog.isEmpty) {
                          return const _Notice('아직 준비된 단원이 없어요.');
                        }
                        return _treeMap(catalog, course);
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

typedef _UnitData = ({
  InformaticsConcept concept,
  InformaticsPractice? practice,
});

class _InformaticsUnitScreen extends ConsumerStatefulWidget {
  const _InformaticsUnitScreen({
    required this.unit,
    this.jumpToConcept = false,
    this.jumpToStage,
  });

  final InformaticsCatalogEntry unit;
  final bool jumpToConcept;
  final InformaticsPracticeStage? jumpToStage;

  @override
  ConsumerState<_InformaticsUnitScreen> createState() =>
      _InformaticsUnitScreenState();
}

class _InformaticsUnitScreenState
    extends ConsumerState<_InformaticsUnitScreen> {
  late final Future<_UnitData> _data = _load();

  Future<_UnitData> _load() async =>
      (concept: widget.unit.concept, practice: widget.unit.practice);

  Widget _conceptScreen(BuildContext context, InformaticsConcept concept) {
    return InformaticsConceptLesson(
      plan: concept.lesson.plan!,
      onFinish: () async {
        try {
          final progress = InformaticsProgress(
            await SharedPreferences.getInstance(),
          );
          await progress.finishConcept(widget.unit.id);
        } catch (_) {
          if (!context.mounted) return;
          ScaffoldMessenger.maybeOf(
            context,
          )?.showSnackBar(const SnackBar(content: Text('개념 진도를 저장하지 못했어요.')));
        }
        if (context.mounted) Navigator.of(context).pop();
      },
    );
  }

  Widget _practiceScreen(
    InformaticsPractice practice,
    InformaticsPracticeStage stage,
  ) => InformaticsPracticeScreen(
    practice: practice,
    stage: stage,
    course: widget.unit.course,
    onSubmitted: (score) async {
      final prefs = await SharedPreferences.getInstance();
      final progress = InformaticsProgress(prefs);
      await progress.submit(widget.unit.id, stage, score);
      if (!InformaticsProgress.earnsOrb(stage, score) || !mounted) return null;
      if (!GradeRewardPolicy.eligibleForId(
        prefs,
        widget.unit.concept.lesson.treeId,
      )) {
        return GradeRewardPolicy.reviewOnlyNote;
      }
      final wallet = ref.read(horongOrbControllerProvider.notifier);
      final claimed = await progress.claimOrb(
        widget.unit.id,
        (key) => wallet.earn(
          1,
          reason: '${widget.unit.course.label} 실전 2 첫 만점',
          dedupeKey: key,
        ),
      );
      return claimed ? '호롱의 구슬 +1' : null;
    },
  );

  Widget _unitMenu(BuildContext context, _UnitData data) {
    final lesson = data.concept.lesson;
    final practice = data.practice;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElemPaneLabel(
                  '${widget.unit.number.toString().padLeft(2, '0')}. ${lesson.title}',
                ),
                const SizedBox(height: 8),
                EyPaperCard(
                  child: Column(
                    children: [
                      _StageTile(
                        buttonKey: const ValueKey('informatics-concept'),
                        icon: Icons.forum_outlined,
                        title: '개념 학습',
                        subtitle: '호롱이와 대화하며 시작해요.',
                        current: true,
                        onTap: () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (routeContext) =>
                                _conceptScreen(routeContext, data.concept),
                          ),
                        ),
                      ),
                      const Divider(height: 10, color: EyChrome.line),
                      _StageTile(
                        buttonKey: const ValueKey('informatics-worksheet'),
                        icon: Icons.print_outlined,
                        title: '학습지·시험지 만들기',
                        subtitle: '개념과 문항을 골라 내보낼 수 있어요.',
                        onTap: () => openWorksheetExportForUnit(
                          context,
                          ref,
                          unit: informaticsWorksheet(widget.unit),
                        ),
                      ),
                      if (practice == null) ...[
                        const Divider(height: 10, color: EyChrome.line),
                        const _StageTile(
                          icon: Icons.lock_outline,
                          title: '문제 준비 중',
                          subtitle: '이 단원은 지금 개념 학습만 할 수 있어요.',
                        ),
                      ] else
                        for (final stage
                            in InformaticsPracticeStage.values) ...[
                          const Divider(height: 10, color: EyChrome.line),
                          _StageTile(
                            buttonKey: ValueKey(
                              'informatics-stage-${stage.name}',
                            ),
                            icon: switch (stage) {
                              InformaticsPracticeStage.ox => Icons.rule_rounded,
                              InformaticsPracticeStage.evidence =>
                                Icons.analytics_outlined,
                              InformaticsPracticeStage.practicalOne =>
                                Icons.assignment_outlined,
                              InformaticsPracticeStage.practicalTwo =>
                                Icons.insights_outlined,
                            },
                            title: informaticsStageTitle(stage),
                            subtitle: '${practice.pool(stage).length}문항',
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) =>
                                    _practiceScreen(practice, stage),
                              ),
                            ),
                          ),
                        ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<_UnitData>(
    future: _data,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        debugPrint('Informatics lesson ${widget.unit.id}: ${snapshot.error}');
        return ElemPageScaffold(
          title: widget.unit.title,
          body: const _Notice('이 단원의 자료를 열지 못했어요.'),
        );
      }
      final data = snapshot.data;
      if (data == null) {
        return ElemPageScaffold(
          title: widget.unit.title,
          body: const Center(child: CircularProgressIndicator()),
        );
      }
      if (widget.jumpToConcept) return _conceptScreen(context, data.concept);
      final stage = widget.jumpToStage;
      final practice = data.practice;
      if (stage != null && practice != null) {
        return _practiceScreen(practice, stage);
      }
      return ElemPageScaffold(
        title: widget.unit.title,
        body: _unitMenu(context, data),
      );
    },
  );
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.current = false,
    this.buttonKey,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool current;
  final Key? buttonKey;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final available = onTap != null;
    final button = current
        ? FilledButton(
            key: buttonKey,
            style: elemFilled(),
            onPressed: onTap,
            child: const Text('시작'),
          )
        : OutlinedButton(
            key: buttonKey,
            style: elemOutlined(),
            onPressed: onTap,
            child: Text(available ? '시작' : '준비 중'),
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            color: available ? EyChrome.ink : EyChrome.disabledInk,
            size: 28,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: EyChrome.ink,
                    fontSize: 17,
                    fontWeight: current ? FontWeight.w900 : FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: EyChrome.inkSoft,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          button,
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(padding: const EdgeInsets.all(16), child: Text(text)),
  );
}
