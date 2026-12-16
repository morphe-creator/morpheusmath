import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/horong_mission/domain/daily_subject_mission_bank.dart';
import 'package:morpheusmath/features/horong_mission/domain/daily_subject_mission_sequence.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_worksheet.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_art.dart';
import 'package:morpheusmath/features/social/integration/revised_social_3f.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/reviewed_social_worksheet.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

typedef _MissionChapter = ({
  String id,
  String title,
  Future<List<AssessmentItem>> Function() questions,
  LearningPassSubject? pass,
  String? accessUnit,
});

WidgetBuilder? _material(SubjectMissionQuestion question) {
  if (question.scienceArt case final art?) {
    return (_) => SizedBox(height: 190, child: ElemSciArtView(art: art));
  }
  if (question.socialArt case final art?) {
    return (_) => SizedBox(
      height: 190,
      child: ElemSocialArtView(art: art, showStickers: false),
    );
  }
  if (question.passage case final passage?) return (_) => Text(passage);
  return null;
}

List<AssessmentItem> _commonQuestions(SubjectMissionUnit unit, DateTime day) =>
    [
      for (final question in unit.sample(day))
        AssessmentItem(
          id: question.id,
          prompt: question.prompt,
          explanation: question.explanation,
          options: question.choices,
          correctOption: question.correct,
          material: _material(question),
        ),
    ];

(LearningPassSubject?, String?) _passFor(
  LearnerGradeChoice grade,
  SubjectMissionUnit unit,
  List<SubjectMissionUnit> all,
) {
  final science = unit.subject == EntranceSubject.science;
  switch (entranceBandFor(grade)) {
    case EntranceBand.earlyElementary || EntranceBand.upperElementary:
      return (
        science
            ? LearningPassSubjects.elemScience(grade.index + 1)
            : LearningPassSubjects.elemSocial(grade.index + 1),
        unit.id,
      );
    case EntranceBand.middle:
      return (
        science
            ? LearningPassSubjects.midScienceV2(grade.index - 5)
            : LearningPassSubjects.midSocial(
                unit.id.startsWith('ms1-') ? 1 : 2,
              ),
        unit.id,
      );
    case EntranceBand.high:
      if (science) {
        final id = integratedSciencePassUnitOf(unit.id);
        final term = unit.id.startsWith('SCI2-') ? 2 : 1;
        return (LearningPassSubjects.highIntegratedScience(term), id);
      }
      final id = RevisedSocial3F.integratedConceptId(unit.id);
      final term = id?.startsWith('INT2-') == true ? 2 : 1;
      return (
        reviewedSocialPass(
          courseId: 'social_integrated_reviewed_$term',
          title: '통합사회' + term.toString(),
          titles: {
            for (final u in all)
              if (RevisedSocial3F.integratedConceptId(u.id) case final v?
                  when v.startsWith('INT$term-'))
                v: u.title,
          },
        ),
        id,
      );
    case null:
      return (null, null);
  }
}

bool _isOptionalMission(EntranceSubject subject) =>
    supportsSubjectMission(subject);

Future<List<_MissionChapter>> _elective(
  AssetBundle bundle,
  EntranceSubject subject,
  DateTime day,
) async {
  final science = subject == EntranceSubject.science;
  const stages = [
    PracticeStage.evidence,
    PracticeStage.practicalOne,
    PracticeStage.practicalTwo,
  ];
  final seed = horongDailyMissionSeed(day);
  List<AssessmentItem> select(List<AssessmentItem> input) => (([
    ...{
      for (final q in input)
        if (q.correctOption != null && q.options.length >= 2) q.prompt: q,
    }.values,
  ]..shuffle(Random(seed))).take(SubjectMissionUnit.size)).toList();
  if (science) {
    final assets = (await AssetManifest.loadFromAssetBundle(
      bundle,
    )).listAssets().toSet();
    final ids =
        assets
            .where(
              (k) =>
                  k.startsWith(earthSystemScience22Assets) &&
                  k.endsWith('.practice.txt'),
            )
            .map(
              (k) => k.substring(
                earthSystemScience22Assets.length,
                k.length - '.practice.txt'.length,
              ),
            )
            .where(
              (id) => assets.contains(earthSystemScience22Assets + id + '.txt'),
            )
            .toList()
          ..sort();
    final titles = <String, String>{};
    for (final id in ids) {
      final text = await bundle.loadString(
        earthSystemScience22Assets + id + '.txt',
      );
      final title = RegExp(
        r'^@title\s+(.+)$',
        multiLine: true,
      ).firstMatch(text)?.group(1)?.trim();
      if (title != null && title.isNotEmpty) titles[id] = title;
    }
    final pass = LearningPassSubject(
      id: 'science_live.esys22',
      title: '지구시스템과학',
      tier: LearningPassTier.high,
      unitIds: titles.keys.toList(),
      unitTitles: titles,
      ledgerCategory: StarLedgerCategory.scienceLesson,
    );
    return [
      for (final entry in titles.entries)
        (
          id: entry.key,
          title: entry.value,
          pass: pass,
          accessUnit: entry.key,
          questions: () async {
            final loaded = await loadPhysics22Unit(bundle, entry.key, assets);
            return select([
              for (final stage in stages)
                ...loaded.items(stage, round: seed % 997),
            ]);
          },
        ),
    ];
  }
  const course = socialWorldCitizensGeographyCourse;
  final catalog = await loadSocialElectiveCatalog(bundle, course);
  final pass = reviewedSocialPass(
    courseId: 'social_elective_reviewed_wcg',
    title: course,
    titles: {for (final chapter in catalog) chapter.id: chapter.title},
  );
  return [
    for (final chapter in catalog)
      (
        id: chapter.id,
        title: chapter.title,
        pass: pass,
        accessUnit: chapter.id,
        questions: () async {
          final loaded = await loadSocialElectiveUnit(
            bundle,
            course,
            chapter.id,
          );
          return select([
            for (final stage in stages)
              ...loaded.items(stage, round: seed % 997),
          ]);
        },
      ),
  ];
}

