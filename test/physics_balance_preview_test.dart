import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics1_motion_data.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics_balance_data.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics_balance_figures.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder k(String value) => find.byKey(ValueKey(value));

void main() {
  test('2022 문항 34개: 자료 존재, OX 균형, 수치와 실전 정답 검산', () {
    expect(balanceConcept.length, 7);
    for (var i = 0; i < balanceConcept.length; i++) {
      expect(balanceVisuals[i].length, balanceConcept[i].lines.length);
    }
    expect(balanceQuestions.length, 34);
    expect(balanceQuestions.map((q) => q.id).toSet().length, 34);
    final ox = balanceQuestions.where((q) => q.id.startsWith('OX'));
    expect(ox.where((q) => q.bad == null).length, 10);
    expect(ox.where((q) => q.bad != null).length, 10);
    for (final q in balanceQuestions.where((q) => q.material != null)) {
      expect(balanceMaterials.containsKey(q.material), isTrue);
    }
    MotionQuestion q(String id) =>
        balanceQuestions.singleWhere((q) => q.id == id);
    expect(q('D01').matches(number: .40 * 5, choice: 2), isTrue);
    expect(q('D01').choices.any((c) => RegExp(r'[0-9]').hasMatch(c)), isFalse);
    for (final q in balanceQuestions.where((q) => q.choices.length == 5)) {
      expect(balanceWrongReactions[q.id]?.length, 4, reason: q.id);
    }
    expect(q('D03').matches(number: 15), isTrue);
    expect(q('R1-03').matches(number: 16 + 10, choice: 1), isTrue);
    expect(q('R1-03').matches(number: 16 + 10, choice: 0), isFalse);
    expect(q('R2-04').matches(number: 60 * .30 / .40), isTrue);
  });

  testWidgets('2022 물리학 입구에서 공용 준비 확인과 5단계가 연결된다', (t) async {
    SharedPreferences.setMockInitialValues({});
    final semantics = t.ensureSemantics();
    await t.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      const MaterialApp(
        home: SubjectLabEntryScreen(kind: SubjectLabKind.science),
      ),
    );
    await t.pumpAndSettle();
    final card = k('subject-lab-science-물리학');
    Future<void> tap(String key, {bool item = false}) async {
      final f = k(key);
      if (item) {
        await t.scrollUntilVisible(
          f,
          140,
          scrollable: find
              .descendant(
                of: k('motion-scroll'),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await t.ensureVisible(f);
        await t.pumpAndSettle();
      }
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await t.scrollUntilVisible(
      card,
      180,
      scrollable: find.descendant(
        of: k('subject-lab-scroll-science'),
        matching: find.byType(Scrollable),
      ),
    );
    await t.ensureVisible(card);
    await t.pumpAndSettle();
    await tap('subject-lab-science-물리학');
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 160)),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('평형과 돌림힘 · 기존 미리보기'));
    await t.pumpAndSettle();
    expect(find.text('01  평형과 돌림힘'), findsOneWidget);
    await tap('physics-balance-recap');
    expect(k('balance-figure-recap'), findsOneWidget);
    Navigator.of(t.element(k('balance-figure-recap'))).pop();
    await t.pumpAndSettle();
    expect(find.textContaining('2022 개정 물리학'), findsOneWidget);
    expect(find.text('01  운동의 분류'), findsNothing);
    await tap('physics-balance-prereq');
    expect(k('physics-balance-prereq-screen'), findsOneWidget);
    expect(k('prereq-msg-0'), findsOneWidget);
    expect(k('prereq-msg-1'), findsNothing);
    await tap('prereq-next');
    expect(k('prereq-msg-1'), findsOneWidget);
    expect(k('prereq-msg-2'), findsNothing);
    await tap('prereq-x');
    await tap('prereq-o');
    expect(k('prereq-msg-2'), findsNothing);
    await tap('prereq-o');
    expect(k('prereq-msg-3'), findsOneWidget);
    expect(k('prereq-msg-4'), findsNothing);
    expect(k('prereq-o'), findsNothing);
    await t.pump(const Duration(seconds: 2));
    expect(k('prereq-msg-4'), findsNothing);
    await tap('prereq-next');
    expect(k('prereq-msg-4'), findsOneWidget);
    await tap('prereq-skip');
    await tap('motion-stage-0');
    var sawRepairPrediction = false;
    var sawRepairCalculation = false;
    final prediction = find.text(balanceRepairPrediction, findRichText: true);
    final calculation = find.textContaining('8×거리=2.4', findRichText: true);
    for (var i = 0; i < 52 && k('motion-ox-size-10').evaluate().isEmpty; i++) {
      if (prediction.evaluate().isNotEmpty && !sawRepairPrediction) {
        expect(calculation, findsNothing);
        expect(
          t.widget<FilledButton>(k('elem-concept-next')).onPressed,
          isNull,
        );
        sawRepairPrediction = true;
      }
      if (calculation.evaluate().isNotEmpty) {
        expect(sawRepairPrediction, isTrue);
        sawRepairCalculation = true;
      }
      final option = k('elem-step-choice-0');
      if (option.evaluate().isNotEmpty) {
        await t.ensureVisible(option);
        await t.pumpAndSettle();
        await t.tap(option, warnIfMissed: false);
        await t.pumpAndSettle();
      }
      final end = k('elem-concept-finish');
      await t.tap(end.evaluate().isNotEmpty ? end : k('elem-concept-next'));
      await t.pumpAndSettle();
    }
    expect(sawRepairPrediction && sawRepairCalculation, isTrue);
    expect(k('motion-ox-size-10'), findsOneWidget);
    expect(k('motion-ox-size-20'), findsOneWidget);
    expect(k('motion-ox-size-30'), findsNothing);
    await tap('motion-ox-size-10');
    for (var i = 0; i < 10; i++) {
      final stem = t.widget<Text>(k('motion-ox-sentence')).data;
      final q = balanceQuestions.singleWhere((q) => q.stem == stem);
      final key = q.bad == null
          ? 'motion-ox-true'
          : 'motion-ox-clause-${q.bad}';
      if (q.bad != null) await tap('motion-ox-false', item: true);
      await tap(key, item: true);
      await tap(key, item: true);
      await tap('motion-next');
    }
    expect(find.text('10 / 10문항'), findsOneWidget);
    for (final p in ['D', 'R1-', 'R2-']) {
      await tap('motion-stage-next');
      final subset = balanceQuestions.where((q) => q.id.startsWith(p));
      for (final q in subset) {
        expect(t.widget<Text>(k('motion-stem')).data, q.stem);
        if (q.id == 'R2-01') {
          expect(k('balance-figure-foot-exam'), findsOneWidget);
          expect(
            find.bySemanticsLabel(balanceFigureLabels['foot-exam']!),
            findsOneWidget,
          );
          expect(k('motion-table-R2-FOOT'), findsNothing);
        }
        if (q.id == 'R2-05') {
          expect(k('balance-figure-R2-FORCE'), findsOneWidget);
          expect(k('motion-table-R2-FORCE'), findsNothing);
        }
        if (q.number != null) {
          await t.ensureVisible(k('motion-number'));
          await t.enterText(k('motion-number'), '${q.number}');
          await t.pumpAndSettle();
        }
        if (q.answer >= 0) await tap('motion-option-${q.answer}', item: true);
        await tap('motion-submit');
        if (p == 'R2-') expect(find.textContaining('· 정답'), findsNothing);
        await tap('motion-next');
      }
      expect(
        find.text('${subset.length} / ${subset.length}문항'),
        findsOneWidget,
      );
    }
    await tap('motion-stage-next');
    expect(find.text('01  평형과 돌림힘'), findsOneWidget);
    semantics.dispose();
    expect(t.takeException(), isNull);
  });
  testWidgets('세로 390×760, 글자 130%에서 안전 카드와 시험 도식을 표시한다', (t) async {
    final size = const Size(390, 760);
    await t.binding.setSurfaceSize(size);
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      MaterialApp(
        builder: (ctx, child) => MediaQuery(
          data: MediaQuery.of(
            ctx,
          ).copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: const BalanceRecapScreen(),
      ),
    );
    await t.pumpAndSettle();
    expect(k('balance-figure-recap'), findsOneWidget);
    expect(t.getSize(k('balance-figure-recap')).width, lessThan(size.width));
    await t.drag(find.byType(SingleChildScrollView), const Offset(0, -280));
    await t.pumpAndSettle();
    expect(find.text('전시대를 낮게 밀면'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              for (final id in ['door-3', 'foot-exam', 'R2-FORCE'])
                SizedBox(height: 194, width: 360, child: BalanceFigure(id)),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(k('balance-figure-foot-exam'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
