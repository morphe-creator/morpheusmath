import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_divisor_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/solution_hint_resolver.dart';

void main() {
  for (final (id, clue) in [
    ('M-DIVM-13', '공약수 중'),
    ('M-DIVM-18', '전시 카드'),
    ('M-DIVM-28', '전광판'),
  ]) {
    test('$id retains existing questions and serves the new staged type', () {
      final questions = MiddleDivisorProblemGenerator().generate(id, 60);
      final newType = questions.where((p) => p.question.contains(clue) &&
          parseHorongHint(p.hint) != null).toList();
      expect(newType, isNotEmpty);
      expect(newType.length, lessThan(questions.length));
      for (final q in newType) {
        expect(int.tryParse(q.answer), isNotNull);
        expect(parseHorongHint(solutionHintForProblem(
          problem: q, levelId: id, problemIndex: 20,
        )), hasLength(4));
        expect(q.explanation, contains(q.answer));
      }
    });
  }
}
