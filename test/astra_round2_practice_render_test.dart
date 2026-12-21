import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'elementary_upper_kit.dart';

// Exact frozen inputs copied by sample ID from the supplied Astra round-2 ZIP.
const _samples = r'''
{
  "B042": {
    "id": "고1-방정식-01/고1-방정식-01/compute/s20360157",
    "treeId": "고1-방정식-01",
    "stem": "{5 + 5i/2 − i}를 a + bi 꼴로 나타내면?",
    "choices": [
      "1 + 3i",
      "3 + i",
      "1 − 3i",
      "5 + 15i",
      "3 + 5i"
    ],
    "answer": "1 + 3i",
    "explanation": "분자와 분모에 2 + i를 곱해요. 분모 4 − i² = 5, 분자 10 + 15i + 5i² = 5 + 15i라 {5 + 15i/5} = 1 + 3i예요."
  },
  "B051": {
    "id": "고1-함수-01/고1-함수-01/compute/s20360644",
    "treeId": "고1-함수-01",
    "stem": "함수 f(x) = cases{3x − 1 | x ≥ −1 ; x² − 6 | x < −1}에 대하여 f(0) + f(−3)의 값은?",
    "choices": null,
    "answer": "2",
    "explanation": "0 ≥ −1이라서 f(0) = −1, −3 < −1이라서 f(−3) = 3. 합은 2예요. x의 값이 어느 구간에 있는지 먼저 봐요."
  },
  "B057": {
    "id": "고2-미분-01/고2-미분-01/check/s20370315",
    "treeId": "고2-미분-01",
    "stem": "다음 문장이 옳은지 판단하시오.\n함수 f(x) = x²에서 x의 값이 0에서 2까지 변할 때의 평균변화율은 4이다.",
    "choices": [
      "O",
      "X",
      "잘 모르겠다"
    ],
    "answer": "X",
    "explanation": "옳지 않아요(X). {f(2) − f(0)/2 − 0} = {4/2} = 2예요. 4는 y의 값의 변화량이에요."
  },
  "B058": {
    "id": "고2-미분-01/고2-미분-01/check/s20370316",
    "treeId": "고2-미분-01",
    "stem": "다음 문장이 옳은지 판단하시오.\n함수 f(x) = x³ − x² + 6x − 1에서 x의 값이 1에서 3까지 변할 때의 평균변화율은 14이다.",
    "choices": [
      "O",
      "X",
      "잘 모르겠다"
    ],
    "answer": "X",
    "explanation": "옳지 않아요(X). 평균변화율은 {f(3) − f(1)/3 − 1}예요. f(3) = 35, f(1) = 5라 {35 − 5/2} = 15예요."
  },
  "B059": {
    "id": "고2-미분-01/고2-미분-01/compute/s20370326",
    "treeId": "고2-미분-01",
    "stem": "함수 f(x) = −x³ − 3x² + x + 2에서 x의 값이 1에서 3까지 변할 때의 평균변화율은?",
    "choices": [
      "−23",
      "−22",
      "−24",
      "−25",
      "−26"
    ],
    "answer": "−24",
    "explanation": "평균변화율은 {f(3) − f(1)/3 − 1}예요. f(3) = −49, f(1) = −1이라 {−49 − (−1)/2} = −24예요."
  },
  "B060": {
    "id": "고2-미분-01/고2-미분-01/compute/s20370327",
    "treeId": "고2-미분-01",
    "stem": "함수 f(x) = 2x² + 4의 x = 1에서의 미분계수는?",
    "choices": null,
    "answer": "4",
    "explanation": "정의 f′(a) = lim_{h→0} {f(a + h) − f(a)/h}로 구해요. f(1 + h) − f(1) = 4h + 2h²이라 h로 나누면 4 + 2h이고, h → 0이면 4예요. 그래서 f′(1) = 4예요."
  }
}
''';

