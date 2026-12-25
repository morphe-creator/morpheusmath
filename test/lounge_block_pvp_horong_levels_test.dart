// 「호롱이와 대결」 Lv.1~10: 파라미터 단조성 · Lv.8 = 기존 AI · 실력 시뮬레이션 · 순차 해금/최초 보상 1회 · 로비/결과 화면.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_entry.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_horong_progress.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_ai_levels.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_board.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_match.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_battle_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_launch.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_lobby_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_result_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_tile_sprites.dart';

import 'lounge_block_pvp_scenes.dart';

ValueKey<String> _k(String s) => ValueKey(s);

/// 실제 대전처럼 각 단계가 자기 배치 간격([PvpHorongLevel.interval])마다 한 수씩 두며
/// 함정을 주고받는 [seconds]초 모의 경기(같은 손패 순서).
({int a, int b, bool aKo, bool bKo}) _timedDuel(
  PvpHorongLevel la,
  PvpHorongLevel lb,
  int seed, {
  int seconds = 180,
}) {
  final a = LoungePvpBoard(
    colorCount: 3,
    stats: PvpPlayerStats.friendlyStandard,
    random: math.Random(seed),
  );
  final b = LoungePvpBoard(
    colorCount: 3,
    stats: PvpPlayerStats.friendlyStandard,
    random: math.Random(seed),
  );
  final ra = math.Random(seed * 7 + 1);
  final rb = math.Random(seed * 7 + 2);
  var seq = 0;
  void play(
    LoungePvpBoard me,
    LoungePvpBoard other,
    PvpHorongLevel lv,
    math.Random rnd,
    String tag,
  ) {
    if (me.ko) return;
    final m = pvpHorongChooseMove(me, rnd, lv);
    if (m == null) {
      me.shuffleHand();
      return;
    }
    for (var i = 0; i < m.$2; i++) {
      me.rotateHand(m.$1);
    }
    final r = me.place(m.$1, m.$3, m.$4);
    if (r != null && r.outgoing.isNotEmpty) {
      other.receive(
        PvpIncomingTrap(
          packetId: '$tag-${++seq}',
          tiles: r.outgoing,
          combo: r.endedCombo,
        ),
      );
    }
  }

  const tick = 250;
  var accA = 0;
  var accB = 0;
  for (var t = 0; t < seconds * 1000 && !a.ko && !b.ko; t += tick) {
    accA += tick;
    accB += tick;
    if (accA >= la.intervalMs) {
      accA -= la.intervalMs;
      play(a, b, la, ra, 'a');
    }
    if (accB >= lb.intervalMs) {
      accB -= lb.intervalMs;
      play(b, a, lb, rb, 'b');
    }
  }
  return (a: a.score, b: b.score, aKo: a.ko, bKo: b.ko);
}

/// 혼자 [moves]수 두었을 때의 정확도 지표: 깨지 못한 배치 수 · 보낸 공격량.
({double miss, double attack}) _accuracy(
  PvpHorongLevel lv, {
  int seeds = 12,
  int moves = 60,
}) {
  var miss = 0;
  var attack = 0;
  for (var seed = 1; seed <= seeds; seed++) {
    final b = LoungePvpBoard(
      colorCount: 3,
      stats: PvpPlayerStats.friendlyStandard,
      random: math.Random(seed),
    );
    final rnd = math.Random(seed + 99);
    for (var i = 0; i < moves && !b.ko; i++) {
      final m = pvpHorongChooseMove(b, rnd, lv);
      if (m == null) {
        b.shuffleHand();
        continue;
      }
      for (var r = 0; r < m.$2; r++) {
        b.rotateHand(m.$1);
      }
      final res = b.place(m.$1, m.$3, m.$4);
      if (res == null) continue;
      if (!res.cleared) miss++;
      attack += res.attack;
    }
  }
  return (miss: miss / seeds, attack: attack / seeds);
}

bool _wins(({int a, int b, bool aKo, bool bKo}) r) =>
    pvpJudge(myScore: r.a, oppScore: r.b, myKo: r.aKo, oppKo: r.bKo) ==
    PvpOutcome.win;

