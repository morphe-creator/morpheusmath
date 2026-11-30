import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';

import 'elementary_upper_kit.dart';

const _landscape = Size(920, 414);
const _narrow = Size(560, 320);

Future<void> _setSize(WidgetTester tester, Size size) async {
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

  testWidgets('초등 과정 화면은 학기 줄과 단원 원형 노드(아래 단원명, 위 별)로 보인다', (tester) async {
    await _setSize(tester, _landscape);
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 1, store: store, enableSound: false)));
    await tester.pump();
    expect(find.text('1학기'), findsOneWidget);
    expect(find.text('2학기'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-unit-tree')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-unit-g1-num9')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-unit-stars-g1-num9')), findsOneWidget);
    expect(find.text('9까지의 수'), findsWidgets);
    expect(find.text('덧셈과 뺄셈'), findsWidgets);
    // 아직 진도가 없으면 별은 비어 있다.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('elem-unit-stars-g1-num9')),
        matching: find.byIcon(Icons.star_rounded),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('elem-unit-stars-g1-num9')),
        matching: find.byIcon(Icons.star_border_rounded),
      ),
      findsNWidgets(3),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('단원 노드를 누르면 이어서 할 소단원 팝업이 열리고 개념·연산 버튼으로 들어간다', (tester) async {
    await _setSize(tester, _landscape);
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 1, store: store, enableSound: false)));
    await tester.pump();
    await openElemUnitSheet(tester, 'g1-addsub1');
    expect(find.byKey(const ValueKey('elem-subunit-popup-초1-덧뺄-01')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-unit-sheet-title-초1-덧뺄-01')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-tree-초1-덧뺄-01')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-open-concept-초1-덧뺄-01')), findsOneWidget);
    expect(find.text('개념정리'), findsWidgets);
    expect(find.byKey(const ValueKey('elem-stage-초1-덧뺄-01/compute')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-unit-sheet-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-subunit-popup-초1-덧뺄-01')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('단원을 모두 통과하면 노드 위에 별 3개가 채워진다', (tester) async {
    final unit = ElemCourses.forGrade(1)!.units.firstWhere((u) => u.id == 'g1-addsub1');
    for (final t in unit.allTrees) {
      for (final s in t.stages) {
        await store.saveRun(s.id, passed: true, correct: 9, averageSeconds: 1);
      }
    }
    await _setSize(tester, _landscape);
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 1, store: store, enableSound: false)));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('elem-unit-stars-g1-addsub1')),
        matching: find.byIcon(Icons.star_rounded),
      ),
      findsNWidgets(3),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('좁은 화면에서도 가로·세로 스크롤로 끝 단원을 열고 잘리지 않는다', (tester) async {
    await _setSize(tester, _narrow);
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 1, store: store, enableSound: false)));
    await tester.pump();
    expect(tester.takeException(), isNull);
    final last = find.byKey(const ValueKey('elem-unit-g1-addsub4'));
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(last, findsOneWidget);
    await tester.tap(last);
    await tester.pumpAndSettle();
    final lastUnit = ElemCourses.forGrade(1)!.units.firstWhere((u) => u.id == 'g1-addsub4');
    expect(find.byKey(ValueKey('elem-subunit-popup-${lastUnit.trees.first.id}')), findsOneWidget);
    expect(find.text('덧셈과 뺄셈(3)'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('소단원 노드가 대단원 옆에 줄지어 보이고, 누르면 유형 팝업이 열린다', (tester) async {
    await _setSize(tester, _landscape);
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 1, store: store, enableSound: false)));
    await tester.pump();
    final unit = ElemCourses.forGrade(1)!.units.firstWhere((u) => u.id == 'g1-addsub1');
    expect(find.byKey(const ValueKey('elem-unit-row-g1-addsub1')), findsOneWidget);
    for (final t in unit.allTrees) {
      final node = find.byKey(ValueKey('elem-subunit-${t.id}'));
      await tester.ensureVisible(node);
      expect(node, findsOneWidget, reason: t.id);
    }
    // 같은 줄(같은 세로 위치)에 대단원 노드와 소단원 노드가 놓인다.
    final a = tester.getTopLeft(find.byKey(ValueKey('elem-subunit-${unit.trees.first.id}'))).dy;
    final b = tester.getTopLeft(find.byKey(ValueKey('elem-unit-${unit.id}'))).dy;
    expect((a - b).abs() < 1, isTrue);
    final second = unit.trees.length > 1 ? unit.trees[1] : unit.trees.first;
    final node = find.byKey(ValueKey('elem-subunit-${second.id}'));
    await tester.ensureVisible(node);
    await tester.pumpAndSettle();
    await tester.tap(node);
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('elem-subunit-popup-${second.id}')), findsOneWidget);
    for (final s in second.stages) {
      expect(find.byKey(ValueKey('elem-stage-${s.id}')), findsOneWidget, reason: s.id);
    }
    // 연산 연습 줄은 맞는 연산 생성기가 있는 소단원에만 나온다(아래쪽이라 스크롤이 필요할 수 있다).
    expect(tester.takeException(), isNull);
  });

  testWidgets('소단원 총괄평가는 모든 유형을 통과해야 열리고, 기존 진도 키는 그대로다', (tester) async {
    await _setSize(tester, _landscape);
    final unit = ElemCourses.forGrade(1)!.units.firstWhere((u) => u.id == 'g1-addsub1');
    final tree = unit.trees.first;
    // 마지막 유형만 남기고 통과.
    for (final s in tree.stages.take(tree.stages.length - 1)) {
      await store.saveRun(s.id, passed: true, correct: 9, averageSeconds: 1);
    }
    await tester.pumpWidget(_app(ElemCourseScreen(grade: 1, store: store, enableSound: false)));
    await tester.pump();
    final node = find.byKey(ValueKey('elem-subunit-${tree.id}'));
    await tester.ensureVisible(node);
    await tester.tap(node);
    await tester.pumpAndSettle();
    final finalBtn = find.byKey(ValueKey('elem-final-${tree.id}'));
    expect(finalBtn, findsOneWidget);
    expect(find.textContaining('유형을 모두 통과하면 열려요'), findsOneWidget);
    // 잠겨 있으면 확인 창이 먼저 나온다.
    await tester.ensureVisible(finalBtn);
    await tester.pumpAndSettle();
    await tester.tap(finalBtn);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-lock-cancel')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-lock-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-unit-sheet-close')));
    await tester.pumpAndSettle();
    // 마지막 유형까지 통과하면 열린다(이미 통과한 진도는 그대로 인정).
    await store.saveRun(tree.stages.last.id, passed: true, correct: 9, averageSeconds: 1);
    await tester.tap(node);
    await tester.pumpAndSettle();
    expect(find.textContaining('90% 이상 맞히면 통과'), findsWidgets);
    await tester.ensureVisible(find.byKey(ValueKey('elem-final-${tree.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('elem-final-${tree.id}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-lock-cancel')), findsNothing);
    expect(find.textContaining('1 / '), findsOneWidget);
    expect(store.passed(ElemFinalAssessment.stageId(tree)), isFalse);
    expect(tester.takeException(), isNull);
  });}
