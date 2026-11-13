import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';

void main() {
  test('unknown advanced H-FN id is handled without parsing or fallback', () {
    const unknownId = 'H-FN-99-1';

    expect(HighFunctionTheoryPages.hasTheory(unknownId), isFalse);
    expect(HighFunctionTheoryPages.titleFor(unknownId), isNull);
    expect(HighFunctionTheoryPages.pagesFor(unknownId), isEmpty);

    final problems = MathProblemGenerator().generate(unknownId, 6);
    expect(problems, isEmpty, reason: '모르는 H-FN ID가 중등 공용 생성기로 폴백되면 안 된다.');
  });
}
