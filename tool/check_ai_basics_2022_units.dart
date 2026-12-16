import 'dart:io';
import '../lib/features/informatics/domain/informatics_concept_txt.dart';
import '../lib/features/informatics/domain/informatics_course.dart';
import '../lib/features/informatics/domain/informatics_practice_txt.dart';

void main() {
  const dir = 'docs/ai_basics_2022_pilot/units';
  for (final file in Directory(dir).listSync().whereType<File>()) {
    if (!file.path.endsWith('.practice.txt')) continue;
    final id = RegExp(r'AIB22-\d{2}').firstMatch(file.path)![0]!;
    final conceptFile = File(file.path.replaceFirst('.practice.txt', '.txt'));
    final concept = parseInformaticsConcept(
      conceptFile.readAsStringSync(),
      course: InformaticsCourse.aiBasics,
    );
    if (concept.lesson.unitId != id) {
      throw StateError('$id: concept and practice unit IDs differ');
    }
    final bank = parseInformaticsPractice(
      file.readAsStringSync(),
      expectedUnit: id,
      course: InformaticsCourse.aiBasics,
    );
    verifyInformaticsPracticePlan(bank);
    final ox = bank.pool(InformaticsPracticeStage.ox).toList();
    if (ox.where((q) => q.answer == 'O').length != 5 ||
        ox.where((q) => q.answer == 'X').length != 5) {
      throw StateError('$id: OX balance');
    }
    for (final q in ox) {
      for (final phrase in q.options) {
        if (RegExp(RegExp.escape(phrase)).allMatches(q.prompt).length != 1) {
          throw StateError('$id ' + q.id + ': missing/ambiguous clause');
        }
      }
    }
    print('$id: 24 questions, OX 5:5, 4 evidence, 5+5 practical');
  }
}
