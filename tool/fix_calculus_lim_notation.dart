// ignore_for_file: avoid_print
import 'dart:io';

/// Convert `lim (x→a)` → `lim_{x→a}` (and add `f(x)` when the of-part is missing).
void main() {
  const files = [
    'lib/features/math_training/data/high_calculus_problem_generator.dart',
    'lib/features/math_training/data/high_calculus_limit_theory_pages.dart',
    'lib/features/math_training/data/high_calculus_continuity_theory_pages.dart',
    'lib/features/math_training/data/high_calculus_derivative_theory_pages.dart',
    'lib/features/math_training/data/high_calculus_derivative_find_bank.dart',
    'lib/features/math_training/data/high_calculus_integral_theory_pages.dart',
  ];
  final approach = RegExp(r'lim\s*\(\s*((?:x|h|t|n)\s*→[^)]+?)\s*\)');
  final followsExpr = RegExp(r'^\s*(?:f\(|g\(|h\(|\{|\(|\[|\||√|\\)');
  final ineq3 = RegExp(r'(?<![A-Za-z])f\s*([<>≤≥])\s*g\s*([<>≤≥])\s*h(?!\s*\()');
  final ineq2 = RegExp(
    r'(?<![A-Za-z])f\s*(≤|≥|<|>)\s*g(?!\s*\()(?!\s*[<>≤≥])',
  );

  for (final rel in files) {
    final f = File(rel);
    var text = f.readAsStringSync();
    final orig = text;
    text = text.replaceAllMapped(approach, (m) {
      final ap = m.group(1)!.replaceAll(RegExp(r'\s+'), '');
      final after = text.substring(m.end);
      if (followsExpr.hasMatch(after)) {
        return 'lim_{$ap}';
      }
      return 'lim_{$ap} f(x)';
    });
    text = text.replaceAllMapped(
      ineq3,
      (m) => 'f(x) ${m.group(1)} g(x) ${m.group(2)} h(x)',
    );
    text = text.replaceAllMapped(
      ineq2,
      (m) => 'f(x) ${m.group(1)} g(x)',
    );
    if (text != orig) {
      f.writeAsStringSync(text);
      stdout.writeln('updated ${f.uri.pathSegments.last}');
    } else {
      stdout.writeln('unchanged ${f.uri.pathSegments.last}');
    }
  }
}
