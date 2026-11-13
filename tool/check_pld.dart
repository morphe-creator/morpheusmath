import "package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart";
// access via generate and inspect answers
void main() {
  final g = HighGeometryProblemGenerator();
  final ps = g.generate("H-GEO-38", 30);
  final seen = <String>{};
  for (final p in ps) {
    for (final line in p.question.split("\n")) {
      final m = RegExp(r"^\d+\.\s+(.+)$").firstMatch(line);
      if (m != null) seen.add(m.group(1)!);
    }
  }
  print("sample options: ${seen.take(20).toList()}");
  print("count problems=${ps.length}");
  // print a few answers from explanation last line
  for (var i = 0; i < 5 && i < ps.length; i++) {
    final exp = ps[i].explanation;
    print("---\n${ps[i].question.split("\n").first}\n$exp\n");
  }
}
