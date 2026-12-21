import 'dart:convert';
import 'dart:math';

import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/worksheet_export/learning_tree_actions.dart';
import 'package:morpheusmath/features/worksheet_export/live_assessment_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_dialogue.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_registry.dart';
import 'package:morpheusmath/features/science/presentation/science_classroom_palette.dart';
import 'package:morpheusmath/features/science/presentation/science_math_unit_map.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/concept_txt/concept_route.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

const biologyAssets = 'assets/science/biology_v7/';
const _figurePage = 'biology.v7.staticExplanation';

typedef BioJson = Map<String, dynamic>;

Future<Map<String, BioJson>> loadBiologyIndex(AssetBundle assets) async =>
    (jsonDecode(await assets.loadString('${biologyAssets}index.json'))
            as BioJson)
        .cast<String, BioJson>();

List<BioJson> biologyVisuals(BioJson unit) =>
    (unit['visual'] as List).cast<BioJson>();

List<AssessmentItem> biologyAssessment(
  BioJson unit,
  AssessmentMode mode, {
  bool coreOnly = false,
}) {
  final raw = (unit['assessment'][mode.name] as List).cast<BioJson>();
  return [
    for (final q in raw)
      if (!coreOnly || q['level'] == '핵심학습')
        AssessmentItem(
          id: q['id'] as String,
          prompt: q['prompt'] as String,
          explanation: q['explanation'] as String,
          wholeStatementOx: mode == AssessmentMode.ox,
          falseClause: q['isTrue'] == false ? 0 : null,
          options: List<String>.from(q['options'] as List? ?? const []),
          correctOption: q['correctIndex'] as int?,
          material: q['material'] is String
              ? (_) => Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(q['material'] as String),
                )
              : null,
        ),
  ];
}

/// Keep the assessed evidence as selectable text and tables in PDF and Word.
List<ProblemMaterial>? biologyPrintMaterial(BioJson unit, String itemId) {
  for (final mode in AssessmentMode.values) {
    final pool = unit['assessment'][mode.name] as List?;
    if (pool == null) continue;
    for (final q in pool.cast<BioJson>()) {
      if (q['id'] != itemId || q['material'] is! String) continue;
      final out = <ProblemMaterial>[];
      final lines = (q['material'] as String)
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();
      for (var i = 0; i < lines.length;) {
        final start = i++;
        if (lines[start].contains('|')) {
          while (i < lines.length && lines[i].contains('|')) {
            i++;
          }
          final rows = [
            for (final line in lines.sublist(start, i))
              line.split('|').map((cell) => cell.trim()).toList(),
          ];
          if (rows.length > 1 &&
              rows.every((row) => row.length == rows.first.length)) {
            out.add(MaterialTable(rows));
            continue;
          }
        }
        out.add(
          MaterialPassage([
            for (final line in lines.sublist(start, i)) ('', line),
          ]),
        );
      }
      return out;
    }
  }
  return null;
}

List<BioJson> _figuresOf(BioJson unit, int step) => [
  for (final v in biologyVisuals(unit))
    if (v['trigger'] == 'exact_dialogue' && v['step'] == step) v,
];

void
registerBiologyFigurePage() => ElemPageRegistry.registerExtra(_figurePage, (c) {
  final raw = c.field('beat${c.beatIndex}');
  // Only the exact explanation beat can display artwork, never an assessment prompt.
  if (raw.isEmpty || c.step.beats[c.beatIndex].prompt != null) {
    return buildElemPageDialogue(c);
  }
  final cards = (jsonDecode(raw) as List).cast<BioJson>();
  final art = ElemTextScalePane.left(
    child: ListView(
      padding: const EdgeInsets.all(8),
      children: [for (final art in cards) _BiologyFigure(art)],
    ),
  );
  final chat = ElemTextScalePane.right(child: c.chat());
  return LayoutBuilder(
    builder: (_, box) => box.maxWidth >= 680
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 12, child: art),
              const SizedBox(width: 10),
              Expanded(flex: 9, child: chat),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: art),
              const SizedBox(height: 6),
              Expanded(flex: 5, child: chat),
            ],
          ),
  );
});

