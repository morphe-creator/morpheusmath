import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_curriculum.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/korean_grammar/presentation/korean_grammar_training_screen.dart';
import 'package:morpheusmath/features/main/presentation/children_learning_annex_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('문법 노드 제목은 종류와 교과 자리를 붙인다', () {
    final consonant = KoreanGrammarForest.byId('KG-PH-02-T')!;
    expect(koreanGrammarNodeCaption(consonant), '개념.자음의 체계[중1~3학년]');
    expect(
      koreanGrammarNodeCaption(KoreanGrammarForest.byId('KG-PH-02-P')!),
      '연습.자음의 체계[중1~3학년]',
    );
    expect(
      koreanGrammarNodeCaption(KoreanGrammarForest.byId('KG-WD-04-T')!),
      '개념.합성어의 갈래와 직접구성[고2~3학년]',
    );
    expect(
      koreanGrammarNodeCaption(KoreanGrammarForest.byId('KG-ST-04-T')!),
      '개념.종결 · 높임 · 시제[고1학년]',
    );
    for (final level in KoreanGrammarForest.allLevels) {
      expect(
        koreanGrammarNodeCaption(level),
        matches(RegExp(r'^(개념|연습|심화)\..+\[[^\[\]]+\]$')),
      );
    }
    expect(
      KoreanElementaryGrammar.topicsFor(KoreanElementaryGradeBand.grade1to2),
      isNotEmpty,
    );
    final spell = KoreanElementaryGrammar.topicsFor(
      KoreanElementaryGradeBand.grade3to4,
    ).first;
    expect(koreanElementaryNodeCaption(spell), '개념.맞춤법과 띄어쓰기 기초[초3~4학년]');
  });

  testWidgets('문법 맵은 종이 배경에 제목을 보이고 초등 1~2학년은 숨긴다', (tester) async {
    SharedPreferences.setMockInitialValues({
      'lesson_best_stars_v1': '{"koreanGrammar|u1|concept":2}',
    });
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: AppRoutes.koreanGrammar,
      routes: [
        GoRoute(
          path: AppRoutes.koreanGrammar,
          builder: (_, _) => const KoreanGrammarTrainingScreen(),
        ),
        GoRoute(
          path: AppRoutes.koreanGrammarTopic,
          builder: (_, _) => const SizedBox(),
        ),
        GoRoute(path: AppRoutes.shop, builder: (_, _) => const SizedBox()),
        GoRoute(
          path: AppRoutes.classroomKorean,
          builder: (_, _) => const SizedBox(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      const Color(0xFFF6F1E7),
    );
    expect(find.text('개념.자음의 체계[중1~3학년]'), findsOneWidget);
    expect(find.text('연습.자음의 체계[중1~3학년]'), findsOneWidget);
    expect(find.text('초등 1~2학년군'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('learningPassChip_korean_grammar_mid')));
    await tester.pumpAndSettle();
    final pass = tester.widget<Dialog>(find.byKey(const ValueKey('learningPassSheet')));
    expect(pass.backgroundColor, const Color(0xFFFFFBF4));
    expect(find.byKey(const ValueKey('learningPassDistributionNotice')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lpClose')));
    await tester.pumpAndSettle();

    final concept = find.byKey(const ValueKey('grammar-node-KG-PH-02-T'));
    expect(
      find.descendant(of: concept, matching: find.byIcon(Icons.star_rounded)),
      findsNWidgets(2),
    );
    expect(
      find.descendant(
        of: concept,
        matching: find.byIcon(Icons.star_border_rounded),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('grammar-grade-KG-PH-02-T')),
      findsOneWidget,
    );

    await tester.tap(concept);
    await tester.pumpAndSettle();
    expect(
      find.text('2022 개정 [9국04-01] 중학교 1~3학년군. 학기는 교과서마다 다릅니다.'),
      findsOneWidget,
    );
    expect(find.text('개념 시작'), findsOneWidget);
    final startButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey('grammar-dialog-start')),
    );
    expect(
      startButton.style?.backgroundColor?.resolve({}),
      const Color(0xFF80CBC4),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('grammar-dialog-start'))).dy,
      tester.getTopLeft(find.byKey(const ValueKey('grammar-dialog-close'))).dy,
    );
    await tester.tap(find.text('닫기'));
    await tester.pumpAndSettle();

    expect(find.text('학년별'), findsNothing);
    expect(find.text('주제별'), findsNothing);
    expect(find.text('개념.맞춤법과 띄어쓰기 기초[초3~4학년]'), findsNothing);
  });

  testWidgets('별관에는 3~4학년 국어를 두지 않는다', (tester) async {
    SharedPreferences.setMockInitialValues({StorageKeys.googleUserEmail: AdminConfig.googleEmail});
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ChildrenLearningAnnexScreen()),
      ),
    );
    await tester.pump();

    await tester.pumpAndSettle();
    expect(find.text('공사중이에요'), findsNothing);
    expect(find.text('한글 길'), findsOneWidget);
    expect(find.text('숫자 길'), findsOneWidget);
    // 3·4학년 어휘(이야기 낱말 놀이) 카드는 별관 허브에서 제거되었다.
    expect(find.text('이야기 낱말 놀이'), findsNothing);
    expect(find.text('3·4학년 국어 길'), findsNothing);
    expect(find.text('3~4학년 국어'), findsNothing);
    expect(find.byKey(const Key('annex-elementary-band')), findsNothing);
  });
}
