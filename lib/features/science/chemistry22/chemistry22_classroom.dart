import '../presentation/science_classroom_palette.dart';
import '../presentation/science_math_unit_map.dart';
import 'dart:convert';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/worksheet_export/learning_tree_actions.dart';
import 'package:morpheusmath/features/worksheet_export/live_practice_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart'
    show registerSocialConceptFigures;
import 'package:morpheusmath/templates/concept_txt/concept_route.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'chemistry22_molecule_lab.dart';

const chemistry22Assets = 'assets/science/chemistry_2022/';
const chemistry22Areas = [
  ('화학의 언어', 1, 3),
  ('물질의 구조와 성질', 4, 7),
  ('화학 평형', 8, 11),
  ('역동적인 화학 반응', 12, 15),
];
const chemistry22Themes = [
  '화학의 사회적 기여',
  '입자 수·질량·기체 부피와 몰',
  '화학 반응식과 양적 관계',
  '화학 결합의 전기적 성질',
  '전기 음성도와 결합의 극성',
  '루이스 전자점식과 분자 구조',
  '분자 구조와 물질의 성질',
  '가역 반응과 동적 평형',
  '농도와 평형 상수',
  '반응 지수와 반응 방향',
  '조건 변화와 평형 이동',
  '물의 자동 이온화와 pH',
  '몰 농도와 표준 용액',
  '강산·강염기의 중화',
  '중화 적정과 미지 농도',
];
String chemistry22Id(int n) => 'CHEM22-${n.toString().padLeft(2, '0')}';

final chemistry22LearningPass = LearningPassSubject(
  id: 'science_live.chemistry22',
  title: '화학',
  tier: LearningPassTier.high,
  unitIds: [
    for (final (_, first, _) in chemistry22Areas) 'chemistry22-area-$first',
  ],
  unitTitles: {
    for (final (title, first, _) in chemistry22Areas)
      'chemistry22-area-$first': title,
  },
  supportsWorksheet: true,
  ledgerCategory: StarLedgerCategory.scienceLesson,
);

String? chemistry22PassUnitOf(String id) {
  final n = int.tryParse(id.replaceFirst(RegExp(r'^CHEM22-'), ''));
  if (n == null ||
      n < 1 ||
      n > chemistry22Themes.length ||
      chemistry22Id(n) != id)
    return null;
  for (final (_, first, last) in chemistry22Areas) {
    if (n >= first && n <= last) return 'chemistry22-area-$first';
  }
  return null;
}

Future<List<WorksheetUnitSpec>> chemistry22LiveWorksheets(
  AssetBundle bundle,
  Set<String> assets,
) async {
  const course = WorksheetCourse(
    id: 'science_live.chemistry22',
    label: '화학',
    gradeLabel: '고등 일반선택',
    themeColor: 0xFF25599B,
  );
  return [
    for (var n = 1; n <= chemistry22Themes.length; n++)
      if (['concept.txt', 'practice.txt', 'runtime.json'].every(
        (ext) => assets.contains('$chemistry22Assets${chemistry22Id(n)}.$ext'),
      ))
        await _chemistry22Worksheet(bundle, assets, course, n),
  ];
}

Future<WorksheetUnitSpec> _chemistry22Worksheet(
  AssetBundle bundle,
  Set<String> assets,
  WorksheetCourse course,
  int n,
) async {
  final id = chemistry22Id(n);
  final lesson = await loadChemistry22Unit(bundle, id, assets);
  final steps = lesson.plan.steps.where((s) => !s.isIntro).toList();
  final summary = <ConceptBlock>[
    for (final step in steps)
      for (final line
          in step.beats
              .map((b) => b.boardRule.trim())
              .where((l) => l.isNotEmpty)
              .toSet())
        ConceptParagraph(line),
  ];
  return worksheetUnitFromPracticeBank(
    bundle: bundle,
    course: course,
    id: id,
    title: chemistry22Themes[n - 1],
    bank: lesson.bank,
    summary: summary.isEmpty && steps.isNotEmpty
        ? [
            for (final b in steps.last.beats)
              if (b.speech.trim().isNotEmpty && !b.student)
                ConceptParagraph(b.speech),
          ]
        : summary,
    explanation: [
      for (final step in steps) ...[
        ConceptHeading(step.title, level: 2),
        ConceptDialogue([
          for (final beat in step.beats)
            if (beat.speech.trim().isNotEmpty)
              (
                beat.student ? DialogueSpeaker.student : DialogueSpeaker.horong,
                beat.speech,
              ),
        ]),
      ],
    ],
  );
}

