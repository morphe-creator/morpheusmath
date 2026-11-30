import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/popup_figure_button.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'elementary_upper_kit.dart';

/// 2400×1080 가로 폰(밀도 약 2.6)의 논리 크기.
const _landscape = Size(920, 414);

Future<void> _setSize(WidgetTester tester, [Size size = _landscape]) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget home) => ProviderScope(child: MaterialApp(home: home));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ElemProgressStore store;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await ElemProgressStore.open();
  });

  testWidgets('모으기와 가르기 개념 7화면을 넘기고 점검 답을 확인한다', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(_app(ElemConceptScreen(title: tree1GatherSplit.title, screens: tree1GatherSplit.screens)));
    expect(find.text('간식을 모으고 나눌 때 쓰는 배움이에요.'), findsOneWidget);
    expect(find.text('개념 시작'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-figure-panel')), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byKey(const ValueKey('elem-concept-next')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(find.text('이 유형으로 연습'), findsOneWidget);
    expect(find.text('4하고 3을 모으면 7대예요.'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('elem-check-1')));
    await tester.pump();
    expect(find.text('4하고 3을 모으면 7대예요.'), findsOneWidget);
    expect(find.text('맞았어요!'), findsOneWidget);
  });

  testWidgets('그림은 옆 패널에 있고 크게 보기 팝업으로 열린다', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(_app(ElemConceptScreen(title: 't', screens: tree1GatherSplit.screens)));
    await tester.tap(find.byKey(const ValueKey('elem-figure-zoom')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemFigureView), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('연산 반복 10문항을 다 맞히면 통과가 저장된다', (tester) async {
    await _setSize(tester);
    final stage = tree1GatherSplit.stages.first;
    final expected = stage.buildSet(Random(7));
    await tester.pumpWidget(_app(ElemPracticeScreen(
      tree: tree1GatherSplit,
      stageIndex: 0,
      random: Random(7),
      store: store,
      enableSound: false,
      autoAdvance: const Duration(milliseconds: 10),
    )));
    for (final p in expected) {
      expect(find.text(p.prompt), findsOneWidget);
      for (final ch in p.answer.split('')) {
        await tester.tap(find.byKey(ValueKey('elem-key-$ch')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-verdict-passed')), findsOneWidget);
    expect(store.passed(stage.id), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('문장제 2단계 식 고르기는 보기 한 줄로 답하고 틀리면 풀이와 다음 버튼', (tester) async {
    await _setSize(tester);
    final stage = tree2AddOneDigit.stages[2];
    expect(stage.kind, ElemStageKind.wordHint);
    final first = stage.buildSet(Random(3)).first;
    expect(first.isChoice, isTrue);
    await tester.pumpWidget(_app(ElemPracticeScreen(
      tree: tree2AddOneDigit,
      stageIndex: 2,
      random: Random(3),
      store: store,
      enableSound: false,
    )));
    final wrong = first.choices!.indexWhere((c) => c != first.answer);
    final rowYs = <double>{
      for (var i = 0; i < first.choices!.length; i++)
        tester.getCenter(find.byKey(ValueKey('elem-choice-$i'))).dy,
    };
    expect(rowYs.length, 1, reason: '보기 버튼은 가로 한 줄');
    await tester.tap(find.byKey(ValueKey('elem-choice-$wrong')));
    await tester.pump();
    expect(find.byKey(const ValueKey('elem-feedback')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-next')), findsOneWidget);
    expect(find.text('힌트 그림'), findsOneWidget);
  });

  testWidgets('숫자판 버튼은 가로 한 줄이다', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(_app(ElemPracticeScreen(
      tree: tree2AddOneDigit,
      stageIndex: 0,
      random: Random(1),
      store: store,
      enableSound: false,
    )));
    final ys = <double>{
      for (var d = 0; d <= 9; d++) tester.getCenter(find.byKey(ValueKey('elem-key-$d'))).dy,
      tester.getCenter(find.byKey(const ValueKey('elem-key-del'))).dy,
      tester.getCenter(find.byKey(const ValueKey('elem-key-ok'))).dy,
    };
    expect(ys.length, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('과정 화면: 대단원을 고르면 1순환 트리와 2순환 카드가 보이고, 2순환은 확인 뒤 연다', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 1, store: store, enableSound: false)));
    await tester.pump();
    expect(find.text('9까지의 수'), findsWidgets);
    // 1순환 소단원과 2순환 응용·심화 노드가 트리에 줄지어 있다.
    expect(find.byKey(const ValueKey('elem-subunit-초1-덧뺄-01')), findsOneWidget);
    final applied = find.byKey(const ValueKey('elem-subunit-초1-덧뺄-응용1'));
    await tester.ensureVisible(applied);
    await tester.pumpAndSettle();
    await tester.tap(applied);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-tree-초1-덧뺄-응용1')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('elem-stage-초1-덧뺄-응용1/blank')), 100,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('elem-unit-detail-초1-덧뺄-응용1')),
          matching: find.byType(Scrollable),
        ).first);
    await tester.ensureVisible(find.byKey(const ValueKey('elem-stage-초1-덧뺄-응용1/blank')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-stage-초1-덧뺄-응용1/blank')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-lock-go')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-lock-cancel')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('모든 대단원 화면이 가로 화면에서 넘치지 않는다', (tester) async {
    await _setSize(tester);
    final course = ElemCourses.forGrade(1)!;
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 1, store: store, enableSound: false)));
    await tester.pump();
    for (final u in course.units) {
      await openElemUnitSheet(tester, u.id);
      expect(tester.takeException(), isNull, reason: u.title);
    }
  });

  testWidgets('모든 개념·예제 화면과 문항 그림이 오류 없이 그려진다', (tester) async {
    await _setSize(tester);
    final figures = <ElemFigure>[];
    final course = ElemCourses.forGrade(1)!;
    final r = Random(11);
    for (final u in course.units) {
      for (final t in u.allTrees) {
        for (final s in [...t.screens, ...t.examples]) {
          if (s.figure != null) figures.add(s.figure!);
        }
        for (final st in t.stages) {
          for (final p in st.buildSet(r).take(3)) {
            if (p.figure != null) figures.add(p.figure!);
          }
        }
      }
    }
    expect(figures.length, greaterThan(100));
    for (final f in figures) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: Center(child: SizedBox(width: 420, height: 300, child: ElemFigureView(f)))),
      ));
      expect(tester.takeException(), isNull, reason: f.runtimeType.toString());
    }
  });

  testWidgets('모든 트리 개념 화면이 넘치지 않는다', (tester) async {
    await _setSize(tester);
    final course = ElemCourses.forGrade(1)!;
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

  testWidgets('PopupFigureButton 은 자산 이미지와 위젯을 모두 받는다', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            const PopupFigureButton(figureRef: 'asset:assets/none.png'),
            PopupFigureButton(
              key: const ValueKey('widget-fig'),
              label: '그림 크게',
              figureBuilder: (_) => const ElemFigureView(ElemTenFrameFigure(first: 7, second: 3)),
            ),
          ],
        ),
      ),
    ));
    await tester.tap(find.text('그림 크게'));
    await tester.pumpAndSettle();
    expect(find.byType(ElemFigureView), findsOneWidget);
  });

  test('초등 버튼 모양은 EyChrome 색 쌍(WCAG AA)을 그대로 쓴다', () {
    final f = elemFilled();
    final o = elemOutlined();
    expect(f.backgroundColor!.resolve({}), EyChrome.scheme.primary);
    expect(f.foregroundColor!.resolve({}), EyChrome.scheme.onPrimary);
    expect(f.backgroundColor!.resolve({WidgetState.disabled}), EyChrome.disabledFill);
    expect(o.foregroundColor!.resolve({}), EyChrome.scheme.primary);
    expect(o.backgroundColor!.resolve({}), EyChrome.paperCard);
    double lum(Color c) {
      double ch(double v) => v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
      return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
    }

    double ratio(Color a, Color b) {
      final x = lum(a), y = lum(b);
      return (max(x, y) + 0.05) / (min(x, y) + 0.05);
    }

    expect(ratio(EyChrome.scheme.onPrimary, EyChrome.scheme.primary), greaterThanOrEqualTo(4.5));
    expect(ratio(EyChrome.scheme.primary, EyChrome.paperCard), greaterThanOrEqualTo(4.5));
    expect(ratio(EyChrome.disabledInk, EyChrome.disabledFill), greaterThanOrEqualTo(4.5));
    expect(ratio(EyChrome.keyTitle, EyChrome.keyFill), greaterThanOrEqualTo(4.5));
  });


  testWidgets('개념 대화는 호롱이 왼쪽, 학생이 오른쪽인 메신저 말풍선이다', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(_app(ElemConceptScreen(title: tree1GatherSplit.title, screens: tree1GatherSplit.screens)));
    await tester.tap(find.byKey(const ValueKey('elem-concept-next')));
    await tester.pumpAndSettle();
    expect(find.text('호롱'), findsWidgets);
    expect(find.text('선생님'), findsNothing);
    expect(find.text('학생'), findsWidgets);
    expect(find.byType(ElemHollongAvatar), findsWidgets);
    expect(find.byType(ElemStudentAvatar), findsWidgets);
    final hollong = tester.getCenter(find.byType(ElemHollongAvatar).first);
    final student = tester.getCenter(find.byType(ElemStudentAvatar).first);
    expect(hollong.dx, lessThan(student.dx));
    final teacherBubble = tester.getRect(find.text('모두 5개가 돼요.'));
    final studentBubble = tester.getRect(find.text('과자 3개와 2개를 모으면요?'));
    expect(teacherBubble.center.dx, lessThan(studentBubble.center.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('과정 첫 화면에 오늘의 수수께끼와 다음 유형 물음표, 호롱 힌트가 있다', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 1, store: store, enableSound: false)));
    await tester.pump();
    await openElemUnitSheet(tester, 'g1-addsub1');
    expect(find.byKey(const ValueKey('elem-riddle')), findsOneWidget);
    expect(find.text('오늘의 수수께끼'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-riddle-go')), findsOneWidget);
    expect(find.text('풀어 보기'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-hollong-hint')), findsOneWidget);
    expect(find.text('다음 유형'), findsWidgets);
    expect(find.byType(ElemHollongAvatar), findsWidgets);
    expect(find.byKey(const ValueKey('elem-hollong-celebrate')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('단원을 모두 마치면 호롱 축하가 보인다', (tester) async {
    await _setSize(tester);
    final course = ElemCourses.forGrade(1)!;
    final unit = course.units.firstWhere((u) => u.id == 'g1-addsub1');
    for (final t in unit.allTrees) {
      for (final s in t.stages) {
        await store.saveRun(s.id, passed: true, correct: 9, averageSeconds: 1);
      }
    }
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 1, store: store, enableSound: false)));
    await tester.pump();
    await openElemUnitSheet(tester, 'g1-addsub1');
    expect(find.byKey(const ValueKey('elem-hollong-celebrate')), findsOneWidget);
    expect(find.textContaining('모두 해냈어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('오늘의 수수께끼는 같은 날이면 같은 기존 유형을 고른다', () {
    final course = ElemCourses.forGrade(1)!;
    final day = DateTime(2026, 11, 24);
    final a = elemTodaysRiddle(course, now: day);
    final b = elemTodaysRiddle(course, now: day);
    expect(a, isNotNull);
    expect(b, isNotNull);
    expect(a!.stage.id, b!.stage.id);
    expect(a.problem.prompt, b.problem.prompt);
    expect(a.problem.prompt, isNotEmpty);
    final other = elemTodaysRiddle(course, now: DateTime(2026, 11, 25));
    expect(other, isNotNull);
    expect(other!.problem.prompt, isNotEmpty);
  });

}
