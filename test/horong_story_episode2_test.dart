import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/horong_story_scene_unlocks.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode1_script.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode2.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_episode2_script.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_story_scene_gate.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_story_episode1_screen.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/memory_archive/data/memory_progress_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final beats = buildHorongStoryEpisode2Beats();
  final segments = horongStorySceneSegments(beats);

  test('2화 본문은 원고 그대로 모든 묶음에 빠짐없이 이어진다', () {
    expect(horongStoryEpisode2.title, '2화. 모든 것을 배우자');
    expect(horongStoryEpisode2.chapters, hasLength(5));
    final shown = [
      for (final b in beats)
        for (final l in b.lines) l.text,
    ];
    expect(shown, horongStoryEpisode2.allParagraphs.toList());
    expect(horongStoryEpisode2.chapters.map((c) => c.heading).toList(), [
      '',
      '1944년 3월, 개성 외곽',
      '1944년 3월 말, 개성',
      '1944년 4월, 송악중학교',
      '1944년 5월, 개성 외곽',
    ]);
    expect(beats.where((b) => b.chapterHeading != null), hasLength(4));
    expect(shown.last, endsWith('그 이야기는 다음에 해 줄게.'));
  });

  test('삽화 42장이 순서대로 모두 쓰이고 파일이 있다', () {
    expect(horongStoryEpisode2Scenes, hasLength(42));
    final used = <String>[];
    for (final b in beats) {
      if (used.isEmpty || used.last != b.sceneId) used.add(b.sceneId);
    }
    expect(used, horongStoryEpisode2Scenes.map((s) => s.id).toList());
    for (final scene in horongStoryEpisode2Scenes) {
      expect(scene.assetPath, startsWith('assets/image/story/episode2/'));
      expect(File(scene.assetPath!).existsSync(), isTrue, reason: scene.id);
      expect(horongStoryEpisode2SceneArtById(scene.id).id, scene.id);
    }
  });

  test('구슬 해금은 9묶음 = 첫 묶음 무료 + 구슬 8개', () {
    expect(segments, hasLength(9));
    expect(segments.length - 1, 8);
    expect(segments.first.isFree, isTrue);
    expect(segments.first.startBeat, 0);
    expect(segments.last.endBeat, beats.length);
    for (var i = 1; i < segments.length; i++) {
      expect(segments[i].startBeat, segments[i - 1].endBeat);
    }
    expect(horongStoryEpisode2GateSceneCounts.reduce((a, b) => a + b), 42);
    // 묶음마다 담긴 삽화 수가 설계와 같다.
    for (var g = 0; g < segments.length; g++) {
      final ids = <String>{
        for (var i = segments[g].startBeat; i < segments[g].endBeat; i++)
          beats[i].sceneId,
      };
      expect(ids, hasLength(horongStoryEpisode2GateSceneCounts[g]));
    }
  });

  test('1화 장면 나누기는 그대로 9장면이다', () {
    expect(
      horongStorySceneSegments(buildHorongStoryEpisode1Beats()),
      hasLength(9),
    );
  });

  test('·  ·  · 는 장면 나눔 줄로 쓴다', () {
    expect(horongStoryLineKind('·  ·  ·'), HorongStoryLineKind.sound);
    expect(horongStoryLineKind('“네!”'), HorongStoryLineKind.dialogue);
  });

  test('horong_ep2 장면은 구슬 1개씩, 앱을 다시 켜도 남는다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: jsonEncode({'balance': 8}),
    });
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    final notifier = c.read(horongStorySceneUnlockControllerProvider.notifier);
    expect(notifier.isOpen(horongStoryEpisode2StoryId, 0), isTrue);
    expect(notifier.isOpen(horongStoryEpisode2StoryId, 1), isFalse);
    for (var i = 1; i < segments.length; i++) {
      expect(
        await notifier.unlockWithOrb(horongStoryEpisode2StoryId, i),
        HorongStorySceneUnlockResult.unlocked,
      );
    }
    expect(c.read(horongOrbControllerProvider).balance, 0);
    expect(
      c.read(horongOrbControllerProvider).history.first.contentId,
      'horong_ep2::8',
    );
    expect(
      prefs.getString(StorageKeys.horongStorySceneUnlocks),
      contains('horong_ep2::1'),
    );
    expect(
      c
          .read(horongStorySceneUnlockControllerProvider)
          .openCount(horongStoryEpisode2StoryId, segments.length),
      9,
    );
  });

  Future<void> pumpEp2(
    WidgetTester tester, {
    required Map<String, Object> prefsValues,
  }) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    horongStoryInstantTyping = true;
    addTearDown(() => horongStoryInstantTyping = false);
    SharedPreferences.setMockInitialValues(prefsValues);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: EntranceStoryEpisode1Screen(episodeNumber: 2),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('1화를 끝내지 않으면 2화는 잠겨 있다', (tester) async {
    await pumpEp2(
      tester,
      prefsValues: {StorageKeys.entranceExam: '{"storyEpisode1Unlocked":true}'},
    );
    expect(find.textContaining('2화가 열리지 않았어'), findsOneWidget);
    expect(find.text('다음'), findsNothing);
  });

  testWidgets('1화를 끝까지 읽었으면 2화가 열린다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final seed = await SharedPreferences.getInstance();
    await MemoryProgressStore(seed).markCompleted('horong_ep1', beatIndex: 1);
    await pumpEp2(
      tester,
      prefsValues: {
        StorageKeys.memoryArchiveProgressV1: seed.getString(
          StorageKeys.memoryArchiveProgressV1,
        )!,
      },
    );
    expect(find.text(horongStoryKeepWords('2화. 모든 것을 배우자')), findsWidgets);
    expect(find.text('다음'), findsOneWidget);
    expect(find.textContaining('1 / ${beats.length}'), findsWidgets);
  });
}
