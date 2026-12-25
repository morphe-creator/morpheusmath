import 'dart:convert';
import 'dart:io';
import 'dart:math' as dm;

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/lounge/presentation/lounge_screen.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_free_plays.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_drag.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_engine.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_effects.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_game_screen.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_sound.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_widgets.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_tile_upgrade_screen.dart';

const _e = LoungeBlockCell.empty;
const _s = LoungeBlockCell.stone;

List<List<int>> _emptyBoard() => List.generate(
  LoungeBlockRules.boardSize,
  (_) => List.filled(LoungeBlockRules.boardSize, _e),
);

LoungeBlockPiece _single(int color, {bool lantern = false}) => LoungeBlockPiece(
  cells: const [LoungeBlockPos(0, 0)],
  colors: [color],
  lanterns: [lantern],
);

String _wallet(int balance) => jsonEncode({'balance': balance});
String _shards(int balance) => jsonEncode({'balance': balance});

String? _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data;

class _MemoryRemote implements LoungeBlockRemoteRanking {
  _MemoryRemote([List<LoungeBlockRankEntry> seed = const []])
    : docs = {for (final e in seed) e.uid: e};
  final Map<String, LoungeBlockRankEntry> docs;
  bool fail = false;

  @override
  Future<void> submit(LoungeBlockRankEntry entry) async {
    if (fail) throw StateError('offline');
    final prev = docs[entry.uid];
    if (prev == null || entry.bestScore > prev.bestScore) {
      docs[entry.uid] = entry;
    }
  }

