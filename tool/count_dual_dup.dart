import 'dart:io';

// Count dual pages where left≈right
void main() {
  final files = [
    'lib/features/math_training/data/high_calculus_derivative_theory_pages.dart',
    'lib/features/math_training/data/high_calculus_integral_theory_pages.dart',
    'lib/features/math_training/data/high_calculus_limit_theory_pages.dart',
    'lib/features/math_training/data/high_calculus_continuity_theory_pages.dart',
    'lib/features/math_training/data/high_permutation_theory_pages.dart',
    'lib/features/math_training/data/high_combination_theory_pages.dart',
  ];
  for (final path in files) {
    final t = File(path).readAsStringSync();
    final re = RegExp(r"<<<LEFT>>>\n(.*?)\n<<<RIGHT>>>\n(.*?)(?='|$)");
    // simpler: find LEFT/RIGHT pairs in escaped strings
    var total = 0, dup = 0;
    final re2 = RegExp(r'<<<LEFT>>>\\n(.*?)\\n<<<RIGHT>>>\\n(.*?)(?=\\n<<<|$)');
    // actual file uses real newlines in source as \n escapes
    final re3 = RegExp(r"'<<<LEFT>>>\\n((?:[^'\\]|\\.)*)\\n<<<RIGHT>>>\\n((?:[^'\\]|\\.)*)'");
    for (final m in re3.allMatches(t)) {
      total++;
      final L = m.group(1)!.replaceAll(r'\n', '\n');
      final R = m.group(2)!.replaceAll(r'\n', '\n');
      final ln = L.replaceAll(RegExp(r'\s+'), ' ').trim();
      final rn = R.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (ln == rn || rn.startsWith(ln) || ln.startsWith(rn) ||
          (ln.length > 40 && rn.contains(ln.substring(0, ln.length.clamp(0, 80))))) {
        dup++;
      }
    }
    print('$path total=$total approxDup=$dup');
  }
}