ElemConceptStep _figureStep(
  ElemConceptStep step,
  List<ElemStepBeat> beats,
  List<BioJson> figures,
) {
  // The shared parser can attach a question to its preceding explanation.
  // Split only illustrated explanations to keep the figure off the question.
  final displayBeats = <ElemStepBeat>[
    for (final beat in beats)
      if (!beat.student &&
          beat.prompt != null &&
          figures.any(
            (v) => beat.speech.contains(v['exactAnchor'] as String),
          )) ...[
        ElemStepBeat(
          speech: beat.speech,
          boardExpr: beat.boardExpr,
          boardWork: beat.boardWork,
          boardRule: beat.boardRule,
          figure: beat.figure,
        ),
        ElemStepBeat(prompt: beat.prompt),
      ] else
        beat,
  ];
  final byBeat = <int, List<BioJson>>{};
  for (final v in figures) {
    final anchor = v['exactAnchor'] as String;
    final indices = [
      for (final (i, beat) in displayBeats.indexed)
        if (!beat.student &&
            beat.prompt == null &&
            beat.speech.contains(anchor))
          i,
    ];
    if (indices.length != 1) {
      throw FormatException('그림의 정확한 대사 위치 불일치: ${v['file']}');
    }
    byBeat.putIfAbsent(indices.single, () => []).add(v);
  }
  return ElemConceptStep(
    title: step.title,
    beats: List.unmodifiable(displayBeats),
    type: byBeat.isEmpty ? step.type : _figurePage,
    fields: {
      ...step.fields,
      for (final e in byBeat.entries) 'beat${e.key}': jsonEncode(e.value),
    },
  );
}

Future<ElemLessonPlan> loadBiologyPlan(
  AssetBundle assets,
  String id,
  BioJson unit,
) async {
  final raw = await assets.loadString('$biologyAssets$id.txt');
  final converted = convertSocialConceptTxt(
    raw,
    subject: ConceptSubject.science,
    knownUnitIds: {id},
  );
  if (!converted.ok || converted.route.label != '생명과학') {
    throw FormatException('$id 개념 원고 오류: ${converted.issues.join(' / ')}');
  }
  final parsed = ElemConceptMarkdown.parseDocument(converted.converted);
  final plan = parsed.single.plan!;
  final steps = <ElemConceptStep>[];
  final supplements = <ElemConceptStep>[];
  int? supplementAfter;
  var stepNo = 0;
  final optional = (unit['optionalLearning'] as List)
      .cast<BioJson>()
      .where((d) => d['kind'] == 'dialogue_and_question')
      .firstOrNull;
  for (final step in plan.steps) {
    if (step.isIntro) {
      steps.add(step);
      continue;
    }
    stepNo++;
    final figures = _figuresOf(unit, stepNo);
    if (optional?['step'] == stepNo) {
      final start = step.beats.indexWhere(
        (b) => b.speech.contains(optional!['start_anchor'] as String),
      );
      if (start < 1) throw FormatException('$id 보충학습 위치 없음');
      final main = step.beats.take(start).toList();
      final ext = step.beats.skip(start).toList();
      final side = figures
          .where(
            (v) => ext.any(
              (beat) => beat.speech.contains(v['exactAnchor'] as String),
            ),
          )
          .toList();
      steps.add(
        _figureStep(
          step,
          main,
          figures.where((v) => !side.contains(v)).toList(),
        ),
      );
      supplements.add(
        _figureStep(
          ElemConceptStep(title: '심화학습 · ${step.title}', beats: ext),
          ext,
          side,
        ),
      );
      supplementAfter = stepNo;
    } else {
      steps.add(_figureStep(step, step.beats, figures));
    }
  }
  return ElemLessonPlan(
    unitId: plan.unitId,
    treeId: plan.treeId,
    title: plan.title,
    steps: List.unmodifiable(steps),
    supplements: List.unmodifiable(supplements),
    supplementAfter: supplementAfter,
  );
}

class BiologyV7Classroom extends StatefulWidget {
  const BiologyV7Classroom({super.key});

  @override
  State<BiologyV7Classroom> createState() => _BiologyV7ClassroomState();
}