const _fractions = <String, List<(String, String)>>{
  'B042': [('5 + 15i', '5')],
  'B057': [('f(2) − f(0)', '2 − 0'), ('4', '2')],
  'B058': [('f(3) − f(1)', '3 − 1'), ('35 − 5', '2')],
  'B059': [('f(3) − f(1)', '3 − 1'), ('−49 − (−1)', '2')],
  'B060': [('f(a + h) − f(a)', 'h')],
};

void _fraction(WidgetTester t, String numerator, String denominator) {
  final f = find.byWidgetPredicate(
    (w) =>
        w is ElemStackedFraction &&
        w.numerator == numerator &&
        w.denominator == denominator,
  );
  expect(f, findsOneWidget, reason: '($numerator)/($denominator)');
  final rows = find.descendant(of: f, matching: find.byType(Text));
  expect(rows, findsAtLeastNWidgets(2));
  expect(t.getTopLeft(rows.first).dy, lessThan(t.getTopLeft(rows.last).dy));
}

void main() {
  final rows = (jsonDecode(_samples) as Map).cast<String, dynamic>();
  for (final entry in rows.entries) {
    final id = entry.key;
    final row = (entry.value as Map).cast<String, dynamic>();
    testWidgets('$id actual practice widget groups exact audit sample', (
      t,
    ) async {
      await t.binding.setSurfaceSize(const Size(920, 414));
      addTearDown(() => t.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final store = await ElemProgressStore.open();
      final choices = (row['choices'] as List?)?.cast<String>();
      final answer = row['answer'] as String;
      final p = ElemProblem(
        prompt: row['stem'] as String,
        answer: answer,
        explanation: row['explanation'] as String,
        choices: (choices?.isEmpty ?? true) ? null : choices,
        ox: choices?.contains(ElemProblem.oxUnsure) ?? false,
      );
      final tree = ElemTree(
        id: row['treeId'] as String,
        title: id,
        cycle: ElemCycle.foundation,
        achievementCodes: const [],
        summary: '',
        screens: const [],
        stages: [
          ElemStage(
            id: id,
            kind: ElemStageKind.compute,
            title: id,
            seconds: 120,
            typeId: id,
            gen: (_, _) => p,
          ),
        ],
      );
      await t.pumpWidget(
        elemTestApp(
          ElemPracticeScreen(
            tree: tree,
            stageIndex: 0,
            store: store,
            questionCount: 1,
            enableSound: false,
            random: Random(0),
            autoAdvance: const Duration(seconds: 20),
          ),
        ),
      );
      await t.pumpAndSettle();
      if (id == 'B042') _fraction(t, '5 + 5i', '2 − i');
      if (id == 'B051') {
        final cases = elemSplitPiecewise(
          p.prompt,
        ).firstWhere((s) => s.cases != null).cases!;
        expect(cases.rows.map((r) => r.cond), ['x ≥ −1', 'x < −1']);
        final r0 = find.byKey(const ValueKey('elem-cases-cond-0'));
        final r1 = find.byKey(const ValueKey('elem-cases-cond-1'));
        expect(r0, findsOneWidget);
        expect(r1, findsOneWidget);
        expect(t.getTopLeft(r0).dy, lessThan(t.getTopLeft(r1).dy));
        expect(t.getTopLeft(r0).dx, closeTo(t.getTopLeft(r1).dx, 1));
      }
      if (p.choices != null) {
        final f = find.text(answer).first;
        await t.ensureVisible(f);
        await t.tap(f);
      } else {
        for (final ch in answer.split('')) {
          await t.tap(find.byKey(ValueKey('elem-key-$ch')));
          await t.pump();
        }
        await t.tap(find.byKey(const ValueKey('elem-key-ok')));
      }
      await t.pump();
      expect(find.byKey(const ValueKey('elem-feedback')), findsOneWidget);
      for (final (n, d) in _fractions[id] ?? const <(String, String)>[]) {
        _fraction(t, n, d);
      }
      if (id == 'B060') expect(find.byType(ElemLimit), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
