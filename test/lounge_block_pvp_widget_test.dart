// 블록게임 대전모드 화면: 16:9 3해상도 × 글자 100%·130% 넘침 없음 + 조작 흐름.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/lounge/presentation/lounge_screen.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_entry.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_memory.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_tournament.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_battle_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_tile_sprites.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_launch.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_lobby_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_result_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_tournament_screen.dart';

import 'lounge_block_pvp_scenes.dart';

const _sizes = [Size(1280, 720), Size(960, 540), Size(800, 360)];
const _scales = [1.0, 1.3];

ValueKey<String> _k(String s) => ValueKey(s);

void main() {
  Future<SharedPreferences> prefsFor({int orbs = 5}) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: jsonEncode({'balance': orbs}),
      StorageKeys.customDisplayName: '모페학생',
    });
    return SharedPreferences.getInstance();
  }

  Future<ProviderContainer> pumpApp(
    WidgetTester t,
    Widget home, {
    Size size = const Size(1280, 720),
    double scale = 1,
    int orbs = 5,
    bool admin = false,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(PvpTileSprites.load);
    final prefs = await prefsFor(orbs: orbs);
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        loungeBlockRemoteRankingProvider.overrideWithValue(null),
        loungeBlockSignedInUidProvider.overrideWithValue(null),
        pvpOnlineRoomServiceProvider.overrideWithValue(null),
        horongOrbAdminBypassProvider.overrideWithValue(admin),
      ],
    );
    addTearDown(c.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          builder: (ctx, ch) => MediaQuery(
            data: MediaQuery.of(
              ctx,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: ch!,
          ),
          home: home,
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 50));
    return c;
  }

  Rect rectOf(WidgetTester t, String key) => t.getRect(find.byKey(_k(key)));

  void expectInside(WidgetTester t, String key, Size size) {
    final r = rectOf(t, key);
    final screen = Offset.zero & size;
    expect(
      screen.inflate(0.5).contains(r.topLeft) &&
          screen.inflate(0.5).contains(r.bottomRight),
      isTrue,
      reason: '$key $r 가 화면 $size 밖',
    );
  }

  void expectApart(WidgetTester t, String a, String b) {
    final ra = rectOf(t, a).deflate(0.5);
    final rb = rectOf(t, b).deflate(0.5);
    expect(ra.overlaps(rb), isFalse, reason: '$a $ra 와 $b $rb 가 겹침');
  }

  Future<PvpPracticeSetup> practice(
    WidgetTester t, {
    PvpMatchSettings? settings,
  }) async {
    late PvpPracticeSetup s;
    await t.runAsync(
      () async => s = await createPvpPracticeMatch(
        settings:
            settings ?? const PvpMatchSettings(mode: PvpMatchMode.practiceAi),
        myName: '모페학생',
        seed: 7,
      ),
    );
    return s;
  }

  testWidgets('대전 스킬 버튼 → 범위 선택 → 재선택 발동 → 상대 보드 반영', (t) async {
    final s = await practice(
      t,
      settings: const PvpMatchSettings(
        mode: PvpMatchMode.practiceAi,
        rule: PvpBattleRule.skills,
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
    addTearDown(rival.dispose);
    await pumpApp(
      t,
      LoungePvpBattleScreen(controller: c, countdown: false, autoResult: false),
      size: const Size(800, 360),
    );
    await t.pump();
    expect(c.canUseSkill, isTrue);
    await t.tap(find.byKey(_k('pvp-skill-slot-0')));
    await t.pump();
    final board = rectOf(t, 'pvp-my-board');
    final target = Offset(
      board.left + board.width * 3.5 / 8,
      board.top + board.height * 3.5 / 8,
    );
    await t.tapAt(target);
    await t.pump();
    expect(c.board.skillCharge, 180);
    await t.tapAt(target);
    await t.pump();
    await t.pump();
    expect(c.board.skillCharge, 80);
    expect(c.board.cellAt(3, 3), 0);
    expect(c.skillCastCount, 1);
    expect(find.byKey(_k('pvp-skill-fx-1')), findsOneWidget);
    await t.pump(const Duration(milliseconds: 1500));
    await t.pump();
    // The practice services subscribed in runAsync; allow their real event queue to drain.
    await t.runAsync(
      () async => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await t.pump();
    expect(rival.opponent?.board, c.board.boardSnapshot);
    expect(rival.opponent?.lastSkillKind, 'red');
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('작은 화면의 스킬전 선택이 새 방 설정으로 저장된다', (t) async {
    final server = PvpMemoryServer(random: math.Random(4));
    await pumpApp(
      t,
      LoungePvpLobbyScreen(service: InMemoryPvpRoomService(server, 'me')),
      size: const Size(800, 360),
      scale: 1.3,
    );
    await t.tap(find.byKey(_k('pvp-together-1v1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(_k('pvp-way-create')));
    await t.pumpAndSettle();
    expectInside(t, 'pvp-rule-combo', const Size(800, 360));
    expectInside(t, 'pvp-rule-skills', const Size(800, 360));
    await t.tap(find.byKey(_k('pvp-rule-skills')));
    await t.pump();
    await t.ensureVisible(find.byKey(_k('pvp-room-create')));
    await t.tap(find.byKey(_k('pvp-room-create')));
    await t.pump();
    await t.pump();
    final room = server.rooms.values.single;
    expect(room.settings.rule, PvpBattleRule.skills);
    expect(room.code.startsWith('0'), isTrue);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  // ---------------- 3해상도 × 글자 2배율 ----------------
  for (final size in _sizes) {
    for (final scale in _scales) {
      final tag =
          '${size.width.toInt()}×${size.height.toInt()} 글자 ${(scale * 100).round()}%';

      testWidgets('로비 넘침 없음 · $tag', (t) async {
        final server = PvpMemoryServer(random: math.Random(1));
        await pumpApp(
          t,
          LoungePvpLobbyScreen(service: InMemoryPvpRoomService(server, 'me')),
          size: size,
          scale: scale,
        );
        for (final k in ['pvp-together-1v1', 'pvp-tournament-open']) {
          expectInside(t, k, size);
        }
        await t.tap(find.byKey(_k('pvp-together-1v1')));
        await t.pumpAndSettle();
        for (final k in ['pvp-way-create', 'pvp-way-join', 'pvp-way-invite']) {
          expectInside(t, k, size);
        }
        await t.tap(find.byKey(_k('pvp-way-create')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        for (final k in [
          'pvp-lobby-settings',
          'pvp-lobby-room',
          'pvp-mode-ranked',
          'pvp-rule-combo',
          'pvp-rule-skills',
          'pvp-time-180',
          'pvp-colors-4',
        ]) {
          expectInside(t, k, size);
        }
        expectApart(t, 'pvp-lobby-settings', 'pvp-lobby-room');
        await t.ensureVisible(find.byKey(_k('pvp-room-create')));
        await t.tap(find.byKey(_k('pvp-room-create')));
        await t.pump();
        await t.pump();
        expect(t.takeException(), isNull);
        expect(find.byKey(_k('pvp-room-code')), findsOneWidget);
      });

      testWidgets('대전 화면 넘침·겹침 없음 · $tag', (t) async {
        late PvpBattleScene scene;
        await t.runAsync(
          () async =>
              scene = await buildPvpBattleScene(rule: PvpBattleRule.skills),
        );
        await pumpApp(
          t,
          LoungePvpBattleScreen(
            controller: scene.me,
            countdown: false,
            autoResult: false,
            previewEffectAlways: true,
            tickInterval: const Duration(hours: 1),
          ),
          size: size,
          scale: scale,
        );
        expect(t.takeException(), isNull);
        const keys = [
          'pvp-my-area',
          'pvp-my-board',
          'pvp-tray',
          'pvp-my-trap-queue',
          'pvp-timer',
          'pvp-score-me',
          'pvp-combo-gauge',
          'pvp-attack-banner',
          'pvp-rival-area',
          'pvp-rival-mini-board',
          'pvp-rival-trap-queue',
          'pvp-settings-open',
          'pvp-skill-gauge',
          'pvp-skill-slot-0',
          'pvp-skill-slot-1',
          'pvp-skill-slot-2',
        ];
        for (final k in keys) {
          expectInside(t, k, size);
        }
        expectApart(t, 'pvp-my-board', 'pvp-tray');
        expectApart(t, 'pvp-my-board', 'pvp-my-trap-queue');
        expectApart(t, 'pvp-tray', 'pvp-timer');
        expectApart(t, 'pvp-timer', 'pvp-combo-gauge');
        expectApart(t, 'pvp-combo-gauge', 'pvp-attack-banner');
        expectApart(t, 'pvp-timer', 'pvp-rival-mini-board');
        expectApart(t, 'pvp-rival-mini-board', 'pvp-rival-stats');
        expectApart(t, 'pvp-rival-mini-board', 'pvp-combo-gauge');
        expectApart(t, 'pvp-skill-panel', 'pvp-tray');
        expectApart(t, 'pvp-skill-slot-0', 'pvp-skill-slot-1');
        expectApart(t, 'pvp-skill-slot-1', 'pvp-skill-slot-2');
        expect(find.byKey(_k('pvp-server-trap-log')), findsNothing);
        expectApart(t, 'pvp-rival-mini-board', 'pvp-rival-trap-queue');
        // 16:9 효율: 내 보드가 화면 높이의 80% 이상, 상대 미니 보드도 보인다.
        final board = rectOf(t, 'pvp-my-board');
        expect(board.height, greaterThanOrEqualTo((size.height - 16) * 0.8));
        expect(board.width, closeTo(board.height, 1));
        expect(
          rectOf(t, 'pvp-rival-mini-board').width,
          greaterThan(size.width * 0.1),
        );
        await t.pumpWidget(const SizedBox());
      });

      testWidgets('결과 화면 넘침 없음 · $tag', (t) async {
        await pumpApp(
          t,
          LoungePvpResultScreen(summary: buildPvpResultSummary()),
          size: size,
          scale: scale,
        );
        expect(t.takeException(), isNull);
        for (final k in [
          'pvp-result-title',
          'pvp-result-me',
          'pvp-result-rival',
          'pvp-result-again',
          'pvp-result-exit',
        ]) {
          expectInside(t, k, size);
        }
        expectApart(t, 'pvp-result-me', 'pvp-result-rival');
      });

      testWidgets('토너먼트 대진표 넘침 없음 · $tag', (t) async {
        late (dynamic, dynamic) scene;
        await t.runAsync(() async => scene = await buildPvpTournamentScene());
        await pumpApp(
          t,
          LoungePvpTournamentScreen(
            settings: scene.$2.settings as PvpMatchSettings,
            myName: '모페학생',
            service: scene.$1,
            initialLobby: scene.$2,
          ),
          size: size,
          scale: scale,
        );
        expect(t.takeException(), isNull);
        expectInside(t, 'pvp-tour-bracket', size);
        for (final s in PvpTournamentSlot.values) {
          expectInside(t, 'pvp-tour-match-${s.name}', size);
        }
        for (var p = 1; p <= 8; p++) {
          expectInside(t, 'pvp-tour-place-$p', size);
        }
      });
    }
  }

  test('대전 타일 WebP 8종이 디코딩되고 256×256이다', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await PvpTileSprites.load();
    expect(PvpTileSprites.ready, isTrue);
    expect(PvpTileSprites.images.length, PvpTileSprites.paths.length);
    for (final e in PvpTileSprites.paths.entries) {
      final img = PvpTileSprites.images[e.key];
      expect(img, isNotNull, reason: e.value);
      expect(img!.width, 256, reason: e.key);
      expect(img.height, 256, reason: e.key);
    }
    expect(PvpTileSprites.imageFor(1), isNotNull);
    expect(PvpTileSprites.imageFor(2), isNotNull);
    expect(PvpTileSprites.imageFor(3), isNotNull);
    expect(PvpTileSprites.imageFor(4), isNotNull);
    expect(PvpTileSprites.imageFor(1, lantern: true), isNotNull);
    expect(PvpTileSprites.imageFor(9), isNotNull);
    expect(PvpTileSprites.imageFor(10), isNotNull);
    expect(PvpTileSprites.imageFor(11), isNotNull);
  });

  // ---------------- 조작 흐름 ----------------
  /// 상대가 초대 코드로 들어온다(준비 버튼은 2명이 모여야 켜진다 → 빈 방에서는 구슬이 나가지 않음).
  Future<void> rivalJoins(
    WidgetTester t,
    PvpMemoryServer server, {
    bool ready = false,
  }) async {
    final code = server.rooms.keys.single;
    await t.runAsync(() async {
      final rival = InMemoryPvpRoomService(server, 'rival');
      await rival.joinByCode(code, displayName: '하린');
      if (ready) await rival.setReady(code, true);
    });
    await t.pump();
    await t.pump();
  }

  testWidgets('빈 방에서는 준비 버튼이 꺼져 있다(혼자서는 구슬이 차감되지 않음)', (t) async {
    final server = PvpMemoryServer(random: math.Random(9));
    await pumpApp(
      t,
      LoungePvpLobbyScreen(service: InMemoryPvpRoomService(server, 'me')),
    );
    await t.tap(find.byKey(_k('pvp-together-1v1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(_k('pvp-way-create')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(_k('pvp-room-create')));
    await t.pump();
    await t.pump();
    final btn = t.widget<ButtonStyleButton>(find.byKey(_k('pvp-ready')));
    expect(btn.onPressed, isNull);
  });

  testWidgets('로비 설정 토글(일반전·5분·4색)이 방 문서에 그대로 저장된다', (t) async {
    final server = PvpMemoryServer(random: math.Random(2));
    await pumpApp(
      t,
      LoungePvpLobbyScreen(service: InMemoryPvpRoomService(server, 'me')),
    );
    await t.tap(find.byKey(_k('pvp-together-1v1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(_k('pvp-way-create')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(_k('pvp-mode-ranked')));
    await t.tap(find.byKey(_k('pvp-time-300')));
    await t.tap(find.byKey(_k('pvp-colors-4')));
    await t.pump();
    await t.tap(find.byKey(_k('pvp-room-create')));
    await t.pump();
    await t.pump();
    final room = server.rooms.values.single;
    expect(room.settings.mode, PvpMatchMode.ranked);
    expect(room.settings.timeLimit, PvpTimeLimit.min5);
    expect(room.settings.colors, PvpColorCount.four);
  });

  testWidgets('친선전: 방 만들기 → 상대 코드 입장·준비 → 내 준비 → 대전 화면 + 3초 카운트다운(구슬 차감 없음)', (
    t,
  ) async {
    final server = PvpMemoryServer(random: math.Random(3));
    final c = await pumpApp(
      t,
      LoungePvpLobbyScreen(service: InMemoryPvpRoomService(server, 'me')),
      orbs: 0,
    );
    await t.tap(find.byKey(_k('pvp-together-1v1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(_k('pvp-way-create')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(_k('pvp-mode-friendly')));
    await t.pump();
    await t.tap(find.byKey(_k('pvp-room-create')));
    await t.pump();
    await t.pump();
    final code = server.rooms.keys.single;
    expect(find.text(code), findsWidgets);
    await t.runAsync(() async {
      final rival = InMemoryPvpRoomService(server, 'rival');
      await rival.joinByCode(code, displayName: '하린');
      await rival.setReady(code, true);
    });
    await t.pump();
    await t.pump();
    await t.ensureVisible(find.byKey(_k('pvp-ready')));
    await t.tap(find.byKey(_k('pvp-ready')));
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(server.rooms[code]!.status, PvpRoomStatus.playing);
    expect(find.byKey(_k('pvp-my-board')), findsOneWidget);
    expect(find.byKey(_k('pvp-countdown')), findsOneWidget);
    expect(find.byKey(_k('pvp-trap-history')), findsNothing);
    expect(find.byKey(_k('pvp-settings-open')), findsOneWidget);
    expect(find.byKey(_k('pvp-combo-only')), findsOneWidget);
    expect(find.byKey(_k('pvp-skill-slot-2')), findsNothing);
    await t.pump(const Duration(seconds: 3));
    expect(find.byKey(_k('pvp-countdown')), findsNothing);
    expect(c.read(horongOrbControllerProvider).balance, 0);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('일반전: 구슬 0개면 준비를 누를 때 부족 안내가 뜨고 준비되지 않는다', (t) async {
    final server = PvpMemoryServer(random: math.Random(4));
    await pumpApp(
      t,
      LoungePvpLobbyScreen(service: InMemoryPvpRoomService(server, 'me')),
      orbs: 0,
    );
    await t.tap(find.byKey(_k('pvp-together-1v1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(_k('pvp-way-create')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(_k('pvp-mode-ranked')));
    await t.pump();
    await t.tap(find.byKey(_k('pvp-room-create')));
    await t.pump();
    await t.pump();
    await rivalJoins(t, server);
    await t.ensureVisible(find.byKey(_k('pvp-ready')));
    await t.tap(find.byKey(_k('pvp-ready')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(server.rooms.values.single.host.ready, isFalse);
  });

  testWidgets('일반전: 구슬 1개가 준비 때 차감되고, 개발자 계정은 무료', (t) async {
    for (final admin in [false, true]) {
      final server = PvpMemoryServer(random: math.Random(5));
      final c = await pumpApp(
        t,
        LoungePvpLobbyScreen(service: InMemoryPvpRoomService(server, 'me')),
        admin: admin,
      );
      await t.tap(find.byKey(_k('pvp-together-1v1')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(_k('pvp-way-create')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(_k('pvp-mode-ranked')));
      await t.pump();
      await t.tap(find.byKey(_k('pvp-room-create')));
      await t.pump();
      await t.pump();
      await rivalJoins(t, server, ready: false);
      await t.ensureVisible(find.byKey(_k('pvp-ready')));
      await t.tap(find.byKey(_k('pvp-ready')));
      await t.pump();
      await t.pump();
      expect(server.rooms.values.single.host.ready, isTrue);
      expect(
        c.read(horongOrbControllerProvider).balance,
        admin ? 5 : 4,
        reason: 'admin=$admin',
      );
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('초대 코드로 입장(소문자·공백도 정리)', (t) async {
    final server = PvpMemoryServer(random: math.Random(6));
    late String code;
    await t.runAsync(() async {
      final host = InMemoryPvpRoomService(server, 'host');
      code = (await host.createRoom(
        settings: const PvpMatchSettings(),
        displayName: '하린',
      )).code;
    });
    await pumpApp(
      t,
      LoungePvpLobbyScreen(service: InMemoryPvpRoomService(server, 'me')),
    );
    await t.tap(find.byKey(_k('pvp-together-1v1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(_k('pvp-way-join')));
    await t.pumpAndSettle();
    await t.enterText(
      find.byKey(_k('pvp-code-field')),
      ' ${code.toLowerCase()} ',
    );
    await t.tap(find.byKey(_k('pvp-code-join')));
    await t.pump();
    await t.pump();
    expect(server.rooms[code]!.guest?.uid, 'me');
    expect(find.byKey(_k('pvp-slot-guest')), findsOneWidget);
  });

  testWidgets('AI 연습 로비에서 공용 대전 배치가 열리고 설정 창을 닫을 수 있다', (t) async {
    await pumpApp(t, const LoungePvpLobbyScreen(
      initialSettings: PvpMatchSettings(mode: PvpMatchMode.practiceAi),
    ), orbs: 0);
    await t.ensureVisible(find.byKey(_k('pvp-practice-start')));
    await t.tap(find.byKey(_k('pvp-practice-start')));
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(_k('pvp-combo-only')), findsOneWidget);
    expect(find.byKey(_k('pvp-skill-slot-2')), findsNothing);
    expect(find.byKey(_k('pvp-server-trap-log')), findsNothing);
    await t.pump(const Duration(seconds: 3));
    expect(find.byKey(_k('pvp-trap-history')), findsNothing);
    await t.tap(find.byKey(_k('pvp-settings-open')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 250));
    expect(find.byKey(_k('pvp-settings-dialog')), findsOneWidget);
    await t.tap(find.byKey(_k('pvp-settings-close')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 250));
    expect(find.byKey(_k('pvp-settings-dialog')), findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('호롱이 빠른 시작에서 스킬전 직접 선택', (t) async {
    await pumpApp(t, const LoungePvpLobbyScreen(
      initialSettings: PvpMatchSettings(mode: PvpMatchMode.practiceAi),
    ), orbs: 0);
    await t.ensureVisible(find.byKey(_k('pvp-rule-skills')));
    await t.tap(find.byKey(_k('pvp-rule-skills')));
    await t.pump();
    await t.ensureVisible(find.byKey(_k('pvp-practice-start')));
    await t.tap(find.byKey(_k('pvp-practice-start')));
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    final battle = t.widget<LoungePvpBattleScreen>(
      find.byType(LoungePvpBattleScreen),
    );
    expect(battle.controller.settings.rule, PvpBattleRule.skills);
    expect(battle.controller.board.equippedSkills.length, 3);
    expect(find.byKey(_k('pvp-skill-slot-2')), findsOneWidget);
    expect(find.byKey(_k('pvp-combo-only')), findsNothing);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('콤보가 끊기면 실제 전송만 짧게 표시하고 기록은 따로 연다', (t) async {
    final s = await practice(t);
    final b = s.controller.board;
    b.combo = 2;
    b.chainAttack = b.stats.attackFor(b.combo);
    b.hand[0] = pvpOne(1);
    await pumpApp(
      t,
      LoungePvpBattleScreen(
        controller: s.controller,
        countdown: false,
        autoResult: false,
      ),
    );
    expect(find.text('2 COMBO'), findsOneWidget);
    expect(find.byKey(_k('pvp-attack-banner')), findsNothing);
    await t.tap(find.byKey(_k('pvp-hand-0')));
    await t.pump();
    final board = rectOf(t, 'pvp-my-board');
    await t.tapAt(board.topLeft + Offset(board.width / 16, board.height / 16));
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(b.combo, 0);
    expect(find.text('콤보 대기'), findsOneWidget);
    expect(find.text('전송 1'), findsOneWidget);
    expect(find.byKey(_k('pvp-server-trap-log')), findsNothing);
    await t.pump(const Duration(seconds: 2));
    await t.pump(const Duration(milliseconds: 180));
    expect(find.byKey(_k('pvp-attack-banner')), findsNothing);
    expect(find.byKey(_k('pvp-trap-history')), findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('BGM·효과음 토글은 서로 따로 켜고 끈다', (t) async {
    final s = await practice(t);
    final c = await pumpApp(
      t,
      LoungePvpBattleScreen(
        controller: s.controller,
        countdown: false,
        autoResult: false,
      ),
    );
    final bgm0 = c.read(backgroundMusicEnabledProvider);
    final sfx0 = c.read(soundEffectsEnabledProvider);
    await t.tap(find.byKey(_k('pvp-settings-open')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 250));
    await t.tap(find.byKey(_k('pvp-bgm-toggle')));
    await t.pump();
    expect(c.read(backgroundMusicEnabledProvider), !bgm0);
    expect(c.read(soundEffectsEnabledProvider), sfx0);
    await t.tap(find.byKey(_k('pvp-sfx-toggle')));
    await t.pump();
    expect(c.read(soundEffectsEnabledProvider), !sfx0);
    expect(c.read(backgroundMusicEnabledProvider), !bgm0);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('탭 배치: 손패 선택 → 칸 누르면 놓인다', (t) async {
    final s = await practice(t);
    final b = s.controller.board;
    await pumpApp(
      t,
      LoungePvpBattleScreen(
        controller: s.controller,
        countdown: false,
        autoResult: false,
      ),
    );
    b.hand[0] = pvpOne(1);
    await t.tap(find.byKey(_k('pvp-hand-0')));
    await t.pump();
    final board = rectOf(t, 'pvp-my-board');
    final cell = board.width / 8;
    await t.tapAt(board.topLeft + Offset(cell * 2.5, cell * 5.5));
    await t.pump();
    await t.pump();
    expect(b.placements, 1);
    expect(b.boardSnapshot[5][2], 1);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('드래그 배치: 손패를 끌어 보드에 놓는다', (t) async {
    final s = await practice(t);
    final b = s.controller.board;
    b.hand[1] = pvpOne(2);
    await pumpApp(
      t,
      LoungePvpBattleScreen(
        controller: s.controller,
        countdown: false,
        autoResult: false,
      ),
    );
    final board = rectOf(t, 'pvp-my-board');
    final cell = board.width / 8;
    final from = t.getCenter(find.byKey(_k('pvp-hand-1')));
    // 끌어 놓은 조각의 왼쪽 위 모서리가 가장 가까운 칸으로 맞춰진다.
    final to = board.topLeft + Offset(cell * 6.5, cell * 3.5);
    final g = await t.startGesture(from);
    await t.pump();
    await g.moveBy(const Offset(0, -20));
    await t.pump();
    await g.moveTo(to);
    await t.pump();
    await g.up();
    await t.pump();
    await t.pump();
    expect(b.placements, 1);
    expect(b.boardSnapshot[3][6], 2);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('3분이 지나면 시간 종료로 결과 화면이 뜬다', (t) async {
    final s = await practice(t);
    await pumpApp(
      t,
      LoungePvpBattleScreen(
        controller: s.controller,
        ai: s.ai,
        countdown: false,
        tickInterval: const Duration(seconds: 1),
        aiInterval: const Duration(hours: 1),
      ),
    );
    for (var i = 0; i < 179; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    await t.tap(find.byKey(_k('pvp-settings-open')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 250));
    expect(find.byKey(_k('pvp-settings-dialog')), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byKey(_k('pvp-settings-dialog')), findsNothing);
    expect(
      find.byType(LoungePvpBattleScreen, skipOffstage: false),
      findsNothing,
    );
    expect(s.controller.finished, isTrue);
    expect(find.byKey(_k('pvp-result-title')), findsOneWidget);
    expect(find.byKey(_k('pvp-result-reason')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('블록게임 허브의 대전모드 버튼이 로비를 연다', (t) async {
    await pumpApp(t, const LoungeScreen(), size: const Size(1280, 720));
    await t.pump(const Duration(milliseconds: 300));
    final btn = find.byKey(_k('lounge-block-pvp-open'));
    expect(btn, findsOneWidget);
    await t.ensureVisible(btn);
    await t.tap(btn);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(LoungePvpLobbyScreen), findsOneWidget);
    expect(find.byKey(_k('pvp-step-together')), findsOneWidget);
  });

  testWidgets('토너먼트(오프라인): AI로 8명 채우기 → 시작 → 다른 경기 모의 진행', (t) async {
    await pumpApp(
      t,
      const LoungePvpTournamentScreen(
        settings: PvpMatchSettings(),
        myName: '모페학생',
      ),
    );
    await t.pump();
    await t.pump();
    expect(find.byKey(_k('pvp-tour-waiting')), findsOneWidget);
    await t.tap(find.byKey(_k('pvp-tour-fill-ai')));
    for (var i = 0; i < 10; i++) {
      await t.pump();
    }
    await t.tap(find.byKey(_k('pvp-tour-start')));
    for (var i = 0; i < 5; i++) {
      await t.pump();
    }
    expect(find.byKey(_k('pvp-tour-bracket')), findsOneWidget);
    expect(find.byKey(_k('pvp-tour-match-r1m1')), findsOneWidget);
    await t.runAsync(() async {
      await t.tap(find.byKey(_k('pvp-tour-sim')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    for (var i = 0; i < 5; i++) {
      await t.pump();
    }
    expect(t.takeException(), isNull);
    // 내 경기만 남는다.
    expect(find.byKey(_k('pvp-tour-play')), findsOneWidget);
  });
}
