import 'dart:math' show Random;
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/presentation/revised_classroom_result.dart';
import 'package:morpheusmath/features/social/presentation/social_course_tree.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:morpheusmath/templates/source_blocks/source_blocks.dart';

import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/worksheet_export/learning_tree_actions.dart';
import 'package:morpheusmath/features/worksheet_export/src/model/worksheet_model.dart';
import 'reviewed_social_worksheet.dart';

const socialElectiveAssets = 'assets/social/electives_2022/';
const socialElectiveCourses = <String, (String, int)>{
  '세계사': ('WHI', 13),
  '사회와 문화': ('SAC', 15),
  '동아시아 역사 기행': ('EAH', 12),
  '경제': ('ECO', 12),
};

// Ethics is independently registered until its lesson progress and 3F routing are wired.
const socialEthicsCourse = '윤리와 사상';
const socialLawPreviewCourse = '법과 사회';
const socialPoliticsPreviewCourse = '정치';
const socialKoreanGeographyPreviewCourse = '한국지리 탐구';
const socialUrbanFuturePreviewCourse = '도시의 미래 탐구';
const socialWorldCitizensGeographyCourse = '세계시민과 지리';
const socialHumanitiesEthicsCourse = '인문학과 윤리';
const socialInternationalRelationsCourse = '국제 관계의 이해';
const socialTravelGeographyCourse = '여행지리';
const socialModernWorldHistoryCourse = '역사로 탐구하는 현대 세계';
const socialProblemInquiryCourse = '사회문제 탐구';
const socialFinanceEconomyCourse = '금융과 경제생활';
const socialEthicsInquiryCourse = '윤리문제 탐구';
const socialClimateSustainabilityCourse = '기후변화와 지속가능한 세계';
const socialModernSocietyEthicsCourse = '현대사회와 윤리';

const _socialElectiveReviewCourses = {
  socialEthicsCourse: ('THT', 17),
  socialLawPreviewCourse: ('LAW', 13),
  socialPoliticsPreviewCourse: ('POL', 16),
  socialKoreanGeographyPreviewCourse: ('KGT', 15),
  socialUrbanFuturePreviewCourse: ('UFT', 12),
  socialWorldCitizensGeographyCourse: ('WCG', 13),
  socialHumanitiesEthicsCourse: ('HUE', 12),
  socialInternationalRelationsCourse: ('INTL', 12),
  socialTravelGeographyCourse: ('TRG', 12),
  socialModernWorldHistoryCourse: ('HMW', 14),
  socialProblemInquiryCourse: ('SPI', 12),
  socialFinanceEconomyCourse: ('FEL', 12),
  socialEthicsInquiryCourse: ('EIN', 13),
  socialClimateSustainabilityCourse: ('CCS', 12),
  socialModernSocietyEthicsCourse: ('MSE', 17),
};

bool isSocialElectiveAvailable(String course) =>
    socialElectiveCourses.containsKey(course) ||
    _socialElectiveReviewCourses.containsKey(course);

class SocialElectiveChapter {
  const SocialElectiveChapter(this.id, this.title);
  final String id, title;
}

Future<List<SocialElectiveChapter>> loadSocialElectiveCatalog(
  AssetBundle bundle,
  String course,
) async {
  final (prefix, count) =
      _socialElectiveReviewCourses[course] ?? socialElectiveCourses[course]!;
  final json =
      jsonDecode(await bundle.loadString('${socialElectiveAssets}catalog.json'))
          as Map<String, dynamic>;
  final result = [
    for (var i = 1; i <= count; i++)
      SocialElectiveChapter(
        '$prefix-${i.toString().padLeft(2, '0')}',
        json['$prefix-${i.toString().padLeft(2, '0')}'] as String,
      ),
  ];
  if (result.any((c) => c.title.isEmpty)) {
    throw const FormatException('사회 단원 제목 누락');
  }
  return result;
}

class SocialElectiveUnit {
  const SocialElectiveUnit(this.plan, this.bank, this.recap);
  final ElemLessonPlan plan;
  final PracticeBank bank;
  final ConceptRecap? recap;

  WidgetBuilder? _material(String? id) {
    final source = bank.sources[id];
    return source == null
        ? null
        : (_) => PracticeSourceView(
            key: ValueKey('social-elective-source-${source.id}'),
            source: source,
          );
  }

  static int _stableSeed(String key) {
    var seed = 0;
    for (final c in key.codeUnits) {
      seed = (seed * 131 + c) & 0x7fffffff;
    }
    return seed;
  }

