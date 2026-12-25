// 4층 로비 v2(시뮬레이션 룸 입구 포함)와 「블록게임」 허브(예전 휴게실).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/floor4/presentation/floor4_hub_screen.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/lounge/presentation/lounge_screen.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_tile_upgrade_screen.dart';
import 'package:morpheusmath/features/social/sim_room/sim_room_screen.dart';

void main() {
  Future<SharedPreferences> prefsFor() async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: jsonEncode({'balance': 5}),
      StorageKeys.customDisplayName: '모페학생',
    });
    return SharedPreferences.getInstance();
  }

  Widget app(SharedPreferences prefs, Widget home, {double scale = 1}) =>
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          loungeBlockRemoteRankingProvider.overrideWithValue(null),
          loungeBlockSignedInUidProvider.overrideWithValue(null),
        ],
        child: MaterialApp(
          builder: (c, ch) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: ch!,
          ),
          home: home,
        ),
      );

  void setView(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  test('4층 로비는 보완된 v2 배경(시뮬레이션 룸 입구 포함)을 쓴다', () {
    expect(
      Floor4HubScreen.backgroundAsset,
      'assets/image/intro/lobby_floor4_v2.webp',
    );
    expect(Floor4HubScreen.imageSize, const Size(1280, 720));
  });

  const sizes = [
    Size(800, 360),
    Size(915, 412),
    Size(1280, 800),
    Size(1280, 720),
  ];

  for (final size in sizes) {
    testWidgets(
      '4층 로비 네 입구 이름판·누르는 자리 ${size.width.toInt()}×${size.height.toInt()}',
      (tester) async {
        setView(tester, size);
        final prefs = await prefsFor();
        await tester.pumpWidget(app(prefs, const Floor4HubScreen()));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        for (final label in ['블록게임', 'IQ측정실', '기억보관소', '시뮬레이션 룸']) {
          expect(find.text(label), findsOneWidget, reason: label);
        }
        expect(find.text('휴게실'), findsNothing);
        expect(find.bySemanticsLabel('블록게임'), findsWidgets);
        for (final k in [
          'floor4-lounge-open',
          'floor4-iq-open',
          'floor4-archive-open',
          'floor4-simroom-open',
        ]) {
          final r = tester.getRect(find.byKey(ValueKey(k)));
          expect(r.width, greaterThan(40), reason: k);
          // 배경이 cover로 화면을 채우므로 가장자리 입구는 화면 밖으로
          // 조금 잘릴 수 있다. 누르는 자리가 화면 안에 충분히 보이는지 확인한다.
          final visibleLeft = r.left < 0 ? 0.0 : r.left;
          final visibleRight = r.right > size.width ? size.width : r.right;
          expect(visibleRight - visibleLeft, greaterThan(40), reason: k);
          expect(r.center.dx >= 0 && r.center.dx <= size.width, isTrue, reason: k);
        }
        final sim = tester.getRect(
          find.byKey(const ValueKey('floor4-simroom-open')),
        );
        final archive = tester.getRect(
          find.byKey(const ValueKey('floor4-archive-open')),
        );
        expect(sim.left, greaterThanOrEqualTo(archive.right));
      },
    );
  }

  testWidgets('4층 로비 시뮬레이션 룸 문을 누르면 시뮬레이션 룸이 열린다', (tester) async {
    setView(tester, const Size(1280, 800));
    final prefs = await prefsFor();
    await tester.pumpWidget(app(prefs, const Floor4HubScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    // 키는 HubTapObject 안쪽 빈 상자라 누르는 자리(HubTapObject)가 먼저 받는다.
    await tester.tap(
      find.byKey(const ValueKey('floor4-simroom-open')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.byType(SocialSimRoomScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('simroom-sail')), findsOneWidget);
  });

  for (final size in sizes) {
    for (final scale in [1.0, 1.3]) {
      testWidgets(
        '블록게임 허브 ${size.width.toInt()}×${size.height.toInt()} 글자 ${(scale * 100).toInt()}%',
        (tester) async {
          setView(tester, size);
          final prefs = await prefsFor();
          await tester.pumpWidget(
            app(prefs, const LoungeScreen(), scale: scale),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          // 이름·옛 기능
          expect(find.text('블록게임'), findsOneWidget);
          expect(find.text('휴게실'), findsNothing);
          expect(find.text('능력치 강화'), findsOneWidget);
          expect(find.text('타일 강화'), findsNothing);
          expect(find.text('대항해 모페 거상'), findsNothing);
          expect(
            find.byKey(const ValueKey('lounge-sail-portal')),
            findsNothing,
          );
          // 첫 페이지: 혼자하기 · 같이하기 · 능력치 강화 큰 카드 + 오른쪽 위 작은 버튼
          for (final k in [
            'lounge-block-card',
            'lounge-block-solo-open',
            'lounge-block-pvp-open',
            'lounge-block-upgrade-open',
            'lounge-hub-info',
            'lounge-hub-ranking-open',
            'lounge-hub-summary-open',
            'lounge-shard-balance',
          ]) {
            expect(find.byKey(ValueKey(k)), findsOneWidget, reason: k);
          }
          for (final t in ['어떻게 놀까요?', '혼자하기', '같이하기']) {
            expect(find.text(t), findsOneWidget, reason: t);
          }
          final solo = tester.getRect(
            find.byKey(const ValueKey('lounge-block-solo-open')),
          );
          final together = tester.getRect(
            find.byKey(const ValueKey('lounge-block-pvp-open')),
          );
          final up = tester.getRect(
            find.byKey(const ValueKey('lounge-block-upgrade-open')),
          );
          expect(solo.overlaps(together), isFalse);
          expect(together.overlaps(up), isFalse);
          expect(up.bottom, lessThanOrEqualTo(size.height + 0.5));
          expect(solo.left, greaterThanOrEqualTo(-0.5));

          // 기록·재화 안내 팝업: 예전 허브의 기록·재화·장착 스킬·하는 방법·강화 현황
          await tester.tap(
            find.byKey(const ValueKey('lounge-hub-summary-open')),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          for (final k in [
            'lounge-hub-stat-best',
            'lounge-hub-stat-orbs',
            'lounge-hub-stat-shards',
            'lounge-hub-stat-upgrades',
            'lounge-hub-skills',
            'lounge-hub-howto',
            'lounge-hub-board-preview',
            'lounge-hub-upgrades',
            'lounge-hub-orb-guide',
            'lounge-hub-orb-guide-orb',
            'lounge-hub-orb-guide-shard',
          ]) {
            expect(find.byKey(ValueKey(k)), findsOneWidget, reason: k);
          }
          for (final u in LoungeBlockUpgrade.values) {
            expect(
              find.byKey(ValueKey('lounge-hub-up-${u.id}')),
              findsOneWidget,
            );
          }
          // 재화 역할 구분 안내: 구슬 = 입장용, 별빛 파편 = 기본 문제 랜덤 획득 · 능력치 강화 재료
          final orbGuide = tester
              .widget<Text>(find.byKey(const ValueKey('lounge-hub-orb-guide-orb')))
              .data!;
          expect(orbGuide, contains('입장'));
          final shardGuide = tester
              .widget<Text>(find.byKey(const ValueKey('lounge-hub-orb-guide-shard')))
              .data!;
          expect(shardGuide, contains('기본 문제'));
          expect(shardGuide, contains('높은 등급을 받을수록 별빛 파편이 더 잘 나와요'));
          expect(shardGuide, contains('능력치 강화'));
          await tester.ensureVisible(
            find.byKey(const ValueKey('lounge-hub-up-combo_boost')),
          );
          await tester.pump();
          await tester.tap(
            find.byKey(const ValueKey('lounge-hub-summary-close')),
          );
          await tester.pumpAndSettle();

          // 랭킹 팝업
          await tester.tap(
            find.byKey(const ValueKey('lounge-hub-ranking-open')),
          );
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('lounge-ranking-board')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          await tester.tap(find.text('닫기'));
          await tester.pumpAndSettle();
          expect(find.byKey(const ValueKey('lounge-orb-balance')), findsOneWidget);

          // 혼자하기 페이지: 무한 모드·스피드 모드 시작 버튼이 화면 안에 있다.
          await tester.tap(
            find.byKey(const ValueKey('lounge-block-solo-open')),
          );
          await tester.pumpAndSettle();
          expect(find.byType(LoungeBlockSoloScreen), findsOneWidget);
          expect(tester.takeException(), isNull);
          for (final k in [
            'lounge-block-start',
            'lounge-block-speed-open',
            'lounge-solo-horong-open',
            'lounge-solo-upgrade-open',
          ]) {
            final r = tester.getRect(find.byKey(ValueKey(k)));
            expect(r.bottom, lessThanOrEqualTo(size.height + 0.5), reason: k);
            expect(r.top, greaterThanOrEqualTo(-0.5), reason: k);
          }
          await tester.pageBack();
          await tester.pumpAndSettle();
          expect(find.text('어떻게 놀까요?'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('블록게임 허브: 구슬(입장용)과 별빛 파편(강화용) 잔액을 따로 보여 준다', (tester) async {
    setView(tester, const Size(1280, 800));
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: jsonEncode({'balance': 5}),
      StorageKeys.starlightShardWalletV1: jsonEncode({'balance': 7}),
      StorageKeys.customDisplayName: '모페학생',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(app(prefs, const LoungeScreen()));
    await tester.pumpAndSettle();
    expect(find.text('호롱의 구슬 5'), findsOneWidget);
    expect(find.text('별빛 파편 7'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lounge-hub-summary-open')));
    await tester.pumpAndSettle();
    expect(find.text('입장용 구슬'), findsOneWidget);
    expect(find.text('강화용 파편'), findsOneWidget);
    expect(find.text('5개'), findsOneWidget);
    expect(find.text('7개'), findsOneWidget);
  });

  testWidgets('블록게임 허브: 강화 단계가 현황 칸에 보인다', (tester) async {
    setView(tester, const Size(1280, 800));
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: jsonEncode({'balance': 5}),
      StorageKeys.customDisplayName: '모페학생',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(app(prefs, const LoungeScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('lounge-hub-summary-open')));
    await tester.pumpAndSettle();
    expect(find.text('Lv.0'), findsWidgets);
    expect(find.text('이렇게 해요'), findsOneWidget);
    expect(find.text('내 강화 현황'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lounge-hub-summary-close')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('lounge-hub-info')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('lounge-hub-info-dialog')),
      findsOneWidget,
    );
  });

  // ── 능력치 강화 화면(예전 타일 강화) ──
  Future<SharedPreferences> prefsWith(Map<String, Object> extra) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: jsonEncode({'balance': 20}),
      StorageKeys.starlightShardWalletV1: jsonEncode({'balance': 12}),
      StorageKeys.customDisplayName: '모페학생',
      ...extra,
    });
    return SharedPreferences.getInstance();
  }

  for (final size in sizes) {
    for (final scale in [1.0, 1.3]) {
      testWidgets(
        '능력치 강화 화면 ${size.width.toInt()}×${size.height.toInt()} 글자 ${(scale * 100).toInt()}%',
        (tester) async {
          setView(tester, size);
          final prefs = await prefsWith({
            StorageKeys.loungeBlockUpgradesV1: jsonEncode({
              'combo_boost': 5,
              'combo_gauge': 2,
              'stone_delay': 3,
            }),
          });
          await tester.pumpWidget(
            app(prefs, const LoungeScreen(), scale: scale),
          );
          await tester.pumpAndSettle();
          await tester.tap(
            find.byKey(const ValueKey('lounge-block-upgrade-open')),
          );
          await tester.pumpAndSettle();
          expect(find.byType(LoungeTileUpgradeScreen), findsOneWidget);
          expect(find.text('능력치 강화'), findsWidgets);
          expect(find.text('타일 강화'), findsNothing);
          // 상단: 별빛 파편(주 재료) · 강화 합계 · 별빛 결정. 구슬은 플레이 입장 전용이라 없다.
          expect(
            find.byKey(const ValueKey('lounge-tile-shard-badge')),
            findsOneWidget,
          );
          expect(find.text('별빛 파편 12'), findsOneWidget);
          expect(
            find.byKey(const ValueKey('lounge-tile-orb-badge')),
            findsNothing,
          );
          expect(find.textContaining('호롱의 구슬'), findsNothing);
          expect(
            find.textContaining('높은 등급을 받을수록 별빛 파편이 더 잘 나와요'),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('lounge-tile-total-badge')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('lounge-tile-crystal-badge')),
            findsOneWidget,
          );
          expect(find.textContaining('강화 합계 Lv.10 / 30'), findsOneWidget);
          // 개편: 왼쪽 목록(첫 두 강화가 위아래로), 오른쪽 고른 강화의 상세.
          final c0 = tester.getRect(
            find.byKey(const ValueKey('lounge-upgrade-card-combo_boost')),
          );
          final c1 = tester.getRect(
            find.byKey(const ValueKey('lounge-upgrade-card-combo_gauge')),
          );
          expect(c1.top, greaterThanOrEqualTo(c0.bottom));
          expect(c1.left, c0.left);
          final detail = tester.getRect(
            find.byKey(
              const ValueKey('lounge-upgrade-detail-combo_boost'),
            ),
          );
          expect(detail.left, greaterThanOrEqualTo(c0.right));
          // 끝까지 내려 보며 여섯 카드를 모두 만든다.
          for (final u in LoungeBlockUpgrade.values) {
            final f = find.byKey(ValueKey('lounge-upgrade-card-${u.id}'));
            await tester.scrollUntilVisible(
              f,
              120,
              scrollable: find
                  .descendant(
                    of: find.byKey(const ValueKey('lounge-upgrade-grid')),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            );
            expect(f, findsOneWidget, reason: u.id);
            await tester.tap(f);
            await tester.pumpAndSettle();
            expect(
              find.byKey(ValueKey('lounge-upgrade-buy-${u.id}')),
              findsOneWidget,
            );
            expect(find.textContaining('구슬 '), findsNothing, reason: '강화 비용에 구슬 표기가 없다');
            expect(tester.takeException(), isNull, reason: u.id);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('능력치 강화: 1280×800에서 강화 6종 목록이 스크롤 없이 한 화면에 들어온다', (tester) async {
    setView(tester, const Size(1280, 800));
    final prefs = await prefsWith({});
    await tester.pumpWidget(app(prefs, const LoungeScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('lounge-block-upgrade-open')));
    await tester.pumpAndSettle();
    for (final u in LoungeBlockUpgrade.values) {
      final r = tester.getRect(
        find.byKey(ValueKey('lounge-upgrade-card-${u.id}')),
      );
      expect(r.bottom, lessThanOrEqualTo(800.5), reason: u.id);
    }
  });

  testWidgets('능력치 강화: MAX 배지는 최고 단계 카드에만, 별빛 파편 버튼으로 단계가 오른다', (tester) async {
    setView(tester, const Size(1280, 800));
    final prefs = await prefsWith({
      StorageKeys.loungeBlockUpgradesV1: jsonEncode({'combo_boost': 5}),
    });
    await tester.pumpWidget(app(prefs, const LoungeScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('lounge-block-upgrade-open')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('lounge-upgrade-max-combo_boost')),
      findsOneWidget,
    );
    expect(find.text('MAX'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('lounge-upgrade-max-lantern')),
      findsNothing,
    );
    final text = tester.widget<Text>(
      find.byKey(const ValueKey('lounge-upgrade-next-combo_boost')),
    );
    expect(text.data, '최고 단계');
    // 최고 단계 버튼은 눌러도 변하지 않는다(비활성).
    final buyMax = tester.widget<FilledButton>(
      find.byKey(const ValueKey('lounge-upgrade-buy-combo_boost')),
    );
    expect(buyMax.onPressed, isNull);
    await tester.tap(
      find.byKey(const ValueKey('lounge-upgrade-card-lantern')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('lounge-upgrade-buy-lantern')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('lounge-upgrade-level-lantern')),
          )
          .data,
      'Lv.1 / 5',
    );
    expect(find.textContaining('강화 합계 Lv.6 / 30'), findsOneWidget);
    expect(find.text('별빛 파편 11'), findsOneWidget, reason: '파편 1개 사용, 구슬은 그대로');
    expect(HorongOrbRepository(prefs).load().balance, 20);
  });

  testWidgets('스킬 탭도 별빛 파편으로 해금하고 구슬 배지·잔액은 그대로다', (tester) async {
    setView(tester, const Size(1280, 800));
    final prefs = await prefsWith({
      StorageKeys.starlightShardWalletV1: jsonEncode({'balance': 10}),
    });
    await tester.pumpWidget(app(prefs, const LoungeTileUpgradeScreen(initialTab: 1)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lounge-tile-skill-tab')), findsOneWidget);
    expect(find.byKey(const ValueKey('lounge-tile-shard-badge')), findsOneWidget);
    expect(find.text('별빛 파편 10'), findsOneWidget);
    expect(find.byKey(const ValueKey('lounge-tile-orb-badge')), findsNothing);
    expect(find.textContaining('호롱의 구슬'), findsNothing);
    expect(find.textContaining('해금 · 별빛 파편'), findsWidgets);
    expect(find.textContaining('해금 · 구슬'), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('lounge-skill-unlock-blue')));
    await tester.tap(find.byKey(const ValueKey('lounge-skill-unlock-blue')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('lounge-skill-level-blue'))).data,
      'Lv.1 / 5',
    );
    expect(find.text('별빛 파편 8'), findsOneWidget, reason: '파랑 해금 2개');
    expect(HorongOrbRepository(prefs).load().balance, 20);
    expect(StarlightShardRepository(prefs).load().balance, 8);
  });
}
