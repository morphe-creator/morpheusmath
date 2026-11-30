import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<GoRouter> pumpTree(
    WidgetTester tester,
    StagedReadingTrack track,
  ) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.nonfictionTreeOwned: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final stage = track == StagedReadingTrack.elementary ? 1 : 6;
    final router = GoRouter(
      initialLocation: '/tree',
      routes: [
        GoRoute(
          path: '/tree',
          builder: (_, _) => StagedReadingUnitListScreen(
            fieldId: 'philosophy',
            stage: stage,
            track: track,
          ),
        ),
        GoRoute(
          path: AppRoutes.classroomKorean,
          builder: (_, _) => const Scaffold(
            body: Center(
              child: Text(
                '국어 교실',
                key: ValueKey('korean-classroom-test-target'),
              ),
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  for (final track in StagedReadingTrack.values) {
    testWidgets('${track.labelKo} 앱바 뒤로가기는 국어 교실로 바로 간다', (tester) async {
      final router = await pumpTree(tester, track);
      addTearDown(router.dispose);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('korean-classroom-test-target')),
        findsOneWidget,
      );
    });

    testWidgets('${track.labelKo} 시스템 뒤로가기도 국어 교실로 바로 간다', (tester) async {
      final router = await pumpTree(tester, track);
      addTearDown(router.dispose);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('korean-classroom-test-target')),
        findsOneWidget,
      );
    });
  }
}
