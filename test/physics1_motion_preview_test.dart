import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics1_motion_data.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics1_motion_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder byKey(String id) => find.byKey(ValueKey(id));

void main() {
  Future<void> size(WidgetTester tester, Size surface) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(surface);
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  Future<void> tap(
    WidgetTester tester,
    String id, {
    bool scroll = false,
  }) async {
    final target = byKey(id);
    if (scroll) {
      await tester.scrollUntilVisible(
        target,
        160,
        scrollable: find
            .descendant(
              of: byKey('motion-scroll'),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
    }
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  test('44개 문항과 모든 화면 자료가 유효하며 수치·선택·구절을 검사한다', () {
    expect(motionQuestions.length, 44);
    expect(motionQuestions.map((q) => q.id).toSet().length, 44);
    expect(motionQuestions.where((q) => q.id.startsWith('OX')).length, 30);
    expect(motionQuestions.where((q) => q.id.startsWith('D')).length, 4);
    expect(motionQuestions.where((q) => q.id.startsWith('R1-')).length, 5);
    expect(motionQuestions.where((q) => q.id.startsWith('R2-')).length, 5);
    for (final q in motionQuestions) {
      if (q.choices.isNotEmpty)
        expect(q.answer, inInclusiveRange(0, q.choices.length - 1));
      if (q.material != null)
        expect(motionMaterials.containsKey(q.material), isTrue);
      if (q.bad != null) {
        expect(q.matches(choice: 1, span: q.bad), isTrue);
        expect(q.matches(choice: 1), isFalse);
      }
    }
    final ox = motionQuestions.where((q) => q.spans.isNotEmpty);
    expect(ox.where((q) => q.answer == 0).length, 15);
    expect(ox.where((q) => q.answer == 1).length, 15);
    for (var i = 0; i < 3; i++) {
      expect(ox.where((q) => q.bad == i).length, 5);
    }
    expect(motionConcept.map((c) => c.material), [
      'C-01',
      'C-02',
      'C-03',
      'C-04',
      'C-05',
      'C-06',
    ]);
    expect(ox.any((q) => q.stem.contains('가속도')), isFalse);
    final writtenMath = motionQuestions.where((q) => q.number != null);
    expect(writtenMath.length, 4);
    final fiveChoices = motionQuestions.where((q) => q.choices.length == 5);
    final positionCounts = List.filled(5, 0);
    var longestAnswer = 0;
    for (final q in fiveChoices) {
      positionCounts[q.answer]++;
      final length = q.choices[q.answer].length;
      if (q.choices.indexed.every(
        (e) => e.$1 == q.answer || e.$2.length < length,
      )) {
        longestAnswer++;
      }
    }
    expect(positionCounts, [3, 3, 2, 3, 2]);
    expect(longestAnswer / fiveChoices.length, lessThanOrEqualTo(.2));
    final split = motionQuestions.singleWhere((q) => q.id == 'D04');
    expect(split.matches(number: 2.0, choice: 2), isTrue);
    expect(split.matches(number: 2.0, choice: 1), isFalse);
    final numeric = motionQuestions.singleWhere((q) => q.id == 'R2-04');
    expect(numeric.matches(number: 6.0), isTrue);
    expect(numeric.matches(number: double.nan), isFalse);
  });

  testWidgets('새 과학 입구에서 물리학Ⅰ만 실제 수업 지도를 연다', (tester) async {
    await size(tester, const Size(800, 420));
    await tester.pumpWidget(
      const MaterialApp(
        home: SubjectLabEntryScreen(kind: SubjectLabKind.science),
      ),
    );
    await tester.pumpAndSettle();
    final scroll = find.descendant(
      of: byKey('subject-lab-scroll-science'),
      matching: find.byType(Scrollable),
    );
    final other = byKey('subject-lab-science-화학Ⅰ');
    await tester.scrollUntilVisible(other, 250, scrollable: scroll);
    await tester.ensureVisible(other);
    await tester.pumpAndSettle();
    await tester.tap(other);
    await tester.pumpAndSettle();
    expect(find.byType(Physics1MotionScreen), findsNothing);
    final physics = byKey('subject-lab-science-물리학Ⅰ');
    await tester.ensureVisible(physics);
    await tester.pumpAndSettle();
    await tester.tap(physics);
    await tester.pumpAndSettle();
    expect(find.text('01  운동의 분류'), findsOneWidget);
    expect(tester.widget<ListTile>(byKey('motion-stage-0')).enabled, isTrue);
    expect(tester.widget<ListTile>(byKey('motion-stage-1')).enabled, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('개념→OX→자료→실전 1→실전 2 전체를 순서대로 푼다', (tester) async {
    await size(tester, const Size(1280, 720));
    await tester.pumpWidget(const MaterialApp(home: Physics1MotionScreen()));
    await tester.pumpAndSettle();
    await tap(tester, 'motion-stage-0');
    var showedVector = false,
        showedPracticeGraph = false,
        showedSpeedGraph = false;
    for (
      var i = 0;
      i < 38 && byKey('motion-ox-size-30').evaluate().isEmpty;
      i++
    ) {
      showedVector |= byKey('motion-track-vectors').evaluate().isNotEmpty;
      showedPracticeGraph |= byKey('motion-graph-C-04').evaluate().isNotEmpty;
      showedSpeedGraph |= byKey(
        'motion-graph-C-04-speed',
      ).evaluate().isNotEmpty;
      final option = byKey('elem-step-choice-0');
      if (option.evaluate().isNotEmpty) {
        await tester.ensureVisible(option);
        await tester.pumpAndSettle();
        await tester.tap(option, warnIfMissed: false);
        await tester.pumpAndSettle();
      }
      final finish = byKey('elem-concept-finish');
      final button = finish.evaluate().isNotEmpty
          ? finish
          : byKey('elem-concept-next');
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
    expect(showedVector && showedPracticeGraph && showedSpeedGraph, isTrue);
    expect(byKey('motion-ox-size-30'), findsOneWidget);
    await tap(tester, 'motion-ox-size-30');
    for (var i = 0; i < 30; i++) {
      final sentence = tester.widget<Text>(byKey('motion-ox-sentence')).data;
      final current = motionQuestions.singleWhere((q) => q.stem == sentence);
      String confirmKey;
      if (current.bad == null) {
        await tap(tester, 'motion-ox-false', scroll: true);
        confirmKey = 'motion-ox-true';
        await tap(tester, confirmKey, scroll: true);
      } else {
        await tap(tester, 'motion-ox-false', scroll: true);
        expect(
          tester.widget<FilledButton>(byKey('motion-next')).onPressed,
          isNull,
        );
        await tap(
          tester,
          'motion-ox-clause-${(current.bad! + 1) % current.spans.length}',
          scroll: true,
        );
        confirmKey = 'motion-ox-clause-${current.bad}';
        await tap(tester, confirmKey, scroll: true);
      }
      expect(find.textContaining('· 정답'), findsNothing);
      expect(byKey('motion-submit'), findsNothing);
      expect(
        tester.widget<FilledButton>(byKey('motion-next')).onPressed,
        isNull,
      );
      await tap(tester, confirmKey, scroll: true);
      expect(find.textContaining('· 정답'), findsOneWidget);
      await tap(tester, 'motion-next');
    }
    expect(find.text('30 / 30문항'), findsOneWidget);
    for (final prefix in ['D', 'R1-', 'R2-']) {
      await tap(tester, 'motion-stage-next');
      for (final question in motionQuestions.where(
        (q) => q.id.startsWith(prefix),
      )) {
        if (question.material == 'R2-A' || question.material == 'R2-B') {
          expect(byKey('motion-graph-${question.material}'), findsOneWidget);
          final table = 'motion-table-${question.material}';
          expect(byKey(table), findsNothing);
          expect(find.textContaining('수치표'), findsNothing);
        }
        if (question.number != null) {
          await tester.scrollUntilVisible(
            byKey('motion-number'),
            160,
            scrollable: find
                .descendant(
                  of: byKey('motion-scroll'),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await tester.enterText(
            byKey('motion-number'),
            question.id == 'D01' ? '99' : '${question.number}.0',
          );
          await tester.pumpAndSettle();
        }
        if (question.choices.isNotEmpty)
          await tap(
            tester,
            'motion-option-${question.id == "R1-04" ? 0 : question.answer}',
            scroll: true,
          );
        if (question.bad != null) {
          expect(
            tester.widget<FilledButton>(byKey('motion-submit')).onPressed,
            isNull,
          );
          await tap(tester, 'motion-span-${question.bad}', scroll: true);
        }
        await tap(tester, 'motion-submit');
        if (question.id == 'D01')
          expect(find.text('(가) 수치: 틀림 · (나) 선택: 맞음'), findsOneWidget);
        if (question.id == 'R1-04')
          expect(find.text('(가) 수치: 맞음 · (나) 선택: 틀림'), findsOneWidget);
        if (prefix == 'R2-') expect(find.textContaining('정답'), findsNothing);
        await tap(tester, 'motion-next');
      }
      final n = motionQuestions.where((q) => q.id.startsWith(prefix)).length;
      expect(
        find.text('${prefix == 'R2-' ? n : n - 1} / ${n}문항'),
        findsOneWidget,
      );
      if (prefix == 'R2-') {
        await tap(tester, 'motion-review-table-R2-A', scroll: true);
        expect(byKey('motion-table-R2-A'), findsOneWidget);
      }
    }
    await tap(tester, 'motion-stage-next');
    expect(find.text('01  운동의 분류'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