class Chemistry22Unit {
  const Chemistry22Unit(
    this.plan,
    this.bank,
    this.feedback,
    this.alts,
    this.hints,
  );
  final ElemLessonPlan plan;
  final PracticeBank bank;
  final Map<String, List<String>> feedback;
  final Map<String, String> alts;
  final Map<String, String> hints;

  List<AssessmentItem> items(PracticeStage stage, {int round = 0}) {
    if (stage == PracticeStage.ox) {
      return [
        for (final s in bank.draw(stage, 10, round: round))
          AssessmentItem(
            id: '${bank.unitId}-${s.id}',
            prompt: s.text,
            explanation: s.explanation,
            wholeStatementOx: true,
            falseClause: s.truth ? null : 0,
            correction: s.truth
                ? null
                : s.text.replaceFirst(s.errorPhrase!, s.correction!),
          ),
      ];
    }
    return [
      for (final q in bank.pool(stage))
        AssessmentItem(
          id: '${bank.unitId}-${q.id}',
          prompt: q.prompt,
          explanation: q.explanation,
          options: q.options,
          correctOption: q.answerIndex,
          optionFeedback: feedback[q.id] ?? const [],
          hint: stage == PracticeStage.evidence ? hints[q.id] : null,
          material: switch (bank.sources[q.sourceId]) {
            final source? => (_) => _Material(
              source: source,
              alt: alts[source.id],
            ),
            null => null,
          },
        ),
    ];
  }
}

Future<Chemistry22Unit> loadChemistry22Unit(
  AssetBundle bundle,
  String id,
  Set<String> assets,
) async {
  final rows = await Future.wait([
    bundle.loadString('$chemistry22Assets$id.concept.txt'),
    bundle.loadString('$chemistry22Assets$id.practice.txt'),
    bundle.loadString('$chemistry22Assets$id.runtime.json'),
  ]);
  registerSocialConceptFigures();
  final concept = convertSocialConceptTxt(
    rows[0],
    subject: ConceptSubject.science,
    knownUnitIds: {id},
    assetExists: assets.contains,
  );
  if (!concept.ok || concept.route.label != '화학') {
    throw FormatException('$id 대화 원고 오류: ${concept.issues.join(' / ')}');
  }
  final parsed = ElemConceptMarkdown.parseDocument(concept.converted);
  final plan = parsed.length == 1 ? parsed.single.plan : null;
  if (plan == null || plan.unitId != id)
    throw FormatException('단원 ID 불일치: $id');
  final bank = parsePracticeTxt(
    rows[1],
    expectedUnit: id,
    unitPattern: RegExp(r'^CHEM22-(0[1-9]|1[0-5])$'),
    imageExists: assets.contains,
  );
  final data = jsonDecode(rows[2]) as Map<String, dynamic>;
  final raw = data['feedback'] as Map<String, dynamic>;
  final feedback = <String, List<String>>{
    for (final q in bank.questions)
      if (raw[q.id] case final Map<String, dynamic> choices)
        q.id: [for (final option in q.options) choices[option] as String],
  };
  final alts = Map<String, String>.from(data['alts'] as Map);
  final hints = Map<String, String>.from(data['hints'] as Map);
  return Chemistry22Unit(plan, bank, feedback, alts, hints);
}

