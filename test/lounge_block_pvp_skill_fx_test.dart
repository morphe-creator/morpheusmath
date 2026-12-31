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
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_match.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_entry.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_battle_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_launch.dart';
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


  for (final kind in [LoungeSkillKind.red, LoungeSkillKind.blue, LoungeSkillKind.green, LoungeSkillKind.yellow]) {
    testWidgets('스킬 발동 중간 화면 ${kind.name}', (t) async {
      late PvpPracticeSetup s;
      late PvpMatchController c;
      await t.runAsync(() async {
        s = await createPvpPracticeMatch(
          settings: const PvpMatchSettings(mode: PvpMatchMode.practiceAi, rule: PvpBattleRule.skills),
          myName: '모페학생',
          seed: 7,
        );
        final g = List.generate(8, (y) => List.generate(8, (x) => (x * 3 + y * 5) % 7 < 3 ? 0 : (x + 2 * y) % 3 + 1));
        g[2][3] = LoungeBlockCell.steel;
        g[5][5] = LoungeBlockCell.steel;
        g[6][1] = LoungeBlockCell.crackedSteel;
        g[1][6] = LoungeBlockCell.stone;
        g[3][3] = 2;
        final board = LoungePvpBoard.fromState(
          colorCount: 3,
          board: g,
          hand: s.controller.board.hand,
          skillCharge: kind == LoungeSkillKind.yellow ? 300 : 180,
          equippedSkills: [
            LoungeEquippedSkill(kind == LoungeSkillKind.yellow ? LoungeSkillKind.yellow : LoungeSkillKind.red, kind == LoungeSkillKind.yellow ? 5 : 2),
            const LoungeEquippedSkill(LoungeSkillKind.blue, 2),
            const LoungeEquippedSkill(LoungeSkillKind.green, 2),
          ],
        );
        c = PvpMatchController(
          settings: s.controller.settings,
          service: s.controller.service,
          roomCode: s.controller.roomCode,
          opponentUid: s.controller.opponentUid,
          board: board,
          myName: '모페학생',
          opponentName: '호롱 AI',
        );
        await c.start();
        await s.ai.controller.start();
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await pumpApp(
        t,
        LoungePvpBattleScreen(controller: c, ai: s.ai, countdown: false, autoResult: false),
        size: const Size(1280, 720),
      );
      await t.pump(const Duration(milliseconds: 300));
      if (kind == LoungeSkillKind.red) {
        await shot(t, 'battle_fx_ready_1280x720');
        t.view.physicalSize = const Size(800, 360);
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
        expect(t.takeException(), isNull);
        await shot(t, 'battle_fx_ready_800x360');
        t.view.physicalSize = const Size(1280, 720);
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
      }
      final slot = kind == LoungeSkillKind.blue ? 1 : kind == LoungeSkillKind.green ? 2 : 0;
      await t.tap(find.byKey(_k('pvp-skill-slot-$slot')));
      await t.pump();
      final board = t.getRect(find.byKey(_k('pvp-my-board')));
      final target = Offset(board.left + board.width * 3.5 / 8, board.top + board.height * 3.5 / 8);
      await t.tapAt(target);
      await t.pump();
      if (kind == LoungeSkillKind.yellow) await shot(t, 'lightning_preview_1280x720');
      await t.tapAt(target);
      await t.pump();
      await t.pump();
      expect(c.skillCastCount, 1);
      await t.pump(Duration(milliseconds: kind == LoungeSkillKind.yellow ? 600 : 220));
      await shot(t, 'activation_${kind.name}_1280x720');
      for (var i = 0; i < 25; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(_k('pvp-skill-fx-1')), findsNothing);
      expect(find.byKey(_k('pvp-skill-burst-1')), findsNothing);
      expect(c.skillCastCount, 1);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('충전 전 비활성 스킬 화면', (t) async {
    final s = await practice(t);
    s.controller.board.skillCharge = 0;
    await pumpApp(
      t,
      LoungePvpBattleScreen(controller: s.controller, ai: s.ai, countdown: false, autoResult: false),
      size: const Size(800, 360),
    );
    await t.pump(const Duration(milliseconds: 300));
    expect(t.takeException(), isNull);
    await shot(t, 'battle_fx_disabled_800x360');
    s.controller.board.skillCharge = 220;
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 150));
    expect(t.takeException(), isNull);
    await shot(t, 'gauge_pulse_800x360');
    await t.pumpWidget(const SizedBox());
  });
}
