import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/presentation/duel_create_screen.dart';
import 'package:morpheusmath/features/science/integration/revised_science_3f.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

void main() {
  testWidgets(
    'science room offers only counts its selected stages can supply',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1500, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: DuelCreateScreen())),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.widgetWithText(ChoiceChip, '과학'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      List<String> shortUnits(String course) =>
          RevisedScience3F.unitsFor(course).where((id) {
            final count = DuelQuestionFactory.build(
              subject: HomeworkSubject.science,
              stageIds: [id],
              count: 50,
            ).length;
            return count >= 10 && count < 15;
          }).toList();
      final physics = shortUnits('물리학').first;
      final chemistry = shortUnits('화학').first;
      void select(Set<String> ids) => tester
          .widget<HomeworkStageTreePicker>(find.byType(HomeworkStageTreePicker))
          .onChanged(ids);
      ChoiceChip countChip(int count) =>
          tester.widget(find.widgetWithText(ChoiceChip, '${count}문제'));

      for (final id in [physics, chemistry]) {
        select({id});
        await tester.pump();
        expect(countChip(10).selected, isTrue);
        expect(countChip(20).onSelected, isNull);
        expect(find.textContaining('10문항으로 조정'), findsOneWidget);
      }
      select({physics, chemistry});
      await tester.pump();
      expect(countChip(20).onSelected, isNotNull);
      expect(countChip(20).selected, isTrue);
      expect(countChip(30).onSelected, isNull);
      select({'fixture-empty-science-stage'});
      await tester.pump();
      expect(countChip(10).onSelected, isNull);
      final createButton = tester.widget<FilledButton>(
        find.byType(FilledButton),
      );
      expect(createButton.onPressed, isNull);
    },
  );

  testWidgets('geography duel caps count to the selected topic supply', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1500, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: DuelCreateScreen())),
    );
    await tester.pump(const Duration(milliseconds: 500));
    final socialChip = find.widgetWithText(ChoiceChip, '사회');
    await tester.ensureVisible(socialChip);
    await tester.pump();
    await tester.tap(socialChip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final picker = tester.widget<HomeworkStageTreePicker>(
      find.byType(HomeworkStageTreePicker),
    );
    expect(picker.roots.any((root) => root.titleKo == '세계시민과 지리'), isTrue);
    picker.onChanged({'rev-social:WCG-03'});
    await tester.pump();
    final fifteen = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '15문제'),
    );
    final twenty = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '20문제'),
    );
    expect(fifteen.selected, isTrue);
    expect(twenty.onSelected, isNull);
  });
}
