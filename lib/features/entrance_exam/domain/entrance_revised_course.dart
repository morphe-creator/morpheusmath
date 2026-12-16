import 'dart:math';

import 'package:flutter/services.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_session_item.dart';
import 'package:morpheusmath/features/science/biology_v7/biology_v7_classroom.dart';
import 'package:morpheusmath/features/science/chemistry22/chemistry22_classroom.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_plain_text.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/earth22_general/earth22_development_adapter.dart';
import 'package:morpheusmath/features/science/earth22_general/earth22_presentation_adapter.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

enum EntranceCourseBank {
  social,
  scienceTxt,
  chemistry,
  biology,
  earth,
  mechanics,
}

/// An elective is offered explicitly by name, never assigned by grade.
class EntranceRevisedCourse {
  const EntranceRevisedCourse(this.label, this.bank, {this.assetStem});
  final String label;
  final EntranceCourseBank bank;
  final String? assetStem;

  EntranceSubject get subject => bank == EntranceCourseBank.social
      ? EntranceSubject.social
      : EntranceSubject.science;
}

const entranceRevisedCourses = [
  EntranceRevisedCourse(
    socialWorldCitizensGeographyCourse,
    EntranceCourseBank.social,
  ),
  EntranceRevisedCourse('세계사', EntranceCourseBank.social),
  EntranceRevisedCourse('사회와 문화', EntranceCourseBank.social),
  EntranceRevisedCourse('동아시아 역사 기행', EntranceCourseBank.social),
  EntranceRevisedCourse('경제', EntranceCourseBank.social),
  EntranceRevisedCourse(socialEthicsCourse, EntranceCourseBank.social),
  EntranceRevisedCourse(socialLawPreviewCourse, EntranceCourseBank.social),
  EntranceRevisedCourse(socialPoliticsPreviewCourse, EntranceCourseBank.social),
  EntranceRevisedCourse(
    socialKoreanGeographyPreviewCourse,
    EntranceCourseBank.social,
  ),
  EntranceRevisedCourse(
    socialUrbanFuturePreviewCourse,
    EntranceCourseBank.social,
  ),
  EntranceRevisedCourse(
    '지구시스템과학',
    EntranceCourseBank.scienceTxt,
    assetStem: '${earthSystemScience22Assets}ESYS22-',
  ),
  EntranceRevisedCourse(
    '물리학',
    EntranceCourseBank.scienceTxt,
    assetStem: '${physics22Assets}PHY22-',
  ),
  EntranceRevisedCourse('화학', EntranceCourseBank.chemistry),
  EntranceRevisedCourse('생명과학', EntranceCourseBank.biology),
  EntranceRevisedCourse('지구과학', EntranceCourseBank.earth),
  EntranceRevisedCourse('역학과 에너지', EntranceCourseBank.mechanics),
  EntranceRevisedCourse(
    '전자기와 양자',
    EntranceCourseBank.scienceTxt,
    assetStem: '${eq22PreviewAssets}EQ22-',
  ),
  EntranceRevisedCourse(
    '물질과 에너지',
    EntranceCourseBank.scienceTxt,
    assetStem: '${matterEnergy22Assets}ME22-',
  ),
  EntranceRevisedCourse(
    '화학 반응의 세계',
    EntranceCourseBank.scienceTxt,
    assetStem: '${reactionWorld22Assets}RW22-',
  ),
  EntranceRevisedCourse(
    '세포와 물질대사',
    EntranceCourseBank.scienceTxt,
    assetStem: '${cellMetabolism22Assets}CM22-',
  ),
  EntranceRevisedCourse(
    '생물의 유전',
    EntranceCourseBank.scienceTxt,
    assetStem: '${biologicalInheritance22Assets}BG22-',
  ),
];

String? _sourceText(PracticeSource? source) {
  if (source == null) return null;
  return [
    source.title,
    ...source.body,
    for (final (speaker, dialogue) in source.dialogue) '$speaker: $dialogue',
    for (final cols in source.rows) cols.join('  |  '),
  ].where((part) => part.trim().isNotEmpty).join('\n');
}

const _ox = ['O', 'X'];
const _oxIntro = '다음 내용이 맞으면 O, 틀리면 X를 골라요.';
const _practiceExtension = '.practice.txt';
const _missingContext = r'(?:같은 모형에서|앞서 본|앞의 문항|위의 문제|앞 문항|같은 자료를 이어서|위 문제의)';

