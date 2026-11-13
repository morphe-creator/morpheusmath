import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_notes_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpUnit(WidgetTester tester, String unitId, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: '/notes',
      routes: [
        GoRoute(
          path: '/notes',
          builder: (_, _) => SocialIntegratedNotesScreen(unitId: unitId),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();
  }

  final controls = find.byKey(const ValueKey('social-notes-font-controls'));
  final up = find.byKey(const ValueKey('social-notes-font-up'));
  final down = find.byKey(const ValueKey('social-notes-font-down'));

  void expectTopRight(WidgetTester tester, Size size) {
    expect(controls, findsOneWidget);
    final rect = tester.getRect(controls);
    expect(rect.right, lessThanOrEqualTo(size.width));
    expect(rect.right, greaterThan(size.width - 80));
    expect(rect.top, lessThan(80));
    expect(rect.left, greaterThan(size.width / 2));
  }

  testWidgets('통합사회 요점·설명 화면은 글자 버튼이 위 오른쪽에 있다', (tester) async {
    const size = Size(1100, 800);
    await pumpUnit(tester, 'INT1-01', size);
    expectTopRight(tester, size);

    final prev = find.byKey(const ValueKey('social-notes-prev'));
    expect(
      tester.getTopLeft(prev).dy,
      greaterThan(tester.getBottomLeft(controls).dy - 1),
    );
  });

  testWidgets('글자 버튼을 누르면 요점·설명 글자가 커지고 줄어든다', (tester) async {
    await pumpUnit(tester, 'INT1-01', const Size(1100, 800));
    final text = find.textContaining('우리 반에서 지각하는 학생');
    final before = tester.widget<Text>(text).style!.fontSize!;

    await tester.tap(up);
    await tester.pump();
    final bigger = tester.widget<Text>(text).style!.fontSize!;
    expect(bigger, greaterThan(before));

    await tester.tap(down);
    await tester.pump();
    await tester.tap(down);
    await tester.pump();
    final smaller = tester.widget<Text>(text).style!.fontSize!;
    expect(smaller, lessThan(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets('요점이 없는 단원도 위 오른쪽 글자 버튼으로 본문이 커진다', (tester) async {
    const size = Size(400, 800);
    await pumpUnit(tester, 'INT2-13', size);
    expectTopRight(tester, size);

    final text = find.textContaining('1953년 정전협정으로');
    final before = tester.getSize(text).height;
    await tester.tap(up);
    await tester.pump();
    expect(tester.getSize(text).height, greaterThan(before));
    await tester.tap(down);
    await tester.pump();
    expect(tester.getSize(text).height, before);
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(320, 568), Size(360, 640)]) {
    for (final unitId in const ['INT1-01', 'INT2-13']) {
      testWidgets('${size.width.toInt()}폭 $unitId 글자를 최대로 키워도 넘치지 않는다', (
        tester,
      ) async {
        await pumpUnit(tester, unitId, size);
        expectTopRight(tester, size);

        for (var i = 0; i < 10; i++) {
          final button = tester.widget<IconButton>(up);
          if (button.onPressed == null) break;
          await tester.tap(up);
          await tester.pump();
        }
        expect(tester.widget<IconButton>(up).onPressed, isNull);
        expect(tester.takeException(), isNull);
        expectTopRight(tester, size);

        if (unitId == 'INT1-01') {
          final points = tester.getRect(
            find.byKey(const ValueKey('social-notes-points')),
          );
          final story = tester.getRect(
            find.byKey(const ValueKey('social-notes-story')),
          );
          expect(story.left, greaterThan(points.right - 1));
        }
      });
    }
  }
}
