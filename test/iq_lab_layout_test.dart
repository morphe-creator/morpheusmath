import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_plan.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_result.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_session.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_lab_screen.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_question_view.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_result_screen.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_session_screen.dart';

const _phoneLandscape = Size(1024, 480);

IqGlyph _g(String shape, int fill, {int turns = 0}) =>
    IqGlyph(shape: shape, fill: fill, turns: turns);

IqItem _matrixItem() {
  final cells = <IqGlyph?>[
    _g('circle', 0),
    _g('square', 1),
    _g('triangle', 2),
    _g('circle', 1),
    _g('square', 2),
    _g('triangle', 0),
    _g('circle', 2),
    _g('square', 0),
    null,
  ];
  return IqItem(
    id: 'layout-matrix',
    typeId: IqItemTypes.matrix.id,
    stem: '빈칸에 들어갈 도형으로 알맞은 것은?',
    choices: const ['①', '②', '③', '④'],
    answerIndex: 0,
    explanationKo: '행과 열의 규칙을 따른다.',
    visual: IqVisualSpec(
      kind: 'grid',
      cells: cells,
      columns: 3,
      promptIndex: 8,
    ),
    choiceVisuals: [
      IqVisualSpec(kind: 'row', cells: [_g('triangle', 1)], columns: 1),
      IqVisualSpec(kind: 'row', cells: [_g('circle', 0)], columns: 1),
      IqVisualSpec(kind: 'row', cells: [_g('square', 2)], columns: 1),
      IqVisualSpec(kind: 'row', cells: [_g('triangle', 2)], columns: 1),
    ],
    difficulty: 1,
  );
}

IqItem _oddOneItem() {
  return IqItem(
    id: 'layout-odd',
    typeId: IqItemTypes.oddOne.id,
    stem: '다른 하나만 고르면?',
    choices: const ['①', '②', '③', '④'],
    answerIndex: 2,
    explanationKo: '넷 중 하나만 모양이 다르다.',
    visual: IqVisualSpec(
      kind: 'row',
      cells: [
        _g('circle', 0),
        _g('circle', 0),
        _g('square', 0),
        _g('circle', 0),
      ],
      columns: 4,
    ),
    difficulty: 1,
  );
}

