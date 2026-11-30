import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'elementary_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

const _landscape = Size(920, 414);

Future<void> _setSize(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = _landscape;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget home) => ProviderScope(child: MaterialApp(home: home));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final course = ElemCourses.forGrade(2)!;

  late ElemProgressStore store;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await ElemProgressStore.open();
  });

  testWidgets('초2 과정 화면: 12개 대단원을 차례로 열어도 넘치지 않는다', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 2, store: store, enableSound: false)));
    await tester.pump();
    for (final u in course.units) {
      await openElemUnitSheet(tester, u.id);
      expect(tester.takeException(), isNull, reason: u.title);
      expect(find.byKey(ValueKey('elem-tree-${u.trees.first.id}')), findsOneWidget);
    }
  });

  testWidgets('초2 모든 개념·예제 화면이 넘치지 않는다', (tester) async {
    await _setSize(tester);
    for (final u in course.units) {
      for (final t in u.allTrees) {
        for (final list in [t.screens, t.examples]) {
          if (list.isEmpty) continue;
          await tester.pumpWidget(_app(ElemConceptScreen(key: UniqueKey(), title: t.title, screens: list)));
          for (var i = 0; i < list.length; i++) {
            expect(tester.takeException(), isNull, reason: '${t.id} ${i + 1}쪽');
            if (i < list.length - 1) {
              await tester.tap(find.byKey(const ValueKey('elem-concept-next')));
              await tester.pumpAndSettle();
            }
          }
        }
      }
    }
  });

  testWidgets('초2 그림(자릿값·쌓기나무·자·표·그래프·달력·배열)이 오류 없이 그려진다', (tester) async {
    await _setSize(tester);
    final figures = <ElemFigure>[];
    final r = Random(5);
    for (final u in course.units) {
      for (final t in u.allTrees) {
        for (final s in [...t.screens, ...t.examples]) {
          if (s.figure != null) figures.add(s.figure!);
        }
        for (final st in t.stages) {
          for (final p in st.buildSet(r).take(4)) {
            if (p.figure != null) figures.add(p.figure!);
          }
        }
      }
    }
    final kinds = figures.map((f) => f.runtimeType).toSet();
    for (final k in [
      ElemPlaceValueFigure,
      ElemCubesFigure,
      ElemRulerFigure,
      ElemUnitMeasureFigure,
      ElemTapeFigure,
      ElemSortFigure,
      ElemTableFigure,
      ElemGraphFigure,
      ElemArrayFigure,
      ElemCalendarFigure,
      ElemClockFigure,
    ]) {
      expect(kinds, contains(k));
    }
    for (final f in figures) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: Center(child: SizedBox(width: 420, height: 300, child: ElemFigureView(f)))),
      ));
      expect(tester.takeException(), isNull, reason: f.runtimeType.toString());
    }
  });

  testWidgets('네 자리 답을 숫자판으로 입력해 맞힐 수 있다', (tester) async {
    await _setSize(tester);
    final tree = course.units.firstWhere((u) => u.id == 'g2-num4').trees.first;
    final stage = tree.stages.first;
    final expected = stage.buildSet(Random(4));
    await tester.pumpWidget(_app(ElemPracticeScreen(
      tree: tree,
      stageIndex: 0,
      random: Random(4),
      store: store,
      enableSound: false,
      autoAdvance: const Duration(milliseconds: 10),
    )));
    for (final p in expected) {
      expect(p.isChoice, isFalse);
      for (final ch in p.answer.split('')) {
        await tester.tap(find.byKey(ValueKey('elem-key-$ch')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-verdict-passed')), findsOneWidget);
    expect(store.passed(stage.id), isTrue);
  });

  testWidgets('곱셈 문장제 식 고르기: 보기 한 줄', (tester) async {
    await _setSize(tester);
    final tree = course.units.firstWhere((u) => u.id == 'g2-gugu').trees.first;
    final idx = tree.stages.indexWhere((s) => s.kind == ElemStageKind.wordHint);
    final first = tree.stages[idx].buildSet(Random(2)).first;
    expect(first.isChoice, isTrue);
    await tester.pumpWidget(_app(ElemPracticeScreen(
      tree: tree,
      stageIndex: idx,
      random: Random(2),
      store: store,
      enableSound: false,
    )));
    final ys = <double>{
      for (var i = 0; i < first.choices!.length; i++) tester.getCenter(find.byKey(ValueKey('elem-choice-$i'))).dy,
    };
    expect(ys.length, 1);
    expect(tester.takeException(), isNull);
  });
}
