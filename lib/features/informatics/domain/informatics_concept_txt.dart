/// Isolated bridge to the existing dialogue/template parser.
/// Does not register these lessons in the Social or Math catalogue.
library;

import 'informatics_course.dart';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';

class InformaticsConcept {
  const InformaticsConcept(this.lesson, this.warnings);
  final ElemConceptLesson lesson;
  final List<SocialTxtIssue> warnings;
}

InformaticsConcept parseInformaticsConcept(
  String raw, {
  InformaticsCourse course = InformaticsCourse.information,
  bool Function(String path)? imageExists,
  Set<String> assetDirs = const {},
}) {
  final lines = raw
      .replaceFirst(RegExp(r'^\uFEFF'), '')
      .split(RegExp(r'\r?\n'));
  final heading = lines.indexWhere((l) => l.trimLeft().startsWith('##'));
  final limit = heading < 0 ? lines.length : heading;
  final subject = RegExp(
    r'^\s*@(교과|과목)\s*[:：]?\s*' + RegExp.escape(course.label) + r'\s*$',
  );
  final subjects = <int>[
    for (var i = 0; i < limit; i++)
      if (subject.hasMatch(lines[i])) i,
  ];
  if (subjects.length != 1) {
    throw FormatException('개념 머리말에 @교과 ${course.label}가 한 줄 필요해요.');
  }
  final unitPattern = RegExp(r'^\s*@unit\s+(\S+)\s*$');
  final units = <String>[
    for (final line in lines.take(limit))
      if (unitPattern.firstMatch(line) case final m?) m[1]!,
  ];
  if (units.length != 1 || !course.unitPattern.hasMatch(units.single)) {
    throw FormatException('개념 머리말에 @unit ${course.unitPrefix}-XX가 한 줄 필요해요.');
  }

  // The legacy visual/dialogue syntax is shared, but its converter is
  // scoped to Social. Use an in-memory subject alias; keep actual unit/tree
  // identifiers and never write to the original or Social output.
  lines[subjects.single] = '@교과 사회';
  // Older Info sources have dialogue on the intro page. The current
  // template's special intro page accepts only question/title. Keep the
  // dialogue and line numbers by adapting that one page to a normal Step.
  final intro = RegExp(r'^##\s+인트로(?:\s.*)?$');
  if (heading >= 0 && intro.hasMatch(lines[heading].trim())) {
    var next = heading + 1;
    while (next < lines.length && !lines[next].trimLeft().startsWith('##')) {
      next++;
    }
    final spoken = RegExp(r'^\s*(호롱이?|학생|선생님?|왜)\s*[:：]');
    if (lines.sublist(heading + 1, next).any(spoken.hasMatch)) {
      lines[heading] = '## Step 1 시작하며';
      for (var i = heading + 1; i < next; i++) {
        lines[i] = lines[i]
            .replaceFirst(RegExp(r'^\s*질문\s*[:：]'), '칠판:')
            .replaceFirst(RegExp(r'^\s*단원\s*[:：]'), '칠판:');
      }
      final step = RegExp(r'^\s*##\s*Step\s*(\d+)(.*)$', caseSensitive: false);
      for (var i = next; i < lines.length; i++) {
        final m = step.firstMatch(lines[i]);
        if (m != null) lines[i] = '## Step ${int.parse(m[1]!) + 1}${m[2]}';
      }
    }
  }

  final result = convertSocialConceptTxt(
    lines.join('\n'),
    assetExists: imageExists,
    assetDirs: assetDirs,
    knownUnitIds: {units.single},
  );
  if (!result.ok) {
    throw FormatException(result.issues.where((i) => i.error).join('\n'));
  }
  final lessons = ElemConceptMarkdown.parseDocument(result.converted);
  if (lessons.length != 1 ||
      lessons.single.unitId != units.single ||
      lessons.single.plan == null ||
      lessons.single.plan!.steps.isEmpty) {
    throw const FormatException('정보 개념 파일에는 같은 단원 ID의 대화 트리 한 개가 필요해요.');
  }
  // A Python choice such as `def hello():` ends with a colon, which the
  // shared `반응 보기: 대사` line cannot carry in its key. Info-only bridge:
  // `반응 def hello(): …` is attached to the matching `def hello():` choice.
  final colonKeys = <String>{};
  for (final step in lessons.single.plan!.steps) {
    for (final beat in step.beats) {
      final prompt = beat.prompt;
      if (prompt == null || prompt.reactions.isEmpty) continue;
      for (final key in prompt.reactions.keys.toList()) {
        final full = '$key:';
        if (prompt.choices.contains(key) ||
            !prompt.choices.contains(full) ||
            prompt.reactions.containsKey(full)) {
          continue;
        }
        prompt.reactions[full] = prompt.reactions.remove(key)!;
        colonKeys.add(key);
      }
    }
  }
  return InformaticsConcept(
    lessons.single,
    List.unmodifiable(
      result.issues.where(
        (i) =>
            !i.error &&
            !i.message.contains('INT1-01 · INT2-01 · ETH-01') &&
            !colonKeys.any((k) => i.message.startsWith('「반응 $k」')),
      ),
    ),
  );
}