  static final _optionNumberRef = RegExp(
    r'(?<!규칙\s)(?<!원칙\s)(?<!조건\s)(?<!단계\s)(?:정답은\s*[①②③④⑤]|(?:^|[\s.])(?:[①②③④⑤](?:[·,]\s*[①②③④⑤])*(?:[은는이가]|예요|이에요|\s)|[1-5]번))',
  );

  List<AssessmentItem> items(PracticeStage stage, {int round = 0}) {
    final questions = bank.pool(stage).toList();
    if (questions.length > 1) {
      questions.shuffle(Random(_stableSeed('${bank.unitId}/${stage.name}/q/$round')));
    }
    // 실전1·실전2는 객관식 문항만 낸다. 조합에 쓰이지 않은 진술을
    // 따로 내면 OX가 실전 문항 사이에 섞여 출력이 어긋난다.
    final List<PracticeStatement> statements;
    if (stage == PracticeStage.ox) {
      statements = bank.draw(stage, 10, round: round);
    } else if (stage == PracticeStage.evidence) {
      final rawEvidence = bank.statementPool(stage).toList();
      if (rawEvidence.any((s) => s.pairId != null)) {
        final groupCount = rawEvidence.map((s) => bank.pairGroupOf(s.id)).toSet().length;
        statements = bank.draw(stage, groupCount, round: round);
      } else {
        rawEvidence.shuffle(Random(_stableSeed('${bank.unitId}/${stage.name}/s/$round')));
        statements = rawEvidence;
      }
    } else {
      statements = const <PracticeStatement>[];
    }
    return [
      for (final s in statements)
        AssessmentItem(
          id: '${bank.unitId}-${s.id}',
          prompt: s.text,
          explanation: s.explanation,
          wholeStatementOx: true,
          falseClause: s.truth ? null : 0,
          correction: s.truth || s.errorPhrase == null || s.correction == null
              ? null
              : s.text.replaceFirst(s.errorPhrase!, s.correction!),
          material: _material(s.sourceId),
        ),
      for (final q in questions)
        () {
          var options = q.options;
          var correctOption = q.answerIndex;
          if (correctOption != null &&
              options.length >= 2 &&
              !_optionNumberRef.hasMatch(q.explanation)) {
            final order = [for (var i = 0; i < options.length; i++) i];
            order.shuffle(
              Random(_stableSeed('${bank.unitId}/${stage.name}/${q.id}/opt/$round')),
            );
            options = [for (final i in order) q.options[i]];
            correctOption = order.indexOf(q.answerIndex!);
          }
          return AssessmentItem(
            id: '${bank.unitId}-${q.id}',
            prompt: q.bogi.isEmpty
                ? q.prompt
                : [
                    q.prompt,
                    '',
                    '〈보기〉',
                    for (final (label, id) in q.bogi)
                      '$label. ${bank.statements[id]!.text}',
                  ].join('\n'),
            explanation: q.explanation,
            options: options,
            correctOption: correctOption,
            material: _material(q.sourceId),
            wholeStatementOx: q.answerIndex == null,
            falseClause: q.answer == 'X' ? 0 : null,
            correction: q.correction,
          );
        }(),
    ];
  }
}

