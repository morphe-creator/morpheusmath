import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/concept_txt/bundled_chapter_txt.dart';
import 'package:morpheusmath/templates/concept_txt/concept_route.dart';

const scienceTxtDirectory = 'docs/science_concepts/';
const science1FinalDirectory = '${scienceTxtDirectory}sci1_final/';

const science2FinalDirectory = '${scienceTxtDirectory}sci2_final/';

String finalScienceSummaryPath(String id) => id.startsWith('SCI2-')
    ? '$science2FinalDirectory${id}_summary.txt'
    : '$science1FinalDirectory${id}_summary.txt';

String finalScienceInfographicPath(String id) => id.startsWith('SCI2-')
    ? '$science2FinalDirectory${id}_summary.webp'
    : science1SummaryImagePath(id);

/// Use the repaired copies when glyphs were missing from the submitted WebP.
const science1RepairedInfographics = {
  'SCI1-01',
  'SCI1-09',
  'SCI1-11',
  'SCI1-12',
  'SCI1-14',
  'SCI1-18',
  'SCI1-20',
};

String science1SummaryImagePath(String id) {
  final suffix = science1RepairedInfographics.contains(id)
      ? '_summary_fixed.png'
      : '_summary.webp';
  return '$science1FinalDirectory$id$suffix';
}

final _finalAssetPattern = RegExp(
  r'^docs/science_concepts/sci[12]_final/(SCI[12]-[0-9]{2})\.txt$',
);
final _assetPattern = RegExp(
  r'^docs/science_concepts/(SCI[12]-[0-9]{2})\.txt$',
);

typedef ScienceExperimentKey = ({
  String unit,
  int step,
  String title,
  String model,
});
typedef ScienceTxtCatalog = ({
  List<ElemLessonPlan> plans,
  Set<ScienceExperimentKey> experimentDesigns,
  int invalidLessons,
  Set<String> finalSummaries,
  Set<String> finalInfographics,
  Set<String> science2Assessments,
});

final _header = RegExp(r'^\s*@(교과|과목)\s*[:：]?\s*통합과학([12])\s*$');
final _unit = RegExp(r'^\s*@unit\s+(SCI[12]-[0-9]{2})\s*$');

ElemLessonPlan parseScienceTxt(
  String raw,
  String unitId, {
  bool Function(String path)? imageExists,
}) {
  final header = raw
      .replaceFirst(RegExp(r'^\uFEFF'), '')
      .split(RegExp(r'\r?\n'))
      .takeWhile((line) => !line.trimLeft().startsWith('##'))
      .toList();
  final subjects = header.map(_header.firstMatch).nonNulls.toList();
  final units = header.map(_unit.firstMatch).nonNulls.toList();
  final result = convertSocialConceptTxt(
    unitId.startsWith('SCI2-') ? _moveScience2IntroDialogue(raw) : raw,
    subject: ConceptSubject.science,
    knownUnitIds: {unitId},
    assetExists: imageExists,
  );
  if (subjects.length != 1 ||
      subjects.single[2] != unitId[3] ||
      units.length != 1 ||
      units.single[1] != unitId ||
      result.route.label.replaceAll(' ', '') != '통합과학${unitId[3]}') {
    throw const FormatException('통합과학 교과·단원 ID가 파일명과 일치해야 해요.');
  }
  if (!result.ok) {
    throw FormatException(
      result.issues.where((issue) => issue.error).join('\n'),
    );
  }
  final lessons = ElemConceptMarkdown.parseDocument(result.converted);
  if (lessons.length != 1 || lessons.single.unitId != unitId) {
    throw const FormatException('파일당 같은 단원 ID의 원고 한 개가 필요해요.');
  }
  final plan = lessons.single.plan;
  if (plan == null || plan.steps.where((step) => !step.isIntro).isEmpty) {
    throw const FormatException('학습 단계가 없는 원고예요.');
  }
  return plan;
}

