import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

/// 학생 화면의 지수는 ^ 가 아니라 위첨자(또는 앱 수식 렌더러)로 보여야 한다.
/// 허용: Σ·∫ 한계(_{..}^{..}, _a^b), 극한 접근(^{+} ^+), 분수·로그 지수 ^{m/n} ^{log..}
/// (렌더러가 위첨자로 그림 — 아래 위젯 테스트로 확인).
const _levels = [
  'H-CB-05', 'H-CB-11', 'H-CB-13', 'H-CONT-01', 'H-CONT-02', 'H-CONT-07',
  'H-CONT-09', 'H-CPX-05', 'H-CPX-06', 'H-CPX-08', 'H-DER-02', 'H-DER-04',
  'H-DER-05', 'H-DER-07', 'H-DER-07-H3', 'H-FN-01', 'H-FN-31', 'H-FN-32',
  'H-FN-33', 'H-FN-34', 'H-FN-35', 'H-FN-36', 'H-FN-37', 'H-FN-38', 'H-FN-39',
  'H-FN-40', 'H-FN-41', 'H-FN-42', 'H-FN-43', 'H-FN-44', 'H-FN-45', 'H-FN-46',
  'H-MAT-06', 'H-PE-01', 'H-PE-03', 'H-PE-10', 'H-PE-11', 'H-PE-13', 'H-PR-03',
  'H-PR-07', 'H-PR-11', 'H-SET-03', 'H-SET-08', 'M-DIVM-06', 'M-QUAD-08',
  'SEQ-14', 'SEQ-16', 'SEQ-17', 'SEQ-18', 'SEQ-19', 'SEQ-20', 'SEQ-22',
  'SEQ-23', 'SEQ-24', 'SEQ-25',
];

List<String> badCarets(String s) {
  final res = <String>[];
  for (var i = 0; i < s.length; i++) {
    if (s[i] != '^') continue;
    final before = s.substring(0, i);
    if (RegExp(r'_\{[^{}]*\}$').hasMatch(before) ||
        RegExp(r'_[A-Za-z0-9\-−]+$').hasMatch(before)) {
      continue;
    }
    final after = s.substring(i + 1);
    if (RegExp(r'^(\{[+\-−]\}|[+\-−])').hasMatch(after)) continue;
    if (after.startsWith('M')) continue;
    final brace = RegExp(r'^\{([^}]*)\}').firstMatch(after);
    if (brace != null) {
      final c = brace.group(1)!;
      if (c.contains('/') || c.startsWith('log')) continue;
    }
    final a = i < 12 ? 0 : i - 12;
    final b = i + 18 > s.length ? s.length : i + 18;
    res.add(s.substring(a, b).replaceAll('\n', ' '));
  }
  return res;
}

void main() {
  test('mmSup: 위첨자 변환과 대체', () {
    expect(mmSup(43), '⁴³');
    expect(mmSup(-3), '⁻³');
    expect(mmSup('x + 2'), 'ˣ⁺²');
    expect(mmSup('(x−2)'), '⁽ˣ⁻²⁾');
    expect(mmSup('m/n'), '^{m/n}');
    expect(mmUnsup('²³'), '23');
  });

  testWidgets('분수·로그 지수는 렌더러가 ^ 없이 위첨자로 그린다', (tester) async {
    const samples = [
      '8^{2/3} 의 값은?',
      'a^{−1/2}=1/a^{1/2}\n  = 1/√a.',
      '√a (a≥0) 를 지수로 쓰면\na^{1/2}.',
      '9^{1/2}\n  =√9=3.',
      '예3) y=√(x²+1)\n   =(x²+1)^{1/2}',
      'a^{−1/2}',
      '(a^{1/n})ᵐ=(aᵐ)^{1/n}',
      '2^{log_2 5} + log_3 1 = ?',
      'a^{log_a 7} = ? (7>0)',
      '10^{log N}',
      'a^M = x',
      '(x²+1)^{1/2}',
    ];
    final failed = <String>[];
    for (final s in samples) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MathExpressionDisplay(
              expression: s,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      );
      final texts = <String>[
        for (final w in tester.widgetList<Text>(find.byType(Text)))
          w.data ?? w.textSpan?.toPlainText() ?? '',
        for (final w in tester.widgetList<RichText>(find.byType(RichText)))
          w.text.toPlainText(),
      ];
      if (texts.any((t) => t.contains('^'))) failed.add(s);
    }
    expect(failed, isEmpty, reason: failed.join(' | '));
  });

  test('이론 페이지·생성 문제에 ^ 지수가 남지 않는다', () async {
    final problems = <String>[];
    for (final id in _levels) {
      final found = <String>[];
      void rec(String field, String? s) {
        if (s == null || !s.contains('^')) return;
        for (final c in badCarets(s)) {
          found.add('$id $field: $c');
        }
      }

      for (final t in MathTheoryPagesCatalog.pagesFor(id)) {
        rec('theory', t);
      }
      final ps = await MathProblemGenerator()
          .generateAsync(id, 40)
          .timeout(const Duration(seconds: 25));
      for (final p in ps) {
        rec('question', p.question);
        rec('explanation', p.explanation);
        rec('hint', p.hint);
        for (final s in p.symbols) {
          rec('choice', s);
        }
        for (final s in p.blackboardPages) {
          rec('board', s);
        }
        for (final s in p.intermediateSteps) {
          rec('stepLabel', s.label);
        }
      }
      problems.addAll(found.toSet().take(5));
    }
    expect(problems, isEmpty, reason: problems.take(20).join('\n'));
  }, timeout: const Timeout(Duration(minutes: 10)));
}