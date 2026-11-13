import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/science_concept_checks.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_concept_book.dart';

SciencePredictItem _item(String id) => SciencePredictItem(
      id: id,
      question: '$id 질문이야.',
      choices: ['$id 정답 보기', '$id 오답 보기 하나', '$id 오답 보기 둘', '$id 오답 보기 셋'],
      correctIndex: 0,
      why: '$id 해설 본문이야.',
    );

const _mustSolve = '문제를 풀어야 다음으로 진행이 가능해요.';

const _pages = [
  ScienceDualPage(
    title: '첫째 쪽',
    points: '첫째 요점',
    story: '첫째 이야기야.',
    checkIds: ['c1', 'c2'],
  ),
  ScienceDualPage(title: '둘째 쪽', points: '둘째 요점', story: '둘째 이야기야.'),
  ScienceDualPage(
    title: '셋째 쪽',
    points: '셋째 요점',
    story: '셋째 이야기야.',
    checkIds: ['c3'],
  ),
];

SciencePredictItem? _resolve(String id) =>
    {'c1', 'c2', 'c3'}.contains(id) ? _item(id) : null;

class _Run {
  final results = <bool>[];
  final quizResults = <bool>[];
  var finished = false;
  var index = 0;
}

Future<_Run> _pump(
  WidgetTester tester, {
  List<ScienceDualPage> pages = _pages,
  SciencePredictItem? Function(String)? resolver = _resolve,
  Size size = const Size(780, 360),
  int startIndex = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final run = _Run()..index = startIndex;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => ScienceConceptBook(
            pages: pages,
            pageIndex: run.index,
            onPageChanged: (i) => setState(() => run.index = i),
            onFinished: () => run.finished = true,
            onQuizResult: run.quizResults.add,
            checkResolver: resolver,
            onCheckResult: run.results.add,
            random: Random(3),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return run;
}

Finder _choice(int n) => find.byWidgetPredicate(
      (w) => w is Text && (w.data ?? '').startsWith('$n. '),
    );

Finder _choiceWith(String text) => find.byWidgetPredicate(
      (w) => w is Text && (w.data ?? '').contains(text),
    );

void main() {
  testWidgets('문제가 없는 쪽(또는 resolver 없음)은 바로 다음 쪽으로 간다', (tester) async {
    final run = await _pump(tester, resolver: null);
    expect(find.text('다음'), findsOneWidget);
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    expect(run.index, 1);
    expect(find.textContaining('개념 문제'), findsNothing);
  });

  testWidgets('이야기 다음에 「문제 풀기」가 나오고, 푼 뒤에 다음 쪽으로 간다', (tester) async {
    final run = await _pump(tester);
    expect(find.text('문제 풀기'), findsOneWidget);
    expect(find.text('다음'), findsNothing);

    await tester.tap(find.text('문제 풀기'));
    await tester.pumpAndSettle();
    expect(run.index, 0, reason: '문제 단계에서는 쪽이 바뀌지 않는다');
    expect(find.text('개념 문제 1/2'), findsOneWidget);
    expect(find.textContaining('c1 질문이야.'), findsOneWidget);
    expect(find.text('확인'), findsOneWidget);

    // 보기를 고르기 전에는 확인을 눌러도 넘어가지 않고 안내 팝업이 뜬다.
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text(_mustSolve), findsOneWidget);
    await tester.tap(find.text('알겠어요'));
    await tester.pumpAndSettle();
    expect(find.text(_mustSolve), findsNothing);
    expect(find.text('개념 문제 1/2'), findsOneWidget);
    expect(run.results, isEmpty);

    await tester.tap(_choiceWith('c1 정답 보기'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(run.results, [true]);
    expect(find.textContaining('c1 해설 본문이야.'), findsOneWidget);
    expect(find.text('다음 문제'), findsOneWidget);

    await tester.tap(find.text('다음 문제'));
    await tester.pumpAndSettle();
    expect(find.text('개념 문제 2/2'), findsOneWidget);
    expect(find.textContaining('c2 질문이야.'), findsOneWidget);

    await tester.tap(_choiceWith('c2 정답 보기'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text('다음'), findsOneWidget);
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(run.index, 1);
    expect(find.textContaining('개념 문제'), findsNothing);
    expect(run.results, [true, true]);
    expect(run.quizResults, isEmpty, reason: '개념 문제는 암기 퀴즈 기록에 섞이지 않는다');
  });

  testWidgets('틀려도 막지 않는다: 해설을 보여 주고 그대로 진행한다', (tester) async {
    final run = await _pump(tester);
    await tester.tap(find.text('문제 풀기'));
    await tester.pumpAndSettle();
    await tester.tap(_choiceWith('c1 오답 보기 하나'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(run.results, [false]);
    expect(find.textContaining('c1 해설 본문이야.'), findsOneWidget);
    await tester.tap(find.text('다음 문제'));
    await tester.pumpAndSettle();
    await tester.tap(_choice(1));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    expect(run.index, 1);
    expect(run.results.length, 2);
  });

  testWidgets('「건너뛰기」는 없다', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('문제 풀기'));
    await tester.pumpAndSettle();
    expect(find.text('건너뛰기'), findsNothing);
  });

  testWidgets('풀고 나면 이전으로 갔다 와도 다시 묻지 않는다', (tester) async {
    final run = await _pump(tester);
    await tester.tap(find.text('문제 풀기'));
    await tester.pumpAndSettle();
    for (final id in ['c1', 'c2']) {
      await tester.tap(_choiceWith('$id 오답 보기 하나'));
      await tester.pump();
      await tester.tap(find.text('확인'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(id == 'c1' ? '다음 문제' : '다음'));
      await tester.pumpAndSettle();
    }
    expect(run.index, 1);
    expect(run.results, [false, false], reason: '오답이어도 확인만 하면 진행');
    await tester.tap(find.text('이전'));
    await tester.pumpAndSettle();
    expect(run.index, 0);
    expect(find.text('다음'), findsOneWidget);
  });

  testWidgets('문제를 풀기 전에 옆으로 넘기면 막고 팝업을 띄운다', (tester) async {
    final run = await _pump(tester);
    await tester.drag(find.byType(PageView), const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(find.text(_mustSolve), findsOneWidget);
    await tester.tap(find.text('알겠어요'));
    await tester.pumpAndSettle();
    expect(run.index, 0);
    expect(find.text('첫째 이야기야.'), findsOneWidget);
  });

  testWidgets('문제가 없는 쪽에서는 옆으로 넘겨도 팝업이 없다', (tester) async {
    final run = await _pump(tester, startIndex: 1);
    await tester.drag(find.byType(PageView), const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(find.text(_mustSolve), findsNothing);
    expect(run.index, 2);
  });

  testWidgets('문제를 푼 쪽은 옆으로 넘길 수 있다', (tester) async {
    final run = await _pump(tester, pages: [_pages.last, _pages[1]]);
    await tester.tap(find.text('문제 풀기'));
    await tester.pumpAndSettle();
    await tester.tap(_choiceWith('c3 오답 보기 하나'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    expect(run.index, 1);
    await tester.drag(find.byType(PageView), const Offset(700, 0));
    await tester.pumpAndSettle();
    expect(run.index, 0);
    await tester.drag(find.byType(PageView), const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(find.text(_mustSolve), findsNothing);
    expect(run.index, 1);
  });

  testWidgets('문제 화면에서 「이전」은 같은 쪽 이야기로 돌아간다', (tester) async {
    final run = await _pump(tester);
    await tester.tap(find.text('문제 풀기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('이전'));
    await tester.pumpAndSettle();
    expect(run.index, 0);
    expect(find.textContaining('개념 문제'), findsNothing);
    expect(find.text('문제 풀기'), findsOneWidget);
    expect(find.text('첫째 이야기야.'), findsOneWidget);
  });

  testWidgets('마지막 쪽의 문제를 푼 뒤에 끝낼 수 있다', (tester) async {
    final run = await _pump(
      tester,
      pages: [_pages.last],
    );
    expect(find.text('학습완료'), findsNothing, reason: '문제 전에는 끝내기 버튼이 없다');
    await tester.tap(find.text('문제 풀기'));
    await tester.pumpAndSettle();
    await tester.tap(_choiceWith('c3 정답 보기'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text('학습완료'), findsOneWidget);
    await tester.tap(find.text('학습완료'));
    await tester.pumpAndSettle();
    expect(run.finished, isTrue);
  });

  for (final size in const [Size(360, 560), Size(780, 360), Size(320, 560)]) {
    testWidgets('문제 화면이 ${size.width.toInt()}×${size.height.toInt()}dp에서 오버플로 없다',
        (tester) async {
      await _pump(tester, size: size);
      await tester.tap(find.text('문제 풀기'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(_choice(2));
      await tester.pump();
      await tester.tap(find.text('확인'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('다음 문제'), findsOneWidget);
    });
  }

  group('밀도 단원 시범 데이터', () {
    final pages = PhysicsCurriculumPages.forTopic('P-FL-01');
    final practice = {
      for (final i in PhysicsCurriculumPractice.forTopic('P-FL-01')) i.id: i,
    };

    test('1~7쪽에 개념 문제 1~2개가 이어지고 요약 쪽에는 없다', () {
      expect(pages.length, 8);
      final seen = <String>{};
      var total = 0;
      for (var i = 0; i < 7; i++) {
        final ids = pages[i].checkIds;
        expect(ids.length, inInclusiveRange(1, 2), reason: pages[i].title);
        for (final id in ids) {
          expect(id.startsWith('P-FL-01-K-'), isTrue, reason: id);
          expect(ScienceConceptChecks.isCheckId(id), isTrue, reason: '개념 문제에 없는 id $id');
          expect(practice.containsKey(id), isFalse, reason: '연습 문항과 id가 겹침 $id');
          expect(seen.add(id), isTrue, reason: '쪽 사이 중복 $id');
          total++;
        }
      }
      expect(pages[7].checkIds, isEmpty);
      expect(total, 13);
    });

    test('시범이 아닌 단원(압력)은 문제를 잇지 않는다', () {
      for (final p in PhysicsCurriculumPages.forTopic('P-FL-02')) {
        expect(p.checkIds, isEmpty, reason: p.title);
      }
    });

    for (final size in const [Size(780, 360), Size(360, 560)]) {
      testWidgets('밀도 8쪽을 끝까지 넘겨도(문제 13개) 오버플로 없고 암기 기록은 그대로다',
          (tester) async {
        final run = await _pump(
          tester,
          pages: pages,
          resolver: ScienceConceptChecks.itemFor,
          size: size,
        );
        for (var i = 0; i < 7; i++) {
          await tester.tap(find.text('문제 풀기'));
          await tester.pumpAndSettle();
          final n = pages[i].checkIds.length;
          for (var k = 0; k < n; k++) {
            expect(find.text('개념 문제 ${k + 1}/$n'), findsOneWidget);
            await tester.tap(_choice(1));
            await tester.pump();
            await tester.tap(find.text('확인'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '쪽${i + 1} 문제${k + 1}');
            await tester.tap(find.text(k < n - 1 ? '다음 문제' : '다음'));
            await tester.pumpAndSettle();
          }
          expect(run.index, i + 1);
        }
        expect(run.results.length, 13);
        expect(run.quizResults, isEmpty);
        expect(find.text('문제 풀기'), findsNothing, reason: '요약 쪽에는 문제가 없다');
      });
    }
  });

  group('부력 단원 시범 데이터', () {
    final pages = PhysicsCurriculumPages.forTopic('P-FL-03');
    final practice = {
      for (final i in PhysicsCurriculumPractice.forTopic('P-FL-03')) i.id: i,
    };

    test('1~6쪽에 개념 문제 1~3개가 이어지고 요약 쪽에는 없다', () {
      expect(pages.length, 7);
      final seen = <String>{};
      var total = 0;
      for (var i = 0; i < 6; i++) {
        final ids = pages[i].checkIds;
        expect(ids.length, inInclusiveRange(1, 3), reason: pages[i].title);
        for (final id in ids) {
          expect(id.startsWith('P-FL-03-K-'), isTrue, reason: id);
          expect(ScienceConceptChecks.isCheckId(id), isTrue, reason: '개념 문제에 없는 id $id');
          expect(practice.containsKey(id), isFalse, reason: '연습 문항과 id가 겹침 $id');
          expect(seen.add(id), isTrue, reason: '쪽 사이 중복 $id');
          total++;
        }
      }
      expect(pages[6].checkIds, isEmpty);
      expect(total, 13);
    });

    for (final size in const [Size(780, 360), Size(360, 560)]) {
      testWidgets('부력 7쪽을 끝까지 넘겨도(문제 13개) 오버플로 없고 암기 기록은 그대로다',
          (tester) async {
        final run = await _pump(
          tester,
          pages: pages,
          resolver: ScienceConceptChecks.itemFor,
          size: size,
        );
        for (var i = 0; i < 6; i++) {
          await tester.tap(find.text('문제 풀기'));
          await tester.pumpAndSettle();
          final n = pages[i].checkIds.length;
          for (var k = 0; k < n; k++) {
            expect(find.text('개념 문제 ${k + 1}/$n'), findsOneWidget);
            await tester.tap(_choice(1));
            await tester.pump();
            await tester.tap(find.text('확인'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '쪽${i + 1} 문제${k + 1}');
            await tester.tap(find.text(k < n - 1 ? '다음 문제' : '다음'));
            await tester.pumpAndSettle();
          }
          expect(run.index, i + 1);
        }
        expect(run.results.length, 13);
        expect(run.quizResults, isEmpty);
        expect(find.text('문제 풀기'), findsNothing, reason: '요약 쪽에는 문제가 없다');
      });
    }
  });
}
