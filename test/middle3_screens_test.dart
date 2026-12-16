import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_graph_recall.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_plane_parabola.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

import 'elementary_upper_kit.dart';

/// 중3(grade 9) 화면 검사: 과정 · 개념 화면, 그림, 숫자판(√ 키 포함), 무리수 표기(근호 가로 막대 · 쌓은 분수), 다항식 · 이차방정식 해 표기,
/// 이차함수 그래프(포물선 · 꼭짓점 · 축 · 절편 이름표) 그림과 그림 보기, 그림 보기 칸 크기, 2학기 도형(삼각비 · 원의 성질) 화면과 [도형] 다시 보기,
/// 원고 형식 choiceFigure · inputFigure 가 문제 틀로 그려지는지, 트리 제목의 수식(위첨자), 2학기 통계 화면과 [자료] · [그래프] 다시 보기.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  upperScreenTests(
    9,
    figureKinds: const [ElemTableFigure, ElemGeoFigure, ElemPlaneFigure, ElemBarGraphFigure, ElemBoxPlotFigure, ElemScatterFigure],
    keypadTreeIds: const ['중3-제곱근-02', '중3-제곱근-03', '중3-제곱근-04', '중3-인수분해-02', '중3-이차방정식-01', '중3-이차방정식-응용', '중3-이차함수-02', '중3-이차관계-02', '중3-삼각비-01', '중3-원의성질-03', '중3-통계-02', '중3-통계-응용'],
  );

  final course = ElemCourses.forGrade(9)!;
  late ElemProgressStore store;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await ElemProgressStore.open();
  });

  /// 화면의 근호 위젯: 가로 막대(윗변 테두리) 상자와 그 안의 근호 안 글.
  Finder radical(String radicand) => find.byKey(ValueKey('elem-radical-$radicand'));

  Future<void> pumpMath(WidgetTester tester, String text) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: DefaultTextStyle.merge(
            style: const TextStyle(fontSize: 30),
            child: elemMathText(text, style: const TextStyle(fontSize: 30)),
          ),
        ),
      ),
    ));
  }

  /// 가로 막대가 근호 안 식 전체를 덮는지: 막대 상자의 가로 폭이 안의 글 폭 이상이고, 글은 상자 안에 있다.
  void expectBarCovers(WidgetTester tester, String radicand) {
    final bar = radical(radicand);
    expect(bar, findsOneWidget, reason: radicand);
    final box = tester.getRect(bar);
    final inner = find.descendant(of: bar, matching: find.byType(RichText));
    expect(inner, findsWidgets);
    for (final e in inner.evaluate()) {
      final r = tester.getRect(find.byWidget(e.widget).first);
      expect(r.left, greaterThanOrEqualTo(box.left - 0.5), reason: '$radicand 왼쪽');
      expect(r.right, lessThanOrEqualTo(box.right + 0.5), reason: '$radicand 오른쪽');
    }
    final deco = tester.widget<Container>(bar).decoration as BoxDecoration;
    expect((deco.border as Border).top.width, greaterThan(0), reason: '가로 막대');
  }

  testWidgets('무리수 표기: a√b · 분수 속 근호 · 근호 속 분수 · 근호 속 식 · 근호 속 거듭제곱을 그린다', (tester) async {
    await pumpMath(tester, '2√{3}');
    expectBarCovers(tester, '3');
    // 근호 기호는 글꼴 글자가 아니라 직접 그려서 막대 왼쪽 끝과 이어진다.
    expect(find.descendant(of: find.byType(ElemRadical), matching: find.byType(CustomPaint)), findsWidgets);
    expect(tester.getRect(find.byType(ElemRadical)).left, lessThan(tester.getRect(radical('3')).left));

    // 유리화한 꼴: 분자에 근호, 분모는 유리수(쌓은 분수 안에 근호).
    await pumpMath(tester, '{5√{14}/7}');
    expect(find.byKey(const ValueKey('elem-frac-5√{14}-7')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('elem-frac-5√{14}-7')), matching: radical('14')), findsOneWidget);
    expectBarCovers(tester, '14');

    // 유리화 전: 분모에 근호.
    await pumpMath(tester, '{1/√{2}}');
    expect(find.descendant(of: find.byKey(const ValueKey('elem-frac-1-√{2}')), matching: radical('2')), findsOneWidget);

    // 근호 안의 분수: 가로 막대가 쌓은 분수 전체를 덮는다.
    await pumpMath(tester, '√{{2/3}}');
    expectBarCovers(tester, '{2/3}');
    expect(find.descendant(of: radical('{2/3}'), matching: find.byKey(const ValueKey('elem-frac-2-3'))), findsOneWidget);

    // 근호 안의 식: 막대가 식 전체(x + 1)를 덮는다.
    await pumpMath(tester, '√{x + 1}');
    expectBarCovers(tester, 'x + 1');

    // 근호 안의 거듭제곱과 괄호.
    await pumpMath(tester, '√{(−3)^{2}} = 3');
    expectBarCovers(tester, '(−3)^{2}');
    await pumpMath(tester, '√{2^{2} × 3} = 2√{3}');
    expectBarCovers(tester, '2^{2} × 3');
    expectBarCovers(tester, '3');
    expect(tester.takeException(), isNull);
  });

  testWidgets('근호 · 분수는 둘레 글 크기를 따른다(문제 글 안에서 작아지지 않음)', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Center(child: elemMathText('√{5} + 4√{5}를 계산하면? {1/√{2}}', style: const TextStyle(fontSize: 30)))),
    ));
    final inner = find.descendant(of: radical('5').first, matching: find.byType(RichText));
    final rt = tester.widget<RichText>(inner.first);
    expect(rt.text.style?.fontSize, 30);
    expect(tester.getSize(radical('5').first).height, greaterThan(30));
    expect(tester.takeException(), isNull);
  });

  testWidgets('√ 키: 근호 답 문항에서만 나타나고, 친 답이 가로 막대 근호로 보이며 통과한다', (tester) async {
    await setLandscape(tester);
    for (final treeId in ['중3-제곱근-01', '중3-근호계산-01', '중3-근호계산-03']) {
      final tree = course.units.expand((u) => u.allTrees).firstWhere((t) => t.id == treeId);
      const idx = 0;
      final stage = tree.stages[idx];
      final expected = stage.buildSet(Random(4));
      await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
        key: UniqueKey(),
        tree: tree,
        stageIndex: idx,
        random: Random(4),
        store: store,
        enableSound: false,
        questionCount: 10,
        autoAdvance: const Duration(milliseconds: 10),
      )));
      await tester.pump();
      var typedRadical = 0;
      for (final p in expected) {
        if (p.isChoice) {
          await tester.tap(find.byKey(ValueKey('elem-choice-${p.choices!.indexOf(p.answer)}')));
        } else {
          final hasRad = p.answer.contains('√');
          expect(find.byKey(const ValueKey('elem-key-√')), hasRad ? findsOneWidget : findsNothing, reason: p.answer);
          final keys = p.answer.replaceAll('{', '').replaceAll('}', '').replaceAll('−', '-').split('');
          for (final ch in keys) {
            await tester.tap(find.byKey(ValueKey('elem-key-${keyFor(ch)}')));
            await tester.pump();
          }
          if (hasRad) {
            typedRadical++;
            final rad = RegExp(r'√\{(\d+)\}').firstMatch(p.answer)![1]!;
            final box = find.byKey(const ValueKey('elem-answer-box'));
            expect(find.descendant(of: box, matching: radical(rad)), findsOneWidget, reason: '답 칸의 근호 ${p.answer}');
          }
          await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 20));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
      expect(typedRadical, greaterThan(0), reason: treeId);
      expect(find.byKey(const ValueKey('elem-verdict-passed')), findsOneWidget, reason: treeId);
      expect(store.passed(stage.id), isTrue);
    }
  });

  testWidgets('√ 키는 한 번만 들어가고, 근호 없는 답(중2 문항)에는 숫자판이 예전 그대로', (tester) async {
    await setLandscape(tester);
    final m2 = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-pyth').trees.first;
    await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
      key: UniqueKey(),
      tree: m2,
      stageIndex: 0,
      random: Random(4),
      store: store,
      enableSound: false,
      questionCount: 10,
    )));
    await tester.pump();
    expect(find.byKey(const ValueKey('elem-key-√')), findsNothing);
    final m3 = course.units.first.trees.first;
    await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
      key: UniqueKey(),
      tree: m3,
      stageIndex: 0,
      random: Random(4),
      store: store,
      enableSound: false,
      questionCount: 10,
    )));
    await tester.pump();
    final p = m3.stages.first.buildSet(Random(4)).first;
    if (p.answer.contains('√')) {
      await tester.tap(find.byKey(const ValueKey('elem-key-√')));
      await tester.tap(find.byKey(const ValueKey('elem-key-√')));
      await tester.pump();
      expect(find.descendant(of: find.byKey(const ValueKey('elem-answer-box')), matching: find.text('√')), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('이차방정식 해 표기: 분자에 근호가 있는 분수도 쌓은 분수 + 가로 막대 근호', (tester) async {
    await pumpMath(tester, 'x = {−3 ± √{5}/2}');
    expectBarCovers(tester, '5');
    expect(find.byKey(const ValueKey('elem-radical-5')), findsOneWidget);
    await pumpMath(tester, '{1/√{3} + √{2}}의 분모를 유리화하면?');
    expectBarCovers(tester, '3');
    expectBarCovers(tester, '2');
    await pumpMath(tester, '(2x − 1)^{2} = 4x^{2} − 4x + 1');
    await pumpMath(tester, '근의 공식 x = {−b ± √{b^{2} − 4ac}/2a}');
    expect(find.byType(ElemStackedFraction), findsOneWidget, reason: '근의 공식은 분수로 쌓여야 한다');
    expect(find.textContaining('{'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('다항식 · 이차방정식 연습: 음수 · 분수 · 근호 답을 숫자판으로, 식 보기는 눌러서 통과한다(결과 단추 줄도 넘치지 않음)', (tester) async {
    await setLandscape(tester);
    var typedFrac = 0, typedNeg = 0, choice = 0;
    for (final (treeId, idx) in [('중3-이차방정식-02', 1), ('중3-이차방정식-03', 0), ('중3-이차방정식-04', 0), ('중3-인수분해-응용', 2), ('중3-인수분해-01', 0), ('중3-이차함수-01', 1), ('중3-이차함수-03', 1), ('중3-이차함수-04', 1), ('중3-이차관계-03', 1), ('중3-이차관계-04', 0), ('중3-이차관계-응용', 3)]) {
      final tree = course.units.expand((u) => u.allTrees).firstWhere((t) => t.id == treeId);
      final stage = tree.stages[idx];
      final expected = stage.buildSet(Random(4));
      await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
        key: UniqueKey(),
        tree: tree,
        stageIndex: idx,
        random: Random(4),
        store: store,
        enableSound: false,
        questionCount: 10,
        autoAdvance: const Duration(milliseconds: 10),
      )));
      await tester.pump();
      for (final p in expected) {
        if (p.isChoice) {
          choice++;
          await tester.tap(find.byKey(ValueKey('elem-choice-${p.choices!.indexOf(p.answer)}')));
        } else {
          expect(find.byKey(const ValueKey('elem-key-√')), p.answer.contains('√') ? findsOneWidget : findsNothing, reason: p.answer);
          if (p.answer.contains('/')) typedFrac++;
          if (p.answer.startsWith('-')) typedNeg++;
          for (final ch in p.answer.replaceAll('{', '').replaceAll('}', '').replaceAll('−', '-').split('')) {
            await tester.tap(find.byKey(ValueKey('elem-key-${keyFor(ch)}')));
            await tester.pump();
          }
          await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 20));
        expect(tester.takeException(), isNull, reason: '$treeId ${p.prompt}');
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$treeId 결과 화면');
      expect(find.byKey(const ValueKey('elem-verdict-passed')), findsOneWidget, reason: treeId);
      expect(store.passed(stage.id), isTrue, reason: treeId);
    }
    expect(typedFrac, greaterThan(0));
    expect(typedNeg, greaterThan(0));
    expect(choice, greaterThan(0));
  });

  test('포물선 그리기: 곡선 · 축 점선 · 꼭짓점 · 절편 점과 이름표를 단 만큼 그린다', () {
    Offset p(num x, num y) => Offset(200 + x * 20, 150 - y * 20);
    final all = _RecCanvas();
    paintElemParabolas(all, const [ElemParabola(1, 1, -4, vertexLabel: '(1, −4)', axisLabel: 'x = 1', xIntLabels: ['(−1, 0)', '(3, 0)'], yIntLabel: '(0, −3)')], p, 6);
    expect(all.count(#drawParagraph), 5, reason: '이름표 5개(꼭짓점 · 축 · x절편 2 · y절편)');
    expect(all.count(#drawCircle), greaterThanOrEqualTo(4), reason: '꼭짓점 · x절편 2 · y절편 점');
    expect(all.count(#drawPath), greaterThanOrEqualTo(1), reason: '곡선');
    final bare = _RecCanvas();
    paintElemParabolas(bare, const [ElemParabola(-2, 0, 3)], p, 6);
    expect(bare.count(#drawParagraph), 0, reason: '이름표를 달지 않으면 답이 그림에 나오지 않는다');
    expect(bare.count(#drawCircle), 0);
    expect(bare.count(#drawPath), greaterThanOrEqualTo(1));
  });

  testWidgets('이차함수 그래프 그림: 문제 그림 · 보기 그림 · 개념 그림이 오류 없이 그려진다', (tester) async {
    final figs = <ElemFigure>[];
    for (final u in course.units.where((u) => u.id == 'm3-quadfn' || u.id == 'm3-quadrel')) {
      for (final t in u.allTrees) {
        for (final st in t.stages) {
          for (final p in st.buildSet(Random(7)).take(8)) {
            if (p.figure is ElemPlaneFigure) figs.add(p.figure!);
            figs.addAll([...?p.choiceFigures]);
          }
        }
      }
    }
    expect(figs.whereType<ElemPlaneFigure>().where((f) => f.parabolas.isNotEmpty).length, greaterThan(20));
    for (final f in figs) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 420, height: 320, child: ElemFigureView(f))))));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('그래프 문제: 그림 단추 이름이 「그래프」이고, 누르면 그래프를 카드 가득 보여 준다', (tester) async {
    await setLandscape(tester);
    for (final (treeId, idx) in [('중3-이차함수-02', 1), ('중3-이차관계-01', 1)]) {
      final tree = course.units.expand((u) => u.allTrees).firstWhere((t) => t.id == treeId);
      var seed = 0;
      while (!elemIsGraph(tree.stages[idx].buildSet(Random(seed)).first.figure)) {
        seed++;
      }
      await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
        key: UniqueKey(),
        tree: tree,
        stageIndex: idx,
        random: Random(seed),
        store: store,
        enableSound: false,
        questionCount: 10,
      )));
      await tester.pump();
      final tab = find.byKey(const ValueKey('elem-problem-tab-figure'));
      expect(tab, findsOneWidget, reason: treeId);
      expect(find.descendant(of: tab, matching: find.text('그래프')), findsOneWidget, reason: treeId);
      expect(find.descendant(of: tab, matching: find.text('도형')), findsNothing, reason: treeId);
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-problem-ink-toggle')).hitTestable(), findsOneWidget, reason: treeId);
      expect(tester.takeException(), isNull, reason: treeId);
    }
  });

  testWidgets('그래프 다시 보기: 개념 Step 에서 그래프가 안 보이면 [그래프] 단추로 직전 그래프를 확대창에 띄운다', (tester) async {
    await setLandscape(tester);
    final t = course.units.expand((u) => u.trees).firstWhere((t) => t.id == '중3-이차함수-01');
    final plan = t.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().first;
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(key: UniqueKey(), title: t.title, screens: t.screens)));
    await tester.pumpAndSettle();
    final recall = find.byKey(const ValueKey('elem-concept-graph-recall'));
    Future<void> go(String title) async {
      await tester.tap(find.byKey(ValueKey('elem-step-chip-${plan.steps.indexWhere((s) => s.title.startsWith(title))}')));
      await tester.pumpAndSettle();
    }

    await go('이차함수의 뜻'); // 표 그림, 앞에 그래프 없음
    expect(recall, findsNothing);
    await go('y = x^{2}의 그래프'); // 그래프가 칠판에 보이는 중
    expect(recall, findsNothing);
    await go('왜 그런지'); // 그림 없는 첫 장면: 앞 Step 그래프를 다시 본다
    expect(recall, findsOneWidget);
    await tester.tap(recall);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-figure-zoom-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-figure-zoom-viewer')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-figure-zoom-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-figure-zoom-page')), findsNothing);
    expect(tester.takeException(), isNull);
    // 단추 줄이 넘치지 않는지: 모든 이차함수 · 심화 트리의 Step 을 돌며 오류(넘침) 없음.
    for (final u in course.units.where((u) => u.id == 'm3-quadfn' || u.id == 'm3-quadrel')) {
      for (final tr in u.trees) {
        final pl = tr.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().first;
        await tester.pumpWidget(elemTestApp(ElemConceptScreen(key: UniqueKey(), title: tr.title, screens: tr.screens)));
        await tester.pumpAndSettle();
        for (var i = 0; i < pl.steps.length; i++) {
          await tester.tap(find.byKey(ValueKey('elem-step-chip-$i')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '${tr.id} ${i + 1}');
        }
      }
    }
  });
  testWidgets('그림 보기 칸: 그래프 · 수직선 보기 그림이 920×414에서 칸 높이의 40%(112~200)로 크게 보이고 넘치지 않는다', (tester) async {
    await setLandscape(tester);
    final all = [for (final g in [8, 9]) ...ElemCourses.forGrade(g)!.units.expand((u) => u.allTrees)];
    for (final (treeId, idx) in [('중3-이차함수-03', 0), ('중3-이차함수-03', 1), ('중3-이차관계-01', 1), ('중2-부등식-02', 0)]) {
      final tree = all.firstWhere((t) => t.id == treeId);
      // 그림 보기 문항은 세트의 첫 문항이 아니므로, 앞 문항을 맞히며 그 문항까지 간다.
      final expected = tree.stages[idx].buildSet(Random(5));
      final k = expected.indexWhere((p) => p.choiceFigures != null);
      expect(k, inInclusiveRange(0, 9), reason: '$treeId 그림 보기 문항');
      await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
        key: UniqueKey(),
        tree: tree,
        stageIndex: idx,
        random: Random(5),
        store: store,
        enableSound: false,
        questionCount: 10,
        autoAdvance: const Duration(milliseconds: 10),
      )));
      await tester.pump();
      for (final p in expected.take(k)) {
        if (p.isChoice) {
          await tester.tap(find.byKey(ValueKey('elem-choice-${p.choices!.indexOf(p.answer)}')));
        } else {
          for (final ch in p.answer.replaceAll('{', '').replaceAll('}', '').replaceAll('−', '-').split('')) {
            await tester.tap(find.byKey(ValueKey('elem-key-${keyFor(ch)}')));
            await tester.pump();
          }
          await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 20));
        await tester.pumpAndSettle();
      }
      final n = expected[k].choiceFigures!.length;
      for (var i = 0; i < n; i++) {
        final cell = find.byKey(ValueKey('elem-choice-figure-$i'));
        expect(cell, findsOneWidget, reason: '$treeId 보기 $i');
        final r = tester.getRect(cell);
        expect(r.height, closeTo(414 * 0.4, 0.5), reason: '$treeId 보기 그림 높이');
        expect(r.width, greaterThan(150), reason: '$treeId 보기 그림 너비');
        expect(r.bottom, lessThanOrEqualTo(414), reason: '$treeId 화면 안');
      }
      // 그림 보기를 눌러 답해도(소리 끔: 한 번에 답) 넘치지 않는다.
      await tester.tap(find.byKey(const ValueKey('elem-choice-0')));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: treeId);
    }
  });

  testWidgets('2학기 도형 연습 화면: 삼각비 · 원의 성질 모든 단계의 첫 문제와 그림 보기가 920×414에서 넘치지 않는다', (tester) async {
    await setLandscape(tester);
    for (final u in course.units.where((u) => u.id == 'm3-trig' || u.id == 'm3-circle')) {
      for (final t in u.allTrees) {
        for (var k = 0; k < t.stages.length; k++) {
          await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
            key: UniqueKey(),
            tree: t,
            stageIndex: k,
            random: Random(3),
            store: store,
            enableSound: false,
            questionCount: 10,
          )));
          await tester.pump();
          expect(tester.takeException(), isNull, reason: '${t.id} ${t.stages[k].id}');
          final tab = find.byKey(const ValueKey('elem-problem-tab-figure'));
          if (tab.evaluate().isNotEmpty) {
            expect(find.descendant(of: tab, matching: find.text('도형')), findsOneWidget, reason: t.id);
            await tester.tap(tab);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '${t.stages[k].id} 그림 보기');
          }
        }
      }
    }
  });

  testWidgets('도형 다시 보기: 삼각비 · 원의 성질 개념 Step 에서 그림이 안 보이면 [도형] 단추로 직전 그림을 띄우고, 1학기 단원은 그대로', (tester) async {
    await setLandscape(tester);
    final recall = find.byKey(const ValueKey('elem-concept-graph-recall'));
    for (final (treeId, title) in [('중3-삼각비-01', '왜 그런지'), ('중3-원의성질-03', '왜 그런지'), ('중3-원의성질-02', '오개념')]) {
      final t = course.units.expand((u) => u.trees).firstWhere((t) => t.id == treeId);
      final plan = t.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().first;
      await tester.pumpWidget(elemTestApp(ElemConceptScreen(key: UniqueKey(), title: t.title, screens: t.screens)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('elem-step-chip-1'))); // Step 1: 그림이 칠판에 보이는 중
      await tester.pumpAndSettle();
      expect(recall, findsNothing, reason: '$treeId Step 1');
      await tester.tap(find.byKey(ValueKey('elem-step-chip-${plan.steps.indexWhere((s) => s.title.contains(title))}')));
      await tester.pumpAndSettle();
      expect(recall, findsOneWidget, reason: '$treeId $title 첫 장면(학생 말)');
      expect(find.descendant(of: recall, matching: find.text('도형')), findsOneWidget, reason: treeId);
      await tester.tap(recall);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-figure-zoom-page')), findsOneWidget, reason: treeId);
      expect(find.text('도형 다시 보기'), findsOneWidget, reason: treeId);
      await tester.tap(find.byKey(const ValueKey('elem-figure-zoom-close')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: treeId);
    }
    // 1학기(넓이 모형 · 수직선 그림이 있는 수 단원)에는 [도형] 단추를 띄우지 않는다.
    final t1 = course.units.expand((u) => u.trees).firstWhere((t) => t.id == '중3-제곱근-04');
    final p1 = t1.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().first;
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(key: UniqueKey(), title: t1.title, screens: t1.screens)));
    await tester.pumpAndSettle();
    for (var i = 0; i < p1.steps.length; i++) {
      await tester.tap(find.byKey(ValueKey('elem-step-chip-$i')));
      await tester.pumpAndSettle();
      expect(recall, findsNothing, reason: '중3-제곱근-04 ${i + 1}');
    }
  });

  testWidgets('트리 제목 수식: 이차함수-03 제목의 x^{2}가 위첨자로 그려지고 날것 ^{ 가 화면에 없다(연습 · 개념 · 단원 시트)', (tester) async {
    await setLandscape(tester);
    final raw = find.textContaining('^{', findRichText: true);
    final tree = course.units.expand((u) => u.allTrees).firstWhere((t) => t.id == '중3-이차함수-03');
    expect(tree.title, contains('^{2}'));
    await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
      key: UniqueKey(),
      tree: tree,
      stageIndex: 0,
      random: Random(1),
      store: store,
      enableSound: false,
      questionCount: 10,
    )));
    await tester.pump();
    expect(raw, findsNothing, reason: '연습 화면');
    expect(find.byType(ElemSuperscript), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(key: UniqueKey(), title: tree.title, screens: tree.screens)));
    await tester.pumpAndSettle();
    expect(raw, findsNothing, reason: '개념 화면');
    expect(find.byType(ElemSuperscript), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(elemTestApp(ElemCourseScreen(grade: 9, store: store, enableSound: false)));
    await tester.pump();
    await openElemUnitSheet(tester, 'm3-quadfn');
    final row = find.byKey(const ValueKey('elem-tree-중3-이차함수-03'));
    if (row.evaluate().isNotEmpty) {
      expect(find.descendant(of: row, matching: find.byType(ElemSuperscript)), findsWidgets, reason: '단원 시트 트리 이름');
    }
    expect(raw, findsNothing, reason: '단원 시트');
    expect(tester.takeException(), isNull);
  });

  testWidgets('2학기 통계 연습 화면: 모든 단계의 첫 문제와 그림 보기가 920×414에서 넘치지 않고, 그림 단추는 표이면 「자료」, 그래프이면 「그래프」', (tester) async {
    await setLandscape(tester);
    final seen = <String>{};
    for (final t in course.units.firstWhere((u) => u.id == 'm3-stat').allTrees) {
      for (var k = 0; k < t.stages.length; k++) {
        await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
          key: UniqueKey(),
          tree: t,
          stageIndex: k,
          random: Random(3),
          store: store,
          enableSound: false,
          questionCount: 10,
        )));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '${t.id} ${t.stages[k].id}');
        final tab = find.byKey(const ValueKey('elem-problem-tab-figure'));
        if (tab.evaluate().isNotEmpty) {
          final label = [for (final l in ['자료', '그래프', '도형']) if (find.descendant(of: tab, matching: find.text(l)).evaluate().isNotEmpty) l];
          expect(label, hasLength(1), reason: t.stages[k].id);
          expect(label.single, isNot('도형'), reason: t.stages[k].id);
          seen.add(label.single);
          await tester.tap(tab);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '${t.stages[k].id} 그림 보기');
        }
      }
    }
    // 표 문항: 중3-통계-01 계산 단계(시드 3)의 4번째 문제가 도수분포표 문항이다. 앞 세 문제(자연수 답)를 치고 넘어가 본다.
    final t1 = course.units.expand((u) => u.trees).firstWhere((t) => t.id == '중3-통계-01');
    final set1 = t1.stages[0].buildSet(Random(3), count: 10);
    final k1 = set1.indexWhere((p) => p.figure is ElemTableFigure);
    expect(k1, greaterThan(0));
    await tester.pumpWidget(elemTestApp(ElemPracticeScreen(
      key: UniqueKey(),
      tree: t1,
      stageIndex: 0,
      random: Random(3),
      store: store,
      enableSound: false,
      questionCount: 10,
      autoAdvance: const Duration(milliseconds: 10),
    )));
    await tester.pump();
    for (final p in set1.take(k1)) {
      expect(p.isChoice, isFalse);
      for (final ch in p.answer.split('')) {
        await tester.tap(find.byKey(ValueKey('elem-key-${keyFor(ch)}')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pumpAndSettle();
    }
    final tab1 = find.byKey(const ValueKey('elem-problem-tab-figure'));
    expect(find.descendant(of: tab1, matching: find.text('자료')), findsOneWidget, reason: '표 문항 단추');
    seen.add('자료');
    await tester.tap(tab1);
    await tester.pumpAndSettle();
    expect(find.byType(ElemFigureView), findsWidgets);
    expect(tester.takeException(), isNull);
    expect(seen, {'자료', '그래프'});
  });

  testWidgets('통계 다시 보기: 개념 Step 이 앞 Step 의 표 · 그래프를 이어 말하면 [자료] · [그래프] 단추로 직전 그림을 띄우고, 중1 통계는 그대로', (tester) async {
    await setLandscape(tester);
    final recall = find.byKey(const ValueKey('elem-concept-graph-recall'));
    final next = find.byKey(const ValueKey('elem-concept-next'));
    for (final (treeId, label) in [('중3-통계-02', '자료'), ('중3-통계-03', '그래프'), ('중3-통계-04', '그래프')]) {
      final t = course.units.expand((u) => u.trees).firstWhere((t) => t.id == treeId);
      final plan = t.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().first;
      await tester.pumpWidget(elemTestApp(ElemConceptScreen(key: UniqueKey(), title: t.title, screens: t.screens)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('elem-step-chip-1'))); // Step 1 첫 장면: 그림이 칠판에 보이는 중
      await tester.pumpAndSettle();
      expect(recall, findsNothing, reason: '$treeId Step 1 첫 장면');
      // 왜 그런지 Step 첫 장면(학생 말)은 앞 Step 의 그림을 이어 말하므로 단추가 나온다.
      await tester.tap(find.byKey(ValueKey('elem-step-chip-${plan.steps.indexWhere((s) => s.title.startsWith('왜 그런지'))}')));
      await tester.pumpAndSettle();
      expect(recall, findsOneWidget, reason: '$treeId 왜 그런지 첫 장면');
      expect(find.descendant(of: recall, matching: find.text(label)), findsOneWidget, reason: treeId);
      await tester.tap(recall);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-figure-zoom-page')), findsOneWidget, reason: treeId);
      expect(find.text('$label 다시 보기'), findsOneWidget, reason: treeId);
      await tester.tap(find.byKey(const ValueKey('elem-figure-zoom-close')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: treeId);
    }
    // 중3-통계-02 Step 2: 「앞의 표」를 말하는 두 장면 동안 [자료] 단추가 있고, Step 2 의 표가 칠판에 나오면 사라진다.
    final t2 = course.units.expand((u) => u.trees).firstWhere((t) => t.id == '중3-통계-02');
    final plan2 = t2.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().first;
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(key: UniqueKey(), title: t2.title, screens: t2.screens)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-step-chip-2')));
    await tester.pumpAndSettle();
    final seen = <bool>[recall.evaluate().isNotEmpty];
    for (var b = 1; b < plan2.steps[2].beats.length; b++) {
      await tester.tap(next);
      await tester.pumpAndSettle();
      seen.add(recall.evaluate().isNotEmpty);
    }
    expect(seen, [true, true, false]);
    expect(tester.takeException(), isNull);
    // 중1 통계(같은 표 · 히스토그램 그림)에는 단추를 띄우지 않는다.
    final m1 = ElemCourses.forGrade(7)!.units.expand((u) => u.trees).firstWhere((t) => t.id == '중1-통계-01');
    final p1 = m1.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().first;
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(key: UniqueKey(), title: m1.title, screens: m1.screens)));
    await tester.pumpAndSettle();
    for (var i = 0; i < p1.steps.length; i++) {
      await tester.tap(find.byKey(ValueKey('elem-step-chip-$i')));
      await tester.pumpAndSettle();
      expect(recall, findsNothing, reason: '중1-통계-01 ${i + 1}');
    }
  });

  testWidgets('원고 형식 choiceFigure · inputFigure: 개념 Step 이 대화 틀이 아니라 그림 문제 틀로 그려진다', (tester) async {
    await setLandscape(tester);
    const doc = '''# 시험
@unit m3-test
@tree 시험-01
@title 시험

## 인트로
질문: 시험?

## Step 1 그림 객관식
형식: choiceFigure
호롱: 그림을 보고 골라.
그림: geo:A=0:0,B=4:0,C=0:3,poly=ABC,right=CAB
물음: 빗변은?
보기: AB | BC | CA
정답: BC
힌트: 가장 긴 변이야.
풀이: BC야.

## Step 2 그림 주관식
형식: 그림 주관식
호롱: 그림을 보고 답해.
그림: geo:A=0:0,B=4:0,C=0:3,poly=ABC,right=CAB
물음: AB의 길이는?
정답: 4
힌트: 4칸이야.
풀이: 4야.
''';
    final plan = ElemConceptMarkdown.parseDocument(doc).single.plan as ElemLessonPlan;
    final screens = [ElemScreen(title: '시험', lines: const [], lessonPlan: plan)];
    await tester.pumpWidget(elemTestApp(ElemConceptScreen(key: UniqueKey(), title: '시험', screens: screens)));
    await tester.pumpAndSettle();
    for (final (i, key) in [(1, 'choiceFigure'), (2, 'inputFigure')]) {
      await tester.tap(find.byKey(ValueKey('elem-step-chip-$i')));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('elem-page-$key')), findsOneWidget, reason: key);
      expect(find.byKey(const ValueKey('elem-page-dialogue')), findsNothing, reason: key);
      expect(tester.takeException(), isNull, reason: key);
    }
  });
}

/// 그리기 호출만 세는 캔버스(포물선 그리기 검사용).
class _RecCanvas implements Canvas {
  final calls = <Symbol>[];
  int count(Symbol s) => calls.where((c) => c == s).length;
  @override
  dynamic noSuchMethod(Invocation i) {
    calls.add(i.memberName);
    return null;
  }
}
