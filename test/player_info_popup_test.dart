import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/intro/data/player_stats_provider.dart';
import 'package:morpheusmath/features/intro/widgets/player_info_panel.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/profile/widgets/lobby_profile_badge.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('로비 프로필은 저장된 캐릭터와 액자를 쓰고 학습기록 창은 새 분석 3탭을 보여 준다', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      StorageKeys.profileCharacterId: 'ordinary_boy',
      StorageKeys.profileBackgroundId: 'hallway_sun',
      StorageKeys.profileFrameId: 'draft_23',
      StorageKeys.learnerSchoolGrade: LearnerGradeChoice.h1.id,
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
    expect(find.text('캐릭터·액자 바꾸기').hitTestable(), findsOneWidget);
    expect(find.byTooltip('닫기'), findsOneWidget);

    // 새 분석 3탭
    expect(find.byKey(const ValueKey('player-info-tabs')), findsOneWidget);
    expect(find.text('성적·도형').hitTestable(), findsOneWidget);
    expect(find.text('진단·습관').hitTestable(), findsOneWidget);
    expect(find.text('최근 학습').hitTestable(), findsOneWidget);
    expect(find.text('과목별 성취'), findsNothing);

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // 성적·도형: 6과목 육각형 레이더 + 요약 + 기존 S·A 참고
    expect(
      find.byKey(const ValueKey('learning-status-radar-paint')),
      findsOneWidget,
    );
    expect(find.text('6과목 육각형 학습 도형'), findsOneWidget);
    expect(find.text('진도율'), findsWidgets);
    expect(find.text('평균 정답률'), findsWidgets);
    expect(find.text('종합 완성도'), findsWidgets);
    expect(find.text('S등급 1개'), findsOneWidget);
    for (final id in ['math', 'science', 'social', 'english', 'korean', 'informatics']) {
      expect(find.byKey(ValueKey('player-info-subject-$id')), findsOneWidget);
    }

    // 진단·습관
    await tester.tap(find.byKey(const ValueKey('player-info-tab-1')));
    await tester.pump();
    expect(find.text('과목별 세부 진단 척도'), findsOneWidget);
    expect(find.text('측정 전'), findsWidgets);
    expect(find.text('최근 7일 집중 학습시간'), findsOneWidget);
    expect(find.text('선호 과목 (최근 30일 집중 시간)'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('player-info-axis-subject-science')),
    );
    await tester.pump();
    expect(find.text('과학 진단'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 최근 학습: 날짜별 묶음(기존 최근 기록도 함께)
    await tester.tap(find.byKey(const ValueKey('player-info-tab-2')));
    await tester.pump();
    expect(find.text('소수의 덧셈'), findsOneWidget);
    expect(find.text('학교 생활'), findsOneWidget);
    expect(find.textContaining('오늘 ('), findsOneWidget);
    expect(find.textContaining('어제 ('), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('player-info-tab-0')));
    await tester.pump();

    final card = tester.getSize(find.byKey(const ValueKey('player-info-card')));
    expect(card.width, greaterThan(560));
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

  testWidgets('좁은 세로 화면에서도 내 학습 기록 3탭이 오버플로 없이 그려진다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final stats = PlayerStats(
      math: PlayerAreaStats({}),
      word: PlayerAreaStats({}),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showPlayerInfoPopup(
                  context,
                  stats: AsyncData(stats),
                  onCustomize: () {},
                ),
                child: const Text('열기'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('내 학습 기록'), findsOneWidget);
    for (final i in [1, 2, 0]) {
      await tester.tap(find.byKey(ValueKey('player-info-tab-$i')));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    expect(
      find.text('아직 학습 기록이 없어요. 첫 문제를 시작해 보세요!'),
      findsNothing,
    );
  });
}

List<ProfileComposer> _composers(WidgetTester tester) {
  return tester
      .widgetList<ProfileComposer>(find.byType(ProfileComposer))
      .toList();
}
