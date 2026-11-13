// Phase 2: re-split duplicated dual panes; det→ad−bc; nPr→ₙPᵣ style.
// Run: dart run tool/redual_and_notation_phase2.dart
import 'dart:io';
import 'dart:math' as math;

void main() {
  final dualFiles = [
    'lib/features/math_training/data/high_calculus_derivative_theory_pages.dart',
    'lib/features/math_training/data/high_calculus_integral_theory_pages.dart',
    'lib/features/math_training/data/high_calculus_limit_theory_pages.dart',
    'lib/features/math_training/data/high_calculus_continuity_theory_pages.dart',
    'lib/features/math_training/data/high_permutation_theory_pages.dart',
    'lib/features/math_training/data/high_combination_theory_pages.dart',
  ];

  for (final path in dualFiles) {
    final file = File(path);
    var src = file.readAsStringSync();
    final before = src;
    src = _redualAll(src);
    src = _applyNotation(src, protectIds: true);
    if (src != before) {
      file.writeAsStringSync(src);
      stdout.writeln('updated dual+notation: $path');
    } else {
      stdout.writeln('no dual change: $path');
    }
  }

  // det → ad−bc (matrix / equation)
  for (final path in [
    'lib/features/math_training/data/high_matrix_theory_pages.dart',
    'lib/features/math_training/data/high_equation_theory_pages.dart',
  ]) {
    final file = File(path);
    var src = file.readAsStringSync();
    final before = src;
    src = src.replaceAll(
      'A⁻¹=(1/det)(d −b; −c a)',
      'A⁻¹=(1/(ad−bc))(d −b; −c a)',
    );
    src = src.replaceAll(
      "A⁻¹=(1/det)[d −b; −c a]",
      "A⁻¹=(1/(ad−bc))[d −b; −c a]",
    );
    src = src.replaceAll('(det A ≠ 0)', '(ad−bc ≠ 0)');
    src = src.replaceAll('det=ad−bc\n', 'ad−bc\n');
    src = src.replaceAll('det A', 'ad−bc');
    src = src.replaceAll('1/det', '1/(ad−bc)');
    // avoid double
    src = src.replaceAll('1/(ad−bc)/(ad−bc)', '1/(ad−bc)');
    if (src != before) {
      file.writeAsStringSync(src);
      stdout.writeln('updated det: $path');
    }
  }

  // PR theory nCr
  final pr = File(
    'lib/features/math_training/data/high_counting_probability_theory_pages.dart',
  );
  var prSrc = pr.readAsStringSync();
  final prBefore = prSrc;
  prSrc = _applyNotation(prSrc, protectIds: false);
  if (prSrc != prBefore) {
    pr.writeAsStringSync(prSrc);
    stdout.writeln(
      'updated notation: high_counting_probability_theory_pages.dart',
    );
  }
}

/// Re-encode all dual string literals that look duplicated.
String _redualAll(String src) {
  // Match: '<<<LEFT>>>\n...\n<<<RIGHT>>>\n...'
  // Content may include \' and \\n
  final re = RegExp(
    r"'<<<LEFT>>>\\n((?:\\.|[^'\\])*)\\n<<<RIGHT>>>\\n((?:\\.|[^'\\])*)'",
  );
  return src.replaceAllMapped(re, (m) {
    final leftRaw = _unescapeDartString(m.group(1)!);
    final rightRaw = _unescapeDartString(m.group(2)!);
    final pair = _resplit(leftRaw, rightRaw);
    return "'${_escapeDartString('<<<LEFT>>>\n${pair.$1}\n<<<RIGHT>>>\n${pair.$2}')}'";
  });
}

(String, String) _resplit(String left, String right) {
  final L = left.trim();
  final R = right.trim();
  final similar = _isSimilar(L, R);

  // Prefer reconstructed full mono when similar; else keep distinct L/R
  final String full;
  if (similar) {
    // Prefer longer text as full mono
    full = R.length >= L.length ? R : L;
  } else if (R.isEmpty) {
    full = L;
  } else if (L.isEmpty) {
    full = R;
  } else {
    // Not similar: still tighten left if left is too long (>12 lines)
    if (L.split('\n').length > 12) {
      return _splitMono(L + (R.isNotEmpty && !L.contains(R) ? '\n$R' : ''));
    }
    return (L, R);
  }
  return _splitMono(full);
}

bool _isSimilar(String a, String b) {
  final na = a.replaceAll(RegExp(r'\s+'), ' ').trim();
  final nb = b.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (na.isEmpty || nb.isEmpty) return true;
  if (na == nb) return true;
  // containment
  if (na.length > 30 && nb.contains(na.substring(0, math.min(60, na.length)))) {
    return true;
  }
  if (nb.length > 30 && na.contains(nb.substring(0, math.min(60, nb.length)))) {
    return true;
  }
  // high char overlap
  final sa = na.split(' ').toSet();
  final sb = nb.split(' ').toSet();
  final inter = sa.intersection(sb).length;
  final uni = sa.union(sb).length;
  if (uni > 0 && inter / uni > 0.72) return true;
  return false;
}

