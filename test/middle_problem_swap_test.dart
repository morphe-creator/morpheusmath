// 중등 문제 화면: 그림 자리(왼쪽 카드 / 오른쪽 칸)와 필기 유지, 객관식 보기는 카드 안.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_problem.dart';

import 'elementary_upper_kit.dart';

const _qView = ValueKey('elem-problem-view-question');
const _fView = ValueKey('elem-problem-view-figure');
const _place = ValueKey('elem-figure-place-toggle');
const _ink = ValueKey('elem-problem-figure-ink');
const _inline = ValueKey('elem-problem-inline-figure');

ElemTree _tree(int grade, String id) => ElemCourses.forGrade(grade)!.units.expand((u) => u.allTrees).firstWhere((t) => t.id == id);

int _strokes(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(find.descendant(of: find.byKey(_ink), matching: find.byType(CustomPaint)).first);
  return (paint.painter! as ElemInkPainter).strokes.length;
}

int _padStrokes(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(find.descendant(of: find.byKey(const ValueKey('elem-pad-ink')), matching: find.byType(CustomPaint)).first);
  return (paint.painter! as ElemInkPainter).strokes.length;
}

Future<ElemProgressStore> _store([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  return ElemProgressStore.open();
}

Future<void> _pumpStage(WidgetTester tester, ElemTree tree, int stage, ElemProgressStore store) async {
  await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
    key: UniqueKey(),
    tree: tree,
    stageIndex: stage,
    random: Random(4),
    store: store,
    enableSound: false,
    questionCount: 4,
    autoAdvance: const Duration(milliseconds: 10),
  )));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('합동 대응변: 도형 자리를 바꿔도 입력값과 필기가 남고, 다음 문항은 기본 자리로 시작한다', (tester) async {
    await setLandscape(tester);
    late ElemTree tree;
    var idx = -1;
    for (final (g, id) in const [(7, '중1-작도-03'), (7, '중1-도형-02'), (8, '중2-닮음-01'), (7, '중1-도형-01')]) {
      tree = _tree(g, id);
      idx = tree.stages.indexWhere((s) {
        final p = s.buildSet(Random(4), count: 4);
        return !p[0].isChoice && p[0].figure != null && p[1].figure != null && p[0].answer.length >= 2;
      });
      if (idx >= 0) break;
    }
    final probs = tree.stages[idx].buildSet(Random(4), count: 4);
    await _pumpStage(tester, tree, idx, await _store());
    expect(tester.takeException(), isNull);

    // 기본은 왼쪽: 문제 글·답칸과 그림이 한 카드에 함께 보인다.
    expect(find.byKey(_qView), findsOneWidget);
    expect(find.byKey(_inline), findsOneWidget);
    expect(find.byKey(_fView), findsNothing);
    expect(find.byKey(const ValueKey('elem-geo')), findsWidgets);
    expect(find.byKey(const ValueKey('elem-prompt')), findsOneWidget);
    final card = tester.getRect(find.byKey(const ValueKey('elem-problem-question')));
    final box = tester.getRect(find.byKey(const ValueKey('elem-answer-box')));
    expect(box.bottom, lessThanOrEqualTo(card.bottom - 8));
    expect(box.bottom, lessThanOrEqualTo(414));
    expect(find.text('연산 반복'), findsNothing);
    expect(find.text(tree.stages[idx].title), findsWidgets);

    final ans = probs[0].answer;
    await tester.tap(find.byKey(ValueKey('elem-key-${keyFor(ans[0])}')));
    await tester.pump();

    // 그림 위 필기(왼쪽). 그림은 문제 글 아래라 먼저 보이게 스크롤한다.
    await tester.ensureVisible(find.byKey(const ValueKey('elem-problem-ink-toggle')));
    await tester.pumpAndSettle();
    expect(_strokes(tester), 0);
    await tester.drag(find.byKey(_ink), const Offset(50, 30), warnIfMissed: false);
    await tester.pump();
    expect(_strokes(tester), 0, reason: '필기를 켜기 전에는 그려지지 않는다');
    await tester.tap(find.byKey(const ValueKey('elem-problem-ink-toggle')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(_ink));
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(_ink), const Offset(50, 30));
    await tester.pump();
    expect(_strokes(tester), 1);

    // 도형을 오른쪽으로: 문제 글·답칸은 왼쪽에 남고, 그림은 오른쪽 칸에 있다.
    await tester.tap(find.byKey(_place));
    await tester.pumpAndSettle();
    expect(find.byKey(_fView), findsOneWidget);
    expect(find.byKey(_inline), findsNothing);
    expect(find.byKey(_qView), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-prompt')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-answer-box')), findsOneWidget);
    expect(_strokes(tester), 1, reason: '자리를 바꿔도 그림 필기가 남는다');

    for (final ch in ans.substring(1).split('')) {
      await tester.tap(find.byKey(ValueKey('elem-key-${keyFor(ch)}')));
      await tester.pump();
    }

    await tester.tap(find.byKey(_place));
    await tester.pumpAndSettle();
    expect(find.byKey(_inline), findsOneWidget);
    expect(_strokes(tester), 1, reason: '다시 왼쪽으로 와도 그림 필기가 남는다');

    await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('2 / 4'), findsOneWidget, reason: '답을 친 뒤(${probs[0].answer}) 맞혔다');
    expect(find.byKey(_qView), findsOneWidget);
    expect(find.byKey(_inline), findsOneWidget, reason: '다음 문항은 기본(왼쪽) 자리로 시작한다');
    expect(find.byKey(_fView), findsNothing);
    expect(_strokes(tester), 0);
  });

  testWidgets('그림 없는 문항은 도형 자리 단추가 없고, 왼쪽 글자 배율이 문제 보기에 적용된다', (tester) async {
    await setLandscape(tester);
    final store = await _store({ElemTextScale.leftKey: 1.4});
    final tree = _tree(8, '중2-닮음-01');
    final idx = tree.stages.indexWhere((s) => s.kind == ElemStageKind.compute);
    await _pumpStage(tester, tree, idx, store);
    expect(tester.takeException(), isNull);
    final hasFig = tree.stages[idx].buildSet(Random(4), count: 4).first.figure != null;
    expect(find.byKey(_place), hasFig ? findsOneWidget : findsNothing);
    expect(find.text('연산 반복'), findsNothing);
    final scaler = MediaQuery.textScalerOf(tester.element(find.byKey(const ValueKey('elem-prompt'))));
    expect(scaler.scale(10), closeTo(14, 0.01));
    expect(find.byType(ElemTextScaleButtons), findsOneWidget);
  });

  testWidgets('중1 · 중2 그림 문항 첫 화면: 배율 1.0과 1.4에서 답칸이 카드 안에 보인다', (tester) async {
    await setLandscape(tester);
    for (final scale in const [1.0, 1.4]) {
      for (final (g, id) in const [(7, '중1-작도-03'), (7, '중1-도형-02'), (8, '중2-닮음-01'), (8, '중2-피타고라스-01')]) {
        final tree = _tree(g, id);
        for (var i = 0; i < tree.stages.length; i++) {
          final p = tree.stages[i].buildSet(Random(4), count: 4).first;
          if (p.isChoice) continue;
          await _pumpStage(tester, tree, i, await _store({ElemTextScale.leftKey: scale}));
          expect(tester.takeException(), isNull);
          final card = tester.getRect(find.byKey(const ValueKey('elem-problem-question')));
          final box = tester.getRect(find.byKey(const ValueKey('elem-answer-box')));
          expect(box.bottom, lessThanOrEqualTo(card.bottom - 8), reason: '$id#$i');
        }
      }
    }
  });

  testWidgets('객관식 ①~⑤는 왼쪽 카드 안(문제 글 아래)에 있고, 기본 그림 자리가 오른쪽이면 오른쪽 칸에 뜬다. 연습장 필기는 자리를 바꿔도 남는다', (tester) async {
    await setLandscape(tester);
    const problem = ElemProblem(
      prompt: '밑변 4, 높이 6인 삼각형의 넓이는?',
      answer: '12',
      explanation: '4×6÷2=12',
      choices: ['12', '10', '24', '8', '16'],
      figure: ElemLinesFigure('foot', labels: ['A', 'H', 'l']),
      figurePlacement: ElemFigurePlacement.right,
    );
    await tester.pumpWidget(elemTestApp(
      Scaffold(
        body: ElemTextScalePane.left(
          child: ElemProblemPracticeBody(
            problem: problem,
            padKey: '0',
            choiceBox: Column(
              key: const ValueKey('elem-choice-box'),
              children: [
                for (var i = 0; i < 5; i++)
                  OutlinedButton(key: ValueKey('elem-choice-$i'), onPressed: () {}, child: Text(['①', '②', '③', '④', '⑤'][i])),
              ],
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('elem-prompt')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-choice-box')), findsOneWidget);
    final card = tester.getRect(find.byKey(const ValueKey('elem-problem-question')));
    for (var i = 0; i < 5; i++) {
      final c = tester.getRect(find.byKey(ValueKey('elem-choice-$i')));
      expect(c.top, greaterThan(tester.getRect(find.byKey(const ValueKey('elem-prompt'))).bottom - 1));
      expect(c.bottom, lessThanOrEqualTo(card.bottom + 1));
    }
    // 아래 줄 전용 보기 줄은 없고, 기본 자리는 오른쪽 도형 칸.
    expect(find.byKey(_inline), findsNothing);
    expect(find.byKey(_fView), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-right-tab-figure')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-right-tab-pad')), findsOneWidget);

    // 연습장으로 바꿔 필기한 뒤, 도형 왼쪽/오른쪽으로 옮겨도 획이 남는다.
    await tester.tap(find.byKey(const ValueKey('elem-right-tab-pad')));
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(const ValueKey('elem-pad-ink')), const Offset(40, 20));
    await tester.pump();
    expect(_padStrokes(tester), 1);

    await tester.tap(find.byKey(_place));
    await tester.pumpAndSettle();
    expect(find.byKey(_inline), findsOneWidget);
    expect(find.byKey(_fView), findsNothing);
    expect(_padStrokes(tester), 1, reason: '도형을 왼쪽으로 옮겨도 연습장 필기가 남는다');

    await tester.tap(find.byKey(_place));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-right-tab-pad')));
    await tester.pumpAndSettle();
    expect(_padStrokes(tester), 1);
  });
}
