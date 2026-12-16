import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';

Finder k(String id) => find.byKey(ValueKey(id));

void main() {
  test('25개 새 원고가 원래 단원 ID로 열리고 101개 개념확인, 47개 비채점 분기를 보존한다', () {
    final histogram = [0, 0, 0];
    final sequences = <String>{};
    var open = 0, count = 0, uniqueLongest = 0;
    for (var i = 1; i <= 25; i++) {
      final id = 'SCI1-${i.toString().padLeft(2, '0')}';
      final source = File('$science1FinalDirectory$id.txt').readAsStringSync();
      final plan = parseScienceTxt(source, id);
      final summary = File(
        '$science1FinalDirectory${id}_summary.txt',
      ).readAsStringSync();
      expect(summary, contains('[필수 개념 복습]'));
      expect(summary, isNot(contains('정답:')));
      final assessed = <int>[];
      final parsedAnswers = <String>[];
      expect(plan.unitId, id);
      expect(plan.steps.where((s) => !s.isIntro).length, 4);
      for (final s in plan.steps) {
        for (final b in s.beats) {
          final p = b.prompt;
          if (p == null) continue;
          expect(p.choices.length, 3);
          expect(p.choices.toSet().length, 3);
          expect(
            p.choices.every((c) => p.reactions[c]?.isNotEmpty ?? false),
            isTrue,
            reason: "$id: ${p.question} | ${p.choices} vs ${p.reactions.keys}",
          );
          if (p.isOpenChoice) {
            expect(p.choices.every(p.accepts), isTrue);
            open++;
          } else {
            final at = p.choices.indexOf(p.answer);
            expect(at, greaterThanOrEqualTo(0));
            if (p.choices
                .where((s) => s != p.answer)
                .every((s) => s.length < p.answer.length))
              uniqueLongest++;
            histogram[at]++;
            assessed.add(at);
            parsedAnswers.add(p.answer);
            count++;
          }
        }
      }
      expect(assessed, hasLength(id == 'SCI1-20' ? 5 : 4));
      final authoredAnswers = RegExp(
        r'^정답:[ \t]*([^\r\n]+)',
        multiLine: true,
      ).allMatches(source).map((m) => m[1]!.trim()).where((x) => x != '자유선택');
      expect(parsedAnswers, authoredAnswers, reason: id);
      sequences.add(assessed.join());
    }
    expect(count, 101);
    expect(open, 47);
    expect(histogram, [35, 33, 33]);
    final spectrum = parseScienceTxt(
      File('${science1FinalDirectory}SCI1-06.txt').readAsStringSync(),
      'SCI1-06',
    );
    final branches = spectrum.steps
        .expand((s) => s.beats)
        .map((b) => b.prompt)
        .nonNulls
        .where((p) => p.isOpenChoice);
    expect(branches, hasLength(2));
    expect(
      branches.first.reactions['질량을 구한다'],
      allOf(contains('질량과 부피'), contains('직접 구별하기 어려워요')),
    );
    expect(sequences.length, greaterThan(12));
    expect(uniqueLongest, 0);
  });

  testWidgets('새 과학학습소 통합과학1 카드에서 실제 원고·정리 그림이 열리고 통합과학2는 유지된다', (t) async {
    await t.binding.setSurfaceSize(const Size(1200, 720));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final catalog = await t.runAsync(() => loadScienceTxtCatalog(rootBundle));
    expect(catalog!.invalidLessons, 0);
    final installedBranches = catalog.plans
        .where((p) => p.unitId.startsWith('SCI1-'))
        .expand((p) => p.steps)
        .expand((s) => s.beats)
        .map((b) => b.prompt)
        .nonNulls
        .where((p) => p.isOpenChoice);
    expect(installedBranches, hasLength(47));
    expect(catalog.plans.where((p) => p.unitId.startsWith('SCI1-')).length, 25);
    expect(catalog.plans.where((p) => p.unitId.startsWith('SCI2-')).length, 19);
    expect(
      catalog.finalSummaries.where((id) => id.startsWith('SCI1-')),
      hasLength(25),
    );
    expect(
      catalog.finalInfographics.where((id) => id.startsWith('SCI1-')),
      hasLength(25),
    );
    expect(
      catalog.finalInfographics,
      containsAll(['SCI1-01', 'SCI1-06', 'SCI1-25']),
    );

    await t.pumpWidget(
      const MaterialApp(
        home: SubjectLabEntryScreen(kind: SubjectLabKind.science),
      ),
    );
    await t.pumpAndSettle();
    final card = k('subject-lab-science-통합과학1');
    await t.scrollUntilVisible(
      card,
      160,
      scrollable: find.descendant(
        of: k('subject-lab-scroll-science'),
        matching: find.byType(Scrollable),
      ),
    );
    await t.ensureVisible(card);
    await t.pumpAndSettle();
    await t.runAsync(() async {
      await t.tap(card);
      for (
        var i = 0;
        i < 80 && k('science-txt-list-1').evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await t.pump(const Duration(milliseconds: 50));
      }
    });
    await t.pumpAndSettle();
    expect(k('science-txt-list-1'), findsOneWidget);
    final lesson = k('science-txt-SCI1-01');
    await t.tap(lesson);
    await t.pumpAndSettle();
    expect(k('science1-learning-popup-SCI1-01'), findsOneWidget);
    for (final step in ['concept', 'ox', 'practice1', 'practice2', 'summary']) {
      expect(k('science1-learning-$step'), findsOneWidget);
    }
    await t.tap(k('science1-learning-concept'));
    await t.pumpAndSettle();
    final view = t.widget<ElemStepConceptView>(
      find.byType(ElemStepConceptView),
    );
    expect(view.plan.unitId, 'SCI1-01');
    expect(
      view.plan.steps
          .expand((s) => s.beats)
          .any((b) => b.prompt?.question == '두 보고서를 어떻게 처리할까요?'),
      isTrue,
    );
    expect(view.accumulateDialogue, isTrue);
    Navigator.of(t.element(find.byType(ElemStepConceptView))).pop();
    await t.pumpAndSettle();
    final summary = k('science-summary-open-SCI1-06');
    await t.scrollUntilVisible(
      summary,
      160,
      scrollable: find.descendant(
        of: k('science-txt-list-1'),
        matching: find.byType(Scrollable),
      ),
    );
    await t.ensureVisible(summary);
    await t.pumpAndSettle();
    await t.runAsync(() async {
      await t.tap(summary);
      for (
        var i = 0;
        i < 80 && k('science-summary-SCI1-06').evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await t.pump(const Duration(milliseconds: 50));
      }
    });
    await t.pumpAndSettle();
    expect(k('science-summary-SCI1-06'), findsOneWidget);
    expect(k('science-summary-webp-SCI1-06'), findsOneWidget);
    expect(find.textContaining('정답:'), findsNothing);
    final full = k('science-summary-full-SCI1-06');
    await t.ensureVisible(full);
    await t.pumpAndSettle();
    await t.tap(full);
    await t.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
