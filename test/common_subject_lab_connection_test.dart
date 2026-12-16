import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_classroom.dart';
import 'package:morpheusmath/features/social/presentation/social_dialogue_classroom_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_notes_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder k(String key) => find.byKey(ValueKey(key));

Future<void> open(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> realOpen(WidgetTester t, Finder button, Finder target) async {
  await t.runAsync(() async {
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pump(const Duration(milliseconds: 450));
    for (var i = 0; i < 120 && target.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await t.pump();
    }
  });
  expect(target, findsOneWidget);
  await t.pumpAndSettle();
}

Future<void> openHub(WidgetTester t, String subject) async {
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (_) async => null,
  );
  addTearDown(
    () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  await t.tap(find.text('중고등 ${subject}학습소'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 750));
  await t.pumpAndSettle();
  expect(find.byType(SubjectLabEntryScreen), findsOneWidget);
}

void main() {
  for (final term in [1, 2]) {
    testWidgets('과학 칠판 → 통합과학$term → 개념과 평가', (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = (await t.runAsync(SharedPreferences.getInstance))!;
      await t.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: ClassroomHubScreen.science()),
        ),
      );
      await t.pumpAndSettle();
      await openHub(t, '과학');
      final card = k('subject-lab-science-통합과학$term');
      final unit = term == 1 ? 'SCI1-01' : 'SCI2-01';
      final concept = k(
        term == 1 ? 'science1-map-$unit-concept' : 'science-txt-$unit',
      );
      await realOpen(t, card, concept);
      final classroom = find.byType(ScienceTxtClassroom);
      expect(t.widget<ScienceTxtClassroom>(classroom).grade, term);
      await open(t, concept);
      expect(k('elem-concept-next'), findsOneWidget);
      Navigator.of(t.element(k('elem-concept-next'))).pop();
      await t.pumpAndSettle();
      if (term == 1) {
        await realOpen(
          t,
          k('science1-map-$unit-practice1'),
          k('assessment-question'),
        );
      } else {
        await open(t, k('science-assessment-$unit'));
        await realOpen(t, find.text('자료해석'), k('assessment-question'));
        expect(k('assessment-material'), findsOneWidget);
      }
      expect(t.takeException(), isNull);
    });

    testWidgets('사회 칠판 → 통합사회$term → 해당 학기 개념과 OX', (t) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = (await t.runAsync(SharedPreferences.getInstance))!;
      await t.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const ClassroomHubScreen.social(),
          ),
          GoRoute(
            path: AppRoutes.socialIntegratedNew,
            builder: (_, state) => SocialDialogueClassroomScreen(
              term: int.tryParse(state.uri.queryParameters['term'] ?? ''),
            ),
            routes: [
              GoRoute(
                path: 'lesson',
                builder: (_, state) => SocialIntegratedNotesScreen(
                  unitId: state.uri.queryParameters['unit'] ?? '',
                  openDialogue: true,
                  openOx: state.uri.queryParameters['mode'] == 'ox',
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await t.pumpAndSettle();
      await openHub(t, '사회');
      expect(find.byType(SubjectLabEntryScreen), findsOneWidget);
      await open(t, k('subject-lab-social-통합사회$term'));
      expect(find.text('통합사회$term 학습소'), findsOneWidget);
      expect(find.text('통합사회${3 - term}'), findsNothing);
      expect(find.textContaining('호롱이와 개념을 익혀요'), findsNothing);
      final unit = 'INT$term-01';
      await open(t, k('social-dialogue-unit-$unit'));
      expect(find.byType(SocialConceptDialogueScreen), findsOneWidget);
      await open(t, find.byIcon(Icons.arrow_back).first);
      expect(find.text('통합사회$term 학습소'), findsOneWidget);
      await open(t, k('social-dialogue-ox-$unit'));
      expect(find.text('몇 문항 풀어볼까요?'), findsOneWidget);
      await realOpen(
        t,
        k('social-ox-size-10'),
        find.byKey(const ValueKey('assessment-progress-label')),
      );
      expect(t.takeException(), isNull);
    });
  }
}