/// The shared intro renderer accepts only its question and title.
/// Keep narration in the first dialogue without changing lab Step numbers.
String _moveScience2IntroDialogue(String source) {
  final lines = source.split(RegExp(r'\r?\n'));
  final intro = lines.indexWhere((l) => l.trim() == '## 인트로');
  if (intro < 0) return source;
  final step = lines.indexWhere(
    (l) => l.trimLeft().startsWith('## Step 1 '),
    intro + 1,
  );
  if (step < 0) return source;
  final spoken = RegExp(r'^\s*(호롱이?|학생|선생님?)\s*[:：]');
  final narration = lines
      .sublist(intro + 1, step)
      .where(spoken.hasMatch)
      .toList();
  if (narration.isEmpty) return source;
  return [
    ...lines.take(intro + 1),
    ...lines.sublist(intro + 1, step).where((l) => !spoken.hasMatch(l)),
    lines[step],
    ...narration,
    ...lines.skip(step + 1),
  ].join('\n');
}

Set<ScienceExperimentKey> parseScienceExperiments(String source) {
  final data = jsonDecode(source);
  if (data is! Map || data['schemaVersion'] != 1 || data['bindings'] is! List) {
    throw const FormatException('실험 연결 설계 형식이 올바르지 않아요.');
  }
  final keys = <ScienceExperimentKey>{};
  for (final binding in data['bindings'] as List) {
    if (binding case {
      'unitId': final String unit,
      'step': final int step,
      'stepTitle': final String title,
      'experimentId': final String model,
    } when step > 0 && title.isNotEmpty && model.isNotEmpty) {
      keys.add((unit: unit, step: step, title: title, model: model));
    }
  }
  return Set.unmodifiable(keys);
}

Future<ScienceTxtCatalog> loadScienceTxtCatalog(AssetBundle bundle) async {
  var errors = 0;
  final summaries = <String>{};
  final infographics = <String>{};
  final assessmentTwo = <String>{};
  final chapters = await loadBundledChapterTxt<ElemLessonPlan, Never>(
    bundle,
    locateConcepts: (assets) {
      final files = <String, String>{
        for (final path in assets)
          if (_assetPattern.firstMatch(path) case final match?) match[1]!: path,
      };
      for (final path in assets) {
        final revised = _finalAssetPattern.firstMatch(path);
        if (revised == null) continue;
        final id = revised[1]!;
        files[id] = path;
        if (assets.contains(finalScienceSummaryPath(id))) summaries.add(id);
        if (assets.contains(finalScienceInfographicPath(id))) {
          infographics.add(id);
        }
        if (id.startsWith('SCI2-') &&
            assets.contains('$science2FinalDirectory${id}_assessment.json')) {
          assessmentTwo.add(id);
        }
      }
      return files;
    },
    readConcept: (raw, id, assets) =>
        parseScienceTxt(raw, id, imageExists: assets.contains),
    readPractice: (_, _, _) =>
        throw UnsupportedError('Science companion practice not configured'),
    onInvalid: (path, error) {
      errors++;
      debugPrint('통합과학 TXT $path: $error');
    },
  );
  Set<ScienceExperimentKey> designs = const {};
  try {
    designs = parseScienceExperiments(
      await bundle.loadString(
        '${scienceTxtDirectory}step_bindings.proposal.json',
      ),
    );
  } catch (error) {
    // Draft design metadata never prevents opening the authored lesson.
    debugPrint('통합과학 실험 연결 목록: $error');
  }
  return (
    plans: List<ElemLessonPlan>.unmodifiable(
      chapters.map((chapter) => chapter.concept),
    ),
    experimentDesigns: designs,
    invalidLessons: errors,
    finalSummaries: Set.unmodifiable(summaries),
    finalInfographics: Set.unmodifiable(infographics),
    science2Assessments: Set.unmodifiable(assessmentTwo),
  );
}
