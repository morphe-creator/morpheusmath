// 호롱이와 대결 스킬전 화면 개편 확인: 원형 게이지·2x2 스킬 격자 크기, 넘침 없음, 설정 창, 함정 기록 제거, 기록보기.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_entry.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_battle_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_launch.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_lobby_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_tile_sprites.dart';

ValueKey<String> _k(String s) => ValueKey(s);

const _shotDir = String.fromEnvironment('DUEL_SHOT_DIR');

void main() {
  setUpAll(() async {
    if (_shotDir.isEmpty) return;
    Future<void> load(String family, String path) async {
      final f = File(path);
      if (!f.existsSync()) return;
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      await loader.load();
    }

    await load('Roboto', r'C:\Windows\Fonts\malgun.ttf');
    await load('Roboto', r'C:\Windows\Fonts\malgunbd.ttf');
    await load(
      'MaterialIcons',
      r'C:\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf',
    );
  });
  Future<ProviderContainer> pumpApp(
    WidgetTester t,
    Widget home, {
    Size size = const Size(800, 360),
    double scale = 1,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(PvpTileSprites.load);
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: jsonEncode({'balance': 5}),
      StorageKeys.customDisplayName: '모페학생',
    });
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          loungeBlockRemoteRankingProvider.overrideWithValue(null),
          loungeBlockSignedInUidProvider.overrideWithValue(null),
          pvpOnlineRoomServiceProvider.overrideWithValue(null),
        ],
    );
    addTearDown(c.dispose);
    await t.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('shot-root'),
        child: UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: _shotDir.isEmpty ? null : ThemeData(fontFamily: 'Roboto'),
            builder: (ctx, ch) => MediaQuery(
              data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)),
              child: ch!,
            ),
            home: home,
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 50));
    return c;
  }

  Future<void> shot(WidgetTester t, String name) async {
    if (_shotDir.isEmpty) return;
    final boundary = t.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('shot-root')),
    );
    await t.runAsync(() async {
      final img = await boundary.toImage(pixelRatio: 1.5);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      final dir = Directory(_shotDir)..createSync(recursive: true);
      File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  Future<PvpPracticeSetup> practice(WidgetTester t) async {
    late PvpPracticeSetup s;
    await t.runAsync(
      () async => s = await createPvpPracticeMatch(
        settings: const PvpMatchSettings(
          mode: PvpMatchMode.practiceAi,
          rule: PvpBattleRule.skills,
        ),
        myName: '모페학생',
        seed: 7,
      ),
    );
    await t.runAsync(() async {
      await s.controller.start();
      await s.ai.controller.start();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      s.controller.board.skillCharge = 180;
    });
    return s;
  }

  for (final (size, scale) in [
    (const Size(1280, 720), 1.0),
    (const Size(800, 360), 1.0),
    (const Size(800, 360), 1.3),
  ]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}_${(scale * 100).toInt()}';
    testWidgets('스킬전 화면 개편 배치 $tag', (t) async {
      final s = await practice(t);
      await pumpApp(
        t,
        LoungePvpBattleScreen(
          controller: s.controller,
          ai: s.ai,
          countdown: false,
          autoResult: false,
        ),
        size: size,
        scale: scale,
      );
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull);

      final screen = Offset.zero & size;
      Rect r(String k) => t.getRect(find.byKey(_k(k)));
      for (final k in [
        'pvp-skill-gauge',
        'pvp-skill-slot-0',
        'pvp-skill-slot-1',
        'pvp-skill-slot-2',
        'pvp-forfeit',
        'pvp-settings-open',
        'pvp-rival-stats',
        'pvp-rival-skill-gauge',
      ]) {
        final rect = r(k);
        expect(screen.inflate(0.5).contains(rect.topLeft) &&
            screen.inflate(0.5).contains(rect.bottomRight), isTrue,
            reason: '$k $rect 가 화면 밖');
      }
      // 2행 2열: 게이지 | 슬롯0 / 슬롯1 | 슬롯2
      final g = r('pvp-skill-gauge');
      final s0 = r('pvp-skill-slot-0');
      final s1 = r('pvp-skill-slot-1');
      final s2 = r('pvp-skill-slot-2');
      expect(s0.left, greaterThan(g.right - 0.5));
      expect((s0.top - g.top).abs(), lessThan(1));
      expect(s1.top, greaterThan(g.bottom - 0.5));
      expect((s1.left - g.left).abs(), lessThan(1));
      expect(s2.left, greaterThan(s1.right - 0.5));
      // 예전 슬롯은 가로 3등분이라 폭이 좁았다. 2x2에서는 패널 폭의 40% 이상.
      final panel = r('pvp-skill-panel');
      expect(s0.width, greaterThan(panel.width * 0.4));
      expect(s0.height, greaterThan(36));
      expect(g.width, greaterThan(36));
      // 보드와 겹치지 않는다.
      expect(panel.right, lessThanOrEqualTo(r('pvp-my-board').left));
      expect(r('pvp-rival-area').right, lessThanOrEqualTo(panel.left));
      expect(r('pvp-tray').left, greaterThanOrEqualTo(r('pvp-my-board').right));
      expect(
        r('pvp-score-meter-rival').left,
        lessThan(r('pvp-score-meter-me').left),
      );
      expect(find.byKey(_k('pvp-trap-history')), findsNothing);
      expect(find.byKey(_k('pvp-skill-gauge-stage')), findsOneWidget);
      expect(t.widget<Text>(find.byKey(_k('pvp-skill-gauge-stage'))).data, '1');
      final forfeit = t.widget<FilledButton>(find.byKey(_k('pvp-forfeit')));
      expect(
        forfeit.style?.backgroundColor?.resolve({}),
        const Color(0xFFD32F2F),
      );
      await shot(t, 'battle_after_$tag');

      // 설정 창: 배경음·효과음 스위치와 슬라이더.
      await t.tap(find.byKey(_k('pvp-settings-open')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_k('pvp-settings-dialog')), findsOneWidget);
      expect(find.byKey(_k('pvp-bgm-volume')), findsOneWidget);
      expect(find.byKey(_k('pvp-sfx-volume')), findsOneWidget);
      expect(t.takeException(), isNull);
      for (final k in ['pvp-bgm-volume', 'pvp-sfx-volume']) {
        expect(find.byKey(_k(k)).hitTestable(), findsOneWidget);
        expect(screen.contains(t.getRect(find.byKey(_k(k))).bottomRight), isTrue);
      }
      await shot(t, 'settings_$tag');
      await t.tap(find.byKey(_k('pvp-settings-close')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('설정 창에서 배경음·효과음 크기와 켜짐을 바꾸고 저장한다', (t) async {
    final s = await practice(t);
    final c = await pumpApp(
      t,
      LoungePvpBattleScreen(
        controller: s.controller,
        ai: s.ai,
        countdown: false,
        autoResult: false,
      ),
    );
    await t.tap(find.byKey(_k('pvp-settings-open')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    final bgm0 = c.read(backgroundMusicEnabledProvider);
    await t.tap(find.byKey(_k('pvp-bgm-toggle')));
    await t.pump();
    expect(c.read(backgroundMusicEnabledProvider), !bgm0);
    await t.tap(find.byKey(_k('pvp-bgm-toggle')));
    await t.pump();
    final slider = find.byKey(_k('pvp-sfx-volume'));
    await t.ensureVisible(slider);
    await t.pump();
    final sr = t.getRect(slider);
    await t.tapAt(Offset(sr.left + sr.width * 0.4, sr.center.dy));
    await t.pump();
    final v = c.read(soundEffectsVolumeProvider);
    expect(v, lessThan(1.0));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble(StorageKeys.soundEffectsVolume), closeTo(v, 1e-6));
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('호롱이와 대결 기록보기: 내 기록과 서버 기록 전환', (t) async {
    await pumpApp(
      t,
      const LoungePvpLobbyScreen(
        initialSettings: PvpMatchSettings(mode: PvpMatchMode.practiceAi),
      ),
      size: const Size(1280, 720),
    );
    await t.pump(const Duration(milliseconds: 400));
    final open = find.byKey(_k('pvp-horong-records-open'));
    if (open.evaluate().isEmpty) {
      // 호롱이와 대결 페이지가 바로 열리지 않으면 메뉴에서 들어간다.
      final entry = find.text('호롱이와 대결');
      if (entry.evaluate().isNotEmpty) {
        await t.tap(entry.first);
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
      }
    }
    expect(open, findsOneWidget);
    await t.tap(open);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byKey(_k('pvp-horong-records-mine')), findsOneWidget);
    await shot(t, 'records_mine');
    await t.tap(find.byKey(_k('pvp-horong-records-tab-server')));
    await t.pump();
    expect(find.byKey(_k('pvp-horong-records-server')), findsOneWidget);
    await shot(t, 'records_server');
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
