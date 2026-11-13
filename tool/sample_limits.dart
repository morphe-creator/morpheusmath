import "package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart";
void main() {
  final g = HighCalculusProblemGenerator();
  for (final id in ["H-LIM-01","H-LIM-02","H-LIM-03","H-LIM-04","H-LIM-05","H-LIM-06","H-LIM-07","H-LIM-08"]) {
    final ps = g.generate(id, 12);
    var withGraph = 0, mc = 0, noGraph = 0;
    final sides = <String,int>{};
    for (final p in ps) {
      final isMc = RegExp(r"^\d+\.\s+", multiLine: true).hasMatch(p.question);
      if (isMc) mc++;
      if (p.geometryExtras != null) {
        withGraph++;
        final s = p.geometryExtras!.markedSides.isEmpty ? "?" : p.geometryExtras!.markedSides.first;
        sides[s] = (sides[s] ?? 0) + 1;
      } else {
        noGraph++;
      }
    }
    print("$id n=${ps.length} mc=$mc graph=$withGraph noGraph=$noGraph sides=$sides");
    // sample first question stem
    final q = ps.first.question.split("\n").take(3).join(" / ");
    print("  sample: $q");
    print("  answer=${ps.first.answer} horiz=${ps.first.horizontalLayout}");
  }
}