void main() {
  group('Lv.1~10 정의', () {
    test('10단계 · 속도는 점점 빠르고 skill은 점점 높다', () {
      expect(pvpHorongLevels, hasLength(10));
      for (var i = 0; i < 10; i++) {
        expect(pvpHorongLevels[i].level, i + 1);
        expect(pvpHorongLevel(i + 1), same(pvpHorongLevels[i]));
        expect(pvpHorongLevels[i].displayName, '호롱 Lv.${i + 1}');
        expect(pvpHorongLevels[i].intro, isNotEmpty);
      }
      for (var i = 1; i < 10; i++) {
        expect(
          pvpHorongLevels[i].intervalMs,
          lessThan(pvpHorongLevels[i - 1].intervalMs),
        );
        expect(
          pvpHorongLevels[i].skill,
          greaterThan(pvpHorongLevels[i - 1].skill),
        );
        expect(
          pvpHorongLevels[i].blunderChance,
          lessThanOrEqualTo(pvpHorongLevels[i - 1].blunderChance),
        );
      }
      expect(pvpHorongLevels.map((l) => l.intervalMs), [
        3500,
        3000,
        2750,
        2500,
        2250,
        2000,
        1750,
        1500,
        1100,
        800,
      ]);
      expect(pvpHorongLevel(0).level, 1);
      expect(pvpHorongLevel(99).level, 10);
    });

    test('Lv.8 = 기존 AI(1500ms · skill 0.7 · 기존 평가식)', () {
      final lv8 = pvpHorongLevel(8);
      expect(lv8.intervalMs, 1500);
      expect(lv8.skill, 0.7);
      expect(lv8.blunderChance, 0);
      expect(lv8.pick, PvpHorongPick.classic);
      for (var seed = 1; seed <= 12; seed++) {
        final board = LoungePvpBoard(colorCount: 3, random: math.Random(seed));
        for (var i = 0; i < 8; i++) {
          final a = pvpHorongChooseMove(board, math.Random(seed * 31 + i), lv8);
          final b = pvpAiChooseMove(
            board,
            math.Random(seed * 31 + i),
            skill: 0.7,
          );
          expect(a, b);
          if (a == null) break;
          for (var r = 0; r < a.$2; r++) {
            board.rotateHand(a.$1);
          }
          board.place(a.$1, a.$3, a.$4);
        }
      }
    });

    test('최초 클리어 보상: Lv.1~7 별빛 파편, Lv.8~10 호롱의 구슬', () {
      expect(
        [
          for (final l in pvpHorongLevels.take(7))
            (l.rewardKind, l.rewardAmount),
        ],
        [
          for (final n in [2, 3, 4, 5, 6, 8, 10])
            (PvpHorongRewardKind.shard, n),
        ],
      );
      expect(
        [
          for (final l in pvpHorongLevels.skip(7))
            (l.rewardKind, l.rewardAmount),
        ],
        [
          for (final n in [1, 2, 3]) (PvpHorongRewardKind.orb, n),
        ],
      );
    });

    test('기존 진입(단계 없음)은 그대로 · 단계가 있으면 이름·속도·skill을 단계 값으로', () async {
      final legacy = await createPvpPracticeMatch(
        settings: const PvpMatchSettings(mode: PvpMatchMode.practiceAi),
        myName: '나',
        seed: 3,
      );
      expect(legacy.ai.horongLevel, isNull);
      expect(legacy.ai.skill, 0.7);
      expect(legacy.controller.opponentName, '호롱 AI');
      expect(legacy.aiInterval, const Duration(milliseconds: 1500));
      final s = await createPvpPracticeMatch(
        settings: const PvpMatchSettings(mode: PvpMatchMode.practiceAi),
        myName: '나',
        seed: 3,
        horongLevel: pvpHorongLevel(9),
      );
      expect(s.ai.horongLevel?.level, 9);
      expect(s.ai.skill, 0.9);
      expect(s.controller.opponentName, '호롱 Lv.9');
      expect(s.aiInterval, const Duration(milliseconds: 1100));
      expect(PvpMatchMode.practiceAi.label, '호롱이와 대결');
      expect(pvpEntryCost(PvpMatchMode.practiceAi), 0);
    });
  });

  group('실력 시뮬레이션', () {
    test('정확도: Lv.9~10은 Lv.1~3보다 깨지 못한 배치가 적고 공격을 더 많이 보낸다', () {
      final acc = {
        for (final l in [1, 2, 3, 8, 9, 10]) l: _accuracy(pvpHorongLevel(l)),
      };
      // ignore: avoid_print
      print(
        'horong accuracy(60수 평균): ${{for (final e in acc.entries) 'Lv.${e.key}': '빗나감 ${e.value.miss.toStringAsFixed(1)} · 공격 ${e.value.attack.toStringAsFixed(1)}'}}',
      );
      double avg(
        List<int> ls,
        double Function(({double miss, double attack})) f,
      ) => ls.map((l) => f(acc[l]!)).reduce((x, y) => x + y) / ls.length;
      expect(
        avg([9, 10], (a) => a.miss),
        lessThan(avg([1, 2, 3], (a) => a.miss)),
      );
      expect(
        avg([9, 10], (a) => a.attack),
        greaterThan(avg([1, 2, 3], (a) => a.attack)),
      );
      expect(acc[10]!.miss, lessThan(acc[1]!.miss));
    });

    test('실제 속도 3분 맞대결 승률: 높은 단계가 낮은 단계를 이긴다', () {
      for (final (hi, lo) in [(10, 1), (10, 3), (9, 2), (8, 1), (8, 3)]) {
        var w = 0;
        const games = 8;
        for (var seed = 1; seed <= games; seed++) {
          // 자리(a/b)를 번갈아 바꿔 치우침을 없앤다.
          if (seed.isEven) {
            if (_wins(_timedDuel(pvpHorongLevel(hi), pvpHorongLevel(lo), seed)))
              w++;
          } else {
            final r = _timedDuel(pvpHorongLevel(lo), pvpHorongLevel(hi), seed);
            if (pvpJudge(
                  myScore: r.b,
                  oppScore: r.a,
                  myKo: r.bKo,
                  oppKo: r.aKo,
                ) ==
                PvpOutcome.win)
              w++;
          }
        }
        // ignore: avoid_print
        print('horong 3분 대결 Lv.$hi vs Lv.$lo: $w/$games 승');
        expect(
          w / games,
          greaterThanOrEqualTo(0.875),
          reason: 'Lv.$hi vs Lv.$lo',
        );
      }
    });

    test('Lv.10 한 수 계산은 배치 간격보다 훨씬 짧다', () {
      final b = LoungePvpBoard(
        colorCount: 4,
        stats: PvpPlayerStats.friendlyStandard,
        random: math.Random(3),
      );
      final rnd = math.Random(4);
      final sw = Stopwatch()..start();
      var n = 0;
      for (var i = 0; i < 30 && !b.ko; i++) {
        final m = pvpHorongChooseMove(b, rnd, pvpHorongLevel(10));
        if (m == null) break;
        for (var r = 0; r < m.$2; r++) {
          b.rotateHand(m.$1);
        }
        b.place(m.$1, m.$3, m.$4);
        n++;
      }
      sw.stop();
      final per = sw.elapsedMilliseconds / math.max(1, n);
      // ignore: avoid_print
      print('horong Lv.10 한 수 평균 ${per.toStringAsFixed(1)}ms');
      expect(per, lessThan(200));
    });
  });

  group('진행도 · 최초 보상', () {
    Future<ProviderContainer> container([
      Map<String, Object> init = const {},
    ]) async {
      SharedPreferences.setMockInitialValues(init);
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          horongOrbAdminBypassProvider.overrideWithValue(false),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('순차 해금 · 최초 1회만 보상 · 다시 불러와도 유지', () async {
      final c = await container();
      final ctrl = c.read(pvpHorongProgressProvider.notifier);
      var p = c.read(pvpHorongProgressProvider);
      expect(p.isUnlocked(1), isTrue);
      expect(p.isUnlocked(2), isFalse);
      expect(p.nextChallengeLevel, 1);

      final lose = await ctrl.recordMatch(level: 1, won: false, score: 300);
      expect(lose.won, isFalse);
      expect(lose.rewardGranted, isFalse);
      expect(lose.unlockedLevel, isNull);
      p = c.read(pvpHorongProgressProvider);
      expect(p.isUnlocked(2), isFalse);
      expect(p.bestScoreOf(1), 300);

      final win = await ctrl.recordMatch(level: 1, won: true, score: 500);
      expect(win.firstClear, isTrue);
      expect(win.unlockedLevel, 2);
      expect(win.rewardKind, PvpHorongRewardKind.shard);
      expect(win.rewardAmount, 2);
      expect(c.read(starlightShardControllerProvider).balance, 2);

      final again = await ctrl.recordMatch(level: 1, won: true, score: 400);
      expect(again.firstClear, isFalse);
      expect(again.rewardGranted, isFalse);
      expect(again.rewardAlreadyClaimed, isTrue);
      expect(again.unlockedLevel, isNull);
      expect(c.read(starlightShardControllerProvider).balance, 2);
      expect(c.read(pvpHorongProgressProvider).bestScoreOf(1), 500);

      // 잠긴 단계를 건너뛰어 기록해도 해금 순서는 지킨다(highest만 올라감).
      for (var l = 2; l <= 10; l++) {
        final r = await ctrl.recordMatch(level: l, won: true, score: 100 * l);
        expect(r.rewardGranted, isTrue, reason: 'Lv.$l');
        expect(r.unlockedLevel, l < 10 ? l + 1 : null);
      }
      expect(
        c.read(starlightShardControllerProvider).balance,
        2 + 3 + 4 + 5 + 6 + 8 + 10,
      );
      expect(c.read(horongOrbControllerProvider).balance, 1 + 2 + 3);
      p = c.read(pvpHorongProgressProvider);
      expect(p.highestClearedLevel, 10);
      expect(p.nextChallengeLevel, 10);
      expect(p.claimedRewardLevels, {for (var l = 1; l <= 10; l++) l});

      // 다시 이겨도 보상은 늘지 않는다.
      for (var l = 1; l <= 10; l++) {
        expect(
          (await ctrl.recordMatch(level: l, won: true, score: 1)).rewardGranted,
          isFalse,
        );
      }
      expect(c.read(horongOrbControllerProvider).balance, 6);

      final saved = (await SharedPreferences.getInstance()).getString(
        pvpHorongProgressPrefsKey,
      )!;
      final reloaded = PvpHorongProgress.fromMap(jsonDecode(saved));
      expect(reloaded.highestClearedLevel, 10);
      expect(reloaded.bestScoreOf(1), 500);
      expect(reloaded.claimedRewardLevels.length, 10);
    });

    test('같은 승리를 동시에 두 번 기록해도 보상은 한 번', () async {
      final c = await container({
        pvpHorongProgressPrefsKey: jsonEncode({
          'highest': 7,
          'claimed': [1, 2, 3, 4, 5, 6, 7],
        }),
      });
      final ctrl = c.read(pvpHorongProgressProvider.notifier);
      final rs = await Future.wait([
        ctrl.recordMatch(level: 8, won: true, score: 10),
        ctrl.recordMatch(level: 8, won: true, score: 10),
      ]);
      expect(rs.where((r) => r.rewardGranted), hasLength(1));
      expect(c.read(horongOrbControllerProvider).balance, 1);
    });

    test('지갑에 이미 같은 보상 키가 있으면 다시 주지 않는다', () async {
      final c = await container({
        StorageKeys.horongOrbWallet: jsonEncode({
          'balance': 0,
          'claimed': [pvpHorongRewardKey(9)],
        }),
        pvpHorongProgressPrefsKey: jsonEncode({'highest': 8}),
      });
      final r = await c
          .read(pvpHorongProgressProvider.notifier)
          .recordMatch(level: 9, won: true, score: 1);
      expect(r.rewardGranted, isFalse);
      expect(c.read(horongOrbControllerProvider).balance, 0);
    });
  });

  group('화면', () {
    Future<ProviderContainer> pumpApp(
      WidgetTester t,
      Widget home, {
      Map<String, Object> prefs = const {},
      Size size = const Size(1280, 720),
      double scale = 1,
    }) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.runAsync(PvpTileSprites.load);
      SharedPreferences.setMockInitialValues({
        StorageKeys.customDisplayName: '모페학생',
        ...prefs,
      });
      final sp = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          loungeBlockRemoteRankingProvider.overrideWithValue(null),
          loungeBlockSignedInUidProvider.overrideWithValue(null),
          pvpOnlineRoomServiceProvider.overrideWithValue(null),
          horongOrbAdminBypassProvider.overrideWithValue(false),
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

    for (final (size, scale) in [
      (const Size(1280, 720), 1.0),
      (const Size(800, 360), 1.3),
    ]) {
      testWidgets(
        '로비: Lv.1~10 격자 · 잠김 · 넘침 없음 · ${size.width.toInt()} ${scale}x',
        (t) async {
          await pumpApp(
            t,
            const LoungePvpLobbyScreen(
              initialSettings: PvpMatchSettings(mode: PvpMatchMode.practiceAi),
            ),
            size: size,
            scale: scale,
          );
          expect(t.takeException(), isNull);
          for (var l = 1; l <= 10; l++) {
            expect(find.byKey(_k('pvp-horong-lv-$l')), findsOneWidget);
          }
          expect(find.text('최고 Lv.-'), findsOneWidget);
          expect(find.text('호롱 Lv.1 콤보전 도전 (무료)'), findsOneWidget);
          expect(find.textContaining('별빛 파편 2개 · 미수령'), findsOneWidget);
          // 잠긴 Lv.2를 눌러도 선택은 Lv.1 그대로.
          await t.ensureVisible(find.byKey(_k('pvp-horong-lv-2')));
          await t.tap(find.byKey(_k('pvp-horong-lv-2')));
          await t.pump();
          expect(find.text('호롱 Lv.1 콤보전 도전 (무료)'), findsOneWidget);
          expect(find.text('호롱이와 대결'), findsWidgets);
        },
      );
    }

    testWidgets('로비: 깬 단계 다음까지 열리고 골라서 도전 시작 → 상대 이름 「호롱 Lv.N」', (t) async {
      await pumpApp(
        t,
        const LoungePvpLobbyScreen(
          initialSettings: PvpMatchSettings(mode: PvpMatchMode.practiceAi),
        ),
        prefs: {
          pvpHorongProgressPrefsKey: jsonEncode({
            'highest': 3,
            'claimed': [1, 2, 3],
          }),
        },
      );
      expect(find.text('최고 Lv.3'), findsOneWidget);
      // 기본 선택 = 지금 도전할 Lv.4.
      expect(find.text('호롱 Lv.4 콤보전 도전 (무료)'), findsOneWidget);
      await t.ensureVisible(find.byKey(_k('pvp-horong-lv-2')));
      await t.tap(find.byKey(_k('pvp-horong-lv-2')));
      await t.pump();
      expect(find.text('호롱 Lv.2 콤보전 도전 (무료)'), findsOneWidget);
      expect(find.textContaining('수령 완료'), findsOneWidget);
      await t.tap(find.byKey(_k('pvp-horong-lv-5')));
      await t.pump();
      expect(
        find.text('호롱 Lv.2 콤보전 도전 (무료)'),
        findsOneWidget,
        reason: 'Lv.5는 잠김',
      );
      await t.tap(find.byKey(_k('pvp-horong-lv-4')));
      await t.pump();
      await t.ensureVisible(find.byKey(_k('pvp-rule-skills')));
      await t.tap(find.byKey(_k('pvp-rule-skills')));
      await t.pump();
      await t.ensureVisible(find.byKey(_k('pvp-practice-start')));
      await t.tap(find.byKey(_k('pvp-practice-start')));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(find.byKey(_k('pvp-my-board')), findsOneWidget);
      expect(find.text('호롱 Lv.4'), findsWidgets);
      expect(
        t
            .widget<LoungePvpBattleScreen>(find.byType(LoungePvpBattleScreen))
            .controller
            .settings
            .rule,
        PvpBattleRule.skills,
      );
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });

    for (final (size, scale) in [
      (const Size(1280, 720), 1.0),
      (const Size(800, 360), 1.3),
    ]) {
      testWidgets(
        '결과: 해금·최초 보상 안내와 「다음 단계」 버튼 · ${size.width.toInt()} ${scale}x',
        (t) async {
          await pumpApp(
            t,
            LoungePvpResultScreen(
              summary: buildPvpResultSummary(),
              horongLevel: pvpHorongLevel(3),
              horongRecord: const PvpHorongMatchRecord(
                level: 3,
                won: true,
                firstClear: true,
                newBest: true,
                unlockedLevel: 4,
                rewardKind: PvpHorongRewardKind.shard,
                rewardAmount: 4,
              ),
            ),
            size: size,
            scale: scale,
          );
          expect(t.takeException(), isNull);
          expect(find.text('다음 단계(Lv.4) 도전'), findsOneWidget);
          expect(find.text('Lv.4 열림'), findsOneWidget);
          expect(find.text('최초 클리어 보상 · 별빛 파편 4개 받음'), findsOneWidget);
          final screen = Offset.zero & size;
          for (final k in [
            'pvp-result-again',
            'pvp-result-next',
            'pvp-result-exit',
            'pvp-result-horong-reward',
          ]) {
            final r = t.getRect(find.byKey(_k(k)));
            expect(
              screen.inflate(0.5).contains(r.topLeft) &&
                  screen.inflate(0.5).contains(r.bottomRight),
              isTrue,
              reason: k,
            );
          }
        },
      );
    }

    testWidgets('결과: 진 판이나 Lv.10 승리에는 「다음 단계」가 없다', (t) async {
      await pumpApp(
        t,
        LoungePvpResultScreen(
          summary: buildPvpResultSummary(),
          horongLevel: pvpHorongLevel(10),
          horongRecord: const PvpHorongMatchRecord(
            level: 10,
            won: true,
            firstClear: false,
            newBest: false,
            rewardAlreadyClaimed: true,
          ),
        ),
      );
      expect(find.byKey(_k('pvp-result-next')), findsNothing);
      expect(find.text('최초 보상 수령 완료'), findsOneWidget);
      await pumpApp(
        t,
        LoungePvpResultScreen(
          summary: buildPvpResultSummary(),
          horongLevel: pvpHorongLevel(5),
          horongRecord: const PvpHorongMatchRecord(
            level: 5,
            won: false,
            firstClear: false,
            newBest: false,
          ),
        ),
      );
      expect(find.byKey(_k('pvp-result-next')), findsNothing);
    });

    testWidgets('결과: 「다음 단계」를 누르면 다음 단계 대전으로 바뀐다', (t) async {
      await pumpApp(
        t,
        LoungePvpResultScreen(
          summary: buildPvpResultSummary(rule: PvpBattleRule.skills),
          horongLevel: pvpHorongLevel(1),
          horongRecord: const PvpHorongMatchRecord(
            level: 1,
            won: true,
            firstClear: true,
            newBest: true,
            unlockedLevel: 2,
          ),
        ),
      );
      await t.tap(find.byKey(_k('pvp-result-next')));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(find.byKey(_k('pvp-my-board')), findsOneWidget);
      expect(find.text('호롱 Lv.2'), findsWidgets);
      expect(
        t
            .widget<LoungePvpBattleScreen>(find.byType(LoungePvpBattleScreen))
            .controller
            .settings
            .rule,
        PvpBattleRule.skills,
      );
      await t.pumpWidget(const SizedBox());
    });
  });
}
