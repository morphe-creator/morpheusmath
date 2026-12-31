// 호롱이와 대결 스킬전: 스킬 연출이 끝나지 않고 반복되는 버그 재현·회귀 테스트.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_entry.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_battle_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_launch.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_tile_sprites.dart';

ValueKey<String> _k(String s) => ValueKey(s);

void main() {
  Future<ProviderContainer> pumpApp(WidgetTester t, Widget home) async {
    t.view.physicalSize = const Size(800, 360);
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
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(home: home),
      ),
    );
    await t.pump(const Duration(milliseconds: 50));
    return c;
  }

  testWidgets('호롱이와 대결 스킬전: 스킬 연출은 한 번만 재생되고 끝난다', (t) async {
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
    final c = s.controller;
    final rival = s.ai.controller;
    await t.runAsync(() async {
      await c.start();
      await rival.start();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      c.board.hand[0] = LoungeBlockPiece(
        cells: const [LoungeBlockPos(0, 0)],
        colors: [1],
      );
      await c.place(0, 3, 3);
      c.board.skillCharge = 180;
    });
    await pumpApp(
      t,
      LoungePvpBattleScreen(
        controller: c,
        ai: s.ai,
        countdown: false,
        autoResult: false,
      ),
    );
    await t.pump();
    expect(c.canUseSkill, isTrue);

    await t.tap(find.byKey(_k('pvp-skill-slot-0')));
    await t.pump();
    final board = t.getRect(find.byKey(_k('pvp-my-board')));
    final target = Offset(
      board.left + board.width * 3.5 / 8,
      board.top + board.height * 3.5 / 8,
    );
    await t.tapAt(target);
    await t.pump();
    await t.tapAt(target);
    await t.pump();
    await t.pump();
    expect(c.skillCastCount, 1);
    expect(find.byKey(_k('pvp-skill-fx-1')), findsOneWidget);

    // 연출(약 1.2초)과 흔들림이 모두 끝날 만큼 시간을 흘린다.
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.runAsync(
      () async => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await t.pump();
    expect(c.skillCastCount, 1, reason: '스킬은 한 번만 발동해야 한다');
    expect(
      find.byKey(_k('pvp-skill-fx-1')),
      findsNothing,
      reason: '스킬 연출이 끝나면 사라져야 한다(반복 재생 금지)',
    );

    // 연출이 끝났으면 입력이 다시 풀려 블록을 놓을 수 있다.
    final placementsBefore = c.board.placements;
    final tray = t.getRect(find.byKey(_k('pvp-tray')));
    final gesture = await t.startGesture(
      Offset(tray.center.dx, tray.top + tray.height * 0.18),
    );
    final board2 = t.getRect(find.byKey(_k('pvp-my-board')));
    await gesture.moveTo(
      Offset(
        board2.left + board2.width * 6.5 / 8,
        board2.top + board2.height * 6.5 / 8,
      ),
    );
    await t.pump();
    await gesture.up();
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await t.runAsync(
      () async => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await t.pump();
    expect(
      c.board.placements,
      greaterThan(placementsBefore),
      reason: '연출 뒤 조작이 잠겨 있으면 안 된다',
    );
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
