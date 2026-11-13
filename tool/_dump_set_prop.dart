import "package:morpheusmath/features/math_training/data/high_set_proposition_generator.dart";
import "package:morpheusmath/features/math_training/data/math_problem_generator.dart";

void main() {
  final g = HighSetPropositionGenerator();
  final mpg = MathProblemGenerator();
  for (final id in ["H-SET-01", "H-SET-04", "H-PROP-03", "H-PROP-08"]) {
    final a = g.generate(id, 12);
    final b = mpg.generate(id, 6);
    print("=== $id gen=${a.length} mpg=${b.length} ===");
    final stems = a.map((p) => p.question.split("\n").first).toSet();
    print("unique first-lines: ${stems.length}");
    for (final s in stems.take(5)) print(" · $s");
    print("mpg sample: ${b.first.question.split("\n").first}");
  }
}
