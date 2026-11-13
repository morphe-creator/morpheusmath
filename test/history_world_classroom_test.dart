import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/history/data/history_world_classroom.dart';
import 'package:morpheusmath/features/history/presentation/history_training_screen.dart';
import 'package:morpheusmath/features/history/presentation/history_world_classroom_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_training_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

GoRouter _router({String location = '/history-training'}) {
  return GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/history-training',
        builder: (context, state) => const HistoryTrainingScreen(),
        routes: [
          GoRoute(
            path: 'world-class',
            builder: (context, state) => const HistoryWorldClassroomScreen(),
          ),
          GoRoute(
            path: 'world',
            builder: (context, state) =>
                const SocialIntegratedTrainingScreen(world: true),
          ),
        ],
      ),
    ],
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required GoRouter router,
  Size size = const Size(1280, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(router.dispose);
  final prefs = await _prefs();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  test('세계사 교실 과정 목록은 중등이 열려 있고 고등은 준비 중이다', () {
    expect(historyWorldClassroomCourses, hasLength(2));
    expect(historyWorldClassroomCourses.first.id, 'middle');
    expect(historyWorldClassroomCourses.first.titleKo, historyWorldLabelKo);
    expect(historyWorldClassroomCourses.first.isAvailable, isTrue);
    expect(
      historyWorldClassroomCourses.first.route,
      '/history-training/world',
    );
    final high = historyWorldClassroomCourses.firstWhere((c) => c.id == 'high');
    expect(high.titleKo, '고등 세계사');
    expect(high.isAvailable, isFalse);
    expect(high.route, isNull);
    expect(high.comingSoonLabel, '준비 중');
  });

  testWidgets('역사학습소에서 세계사 교실로 들어가 중등 세계사 지도로 이어진다', (tester) async {
    await _pump(tester, router: _router());

    expect(find.byType(HistoryTrainingScreen), findsOneWidget);
    expect(find.byType(HistoryWorldClassroomScreen), findsNothing);

    final chip = find.byKey(const ValueKey('history-world-classroom-chip'));
    expect(chip, findsOneWidget);
    expect(find.text('세계사 교실'), findsOneWidget);
    // 예전처럼 학습소 칩에서 중등 세계사 지도로 바로 가지 않는다.
    expect(find.text(historyWorldMapSubtitle), findsNothing);

    await tester.tap(chip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(HistoryWorldClassroomScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(HistoryWorldClassroomScreen),
        matching: find.text(historyWorldClassroomTitleKo),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('history-world-classroom-course-middle')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('history-world-classroom-course-high')),
      findsOneWidget,
    );
    expect(find.text(historyWorldLabelKo), findsOneWidget);
    expect(find.text('고등 세계사'), findsOneWidget);
    expect(find.text('준비 중'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('history-world-classroom-course-middle')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SocialIntegratedTrainingScreen), findsOneWidget);
    expect(find.text(historyWorldMapSubtitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('고등 세계사 칸은 눌러도 지도로 들어가지 않는다', (tester) async {
    await _pump(
      tester,
      router: _router(location: '/history-training/world-class'),
    );

    expect(find.byType(HistoryWorldClassroomScreen), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('history-world-classroom-course-high')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(HistoryWorldClassroomScreen), findsOneWidget);
    expect(find.byType(SocialIntegratedTrainingScreen), findsNothing);
    expect(find.text(historyWorldMapSubtitle), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('기존 중등 세계사 경로는 교실을 거치지 않고도 지도를 연다', (tester) async {
    await _pump(tester, router: _router(location: '/history-training/world'));

    expect(find.byType(HistoryWorldClassroomScreen), findsNothing);
    expect(find.byType(SocialIntegratedTrainingScreen), findsOneWidget);
    expect(find.text(historyWorldMapSubtitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
