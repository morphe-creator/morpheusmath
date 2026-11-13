import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_figure_view.dart';

ScienceDualPage _page({
  String title = '3. 밀도를 구하는 식',
  int count = 2,
  String asset0 = 'assets/science/img/none/no_file_1.png',
}) {
  return ScienceDualPage(
    title: title,
    points: '밀도는 질량을 부피로 나눈 값이다.',
    story: '이야기 본문이야.',
    figures: [
      for (var i = 0; i < count; i++)
        ScienceFigure(
          asset: i == 0 ? asset0 : 'assets/science/img/none/no_file_${i + 1}.png',
          placeholder: '눈금실린더 장면 ${i + 1}',
          caption: '캡션 ${i + 1}',
        ),
    ],
  );
}

Future<void> _pump(WidgetTester tester, ScienceDualPage page, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(home: Scaffold(body: ScienceDualPaneView(page: page))),
  );
  await tester.pump();
}

void main() {
  testWidgets('그림이 없는 쪽에는 그림 버튼이 없다', (tester) async {
    await _pump(tester, _page(count: 0), const Size(800, 400));
    expect(find.byType(ScienceFigureButtons), findsNothing);
    expect(find.text('그림1'), findsNothing);
    expect(find.textContaining('그림 자리'), findsNothing);
  });

  testWidgets('그림 버튼은 이야기 칸 제목 줄 오른쪽 끝에 그림 수만큼 나온다', (tester) async {
    await _pump(tester, _page(count: 3), const Size(800, 400));
    expect(find.text('그림1'), findsOneWidget);
    expect(find.text('그림2'), findsOneWidget);
    expect(find.text('그림3'), findsOneWidget);
    expect(find.text('그림4'), findsNothing);

    final title = tester.getRect(find.text('3. 밀도를 구하는 식'));
    final last = tester.getRect(find.text('그림3'));
    final story = tester.getRect(find.text('이야기 본문이야.'));
    final points = tester.getRect(find.text('밀도는 질량을 부피로 나눈 값이다.'));
    expect(last.left, greaterThan(title.right - 1));
    expect((last.center.dy - title.center.dy).abs(), lessThan(24));
    expect(last.right, greaterThan(story.left));
    expect(last.left, greaterThan(points.right));
    expect(last.right, lessThanOrEqualTo(800));
  });

  testWidgets('요점 칸에는 그림 자리 글이 없다', (tester) async {
    await _pump(tester, _page(count: 2), const Size(800, 400));
    expect(find.textContaining('[그림 자리'), findsNothing);
  });

  for (final w in [360.0, 320.0]) {
    testWidgets('좁은 폭 ${w.toInt()}dp에서도 오버플로 없이 그림 4개 버튼이 보인다', (tester) async {
      await _pump(
        tester,
        _page(title: '5. 뜨고 가라앉는 까닭을 같은 자리로 견주기', count: 4),
        Size(w, 560),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('그림4'), findsOneWidget);
      final r = tester.getRect(find.text('그림4'));
      expect(r.right, lessThanOrEqualTo(w));
    });
  }

  testWidgets('그림2를 누르면 이미지 파일이 없을 때 그림 자리 설명 카드가 뜬다', (tester) async {
    await _pump(tester, _page(count: 2), const Size(800, 600));
    await tester.tap(find.text('그림2'));
    await tester.pumpAndSettle();
    expect(find.text('그림2 / 2'), findsOneWidget);
    expect(find.text('[그림 자리: 눈금실린더 장면 2]'), findsOneWidget);
    expect(find.text('캡션 2'), findsOneWidget);
    await tester.tap(find.byTooltip('앞 그림'));
    await tester.pumpAndSettle();
    expect(find.text('그림1 / 2'), findsOneWidget);
    expect(find.text('[그림 자리: 눈금실린더 장면 1]'), findsOneWidget);
    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('이미지 에셋이 있으면 대체 카드 대신 그림을 보여 준다', (tester) async {
    await _pump(
      tester,
      _page(count: 1, asset0: 'assets/science/img/P-FL-01/02_1.webp'),
      const Size(800, 600),
    );
    await tester.tap(find.text('그림1'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
    expect(find.textContaining('[그림 자리'), findsNothing);
  });

  testWidgets('탭(참고 그림)이 있는 쪽에서도 그림 버튼이 제목 줄 끝에 나온다', (tester) async {
    final p = ScienceDualPage(
      title: '2. 부피를 재는 방법',
      points: '요점',
      story: '이야기 본문이야.',
      illustAsset: 'assets/image/history/paleolithic_handaxe.jpg',
      figures: const [
        ScienceFigure(asset: 'assets/science/img/none/x_1.png', placeholder: '설명 하나'),
        ScienceFigure(asset: 'assets/science/img/none/x_2.png', placeholder: '설명 둘'),
      ],
    );
    await _pump(tester, p, const Size(800, 400));
    expect(tester.takeException(), isNull);
    expect(find.text('그림1'), findsOneWidget);
    expect(find.text('그림2'), findsOneWidget);
    expect(find.byType(TabBar), findsOneWidget);
  });
}
