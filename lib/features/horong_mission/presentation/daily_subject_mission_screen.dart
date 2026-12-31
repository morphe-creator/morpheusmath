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
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_webp_slot.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_worksheet.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_art.dart';
import 'package:morpheusmath/features/social/integration/revised_social_3f.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/reviewed_social_worksheet.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'daily_language_mission.dart';

typedef _MissionChapter = ({
  String id,
  String title,
  Future<List<AssessmentItem>> Function() questions,
  LearningPassSubject? pass,
  String? accessUnit,
});

WidgetBuilder? _material(SubjectMissionQuestion question) {
  if (elemSciWebpFor(question.id) != null && question.scienceArt != null) {
    return (_) => SizedBox(height: 190, child: ElemSciWebpOr(
      slotId: question.id, fit: BoxFit.contain, blurBackground: false,
      fallback: ElemSciArtView(art: question.scienceArt!),
    ));
  }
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

/// Only courses reached by the live subject lab's shared reviewed TXT loader.
const missionScienceElectives = <String, (String, String)>{
  '물리학': ('physics22', physics22Assets),
  '전자기와 양자': ('eq22', eq22PreviewAssets),
  '물질과 에너지': ('me22', matterEnergy22Assets),
  '화학 반응의 세계': ('rw22', reactionWorld22Assets),
  '세포와 물질대사': ('cm22', cellMetabolism22Assets),
  '생물의 유전': ('bg22', biologicalInheritance22Assets),
  '지구시스템과학': ('esys22', earthSystemScience22Assets),
  '행성우주과학': ('pas22', planetSpace22Assets),
  '과학의 역사와 문화': ('shc22', scienceHistoryCulture22Assets),
  '기후변화와 환경생태': ('cee22', climateEcology22Assets),
  '융합과학 탐구': ('fsi22', fusionScienceInquiry22Assets),
};
const missionSocialElectives = <String>[
  '세계시민과 지리', '세계사', '사회와 문화', '현대사회와 윤리',
  '한국지리 탐구', '도시의 미래 탐구', '동아시아 역사 기행',
  '정치', '법과 사회', '경제', '윤리와 사상', '인문학과 윤리',
  '국제 관계의 이해', '여행지리', '역사로 탐구하는 현대 세계',
  '사회문제 탐구', '금융과 경제생활', '윤리문제 탐구', '기후변화와 지속가능한 세계',
];

/// Reviewed same-chapter questions only. Keep multiple choice first; for
/// chapters with fewer than five distinct choices, represent source O/X as
/// two-choice practice items (AssessmentScreen uses a global response mode).
List<AssessmentItem> selectElectiveMissionQuestions(
  List<AssessmentItem> input,
  int seed,
) {
  final choices = <String, AssessmentItem>{};
  final ox = <String, AssessmentItem>{};
  for (final q in input) {
    final prompt = q.prompt.trim();
    if (prompt.isEmpty || q.explanation.trim().isEmpty) continue;
    final correct = q.correctOption;
    if (correct != null && correct >= 0 && correct < q.options.length &&
        q.options.length >= 2 &&
        q.options.every((v) => v.trim().isNotEmpty) &&
        q.options.map((v) => v.trim()).toSet().length == q.options.length) {
      choices[prompt] = q;
    } else if (q.wholeStatementOx && correct == null) {
      ox[prompt] = AssessmentItem(
        id: q.id,
        prompt: q.prompt,
        explanation: q.explanation,
        options: const ['O', 'X'],
        correctOption: q.isTrue ? 0 : 1,
        material: q.material,
        wideMaterial: q.wideMaterial,
      );
    }
  }
  final mc = choices.values.toList()..shuffle(Random(seed));
  final fill = [
    for (final e in ox.entries)
      if (!choices.containsKey(e.key)) e.value,
  ]..shuffle(Random(seed));
  return [...mc, ...fill].take(SubjectMissionUnit.size).toList();
}
Future<List<_MissionChapter>> _elective(
  AssetBundle bundle,
  EntranceSubject subject,
  DateTime day,
  String course,
) async {
  final science = subject == EntranceSubject.science;
  const stages = [
    PracticeStage.evidence,
    PracticeStage.practicalOne,
    PracticeStage.practicalTwo,
    PracticeStage.ox,
  ];
  final seed = horongDailyMissionSeed(day);
  List<AssessmentItem> select(List<AssessmentItem> input) => selectElectiveMissionQuestions(input, seed);
  if (science) {
    final scope = missionScienceElectives[course];
    if (scope == null) return [];
    final (mapKey, folder) = scope;
    final assets = (await AssetManifest.loadFromAssetBundle(
      bundle,
    )).listAssets().toSet();
    final ids =
        assets
            .where(
              (k) =>
                  k.startsWith(folder) &&
                  k.endsWith('.practice.txt'),
            )
            .map(
              (k) => k.substring(
                folder.length,
                k.length - '.practice.txt'.length,
              ),
            )
            .where(
              (id) => assets.contains(folder + id + '.txt'),
            )
            .toList()
          ..sort();
    final titles = <String, String>{};
    for (final id in ids) {
      final text = await bundle.loadString(
        folder + id + '.txt',
      );
      final title = RegExp(
        r'^@title\s+(.+)$',
        multiLine: true,
      ).firstMatch(text)?.group(1)?.trim();
      if (title != null && title.isNotEmpty) titles[id] = title;
    }
    final pass = LearningPassSubject(
      id: 'science_live.' + mapKey,
      title: course,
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
  if (!missionSocialElectives.contains(course) || !isSocialElectiveAvailable(course)) return [];
  final catalog = await loadSocialElectiveCatalog(bundle, course);
  if (catalog.isEmpty) return [];
  final pass = reviewedSocialPass(
    courseId: 'social_elective_reviewed_' + catalog.first.id.split('-').first.toLowerCase(),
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
  String? requiredId,
  Set<String> completedToday = const {},
}) async {
  if (grade == null || grade == LearnerGradeChoice.none ||
      !(supportsSubjectMission(subject) || supportsLanguageMission(subject))) return null;
  final language = supportsLanguageMission(subject);
  final common = subjectMissionUnits(grade, subject);
  if (common.isEmpty && !language) return null;
  final commonLabel = subject == EntranceSubject.science ? '통합과학1·2' : '통합사회1·2';
  String? elective;
  if (entranceBandFor(grade) == EntranceBand.high &&
      _isOptionalMission(subject) && requiredId == null) {
    final choices = subject == EntranceSubject.science
        ? missionScienceElectives.keys.toList() : missionSocialElectives;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(grade.labelKo + ' · ' + subject.labelKo + ' 범위'),
        children: [
          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, '@common'), child: Text('공통 · ' + commonLabel)),
          for (final course in choices)
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, course), child: Text('선택 · ' + course)),
        ],
      ),
    );
    if (choice == null || !context.mounted) return null;
    if (choice != '@common') elective = choice;
  }
  final List<_MissionChapter> ordered;
  try {
    ordered = language
        ? [
            for (final (area, title) in subject == EntranceSubject.korean
                ? [(EntranceArea.koreanVocab, '국어 어휘'), (EntranceArea.koreanNonfiction, '비문학 독해')]
                : [(EntranceArea.englishVocab, '영어 어휘'), if (grade.isElementary) (EntranceArea.englishReading, '영어 독해')])
              (
                id: 'mission-' + area.name,
                title: title,
                pass: null,
                accessUnit: null,
                questions: () => currentLanguageMission(
                  bundle: DefaultAssetBundle.of(context), grade: grade,
                  area: area, day: day,
                ),
              ),
          ]
        : elective != null
        ? await _elective(DefaultAssetBundle.of(context), subject, day, elective)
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
      (elective != null ? '/' + elective : '/common');
  final ids = [for (final c in ordered) c.id];
  final available = ordered
      .where((c) => !completedToday.contains(c.id) && (requiredId == null || c.id == requiredId))
      .toList();
  if (available.isEmpty) return null;
  final resume = cursor.resume(lane, [for (final c in available) c.id]);
  _MissionChapter? chapter = available.where((c) => c.id == resume).firstOrNull;

  while (context.mounted) {
    if (requiredId != null && available.length == 1) chapter = available.single;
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
          if (requiredId == null) TextButton(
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
              : subject == EntranceSubject.social
                  ? StarLedgerCategory.socialLesson
                  : subject == EntranceSubject.english
                      ? StarLedgerCategory.wordTest
                      : StarLedgerCategory.nonfictionLesson,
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
