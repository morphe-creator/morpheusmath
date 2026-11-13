import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  final gen = FunctionProblemGenerator();

  test('M-FN-03 generates concept MC with DualPane, not slope graph', () {
    final ps = gen.generate('M-FN-03', 40);
    expect(ps.length, 40);

    final mc = ps.where((p) => multipleChoiceOptionCount(p) != null).toList();
    final graph = ps
        .where((p) => p.functionExtras?.kind == FunctionQuizKind.slopeProportional)
        .toList();

    expect(mc.length, 40, reason: '정비례·반비례 개념 객관식');
    expect(graph, isEmpty, reason: '기울기 그래프는 Lv4');

    for (final p in ps) {
      expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
      expect(p.explanation.contains('【적용공식】'), isTrue, reason: p.explanation);
    }
  });

  test('M-FN-03 concept bank covers relation types in text', () {
    final ps = gen.generate('M-FN-03', 80);
    final allQ = ps.map((p) => p.question).join('\n');
    expect(allQ.contains('정비례'), isTrue);
    expect(allQ.contains('반비례'), isTrue);
    expect(allQ.contains('제곱'), isTrue);
  });
}