/// Select one course at a time. The standalone admission paper preserves source
/// text and tables, but deliberately leaves out images/graphs and questions that
/// depend on previous questions or the learning screen.
Future<List<EntranceSessionItem>> loadEntranceRevisedCoursePool(
  AssetBundle bundle,
  EntranceRevisedCourse course, {
  required Random random,
}) async {
  final area = course.subject == EntranceSubject.social
      ? EntranceArea.social
      : EntranceArea.science;
  final out = <EntranceSessionItem>[];
  final contextual = RegExp(_missingContext);

  void add({
    required String unit,
    required String title,
    required String prompt,
    required List<String> options,
    required int answer,
    required String explanation,
    List<String> feedback = const [],
    String? passage,
  }) {
    final cleanPrompt = prompt.trim();
    final cleanPassage = passage?.trim();
    if (cleanPrompt.isEmpty ||
        contextual.hasMatch(cleanPrompt) ||
        ((cleanPassage == null || cleanPassage.isEmpty) &&
            (entranceNeedsUnshownFigure(cleanPrompt) ||
                RegExp(
                  r'^(?:위|아래|다음|주어진)\s*(?:자료|보기|조건|표)에서',
                ).hasMatch(cleanPrompt)))) {
      return;
    }
    final ordered = entranceDiagnosticChoices(options, answer, random);
    if (ordered == null) return;
    final (choices, key) = ordered;
    out.add(
      EntranceSessionItem(
        levelId: unit,
        titleKo: title,
        laneTitle: course.label,
        area: area,
        kind: EntranceItemKind.mc,
        question:
            choices.length == 2 &&
                choices.contains('O') &&
                choices.contains('X')
            ? '$_oxIntro\n$cleanPrompt'
            : cleanPrompt,
        choices: choices,
        correctIndex: key,
        choiceExplanations: feedback.length == options.length
            ? [for (final c in choices) feedback[options.indexOf(c)]]
            : const [],
        passage: cleanPassage,
        explanation: explanation,
      ),
    );
  }

  void addBank(
    String title,
    PracticeBank bank, {
    Set<String> figureSourceIds = const {},
  }) {
    bool sourceOkay(String? id) {
      if (id == null) return true;
      final source = bank.sources[id];
      return source != null &&
          source.image == null &&
          source.graph == null &&
          source.venn == null &&
          !figureSourceIds.contains(id);
    }

    // Inline statements that form combination answers are not also asked
    // separately, otherwise one assessment item can give away another answer.
    final parts = {
      for (final q in bank.questions)
        for (final (_, id) in q.bogi) id,
    };
    for (final st in bank.statements.values) {
      if (parts.contains(st.id) || !sourceOkay(st.sourceId)) continue;
      add(
        unit: bank.unitId,
        title: title,
        prompt: st.text,
        options: _ox,
        answer: st.truth ? 0 : 1,
        explanation: st.explanation,
        passage: _sourceText(bank.sources[st.sourceId]),
      );
    }
    for (final q in bank.questions) {
      if (!sourceOkay(q.sourceId)) continue;
      final key = q.answerIndex;
      if (key == null && q.answer != 'O' && q.answer != 'X') continue;
      final prompt = [
        q.prompt,
        if (q.bogi.isNotEmpty) ...[
          '〈보기〉',
          for (final (label, id) in q.bogi)
            '$label. ${bank.statements[id]!.text}',
        ],
      ].join('\n');
      add(
        unit: bank.unitId,
        title: title,
        prompt: prompt,
        options: key == null ? _ox : q.options,
        answer: key ?? (q.answer == 'O' ? 0 : 1),
        explanation: q.explanation,
        passage: _sourceText(bank.sources[q.sourceId]),
      );
    }
  }

  switch (course.bank) {
    case EntranceCourseBank.social:
      final catalog = await loadSocialElectiveCatalog(bundle, course.label);
      for (final chapter in catalog) {
        final unit = await loadSocialElectiveUnit(
          bundle,
          course.label,
          chapter.id,
        );
        addBank(chapter.title, unit.bank);
      }
    case EntranceCourseBank.scienceTxt:
      final assets = (await AssetManifest.loadFromAssetBundle(
        bundle,
      )).listAssets().toSet();
      final stem = course.assetStem!;
      final paths =
          assets
              .where(
                (path) =>
                    path.startsWith(stem) && path.endsWith(_practiceExtension),
              )
              .toList()
            ..sort();
      for (final path in paths) {
        final id = path.substring(
          path.lastIndexOf('/') + 1,
          path.length - _practiceExtension.length,
        );
        final unit = await loadPhysics22Unit(bundle, id, assets);
        addBank(
          unit.plan.title,
          unit.bank,
          figureSourceIds: unit.images.keys.toSet(),
        );
      }
    case EntranceCourseBank.chemistry:
      final assets = (await AssetManifest.loadFromAssetBundle(
        bundle,
      )).listAssets().toSet();
      for (var n = 1; n <= chemistry22Themes.length; n++) {
        final unit = await loadChemistry22Unit(
          bundle,
          chemistry22Id(n),
          assets,
        );
        addBank(unit.plan.title, unit.bank);
      }
    case EntranceCourseBank.biology:
      final index = await loadBiologyIndex(bundle);
      for (final entry in index.entries) {
        final unit = entry.value;
        final title = unit['title'] as String;
        final stages = unit['assessment'] as BioJson;
        for (final record in stages.values) {
          for (final q in (record as List).cast<BioJson>()) {
            if (q['standaloneCandidate'] != true || q['level'] != '핵심학습')
              continue;
            final truth = q['isTrue'];
            final ox = truth is bool;
            final key = ox ? (truth ? 0 : 1) : q['correctIndex'];
            if (key is! int) continue;
            add(
              unit: entry.key,
              title: title,
              prompt: q['prompt'] as String,
              options: ox
                  ? _ox
                  : List<String>.from(q['options'] as List? ?? const []),
              answer: key,
              explanation: q['explanation'] as String,
              passage: q['material'] as String?,
            );
          }
        }
      }
    case EntranceCourseBank.earth:
      final index = await Earth22DevelopmentIndex.load(bundle);
      for (final id in index.lessonOrder) {
        final unit = index.units[id]!;
        for (final phase in Earth22AssessmentPhase.values) {
          final questions =
              (unit['assessment'] as Earth22Json)[phase.name] as List;
          for (final q in questions.cast<Earth22Json>()) {
            final card = earth22AssessmentCard(unit, q);
            if (card?.image != null) continue;
            final ox = phase == Earth22AssessmentPhase.ox;
            final key = ox ? (q['isTrue'] == true ? 0 : 1) : q['correctIndex'];
            if (key is! int) continue;
            add(
              unit: id,
              title: unit['title'] as String,
              prompt: q['prompt'] as String,
              options: ox
                  ? _ox
                  : List<String>.from(q['options'] as List? ?? const []),
              answer: key,
              explanation: q['explanation'] as String,
              passage: card?.text,
              feedback: List<String>.from(
                q['optionFeedback'] as List? ?? const [],
              ),
            );
          }
        }
      }
    case EntranceCourseBank.mechanics:
      for (final group in MechEnergyCatalog.groups) {
        for (final unit in group.units) {
          for (final q in [...unit.conceptItems, ...unit.practiceItems]) {
            if (q.figureId != null || q.choiceFigureIds.isNotEmpty) continue;
            add(
              unit: '${unit.topicId}-T',
              title: unit.title,
              prompt: EyPlainText.of(q.stem),
              options: q.choices.map(EyPlainText.of).toList(),
              answer: q.correctIndex,
              explanation: EyPlainText.of(q.solution),
            );
          }
        }
      }
  }
  return uniqueEntranceReviewItems(out);
}

