
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_dialogue_classroom_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_notes_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

/// 통합사회 트리에서 맨 앞 단원(단원 원 · 「개념 대화」 단계)을 누르면
/// 그 단원의 대화 수업이 열려야 한다. 뒤 단원의 내용이 열리면 안 된다.
void main() {
  const expected = {1: '통합적 관점', 2: '인권의 의미와 특징'};
  for (final term in [1, 2]) {
    for (final node in ['social-dialogue-unit', 'social-dialogue-concept']) {
      testWidgets('통합사회$term 첫 노드 $node 는 1단원을 연다', (t) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = (await t.runAsync(SharedPreferences.getInstance))!;
        t.view.physicalSize = const Size(1280, 800);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final router = GoRouter(
          initialLocation: '${AppRoutes.socialIntegratedNew}?term=$term',
          routes: [
            GoRoute(
              path: AppRoutes.socialIntegratedNew,
              builder: (_, s) => SocialDialogueClassroomScreen(
                term: int.tryParse(s.uri.queryParameters['term'] ?? ''),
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
        await settle(t);
        final unit = 'INT$term-01';
        await t.tap(find.byKey(ValueKey('$node-$unit')));
        await settle(t);
        final notes = find.byType(SocialIntegratedNotesScreen);
        expect(notes, findsOneWidget);
        expect(t.widget<SocialIntegratedNotesScreen>(notes).unitId, unit);
        final dialogue = find.byType(SocialConceptDialogueScreen);
        expect(dialogue, findsOneWidget);
        expect(
          t.widget<SocialConceptDialogueScreen>(dialogue).title,
          '${expected[term]} · 대화로 익히기',
        );
        expect(find.byType(Dialog), findsNothing);
        expect(t.takeException(), isNull);
      });
    }
  }
}

