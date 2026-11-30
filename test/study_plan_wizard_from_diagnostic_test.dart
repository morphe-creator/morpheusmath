import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/data/study_plan_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_gate_screen.dart';
import 'package:morpheusmath/features/study_plan/presentation/study_plan_wizard_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('진단 결과에서 연 마법사는 계획 만들기 후 홈으로 이동한다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 900);
    await tester.binding.setSurfaceSize(const Size(400, 900));

    final now = DateTime(2026, 11, 13, 21, 0);
    final router = GoRouter(
      initialLocation: '/from-diagnostic',
      routes: [
        GoRoute(
          path: '/from-diagnostic',
          builder: (_, _) => StudyPlanWizardScreen(
            prefillGradeBand: GradeBand.middle,
            prefillUnitIds: const ['u1'],
            prefillStatuses: {
              'math|u1': StudyUnitStatus(
                subjectId: 'math',
                unitId: 'u1',
                strength: UnitStrength.weak,
                updatedAt: now,
                source: 'math_diagnostic',
              ),
            },
            skipDiagnostic: true,
          ),
        ),
        GoRoute(
          path: '/study-plan',
          builder: (_, _) => const StudyPlanGateScreen(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('학습 계획 만들기'), findsOneWidget);
    expect(find.text('계획 만들기'), findsOneWidget);
    expect(StudyPlanRepository(prefs).load(), isNull);

    await tester.ensureVisible(find.text('계획 만들기'));
    await tester.tap(find.text('계획 만들기'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('학습 계획 만들기'), findsNothing);
    expect(find.text('계획 만들기'), findsNothing);
    expect(find.text('학습 계획'), findsOneWidget);
    expect(find.text('다시 설정'), findsOneWidget);
    expect(StudyPlanRepository(prefs).load(), isNotNull);
    expect(StudyPlanRepository(prefs).load()!.selectedUnitIds, ['u1']);
    expect(tester.takeException(), isNull);
  });
}