  @override
  Future<List<LoungeBlockRankEntry>> top(int limit) async {
    if (fail) throw StateError('offline');
    return (docs.values.toList()..sort(compareLoungeBlockRank))
        .take(limit)
        .toList();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('블록 규칙(보드 매치·점수)', () {
    test('같은 색 4칸이 이어지면 400점과 전체 삭제 보너스', () {
      final b = _emptyBoard()
        ..[0][0] = 1
        ..[0][1] = 1
        ..[0][2] = 1;
      final eng = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(1), _single(2), _single(3)],
      );
      final r = eng.place(0, 3, 0)!;
      expect(r.chain, 1);
      expect(r.steps.single.points, 400);
      expect(r.cleanBonus, 3000);
      expect(r.gained, 3400);
      expect(eng.score, 3400);
      for (var x = 0; x < 4; x++) {
        expect(eng.cellAt(x, 0), _e);
      }
      expect(eng.combo, 1);
    });

    test('3칸은 안 깨지고 다른 색은 섞이지 않는다', () {
      final b = _emptyBoard()
        ..[0][0] = 1
        ..[0][1] = 1
        ..[0][2] = 2;
      final eng = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(1), _single(1), _single(1)],
      );
      final r = eng.place(0, 0, 1)!;
      expect(r.chain, 0);
      expect(eng.score, 0);
      expect(eng.cellAt(0, 1), 1);
      expect(eng.findGroups(), isEmpty);
    });

    test('연달아 깨면 콤보 보너스(강화 배율 반영), 못 깨면 콤보 0', () {
      List<List<int>> board() => _emptyBoard()
        ..[0][0] = 1
        ..[0][1] = 1
        ..[0][2] = 1
        ..[2][0] = 2
        ..[2][1] = 2
        ..[2][2] = 2;
      final eng = LoungeBlockEngine.fromState(
        board: board(),
        hand: [_single(1), _single(2), _single(3)],
      );
      eng.place(0, 3, 0);
      final second = eng.place(1, 3, 2)!;
      expect(eng.combo, 2);
      expect(second.steps.single.points, 440); // 400 × (1 + 0.1)
      expect(second.gained, 3440);

      final boosted = LoungeBlockEngine.fromState(
        board: board(),
        hand: [_single(1), _single(2), _single(3)],
        boosts: const LoungeBlockBoosts(comboBoost: 2),
      );
      boosted.place(0, 3, 0);
      final boostedClear = boosted.place(1, 3, 2)!;
      expect(boostedClear.steps.single.points, 480); // 400 × (1 + 0.2)
      expect(boostedClear.gained, 3480);
      boosted.place(2, 7, 7);
      expect(boosted.combo, 0);
      expect(boosted.maxCombo, 2);
    });

    test('5칸 이상 한 번에 깨면 칸마다 5% 더', () {
      final b = _emptyBoard()
        ..[0][0] = 3
        ..[0][1] = 3
        ..[0][2] = 3
        ..[1][3] = 3;
      final eng = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(3), _single(1), _single(1)],
      );
      final clear = eng.place(0, 3, 0)!;
      expect(clear.steps.single.points, 525); // 500 × 1.05
      expect(clear.gained, 3525);
    });

    test('등불 블록은 주변 3×3을 함께 깨고, 옆 돌 블록도 부서진다', () {
      final b = _emptyBoard()
        ..[3][1] = 1
        ..[3][2] = 1
        ..[3][3] = 1
        ..[2][4] =
            4 // 등불 주변(대각)
        ..[4][5] =
            5 // 등불 주변
        ..[3][6] = _s; // 등불 3×3 옆의 돌(3×3으로 지워진 (5,3) 옆)
      final eng = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(1, lantern: true), _single(2), _single(2)],
      );
      final r = eng.place(0, 4, 3)!;
      expect(eng.cellAt(4, 2), _e);
      expect(eng.cellAt(5, 4), _e);
      expect(eng.cellAt(6, 3), _s, reason: '(5,3)은 빈칸이라 돌 옆이 깨진 게 아니다');
      expect(r.gained, 400 + 2 * 50);

      final b2 = _emptyBoard()
        ..[0][0] = 2
        ..[0][1] = 2
        ..[0][2] = 2
        ..[1][0] = _s
        ..[1][5] = _s;
      final e2 = LoungeBlockEngine.fromState(
        board: b2,
        hand: [_single(2), _single(1), _single(1)],
      );
      final r2 = e2.place(0, 3, 0)!;
      expect(e2.cellAt(0, 1), _e, reason: '깨진 칸 바로 아래 돌');
      expect(e2.cellAt(5, 1), _s);
      expect(r2.gained, 450);
    });

    test('돌 블록은 정해진 턴마다 생기고, 강화하면 늦게 생긴다', () {
      final eng = LoungeBlockEngine.fromState(
        board: _emptyBoard(),
        hand: [_single(1), _single(2), _single(3)],
      );
      expect(eng.turnsUntilStones, 5);
      for (var i = 0; i < 4; i++) {
        expect(eng.place(0, i, 7)!.spawnedStones, isEmpty);
        // 새 손패가 무작위라 1칸짜리로 되돌려 둔다.
        eng.hand[0] = _single(i % 2 == 0 ? 4 : 5);
      }
      expect(eng.turnsUntilStones, 1);
      final r = eng.place(0, 7, 0)!;
      expect(r.spawnedStones, hasLength(1));
      expect(eng.cellAt(r.spawnedStones.first.x, r.spawnedStones.first.y), _s);

      final slow = LoungeBlockEngine.fromState(
        board: _emptyBoard(),
        hand: [_single(1)],
        boosts: const LoungeBlockBoosts(stoneIntervalBonus: 2),
      );
      expect(slow.stoneInterval, 7);
      expect(slow.turnsUntilStones, 7);
    });

    test('놓을 곳이 없고 바꾸기도 다 쓰면 끝난다', () {
      final full = List.generate(
        8,
        (y) => List.generate(8, (x) => (x + y) % 5 + 1),
      );
      final eng = LoungeBlockEngine.fromState(
        board: full,
        hand: [_single(1), _single(2), _single(3)],
        boosts: const LoungeBlockBoosts(shuffles: 1),
      );
      expect(eng.hasAnyMove, isFalse);
      expect(eng.place(0, 0, 0), isNull);
      expect(eng.gameOver, isFalse);
      expect(eng.shuffleHand(), isTrue);
      expect(eng.gameOver, isTrue);
      expect(eng.shuffleHand(), isFalse);
    });

    test('돌리기와 힌트', () {
      final l = LoungeBlockPiece(
        cells: const [
          LoungeBlockPos(0, 0),
          LoungeBlockPos(0, 1),
          LoungeBlockPos(1, 1),
        ],
        colors: const [1, 2, 3],
      );
      final r = l.rotated();
      expect(r.width, 2);
      expect(r.height, 2);
      expect(r.rotated().rotated().rotated().signature, l.signature);

      final b = _emptyBoard()
        ..[5][0] = 4
        ..[5][1] = 4
        ..[5][2] = 4;
      final eng = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(1), _single(4), _single(2)],
        boosts: const LoungeBlockBoosts(hints: 1),
      );
      final h = eng.useHint()!;
      expect(h.handIndex, 1);
      expect(h.expectedClear, 4);
      expect(eng.hintsLeft, 0);
      expect(eng.useHint(), isNull);
      expect(eng.cellAt(h.x, h.y), _e, reason: '힌트는 보드를 바꾸지 않는다');
    });

    test('기본 생성: 손패 3개, 무작위 판에서도 규칙이 깨지지 않는다', () {
      for (var seed = 0; seed < 4; seed++) {
        final eng = LoungeBlockEngine(random: dm.Random(seed));
        expect(eng.hand, hasLength(3));
        var guard = 0;
        while (!eng.gameOver && guard < 50) {
          guard++;
          final h = eng.bestMove();
          if (h == null) {
            if (!eng.shuffleHand()) break;
            continue;
          }
          for (var i = 0; i < h.rotations; i++) {
            eng.rotateHand(h.handIndex);
          }
          expect(eng.place(h.handIndex, h.x, h.y), isNotNull);
        }
        expect(eng.score, greaterThanOrEqualTo(0));
        expect(eng.findGroups(), isEmpty, reason: '놓은 뒤에는 4칸 덩어리가 남지 않는다');
      }
    });

    test('점수에 따라 새로 나오는 색이 3·4·5가지로 늘어난다', () {
      expect(LoungeBlockRules.spawnColorCount(0), 3);
      expect(LoungeBlockRules.spawnColorCount(9999), 3);
      expect(LoungeBlockRules.spawnColorCount(10000), 4);
      expect(LoungeBlockRules.spawnColorCount(29999), 4);
      expect(LoungeBlockRules.spawnColorCount(30000), 5);
      expect(LoungeBlockRules.colorCount, 5);

      Set<int> colorsOf(LoungeBlockEngine e) => {
        for (final p in e.hand) ...p.colors,
      };

      LoungeBlockEngine dealt(int seed, int score) {
        final e = LoungeBlockEngine(
          random: dm.Random(seed),
          boosts: const LoungeBlockBoosts(shuffles: 2),
        );
        e.score = score;
        expect(e.shuffleHand(), isTrue);
        return e;
      }

      final early = <int>{};
      final mid = <int>{};
      final late = <int>{};
      for (var seed = 0; seed < 120; seed++) {
        early.addAll(colorsOf(dealt(seed, 0)));
        mid.addAll(colorsOf(dealt(seed, 10000)));
        late.addAll(colorsOf(dealt(seed, 30000)));
      }
      expect(early, {1, 2, 3});
      expect(mid, {1, 2, 3, 4});
      expect(late, {1, 2, 3, 4, 5});
      expect(early.every(LoungeBlockCell.isColor), isTrue);
      expect(late.every(LoungeBlockCell.isColor), isTrue);
    });
  });

  group('타일 강화(구매·레벨업·영속·플레이 반영)', () {
    Future<(ProviderContainer, SharedPreferences)> make(
      Map<String, Object> v,
    ) async {
      SharedPreferences.setMockInitialValues(v);
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      return (c, prefs);
    }

    test('별빛 파편으로 단계를 올리고 모자라면 막는다(구슬은 그대로), 다시 열어도 남는다', () async {
      final (c, prefs) = await make({
        StorageKeys.starlightShardWalletV1: _shards(3),
        StorageKeys.horongOrbWallet: _wallet(7),
      });
      final ctl = c.read(loungeBlockUpgradeControllerProvider.notifier);
      expect(
        await ctl.upgrade(LoungeBlockUpgrade.comboBoost),
        LoungeBlockUpgradeOutcome.upgraded,
      );
      expect(c.read(starlightShardControllerProvider).balance, 2);
      expect(
        await ctl.upgrade(LoungeBlockUpgrade.comboBoost),
        LoungeBlockUpgradeOutcome.upgraded,
      );
      expect(c.read(starlightShardControllerProvider).balance, 0);
      expect(
        await ctl.upgrade(LoungeBlockUpgrade.comboBoost),
        LoungeBlockUpgradeOutcome.notEnoughShards,
      );
      expect(
        c.read(horongOrbControllerProvider).balance,
        7,
        reason: '구슬은 플레이 입장 전용이라 강화에 쓰지 않는다',
      );
      expect(
        c
            .read(loungeBlockUpgradeControllerProvider)
            .of(LoungeBlockUpgrade.comboBoost),
        2,
      );
      expect(
        c.read(starlightShardControllerProvider).history.first.reason,
        'lounge_block_upgrade',
      );
      expect(c.read(horongOrbControllerProvider).history, isEmpty);

      final again = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(again.dispose);
      final levels = again.read(loungeBlockUpgradeControllerProvider);
      expect(levels.of(LoungeBlockUpgrade.comboBoost), 2);
      expect(levels.toBoosts().comboBoost, 1.5);
    });

    test('최고 단계면 별빛 파편을 쓰지 않는다, 강화값이 엔진에 들어간다', () async {
      final (c, _) = await make({
        StorageKeys.starlightShardWalletV1: _shards(10),
        StorageKeys.loungeBlockUpgradesV1: jsonEncode({
          'helper': 5,
          'stone_delay': 3,
          'lantern': 2,
        }),
      });
      final ctl = c.read(loungeBlockUpgradeControllerProvider.notifier);
      expect(
        await ctl.upgrade(LoungeBlockUpgrade.helper),
        LoungeBlockUpgradeOutcome.maxed,
      );
      expect(c.read(starlightShardControllerProvider).balance, 10);
      final boosts = c.read(loungeBlockUpgradeControllerProvider).toBoosts();
      final eng = LoungeBlockEngine(boosts: boosts, random: dm.Random(3));
      expect(eng.shufflesLeft, 6);
      expect(eng.hintsLeft, 6);
      expect(eng.stoneInterval, 8);
      expect(boosts.lanternChance, closeTo(0.08, 1e-9));
      expect(LoungeBlockUpgradeRules.costFor(0), 1);
      expect(LoungeBlockUpgradeRules.costFor(4), 5);
    });

    test('개발자 계정은 별빛 파편 0개로 강화하고, 최고 단계는 그대로 막는다', () async {
      final (c, _) = await make({
        StorageKeys.googleUserEmail: AdminConfig.googleEmail,
      });
      expect(c.read(horongOrbAdminBypassProvider), isTrue);
      final ctl = c.read(loungeBlockUpgradeControllerProvider.notifier);
      expect(
        await ctl.upgrade(LoungeBlockUpgrade.comboBoost),
        LoungeBlockUpgradeOutcome.upgraded,
      );
      expect(c.read(starlightShardControllerProvider).balance, 0);
      expect(c.read(starlightShardControllerProvider).totalSpent, 0);
      expect(c.read(starlightShardControllerProvider).history, isEmpty);
      expect(c.read(horongOrbControllerProvider).balance, 0);
      for (var i = 0; i < 4; i++) {
        expect(
          await ctl.upgrade(LoungeBlockUpgrade.comboBoost),
          LoungeBlockUpgradeOutcome.upgraded,
        );
      }
      expect(
        c
            .read(loungeBlockUpgradeControllerProvider)
            .of(LoungeBlockUpgrade.comboBoost),
        5,
      );
      expect(
        await ctl.upgrade(LoungeBlockUpgrade.comboBoost),
        LoungeBlockUpgradeOutcome.maxed,
      );
      expect(c.read(starlightShardControllerProvider).balance, 0);
    });

    test('일반 학생은 별빛 파편 0개로 강화되지 않는다', () async {
      final (c, _) = await make({
        StorageKeys.googleUserEmail: 'student@example.com',
      });
      expect(c.read(horongOrbAdminBypassProvider), isFalse);
      expect(
        await c
            .read(loungeBlockUpgradeControllerProvider.notifier)
            .upgrade(LoungeBlockUpgrade.helper),
        LoungeBlockUpgradeOutcome.notEnoughShards,
      );
      expect(c.read(starlightShardControllerProvider).balance, 0);
      expect(
        c
            .read(loungeBlockUpgradeControllerProvider)
            .of(LoungeBlockUpgrade.helper),
        0,
      );
    });
  });

  group('최고점수 갱신 연출 조건', () {
    test('시작 최고점이 0보다 클 때만, 한 판에 한 번 띄운다', () {
      expect(
        loungeShouldAnnounceBestScore(
          initialBestScore: 0,
          score: 400,
          alreadyAnnounced: false,
        ),
        isFalse,
        reason: '첫 판(최고점 0)은 띄우지 않는다',
      );
      expect(
        loungeShouldAnnounceBestScore(
          initialBestScore: 400,
          score: 400,
          alreadyAnnounced: false,
        ),
        isFalse,
        reason: '동점은 갱신이 아니다',
      );
      expect(
        loungeShouldAnnounceBestScore(
          initialBestScore: 400,
          score: 401,
          alreadyAnnounced: false,
        ),
        isTrue,
      );
      expect(
        loungeShouldAnnounceBestScore(
          initialBestScore: 400,
          score: 800,
          alreadyAnnounced: true,
        ),
        isFalse,
        reason: '한 판에 한 번만',
      );
    });
  });

  group('랭킹보드 전송·정렬', () {
    Future<LoungeBlockRankingRepository> repo(
      LoungeBlockRemoteRanking? remote, {
      String uid = 'me',
    }) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.customDisplayName: '모페학생',
      });
      final prefs = await SharedPreferences.getInstance();
      var t = 1000;
      return LoungeBlockRankingRepository(
        prefs: prefs,
        remote: remote,
        clock: () => DateTime.fromMillisecondsSinceEpoch(t += 10),
        player: () =>
            LoungeBlockPlayer(uid: uid, name: '모페학생', characterId: 'c1'),
      );
    }

    test('최고 점수만 올라가고 점수 순으로 정렬, 내 순위', () async {
      final remote = _MemoryRemote([
        const LoungeBlockRankEntry(uid: 'a', name: '가', bestScore: 3000),
        const LoungeBlockRankEntry(uid: 'b', name: '나', bestScore: 900),
      ]);
      final r = await repo(remote);
      final first = await r.submitRun(score: 1200, maxCombo: 2);
      expect(first.isNewBest, isTrue);
      expect(first.synced, isTrue);
      final lower = await r.submitRun(score: 500, maxCombo: 1);
      expect(lower.isNewBest, isFalse);
      expect(lower.bestScore, 1200);
      expect(remote.docs['me']!.bestScore, 1200);
      expect(remote.docs['me']!.name, '모페학생');

      final board = await r.loadBoard();
      expect(board.online, isTrue);
      expect(board.entries.map((e) => e.uid).toList(), ['a', 'me', 'b']);
      expect(board.myRank, 2);
      expect(board.me!.characterId, 'c1');
    });

    test('오프라인이면 기기에만 남기고 마지막 보드로 보여 준다', () async {
      final remote = _MemoryRemote([
        const LoungeBlockRankEntry(uid: 'a', name: '가', bestScore: 800),
      ]);
      final r = await repo(remote);
      await r.loadBoard(); // 캐시
      remote.fail = true;
      final res = await r.submitRun(score: 2000, maxCombo: 4);
      expect(res.synced, isFalse);
      expect(r.myBestScore, 2000);
      final board = await r.loadBoard();
      expect(board.online, isFalse);
      expect(board.entries.first.uid, 'me');
      expect(board.myRank, 1);
    });

    test('비로그인(원격 없음)에서도 깨지지 않는다', () async {
      final r = await repo(null, uid: LoungeBlockPlayer.localUid);
      final res = await r.submitRun(score: 700, maxCombo: 1);
      expect(res.synced, isFalse);
      final board = await r.loadBoard();
      expect(board.entries.single.bestScore, 700);
      expect(board.myRank, 1);
    });

    test('Firestore 보드: 낮은 점수로 덮어쓰지 않고 점수 순으로 읽는다', () async {
      final db = FakeFirebaseFirestore();
      final fs = FirestoreLoungeBlockRanking(db);
      await fs.submit(
        const LoungeBlockRankEntry(
          uid: 'u1',
          name: '하나',
          bestScore: 500,
          updatedAtMs: 1,
        ),
      );
      await fs.submit(
        const LoungeBlockRankEntry(
          uid: 'u2',
          name: '둘',
          bestScore: 900,
          updatedAtMs: 2,
        ),
      );
      await fs.submit(
        const LoungeBlockRankEntry(
          uid: 'u1',
          name: '하나(새 이름)',
          bestScore: 100,
          updatedAtMs: 3,
        ),
      );
      final top = await fs.top(10);
      expect(top.map((e) => e.uid).toList(), ['u2', 'u1']);
      expect(top.last.bestScore, 500);
      expect(top.last.name, '하나(새 이름)');
      final doc = await db
          .collection(FirestoreLoungeBlockRanking.collection)
          .doc('u1')
          .get();
      expect(
        doc.data()!.keys.toSet(),
        containsAll(<String>['uid', 'name', 'bestScore', 'updatedAt']),
      );
    });
  });

  group('화면(가로 레이아웃·입장 차감·종료 전송)', () {
    Future<SharedPreferences> setup(
      WidgetTester tester,
      int orbs, {
      String? email,
      int? freePlaysUsed,
      int shards = 0,
    }) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        StorageKeys.horongOrbWallet: _wallet(orbs),
        StorageKeys.starlightShardWalletV1: _shards(shards),
        StorageKeys.customDisplayName: '모페학생',
        StorageKeys.googleUserEmail: ?email,
        StorageKeys.loungeBlockFreePlaysUsed: ?freePlaysUsed,
      });
      return SharedPreferences.getInstance();
    }

    Widget app(SharedPreferences prefs, Widget home) => ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        loungeBlockRemoteRankingProvider.overrideWithValue(null),
        loungeBlockSignedInUidProvider.overrideWithValue(null),
      ],
      child: MaterialApp(home: home),
    );

    testWidgets('구슬이 없으면 입장을 막고 미션함 안내', (tester) async {
      final prefs = await setup(
        tester,
        0,
        freePlaysUsed: kLoungeBlockInitialFreePlays,
      );
      await tester.pumpWidget(app(prefs, const LoungeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('호롱의 구슬 0'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lounge-block-solo-open')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-block-start')));
      await tester.pumpAndSettle();
      expect(find.text('호롱의 구슬이 부족해요. 오늘의 미션에서 모아 오세요!'), findsOneWidget);
      expect(find.text('오늘의 미션함 가기'), findsOneWidget);
      expect(find.byType(LoungeBlockGameScreen), findsNothing);
      await tester.tap(find.byKey(const ValueKey('lounge-orb-short-close')));
      await tester.pumpAndSettle();
    });

    testWidgets('구슬 1개로 입장하고 가로 레이아웃(보드 왼쪽·패널 오른쪽)', (tester) async {
      final prefs = await setup(
        tester,
        2,
        freePlaysUsed: kLoungeBlockInitialFreePlays,
      );
      await tester.pumpWidget(app(prefs, const LoungeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('호롱의 구슬 2'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lounge-hub-ranking-open')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('lounge-ranking-board')),
        findsOneWidget,
      );
      await tester.tap(find.text('닫기'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-block-solo-open')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-block-start')));
      await tester.pumpAndSettle();
      expect(find.byType(LoungeBlockGameScreen), findsOneWidget);
      final wallet = HorongOrbRepository(prefs).load();
      expect(wallet.balance, 1);
      expect(wallet.history.first.reason, 'lounge_block_play');

      final board = tester.getRect(
        find.byKey(const ValueKey('lounge-game-board')),
      );
      final name = tester.getRect(
        find.byKey(const ValueKey('lounge-game-player-name')),
      );
      expect((board.width - board.height).abs(), lessThan(1));
      expect(name.left, greaterThan(board.right));
      expect(
        find.byKey(const ValueKey('lounge-game-profile-photo')),
        findsOneWidget,
      );
      expect(find.text('모페학생'), findsOneWidget);
      expect(find.text('호롱의 구슬 1'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('lounge-game-stone-turns')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('손패를 놓아 깨고, 그만하면 랭킹보드에 점수가 올라간다', (tester) async {
      final prefs = await setup(tester, 1);
      final b = _emptyBoard()
        ..[0][0] = 1
        ..[0][1] = 1
        ..[0][2] = 1;
      final eng = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(1), _single(2), _single(3)],
      );
      await tester.pumpWidget(app(prefs, LoungeBlockGameScreen(engine: eng)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-hand-0')));
      await tester.tap(find.byKey(const ValueKey('lounge-cell-3-0')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('lounge-game-score')))
            .data,
        formatLoungeScore(3400),
      );
      await tester.tap(find.byKey(const ValueKey('lounge-game-quit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-game-quit-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lounge-game-result')), findsOneWidget);
      expect(find.text('${formatLoungeScore(3400)}점'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('lounge-result-new-best')),
        findsOneWidget,
      );
      final saved =
          jsonDecode(prefs.getString(StorageKeys.loungeBlockRankingV1)!) as Map;
      expect((saved['me'] as Map)['bestScore'], 3400);

      await tester.tap(find.byKey(const ValueKey('lounge-game-ranking')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('lounge-ranking-dialog')),
        findsOneWidget,
      );
      expect(find.text('내 순위 1위'), findsOneWidget);
      expect(find.text('모페학생 (나)'), findsOneWidget);
    });

    testWidgets('능력치 강화 페이지에서 별빛 파편으로 단계를 올린다(구슬은 그대로)', (tester) async {
      final prefs = await setup(tester, 1, shards: 1);
      await tester.pumpWidget(app(prefs, const LoungeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('능력치 강화'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lounge-block-upgrade-open')));
      await tester.pumpAndSettle();
      expect(find.byType(LoungeTileUpgradeScreen), findsOneWidget);
      for (final id in [
        'combo_boost',
        'lantern',
        'stone_delay',
        'helper',
        'gauge_charge',
      ]) {
        expect(
          find.byKey(ValueKey('lounge-upgrade-card-$id')),
          findsOneWidget,
          reason: id,
        );
      }
      expect(find.text('장애물 저항'), findsOneWidget);
      expect(find.text('스킬 게이지 충전'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('lounge-upgrade-card-stone_delay')),
      );
      await tester.pumpAndSettle();
      expect(_text(tester, 'lounge-upgrade-level-stone_delay'), 'Lv.0 / 5');
      expect(_text(tester, 'lounge-upgrade-next-stone_delay'), '6턴마다 장애물');
      await tester.tap(
        find.byKey(const ValueKey('lounge-upgrade-buy-stone_delay')),
      );
      await tester.pumpAndSettle();
      expect(_text(tester, 'lounge-upgrade-level-stone_delay'), 'Lv.1 / 5');
      expect(tester.takeException(), isNull);
      expect(StarlightShardRepository(prefs).load().balance, 0);
      expect(HorongOrbRepository(prefs).load().balance, 1);
      expect(jsonDecode(prefs.getString(StorageKeys.loungeBlockUpgradesV1)!), {
        'stone_delay': 1,
      });
      await tester.tap(
        find.byKey(const ValueKey('lounge-upgrade-buy-stone_delay')),
      );
      await tester.pumpAndSettle();
      expect(find.text('별빛 파편이 부족해요'), findsOneWidget);
      expect(find.text('호롱의 구슬이 부족해요. 오늘의 미션에서 모아 오세요!'), findsNothing);
    });

    testWidgets('개발자 계정은 구슬 0개로 입장하고 잔액은 그대로다', (tester) async {
      final prefs = await setup(tester, 0, email: AdminConfig.googleEmail);
      await tester.pumpWidget(app(prefs, const LoungeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('호롱의 구슬 0 · 개발자 무료'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('lounge-block-solo-open')));
      await tester.pumpAndSettle();
      expect(find.text('개발자 무료'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('lounge-block-start')));
      await tester.pumpAndSettle();
      expect(find.byType(LoungeBlockGameScreen), findsOneWidget);
      expect(HorongOrbRepository(prefs).load().balance, 0);
      expect(HorongOrbRepository(prefs).load().totalSpent, 0);
      expect(find.text('호롱의 구슬이 부족해요. 오늘의 미션에서 모아 오세요!'), findsNothing);
    });

    testWidgets('개발자 계정은 별빛 파편 0개로 강화할 수 있다', (tester) async {
      final prefs = await setup(tester, 0, email: AdminConfig.googleEmail);
      await tester.pumpWidget(app(prefs, const LoungeScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-block-upgrade-open')));
      await tester.pumpAndSettle();
      expect(find.text('개발자 무료'), findsWidgets);
      expect(
        find.byKey(const ValueKey('lounge-tile-admin-free')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('lounge-upgrade-card-stone_delay')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('lounge-upgrade-buy-stone_delay')),
      );
      await tester.pumpAndSettle();
      expect(_text(tester, 'lounge-upgrade-level-stone_delay'), 'Lv.1 / 5');
      expect(StarlightShardRepository(prefs).load().balance, 0);
      expect(StarlightShardRepository(prefs).load().totalSpent, 0);
      expect(HorongOrbRepository(prefs).load().totalSpent, 0);
      expect(jsonDecode(prefs.getString(StorageKeys.loungeBlockUpgradesV1)!), {
        'stone_delay': 1,
      });
      expect(find.text('별빛 파편이 부족해요'), findsNothing);
    });
  });

  group('장애물 2단계(바위·강철)와 무한 모드 난이도 상승', () {
    const st = LoungeBlockCell.steel;
    const cs = LoungeBlockCell.crackedSteel;

    test('강철은 옆 매치 1번에 금이 가고 2번째에 부서진다', () {
      final b = _emptyBoard()
        ..[0][0] = 1
        ..[0][1] = 1
        ..[0][2] = 1
        ..[1][0] = st
        ..[2][0] = 2
        ..[2][1] = 2
        ..[2][2] = 2;
      final eng = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(1), _single(2), _single(3)],
      );
      final r1 = eng.place(0, 3, 0)!;
      expect(eng.cellAt(0, 1), cs, reason: '1타: 금 간 강철');
      expect(r1.steps.single.cracked, [const LoungeBlockPos(0, 1)]);
      expect(r1.gained, 400 + LoungeBlockRules.pointsPerCrack);
      final r2 = eng.place(1, 3, 2)!;
      expect(eng.cellAt(0, 1), _e, reason: '2타: 파괴');
      expect(r2.steps.single.brokeSteel, isTrue);
      expect(LoungeBlockCell.durability(st), 2);
      expect(LoungeBlockCell.durability(cs), 1);
      expect(LoungeBlockCell.isObstacle(_s), isTrue);
    });

    test('등불 3×3은 장애물을 지우지 않고 1피해만 준다', () {
      final b = _emptyBoard()
        ..[3][1] = 1
        ..[3][2] = 1
        ..[3][3] = 1
        ..[2][5] = st
        ..[4][5] = _s;
      final eng = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(1, lantern: true), _single(2), _single(2)],
      );
      eng.place(0, 4, 3);
      expect(eng.cellAt(5, 2), cs);
      expect(eng.cellAt(5, 4), _e);
    });

    test('5웨이브마다 간격은 1턴씩 줄되 3턴 아래로는 안 가고, 개수·강철 확률은 늘어난다', () {
      expect(
        [for (var w = 1; w <= 15; w++) LoungeBlockRules.intervalForWave(w, 5)],
        [5, 5, 5, 5, 5, 4, 4, 4, 4, 4, 3, 3, 3, 3, 3],
      );
      expect(LoungeBlockRules.intervalForWave(100, 5), 3, reason: '3턴 하한');
      expect(
        LoungeBlockRules.intervalForWave(20, 8),
        6,
        reason: '장애물 저항 강화는 바닥 간격도 올린다',
      );
      expect(LoungeBlockRules.intervalForWave(100, 8), 6);
      for (var base = 5; base <= 10; base++) {
        for (var w = 1; w <= 200; w++) {
          expect(
            LoungeBlockRules.intervalForWave(w, base),
            greaterThanOrEqualTo(3),
          );
        }
      }
      for (var w = 1; w <= 5; w++) {
        expect(LoungeBlockRules.steelChanceForWave(w), 0, reason: '초반은 바위만');
      }
      expect(LoungeBlockRules.steelChanceForWave(6), closeTo(0.25, 1e-9));
      expect(
        LoungeBlockRules.steelChanceForWave(12),
        greaterThan(LoungeBlockRules.steelChanceForWave(7)),
      );
      expect(LoungeBlockRules.steelChanceForWave(100), closeTo(0.85, 1e-9));
      expect(
        [for (var w = 1; w <= 25; w += 5) LoungeBlockRules.stonesForWave(w)],
        [1, 2, 3, 4, 5],
      );
      expect(LoungeBlockRules.stonesForWave(5), 1);
      expect(LoungeBlockRules.stonesForWave(6), 2);
      expect(LoungeBlockRules.stonesForWave(30), 5, reason: '개수 상한');
    });
    test('실제 판: 초반엔 바위만, 중반부터 강철이 섞여 나온다', () {
      var sawSteel = false;
      for (var seed = 0; seed < 10 && !sawSteel; seed++) {
        final eng = LoungeBlockEngine.fromState(
          board: _emptyBoard(),
          hand: [_single(1), _single(2), _single(3)],
          random: dm.Random(seed),
        );
        var placed = 0;
        outer:
        for (var y = 0; y < 8; y++) {
          for (var x = 0; x < 8; x++) {
            if (eng.cellAt(x, y) != _e) continue;
            // 이웃끼리 색이 겹치지 않는 무늬(매치 없이 판을 길게 끈다).
            eng.hand[0] = _single((x + 2 * y) % 5 + 1);
            final wave = eng.wave;
            final r = eng.place(0, x, y);
            if (r == null) continue;
            placed++;
            if (wave <= LoungeBlockRules.waveStep) {
              expect(
                r.spawnedCodes.where((c) => c == st),
                isEmpty,
                reason: '웨이브 $wave',
              );
            }
            if (r.spawnedCodes.contains(st)) sawSteel = true;
            if (eng.gameOver || placed > 45) break outer;
          }
        }
        expect(eng.wave, greaterThan(4));
      }
      expect(sawSteel, isTrue);
    });
  });

  group('통합 스킬 게이지(1~3단계)', () {
    test('콤보 효과 강화: 2콤보 이상일 때 스킬 게이지가 더 찬다', () {
      List<List<int>> board() => _emptyBoard()
        ..[0][0] = 1
        ..[0][1] = 1
        ..[0][2] = 1
        ..[2][0] = 2
        ..[2][1] = 2
        ..[2][2] = 2;
      const charge = 4 * LoungeSkillRules.chargePerBlock;

      final base = LoungeBlockEngine.fromState(
        board: board(),
        hand: [_single(1), _single(2), _single(3)],
      );
      expect(base.place(0, 3, 0)!.chargeGained, charge);
      expect(base.combo, 1);
      expect(
        base.place(1, 3, 2)!.chargeGained,
        charge,
        reason: '강화 없으면 2콤보도 기본 충전',
      );

      final boosted = LoungeBlockEngine.fromState(
        board: board(),
        hand: [_single(1), _single(2), _single(3)],
        boosts: const LoungeBlockBoosts(comboSkillChargeBoost: 1.4),
      );
      expect(
        boosted.place(0, 3, 0)!.chargeGained,
        charge,
        reason: '1콤보는 보너스 없음',
      );
      final second = boosted.place(1, 3, 2)!;
      expect(boosted.combo, 2);
      expect(second.chargeGained, closeTo(charge * 1.4, 1e-9));
      expect(
        LoungeBlockUpgradeLevels({
          LoungeBlockUpgrade.comboGauge: 2,
        }).toBoosts().comboSkillChargeBoost,
        closeTo(1.4, 1e-9),
      );
    });

    test('직접 놓아 깬 블록만 게이지를 채우고, 3단계에서 멈춘다', () {
      final b = _emptyBoard()
        ..[0][0] = 1
        ..[0][1] = 1
        ..[0][2] = 1;
      final eng = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(1), _single(2), _single(3)],
      );
      final r = eng.place(0, 3, 0)!;
      expect(r.chargeGained, 4 * LoungeSkillRules.chargePerBlock);
      expect(eng.skillStage, 0);
      eng.skillCharge = 999;
      eng.place(1, 7, 7);
      expect(eng.skillCharge, LoungeSkillRules.stageSize * 3);
      expect(eng.skillStage, 3);
      expect(eng.skillGaugeRatio, 1);

      final boosted = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(1)],
        boosts: const LoungeBlockBoosts(skillChargeRate: 1.5),
      );
      expect(
        boosted.place(0, 3, 0)!.chargeGained,
        4 * LoungeSkillRules.chargePerBlock * 1.5,
      );
    });

    test('스킬로 깬 칸은 게이지를 채우지 않고, 쓴 단계만큼 소비한다', () {
      final b = _emptyBoard();
      for (var x = 0; x < 8; x++) {
        b[3][x] = (x % 5) + 1;
      }
      final eng = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(1)],
        skillCharge: 250,
      );
      expect(eng.skillStage, 2);
      final r = eng.castSkill(
        LoungeSkillKind.blue,
        level: 1,
        target: const LoungeBlockPos(2, 3),
      )!;
      expect(r.stage, 2);
      expect(eng.skillCharge, 50, reason: '2단계(200) 소비, 남은 50은 유지');
      expect(
        eng.castSkill(LoungeSkillKind.red, target: const LoungeBlockPos(0, 0)),
        isNull,
        reason: '1단계 미만',
      );
      expect(r.destroyed, isNotEmpty);
    });

    test('놓을 곳이 없어도 스킬 게이지가 있으면 판이 끝나지 않는다', () {
      final full = List.generate(
        8,
        (y) => List.generate(8, (x) => (x + y) % 5 + 1),
      );
      final eng = LoungeBlockEngine.fromState(
        board: full,
        hand: [_single(1), _single(2), _single(3)],
        boosts: const LoungeBlockBoosts(shuffles: 1),
        skillCharge: 100,
      );
      expect(eng.shuffleHand(), isTrue);
      expect(eng.gameOver, isFalse, reason: '스킬로 자리를 만들 수 있다');
      expect(
        eng.castSkill(LoungeSkillKind.red, target: const LoungeBlockPos(4, 4)),
        isNotNull,
      );
      expect(eng.hasAnyMove, isTrue);
      expect(eng.gameOver, isFalse);

      final noSkill = LoungeBlockEngine.fromState(
        board: full,
        hand: [_single(1)],
        boosts: const LoungeBlockBoosts(shuffles: 0, skillsEnabled: false),
        skillCharge: 300,
      );
      expect(noSkill.shuffleHand(), isFalse);
      expect(
        noSkill.castSkill(
          LoungeSkillKind.red,
          target: const LoungeBlockPos(1, 1),
        ),
        isNull,
      );
    });
  });

  group('스킬 8종 효과', () {
    const st = LoungeBlockCell.steel;
    const cs = LoungeBlockCell.crackedSteel;

    List<List<int>> filled([int Function(int x, int y)? f]) => List.generate(
      8,
      (y) => List.generate(8, (x) => f == null ? (x + y) % 5 + 1 : f(x, y)),
    );

    LoungeBlockEngine eng(
      List<List<int>> b, {
      double charge = 100,
      int seed = 1,
    }) => LoungeBlockEngine.fromState(
      board: b,
      hand: [_single(1)],
      skillCharge: charge,
      random: dm.Random(seed),
    );

    test('별빛 폭발: 1단계 3×3, 3단계 5×5, 강철은 고레벨·고단계에 2피해 관통', () {
      final b = filled()..[4][5] = st;
      final e1 = eng(b);
      final r1 = e1.castSkill(
        LoungeSkillKind.red,
        level: 1,
        target: const LoungeBlockPos(4, 4),
      )!;
      expect(r1.stage, 1);
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final v = e1.cellAt(4 + dx, 4 + dy);
          if (dx == 1 && dy == 0) {
            expect(v, cs, reason: 'Lv1·1단계는 강철 1피해');
          } else {
            expect(v, _e);
          }
        }
      }
      expect(e1.cellAt(6, 4), isNot(_e));
      expect(r1.gained, greaterThan(0));
      expect(e1.score, r1.gained);

      final e3 = eng(b, charge: 300);
      final r3 = e3.castSkill(
        LoungeSkillKind.red,
        level: 1,
        target: const LoungeBlockPos(4, 4),
      )!;
      expect(r3.stage, 3);
      for (var dy = -2; dy <= 2; dy++) {
        for (var dx = -2; dx <= 2; dx++) {
          expect(e3.cellAt(4 + dx, 4 + dy), _e);
        }
      }
      expect(r3.brokeSteel, isTrue);

      final e5 = eng(b);
      e5.castSkill(
        LoungeSkillKind.red,
        level: 5,
        target: const LoungeBlockPos(4, 4),
      );
      expect(e5.cellAt(5, 4), _e, reason: 'Lv5는 1단계부터 강철 관통');
      expect(LoungeSkillRules.obstacleDamage(1, 1), 1);
      expect(LoungeSkillRules.obstacleDamage(5, 1), 2);
      expect(LoungeSkillRules.obstacleDamage(1, 3), 2);
    });

    test('파도 쓸기: 1단계 가로 1줄, 2단계 십자', () {
      final e1 = eng(filled());
      e1.castSkill(
        LoungeSkillKind.blue,
        level: 1,
        target: const LoungeBlockPos(3, 2),
      );
      for (var x = 0; x < 8; x++) {
        expect(e1.cellAt(x, 2), _e);
      }
      expect(e1.cellAt(3, 0), isNot(_e));
      final e2 = eng(filled(), charge: 200);
      e2.castSkill(
        LoungeSkillKind.blue,
        level: 1,
        target: const LoungeBlockPos(3, 2),
      );
      for (var i = 0; i < 8; i++) {
        expect(e2.cellAt(i, 2), _e);
        expect(e2.cellAt(3, i), _e);
      }
    });

    test('번개 연쇄: 고른 칸과 같은 색 + 가까운 장애물에 낙뢰', () {
      final b = filled()..[0][0] = _s;
      final e = eng(b);
      final color = e.cellAt(4, 4);
      final r = e.castSkill(
        LoungeSkillKind.yellow,
        level: 1,
        target: const LoungeBlockPos(4, 4),
      )!;
      final colorHits = r.destroyedCodes.where((c) => c == color).length;
      expect(colorHits, LoungeSkillRules.yellowStrikes(1, 1));
      expect(
        r.destroyed,
        contains(const LoungeBlockPos(0, 0)),
        reason: '장애물 낙뢰',
      );
      expect(
        r.destroyedCodes.where((c) => LoungeBlockCell.isColor(c) && c != color),
        isEmpty,
      );
    });

    test('숲빛 변환: 주변을 같은 색으로 물들이고 이어서 깨진다(게이지는 0)', () {
      final b = _emptyBoard()
        ..[4][4] = 2
        ..[4][3] = 1
        ..[4][5] = 3
        ..[3][4] = 4
        ..[5][4] = 5;
      final e = eng(b);
      final r = e.castSkill(
        LoungeSkillKind.green,
        level: 1,
        target: const LoungeBlockPos(4, 4),
      )!;
      expect(r.convertColor, 2);
      expect(r.converted, hasLength(4));
      expect(r.chain, hasLength(1), reason: '5칸 십자가 같은 색이 되어 깨짐');
      expect(e.cellAt(4, 4), _e);
      expect(e.combo, 1);
      expect(e.skillCharge, 0);
    });

    test('꽃가루 확산: 상하좌우로 색을 바꾸고 장애물을 두드린다', () {
      final b = _emptyBoard()
        ..[2][2] = 3
        ..[2][3] = 1
        ..[2][0] = 4
        ..[4][2] = st;
      final e = eng(b);
      final r = e.castSkill(
        LoungeSkillKind.pink,
        level: 1,
        target: const LoungeBlockPos(2, 2),
      )!;
      expect(
        r.converted,
        containsAll([const LoungeBlockPos(3, 2), const LoungeBlockPos(0, 2)]),
      );
      expect(e.cellAt(3, 2), 3);
      expect(e.cellAt(2, 4), cs);
    });

    test('유성 스파크: 즉시 발동, 장애물을 먼저 노리는 무작위 십자 폭발', () {
      final b = filled()
        ..[0][0] = st
        ..[7][7] = _s;
      final e = eng(b, charge: 200, seed: 7);
      final r = e.castSkill(LoungeSkillKind.orange, level: 1)!;
      expect(r.sparkCenters, hasLength(LoungeSkillRules.orangeSparks(1, 2)));
      expect(
        r.sparkCenters,
        containsAll([const LoungeBlockPos(0, 0), const LoungeBlockPos(7, 7)]),
      );
      expect(e.cellAt(7, 7), _e);
      expect(
        r.destroyed.length,
        greaterThan(r.sparkCenters.length),
        reason: '2단계는 십자 스파크',
      );
      expect(LoungeSkillKind.orange.targeting, LoungeSkillTargeting.instant);
    });

    test('호롱 소용돌이: 고른 방향 타일을 끌어당겨 흡수(1단계 한쪽, 3단계 사방)', () {
      final e1 = eng(filled());
      final r = e1.castSkill(
        LoungeSkillKind.blackHole,
        level: 1,
        target: const LoungeBlockPos(4, 4),
        dir: LoungeSkillDir.up,
      )!;
      expect(r.dir, LoungeSkillDir.up);
      for (var y = 1; y <= 4; y++) {
        expect(e1.cellAt(4, y), _e, reason: '위쪽 사거리 3 + 중심');
      }
      expect(e1.cellAt(4, 5), isNot(_e), reason: '아래쪽은 그대로');
      final e3 = eng(filled(), charge: 300);
      e3.castSkill(
        LoungeSkillKind.blackHole,
        level: 1,
        target: const LoungeBlockPos(4, 4),
        dir: LoungeSkillDir.left,
      );
      expect(e3.cellAt(4, 7), _e);
      expect(e3.cellAt(1, 4), _e);
      expect(e3.cellAt(7, 4), _e);
    });

    test('성광 정화: 구역의 바위·강철을 한 번에 부수고 보너스 점수', () {
      final b = filled()
        ..[3][3] = st
        ..[5][5] = _s;
      final e = eng(b);
      final r = e.castSkill(
        LoungeSkillKind.whiteHole,
        level: 1,
        target: const LoungeBlockPos(4, 4),
      )!;
      expect(e.cellAt(3, 3), _e);
      expect(e.cellAt(5, 5), _e);
      expect(e.cellAt(4, 4), _e, reason: '중심 칸');
      expect(e.cellAt(3, 4), isNot(_e), reason: '색 타일은 보너스만');
      expect(r.bonusPoints, greaterThan(0));
      expect(r.gained, r.skillPoints + r.bonusPoints);
    });

    test('스킬 정보: 8종 이름·해금 비용·레벨 요약', () {
      expect(LoungeSkillKind.values, hasLength(8));
      expect(LoungeSkillKind.red.title, '별빛 폭발');
      expect(LoungeSkillKind.whiteHole.title, '성광 정화');
      expect(LoungeSkillRules.unlockCost(LoungeSkillKind.red), 0);
      for (final k in LoungeSkillKind.values.skip(1)) {
        expect(LoungeSkillRules.unlockCost(k), greaterThan(0), reason: k.id);
        expect(
          k.levelSummary(1),
          isNot(k.levelSummary(5)),
          reason: '${k.id} 레벨이 오르면 효과가 바뀐다',
        );
      }
      expect(LoungeSkillRules.levelUpCost(1), 2);
      expect(LoungeSkillRules.levelUpCost(4), 5);
      expect(LoungeSkillInfo.fromId('blackHole'), LoungeSkillKind.blackHole);
    });
  });

  group('1칸 타일 최하단 드래그 보정', () {
    LoungeBlockPos anchorForPointer(
      double pointerX,
      double pointerY,
      int w,
      int h,
    ) {
      // 화면과 같은 계산: 손패 왼쪽 위 = 포인터 - (가로/2, 세로/2 + 들어 올림).
      final lift = loungeDragLiftCells(h);
      return loungeDragAnchor(
        topLeftXCells: pointerX - w / 2,
        topLeftYCells: pointerY - h / 2 - lift,
        pieceWidth: w,
        pieceHeight: h,
      );
    }

    test('1칸 타일은 보드 안(맨 아래줄 위)에서 손을 떼도 row 7에 놓인다', () {
      expect(loungeDragLiftCells(1), lessThan(1.0));
      // 맨 아래줄 칸의 가운데·아래쪽 3/4 어디서든 row 7.
      for (final py in [7.3, 7.5, 7.9, 7.99]) {
        expect(
          anchorForPointer(3.5, py, 1, 1),
          const LoungeBlockPos(3, 7),
          reason: 'pointer y=$py',
        );
      }
      // 예전 계산(들어 올림 1.2칸 + 반올림)으로는 보드 안에서 row 7이 나올 수 없었다.
      final oldRow = (7.99 - 0.5 - 1.2).round();
      expect(oldRow, lessThan(7));
    });

    test('보드 중간은 평소처럼 반올림, 위로 너무 멀면 그대로', () {
      expect(anchorForPointer(2.5, 4.5, 1, 1), const LoungeBlockPos(2, 4));
      expect(anchorForPointer(2.5, 6.6, 1, 1), const LoungeBlockPos(2, 6));
      // 세로 2칸 막대도 아래 가장자리에서 마지막 행(6)으로 붙는다.
      expect(anchorForPointer(3.0, 7.6, 1, 2), const LoungeBlockPos(3, 6));
      // 오른쪽·아래로 조금 넘치면 가장자리로 클램핑.
      expect(
        loungeDragAnchor(
          topLeftXCells: 7.9,
          topLeftYCells: 7.6,
          pieceWidth: 1,
          pieceHeight: 1,
        ),
        const LoungeBlockPos(7, 7),
      );
      expect(
        loungeDragAnchor(
          topLeftXCells: -0.9,
          topLeftYCells: -1.2,
          pieceWidth: 1,
          pieceHeight: 1,
        ),
        const LoungeBlockPos(0, 0),
      );
      // 너무 멀리 벗어나면 보정하지 않는다(놓기 실패).
      expect(
        loungeDragAnchor(
          topLeftXCells: 2,
          topLeftYCells: 10,
          pieceWidth: 1,
          pieceHeight: 1,
        ).y,
        10,
      );
    });
  });

  group('스킬 해금·레벨·장착(별빛 파편·영속·하위 호환)', () {
    Future<(ProviderContainer, SharedPreferences)> make(
      Map<String, Object> v,
    ) async {
      SharedPreferences.setMockInitialValues(v);
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      return (c, prefs);
    }

    test('처음엔 별빛 폭발만 지급·장착, 예전 강화 기록은 그대로 읽힌다', () async {
      final (c, _) = await make({
        StorageKeys.loungeBlockUpgradesV1: jsonEncode({
          'stone_delay': 2,
          'combo_boost': 1,
        }),
      });
      final loadout = c.read(loungeSkillControllerProvider);
      expect(loadout.equipped, [LoungeSkillKind.red]);
      expect(loadout.levelOf(LoungeSkillKind.red), 1);
      expect(loadout.isUnlocked(LoungeSkillKind.blue), isFalse);
      final levels = c.read(loungeBlockUpgradeControllerProvider);
      expect(levels.of(LoungeBlockUpgrade.stoneDelay), 2);
      expect(levels.of(LoungeBlockUpgrade.gaugeCharge), 0);
      expect(levels.of(LoungeBlockUpgrade.comboGauge), 0);
      expect(levels.toBoosts().skillChargeRate, 1);
      expect(levels.toBoosts().comboSkillChargeBoost, 1);
      expect(LoungeBlockUpgrade.values.map((u) => u.title).toList(), [
        '점수 배율',
        '콤보 효과 강화',
        '호롱 등불 확률',
        '장애물 저항',
        '손패 교체권',
        '스킬 게이지 충전',
      ]);
    });

    test(
      '별빛 파편으로 해금(빈 슬롯이면 자동 장착)·레벨업, 슬롯은 3개까지, 다시 열어도 남는다(구슬은 그대로)',
      () async {
        final (c, prefs) = await make({
          StorageKeys.starlightShardWalletV1: _shards(30),
          StorageKeys.horongOrbWallet: _wallet(9),
        });
        final ctl = c.read(loungeSkillControllerProvider.notifier);
        expect(
          await ctl.levelUp(LoungeSkillKind.blue),
          LoungeSkillOutcome.locked,
        );
        expect(
          await ctl.unlock(LoungeSkillKind.blue),
          LoungeSkillOutcome.unlocked,
        );
        expect(c.read(starlightShardControllerProvider).balance, 28);
        expect(
          c.read(horongOrbControllerProvider).balance,
          9,
          reason: '구슬은 플레이 입장 전용이라 해금에 쓰지 않는다',
        );
        expect(
          await ctl.unlock(LoungeSkillKind.blue),
          LoungeSkillOutcome.alreadyUnlocked,
        );
        expect(
          await ctl.unlock(LoungeSkillKind.yellow),
          LoungeSkillOutcome.unlocked,
        );
        expect(
          await ctl.unlock(LoungeSkillKind.orange),
          LoungeSkillOutcome.unlocked,
        );
        final s = c.read(loungeSkillControllerProvider);
        expect(s.equipped, [
          LoungeSkillKind.red,
          LoungeSkillKind.blue,
          LoungeSkillKind.yellow,
        ]);
        expect(s.isEquipped(LoungeSkillKind.orange), isFalse, reason: '슬롯이 가득');
        expect(
          await ctl.toggleEquip(LoungeSkillKind.orange),
          LoungeSkillOutcome.slotsFull,
        );
        expect(
          await ctl.toggleEquip(LoungeSkillKind.red),
          LoungeSkillOutcome.unequipped,
        );
        expect(
          await ctl.toggleEquip(LoungeSkillKind.orange),
          LoungeSkillOutcome.equipped,
        );
        expect(
          await ctl.levelUp(LoungeSkillKind.orange),
          LoungeSkillOutcome.leveledUp,
        );
        expect(
          c.read(starlightShardControllerProvider).history.first.reason,
          'lounge_block_skill_level',
        );
        expect(c.read(horongOrbControllerProvider).history, isEmpty);
        expect(c.read(horongOrbControllerProvider).balance, 9);

        final again = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(again.dispose);
        final s2 = again.read(loungeSkillControllerProvider);
        expect(s2.equipped, [
          LoungeSkillKind.blue,
          LoungeSkillKind.yellow,
          LoungeSkillKind.orange,
        ]);
        expect(s2.levelOf(LoungeSkillKind.orange), 2);
        expect(
          s2.equippedSkills.last,
          const LoungeEquippedSkill(LoungeSkillKind.orange, 2),
        );
      },
    );

    test('별빛 파편이 모자라면 해금되지 않고, 최고 레벨이면 더 쓰지 않는다(구슬은 그대로)', () async {
      final (c, _) = await make({
        StorageKeys.starlightShardWalletV1: _shards(1),
        StorageKeys.horongOrbWallet: _wallet(20),
        StorageKeys.loungeBlockSkillsV1: jsonEncode({
          'levels': {'red': 5},
          'equipped': ['red', 'unknown', 'blue'],
        }),
      });
      final ctl = c.read(loungeSkillControllerProvider.notifier);
      expect(c.read(loungeSkillControllerProvider).equipped, [
        LoungeSkillKind.red,
      ], reason: '잠긴/모르는 스킬은 장착에서 뺀다');
      expect(
        await ctl.unlock(LoungeSkillKind.whiteHole),
        LoungeSkillOutcome.notEnoughShards,
      );
      expect(await ctl.levelUp(LoungeSkillKind.red), LoungeSkillOutcome.maxed);
      expect(c.read(starlightShardControllerProvider).balance, 1);
      expect(c.read(horongOrbControllerProvider).balance, 20);
    });

    test('개발자 계정은 별빛 파편 0개로 해금·강화하고 구슬은 그대로다', () async {
      final (c, _) = await make({
        StorageKeys.googleUserEmail: AdminConfig.googleEmail,
      });
      final ctl = c.read(loungeSkillControllerProvider.notifier);
      expect(
        await ctl.unlock(LoungeSkillKind.blackHole),
        LoungeSkillOutcome.unlocked,
      );
      for (var i = 0; i < 4; i++) {
        expect(
          await ctl.levelUp(LoungeSkillKind.blackHole),
          LoungeSkillOutcome.leveledUp,
        );
      }
      expect(
        c
            .read(loungeSkillControllerProvider)
            .levelOf(LoungeSkillKind.blackHole),
        5,
      );
      expect(c.read(starlightShardControllerProvider).totalSpent, 0);
      expect(c.read(horongOrbControllerProvider).totalSpent, 0);
    });
  });

  group('화면 · 스킬 발동·타격 연출·타일 강화 페이지', () {
    Future<SharedPreferences> setup(
      WidgetTester tester,
      int orbs, {
      String? email,
      int shards = 0,
    }) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        StorageKeys.horongOrbWallet: _wallet(orbs),
        StorageKeys.starlightShardWalletV1: _shards(shards),
        StorageKeys.customDisplayName: '모페학생',
        StorageKeys.googleUserEmail: ?email,
      });
      return SharedPreferences.getInstance();
    }

    Widget app(SharedPreferences prefs, Widget home) => ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        loungeBlockRemoteRankingProvider.overrideWithValue(null),
        loungeBlockSignedInUidProvider.overrideWithValue(null),
      ],
      child: MaterialApp(home: home),
    );

    List<List<int>> filled() =>
        List.generate(8, (y) => List.generate(8, (x) => (x + y) % 5 + 1));

    testWidgets('게이지가 차면 스킬을 장전 → 칸 미리보기 → 같은 칸을 다시 눌러 발동', (tester) async {
      final prefs = await setup(tester, 1);
      final eng = LoungeBlockEngine.fromState(
        board: filled(),
        hand: [_single(1), _single(2), _single(3)],
        skillCharge: 100,
      );
      await tester.pumpWidget(
        app(
          prefs,
          LoungeBlockGameScreen(
            engine: eng,
            skills: const [
              LoungeEquippedSkill(LoungeSkillKind.red, 1),
              LoungeEquippedSkill(LoungeSkillKind.orange, 1),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lounge-skill-gauge')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('lounge-skill-btn-red')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('lounge-skill-btn-orange')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('lounge-skill-btn-red')));
      await tester.pump();
      expect(find.byKey(const ValueKey('lounge-skill-banner')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lounge-cell-3-3')));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('lounge-skill-preview-2-2')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('lounge-skill-preview-4-4')),
        findsOneWidget,
      );
      expect(eng.cellAt(3, 3), isNot(_e), reason: '첫 번째 탭은 미리보기만');

      await tester.tap(find.byKey(const ValueKey('lounge-cell-3-3')));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('lounge-skill-effect')),
        findsOneWidget,
        reason: '프로필 → 보드 연출',
      );
      expect(eng.cellAt(3, 3), _e, reason: '엔진은 바로 반영');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lounge-skill-effect')), findsNothing);
      expect(eng.skillStage, 0);
      expect(_text(tester, 'lounge-game-score'), formatLoungeScore(eng.score));
      expect(eng.score, greaterThan(0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('유성 스파크는 누르면 바로 발동, 소용돌이는 방향 버튼으로 발동', (tester) async {
      final prefs = await setup(tester, 1);
      final eng = LoungeBlockEngine.fromState(
        board: filled(),
        hand: [_single(1), _single(2), _single(3)],
        skillCharge: 200,
      );
      await tester.pumpWidget(
        app(
          prefs,
          LoungeBlockGameScreen(
            engine: eng,
            skills: const [
              LoungeEquippedSkill(LoungeSkillKind.orange, 1),
              LoungeEquippedSkill(LoungeSkillKind.blackHole, 1),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-skill-btn-orange')));
      await tester.pumpAndSettle();
      expect(eng.skillStage, 0, reason: '2단계를 모두 소비');
      expect(eng.score, greaterThan(0));

      final eng2 = LoungeBlockEngine.fromState(
        board: filled(),
        hand: [_single(1), _single(2), _single(3)],
        skillCharge: 100,
      );
      await tester.pumpWidget(
        app(
          prefs,
          LoungeBlockGameScreen(
            key: const ValueKey('second-run'),
            engine: eng2,
            skills: const [LoungeEquippedSkill(LoungeSkillKind.blackHole, 1)],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('lounge-skill-btn-blackHole')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('lounge-cell-4-4')));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('lounge-skill-dir-left')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('lounge-skill-dir-up')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lounge-skill-dir-left')));
      await tester.pumpAndSettle();
      for (var x = 1; x <= 4; x++) {
        expect(eng2.cellAt(x, 4), _e, reason: '왼쪽 사거리 3 + 중심');
      }
      expect(eng2.cellAt(5, 4), isNot(_e));
      expect(eng2.blocksCleared, 4);
      expect(tester.takeException(), isNull);
    });

    testWidgets('강철 타일과 연쇄가 깨질 때 연출이 끝까지 재생되고 화면이 깨지지 않는다', (tester) async {
      final prefs = await setup(tester, 1);
      final b = _emptyBoard()
        ..[0][0] = 1
        ..[0][1] = 1
        ..[0][2] = 1
        ..[1][1] = LoungeBlockCell.steel;
      final eng = LoungeBlockEngine.fromState(
        board: b,
        hand: [_single(1), _single(2), _single(3)],
      );
      await tester.pumpWidget(app(prefs, LoungeBlockGameScreen(engine: eng)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-hand-0')));
      await tester.tap(find.byKey(const ValueKey('lounge-cell-3-0')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text('CRACK!'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(eng.cellAt(1, 1), LoungeBlockCell.crackedSteel);
      expect(_text(tester, 'lounge-game-score'), '425');
      expect(find.text('CRACK!'), findsNothing, reason: '떠오르는 글자는 사라진다');
      expect(tester.takeException(), isNull);
    });

    for (final reducedMotion in [false, true]) {
      testWidgets('clean celebration (reduced motion: $reducedMotion)', (
        tester,
      ) async {
        final prefs = await setup(tester, 1);
        final engine = LoungeBlockEngine.fromState(
          board: _emptyBoard()..[0].setRange(0, 3, [1, 1, 1]),
          hand: [_single(1), _single(2), _single(3)],
        );
        await tester.pumpWidget(
          app(
            prefs,
            Builder(
              builder: (context) {
                return MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(disableAnimations: reducedMotion),
                  child: LoungeBlockGameScreen(engine: engine),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        final bonus = find.byKey(const ValueKey('lounge-clean-flight'));
        final pulse = find.byKey(const ValueKey('lounge-clean-score-pulse'));
        final board = find.byKey(const ValueKey('lounge-game-board'));
        final score = find.byKey(const ValueKey('lounge-game-score'));
        expect(bonus, findsNothing);
        await tester.tap(find.byKey(const ValueKey('lounge-hand-0')));
        await tester.tap(find.byKey(const ValueKey('lounge-cell-3-0')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 160));
        expect(find.text('CLEAN BONUS'), findsOneWidget);
        expect(tester.widget<Text>(bonus).data, '+3,000');
        expect(engine.score, 3400);
        expect(tester.widget<Text>(score).data, '3,400');
        final start = tester.getCenter(bonus);
        expect((tester.getCenter(board) - start).distance, lessThan(20));
        await tester.pump(const Duration(milliseconds: 300));
        if (reducedMotion) {
          expect(tester.getCenter(bonus), start);
          expect(pulse, findsNothing);
        } else {
          expect(tester.getCenter(bonus).dx, greaterThan(start.dx + 30));
          expect(
            (tester.getCenter(score) - tester.getCenter(bonus)).distance,
            lessThan((tester.getCenter(score) - start).distance),
          );
        }
        // Input still reaches the board underneath the effect.
        await tester.tap(find.byKey(const ValueKey('lounge-hand-1')));
        await tester.tap(find.byKey(const ValueKey('lounge-cell-4-4')));
        expect(engine.cellAt(4, 4), 2);
        await tester.pump(const Duration(milliseconds: 240));
        if (reducedMotion) {
          expect(pulse, findsNothing);
          expect(bonus, findsOneWidget);
        } else {
          expect(pulse, findsOneWidget);
          expect(bonus, findsNothing);
        }
        await tester.pump(const Duration(milliseconds: 450));
        await tester.pumpAndSettle();
        expect(pulse, findsNothing);
        expect(bonus, findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('1칸 타일을 드래그해 보드 맨 아래줄(row 7)에 놓는다', (tester) async {
      final prefs = await setup(tester, 1);
      final eng = LoungeBlockEngine.fromState(
        board: _emptyBoard(),
        hand: [_single(1), _single(2), _single(3)],
      );
      await tester.pumpWidget(app(prefs, LoungeBlockGameScreen(engine: eng)));
      await tester.pumpAndSettle();
      final target = tester.getRect(
        find.byKey(const ValueKey('lounge-cell-2-7')),
      );
      final from = tester.getCenter(
        find.byKey(const ValueKey('lounge-hand-0')),
      );
      final g = await tester.startGesture(from);
      await tester.pump();
      // 맨 아래줄 칸 안쪽(아래쪽 1/4)에서 손을 뗀다: 보드 밖으로 나가지 않는다.
      final drop = Offset(target.center.dx, target.top + target.height * 0.8);
      await g.moveTo(Offset((from.dx + drop.dx) / 2, (from.dy + drop.dy) / 2));
      await tester.pump();
      await g.moveTo(drop);
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle();
      expect(eng.cellAt(2, 7), 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('능력치 강화 페이지: 스킬 탭에서 별빛 파편으로 해금·강화·장착하고 게임에 들고 간다(구슬은 그대로)', (
      tester,
    ) async {
      final prefs = await setup(tester, 20, shards: 20);
      await tester.pumpWidget(app(prefs, const LoungeScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-hub-summary-open')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lounge-hub-skills')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lounge-hub-summary-close')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-block-upgrade-open')));
      await tester.pumpAndSettle();
      // 능력치 강화 탭: 주 재료는 별빛 파편이고 구슬(플레이 입장용)은 보이지 않는다.
      expect(find.text('별빛 파편 20'), findsOneWidget);
      expect(find.text('호롱의 구슬 20'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('lounge-tile-tab-skills')));
      await tester.pumpAndSettle();
      // 스킬 탭도 별빛 파편만 보이고 구슬은 없다.
      expect(find.text('별빛 파편 20'), findsOneWidget);
      expect(find.text('호롱의 구슬 20'), findsNothing);
      expect(find.byKey(const ValueKey('lounge-tile-orb-badge')), findsNothing);
      for (final k in LoungeSkillKind.values) {
        await tester.ensureVisible(
          find.byKey(ValueKey('lounge-skill-card-${k.id}')),
        );
        expect(
          find.byKey(ValueKey('lounge-skill-card-${k.id}')),
          findsOneWidget,
          reason: k.id,
        );
      }
      await tester.ensureVisible(
        find.byKey(const ValueKey('lounge-skill-unlock-blue')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-skill-unlock-blue')));
      await tester.pumpAndSettle();
      expect(_text(tester, 'lounge-skill-level-blue'), 'Lv.1 / 5');
      expect(
        find.byKey(const ValueKey('lounge-skill-equipped-blue')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('lounge-skill-levelup-blue')),
      );
      await tester.tap(find.byKey(const ValueKey('lounge-skill-levelup-blue')));
      await tester.pumpAndSettle();
      expect(_text(tester, 'lounge-skill-level-blue'), 'Lv.2 / 5');
      expect(StarlightShardRepository(prefs).load().balance, 20 - 2 - 2);
      expect(
        HorongOrbRepository(prefs).load().balance,
        20,
        reason: '구슬은 입장 전용이라 그대로다',
      );
      final saved =
          jsonDecode(prefs.getString(StorageKeys.loungeBlockSkillsV1)!) as Map;
      expect(saved['equipped'], ['red', 'blue']);
      expect((saved['levels'] as Map)['blue'], 2);

      await tester.tap(find.byKey(const ValueKey('lounge-tile-tab-upgrades')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('lounge-upgrade-card-gauge_charge')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('lounge-tile-upgrade-back')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-hub-summary-open')));
      await tester.pumpAndSettle();
      expect(
        find.text('파도 쓸기 Lv.2'),
        findsOneWidget,
        reason: '기록·재화 안내 팝업에 장착 스킬 표시',
      );
      await tester.tap(find.byKey(const ValueKey('lounge-hub-summary-close')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('lounge-block-solo-open')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-block-start')));
      await tester.pumpAndSettle();
      expect(find.byType(LoungeBlockGameScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('lounge-skill-btn-red')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('lounge-skill-btn-blue')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('손패 모양 · 장애물 등장 연출 · 효과음', () {
    test('십자(+) 5칸 모양은 손패에 나오지 않는다', () {
      const cross = {'1,0', '0,1', '1,1', '2,1', '1,2'};
      expect(
        LoungeBlockPiece.shapes,
        hasLength(LoungeBlockPiece.shapeWeights.length),
      );
      for (final shape in LoungeBlockPiece.shapes) {
        expect(shape.length, lessThanOrEqualTo(4));
        expect(shape.map((c) => '${c.x},${c.y}').toSet(), isNot(cross));
      }
      var seen = 0;
      for (var seed = 0; seed < 300; seed++) {
        final eng = LoungeBlockEngine(random: dm.Random(seed));
        for (final p in eng.hand) {
          seen++;
          expect(p.cells.length, lessThanOrEqualTo(4), reason: 'seed $seed');
        }
      }
      expect(seen, 900);
    });

    test('낙하 바운스 곡선: 1.45배·-20px에서 떨어져 0.92로 눌렸다가 1.0으로', () {
      expect(loungeSpawnDropScale(0), closeTo(1.45, 1e-9));
      expect(loungeSpawnDropScale(loungeSpawnLandAt), closeTo(0.92, 1e-9));
      expect(loungeSpawnDropScale(1), closeTo(1.0, 1e-6));
      expect(loungeSpawnDropDy(0), closeTo(-20, 1e-9));
      expect(loungeSpawnDropDy(loungeSpawnLandAt), closeTo(0, 1e-9));
      expect(loungeSpawnDropDy(1), closeTo(0, 1e-6));
      final rock = loungeSpawnDropDuration(steel: false).inMilliseconds;
      final steel = loungeSpawnDropDuration(steel: true).inMilliseconds;
      expect(rock, inInclusiveRange(360, 460));
      expect(steel, inInclusiveRange(360, 460));
      expect(steel, greaterThan(rock), reason: '강철이 더 묵직하게');
    });

    test('블록깨기 전용 배경음 에셋이 프로젝트 안에 있다', () {
      expect(LoungeBlockBgm.asset, 'assets/audio/lounge_block/bgm.mp3');
      expect(File(LoungeBlockBgm.asset).existsSync(), isTrue);
    });

    test('효과음: 스킬 8종 발동·임팩트 소리가 모두 있고, 파일이 프로젝트 안에 있다', () {
      final casts = {
        for (final k in LoungeSkillKind.values) LoungeBlockSound.castOf(k),
      };
      final impacts = {
        for (final k in LoungeSkillKind.values) LoungeBlockSound.impactOf(k),
      };
      expect(casts, hasLength(8));
      expect(impacts, hasLength(8));
      for (final s in LoungeBlockSound.values) {
        expect(
          s.asset,
          anyOf(
            startsWith('assets/audio/lounge_block/'),
            startsWith('assets/sound/'),
          ),
        );
        expect(File(s.asset).existsSync(), isTrue, reason: s.asset);
        expect(s.volume, inInclusiveRange(0.0, 1.0));
      }
      final steps = [
        const LoungeBlockClearStep(
          combo: 1,
          cleared: [
            LoungeBlockPos(0, 0),
            LoungeBlockPos(1, 0),
            LoungeBlockPos(2, 0),
            LoungeBlockPos(3, 0),
          ],
          colors: [4, 4, 4, 4],
          points: 400,
          cracked: [LoungeBlockPos(0, 1)],
        ),
        const LoungeBlockClearStep(
          combo: 2,
          cleared: [
            LoungeBlockPos(0, 2),
            LoungeBlockPos(1, 2),
            LoungeBlockPos(2, 2),
            LoungeBlockPos(3, 2),
            LoungeBlockPos(4, 2),
          ],
          colors: [1, 1, 1, 1, LoungeBlockCell.crackedSteel],
          points: 500,
        ),
      ];
      final sounds = loungeStepSounds(steps);
      expect(sounds.map((e) => e.$1).toList(), [
        LoungeBlockSound.impactBlue,
        LoungeBlockSound.steelCrack,
        LoungeBlockSound.impactRed,
        LoungeBlockSound.combo2,
        LoungeBlockSound.steelBreak,
      ]);
      expect(sounds[2].$2, 180, reason: '연쇄 연출 지연과 맞춘다');
    });
  });

  group('화면 · 장애물 등장 애니메이션 · 효과음 연결', () {
    Future<SharedPreferences> setup(
      WidgetTester tester, {
      bool sfxOn = true,
    }) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        StorageKeys.horongOrbWallet: _wallet(1),
        StorageKeys.customDisplayName: '모페학생',
        StorageKeys.soundEffectsEnabled: sfxOn,
      });
      return SharedPreferences.getInstance();
    }

    Widget app(SharedPreferences prefs, Widget home, _RecordingSfx sfx) =>
        ProviderScope(
          key: ObjectKey(sfx),
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            loungeBlockRemoteRankingProvider.overrideWithValue(null),
            loungeBlockSignedInUidProvider.overrideWithValue(null),
            loungeBlockSfxProvider.overrideWithValue(sfx),
          ],
          child: MaterialApp(home: home),
        );

    Finder keyPrefix(String prefix) => find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith(prefix),
    );

    testWidgets('바위·강철이 위에서 떨어져 쿵 착지하고, 이펙트·STEEL!·착지음이 재생된 뒤 정리된다', (
      tester,
    ) async {
      final prefs = await setup(tester);
      final sfx = _RecordingSfx();
      final eng = LoungeBlockEngine.fromState(
        board: _emptyBoard(),
        hand: [_single(1), _single(2), _single(3)],
        wave: 25,
        turnsUntilStones: 1,
      );
      await tester.pumpWidget(
        app(prefs, LoungeBlockGameScreen(engine: eng), sfx),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lounge-hand-0')));
      await tester.tap(find.byKey(const ValueKey('lounge-cell-0-0')));
      await tester.pump();

      var rocks = 0;
      var steels = 0;
      for (var y = 0; y < 8; y++) {
        for (var x = 0; x < 8; x++) {
          if (eng.cellAt(x, y) == LoungeBlockCell.stone) rocks++;
          if (eng.cellAt(x, y) == LoungeBlockCell.steel) steels++;
        }
      }
      expect(rocks + steels, LoungeBlockRules.stonesForWave(25));
      expect(steels, greaterThan(0), reason: '위험도 25면 강철이 섞인다');
      expect(keyPrefix('lounge-spawn-drop-'), findsNWidgets(rocks + steels));
      expect(keyPrefix('lounge-spawn-fx-'), findsNWidgets(rocks + steels));
      expect(find.byKey(const ValueKey('lounge-game-popup')), findsOneWidget);

      expect(find.text('STEEL!'), findsNothing, reason: '착지 전에는 아직');
      var steelSeen = false;
      for (var i = 0; i < 16 && !steelSeen; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        final n = find.text('STEEL!').evaluate().length;
        expect(n, lessThanOrEqualTo(1), reason: '강철 착지에 맞춰 한 번만');
        steelSeen = n == 1;
      }
      expect(steelSeen, isTrue);
      expect(find.byType(LoungeObstacleDrop), findsWidgets);

      await tester.pumpAndSettle();
      expect(keyPrefix('lounge-spawn-fx-'), findsNothing, reason: '연출이 끝나면 정리');
      expect(keyPrefix('lounge-spawn-drop-'), findsNothing);
      expect(find.text('STEEL!'), findsNothing);
      expect(
        sfx.played.where((s) => s == LoungeBlockSound.obstacleLand),
        hasLength(rocks + steels),
      );
      expect(
        sfx.played.where((s) => s == LoungeBlockSound.steelGlint),
        hasLength(steels),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('스킬 발동음·임팩트음이 나고, 효과음 설정을 끄면 아무 소리도 내지 않는다', (tester) async {
      for (final on in [true, false]) {
        final prefs = await setup(tester, sfxOn: on);
        final sfx = _RecordingSfx();
        final eng = LoungeBlockEngine.fromState(
          board: List.generate(
            8,
            (y) => List.generate(8, (x) => (x + y) % 5 + 1),
          ),
          hand: [_single(1), _single(2), _single(3)],
          skillCharge: 100,
        );
        await tester.pumpWidget(
          app(
            prefs,
            LoungeBlockGameScreen(
              key: ValueKey('sfx-$on'),
              engine: eng,
              skills: const [LoungeEquippedSkill(LoungeSkillKind.orange, 1)],
            ),
            sfx,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('lounge-skill-btn-orange')));
        await tester.pumpAndSettle();
        expect(eng.skillStage, 0);
        if (on) {
          expect(sfx.played.first, LoungeBlockSound.skillOrange);
          expect(sfx.played, contains(LoungeBlockSound.impactOrange));
        } else {
          expect(sfx.played, isEmpty);
        }
        expect(tester.takeException(), isNull);
      }
    });
  });
}

class _RecordingSfx implements LoungeBlockSfx {
  final List<LoungeBlockSound> played = [];
  @override
  void play(
    LoungeBlockSound sound, {
    Duration delay = Duration.zero,
    double gain = 1.0,
  }) => played.add(sound);
  @override
  void dispose() {}
}
