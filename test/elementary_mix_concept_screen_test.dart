import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';

import 'elementary_upper_kit.dart';

Future<void> _enter(WidgetTester tester, String digits) async {
  final ok = find.byKey(const ValueKey('elem-key-ok'));
  await tester.ensureVisible(ok);
  await tester.pump();
  for (final ch in digits.split('')) {
    await tester.tap(find.byKey(ValueKey('elem-key-$ch')));
    await tester.pump();
  }
  await tester.ensureVisible(ok);
  await tester.tap(ok);
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester) async {
  final next = find.byKey(const ValueKey('elem-concept-next'));
  await tester.ensureVisible(next);
  await tester.tap(next);
  await tester.pumpAndSettle();
}

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _expectExprKept(String expr, {String? done, String? current}) {
  expect(find.byKey(const ValueKey('elem-board-expr')), findsOneWidget);
  expect(find.text(expr), findsWidgets);
  if (done != null) {
    expect(find.textContaining(done), findsWidgets);
  }
  if (current != null) {
    expect(find.textContaining(current), findsWidgets);
  }
}

void main() {
  testWidgets('초5 혼합 계산 개념은 제목 중복 없이 정보 판과 Step으로 진행한다', (tester) async {
    await setLandscape(tester);
    final tree = unitG5Mix.trees.first;
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(title: tree.title, screens: tree.screens)));
    await tester.pumpAndSettle();

    // 첫 화면은 인트로: 왼쪽 단원 제목 | 오른쪽 호롱의 시작 질문.
    expect(find.byKey(const ValueKey('elem-page-intro')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-intro-title')), findsOneWidget);
    expect(find.text('자연수의 혼합 계산'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-intro-divider')), findsOneWidget);
    expect(find.textContaining('여러 개가 있는 덧셈과 뺄셈은 어떻게 계산하면 좋을까?'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-chalkboard')), findsNothing);
    expect(find.text('시작'), findsWidgets);
    await _next(tester);

    expect(find.text('계산 순서 알기 · 계산 순서 알기'), findsNothing);
    expect(find.text('계산 순서 알기'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-chalkboard')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-step-bar')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-step-chip-0')), findsOneWidget);
    expect(find.text('Step 1'), findsWidgets);
    expect(find.textContaining('25 − 12 + 13'), findsWidgets);
    expect(find.byType(ElemHollongAvatar), findsWidgets);
    expect(find.text('그림이 없어요.'), findsNothing);

    await _next(tester);
    expect(find.byKey(const ValueKey('elem-step-prompt')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-chalkboard')), findsOneWidget);
    expect(find.byType(ElemHollongAvatar), findsWidgets);
    expect(find.textContaining('25 − 12 = ①'), findsWidgets);
    _expectExprKept('25 − 12 + 13', current: '25 − 12 = ①');

    await _enter(tester, '13');
    expect(find.byKey(const ValueKey('elem-step-correct')), findsOneWidget);
    expect(find.textContaining('25 − 12 = 13'), findsWidgets);
    _expectExprKept('25 − 12 + 13');

    await _next(tester);
    _expectExprKept('25 − 12 + 13', done: '① 25 − 12 = 13', current: '13 + 13 = ?');
    await _enter(tester, '26');
    expect(find.byKey(const ValueKey('elem-step-correct')), findsOneWidget);
    _expectExprKept('25 − 12 + 13', done: '① 25 − 12 = 13', current: '13 + 13 = 26');
  });

  testWidgets('단계 입력은 오답 3회 뒤 정답과 풀이를 보여 주고 다음으로 갈 수 있다', (tester) async {
    await setLandscape(tester);
    final tree = unitG5Mix.trees.first;
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(title: tree.title, screens: tree.screens)));
    await tester.pumpAndSettle();

    await _next(tester);
    await _next(tester);

    await _enter(tester, '1');
    expect(find.byKey(const ValueKey('elem-step-wrong')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-step-hint')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-concept-progress-blocked')), findsOneWidget);
    await _next(tester);
    expect(find.text('정답을 다시 찾아볼까요?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-concept-progress-return')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-step-wrong')), findsOneWidget);
    _expectExprKept('25 − 12 + 13', current: '25 − 12 = ①');

    await _enter(tester, '2');
    await _enter(tester, '3');
    expect(find.byKey(const ValueKey('elem-step-reveal')), findsOneWidget);
    expect(find.textContaining('25 − 12 = 13'), findsWidgets);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('elem-concept-next'))).onPressed, isNotNull);

    await _next(tester);
    expect(find.textContaining('13 + 13'), findsWidgets);
    _expectExprKept('25 − 12 + 13', done: '① 25 − 12 = 13', current: '13 + 13 = ?');
  });

  testWidgets('하단 Step 칩으로 단계를 바꾸고 오개념 선택에 맞춘 반응을 보여 준다', (tester) async {
    await setLandscape(tester);
    final tree = unitG5Mix.trees.first;
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(title: tree.title, screens: tree.screens)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('elem-step-chip-4')));
    await tester.pumpAndSettle();
    expect(find.text('Step 4'), findsWidgets);
    expect(find.byKey(const ValueKey('elem-page-infographic')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-board-figure')), findsOneWidget);
    // 인포그래픽을 누르면 별도 창에서 크게 열리고, 닫기 버튼으로 닫힌다.
    await tester.tap(find.byKey(const ValueKey('elem-figure-tap')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-figure-zoom-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-figure-zoom-viewer')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-figure-zoom-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-figure-zoom-page')), findsNothing);
    expect(find.byType(ElemHollongAvatar), findsWidgets);
    expect(find.byKey(const ValueKey('elem-step-prompt')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('elem-step-chip-5')));
    await tester.pumpAndSettle();
    expect(find.text('Step 5'), findsWidgets);
    expect(find.textContaining('36 ÷ (4 × 3)'), findsWidgets);
    expect(find.byKey(const ValueKey('elem-board-figure')), findsNothing);
    expect(find.byType(ElemHollongAvatar), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('elem-step-choice-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-step-wrong')), findsOneWidget);
    expect(find.textContaining('괄호가 없으면 27'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('elem-step-choice-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-step-correct')), findsOneWidget);
    expect(find.textContaining('맞아'), findsWidgets);
  });

  testWidgets('초5-혼합-01 모든 단계 입력에서 전체 식이 유지된다', (tester) async {
    await setLandscape(tester);
    final tree = unitG5Mix.trees.first;
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(title: tree.title, screens: tree.screens)));
    await tester.pumpAndSettle();

    await _next(tester);
    await _next(tester);
    await _enter(tester, '13');
    await _next(tester);
    _expectExprKept('25 − 12 + 13', done: '① 25 − 12 = 13', current: '13 + 13 = ?');
    await _enter(tester, '26');
    _expectExprKept('25 − 12 + 13');

    await tester.tap(find.byKey(const ValueKey('elem-step-chip-2')));
    await tester.pumpAndSettle();
    await _next(tester);
    await _enter(tester, '9');
    await _next(tester);
    _expectExprKept('36 ÷ 4 × 3', done: '① 36 ÷ 4 = 9', current: '9 × 3 = ?');
    await _enter(tester, '27');
    _expectExprKept('36 ÷ 4 × 3', done: '① 36 ÷ 4 = 9', current: '9 × 3 = 27');

    await tester.tap(find.byKey(const ValueKey('elem-step-chip-3')));
    await tester.pumpAndSettle();
    await _next(tester);
    await _enter(tester, '17');
    await _next(tester);
    _expectExprKept('40 − (12 + 5)', done: '① 12 + 5 = 17', current: '40 − 17 = ?');
    await _enter(tester, '23');
    _expectExprKept('40 − (12 + 5)');
  });

  testWidgets('초5 혼합 02는 곱셈이 한 덩어리라는 설명과 Step 화면을 보여 준다', (tester) async {
    await setLandscape(tester);
    final tree = unitG5Mix.trees[1];
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(title: tree.title, screens: tree.screens)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-chalkboard')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-step-bar')), findsOneWidget);
    expect(find.byType(ElemHollongAvatar), findsWidgets);
    expect(find.textContaining('한 덩어리'), findsWidgets);
    expect(find.text('그림이 없어요.'), findsNothing);
    await _next(tester);
    expect(find.textContaining('3개들이'), findsWidgets);
  });

  testWidgets('초5-혼합-02 모든 단계 입력에서 전체 식이 유지된다', (tester) async {
    await setLandscape(tester);
    final tree = unitG5Mix.trees[1];
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(title: tree.title, screens: tree.screens)));
    await tester.pumpAndSettle();

    await _next(tester);
    await _next(tester);
    _expectExprKept('20 + 3 × 4', current: '3 × 4 = ①');
    await _enter(tester, '12');
    await _next(tester);
    _expectExprKept('20 + 3 × 4', done: '① 3 × 4 = 12', current: '20 + 12 = ?');
    await _enter(tester, '32');
    _expectExprKept('20 + 3 × 4', done: '① 3 × 4 = 12', current: '20 + 12 = 32');

    await tester.tap(find.byKey(const ValueKey('elem-step-chip-2')));
    await tester.pumpAndSettle();
    await _next(tester);
    await _enter(tester, '12');
    await _next(tester);
    _expectExprKept('20 + 3 × 4 − 8 ÷ 2', done: '① 3 × 4 = 12', current: '8 ÷ 2 = ①');
    await _enter(tester, '4');
    await _next(tester);
    _expectExprKept('20 + 3 × 4 − 8 ÷ 2', done: '② 8 ÷ 2 = 4', current: '20 + 12 = ①');
    await _enter(tester, '32');
    await _next(tester);
    _expectExprKept('20 + 3 × 4 − 8 ÷ 2', done: '③ 20 + 12 = 32', current: '32 − 4 = ?');
    await _enter(tester, '28');
    _expectExprKept('20 + 3 × 4 − 8 ÷ 2', current: '32 − 4 = 28');

    await tester.tap(find.byKey(const ValueKey('elem-step-chip-3')));
    await tester.pumpAndSettle();
    await _next(tester);
    await _enter(tester, '23');
    await _next(tester);
    _expectExprKept('(20 + 3) × 4', done: '① 20 + 3 = 23', current: '23 × 4 = ?');
    await _enter(tester, '92');
    _expectExprKept('(20 + 3) × 4');
  });

  testWidgets('좁은 화면(640×360, 560×320)에서 키패드·말풍선·힌트가 넘치지 않는다', (tester) async {
    final tree = unitG5Mix.trees.first;
    for (final size in const [Size(640, 360), Size(560, 320)]) {
      await _setSize(tester, size);
      await tester.pumpWidget(elemTestApp(ElemConceptScreen(key: UniqueKey(), title: tree.title, screens: tree.screens)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$size 첫 화면');
      expect(find.byType(ElemHollongAvatar), findsWidgets);
      expect(find.byKey(const ValueKey('elem-intro-question')), findsOneWidget);

      await _next(tester);
      await _next(tester);
      expect(tester.takeException(), isNull, reason: '$size 입력 화면');
      expect(find.byKey(const ValueKey('elem-key-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-key-5')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-key-6')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-key-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-key-ok')), findsOneWidget);
      expect(find.byType(ElemHollongAvatar), findsWidgets);
      _expectExprKept('25 − 12 + 13', current: '25 − 12 = ①');

      await _enter(tester, '1');
      expect(find.byKey(const ValueKey('elem-step-hint')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$size 오답 힌트');
    }
  });

  testWidgets('초1 기존 개념 화면은 대화+그림 배치를 유지한다', (tester) async {
    await setLandscape(tester);
    final tree = ElemCourses.forGrade(1)!.units.first.trees.first;
    expect(tree.screens.first.keyPoints, isEmpty);
    expect(tree.screens.first.lessonPlan, isNull);
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(title: tree.title, screens: tree.screens)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-step-bar')), findsNothing);
    expect(find.byKey(const ValueKey('elem-chalkboard')), findsNothing);
    expect(find.byKey(const ValueKey('elem-figure-panel')), findsOneWidget);
    expect(find.text('그림이 없어요.'), findsNothing);
    expect(find.byType(ElemConceptScreen), findsOneWidget);
  });
}
