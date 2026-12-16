import 'dart:io';
import '../lib/templates/practice_txt/practice_txt.dart';

void main() {
  final file = File('docs/ai_basics_2022_pilot/AIB22-SAMPLE.practice.txt');
  final bank = parsePracticeTxt(
    file.readAsStringSync(),
    expectedUnit: 'AIB22-00',
  );
  void check(bool good, String label) {
    if (!good) throw StateError(label);
  }

  final ox = bank.draw(PracticeStage.ox, 10, round: 1);
  check(ox.length == 10 && ox.where((q) => q.truth).length == 5, 'OX 5:5');
  for (final s in ox.where((s) => !s.truth)) {
    check(
      s.errorPhrase != null && s.correction != null,
      'false span and correction',
    );
  }
  for (final stage in PracticeStage.values.skip(1)) {
    final q = bank.pool(stage).toList();
    check(q.length == 2 && q.every((i) => i.options.length == 5), stage.label);
  }
  final first = bank.questions
      .where((i) => i.stage != PracticeStage.practicalTwo)
      .map((i) => i.sourceId)
      .toSet();
  check(
    !bank
        .pool(PracticeStage.practicalTwo)
        .any((i) => first.contains(i.sourceId)),
    'independent materials',
  );
  final maxLength = bank.questions.where((q) {
    final correct = q.options[q.answerIndex!].length;
    return q.options.where((s) => s.length >= correct).length == 1;
  }).length;
  check(maxLength <= 1, 'only zero or one longest correct answer');
  print(
    'Parsed 16 items; 10 OX 5:5, 6 five-choice, distinct applied sources, longest correct: $maxLength/6',
  );
}