Future<SocialElectiveUnit> loadSocialElectiveUnit(
  AssetBundle bundle,
  String course,
  String id,
) async {
  final files = await Future.wait<String>([
    bundle.loadString('$socialElectiveAssets$id.txt'),
    bundle.loadString('$socialElectiveAssets$id.practice.txt'),
  ]);
  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  final assets = manifest.listAssets().toSet();
  registerSocialConceptFigures();
  final concept = convertSocialConceptTxt(
    files[0],
    knownUnitIds: {id},
    assetExists: assets.contains,
  );
  // 일부 원고는 「@교과 사회 · 국제 관계의 이해」처럼 교과 갈래를 앞에 붙여 적는다.
  final routeLabel = concept.route.label.replaceAll(' ', '').replaceFirst(RegExp(r'^사회[·:]'), '');
  if (!concept.ok || routeLabel != course.replaceAll(' ', '')) {
    throw FormatException('사회 대화 원고 오류: $id ${concept.issues.join(' / ')}');
  }
  final lesson = ElemConceptMarkdown.parseDocument(
    splitConceptRecap(concept.converted).body,
  ).single.plan;
  if (lesson == null || lesson.unitId != id || lesson.steps.isEmpty) {
    throw FormatException('사회 단원 ID 불일치: $id');
  }
  final bank = parsePracticeTxt(
    files[1],
    expectedUnit: id,
    unitPattern: switch (course) {
      socialEthicsCourse => RegExp(r'^THT-(?:0[1-9]|1[0-7])$'),
      socialLawPreviewCourse => RegExp(r'^LAW-(?:0[1-9]|1[0-3])$'),
      socialPoliticsPreviewCourse => RegExp(r'^POL-(?:0[1-9]|1[0-6])$'),
      socialKoreanGeographyPreviewCourse => RegExp(r'^KGT-(?:0[1-9]|1[0-5])$'),
      socialUrbanFuturePreviewCourse => RegExp(r'^UFT-(?:0[1-9]|1[0-2])$'),
      socialWorldCitizensGeographyCourse => RegExp(r'^WCG-(?:0[1-9]|1[0-3])$'),
      socialHumanitiesEthicsCourse => RegExp(r'^HUE-(?:0[1-9]|1[0-2])$'),
      socialInternationalRelationsCourse => RegExp(r'^INTL-(?:0[1-9]|1[0-2])$'),
      socialTravelGeographyCourse => RegExp(r'^TRG-(?:0[1-9]|1[0-2])$'),
      socialModernWorldHistoryCourse => RegExp(r'^HMW-(?:0[1-9]|1[0-4])$'),
      socialProblemInquiryCourse => RegExp(r'^SPI-(?:0[1-9]|1[0-2])$'),
      socialFinanceEconomyCourse => RegExp(r'^FEL-(?:0[1-9]|1[0-2])$'),
      socialEthicsInquiryCourse => RegExp(r'^EIN-(?:0[1-9]|1[0-3])$'),
      socialClimateSustainabilityCourse => RegExp(r'^CCS-(?:0[1-9]|1[0-2])$'),
      socialModernSocietyEthicsCourse => RegExp(r'^MSE-(?:0[1-9]|1[0-7])$'),
      _ => RegExp(r'^(SAC|ECO|EAH|WHI)-[0-9]{2}$'),
    },
    imageExists: assets.contains,
  );
  return SocialElectiveUnit(
    lesson,
    bank,
    conceptRecapFromSource(concept.converted),
  );
}

const _stageNames = {
  PracticeStage.ox: '개념 OX',
  PracticeStage.evidence: '자료해석',
  PracticeStage.practicalOne: '실전문제 1',
  PracticeStage.practicalTwo: '실전문제 2',
};

class SocialElectiveClassroom extends StatefulWidget {
  const SocialElectiveClassroom({super.key, required this.course});
  final String course;

  @override
  State<SocialElectiveClassroom> createState() =>
      _SocialElectiveClassroomState();
}

class _SocialElectiveClassroomState extends State<SocialElectiveClassroom> {
  AssetBundle? _bundle;
  Future<List<SocialElectiveChapter>>? _chapters;
  bool _opening = false;

  LearningPassSubject _pass(
    List<SocialElectiveChapter> chapters,
  ) => reviewedSocialPass(
    courseId:
        'social_elective_reviewed_${chapters.first.id.split('-').first.toLowerCase()}',
    title: widget.course,
    titles: {for (final chapter in chapters) chapter.id: chapter.title},
  );

  Future<List<WorksheetUnitSpec>> _worksheets(
    LearningPassSubject pass,
    List<SocialElectiveChapter> chapters,
  ) async {
    return Future.wait(
      chapters.map((chapter) async {
        final unit = await loadSocialElectiveUnit(
          _bundle!,
          widget.course,
          chapter.id,
        );
        return reviewedSocialWorksheet(
          subject: pass,
          plan: unit.plan,
          accent: PaperTokens.socialAccent,
          problems: electiveSocialExamProblems(unit.bank),
        );
      }),
    );
  }

  Future<bool> _gate(LearningPassSubject pass, SocialElectiveChapter c) =>
      ensureLearningPassUnit(
        context,
        subject: pass,
        unitId: c.id,
        accent: PaperTokens.socialAccent,
      );

