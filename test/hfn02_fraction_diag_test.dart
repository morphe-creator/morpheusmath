import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_rational_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// 유리식2 칠판에서 가로 분수선으로 바뀌지 않고 `/`로 남는 줄을 찾는다.
void main() {
  testWidgets('H-FN-02 요점·설명·예시에 남은 슬래시', (tester) async {
    final pages = HighRationalTheoryPages.pages(2);
    final hits = <String>[];
    for (var i = 0; i < pages.length; i++) {
      final page = pages[i];
      final mc = TheoryMcPage.tryParse(page);
      if (mc != null) {
        final dual = DualPaneText.tryParse(mc.explanation);
        await _scan(tester, hits, 'p$i 문제', mc.stem);
        if (dual != null) {
          await _scan(tester, hits, 'p$i 요점', dual.left);
          await _scan(tester, hits, 'p$i 설명', dual.right);
        }
        continue;
      }
      final dual = DualPaneText.tryParse(page);
      if (dual == null) continue;
      await _scan(tester, hits, 'p$i 요점', dual.left);
      await _scan(tester, hits, 'p$i 설명', dual.right);
      if (dual.example != null) {
        await _scan(tester, hits, 'p$i 예시', dual.example!);
      }
    }
    for (final seed in [3, 11, 2026]) {
      final ps = HighFunctionProblemGenerator(
        random: Random(seed),
      ).generate('H-FN-02', 24);
      for (var i = 0; i < ps.length; i++) {
        final dual = DualPaneText.tryParse(ps[i].explanation);
        await _scan(tester, hits, 'seed$seed q$i 문제', ps[i].question);
        if (dual != null) {
          await _scan(tester, hits, 'seed$seed q$i 요점', dual.left);
          await _scan(tester, hits, 'seed$seed q$i 설명', dual.right);
        } else {
          await _scan(tester, hits, 'seed$seed q$i 해설', ps[i].explanation);
        }
      }
    }
    // ignore: avoid_print
    expect(hits, isEmpty, reason: hits.join('\n'));
  });
}

Future<void> _scan(
  WidgetTester tester,
  List<String> hits,
  String where,
  String body,
) async {
  final lines = body.split('\n');
  for (var n = 0; n < lines.length; n++) {
    final line = lines[n];
    if (!line.contains('/')) continue;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MathExpressionDisplay(
            expression: line,
            style: const TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ),
    );
    final raw = <String>[];
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      final data = text.data;
      if (data != null && data.contains('/')) raw.add(data);
      final span = text.textSpan;
      if (span != null) {
        span.visitChildren((child) {
          if (child is TextSpan && (child.text?.contains('/') ?? false)) {
            raw.add(child.text!);
          }
          return true;
        });
        if (span is TextSpan && (span.text?.contains('/') ?? false)) {
          raw.add(span.text!);
        }
      }
    }
    if (raw.isNotEmpty) {
      hits.add('$where L$n «$line» → ${raw.join(' | ')}');
    }
  }
}
