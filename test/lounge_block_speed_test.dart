import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/lounge/presentation/lounge_screen.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_game_screen.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_free_plays.dart';

List<List<int>> _board() => List.generate(8, (_) => List.filled(8, 0));

LoungeBlockPiece _tile(int color) => LoungeBlockPiece(
  cells: const [LoungeBlockPos(0, 0)],
  colors: [color],
  lanterns: const [false],
);

class _MaxRandom implements math.Random {
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0.5;
  @override
  int nextInt(int max) => max - 1;
}

LoungeBlockEngine _clean(LoungeBlockSpeedRun speed) =>
    LoungeBlockEngine.fromState(
      board: _board()..[0].setRange(0, 3, [1, 1, 1]),
      hand: [_tile(1), _tile(2), _tile(3)],
      random: _MaxRandom(),
      speed: speed,
    );

void main() {
  const initial = 55000;
  for (final (ms, count, multiplier) in [
    (0, 3, 1),
    (89999, 3, 1),
    (90000, 4, 1),
    (149999, 4, 1),
    (150000, 5, 2),
    (179999, 5, 2),
  ]) {
    test('speed clean: ${ms}ms uses $count colors and ×$multiplier once', () {
      final clock = LoungeBlockSpeedRun.fromElapsed(
        () => Duration(milliseconds: ms),
      );
      final engine = _clean(clock)..score = initial;
      final result = engine.place(0, 3, 0)!;
      expect(result.cleanBonus, count * 1000 * multiplier);
      expect(result.steps.single.points, 400 * multiplier);
      expect(result.gained, (400 + count * 1000) * multiplier);
      expect(engine.score, initial + result.gained);
      expect(engine.hand[0].colors.toSet(), {count});
      expect(engine.place(1, 7, 7)!.gained, 0);
      expect(engine.score, initial + result.gained);
    });
  }

  test('phase change leaves already drawn pieces intact', () {
    var elapsed = Duration.zero;
    final engine = _clean(LoungeBlockSpeedRun.fromElapsed(() => elapsed));
    final prior = [...engine.hand];
    elapsed = const Duration(seconds: 90);
    expect(engine.hand, prior);
    expect(engine.place(0, 3, 0), isNotNull);
    expect(engine.hand[0].colors.toSet(), {4});
    expect(engine.hand[1], same(prior[1]));
  });

  test('180 seconds stop mutations even before a render or timer tick', () {
    var elapsed = const Duration(microseconds: 179999999);
    final clock = LoungeBlockSpeedRun.fromElapsed(() => elapsed);
    final engine = _clean(clock)..skillCharge = LoungeSkillRules.stageSize;
    expect(clock.remainingSeconds, 1);
    expect(engine.gameOver, false);
    elapsed = const Duration(seconds: 180);
    expect(clock.remainingSeconds, 0);
    expect(engine.gameOver, true);
    final hand = [...engine.hand];
    final board = engine.boardSnapshot;
    engine.rotateHand(0);
    expect(engine.hand, hand);
    expect(engine.place(0, 3, 0), isNull);
    expect(engine.shuffleHand(), false);
    expect(
      engine.castSkill(LoungeSkillKind.red, target: const LoungeBlockPos(0, 0)),
      isNull,
    );
    expect(engine.boardSnapshot, board);
    expect(engine.score, 0);
    expect(engine.turns, 0);
  });

  test('skill delta doubles once in final rush without a clean award', () {
    LoungeBlockEngine build(int second) => LoungeBlockEngine.fromState(
      board: _board()..[0][0] = 1,
      hand: [_tile(1), _tile(2), _tile(3)],
      speed: LoungeBlockSpeedRun.fromElapsed(() => Duration(seconds: second)),
      skillCharge: LoungeSkillRules.stageSize,
    )..score = 17;
    final normal = build(149);
    final rush = build(150);
    final a = normal.castSkill(
      LoungeSkillKind.red,
      target: const LoungeBlockPos(0, 0),
    )!;
    final b = rush.castSkill(
      LoungeSkillKind.red,
      target: const LoungeBlockPos(0, 0),
    )!;
    expect(a.gained, greaterThan(0));
    expect(b.gained, a.gained * 2);
    expect(rush.score, 17 + a.gained * 2);
    expect(rush.skillCharge, normal.skillCharge);
    expect(rush.boardSnapshot, normal.boardSnapshot);
    expect(b.gained, lessThan(3000));
  });

  Future<SharedPreferences> setup(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: '{"balance":2}',
      StorageKeys.loungeBlockFreePlaysUsed: kLoungeBlockInitialFreePlays,
    });
    return SharedPreferences.getInstance();
  }

  Widget app(SharedPreferences prefs, Widget home) => ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      loungeBlockRemoteRankingProvider.overrideWithValue(null),
      loungeBlockSignedInUidProvider.overrideWithValue(null),
    ],
    child: MaterialApp(
      theme: ThemeData(splashFactory: InkRipple.splashFactory),
      home: home,
    ),
  );

  testWidgets(
    'lounge opens separate Speed mode with one standard admission charge',
    (tester) async {
      final prefs = await setup(tester);
      await tester.pumpWidget(app(prefs, const LoungeScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-block-solo-open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lounge-block-start')), findsOneWidget);
      final speedButton = find.byKey(const ValueKey('lounge-block-speed-open'));
      await tester.ensureVisible(speedButton);
      await tester.tap(speedButton);
      await tester.pumpAndSettle();
      expect(find.text('스피드 · 3:00 · 3색 · ×1'), findsOneWidget);
      expect(HorongOrbRepository(prefs).load().balance, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Speed shows thresholds and timeout; no normal ranking submission',
    (tester) async {
      final prefs = await setup(tester);
      var elapsed = Duration.zero;
      final engine = _clean(LoungeBlockSpeedRun.fromElapsed(() => elapsed));
      await tester.pumpWidget(
        app(prefs, LoungeBlockGameScreen(engine: engine)),
      );
      await tester.pumpAndSettle();
      expect(find.text('스피드 · 3:00 · 3색 · ×1'), findsOneWidget);
      elapsed = const Duration(seconds: 90);
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text('스피드 · 1:30 · 4색 · ×1'), findsOneWidget);
      elapsed = const Duration(seconds: 150);
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text('스피드 · 0:30 · 5색 · ×2'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lounge-cell-3-0')));
      await tester.pump();
      expect(engine.score, 10800);
      elapsed = const Duration(seconds: 180);
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text('스피드 · 시간 종료!'), findsOneWidget);
      expect(find.text('10,800점'), findsOneWidget);
      expect(find.text('스피드 점수는 일반 랭킹에 반영되지 않아요.'), findsOneWidget);
      expect(find.byKey(const ValueKey('lounge-game-ranking')), findsNothing);
      expect(prefs.getString(StorageKeys.loungeBlockRankingV1), isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
