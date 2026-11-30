import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_notes_screen.dart';

double _storyOffset(WidgetTester tester) {
  return tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byKey(const ValueKey('social-notes-story')),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position
      .pixels;
}

double _pointsOffset(WidgetTester tester) {
  return tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byKey(const ValueKey('social-notes-points')),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position
      .pixels;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpUnit(
    WidgetTester tester,
    String unitId, {
    Size size = const Size(1100, 800),
  }) async {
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

  testWidgets('통합사회1 1단원은 주제마다 핵심과 설명을 좌우로 보여 준다', (tester) async {
    await pumpUnit(tester, 'INT1-01');

    expect(find.text('요점'), findsOneWidget);
    expect(find.text('설명'), findsOneWidget);
    expect(find.text('1단원 · 개념 정리'), findsOneWidget);
    expect(
      find.textContaining('통합적 관점 · 한 가지 모습만 보면 놓치는 것은 무엇일까?'),
      findsOneWidget,
    );
    expect(find.text('INTRO. “한 가지 이유라고 바로 말해도 될까?”'), findsOneWidget);
    expect(find.text('1 / 11'), findsOneWidget);
    expect(find.text('개념문제'), findsNothing);
    expect(find.text('PART 2. 시간적 관점 — “언제부터, 어떻게 달라졌을까?”'), findsNothing);

    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1200);
    await tester.pumpAndSettle();

    expect(find.text('한눈에 보기'), findsNWidgets(2));
    expect(find.textContaining('과거부터 현재까지 무엇이 어떻게 변했는지'), findsOneWidget);

    for (var i = 0; i < 9; i++) {
      await tester.tap(find.byKey(const ValueKey('social-notes-next')));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('마무리'), findsOneWidget);
    expect(find.text('한 줄 정리'), findsOneWidget);
    expect(find.text('판단 순서'), findsOneWidget);
    expect(find.text('시험 함정'), findsOneWidget);
    expect(find.byKey(const ValueKey('social-notes-concept')), findsOneWidget);
    expect(find.text('11 / 11'), findsOneWidget);
  });

  testWidgets('장을 넘기면 요점과 설명은 맨 위에서 다시 시작한다', (tester) async {
    await pumpUnit(tester, 'INT1-01', size: const Size(1100, 420));

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('social-notes-next')));
      await tester.pumpAndSettle();
    }

    final story = find.byKey(const ValueKey('social-notes-story'));
    await tester.drag(story, const Offset(0, -320));
    await tester.pumpAndSettle();
    expect(_storyOffset(tester), greaterThan(20));

    await tester.tap(find.byKey(const ValueKey('social-notes-next')));
    await tester.pumpAndSettle();

    expect(_storyOffset(tester), 0);
    expect(_pointsOffset(tester), 0);
  });

  testWidgets('화면 위 오른쪽의 글자 버튼이 요점과 설명을 키운다', (tester) async {
    await pumpUnit(tester, 'INT1-01');

    final up = find.byKey(const ValueKey('social-notes-font-up'));
    expect(up, findsOneWidget);
    expect(tester.getTopRight(up).dx, greaterThan(1100 - 120));
    expect(tester.getTopLeft(up).dy, lessThan(80));

    final before = tester
        .widget<Text>(find.textContaining('우리 반에서 지각하는 학생'))
        .style!
        .fontSize;
    await tester.tap(up);
    await tester.pump();
    final after = tester
        .widget<Text>(find.textContaining('우리 반에서 지각하는 학생'))
        .style!
        .fontSize;
    expect(after, greaterThan(before!));

    await tester.tap(find.byKey(const ValueKey('social-notes-font-down')));
    await tester.pump();
    final restored = tester
        .widget<Text>(find.textContaining('우리 반에서 지각하는 학생'))
        .style!
        .fontSize;
    expect(restored, before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('좁은 화면에서도 1단원 핵심과 설명이 함께 보인다', (tester) async {
    await pumpUnit(tester, 'INT1-01', size: const Size(400, 800));

    expect(find.text('요점'), findsOneWidget);
    expect(find.text('설명'), findsOneWidget);
    expect(find.text('이전'), findsOneWidget);
    final points = tester.getRect(
      find.byKey(const ValueKey('social-notes-points')),
    );
    final story = tester.getRect(
      find.byKey(const ValueKey('social-notes-story')),
    );
    expect(story.left, greaterThan(points.right - 1));
    expect(story.top, lessThan(points.bottom));
    expect(points.top, lessThan(story.bottom));
    expect(tester.takeException(), isNull);
  });


  testWidgets('통합사회1 2단원부터 6단원은 요점과 설명을 보여 준다', (tester) async {
    const pages = <String, String>{
      'INT1-02': '1 / 8',
      'INT1-03': '1 / 7',
      'INT1-04': '1 / 8',
      'INT1-05': '1 / 7',
      'INT1-06': '1 / 7',
    };
    for (final entry in pages.entries) {
      await pumpUnit(tester, entry.key);
      expect(find.text('요점'), findsOneWidget, reason: entry.key);
      expect(find.text('설명'), findsOneWidget, reason: entry.key);
      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
      expect(find.byKey(const ValueKey('social-notes-next')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await pumpUnit(tester, 'INT1-02');
    expect(find.text('한눈에 보기'), findsOneWidget);

    await pumpUnit(tester, 'INT1-04');
    expect(find.text('한눈에 보기'), findsNothing);
    expect(find.textContaining('우산을 챙기고'), findsOneWidget);

    await pumpUnit(tester, 'INT1-05');
    expect(find.textContaining('오래된 나무가 있다고'), findsOneWidget);

    await pumpUnit(tester, 'INT1-06');
    expect(find.textContaining('공장 굴뚝에서만'), findsOneWidget);
    expect(find.text('한눈에 보기'), findsNothing);
  });

  testWidgets('통합사회1 7단원부터 12단원도 요점과 설명을 보여 준다', (tester) async {
    const pages = <String, String>{
      'INT1-07': '1 / 7',
      'INT1-08': '1 / 10',
      'INT1-09': '1 / 8',
      'INT1-10': '1 / 8',
      'INT1-11': '1 / 8',
      'INT1-12': '1 / 8',
    };
    for (final entry in pages.entries) {
      await pumpUnit(tester, entry.key);
      expect(find.text('요점'), findsOneWidget, reason: entry.key);
      expect(find.text('설명'), findsOneWidget, reason: entry.key);
      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
      expect(find.byKey(const ValueKey('social-notes-next')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await pumpUnit(tester, 'INT1-07');
    expect(find.text('한눈에 보기'), findsNothing);
    expect(find.textContaining('급식 시간을 떠올려'), findsOneWidget);

    await pumpUnit(tester, 'INT1-08');
    expect(find.text('한눈에 보기'), findsOneWidget);
    expect(find.textContaining('손으로 음식을 먹는'), findsOneWidget);

    await pumpUnit(tester, 'INT1-10');
    expect(find.textContaining('대규모 산업 단지'), findsOneWidget);

    await pumpUnit(tester, 'INT1-12');
    expect(find.textContaining('학교 앞 정류장'), findsOneWidget);
    expect(find.text('한눈에 보기'), findsNothing);
  });

  testWidgets('통합사회2 1단원부터 4단원은 요점과 설명을 보여 준다', (tester) async {
    const pages = <String, String>{
      'INT2-01': '1 / 9',
      'INT2-02': '1 / 9',
      'INT2-03': '1 / 10',
      'INT2-04': '1 / 11',
    };
    for (final entry in pages.entries) {
      await pumpUnit(tester, entry.key);
      expect(find.text('요점'), findsOneWidget, reason: entry.key);
      expect(find.text('설명'), findsOneWidget, reason: entry.key);
      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
      expect(find.text('한눈에 보기'), findsOneWidget, reason: entry.key);
      expect(find.byKey(const ValueKey('social-notes-next')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await pumpUnit(tester, 'INT2-01');
    expect(find.textContaining('존중받아야 할 정도가'), findsOneWidget);

    await pumpUnit(tester, 'INT2-02');
    expect(find.textContaining('왕의 자의적인 권력'), findsOneWidget);

    await pumpUnit(tester, 'INT2-03');
    expect(find.textContaining('정부를 비판하는 글'), findsOneWidget);

    await pumpUnit(tester, 'INT2-04');
    expect(find.textContaining('외울 목록이 아닙니다'), findsOneWidget);
  });

  testWidgets('통합사회2 5단원부터 8단원은 요점과 설명을 보여 준다', (tester) async {
    const pages = <String, String>{
      'INT2-05': '1 / 9',
      'INT2-06': '1 / 14',
      'INT2-07': '1 / 19',
      'INT2-08': '1 / 19',
    };
    for (final entry in pages.entries) {
      await pumpUnit(tester, entry.key);
      expect(find.text('요점'), findsOneWidget, reason: entry.key);
      expect(find.text('설명'), findsOneWidget, reason: entry.key);
      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
      expect(find.text('한눈에 보기'), findsOneWidget, reason: entry.key);
      expect(find.byKey(const ValueKey('social-notes-next')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await pumpUnit(tester, 'INT2-05');
    expect(find.textContaining('대규모 행사 안전을 위해'), findsOneWidget);

    await pumpUnit(tester, 'INT2-06');
    expect(find.textContaining('억울하다고 느끼는 것에서'), findsOneWidget);

    await pumpUnit(tester, 'INT2-07');
    expect(find.textContaining('같은 양의 학습 지원금'), findsOneWidget);

    await pumpUnit(tester, 'INT2-08');
    expect(find.textContaining('표값은 0원'), findsOneWidget);
  });

  testWidgets('통합사회2 9단원부터 16단원은 요점과 설명을 보여 준다', (tester) async {
    const pages = <String, String>{
      'INT2-09': '1 / 14',
      'INT2-10': '1 / 14',
      'INT2-11': '1 / 12',
      'INT2-12': '1 / 17',
      'INT2-13': '1 / 13',
      'INT2-14': '1 / 13',
      'INT2-15': '1 / 19',
      'INT2-16': '1 / 20',
    };
    for (final entry in pages.entries) {
      await pumpUnit(tester, entry.key);
      expect(find.text('요점'), findsOneWidget, reason: entry.key);
      expect(find.text('설명'), findsOneWidget, reason: entry.key);
      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
      expect(find.text('한눈에 보기'), findsOneWidget, reason: entry.key);
      expect(find.byKey(const ValueKey('social-notes-next')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await pumpUnit(tester, 'INT2-09');
    expect(find.textContaining('한 달 뒤 학원비로'), findsOneWidget);

    await pumpUnit(tester, 'INT2-10');
    expect(find.textContaining('밥도 짓고'), findsOneWidget);

    await pumpUnit(tester, 'INT2-11');
    expect(find.textContaining('도시의 거리 풍경이 비슷해지기도'), findsOneWidget);

    await pumpUnit(tester, 'INT2-12');
    expect(find.textContaining('보복의 두려움'), findsOneWidget);

    await pumpUnit(tester, 'INT2-13');
    expect(find.textContaining('달력으로 보면 큰 전투가'), findsOneWidget);

    await pumpUnit(tester, 'INT2-14');
    expect(find.textContaining('우리가 입는 옷, 먹는 초콜릿'), findsOneWidget);

    await pumpUnit(tester, 'INT2-15');
    expect(find.textContaining('소아과와 학원'), findsOneWidget);

    await pumpUnit(tester, 'INT2-16');
    expect(find.textContaining('새로운 광산이 발견되거나'), findsOneWidget);
  });
}
