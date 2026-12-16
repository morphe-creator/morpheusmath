import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/horong_story_scene_unlocks.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1_script.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_scene_gate.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_story_episode1_screen.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const story = horongStoryEpisode1StoryId;
  final segments = horongStorySceneSegments(buildHorongStoryEpisode1Beats());

  String wallet(int balance) => jsonEncode({'balance': balance});

  Future<ProviderContainer> containerWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    return c;
  }

  group('배경 전환 장면 나누기', () {
    test('연속 같은 배경은 한 장면, 바뀔 때마다 새 장면', () {
      final s = horongStorySegmentsFromSceneIds(
        ['a', 'a', 'b', 'b', 'b', 'a', 'c'],
      );
      expect(s.map((e) => e.sceneId).toList(), ['a', 'b', 'a', 'c']);
      expect(s.map((e) => e.startBeat).toList(), [0, 2, 5, 6]);
      expect(s.map((e) => e.endBeat).toList(), [2, 5, 6, 7]);
      expect(s.first.isFree, isTrue);
      expect(s[1].isFree, isFalse);
      expect(horongStorySegmentIndexOfBeat(s, 4), 1);
      expect(horongStorySegmentIndexOfBeat(s, 5), 2);
      expect(horongStorySegmentsFromSceneIds(const []), isEmpty);
    });

    test('1화는 배경 그림 9개 = 9장면으로 나뉘고 묶음이 빠짐없이 이어진다', () {
      final beats = buildHorongStoryEpisode1Beats();
      expect(segments, hasLength(9));
      expect(
        segments.map((e) => e.sceneId).toList(),
        horongStoryEpisode1Scenes.map((e) => e.id).toList(),
      );
      expect(segments.first.startBeat, 0);
      expect(segments.last.endBeat, beats.length);
      for (var i = 1; i < segments.length; i++) {
        expect(segments[i].startBeat, segments[i - 1].endBeat);
        expect(segments[i].sceneId, isNot(segments[i - 1].sceneId));
      }
    });

    test('열린 장면까지만 이어 볼 수 있다', () {
      expect(
        horongStoryLastReachableBeat(segments, (_) => false),
        segments[0].endBeat - 1,
      );
      expect(
        horongStoryLastReachableBeat(segments, (i) => i <= 2),
        segments[2].endBeat - 1,
      );
      expect(
        horongStoryLastReachableBeat(segments, (_) => true),
        segments.last.endBeat - 1,
      );
    });
  });

  group('구슬로 장면 열기', () {
    test('첫 장면은 무료, 나머지는 처음엔 잠겨 있다', () async {
      final c = await containerWith({});
      final u = c.read(horongStorySceneUnlockControllerProvider);
      expect(u.isOpen(story, 0), isTrue);
      for (var i = 1; i < segments.length; i++) {
        expect(u.isOpen(story, i), isFalse);
      }
    });

    test('구슬이 없으면 열리지 않고 지갑도 그대로다', () async {
      final c = await containerWith({});
      final result = await c
          .read(horongStorySceneUnlockControllerProvider.notifier)
          .unlockWithOrb(story, 1);
      expect(result, HorongStorySceneUnlockResult.notEnoughOrbs);
      expect(c.read(horongStorySceneUnlockControllerProvider).isOpen(story, 1),
          isFalse);
      expect(c.read(horongOrbControllerProvider).balance, 0);
      expect(c.read(horongOrbControllerProvider).totalSpent, 0);
    });

    test('구슬 1개를 쓰고 열리며, 다시 열 때는 구슬이 들지 않는다', () async {
      final c = await containerWith({StorageKeys.horongOrbWallet: wallet(3)});
      final notifier =
          c.read(horongStorySceneUnlockControllerProvider.notifier);
      expect(
        await notifier.unlockWithOrb(story, 1),
        HorongStorySceneUnlockResult.unlocked,
      );
      expect(c.read(horongOrbControllerProvider).balance,
          3 - HorongOrbCosts.storyScene);
      final spent = c.read(horongOrbControllerProvider).history.first;
      expect(spent.delta, -1);
      expect(spent.reason, horongStorySceneSpendReason);
      expect(spent.contentId, 'horong_ep1::1');

      expect(
        await notifier.unlockWithOrb(story, 1),
        HorongStorySceneUnlockResult.alreadyOpen,
      );
      expect(
        await notifier.unlockWithOrb(story, 0),
        HorongStorySceneUnlockResult.alreadyOpen,
      );
      expect(c.read(horongOrbControllerProvider).balance, 2);
    });

    test('연 장면은 앱을 다시 켜도 남아 있다', () async {
      final c = await containerWith({StorageKeys.horongOrbWallet: wallet(1)});
      await c
          .read(horongStorySceneUnlockControllerProvider.notifier)
          .unlockWithOrb(story, 1);
      final prefs = c.read(sharedPreferencesProvider);
      final raw = prefs.getString(StorageKeys.horongStorySceneUnlocks);
      expect(raw, contains('horong_ep1::1'));

      final again = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(again.dispose);
      final u = again.read(horongStorySceneUnlockControllerProvider);
      expect(u.isOpen(story, 1), isTrue);
      expect(u.isOpen(story, 2), isFalse);
      expect(again.read(horongOrbControllerProvider).balance, 0);
    });
  });

  group('예전 읽기 기록 호환', () {
    test('읽던 위치까지의 장면은 구슬 없이 열려 있다', () async {
      final c = await containerWith({
        StorageKeys.horongStoryEpisode1Beat: segments[3].startBeat + 1,
      });
      final u = c.read(horongStorySceneUnlockControllerProvider);
      for (var i = 0; i <= 3; i++) {
        expect(u.isOpen(story, i), isTrue, reason: '장면 $i');
      }
      expect(u.isOpen(story, 4), isFalse);
      expect(u.legacyMigrated, isTrue);
      expect(c.read(horongOrbControllerProvider).totalSpent, 0);
    });

    test('끝까지 본 학생은 모든 장면이 열려 있다', () async {
      final c = await containerWith({
        StorageKeys.memoryArchiveProgressV1: jsonEncode({
          'horong_ep1': {'opened': true, 'completed': true},
        }),
      });
      final u = c.read(horongStorySceneUnlockControllerProvider);
      expect(u.openCount(story, segments.length), segments.length);
    });

    test('옮기기는 한 번만 한다', () async {
      final c = await containerWith({
        StorageKeys.horongStorySceneUnlocks:
            jsonEncode({'ids': <String>[], 'legacy': true}),
        StorageKeys.horongStoryEpisode1Beat: segments[5].startBeat,
      });
      final u = c.read(horongStorySceneUnlockControllerProvider);
      expect(u.isOpen(story, 1), isFalse);
    });
  });

  group('읽기 화면', () {
    Future<void> pumpAtEndOfOpening(
      WidgetTester tester, {
      required int balance,
    }) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      horongStoryInstantTyping = true;
      addTearDown(() => horongStoryInstantTyping = false);
      SharedPreferences.setMockInitialValues({
        StorageKeys.entranceExam: '{"storyEpisode1Unlocked":true}',
        StorageKeys.horongStoryEpisode1Beat: segments[0].endBeat - 1,
        StorageKeys.horongOrbWallet: wallet(balance),
      });
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: EntranceStoryEpisode1Screen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    final total = buildHorongStoryEpisode1Beats().length;
    final openingLast = '${segments[0].endBeat} / $total';
    final secondFirst = '${segments[1].startBeat + 1} / $total';

    testWidgets('구슬 개수가 읽기 화면에 보인다', (tester) async {
      await pumpAtEndOfOpening(tester, balance: 4);
      expect(find.byKey(const Key('horong-story-orb-chip')), findsOneWidget);
      expect(find.text('구슬 4'), findsOneWidget);
    });

    testWidgets('구슬이 부족하면 막고 오늘의 미션함 안내를 보여 준다', (tester) async {
      await pumpAtEndOfOpening(tester, balance: 0);
      expect(find.text(openingLast), findsOneWidget);
      expect(find.text('다음 장면 열기'), findsOneWidget);

      await tester.tap(find.text('다음 장면 열기'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('horong-story-gate')), findsOneWidget);
      expect(find.byKey(const Key('horong-story-gate-short')), findsOneWidget);
      expect(
        find.text('호롱의 구슬이 부족해요. 오늘의 미션에서 모아 오면 다음 장면을 열 수 있어요!'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('horong-story-gate-mission')), findsOneWidget);
      expect(find.byKey(const Key('horong-story-gate-unlock')), findsNothing);

      await tester.tap(find.byKey(const Key('horong-story-gate-later')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('horong-story-gate')), findsNothing);
      expect(find.text(openingLast), findsOneWidget);
    });

    testWidgets('구슬 1개로 열면 바로 이어지고, 다시 올 때는 무료다', (tester) async {
      await pumpAtEndOfOpening(tester, balance: 2);
      await tester.tap(find.text('다음 장면 열기'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('horong-story-gate-ask')), findsOneWidget);
      expect(find.text('지금 가진 구슬 2개'), findsOneWidget);

      await tester.tap(find.byKey(const Key('horong-story-gate-unlock')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('horong-story-gate')), findsNothing);
      expect(find.text(secondFirst), findsOneWidget);
      expect(find.text('구슬 1'), findsOneWidget);

      await tester.tap(find.text('이전'));
      await tester.pumpAndSettle();
      expect(find.text(openingLast), findsOneWidget);
      expect(find.text('다음 장면 열기'), findsNothing);
      await tester.tap(find.text('다음'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('horong-story-gate')), findsNothing);
      expect(find.text(secondFirst), findsOneWidget);
      expect(find.text('구슬 1'), findsOneWidget);
    });
  });

  group('개발자 계정 구슬 없이 장면 열기', () {
    test('개발자 이메일이면 구슬 0개로 장면을 열고 지갑은 그대로다', () async {
      final c = await containerWith({
        StorageKeys.googleUserEmail: AdminConfig.googleEmail,
      });
      expect(c.read(horongOrbAdminBypassProvider), isTrue);
      final result = await c
          .read(horongStorySceneUnlockControllerProvider.notifier)
          .unlockWithOrb(story, 1);
      expect(result, HorongStorySceneUnlockResult.unlocked);
      expect(
        c.read(horongStorySceneUnlockControllerProvider).isOpen(story, 1),
        isTrue,
      );
      expect(c.read(horongOrbControllerProvider).balance, 0);
      expect(c.read(horongOrbControllerProvider).totalSpent, 0);
      expect(c.read(horongOrbControllerProvider).history, isEmpty);
    });

    test('일반 학생 이메일이면 구슬 0개로 열리지 않는다', () async {
      final c = await containerWith({
        StorageKeys.googleUserEmail: 'student@example.com',
      });
      expect(c.read(horongOrbAdminBypassProvider), isFalse);
      final result = await c
          .read(horongStorySceneUnlockControllerProvider.notifier)
          .unlockWithOrb(story, 1);
      expect(result, HorongStorySceneUnlockResult.notEnoughOrbs);
      expect(
        c.read(horongStorySceneUnlockControllerProvider).isOpen(story, 1),
        isFalse,
      );
      expect(c.read(horongOrbControllerProvider).balance, 0);
      expect(c.read(horongOrbControllerProvider).totalSpent, 0);
    });

    test('바이패스 Provider만 켜도 구슬 없이 열린다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          horongOrbAdminBypassProvider.overrideWithValue(true),
        ],
      );
      addTearDown(c.dispose);
      expect(
        await c
            .read(horongStorySceneUnlockControllerProvider.notifier)
            .unlockWithOrb(story, 2),
        HorongStorySceneUnlockResult.unlocked,
      );
      expect(c.read(horongOrbControllerProvider).balance, 0);
    });

    testWidgets('개발자는 구슬 0개여도 해금 카드 없이 다음 장면으로 넘어간다', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      horongStoryInstantTyping = true;
      addTearDown(() => horongStoryInstantTyping = false);
      SharedPreferences.setMockInitialValues({
        StorageKeys.entranceExam: '{"storyEpisode1Unlocked":true}',
        StorageKeys.horongStoryEpisode1Beat: segments[0].endBeat - 1,
        StorageKeys.horongOrbWallet: wallet(0),
        StorageKeys.googleUserEmail: AdminConfig.googleEmail,
      });
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: EntranceStoryEpisode1Screen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      final total = buildHorongStoryEpisode1Beats().length;
      final openingLast = '${segments[0].endBeat} / $total';
      final secondFirst = '${segments[1].startBeat + 1} / $total';
      expect(find.text(openingLast), findsOneWidget);
      expect(find.text('다음 장면 열기'), findsNothing);
      expect(find.text('다음'), findsOneWidget);
      expect(find.text('구슬 0 · 개발자 무료'), findsOneWidget);
      await tester.tap(find.text('다음'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('horong-story-gate')), findsNothing);
      expect(find.text(secondFirst), findsOneWidget);
      expect(HorongOrbRepository(prefs).load().balance, 0);
      expect(HorongOrbRepository(prefs).load().totalSpent, 0);
    });
  });
}