  Future<void> _openChapter(
    LearningPassSubject pass,
    SocialElectiveChapter c,
  ) async {
    if (!await _gate(pass, c) || !mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _SocialElectiveUnitScreen(
          chapter: c,
          lesson: loadSocialElectiveUnit(_bundle!, widget.course, c.id),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openStage(
    LearningPassSubject pass,
    SocialElectiveChapter chapter, {
    PracticeStage? stage,
  }) async {
    if (_opening) return;
    _opening = true;
    try {
      if (!await _gate(pass, chapter) || !mounted) return;
      final unit = await loadSocialElectiveUnit(
        _bundle!,
        widget.course,
        chapter.id,
      );
      if (!mounted) return;
      if (stage == null) {
        await _SocialElectiveUnitScreen.openConcept(context, chapter, unit);
      } else {
        await _SocialElectiveUnitScreen.openPractice(
          context,
          chapter,
          unit,
          stage,
        );
      }
    } catch (error) {
      debugPrint('사회 단원 ${chapter.id}: $error');
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('이 단원의 자료를 여는 데 문제가 생겼어요.')),
        );
      }
    } finally {
      _opening = false;
      if (mounted) setState(() {});
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (identical(bundle, _bundle)) return;
    _bundle = bundle;
    _chapters = loadSocialElectiveCatalog(bundle, widget.course);
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: socialCourseTreeTheme(context),
    child: Scaffold(
      appBar: AppBar(title: Text('${widget.course} · 2022 개정')),
      body: FutureBuilder<List<SocialElectiveChapter>>(
        future: _chapters,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('사회 단원 목록: ${snapshot.error}');
            return const Center(child: Text('단원 목록을 읽지 못했어요.'));
          }
          final chapters = snapshot.data;
          if (chapters == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (chapters.isEmpty) return const SizedBox.shrink();
          final pass = _pass(chapters);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  SocialCourseSection(widget.course),
                  LearningTreeActions(
                    subject: pass,
                    loadUnits: (_) => _worksheets(pass, chapters),
                    accent: PaperTokens.socialAccent,
                  ),
                  if (widget.course == socialLawPreviewCourse)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(8, 0, 8, 12),
                      child: Text('1~13차시 미리보기'),
                    ),
                  for (final (i, c) in chapters.indexed)
                    SocialCourseTreeRow(
                      keyPrefix: 'social-elective-unit',
                      id: c.id,
                      index: i + 1,
                      title: c.title,
                      stages: [
                        SocialCourseStage(
                          ValueKey('social-elective-map-${c.id}-concept'),
                          '개념 대화',
                          () => _openStage(pass, c),
                          status: classroomStatus(context, 'social', c.id, 'concept', '호롱이와 학습'),
                        ),
                        for (final stage in PracticeStage.values)
                          SocialCourseStage(
                            ValueKey(
                              'social-elective-map-${c.id}-${stage.name}',
                            ),
                            _stageNames[stage]!,
                            () => _openStage(pass, c, stage: stage),
                            status: classroomStatus(context, 'social', c.id, stage.name, '문제 풀기'),
                          ),
                      ],
                      open: () => _openChapter(pass, c),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _SocialElectiveUnitScreen extends StatelessWidget {
  const _SocialElectiveUnitScreen({
    required this.chapter,
    required this.lesson,
  });
  final SocialElectiveChapter chapter;
  final Future<SocialElectiveUnit> lesson;

  static Future<void> openConcept(
    BuildContext context,
    SocialElectiveChapter chapter,
    SocialElectiveUnit unit,
  ) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (routeContext) => SocialConceptDialogueScreen(
        title: chapter.title,
        plan: unit.plan,
        onFinish: () {
          classroomResult(routeContext, 'social', chapter.id, 'concept')(1, 1);
          Navigator.of(routeContext).pop();
        },
        finishLabel: '학습 메뉴로 돌아가기',
        recap: unit.recap,
        useUnitRecap: false,
      ),
    ),
  );

  static Future<void> openPractice(
    BuildContext context,
    SocialElectiveChapter chapter,
    SocialElectiveUnit unit,
    PracticeStage stage,
  ) async {
    final items = unit.items(
      stage,
      round: DateTime.now().millisecondsSinceEpoch % 997,
    );
    if (items.isEmpty) return;
    final mode = items.every((item) => item.correctOption == null)
        ? AssessmentMode.ox
        : stage == PracticeStage.practicalTwo
        ? AssessmentMode.practice2
        : AssessmentMode.practice1;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AssessmentScreen(
          unit: chapter.title,
          heading: _stageNames[stage],
          subjectAccent: PaperTokens.socialAccent,
          subjectBadge: '사회',
          wrongNoteSubject: 'social_elective_reviewed_${chapter.id.split('-').first.toLowerCase()}',
          mode: mode,
          items: items,
          onCompleted: classroomResult(context, 'social', chapter.id, stage.name),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(chapter.title)),
    body: FutureBuilder<SocialElectiveUnit>(
      future: lesson,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('사회 단원 ${chapter.id}: ${snapshot.error}');
          return const Center(child: Text('이 단원의 자료를 여는 데 문제가 생겼어요.'));
        }
        final unit = snapshot.data;
        if (unit == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            ListTile(
              key: const ValueKey('social-elective-concept'),
              leading: const Icon(Icons.chat_bubble_outline),
              title: const Text('개념 대화'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openConcept(context, chapter, unit),
            ),
            for (final stage in PracticeStage.values)
              ListTile(
                key: ValueKey('social-elective-stage-${stage.name}'),
                leading: const Icon(Icons.fact_check_outlined),
                title: Text(_stageNames[stage]!),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openPractice(context, chapter, unit, stage),
              ),
          ],
        );
      },
    ),
  );
}
