import 'dart:math';

import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/worksheet_export/learning_tree_actions.dart';
import 'package:morpheusmath/features/worksheet_export/live_assessment_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/presentation/science_classroom_palette.dart';
import 'package:morpheusmath/features/science/presentation/science_math_unit_map.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'earth22_development_adapter.dart';
import 'earth22_presentation_adapter.dart';

class Earth22Classroom extends StatefulWidget {
  const Earth22Classroom({super.key});

  @override
  State<Earth22Classroom> createState() => _Earth22ClassroomState();
}

class _Earth22ClassroomState extends State<Earth22Classroom> {
  Future<Earth22DevelopmentIndex>? _index;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _index ??= Earth22DevelopmentIndex.load(DefaultAssetBundle.of(context));
  }

  void _concept(Earth22Json unit) {
    final plan = earth22LessonPlan(unit);
    registerEarth22VisualPage();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (routeContext) => ElemStepConceptView(
          title: plan.title,
          plan: plan,
          stepPicker: true,
          accumulateDialogue: true,
          wrapChoices: true,
          showRightScale: MediaQuery.sizeOf(routeContext).width >= 620,
          finishLabel: '단원 목록으로 돌아가기',
          onFinish: () => Navigator.of(routeContext).pop(),
        ),
      ),
    );
  }

  void _assessment(Earth22Json unit, Earth22AssessmentPhase phase) {
    final ordered = earth22AssessmentItems(unit, phase);
    // OX supplies a fresh core-sized draw; evidence-based sections keep the
    // authored source order so learners can connect subsequent questions.
    final all = ordered.toList();
    if (phase == Earth22AssessmentPhase.ox && all.length > 10) {
      all.shuffle(Random());
    }
    final items = phase == Earth22AssessmentPhase.ox
        ? all.take(10).toList(growable: false)
        : all;
    if (items.isEmpty) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AssessmentScreen(
          wrongNoteSubject: _course.id,
          heading: phase.title,
          unit: unit['title'] as String,
          items: items,
          mode: phase.screenMode,
        ),
      ),
    );
  }

  void _supplements(Earth22Json unit, List<Earth22Json> extras) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('지구과학 보충 평가')),
          body: ListView(
            children: [
              for (final extra in extras) ...[
                ListTile(title: Text(extra['title'] as String)),
                for (final phase in Earth22AssessmentPhase.values)
                  if (_length(extra, phase) > 0)
                    ListTile(
                      title: Text(phase.title),
                      subtitle: Text('${_length(extra, phase)}문항'),
                      onTap: () => _assessment(extra, phase),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  int _length(Earth22Json unit, Earth22AssessmentPhase phase) =>
      ((unit['assessment'] as Earth22Json)[phase.name] as List).length;

  static const _accent = Color(0xFF36766E);
  static const _course = WorksheetCourse(
    id: 'earth22-general',
    label: '지구과학',
    gradeLabel: '고등',
    themeColor: 0xFF36766E,
  );

  LearningPassSubject _subject(List<String> ids, Map<String, String> titles) =>
      LearningPassSubject(
        id: _course.id,
        title: _course.label,
        tier: LearningPassTier.high,
        ledgerCategory: StarLedgerCategory.scienceLesson,
        unitIds: ids,
        unitTitles: titles,
        supportsWorksheet: true,
      );

  Future<void> _open(
    LearningPassSubject subject,
    String id,
    VoidCallback action,
  ) async {
    if (!await ensureLearningPassUnit(
          context,
          subject: subject,
          unitId: id,
          accent: _accent,
        ) ||
        !mounted)
      return;
    action();
  }

  Future<List<WorksheetUnitSpec>> _worksheetUnits(BuildContext context) async {
    final model = await _index!;
    return [
      for (final id in model.lessonOrder)
        _worksheetUnit(
          id,
          model.units[id]!,
          earth22LessonPlan(model.units[id]!),
        ),
    ];
  }

  WorksheetUnitSpec _worksheetUnit(
    String id,
    Earth22Json unit,
    ElemLessonPlan plan,
  ) => worksheetUnitFromAssessmentItems(
    course: _course,
    id: id,
    title: unit['title'] as String,
    summary: [
      for (final beat in plan.steps.last.beats)
        if (!beat.student && beat.speech.trim().isNotEmpty)
          ConceptParagraph(beat.speech),
    ],
    explanation: [
      for (final step in plan.steps.where((s) => !s.isIntro).take(3)) ...[
        ConceptHeading(step.title, level: 2),
        for (final beat
            in step.beats
                .where((b) => !b.student && b.speech.trim().isNotEmpty)
                .take(2))
          ConceptParagraph(beat.speech),
      ],
    ],
    items: {
      WorksheetDifficulty.easy: earth22AssessmentItems(
        unit,
        Earth22AssessmentPhase.ox,
      ),
      WorksheetDifficulty.normal: [
        ...earth22AssessmentItems(unit, Earth22AssessmentPhase.dataPractice),
        ...earth22AssessmentItems(unit, Earth22AssessmentPhase.practice1),
      ],
      WorksheetDifficulty.hard: earth22AssessmentItems(
        unit,
        Earth22AssessmentPhase.practice2,
      ),
    },
  );

  ScienceMathMapUnit _unit(
    String id,
    Earth22Json unit,
    int number,
    LearningPassSubject subject,
  ) {
    final extras = (unit['optionalLearning'] as List).cast<Earth22Json>();
    return ScienceMathMapUnit(
      id: id,
      title: unit['title'] as String,
      number: number,
      section: switch (number) {
        <= 6 => '대기와 해양의 상호작용',
        <= 11 => '지구의 역사와 한반도의 암석',
        _ => '태양계 천체와 별·은하',
      },
      onTap: () => _open(subject, id, () => _concept(unit)),
      stages: [
        ScienceMathMapStage(
          'earth22-map-$id-concept',
          '개념 대화',
          '호롱이와 학습',
          () => _open(subject, id, () => _concept(unit)),
        ),
        for (final phase in Earth22AssessmentPhase.values)
          ScienceMathMapStage(
            'earth22-map-$id-${phase.name}',
            phase.title,
            '${phase == Earth22AssessmentPhase.ox ? min(10, _length(unit, phase)) : _length(unit, phase)}문항',
            () => _open(subject, id, () => _assessment(unit, phase)),
          ),
        if (extras.isNotEmpty)
          ScienceMathMapStage(
            'earth22-map-$id-supplements',
            '보충 평가',
            '선택 학습',
            () => _open(subject, id, () => _supplements(unit, extras)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ScienceClassroomPalette.background,
    appBar: ScienceClassroomPalette.appBar(const Text('지구과학 · 2022 개정')),
    body: FutureBuilder(
      future: _index,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('지구과학 자료를 불러오지 못했어요.'));
        }
        final model = snapshot.data;
        if (model == null)
          return const Center(child: CircularProgressIndicator());
        final ids = model.lessonOrder;
        final subject = _subject(ids, {
          for (final id in ids) id: model.units[id]!['title'] as String,
        });
        return Column(
          children: [
            SafeArea(
              top: false,
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: LearningTreeActions(
                  subject: subject,
                  accent: _accent,
                  loadUnits: _worksheetUnits,
                ),
              ),
            ),
            Expanded(
              child: ScienceMathUnitMap(
                id: 'earth22-general-map',
                unitKeyPrefix: 'earth22-unit',
                units: [
                  for (final (i, id) in model.lessonOrder.indexed)
                    _unit(id, model.units[id]!, i + 1, subject),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}