class Chemistry22Classroom extends StatefulWidget {
  const Chemistry22Classroom({super.key});
  @override
  State<Chemistry22Classroom> createState() => _Chemistry22ClassroomState();
}

class _Chemistry22ClassroomState extends State<Chemistry22Classroom> {
  AssetBundle? _bundle;
  Future<Set<String>>? _assets;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (!identical(_bundle, bundle)) {
      _bundle = bundle;
      _assets = AssetManifest.loadFromAssetBundle(
        bundle,
      ).then((v) => v.listAssets().toSet());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ScienceClassroomPalette.background,
    appBar: ScienceClassroomPalette.appBar(const Text('화학 · 2022 개정')),
    body: FutureBuilder(
      future: _assets,
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return const Center(child: Text('화학 자료 목록을 읽지 못했어요.'));
        final assets = snapshot.data;
        if (assets == null)
          return const Center(child: CircularProgressIndicator());
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: LearningTreeActions(
                subject: chemistry22LearningPass,
                loadUnits: (_) => chemistry22LiveWorksheets(_bundle!, assets),
                passUnitIdOf: chemistry22PassUnitOf,
                accent: const Color(0xFF25599B),
              ),
            ),
            Expanded(
              child: ScienceMathUnitMap(
                id: 'chemistry22-unit-list',
                unitKeyPrefix: 'chemistry22-unit',
                units: [
                  for (final (label, first, last) in chemistry22Areas)
                    for (var n = first; n <= last; n++)
                      _lesson(context, n, assets, label),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );

  ScienceMathMapUnit _lesson(
    BuildContext context,
    int n,
    Set<String> assets,
    String area,
  ) {
    final id = chemistry22Id(n);
    final ready = [
      'concept.txt',
      'practice.txt',
      'runtime.json',
    ].every((k) => assets.contains('$chemistry22Assets$id.$k'));
    final title = chemistry22Themes[n - 1];
    Future<void> open({PracticeStage? stage, bool concept = false}) async {
      if (!ready) return;
      final passUnit = chemistry22PassUnitOf(id);
      if (passUnit == null) return;
      final canOpen = await ensureLearningPassUnit(
        context,
        subject: chemistry22LearningPass,
        unitId: passUnit,
      );
      if (!canOpen || !context.mounted) return;
      final future = loadChemistry22Unit(_bundle!, id, assets);
      final round = DateTime.now().millisecondsSinceEpoch % 997;
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => _Lesson(
            title: title,
            future: future,
            directConcept: concept,
            initialStage: stage,
            initialRound: round,
          ),
        ),
      );
    }

    return ScienceMathMapUnit(
      id: id,
      title: title,
      number: n,
      section: area,
      onTap: open,
      stages: [
        ScienceMathMapStage(
          'chemistry22-map-$id-concept',
          '개념 대화',
          ready ? '호롱이와 학습' : '준비 중',
          () => open(concept: true),
          available: ready,
        ),
        for (final stage in PracticeStage.values)
          ScienceMathMapStage(
            'chemistry22-map-$id-${stage.name}',
            _stageLabel(stage),
            ready ? '문제 풀기' : '준비 중',
            () => open(stage: stage),
            available: ready,
          ),
      ],
    );
  }
}

class _Lesson extends StatelessWidget {
  const _Lesson({
    required this.title,
    required this.future,
    this.initialStage,
    required this.initialRound,
    this.directConcept = false,
  });
  final String title;
  final Future<Chemistry22Unit> future;
  final PracticeStage? initialStage;
  final int initialRound;
  final bool directConcept;

  Widget _concept(BuildContext routeContext, Chemistry22Unit unit) =>
      ElemStepConceptView(
        title: unit.plan.title,
        plan: unit.plan,
        accumulateDialogue: true,
        stepPicker: true,
        wrapChoices: true,
        showRightScale: false,
        finishLabel: '학습 지도 돌아가기',
        onFinish: () => Navigator.of(routeContext).pop(),
      );

