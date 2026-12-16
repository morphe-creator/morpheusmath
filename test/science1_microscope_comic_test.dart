import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_classroom.dart';

Finder k(String key) => find.byKey(ValueKey(key));

Future<void> untilLoaded(
  WidgetTester t,
  Finder finder,
  Future<void> Function() action,
) async {
  await t.runAsync(() async {
    await action();
    await t.pump(const Duration(milliseconds: 400));
    for (var i = 0; i < 110 && finder.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await t.pump();
    }
  });
  expect(finder, findsOneWidget);
  await t.pumpAndSettle();
}

void main() {
  test(
    'microscope uses one atlas on four distinct dialogue beats after the first choice',
    () async {
      final catalog = await loadScienceTxtCatalog(rootBundle);
      final lesson = catalog.plans.singleWhere((p) => p.unitId == 'SCI1-01');
      final stage = lesson.steps.firstWhere((s) => s.title == '관찰의 범위');
      final seen = <ElemExternalFigure>[];
      var choiceSeen = false;
      for (final beat in stage.beats) {
        if (beat.figure case final ElemExternalFigure comic
            when comic.name == 'concept_comic') {
          expect(choiceSeen, seen.isNotEmpty);
          seen.add(comic);
        }
        if (beat.prompt?.question == '물의 작은 생물을 확인하려면 어떤 조사를 먼저 할까요?') {
          choiceSeen = true;
        }
      }
      expect(seen.map((f) => f.args[1]), ['1', '2', '3', '4']);
      expect(seen.map((f) => f.args[0]).toSet(), hasLength(1));
      expect(seen.every((f) => f.args.last == 'focus'), isTrue);
      final data = await rootBundle.load(seen.first.args.first);
      expect(data.lengthInBytes, lessThan(200 * 1024));
    },
  );

  testWidgets(
    'SCI1 lesson uses current panel only and waits for first learner choice',
    (t) async {
      t.view.physicalSize = const Size(1024, 768);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final map = k('science1-map-SCI1-01-concept');
      await untilLoaded(
        t,
        map,
        () => t.pumpWidget(
          const MaterialApp(
            home: ScienceTxtClassroom(grade: 1, fixedGrade: true),
          ),
        ),
      );
      await t.tap(map);
      await t.pumpAndSettle();
      await t.tap(k('elem-step-picker'));
      await t.pumpAndSettle();
      await t.tap(k('elem-step-chip-1'));
      await t.pumpAndSettle();
      final next = k('elem-concept-next');
      final choice = k('elem-step-choice-1');
      Future<void> advanceUntil(Finder target) async {
        for (var i = 0; i < 8 && target.evaluate().isEmpty; i++) {
          await t.ensureVisible(next);
          if (k('elem-concept-progress-blocked').evaluate().isNotEmpty) break;
          await t.tap(next);
          await t.pumpAndSettle();
        }
        expect(target, findsOneWidget);
      }

      await advanceUntil(k('comic-focus-1'));
      expect(k('comic-focus-4'), findsNothing);
      await advanceUntil(choice);
      expect(k('comic-focus-2'), findsNothing);
      await t.ensureVisible(choice);
      await t.tap(choice);
      await t.pumpAndSettle();
      expect(find.text('전체 모습은 알지만 작은 생물은 보이지 않을 수 있어요.'), findsOneWidget);
      expect(find.textContaining('정답은'), findsNothing);
      await advanceUntil(k('comic-focus-2'));
      await advanceUntil(k('comic-focus-3'));
      await advanceUntil(k('comic-focus-4'));
      expect(k('comic-focus-1'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
}
