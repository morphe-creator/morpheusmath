// Fix phase2 glitches: 1₀C₃ → ₁₀C₃, restore titles if lost, pe2 paren.
// Run: dart run tool/fix_phase2_notation.dart
import 'dart:io';

void main() {
  final files = [
    'lib/features/math_training/data/high_permutation_theory_pages.dart',
    'lib/features/math_training/data/high_combination_theory_pages.dart',
    'lib/features/math_training/data/high_counting_probability_theory_pages.dart',
    'lib/features/math_training/data/high_calculus_derivative_theory_pages.dart',
    'lib/features/math_training/data/high_calculus_integral_theory_pages.dart',
  ];

  for (final path in files) {
    final f = File(path);
    var t = f.readAsStringSync();
    final before = t;

    // Merge ASCII digit + following subscripts before P/C/H
    // e.g. 1₀C₃ → ₁₀C₃, 5₂C₅ no — only when subscripts immediately after first digit
    t = t.replaceAllMapped(
      RegExp(r'([1-9])([₀₁₂₃₄₅₆₇₈₉]+)([PCH])([₀₁₂₃₄₅₆₇₈₉]+)'),
      (m) {
        final digits = m.group(1)! + _fromSub(m.group(2)!);
        return '${_toSub(digits)}${m.group(3)}${m.group(4)}';
      },
    );

    // nC(n−r) → ₙC(n−r) leftover
    t = t.replaceAll('nC(n−r)', 'ₙC(n−r)');
    t = t.replaceAll('nC(n-r)', 'ₙC(n−r)');

    // Broken pe02 example fragment
    t = t.replaceAll(
      '  ₇P₂ = 7×6 = 42\n ₇C₂ = 21 로 접근이 달라진다.)',
      '  ₇P₂ = 7×6 = 42\n'
      '(직책 없이 두 명만이면 ₇C₂ = 21)',
    );

    // "순열 도구 도구" double
    t = t.replaceAll('순열 도구 도구', '순열 도구');

    // Restore summary titles when missing 【6. 요약】 on left
    t = t.replaceAll(
      r"'<<<LEFT>>>\n✓ (fg)' = f'g + fg'\n✓ f'g' 로 쓰지 않기\n\n다음: 몫의 미분법\n<<<RIGHT>>>",
      r"'<<<LEFT>>>\n【6. 요약】\n✓ (fg)' = f'g + fg'\n✓ f'g' 로 쓰지 않기\n\n다음: 몫의 미분법\n<<<RIGHT>>>",
    );

    if (t != before) {
      f.writeAsStringSync(t);
      stdout.writeln('fixed $path');
    } else {
      stdout.writeln('ok $path');
    }
  }
}

String _fromSub(String s) {
  const map = {
    '₀': '0',
    '₁': '1',
    '₂': '2',
    '₃': '3',
    '₄': '4',
    '₅': '5',
    '₆': '6',
    '₇': '7',
    '₈': '8',
    '₉': '9',
  };
  return s.split('').map((c) => map[c] ?? c).join();
}

String _toSub(String digits) {
  const map = {
    '0': '₀',
    '1': '₁',
    '2': '₂',
    '3': '₃',
    '4': '₄',
    '5': '₅',
    '6': '₆',
    '7': '₇',
    '8': '₈',
    '9': '₉',
  };
  return digits.split('').map((c) => map[c] ?? c).join();
}
