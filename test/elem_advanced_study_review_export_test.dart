import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

void main() {
  final dest = Platform.environment['MOPHE_ASSESSMENT_REVIEW'];
  test('export the exact approved scope for independent review', () {
    final directory = Directory(dest!)..createSync(recursive: true);
    final coverage = <Object>[];
    final keys = <String, Object>{};
    int typeCount = 0;
    final src = [
      ...ElemAdvancedRegistry.all, ...ElemAdvancedRegistry.mid, ...ElemAdvancedRegistry.high,
    ];
    for (final ladder in src) {
      final levels = <Object>[];
      for (final step in ladder.steps) {
        final plans = ElemAdvancedStudyCatalog.plans(ladder.unitId, step);
        if (plans == null) continue;
        final ref = '${ladder.unitId}/L${step.level.number}';
        Map<String, Object?> writeQuestion(String id, ElemProblem item) {
          keys[id] = {'answer': item.answer, 'explanation': item.explanation};
          return {'id': id, 'prompt': item.prompt, 'choices': item.choices,
            'figureNotExported': item.figure != null || item.choiceFigures != null || item.solutionFigure != null};
        }
        final types = <Object>[];
        for (final (i, plan) in plans.indexed) {
          typeCount++;
          final id = '$ref/T${i + 1}';
          final p = step.gen(Random(4109 + i + step.level.number * 101), plan.slots.first).problem;
          types.add({
            'typeId': id, 'title': step.typeTitles[i],
            'guide': [for (final (j, page) in plan.guide.indexed)
              {
                'id': '$id/G${j + 1}', 'title': page.title,
                'lines': [for (final line in page.lines) {'role': line.kind.name, 'text': line.text}],
                'keyPoints': page.keyPoints,
                'check': page.check == null ? null : {'choices': page.check!.choices,
                  'answerIndex': page.check!.answerIndex, 'afterChoice': page.check!.reveal},
                'figureNotExported': page.figure != null || page.figures.isNotEmpty,
              }],
            'practiceSample': writeQuestion('$id/P1', p),
          });
        }
        final exam = ElemAdvancedStudy.assessmentSet(Random(6219 + step.level.number), step, plans);
        levels.add({
          'levelId': ref, 'label': step.level.badge, 'scope': step.summary,
          'types': types, 'assessment': [
            for (final (i, p) in exam.indexed) writeQuestion('$ref/E${i + 1}', p),
          ],
        });
      }
      if (levels.isEmpty) continue;
      coverage.add({'unitId': ladder.unitId, 'baseTreeId': ladder.treeId, 'levels': levels.length});
      File('${directory.path}/${ladder.unitId}.json').writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({'unit': ladder.unitId, 'levels': levels}));
    }
    expect(coverage.length, 16);
    expect(typeCount, 164);
    File('${directory.path}/COVERAGE.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({'units': coverage, 'types': typeCount, 'questionSamples': keys.length}));
    File('${directory.path}/ANSWER_KEY.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(keys));
  }, skip: dest == null);
}
