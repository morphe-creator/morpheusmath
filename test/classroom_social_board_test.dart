import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpRoom(
    WidgetTester tester,
    Widget room, {
    Size size = const Size(1280, 720),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(child: MaterialApp(home: room)));
    await tester.pump();
  }

  testWidgets('사회학습실 칠판은 고등 통합사회이고 공사 안내가 없다', (tester) async {
    await pumpRoom(tester, const ClassroomHubScreen.social());

    expect(find.text('고등 통합사회'), findsOneWidget);
    expect(find.text('사회학습소'), findsNothing);
    expect(find.text('공사를 아직 진행하고 있습니다.'), findsNothing);
  });

  testWidgets('과학실 공사 안내는 그대로 있다', (tester) async {
    await pumpRoom(tester, const ClassroomHubScreen.science());

    expect(find.text('공사를 아직 진행하고 있습니다.'), findsOneWidget);
    expect(find.text('과학학습소'), findsOneWidget);
  });

  testWidgets('자동학습추천은 기능이 있는 교실의 팻말 바로 아래에 놓인다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: 'm1',
    });

    for (final entry in <(Widget, String)>[
      (const ClassroomHubScreen.math(), 'math'),
      (const ClassroomHubScreen.history(), 'history'),
      (const ClassroomHubScreen.social(), 'social'),
    ]) {
      await pumpRoom(tester, entry.$1);

      final plate = find.byKey(ValueKey('classroom-nameplate-${entry.$2}'));
      final recommendation = find.byKey(
        ValueKey('classroom-auto-recommendation-${entry.$2}'),
      );
      expect(plate, findsOneWidget);
      expect(recommendation, findsOneWidget);
      expect(find.text('자동학습추천'), findsOneWidget);

      final plateRect = tester.getRect(plate);
      final recommendationRect = tester.getRect(recommendation);
      expect(recommendationRect.top, greaterThanOrEqualTo(plateRect.bottom));
      expect(
        (recommendationRect.left - plateRect.left).abs(),
        lessThan(plateRect.width * 0.1),
      );
    }
  });

  testWidgets('추천 기능이 없는 교실에는 빈 장식 카드를 만들지 않는다', (tester) async {
    for (final room in <Widget>[
      const ClassroomHubScreen.english(),
      const ClassroomHubScreen.science(),
      const ClassroomHubScreen.korean(),
    ]) {
      await pumpRoom(tester, room);
      expect(find.text('자동학습추천'), findsNothing);
    }
  });

  testWidgets('작은 가로 화면에서도 추천 카드가 화면 안에 들어온다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: 'm1',
    });

    for (final entry in <(Widget, String)>[
      (const ClassroomHubScreen.math(), 'math'),
      (const ClassroomHubScreen.history(), 'history'),
      (const ClassroomHubScreen.social(), 'social'),
    ]) {
      await pumpRoom(
        tester,
        entry.$1,
        size: const Size(800, 480),
      );
      final cardRect = tester.getRect(
        find.byKey(ValueKey('classroom-auto-recommendation-${entry.$2}')),
      );
      expect(cardRect.left, greaterThanOrEqualTo(0));
      expect(cardRect.top, greaterThanOrEqualTo(0));
      expect(cardRect.right, lessThanOrEqualTo(800));
      expect(cardRect.bottom, lessThanOrEqualTo(480));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('수학교실 칠판에서 수학 놀이와 고등학습소는 없고 실전학습소는 준비중이다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: 'm1',
    });
    await pumpRoom(tester, const ClassroomHubScreen.math());

    expect(find.text('연산학습소'), findsOneWidget);
    expect(find.text('그래프 연구소'), findsOneWidget);
    expect(find.text('AI 오답노트'), findsOneWidget);
    expect(find.text('실전학습소'), findsOneWidget);
    expect(find.text('준비중'), findsOneWidget);
    expect(find.text('수학 놀이'), findsNothing);
    expect(find.text('수학고등학습소'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  void allowPlatformCalls(WidgetTester tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
  }

  testWidgets('일반 계정은 준비중인 실전학습소에 들어가지 못한다', (tester) async {
    allowPlatformCalls(tester);
    SharedPreferences.setMockInitialValues({
      StorageKeys.learnerSchoolGrade: 'm1',
    });
    await pumpRoom(tester, const ClassroomHubScreen.math());

    await tester.tap(find.text('실전학습소'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    expect(find.text('준비중입니다!'), findsOneWidget);
    expect(find.textContaining('개발자 계정에서만'), findsOneWidget);
  });

  testWidgets('개발자 계정은 준비중인 실전학습소로 들어간다', (tester) async {
    allowPlatformCalls(tester);
    SharedPreferences.setMockInitialValues({
      StorageKeys.googleUserEmail: AdminConfig.googleEmail,
      StorageKeys.learnerSchoolGrade: 'm1',
    });
    final router = GoRouter(
      initialLocation: AppRoutes.classroomMath,
      routes: [
        GoRoute(
          path: AppRoutes.classroomMath,
          builder: (_, _) => const ClassroomHubScreen.math(),
        ),
        GoRoute(
          path: AppRoutes.mathPracticalExam,
          builder: (_, _) => const Scaffold(body: Text('실전 입장')),
        ),
      ],
    );
    addTearDown(router.dispose);
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pump();

    await tester.tap(find.text('실전학습소'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    expect(find.text('실전 입장'), findsOneWidget);
  });
}
