import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_live_worksheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_revised_course.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/biology_v7/biology_v7_classroom.dart';
import 'package:morpheusmath/features/science/chemistry22/chemistry22_classroom.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/earth22_general/earth22_development_adapter.dart';
import 'package:morpheusmath/features/science/earth22_general/earth22_presentation_adapter.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_topic_screen.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/reviewed_social_worksheet.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// A small course-specific report, intentionally not stored as core admission
/// result, daily mission feedback or promotion.
class RevisedCourseDiagnosticResultScreen extends StatelessWidget {
  const RevisedCourseDiagnosticResultScreen({
    super.key,
    required this.course,
    required this.result,
  });

  final EntranceRevisedCourse course;
  final EntranceSubjectResult result;

  @override
  Widget build(BuildContext context) {
    final attempted = result.itemScores.length;
    final right = result.itemScores.where((e) => e.correct).length;
    final weak = {for (final item in result.weakItemScores) item.levelId: item};
    return MathDiagnosticPaperScaffold(
      title: '${course.label} 진단 결과',
      bottom: FilledButton(
        onPressed: () => Navigator.of(context).maybePop(),
        child: const Text('과목 선택으로'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '응답 $attempted문항 중 $right문항 정답',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: SocialStudyChrome.ink,
                  ),
                ),
                const SizedBox(height: 5),
                const Text('고른 과목의 짧은 표본이에요. 입학 진단 기록에는 반영하지 않아요.'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '다시 보면 좋은 단원',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                if (weak.isEmpty) const Text('응답한 문항에서는 틀린 단원이 없어요.'),
                for (final item in weak.values)
                  Material(
                    color: Colors.transparent,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(item.titleKo),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openRevisedCourseDiagnosticUnit(
                        context,
                        course,
                        item.levelId,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

LearningPassSubject _sciencePass(
  String id,
  String title,
  Map<String, String> titles,
) => LearningPassSubject(
  id: id,
  title: title,
  tier: LearningPassTier.high,
  ledgerCategory: StarLedgerCategory.scienceLesson,
  unitIds: titles.keys.toList(growable: false),
  unitTitles: titles,
  supportsWorksheet: true,
);

/// Reuse the normal learning pass and open the exact concept from the report.
Future<void> openRevisedCourseDiagnosticUnit(
  BuildContext context,
  EntranceRevisedCourse course,
  String id,
) async {
  final bundle = DefaultAssetBundle.of(context);
  try {
    if (course.bank == EntranceCourseBank.social) {
      final catalog = await loadSocialElectiveCatalog(bundle, course.label);
      if (!catalog.any((chapter) => chapter.id == id)) return;
      final subject = reviewedSocialPass(
        courseId:
            'social_elective_reviewed_${catalog.first.id.split('-').first.toLowerCase()}',
        title: course.label,
        titles: {for (final chapter in catalog) chapter.id: chapter.title},
      );
      if (!context.mounted ||
          !await ensureLearningPassUnit(context, subject: subject, unitId: id))
        return;
      final unit = await loadSocialElectiveUnit(bundle, course.label, id);
      if (!context.mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (route) => SocialConceptDialogueScreen(
            title: unit.plan.title,
            plan: unit.plan,
            recap: unit.recap,
            finishLabel: '진단 결과로',
            onFinish: () => Navigator.of(route).maybePop(),
          ),
        ),
      );
      return;
    }
    if (course.bank == EntranceCourseBank.mechanics) {
      final group = MechEnergyCatalog.groupOf(id);
      if (group == null || MechEnergyCatalog.unitFor(id) == null || !context.mounted) return;
      final container = ProviderScope.containerOf(context, listen: false);
      final prefs = container.read(sharedPreferencesProvider);
      final records = container.read(scienceScoreRepositoryProvider).getAllBestRecords();
      final levels = MechEnergyCatalog.levelsOf(group);
      final i = levels.indexWhere((level) => level.id == id);
      if (i < 0) return;
      final open = ContentProgression.unlockAll(prefs) ||
          (prefs.getBool('science_tester_unlock') ?? false) ||
          LearningPassStore(prefs).ownsUnit(eyLearningPassSubject, group.zoneId) ||
          ContentProgression.directUnlockIds(prefs).contains(id) ||
          records.containsKey(id) ||
          i == 0 ||
          levels.take(i).every((level) => records.containsKey(level.id));
      if (!open) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('이 단원은 역학과 에너지에서 앞 학습을 마치면 열려요.'),
        ));
        return;
      }
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => EyTopicScreen(levelId: id, fromClassroom: true),
        ),
      );
      return;
    }

    final assets = (await AssetManifest.loadFromAssetBundle(
      bundle,
    )).listAssets().toSet();
    if (!context.mounted) return;
    late final ElemLessonPlan plan;
    switch (course.bank) {
      case EntranceCourseBank.social || EntranceCourseBank.mechanics:
        return;
      case EntranceCourseBank.scienceTxt:
        final stem = course.assetStem!;
        final paths =
            assets
                .where((a) => a.startsWith(stem) && a.endsWith('.practice.txt'))
                .toList()
              ..sort();
        final titles = {
          for (final path in paths)
            path.substring(
              path.lastIndexOf('/') + 1,
              path.length - '.practice.txt'.length,
            ): '',
        };
        if (!titles.containsKey(id)) return;
        for (final key in titles.keys) {
          final folder = stem.substring(0, stem.lastIndexOf('/') + 1);
          final raw = await bundle.loadString('$folder$key.txt');
          final match = RegExp(
            r'^@title[ \t]+(.+)$',
            multiLine: true,
          ).firstMatch(raw);
          titles[key] = match?.group(1)?.trim() ?? key;
        }
        final group = switch (id.split('-').first) {
          'PHY22' => 'physics22',
          'ESYS22' => 'esys22',
          'BG22' => 'bg22',
          'CM22' => 'cm22',
          'RW22' => 'rw22',
          'ME22' => 'me22',
          'EQ22' => 'eq22',
          _ => '',
        };
        if (group.isEmpty ||
            !context.mounted ||
            !await ensureLearningPassUnit(
              context,
              subject: _sciencePass(
                'science_live.$group',
                course.label,
                titles,
              ),
              unitId: id,
            ))
          return;
        registerSocialConceptFigures();
        plan = (await loadPhysics22Unit(bundle, id, assets)).plan;
      case EntranceCourseBank.chemistry:
        final group = chemistry22PassUnitOf(id);
        if (group == null ||
            !await ensureLearningPassUnit(
              context,
              subject: chemistry22LearningPass,
              unitId: group,
            ))
          return;
        plan = (await loadChemistry22Unit(bundle, id, assets)).plan;
      case EntranceCourseBank.biology:
        final index = await loadBiologyIndex(bundle);
        final unit = index[id];
        if (unit == null ||
            !context.mounted ||
            !await ensureLearningPassUnit(
              context,
              subject: _sciencePass('biology-v7', course.label, {
                for (final e in index.entries)
                  e.key: e.value['title'] as String,
              }),
              unitId: id,
            ))
          return;
        registerBiologyFigurePage();
        plan = await loadBiologyPlan(bundle, id, unit);
      case EntranceCourseBank.earth:
        final index = await Earth22DevelopmentIndex.load(bundle);
        final unit = index.units[id];
        if (unit == null ||
            !context.mounted ||
            !await ensureLearningPassUnit(
              context,
              subject: _sciencePass('earth22-general', course.label, {
                for (final key in index.lessonOrder)
                  key: index.units[key]!['title'] as String,
              }),
              unitId: id,
            ))
          return;
        registerEarth22VisualPage();
        plan = earth22LessonPlan(unit);
    }
    if (!context.mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (route) => ElemStepConceptView(
          title: plan.title,
          plan: plan,
          accumulateDialogue: true,
          stepPicker: true,
          wrapChoices: true,
          showRightScale: false,
          finishLabel: '진단 결과로',
          onFinish: () => Navigator.of(route).maybePop(),
        ),
      ),
    );
  } catch (e) {
    debugPrint('진단 복습 $id: $e');
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('단원 자료를 열지 못했어요.')));
  }
}