class _BiologyV7ClassroomState extends State<BiologyV7Classroom> {
  Future<Map<String, BioJson>>? _data;
  bool _opening = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= loadBiologyIndex(DefaultAssetBundle.of(context));
  }

  void _review(String id, BioJson unit) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text('${unit['title']} · 핵심정리')),
        body: ListView(
          key: ValueKey('biology-review-$id'),
          padding: const EdgeInsets.all(12),
          children: [
            for (final art in biologyVisuals(unit))
              if (art['trigger'] == 'review_only')
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: _BiologyFigure(art),
                  ),
                ),
          ],
        ),
      ),
    ),
  );

  Future<void> _concept(String id, BioJson unit) async {
    if (_opening) return;
    _opening = true;
    try {
      final plan = await loadBiologyPlan(
        DefaultAssetBundle.of(context),
        id,
        unit,
      );
      if (!mounted) return;
      registerBiologyFigurePage();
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
    } on FormatException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      _opening = false;
    }
  }

  void _assessment(BioJson unit, AssessmentMode mode) {
    final items = biologyAssessment(
      unit,
      mode,
      coreOnly: mode == AssessmentMode.ox,
    )..shuffle(Random());
    final draw = List<AssessmentItem>.unmodifiable(
      mode == AssessmentMode.ox ? items.take(10) : items,
    );
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AssessmentScreen(
          wrongNoteSubject: _course.id,
          unit: unit['title'] as String,
          items: draw,
          mode: mode,
        ),
      ),
    );
  }

  static const _accent = Color(0xFF36766E);
  static const _course = WorksheetCourse(
    id: 'biology-v7',
    label: '생명과학',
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
    final bundle = DefaultAssetBundle.of(context);
    final model = await _data!;
    return [
      for (final id in model.keys)
        _worksheetUnit(
          id,
          model[id]!,
          await loadBiologyPlan(bundle, id, model[id]!),
        ),
    ];
  }

  WorksheetUnitSpec _worksheetUnit(
    String id,
    BioJson unit,
    ElemLessonPlan plan,
  ) => worksheetUnitFromAssessmentItems(
    course: _course,
    id: id,
    title: unit['title'] as String,
    printMaterials: (item) => biologyPrintMaterial(unit, item.id),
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
      WorksheetDifficulty.easy: biologyAssessment(
        unit,
        AssessmentMode.ox,
        coreOnly: true,
      ),
      WorksheetDifficulty.normal: biologyAssessment(
        unit,
        AssessmentMode.practice1,
      ),
      WorksheetDifficulty.hard: biologyAssessment(
        unit,
        AssessmentMode.practice2,
      ),
    },
  );

  ScienceMathMapUnit _unit(
    String id,
    BioJson unit,
    LearningPassSubject subject,
  ) {
    final num = int.parse(id.substring(4));
    return ScienceMathMapUnit(
      id: id,
      title: unit['title'] as String,
      number: num,
      section: switch (num) {
        <= 3 => '생명과학의 이해',
        <= 8 => '생명 시스템과 물질대사',
        <= 12 => '생태계와 환경',
        <= 22 => '항상성과 몸의 조절·방어',
        <= 26 => '유전과 세포 분열',
        _ => '진화와 생물다양성',
      },
      onTap: () => _open(subject, id, () => _concept(id, unit)),
      stages: [
        ScienceMathMapStage(
          'biology-map-$id-concept',
          '개념 대화',
          '호롱이와 학습',
          () => _open(subject, id, () => _concept(id, unit)),
        ),
        for (final mode in [
          AssessmentMode.ox,
          AssessmentMode.practice1,
          AssessmentMode.practice2,
        ])
          ScienceMathMapStage(
            'biology-map-$id-${mode.name}',
            mode.title,
            '10문항',
            () => _open(subject, id, () => _assessment(unit, mode)),
          ),
        ScienceMathMapStage(
          'biology-map-$id-summary',
          '핵심정리',
          '정리 자료',
          () => _open(subject, id, () => _review(id, unit)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ScienceClassroomPalette.background,
    appBar: ScienceClassroomPalette.appBar(const Text('생명과학 · 2022 개정')),
    body: FutureBuilder(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('생명과학 자료를 불러오지 못했어요.'));
        }
        final data = snapshot.data;
        if (data == null)
          return const Center(child: CircularProgressIndicator());
        final ids = data.keys.toList(growable: false);
        final subject = _subject(ids, {
          for (final id in ids) id: data[id]!['title'] as String,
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
                id: 'biology-v7-map',
                unitKeyPrefix: 'biology-unit',
                units: [
                  for (final e in data.entries) _unit(e.key, e.value, subject),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _BiologyFigure extends StatelessWidget {
  const _BiologyFigure(this.art);
  final BioJson art;

  @override
  Widget build(BuildContext context) {
    final file = art['file'] as String;
    final alt = art['alt'] as String;
    Widget artwork(BoxFit fit) => Image.asset(
      '$biologyAssets$file',
      key: ValueKey('biology-art-$file'),
      semanticLabel: alt,
      fit: fit,
      errorBuilder: (_, _, _) => const Text('그림을 읽지 못했어요.'),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            InkWell(
              onTap: () => showDialog<void>(
                context: context,
                builder: (c) => Dialog(
                  child: SizedBox(
                    width: 650,
                    height: 620,
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: CloseButton(
                            onPressed: () => Navigator.of(c).pop(),
                          ),
                        ),
                        Expanded(
                          child: InteractiveViewer(
                            maxScale: 4,
                            child: artwork(BoxFit.contain),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              child: artwork(BoxFit.contain),
            ),
            Text(alt),
          ],
        ),
      ),
    );
  }
}