(String, String) _splitMono(String mono) {
  mono = mono.trim();
  final titleRe = RegExp(r'^【([^】]+)】\s*\n*(.*)$', dotAll: true);
  final m = titleRe.firstMatch(mono);
  final title = m != null ? '【${m.group(1)}】' : '';
  final body = m != null ? (m.group(2) ?? '').trim() : mono;

  final lines = body.split('\n');
  // Left: title + key lines (formulas, bullets, first chunk)
  final key = <String>[];
  for (final line in lines) {
    if (key.length >= 8) break;
    // stop after a blank once we have enough substance
    if (line.trim().isEmpty && key.length >= 4) break;
    key.add(line);
  }
  // Prefer formula-heavy lines for left if available
  final formulaish = lines
      .where(
        (l) =>
            l.contains('=') ||
            l.contains('′') ||
            l.contains("'") ||
            l.contains('→') ||
            l.contains('·') ||
            l.trim().startsWith('✓') ||
            l.trim().startsWith('①') ||
            l.trim().startsWith('②') ||
            l.trim().startsWith('③'),
      )
      .take(8)
      .toList();
  final leftBody = formulaish.length >= 3
      ? formulaish.join('\n')
      : key.join('\n');
  final left = title.isEmpty
      ? leftBody.trim()
      : '$title\n${leftBody.trim()}'.trim();

  // Right: remaining lines after key, or full body if remaining thin
  final rest = lines.skip(key.length).join('\n').trim();
  var right = rest;
  if (right.length < 24) {
    // Use body, but if body == leftBody, add gentle expansion cues
    right = body.trim();
  }
  if (right.isEmpty) right = left;
  // Avoid exact clone: if identical, put tips on right from body lines not in key
  if (right.replaceAll(RegExp(r'\s+'), '') ==
      leftBody.replaceAll(RegExp(r'\s+'), '')) {
    final extra = lines.where((l) => !key.contains(l)).join('\n').trim();
    right = extra.isNotEmpty
        ? extra
        : (body.trim().isNotEmpty ? body.trim() : left);
    // Still identical short: split half
    if (right == leftBody || right == left) {
      final half = (lines.length / 2).ceil().clamp(1, lines.length);
      final leftLines = lines.take(half).join('\n').trim();
      final rightLines = lines.skip(half).join('\n').trim();
      return (
        title.isEmpty ? leftLines : '$title\n$leftLines'.trim(),
        rightLines.isEmpty ? leftLines : rightLines,
      );
    }
  }
  return (left, right);
}

String _applyNotation(String src, {required bool protectIds}) {
  var text = src;
  final protected = <String, String>{};
  var i = 0;
  if (protectIds) {
    text = text.replaceAllMapped(
      RegExp(r"'(H-(?:PE|CB|PR|LIM|DER|INT|CONT|MAT|CPX|FN)-\d{2}(?:-\d+)?)'"),
      (m) {
        final k = '@@ID${i++}@@';
        protected[k] = m.group(0)!;
        return k;
      },
    );
  }

  // Digit forms: 10P3 → ₁₀P₃, 7C2 → ₇C₂ (avoid touching code IDs)
  text = text.replaceAllMapped(
    RegExp(r'(?<![A-Za-z_])(\d{1,2})P(\d{1,2})(?![A-Za-z_])'),
    (m) => '${_subs(m.group(1)!)}P${_subs(m.group(2)!)}',
  );
  text = text.replaceAllMapped(
    RegExp(r'(?<![A-Za-z_])(\d{1,2})C(\d{1,2})(?![A-Za-z_])'),
    (m) => '${_subs(m.group(1)!)}C${_subs(m.group(2)!)}',
  );
  text = text.replaceAllMapped(
    RegExp(r'(?<![A-Za-z_])(\d{1,2})H(\d{1,2})(?![A-Za-z_])'),
    (m) => '${_subs(m.group(1)!)}H${_subs(m.group(2)!)}',
  );

  // Variable forms (longer first)
  text = text.replaceAll('nPn', 'ₙPₙ');
  text = text.replaceAll('nPr', 'ₙPᵣ');
  text = text.replaceAll('nCr', 'ₙCᵣ');
  text = text.replaceAll('nHr', 'ₙHᵣ');
  text = text.replaceAll('nCk', 'ₙCₖ');
  text = text.replaceAll('nC0', 'ₙC₀');
  text = text.replaceAll('nC1', 'ₙC₁');
  text = text.replaceAll('nCn', 'ₙCₙ');

  // Soft curriculum tone
  text = text.replaceAll('조합 엔진', '조합 핵심 식');
  text = text.replaceAll('순열 기본 엔진', '순열 기본 식');
  text = text.replaceAll('조건 순열의 엔진', '조건 순열의 기본');
  text = text.replaceAll('마무리 엔진', '마무리 핵심');
  text = text.replaceAll('의 엔진', '의 핵심');
  text = text.replaceAll('엔진', '핵심');

  for (final e in protected.entries) {
    text = text.replaceAll(e.key, e.value);
  }
  return text;
}

String _sub(String d) {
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
  return map[d] ?? d;
}

String _subs(String digits) => digits.split('').map(_sub).join();

String _unescapeDartString(String s) {
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (s[i] == r'\' && i + 1 < s.length) {
      final n = s[i + 1];
      if (n == 'n') {
        b.write('\n');
        i++;
        continue;
      }
      if (n == r'\') {
        b.write(r'\');
        i++;
        continue;
      }
      if (n == "'") {
        b.write("'");
        i++;
        continue;
      }
      if (n == r'$') {
        b.write(r'$');
        i++;
        continue;
      }
    }
    b.write(s[i]);
  }
  return b.toString();
}

String _escapeDartString(String s) => s
    .replaceAll(r'\', r'\\')
    .replaceAll("'", r"\'")
    .replaceAll('\r\n', '\n')
    .replaceAll('\n', r'\n')
    .replaceAll(r'$', r'\$');
