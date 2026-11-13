import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/intro/data/player_stats_provider.dart';
import 'package:morpheusmath/features/intro/widgets/player_info_panel.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/profile/widgets/lobby_profile_badge.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('로비 프로필은 저장된 캐릭터와 액자를 쓰고 학습기록 창은 한 화면에 담긴다', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      StorageKeys.profileCharacterId: 'ordinary_boy',
      StorageKeys.profileBackgroundId: 'hallway_sun',
      StorageKeys.profileFrameId: 'draft_23',
      // 예전 배지는 이 합성 PNG가 있으면 저장된 그림을 그대로 그렸다.
      StorageKeys.profileComposedPath:
          'C:/Users/janghwi/StudioProjects/morpheusmath/assets/image/profile/characters/ordinary_boy.webp',
    });
    final prefs = await SharedPreferences.getInstance();

    final math = PlayerAreaStats({});
    math.add(GradeBand.elementary, MathGrade.s);
    final word = PlayerAreaStats({});
    word.add(GradeBand.middle, MathGrade.a);
    final stats = PlayerStats(
      math: math,
      word: word,
      recent: [
        RecentPlayRecord(
          subject: '수학',
          title: '소수의 덧셈',
          score: 92,
          grade: MathGrade.s,
          playedAt: DateTime.now(),
        ),
        RecentPlayRecord(
          subject: '영단어',
          title: '학교 생활',
          score: 80,
          grade: MathGrade.a,
          playedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const LobbyProfileBadge(width: 72),
                Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showPlayerInfoPopup(
                      context,
                      stats: AsyncData(stats),
                      onCustomize: () {},
                    ),
                    child: const Text('열기'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(_composers(tester).single.characterPath, contains('ordinary_boy'));
    expect(
      _composers(tester).single.framePath,
      contains('frame_from_draft_23'),
    );
    expect(
      tester
          .widgetList<Image>(find.byType(Image))
          .every((image) => image.image is! FileImage),
      isTrue,
    );

    await tester.tap(find.text('열기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('내 학습 기록'), findsOneWidget);
    expect(find.text('최근 학습').hitTestable(), findsOneWidget);
    expect(find.text('과목별 성취').hitTestable(), findsOneWidget);
    expect(find.text('소수의 덧셈').hitTestable(), findsOneWidget);
    expect(find.text('S 1').hitTestable(), findsOneWidget);
    expect(find.text('캐릭터·액자 바꾸기').hitTestable(), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('next-subject')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('selected-subject-label')).hitTestable(),
      findsOneWidget,
    );

    final card = tester.getSize(find.byKey(const ValueKey('player-info-card')));
    expect(card.width, greaterThan(560));
    final scroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey('player-info-card')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scroll.position.maxScrollExtent, 0);
    expect(tester.takeException(), isNull);

    await prefs.setString(StorageKeys.profileCharacterId, 'idol_girl');
    await prefs.setString(StorageKeys.profileFrameId, 'classic_gold');
    final context = tester.element(find.byType(LobbyProfileBadge));
    ProviderScope.containerOf(context).invalidate(profileRepositoryProvider);
    await tester.pump();

    final updated = _composers(tester);
    expect(updated, hasLength(2));
    expect(
      updated.map((composer) => composer.characterPath),
      everyElement(contains('idol_girl')),
    );
    expect(
      updated.map((composer) => composer.framePath),
      everyElement(contains('frame_classic_gold')),
    );
    expect(tester.takeException(), isNull);
  });
}

List<ProfileComposer> _composers(WidgetTester tester) {
  return tester
      .widgetList<ProfileComposer>(find.byType(ProfileComposer))
      .toList();
}