bool _isOx(EntranceSessionItem item) =>
    item.choices.length == 2 &&
    item.choices.contains('O') &&
    item.choices.contains('X');

/// Draw by least-tested unit first, favoring up to 2/3 objective questions with
/// three or more alternatives. Scarce types are used only as available.
List<EntranceSessionItem> selectEntranceRevisedCourseItems(
  Iterable<EntranceSessionItem> pool, {
  required Random random,
  int count = 12,
}) {
  final target = capEntranceQuestionCount(count);
  final candidates = uniqueEntranceReviewItems(pool)..shuffle(random);
  final coverage = <String, int>{};
  final ret = <EntranceSessionItem>[];
  while (ret.length < target && candidates.isNotEmpty) {
    final least = candidates.map((i) => coverage[i.levelId] ?? 0).reduce(min);
    final leastTested = candidates.where(
      (i) => (coverage[i.levelId] ?? 0) == least,
    );
    final wantOx = ret.length % 3 == 2;
    final chosen =
        leastTested.where((i) => _isOx(i) == wantOx).firstOrNull ??
        leastTested.first;
    ret.add(chosen);
    coverage.update(chosen.levelId, (v) => v + 1, ifAbsent: () => 1);
    candidates.remove(chosen);
  }
  return ret..shuffle(random);
}
