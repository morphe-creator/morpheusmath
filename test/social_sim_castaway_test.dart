import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/features/castaway_sim/castaway_sim_screen.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_bag_inventory.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_screen.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_salt_stage.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_speech_frame.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_script.dart';
import 'package:morpheusmath/features/social/sim_room/sim_room_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CastawayTestAssetBundle extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) {
    if (key == CastawayScreen.scriptAsset || key == CastawayScreen.saltAsset) {
      return Future.value(File(key).readAsStringSync());
    }
    return rootBundle.loadString(key, cache: cache);
  }

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
}

class _Mute extends QuizSoundService {
  @override
  Future<void> suppressBackground() async {}
  @override
  Future<void> releaseBackgroundSuppression() async {}
}

void main() {
  final raw = File(CastawayScreen.scriptAsset).readAsStringSync();
  test('한글 TXT와 CRLF/BOM을 읽고 잘못된 장면이나 선택 라벨을 거부한다', () {
    final parsed = CastawayScript.parse(
      '\ufeff${raw.replaceAll('\n', '\r\n')}',
    );
    expect(parsed['bag']!.choices['B'], '엘리아에게 건넨다');
    expect(parsed['snatch']!.lines[4].speaker, '호롱이');
    final cuts = parsed['snatch']!.lines
        .map((line) => line.cutIn)
        .whereType<String>();
    expect(cuts, ['apple_offer', 'apple_snatch', 'apple_return']);
    expect(
      () =>
          CastawayScript.parse(raw.replaceFirst('컷=apple_snatch', '컷=missing')),
      throwsFormatException,
    );
    final lines = parsed['beach']!.lines;
    expect(lines.first.speech, CastawaySpeech.dialogue);
    expect(lines.first.usesBubble, isFalse);
    expect(lines.last.speech, CastawaySpeech.bubble);
    expect(lines.last.usesBubble, isTrue);
    expect(const CastawayLine('호롱이', '두 번 했어.').usesBubble, isTrue);
    expect(
      () => CastawayScript.parse(
        raw.replaceFirst('엘리아(대화): 정신이', '엘리아(자동): 정신이'),
      ),
      throwsFormatException,
    );
    expect(
      () => CastawayScript.parse(raw.replaceFirst('[bag]', '[storm]')),
      throwsFormatException,
    );
    expect(
      () => CastawayScript.parse(raw.replaceFirst('B: 엘리아에게', 'A: 엘리아에게')),
      throwsFormatException,
    );
  });

  testWidgets('가방 소품과 사과 컷은 320px 확대 글씨에서도 읽힌다', (t) async {
    t.view.physicalSize = const Size(320, 560);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.45)),
          child: child!,
        ),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                CastawayBagInventory(),
                CastawaySpeechFrame(
                  sceneId: 'snatch',
                  line: CastawayLine(
                    '묘사',
                    '흰 날개가 지나간다.',
                    CastawaySpeech.dialogue,
                    'apple_snatch',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('작은 돋보기'), findsOneWidget);
    expect(find.text('작은 금속 냄비'), findsOneWidget);
    final cue = find.byKey(const ValueKey('castaway-cut-apple_snatch'));
    expect(cue, findsOneWidget);
    final frameImage = t.widget<Image>(
      find.descendant(of: cue, matching: find.byType(Image)),
    );
    expect(
      (frameImage.image as AssetImage).assetName,
      endsWith('/cut-apple-snatch.webp'),
    );
    expect(t.takeException(), isNull);
  });

  test('소금 대본은 별도 형식으로 읽고, 관찰의 필수 장면을 검사한다', () {
    final saltRaw = File(CastawayScreen.saltAsset).readAsStringSync();
    final salt = CastawayScript.parse(
      saltRaw,
      requiredScenes: CastawayScript.saltChoiceKeys,
    );
    expect(salt['salt_predict']!.choices.length, 2);
    expect(
      salt['first_fish']!.lines
          .where((line) => line.cutIn != null)
          .single
          .cutIn,
      'wood_reaction',
    );
    expect(salt['salt_crystals']!.lines.last.text, contains('처음부터'));
    expect(
      () => CastawayScript.parse(
        saltRaw.substring(0, saltRaw.indexOf('[salt_finish]')),
        requiredScenes: CastawayScript.saltChoiceKeys,
      ),
      throwsFormatException,
    );
  });

  testWidgets('폭 320·큰 글씨에서도 말풍선과 컷인은 넘치지 않는다', (t) async {
    t.view.physicalSize = const Size(320, 500);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for (final line in const [
      CastawayLine('호롱이', '가방이 있어! 여기 같이 보자!', CastawaySpeech.bubble),
      CastawayLine(
        '엘리아',
        '물이 수증기가 되어 공기 중으로 갔어요. 처음부터 물에 녹아 있던 소금은 결정으로 남았어요.',
        CastawaySpeech.dialogue,
      ),
    ]) {
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 500),
              textScaler: TextScaler.linear(1.65),
            ),
            child: Scaffold(
              body: ListView(
                children: [
                  CastawaySpeechFrame(line: line, sceneId: 'salt_crystals'),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('castaway-line')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('castaway-speaking-actor')),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    }
  });

  test('실험 모형에서 물은 줄지만 두 그릇에 든 소금량은 보존된다', () {
    final stages = CastawaySaltStage.samples.values.toList();
    expect(stages.first.narrowWater, CastawayEvaporationSample.startWater);
    expect(stages.first.wideWater, stages.first.narrowWater);
    expect(stages.take(3).every((s) => !s.canCollect), isTrue);
    expect(stages[2].crystals(true), CastawayEvaporationSample.saltEach);
    expect(stages[2].crystals(false), 0);
    expect(stages.last.canCollect, isTrue);
    expect(stages.last.crystals(false), stages.last.crystals(true));
    expect(stages.last.crystals(false), CastawayEvaporationSample.saltEach);
    for (var i = 1; i < stages.length; i++) {
      expect(
        stages[i].narrowWater,
        lessThanOrEqualTo(stages[i - 1].narrowWater),
      );
      expect(stages[i].wideWater, lessThanOrEqualTo(stages[i - 1].wideWater));
    }
  });

  testWidgets('320px 큰 글씨에서 두 그릇의 마지막 상태를 함께 읽을 수 있다', (t) async {
    t.view.physicalSize = const Size(320, 500);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(320, 500),
            textScaler: TextScaler.linear(1.65),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              child: CastawaySaltStage(sceneId: 'salt_equal'),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('결정 3눈금'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('castaway-same-salt')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final variant in ['visitor', 'wrong', 'correct']) {
    final developer = variant != 'visitor';
    testWidgets(
      developer
          ? '개발자 계정은 2호에서 소금까지 다시 관찰할 수 있다 ($variant)'
          : '일반 계정은 2호가 업데이트 중이며 열리지 않는다',
      (t) async {
        SharedPreferences.setMockInitialValues({
          if (developer)
            StorageKeys.googleUserEmail: AdminConfig.googleEmails.first,
        });
        final captureDir = Platform.environment['CASTAWAY_SALT_QA_DIR'];
        if (developer && captureDir != null) {
          t.view.physicalSize = const Size(455, 750);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          await t.runAsync(() async {
            final loader = FontLoader('CastawayQa')
              ..addFont(
                rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'),
              );
            await loader.load();
            final icons = File(
              Platform.environment['CASTAWAY_QA_ICON_FONT'] ?? '',
            );
            if (icons.existsSync()) {
              final iconLoader = FontLoader('MaterialIcons')
                ..addFont(
                  Future.value(ByteData.sublistView(icons.readAsBytesSync())),
                );
              await iconLoader.load();
            }
          });
        }
        Future<void> capture(String name) async {
          if (captureDir == null || variant != 'wrong') return;
          await t.runAsync(() async {
            final ctx = t.element(find.byType(CastawaySpeechFrame));
            await Future.wait([
              for (final asset in [
                CastawaySpeechFrame.beach,
                CastawaySpeechFrame.elia,
                CastawaySpeechFrame.horong,
                CastawaySpeechFrame.eliaPortrait,
                CastawaySpeechFrame.horongPortrait,
                CastawaySpeechFrame.dusk,
              ])
                precacheImage(AssetImage(asset), ctx),
            ]);
          });
          await t.pumpAndSettle();
          await t.runAsync(() async {
            final boundary = t.renderObject<RenderRepaintBoundary>(
              find.byKey(const ValueKey('castaway-qa-screen')),
            );
            final image = await boundary.toImage(pixelRatio: 1);
            try {
              final data = (await image.toByteData(
                format: ui.ImageByteFormat.png,
              ))!;
              File('$captureDir/$name.png').writeAsBytesSync(
                data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              );
            } finally {
              image.dispose();
            }
          });
        }

        await t.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('castaway-qa-screen'),
            child: ProviderScope(
              overrides: [quizSoundServiceProvider.overrideWithValue(_Mute())],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                builder: (context, child) => DefaultAssetBundle(
                  bundle: _CastawayTestAssetBundle(),
                  child: child!,
                ),
                theme: captureDir == null
                    ? null
                    : ThemeData(fontFamily: 'CastawayQa'),
                home: const SocialSimRoomScreen(),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final card = find.byKey(const ValueKey('simroom-castaway'));
        expect(card, findsOneWidget);
        expect(
          find.byKey(const ValueKey('simroom-sail-restart')),
          findsOneWidget,
        );
        if (!developer) {
          expect(find.text('업데이트 중'), findsOneWidget);
          expect(find.text('입장하기'), findsNothing);
          await t.tap(card);
          await t.pumpAndSettle();
          expect(find.byType(CastawayScreen), findsNothing);
          return;
        }
        Future<void> press(String label) async {
          final target = find.text(label);
          expect(
            target,
            findsOneWidget,
            reason:
                'Missing "$label". Text: ${t.widgetList<Text>(find.byType(Text)).map((w) => w.data).join(" | ")}',
          );
          await t.ensureVisible(target);
          await t.tap(target);
          await t.pumpAndSettle();
        }

        Future<void> nextLines() async {
          for (var i = 0; ; i++) {
            final caption = find.text('대사 계속').evaluate().isNotEmpty
                ? '대사 계속'
                : find.text('다음').evaluate().isNotEmpty
                ? '다음'
                : null;
            if (caption == null) break;
            expect(i, lessThan(10));
            await press(caption);
          }
        }

        // 2호는 3D 이동 HTML(assets/sim/castaway/index.html)을 띄우는 화면으로 들어간다.
        await press('입장하기');
        expect(find.byType(CastawaySimScreen), findsOneWidget);
        expect(find.byType(CastawayScreen), findsNothing);
        await t.tap(find.byKey(const ValueKey('castaway-sim-exit')));
        await t.pumpAndSettle();
        expect(find.byType(CastawaySimScreen), findsNothing);

        // 기존 터치식 이야기 미리보기(CastawayScreen)는 따로 띄워 흐름을 확인한다.
        final nav = t.state<NavigatorState>(find.byType(Navigator));
        unawaited(
          nav.push(
            MaterialPageRoute<void>(builder: (_) => const CastawayScreen()),
          ),
        );
        await t.pumpAndSettle();
        await press('눈을 떠본다');
        expect(
          find.byKey(const ValueKey('castaway-portrait-stage')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('castaway-dialogue-panel')),
          findsOneWidget,
        );
        expect(find.textContaining('정신이 들어요?'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('castaway-speech-bubble')),
          findsNothing,
        );
        Finder imageWith(String path) => find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == path,
        );
        expect(imageWith(CastawaySpeechFrame.eliaPortrait), findsOneWidget);
        expect(imageWith(CastawaySpeechFrame.horongPortrait), findsOneWidget);
        expect(imageWith(CastawaySpeechFrame.dusk), findsOneWidget);
        expect(
          find.byKey(const ValueKey('castaway-inline-next')).hitTestable(),
          findsOneWidget,
        );
        await capture('v9-cowboy-portrait');
        await press('다음');
        expect(find.textContaining('아직 어지러워 보여요'), findsOneWidget);
        await capture('v9-reference-line');
        await nextLines();
        expect(
          find.byKey(const ValueKey('castaway-speech-bubble')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('castaway-dialogue-panel')),
          findsNothing,
        );
        expect(find.text('여기 가방이 있어!'), findsOneWidget);
        expect(imageWith(CastawaySpeechFrame.elia), findsOneWidget);
        expect(imageWith(CastawaySpeechFrame.horong), findsOneWidget);
        expect(imageWith(CastawaySpeechFrame.eliaPortrait), findsNothing);
        expect(find.byKey(const ValueKey('castaway-choice-A')), findsOneWidget);
        await capture('short-bubble');
        await press('가방을 확인한다');
        await nextLines();
        await press('엘리아에게 건넨다');
        expect(find.text('엘리아 호감도 1'), findsOneWidget);
        await press('가방을 챙긴다');
        await nextLines();
        await press('물소리가 나는 쪽으로 함께 간다');
        await nextLines();
        await press('첫 쉼터로 정한다');
        await nextLines();
        await press('사과나무 아래를 살핀다');
        expect(find.text('엘리아 호감도 2'), findsOneWidget);
        await nextLines();
        await press('엘리아가 내민 사과를 받는다');
        await nextLines();
        await press('새 사과를 나눠 먹는다');
        await nextLines();
        await press('첫 물고기 이야기로 이어가기');
        await nextLines();
        await press('호롱이에게 물가를 살펴 달라고 한다');
        await nextLines();
        await press('호롱이가 알려 준 쪽을 살핀다');
        expect(find.text('첫 저녁'), findsOneWidget);
        await nextLines();
        await press('다음 날, 마른 자국을 확인한다');
        await nextLines();
        if (variant == 'wrong') {
          await press('물과 소금이 함께 사라질 것 같아');
          expect(find.text('예상과 관찰은 달라도 돼요'), findsOneWidget);
          await nextLines();
          await press('두 그릇을 놓고 관찰한다');
        } else {
          await press('물은 증발하고 소금은 그릇에 남을 것 같아');
          expect(find.text('예상과 관찰은 달라도 돼요'), findsNothing);
        }
        expect(find.text('물 5눈금 · 녹은 소금 3눈금'), findsNWidgets(2));
        expect(
          find.byKey(const ValueKey('castaway-salt-reward')),
          findsNothing,
        );
        await nextLines();
        await press('시간이 지나며 물이 줄어드는 모습 보기');
        await nextLines();
        await press('시간을 보내고 먼저 마른 그릇 보기');
        expect(find.text('결정 3눈금'), findsOneWidget);
        expect(find.text('먼저 마름'), findsOneWidget);
        expect(find.text('아직 물이 남음'), findsOneWidget);
        expect(find.text('물 2눈금 · 녹은 소금 3눈금'), findsOneWidget);
        await nextLines();
        await capture('salt-observation');
        expect(
          find.byKey(const ValueKey('castaway-salt-reward')),
          findsNothing,
        );
        await nextLines();
        expect(find.text('게임 속 소금을 병에 담는다'), findsNothing);
        await press('둘 다 마를 때까지 기다려 보기');
        expect(find.text('결정 3눈금'), findsNWidgets(2));
        expect(find.text('완전히 마름'), findsNWidgets(2));
        expect(
          find.byKey(const ValueKey('castaway-same-salt')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('castaway-salt-reward')),
          findsNothing,
        );
        await nextLines();
        if (captureDir != null && variant == 'wrong') {
          final collect = find.text('게임 속 소금을 병에 담는다');
          expect(collect.hitTestable(), findsOneWidget);
          final button = find.ancestor(
            of: collect,
            matching: find.byType(FilledButton),
          );
          expect(t.getBottomRight(button).dy, lessThanOrEqualTo(750));
        }
        await capture('salt-equal');
        await press('게임 속 소금을 병에 담는다');
        expect(
          find.byKey(const ValueKey('castaway-salt-reward')),
          findsOneWidget,
        );
        expect(find.text('엘리아 호감도 2'), findsOneWidget);
        await capture('salt-acquired');
        await nextLines();
        await press('소금을 챙기고 장면을 마친다');
        expect(find.text('소금까지의 개발 미리보기를 마쳤어요.'), findsOneWidget);
        expect(find.text('게임 속 소금을 병에 담는다'), findsNothing);
        expect(
          find.byKey(const ValueKey('castaway-salt-reward')),
          findsOneWidget,
        );
        expect(t.takeException(), isNull);
      },
    );
  }
}