enum _MissionEntryChoice { enter, chooseUnit }

Future<String?> openSubjectMissionSequence(
  BuildContext context,
  WidgetRef ref, {
  required LearnerGradeChoice? grade,
  required EntranceSubject subject,
  required DateTime day,
  String? suggestedId,
  Set<String> completedToday = const {},
}) async {
  if (grade == null || !supportsSubjectMission(subject)) return null;
  final common = subjectMissionUnits(grade, subject);
  if (common.isEmpty) return null;
  final labels = (
    common: subject == EntranceSubject.science ? '통합과학1·2' : '통합사회1·2',
    elective: subject == EntranceSubject.science
        ? '지구시스템과학'
        : socialWorldCitizensGeographyCourse,
  );
  var useElective = false;
  if (entranceBandFor(grade) == EntranceBand.high &&
      _isOptionalMission(subject)) {
    final choice = await showDialog<bool>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(grade.labelKo + ' · ' + subject.labelKo + ' 범위'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('공통 · ' + labels.common),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('선택 · ' + labels.elective),
          ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return null;
    useElective = choice;
  }
  final List<_MissionChapter> ordered;
  try {
    ordered = useElective
        ? await _elective(DefaultAssetBundle.of(context), subject, day)
        : [
            for (final unit in common)
              (
                id: unit.id,
                title: unit.title,
                pass: _passFor(grade, unit, common).$1,
                accessUnit: _passFor(grade, unit, common).$2,
                questions: () async => _commonQuestions(unit, day),
              ),
          ];
  } catch (_) {
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('미션 단원 목록을 읽지 못했어요. 별은 사용하지 않았어요.')),
      );
    return null;
  }
  if (!context.mounted || ordered.isEmpty) return null;
  final storage = ref.read(sharedPreferencesProvider);
  final cursor = SubjectMissionCursor(storage);
  final lane =
      grade.id +
      '/' +
      subject.id +
      (useElective ? '/' + labels.elective : '/common');
  final ids = [for (final c in ordered) c.id];
  final available = ordered
      .where((c) => !completedToday.contains(c.id))
      .toList();
  if (available.isEmpty) return null;
  final resume = cursor.resume(lane, [for (final c in available) c.id]);
  _MissionChapter? chapter = available.where((c) => c.id == resume).firstOrNull;

  while (context.mounted) {
    if (chapter == null) {
      chapter = await showDialog<_MissionChapter>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(grade.labelKo + ' · 시작할 단원'),
          children: [
            for (final c in available)
              SimpleDialogOption(
                key: ValueKey('mission-start-' + c.id),
                onPressed: () => Navigator.pop(ctx, c),
                child: Text(c.title + (c.id == suggestedId ? ' · 진단 추천' : '')),
              ),
          ],
        ),
      );
      if (chapter == null || !context.mounted) return null;
    }
    final picked = chapter;
    final pass = picked.pass;
    final unit = picked.accessUnit;
    final access = pass == null || unit == null || !pass.containsUnit(unit)
        ? LearningPassAccess.locked
        : LearningPassStore(storage).access(pass, unit);
    final cost = subjectMissionAttemptCost(access);
    final answer = await showDialog<_MissionEntryChoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('subject-mission-star-confirm'),
        title: const Text('오늘의 미션 시작'),
        scrollable: true,
        content: Text(
          picked.title +
              ' · 5문제\n하늘별 ' +
              cost.toString() +
              '개' +
              (cost == 0 ? ' · 이용권 또는 무료 범위' : ' · 기존 연습문제 입장 비용'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, _MissionEntryChoice.chooseUnit),
            child: const Text('단원 바꾸기'),
          ),
          FilledButton(
            key: const ValueKey('subject-mission-star-enter'),
            onPressed: () => Navigator.pop(ctx, _MissionEntryChoice.enter),
            child: const Text('확인하고 시작'),
          ),
        ],
      ),
    );
    if (answer == null || !context.mounted) return null;
    if (answer == _MissionEntryChoice.chooseUnit) {
      chapter = null;
      continue;
    }
    late List<AssessmentItem> items;
    try {
      items = await picked.questions();
    } catch (_) {
      items = [];
    }
    if (!context.mounted) return null;
    if (items.length != SubjectMissionUnit.size) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('미션 문항을 모두 읽지 못했어요. 별은 사용하지 않았어요.')),
      );
      return null;
    }
    if (!await WalletStarGate.trySpend(
          context: context,
          ref: ref,
          cost: cost,
          kind: StarKind.blue,
          actionLabel: '오늘의 미션 · ' + picked.title,
          category: subject == EntranceSubject.science
              ? StarLedgerCategory.scienceLesson
              : StarLedgerCategory.socialLesson,
          contentId: picked.id,
        ) ||
        !context.mounted)
      return null;

    var completed = false;
    // This short quiz is the destination; do not call a second purchase gate.
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AssessmentScreen(
          unit: picked.title,
          heading: '오늘의 미션',
          subjectBadge: subject.labelKo,
          mode: AssessmentMode.practice1,
          exitLabel: '오늘의 미션함 돌아가기',
          items: items,
          onCompleted: (_, __) => completed = true,
        ),
      ),
    );
    if (!completed) return null;
    await cursor.didComplete(lane, ids, picked.id);
    return picked.id;
  }
  return null;
}
