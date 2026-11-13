import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';

void main() {
  testWidgets('요점과 이야기가 좌우로 놓인다', (tester) async {
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ScienceDualPaneView(
            page: ScienceDualPage(
              title: '1. 시대를 가르는 칼',
              points: '선사: 글자가 없는 때',
              story: '글자가 없으면 유물로 읽습니다.',
            ),
          ),
        ),
      ),
    );

    final points = find.text('요점');
    final story = find.text('이야기');
    expect(points, findsOneWidget);
    expect(story, findsOneWidget);

    final pointsBox = tester.getRect(points);
    final storyBox = tester.getRect(story);
    expect(pointsBox.left, lessThan(storyBox.left));
    expect((pointsBox.center.dy - storyBox.center.dy).abs(), lessThan(40));
  });

  testWidgets('참고 그림은 오른쪽 탭이다', (tester) async {
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ScienceDualPaneView(
            page: ScienceDualPage(
              title: '2. 구석기 · 뗀석기',
              points: '뗀석기',
              story: '돌을 때려 조각을 떼면 뗀석기입니다.',
              illustAsset: 'assets/image/history/paleolithic_handaxe.jpg',
            ),
          ),
        ),
      ),
    );

    expect(find.text('이야기'), findsWidgets);
    expect(find.text('그림'), findsOneWidget);
    expect(find.byType(TabBar), findsOneWidget);

    final pointsBox = tester.getRect(find.text('요점'));
    final tabBox = tester.getRect(find.byType(TabBar));
    expect(pointsBox.left, lessThan(tabBox.left));
  });

  testWidgets('용어정리는 오른쪽 탭이다', (tester) async {
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ScienceDualPaneView(
            page: ScienceDualPage(
              title: '1. 변동의 네 갈래',
              points: '교체: 바뀜',
              story: '은설이 손가락 네 개를 편다.',
              glossary: '교체: 소리가 바뀝니다.\n  예: 꽃[꼳]',
            ),
          ),
        ),
      ),
    );

    expect(find.text('이야기'), findsWidgets);
    expect(find.text('용어정리'), findsWidgets);
    expect(find.byType(TabBar), findsOneWidget);
    expect(find.textContaining('손가락 네 개'), findsOneWidget);
    expect(find.textContaining('소리가 바뀝니다'), findsNothing);

    await tester.tap(find.text('용어정리').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('소리가 바뀝니다'), findsOneWidget);
  });
}