IqItem _numberItem() {
  return const IqItem(
    id: 'layout-rule',
    typeId: 'number_rule',
    stem: '규칙에 따라 빈칸에 알맞은 수는?\n2, 4, 6, 8, □',
    choices: ['9', '10', '12', '14'],
    answerIndex: 1,
    explanationKo: '2씩 더한다.',
    difficulty: 1,
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Size size = _phoneLandscape,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void _expectOnScreen(Rect rect, Size size, String name) {
  expect(rect.left, greaterThanOrEqualTo(-1), reason: '$name left');
  expect(rect.top, greaterThanOrEqualTo(-1), reason: '$name top');
  expect(rect.right, lessThanOrEqualTo(size.width + 1), reason: '$name right');
  expect(
    rect.bottom,
    lessThanOrEqualTo(size.height + 1),
    reason: '$name bottom',
  );
}

void _expectTwoByTwo(WidgetTester tester) {
  final c0 = tester.getRect(find.byKey(const ValueKey('iq-choice-0')));
  final c1 = tester.getRect(find.byKey(const ValueKey('iq-choice-1')));
  final c2 = tester.getRect(find.byKey(const ValueKey('iq-choice-2')));
  final c3 = tester.getRect(find.byKey(const ValueKey('iq-choice-3')));
  expect(c0.right, lessThanOrEqualTo(c1.left + 1));
  expect(c2.right, lessThanOrEqualTo(c3.left + 1));
  expect(c0.bottom, lessThanOrEqualTo(c2.top + 1));
  expect(c1.bottom, lessThanOrEqualTo(c3.top + 1));
  final q = tester.getRect(find.byKey(const ValueKey('iq-question-pane')));
  final grid = tester.getRect(find.byKey(const ValueKey('iq-choices-grid')));
  expect(q.right, lessThanOrEqualTo(grid.left + 1));
}

void main() {
  testWidgets('1024x480에서 왼쪽 문제·오른쪽 2행2열이고 넘치지 않는다', (tester) async {
    await _pump(
      tester,
      Scaffold(
        backgroundColor: const Color(0xFFF4F0E6),
        body: IqQuestionView(item: _matrixItem(), onPick: (_) {}),
      ),
    );
    _expectTwoByTwo(tester);
    expect(find.byKey(const ValueKey('iq-question-visual')), findsOneWidget);
    expect(find.byKey(const ValueKey('iq-choice-visual-0')), findsOneWidget);
    for (final key in [
      'iq-question-pane',
      'iq-choices-grid',
      'iq-choice-0',
      'iq-choice-1',
      'iq-choice-2',
      'iq-choice-3',
    ]) {
      _expectOnScreen(
        tester.getRect(find.byKey(ValueKey(key))),
        _phoneLandscape,
        key,
      );
    }
    expect(find.textContaining('행렬'), findsNothing);
    expect(find.textContaining('1단계'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('다른 것 찾기는 보기 안에 도형이 있고 지문에 네 칸을 반복하지 않는다', (tester) async {
    await _pump(
      tester,
      Scaffold(
        body: IqQuestionView(item: _oddOneItem(), onPick: (_) {}),
      ),
    );
    _expectTwoByTwo(tester);
    expect(find.byKey(const ValueKey('iq-question-visual')), findsNothing);
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(ValueKey('iq-choice-visual-$i')), findsOneWidget);
    }
    expect(find.text('다른 하나만 고르면?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('숫자 규칙 보기도 1024x480에서 2행2열이고 넘치지 않는다', (tester) async {
    await _pump(
      tester,
      Scaffold(
        body: IqQuestionView(item: _numberItem(), onPick: (_) {}),
      ),
    );
    _expectTwoByTwo(tester);
    expect(find.text('10'), findsOneWidget);
    expect(find.byKey(const ValueKey('iq-choice-visual-0')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('문항 화면은 1024x480에서 스크롤 없이 앱바 아래 한 화면에 담긴다', (tester) async {
    await _pump(
      tester,
      IqSessionScreen(args: const IqSessionArgs(seed: 20261125)),
    );
    expect(find.byType(Scrollable), findsNothing);
    expect(find.byKey(const ValueKey('iq-progress-bar')), findsOneWidget);
    expect(find.byType(IqQuestionView), findsOneWidget);
    _expectTwoByTwo(tester);
    final bar = tester.getRect(find.byType(AppBar));
    final pane = tester.getRect(find.byKey(const ValueKey('iq-question-pane')));
    expect(pane.top, greaterThanOrEqualTo(bar.bottom - 1));
    expect(find.text('문제 1/40'), findsOneWidget);
    for (var level = 1; level <= 5; level++) {
      expect(
        find.textContaining(IqSessionPlan.levelTitle(level)),
        findsNothing,
      );
    }
    expect(find.textContaining('행렬  ·'), findsNothing);
    expect(find.textContaining('행렬 ·'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('측정실 입구에 유형 설명이 없다', (tester) async {
    await _pump(tester, const IqLabScreen());
    expect(find.byKey(const ValueKey('iq-lab-start')), findsOneWidget);
    expect(find.text('연습 유형'), findsNothing);
    for (final type in IqItemTypes.all) {
      expect(find.textContaining(type.blurbKo), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('결과 화면이 1024x480에서 넘치지 않고 점수를 보여 준다', (tester) async {
    final result = IqResult(
      sessionId: 'iq-1',
      total: 40,
      correct: 22,
      reachedLevel: 2,
      byType: {
        for (final type in IqItemTypes.all)
          type.id: const IqTypeScore(attempted: 5, correct: 3),
      },
      byLevel: {
        for (var level = 1; level <= 5; level++)
          level: const IqTypeScore(attempted: 8, correct: 4),
      },
    );
    await _pump(tester, IqResultScreen(result: result));
    expect(find.byKey(const ValueKey('iq-result-score')), findsOneWidget);
    expect(find.byKey(const ValueKey('iq-result-reached')), findsOneWidget);
    expect(find.byKey(const ValueKey('iq-result-note')), findsOneWidget);
    expect(find.text('22 / 40'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
