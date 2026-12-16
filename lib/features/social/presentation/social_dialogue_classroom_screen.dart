import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/core/exam/range_mock.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/social/domain/new_social_assessment.dart';
import 'package:morpheusmath/features/social/presentation/social_course_tree.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/social/data/social_concept_sources.g.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/features/social/domain/social_ox_bank.dart';

import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/social/domain/social_reviewed_exam_bank.dart';

import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/worksheet_export/learning_tree_actions.dart';
import 'package:morpheusmath/features/worksheet_export/src/model/worksheet_model.dart';
import 'reviewed_social_worksheet.dart';
import 'reviewed_social_assessment_item.dart';
import 'revised_classroom_result.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';

/// Lists only integrated-social lessons that have a playable dialogue.
class SocialDialogueClassroomScreen extends StatefulWidget {
  const SocialDialogueClassroomScreen({super.key, this.term})
    : assert(term == null || term == 1 || term == 2);
  final int? term;

  @override
  State<SocialDialogueClassroomScreen> createState() =>
      _SocialDialogueClassroomState();
}

class _SocialDialogueClassroomState
    extends State<SocialDialogueClassroomScreen> {
  String get _mapRoute => widget.term == null
      ? AppRoutes.socialIntegratedNew
      : Uri(
          path: AppRoutes.socialIntegratedNew,
          queryParameters: {'term': '${widget.term}'},
        ).toString();

  LearningPassSubject _pass(List<String> ids, int term) => reviewedSocialPass(
    courseId: 'social_integrated_reviewed_$term',
    title: '통합사회$term',
    titles: {
      for (final id in ids)
        if (id[3] == '$term') id: socialIntegratedById(id)!.title,
    },
    legacyFullPassStorageKey: term == 1
        ? StorageKeys.socialInt1TreeOwned
        : StorageKeys.socialInt2TreeOwned,
  );

  bool _started(BuildContext context, String id) {
    final store = lessonContainerOf(context)?.read(lessonMasteryStoreProvider);
    if (store == null) return false;
    final track = id.startsWith('INT1-')
        ? LessonTrack.socialInt1
        : LessonTrack.socialInt2;
    return LessonStage.values.any(
      (stage) => (store.bestStars(track, id, stage) ?? 0) > 0,
    );
  }

  Future<bool> _gate(
    BuildContext context,
    LearningPassSubject pass,
    String id,
  ) => ensureLearningPassUnit(
    context,
    subject: pass,
    unitId: id,
    started: _started(context, id),
    accent: SocialStudyChrome.seal,
  );

  Future<List<WorksheetUnitSpec>> _worksheets(LearningPassSubject pass) async {
    return Future.wait(
      pass.unitIds.map((id) async {
        final banks = await Future.wait([
          SocialReviewedExamBank.load(
            id,
            NewSocialAssessmentKind.csatStyle,
            dataPractice: true,
          ),
          SocialReviewedExamBank.load(id, NewSocialAssessmentKind.schoolExam),
          SocialReviewedExamBank.load(id, NewSocialAssessmentKind.csatStyle),
        ]);
        return reviewedSocialWorksheet(
          subject: pass,
          plan: socialConceptPlan(id)!,
          accent: SocialStudyChrome.seal,
          problems: [
            for (var band = 0; band < banks.length; band++)
              for (final item in banks[band])
                reviewedSocialExamProblem(
                  item,
                  WorksheetDifficulty.values[band],
                ),
          ],
        );
      }),
    );
  }

  bool _loadingMock = false;

  Future<void> _openRangeMock(List<String> ids) async {
    if (_loadingMock || ids.isEmpty) return;
    setState(() => _loadingMock = true);
    final bank = <String, Map<MockBand, List<SciencePredictItem>>>{};
    try {
      final entries = await Future.wait(
        ids.map((id) async {
          final content = await Future.wait([
            SocialReviewedExamBank.load(
              id,
              NewSocialAssessmentKind.csatStyle,
              dataPractice: true,
            ),
            SocialReviewedExamBank.load(id, NewSocialAssessmentKind.schoolExam),
            SocialReviewedExamBank.load(id, NewSocialAssessmentKind.csatStyle),
          ]);
          return MapEntry(id, {
            MockBand.low: content[0],
            MockBand.middle: content[1],
            MockBand.high: content[2],
          });
        }),
      );
      bank.addEntries(entries);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(const SnackBar(content: Text('모의시험 자료를 불러오지 못했어요.')));
      }
      return;
    } finally {
      if (mounted) setState(() => _loadingMock = false);
    }
    if (!mounted) return;

    Map<MockBand, List<SciencePredictItem>> pool(Set<String> unitIds) => {
      for (final band in MockBand.values)
        band: [for (final id in unitIds) ...?bank[id]?[band]],
    };
    MockQuota capacity(Set<String> unitIds) {
      final p = pool(unitIds);
      int count(MockBand band) => p[band]!.map((q) => q.id).toSet().length;
      return MockQuota(
        low: count(MockBand.low),
        middle: count(MockBand.middle),
        high: count(MockBand.high),
      );
    }

    final settings = await showRangeMockSetup(
      context,
      title: '통합사회 모의시험',
      units: [
        for (final id in ids)
          MockUnit(
            id: id,
            label: '통합사회${id[3]} · ${socialIntegratedById(id)!.title}',
          ),
      ],
      capacity: capacity,
      detail: '하: 자료해석 연습, 중: 실전 1 · 내신형, 상: 실전 2 · 새 자료형에서 뽑아요.',
    );
    if (!mounted || settings == null) return;
    for (final id in settings.unitIds) {
      if (!await _gate(context, _pass(ids, int.parse(id[3])), id) || !mounted)
        return;
    }
    final items = pickStrictRangeMock(
      pools: pool(settings.unitIds),
      quota: settings.quota,
      keyOf: (item) => item.id,
    );
    if (items == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('선택한 난이도에 문항이 부족해요. 범위나 문항 수를 조정해 주세요.')),
      );
      return;
    }
    await context.push(
      AppRoutes.curriculumExamSession,
      extra: CurriculumExamSessionArgs(
        titleKo: '통합사회 모의시험',
        timeLimit: Duration(minutes: settings.quota.total * 2),
        theme: CurriculumExamTheme.paper,
        accent: SocialStudyChrome.seal,
        items: items,
        mapRoute: _mapRoute,
        revealAnswersDuringExam: false,
        wrongNoteSubjectOf: (item) => item.id.startsWith('INT1-')
            ? 'social_integrated_reviewed_1'
            : item.id.startsWith('INT2-') ? 'social_integrated_reviewed_2' : null,
        showItemReviewDetails: true,
        reviewFigureAssets: const {
          'INT1-02-R2-09': 'assets/social/int1/INT1-02_R2-09_a.webp',
        },
      ),
    );
  }

  Future<void> _openReviewedExam(
    BuildContext context,
    String unitId,
    NewSocialAssessmentKind kind, {
    bool dataPractice = false,
  }) async {
    List<SciencePredictItem> items;
    try {
      items = await SocialReviewedExamBank.load(
        unitId,
        kind,
        dataPractice: dataPractice,
      );
      if (items.isEmpty) throw const FormatException('빈 시험지');
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(const SnackBar(content: Text('검수된 시험지를 불러오지 못했어요.')));
      }
      return;
    }
    if (!context.mounted) return;
    final part = dataPractice ? 'data' : kind.name;
    final title = dataPractice
        ? '3. 자료 해석'
        : kind == NewSocialAssessmentKind.schoolExam
        ? '실전 1 · 내신형'
        : '실전 2 · 새 자료형';
    // 실전은 문제은행(20문항)에서 한 번에 10문항씩 바꿔 가며 풀게 한다.
    final round = SocialReviewedExamBank.roundItems(
      items,
      count: dataPractice ? items.length : 10,
      round: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    final figures = unitId == 'INT1-02'
        ? const {'INT1-02-R2-09': 'assets/social/int1/INT1-02_R2-09_a.webp'}
        : const <String, String>{};
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AssessmentScreen(
          unit: socialIntegratedById(unitId)?.title ?? title,
          heading: title,
          mode: dataPractice || kind == NewSocialAssessmentKind.schoolExam
              ? AssessmentMode.practice1
              : AssessmentMode.practice2,
          items: [
            for (final item in round)
              reviewedSocialAssessmentItem(item, figure: figures[item.id]),
          ],
          subjectAccent: PaperTokens.socialAccent,
          subjectBadge: '사회',
          deferExplanation: !dataPractice,
          wrongNoteSubject: 'social_integrated_reviewed_${unitId[3]}',
          onCompleted: classroomResult(context, 'social', unitId, part),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ids = [
      for (final id in socialConceptSources.keys)
        if ((id.startsWith('INT1-') || id.startsWith('INT2-')) &&
            (widget.term == null || id.startsWith('INT${widget.term}-')) &&
            socialIntegratedById(id) != null &&
            socialConceptPlan(id) != null)
          id,
    ]..sort();

    final passes = {
      for (final term in [1, 2])
        if (ids.any((id) => id[3] == '$term')) term: _pass(ids, term),
    };

    return Theme(
      data: socialCourseTreeTheme(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.term == null ? '새 사회교실' : '통합사회${widget.term} 학습소',
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  for (final pass in passes.values)
                    LearningTreeActions(
                      subject: pass,
                      loadUnits: (_) => _worksheets(pass),
                      onMockExam: () => _openRangeMock(pass.unitIds),
                      mockKey: passes.length == 1
                          ? const ValueKey('social-range-mock-open')
                          : null,
                      unitStarted: _started,
                      accent: SocialStudyChrome.seal,
                    ),
                  if (ids.isEmpty) const Text('아직 준비된 대화형 단원이 없어요.'),
                  for (var i = 0; i < ids.length; i++) ...[
                    if (i == 0 || ids[i - 1][3] != ids[i][3])
                      SocialCourseSection('통합사회${ids[i][3]}'),
                    _treeRow(
                      context,
                      ids[i],
                      passes[int.parse(ids[i][3])]!,
                      ids
                          .take(i + 1)
                          .where((other) => other[3] == ids[i][3])
                          .length,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _treeRow(
    BuildContext context,
    String id,
    LearningPassSubject pass,
    int number,
  ) {
    Future<void> openConcept({bool ox = false}) async {
      if (!await _gate(context, pass, id) || !context.mounted) return;
      await context.push(
        Uri(
          path: '${AppRoutes.socialIntegratedNew}/lesson',
          queryParameters: {'unit': id, if (ox) 'mode': 'ox'},
        ).toString(),
      );
    }

    return SocialCourseTreeRow(
      keyPrefix: 'social-dialogue-unit',
      index: number,
      id: id,
      title: socialIntegratedById(id)!.title,
      open: openConcept,
      stages: [
        SocialCourseStage(
          ValueKey('social-dialogue-concept-$id'),
          '개념 대화',
          openConcept,
          status: '호롱이와 학습',
        ),
        SocialCourseStage(
          ValueKey('social-dialogue-ox-$id'),
          '개념 확인 OX',
          socialOxAssetsByUnit.containsKey(id)
              ? () => openConcept(ox: true)
              : null,
        ),
        SocialCourseStage(
          ValueKey('social-reviewed-$id-data'),
          '자료 해석',
          SocialReviewedExamBank.dataPracticeUnits.contains(id)
              ? () async {
                  if (!await _gate(context, pass, id) || !context.mounted)
                    return;
                  await _openReviewedExam(
                    context,
                    id,
                    NewSocialAssessmentKind.csatStyle,
                    dataPractice: true,
                  );
                }
              : null,
        ),
        for (final kind in NewSocialAssessmentKind.values)
          SocialCourseStage(
            ValueKey('social-reviewed-$id-${kind.name}'),
            kind == NewSocialAssessmentKind.schoolExam
                ? '실전 1 · 내신형'
                : '실전 2 · 새 자료형',
            SocialReviewedExamBank.assetByUnit.containsKey(id)
                ? () async {
                    if (!await _gate(context, pass, id) || !context.mounted)
                      return;
                    await _openReviewedExam(context, id, kind);
                  }
                : null,
          ),
      ],
    );
  }
}