  Widget _practice(Chemistry22Unit unit, PracticeStage stage, {int? round}) {
    final items = unit.items(
      stage,
      round: round ?? DateTime.now().millisecondsSinceEpoch % 997,
    );
    if (items.isEmpty) return const Center(child: Text('준비 중'));
    return AssessmentScreen(
      wrongNoteSubject: chemistry22LearningPass.id,
      unit: title,
      heading: _stageLabel(stage),
      mode: switch (stage) {
        PracticeStage.ox => AssessmentMode.ox,
        PracticeStage.practicalTwo => AssessmentMode.practice2,
        _ => AssessmentMode.practice1,
      },
      items: items,
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Chemistry22Unit>(
    future: future,
    builder: (context, snapshot) {
      final unit = snapshot.data;
      if (unit != null && directConcept) return _concept(context, unit);
      if (unit != null && initialStage != null)
        return _practice(unit, initialStage!, round: initialRound);
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: snapshot.hasError
            ? const Center(child: Text('이 차시의 자료를 여는 데 문제가 생겼어요.'))
            : unit == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  ListTile(
                    key: const ValueKey('chemistry22-concept'),
                    leading: const Icon(Icons.forum_outlined),
                    title: const Text('개념 대화'),
                    subtitle: Text(unit.plan.title),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (routeContext) => _concept(routeContext, unit),
                      ),
                    ),
                  ),
                  if (unit.plan.unitId == 'CHEM22-06')
                    ListTile(
                      key: const ValueKey('chemistry22-molecule-lab'),
                      leading: const Icon(Icons.view_in_ar_outlined),
                      title: const Text('분자 모빌 체험'),
                      subtitle: const Text('다섯 분자를 돌려 보며 입체 구조를 확인해요.'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => const Chemistry22MoleculeLab(),
                        ),
                      ),
                    ),
                  for (final stage in PracticeStage.values)
                    _assessment(context, unit, stage),
                ],
              ),
      );
    },
  );

  Widget _assessment(
    BuildContext context,
    Chemistry22Unit unit,
    PracticeStage stage,
  ) {
    final label = _stageLabel(stage);
    final count = stage == PracticeStage.ox ? 10 : unit.bank.pool(stage).length;
    return ListTile(
      key: ValueKey('chemistry22-stage-${stage.name}'),
      leading: const Icon(Icons.fact_check_outlined),
      title: Text(label),
      subtitle: Text('$count문항'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(
        context,
      ).push<void>(MaterialPageRoute(builder: (_) => _practice(unit, stage))),
    );
  }
}

String _stageLabel(PracticeStage stage) => switch (stage) {
  PracticeStage.ox => '개념 OX',
  PracticeStage.evidence => '자료해석',
  PracticeStage.practicalOne => '실전문제 1',
  PracticeStage.practicalTwo => '실전문제 2',
};

class _Material extends StatelessWidget {
  const _Material({required this.source, this.alt});
  final PracticeSource source;
  final String? alt;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(source.title, style: Theme.of(context).textTheme.titleMedium),
      for (final text in source.body) Text(text),
      for (final row in source.rows) Text(row.join('  |  ')),
      if (source.image case final path?)
        Center(
          child: InkWell(
            onTap: () => showDialog<void>(
              context: context,
              builder: (dialogContext) => Dialog(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 820,
                    maxHeight: 620,
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: InteractiveViewer(
                          maxScale: 4,
                          child: Image.asset(
                            path,
                            fit: BoxFit.contain,
                            semanticLabel: alt ?? source.title,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: IconButton(
                          tooltip: '닫기',
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            child: Image.asset(
              path,
              height: 230,
              fit: BoxFit.contain,
              semanticLabel: alt ?? source.title,
            ),
          ),
        ),
    ],
  );
}
