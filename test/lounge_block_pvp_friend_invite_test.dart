// 4층 블록게임 대전 친구 초대: 보내기·중복 방지·만료, 받기 팝업(수락/거절), 대기방 「친구 초대」 버튼.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_doc_store.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_entry.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_friend_invite.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_firestore.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_battle_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_invite_prompt_listener.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_launch.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_lobby_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_tile_sprites.dart';

ValueKey<String> _k(String s) => ValueKey(s);

const _friend = PvpInviteFriend(uid: 'friend', name: '은비', label: '친구');

/// 같은 메모리 저장소를 쓰는 방장·친구 한 쌍.
class _World {
  _World() {
    hostRooms = FirestorePvpRoomService(store, 'host', nowMs: () => now);
    friendRooms = FirestorePvpRoomService(store, 'friend', nowMs: () => now);
    hostInvites = PvpFriendInviteService(store, 'host', nowMs: () => now);
    friendInvites = PvpFriendInviteService(store, 'friend', nowMs: () => now);
  }

  final store = MemoryPvpDocStore();
  int now = 1000000;
  late final FirestorePvpRoomService hostRooms;
  late final FirestorePvpRoomService friendRooms;
  late final PvpFriendInviteService hostInvites;
  late final PvpFriendInviteService friendInvites;

  Future<PvpRoomState> hostRoom([PvpMatchMode mode = PvpMatchMode.friendly]) =>
      hostRooms.createRoom(
        settings: PvpMatchSettings(mode: mode),
        displayName: '방장',
      );

  Future<PvpFriendInvite> invite(PvpRoomState room) => hostInvites.sendInvite(
    roomCode: room.code,
    fromName: '방장',
    friend: _friend,
  );

  PvpFriendInvite? stored(String id) => PvpFriendInvite.fromMap(
    id,
    store.docs[PvpFriendInviteService.invitePath(id)],
  );
}

void main() {
  // ---------------- 서버(보내기 · 중복 · 만료 · 수락/거절) ----------------
  group('친구 초대 서버', () {
    test('방장이 보내면 대기 중 초대가 생기고, 같은 친구에게 겹쳐 보내지 않는다', () async {
      final w = _World();
      final room = await w.hostRoom();
      final inv = await w.invite(room);
      expect(inv.id, '${room.code}_friend');
      expect(w.stored(inv.id)!.status, PvpInviteStatus.pending);
      expect(w.stored(inv.id)!.fromName, '방장');
      expect(w.stored(inv.id)!.mode, PvpMatchMode.friendly);
      expect(
        () => w.invite(room),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('이미 초대'),
          ),
        ),
      );
    });

    test('만료된 초대는 받는 쪽에서 수락할 수 없고, 방장은 다시 보낼 수 있다', () async {
      final w = _World();
      final room = await w.hostRoom();
      final inv = await w.invite(room);
      expect(inv.isActionable(w.now), isTrue);
      w.now += kPvpInviteTtl.inMilliseconds;
      expect(inv.isActionable(w.now), isFalse);
      await expectLater(
        w.friendInvites.accept(inv, rooms: w.friendRooms, displayName: '은비'),
        throwsA(
          isA<StateError>().having((e) => e.message, 'message', contains('시간')),
        ),
      );
      final again = await w.invite(room);
      expect(again.isActionable(w.now), isTrue);
    });

    test('방장이 아니거나 방이 찼거나 시작했으면 보낼 수 없다', () async {
      final w = _World();
      final room = await w.hostRoom();
      await expectLater(
        w.friendInvites.sendInvite(
          roomCode: room.code,
          fromName: '은비',
          friend: const PvpInviteFriend(uid: 'other', name: '다른 친구'),
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('방장만'),
          ),
        ),
      );
      await w.friendRooms.joinByCode(room.code, displayName: '은비');
      await expectLater(
        w.hostInvites.sendInvite(
          roomCode: room.code,
          fromName: '방장',
          friend: const PvpInviteFriend(uid: 'other', name: '다른 친구'),
        ),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        w.hostInvites.sendInvite(
          roomCode: room.code,
          fromName: '방장',
          friend: const PvpInviteFriend(uid: 'host', name: '나'),
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('수락하면 초대 코드 없이 방에 들어가고 accepted가 된다', () async {
      final w = _World();
      final room = await w.hostRoom();
      final inv = await w.invite(room);
      final joined = await w.friendInvites.accept(
        inv,
        rooms: w.friendRooms,
        displayName: '은비',
      );
      expect(joined.code, room.code);
      expect(joined.guest?.uid, 'friend');
      expect(w.stored(inv.id)!.status, PvpInviteStatus.accepted);
      // 한 번 처리한 초대는 다시 수락할 수 없다.
      await expectLater(
        w.friendInvites.accept(inv, rooms: w.friendRooms, displayName: '은비'),
        throwsA(isA<StateError>()),
      );
    });

    test('스킬전 친구 초대를 수락해도 같은 스킬전 규칙이 유지된다', () async {
      final w = _World();
      final room = await w.hostRooms.createRoom(
        settings: const PvpMatchSettings(rule: PvpBattleRule.skills),
        displayName: '방장',
      );
      final inv = await w.invite(room);
      expect(inv.settings.rule, PvpBattleRule.skills);
      final joined = await w.friendInvites.accept(
        inv,
        rooms: w.friendRooms,
        displayName: '은비',
      );
      expect(joined.settings.rule, PvpBattleRule.skills);
      expect(joined.code, room.code);
      expect(joined.ruleCompatible, isTrue);
      expect(w.stored(inv.id)?.status, PvpInviteStatus.accepted);
    });

    test('거절하면 declined, 방이 이미 찼으면 수락이 cancelled로 끝난다', () async {
      final w = _World();
      final room = await w.hostRoom();
      final inv = await w.invite(room);
      await w.friendInvites.decline(inv);
      expect(w.stored(inv.id)!.status, PvpInviteStatus.declined);

      final room2 = await w.hostRoom();
      final inv2 = await w.invite(room2);
      final stranger = FirestorePvpRoomService(
        w.store,
        'stranger',
        nowMs: () => w.now,
      );
      await stranger.joinByCode(room2.code, displayName: '코드로 온 친구');
      await expectLater(
        w.friendInvites.accept(inv2, rooms: w.friendRooms, displayName: '은비'),
        throwsA(isA<StateError>()),
      );
      expect(w.stored(inv2.id)!.status, PvpInviteStatus.cancelled);
    });

    test('받는 쪽 구독은 나에게 온 초대만 받는다', () async {
      final w = _World();
      final got = <PvpFriendInvite>[];
      final sub = w.friendInvites.watchIncoming().listen(got.addAll);
      final room = await w.hostRoom();
      await w.invite(room);
      await w.hostInvites.sendInvite(
        roomCode: room.code,
        fromName: '방장',
        friend: const PvpInviteFriend(uid: 'other', name: '다른 친구'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(got.map((i) => i.toUid).toSet(), {'friend'});
      await sub.cancel();
    });
  });

  // ---------------- 화면 ----------------
  Future<void> pumpApp(WidgetTester t, Widget home, {int orbs = 5}) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(PvpTileSprites.load);
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: jsonEncode({'balance': orbs}),
      StorageKeys.customDisplayName: '모페학생',
    });
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        loungeBlockRemoteRankingProvider.overrideWithValue(null),
        loungeBlockSignedInUidProvider.overrideWithValue(null),
        pvpOnlineRoomServiceProvider.overrideWithValue(null),
        horongOrbAdminBypassProvider.overrideWithValue(false),
        pvpFriendInviteServiceProvider.overrideWithValue(null),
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
  }

  Widget listenerFor(_World w) => PvpInvitePromptListener(
    service: w.friendInvites,
    roomService: w.friendRooms,
    child: const Scaffold(body: Center(child: Text('다른 화면'))),
  );

  group('초대 받기 팝업', () {
    testWidgets('보낸 친구·경기 종류를 보여 주고, 거절하면 declined로 닫힌다', (t) async {
      final w = _World();
      await pumpApp(t, listenerFor(w));
      late PvpFriendInvite inv;
      await t.runAsync(() async => inv = await w.invite(await w.hostRoom()));
      await t.pump();
      await t.pump();
      expect(find.byKey(_k('pvp-invite-dialog')), findsOneWidget);
      expect(find.textContaining('방장님이 블록게임 친선전에 초대했어요'), findsOneWidget);
      await t.tap(find.byKey(_k('pvp-invite-decline')));
      await t.pump();
      await t.pump();
      expect(find.byKey(_k('pvp-invite-dialog')), findsNothing);
      expect(w.stored(inv.id)!.status, PvpInviteStatus.declined);
      // 같은 초대가 바뀌어 다시 흘러와도 또 띄우지 않는다.
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byKey(_k('pvp-invite-dialog')), findsNothing);
    });

    testWidgets('수락하면 방에 자동으로 들어가 대기방 화면으로 간다', (t) async {
      final w = _World();
      await pumpApp(t, listenerFor(w));
      late PvpRoomState room;
      await t.runAsync(() async {
        room = await w.hostRoom();
        await w.invite(room);
      });
      await t.pump();
      await t.pump();
      await t.tap(find.byKey(_k('pvp-invite-accept')));
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
        // 메모리 저장소 트랜잭션(방 참가)이 끝나도록 실제 비동기를 잠깐 돌린다.
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      expect(find.byType(LoungePvpLobbyScreen), findsOneWidget);
      expect(find.byKey(_k('pvp-room-code')), findsOneWidget);
      expect(find.text(room.code), findsOneWidget);
      expect(find.textContaining('모페학생'), findsWidgets);
      expect(
        w.stored(PvpFriendInvite.docId(room.code, 'friend'))!.status,
        PvpInviteStatus.accepted,
      );
      final joined = PvpRoomState.fromMap(
        w.store.docs[FirestorePvpRoomService.roomPath(room.code)],
      )!;
      expect(joined.guest?.uid, 'friend');
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('만료된 초대는 띄우지 않는다', (t) async {
      final w = _World();
      await t.runAsync(() async => w.invite(await w.hostRoom()));
      w.now += kPvpInviteTtl.inMilliseconds + 1;
      await pumpApp(t, listenerFor(w));
      await t.pump();
      expect(find.byKey(_k('pvp-invite-dialog')), findsNothing);
    });

    testWidgets('일반전 초대인데 구슬이 모자라면 안내만 하고 들어가지 않는다', (t) async {
      final w = _World();
      await pumpApp(t, listenerFor(w), orbs: 0);
      late PvpRoomState room;
      await t.runAsync(() async {
        room = await w.hostRoom(PvpMatchMode.ranked);
        await w.invite(room);
      });
      await t.pump();
      await t.pump();
      expect(find.textContaining('일반전에 초대했어요'), findsOneWidget);
      await t.tap(find.byKey(_k('pvp-invite-accept')));
      await t.pump();
      await t.pump();
      expect(find.byKey(_k('lounge-orb-short-dialog')), findsOneWidget);
      final r = PvpRoomState.fromMap(
        w.store.docs[FirestorePvpRoomService.roomPath(room.code)],
      )!;
      expect(r.guest, isNull);
      expect(find.byType(LoungePvpLobbyScreen), findsNothing);
    });
  });

  group('대전 플레이 중 초대 팝업 막기', () {
    setUp(PvpBattlePresence.resetForTest);
    tearDown(PvpBattlePresence.resetForTest);

    Future<void> settle(WidgetTester t) async {
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 100));
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
    }

    testWidgets('대전 중에는 초대가 와도 팝업이 없고, 끝난 뒤에도 그 초대는 다시 뜨지 않는다', (t) async {
      final w = _World();
      await pumpApp(t, listenerFor(w));
      late PvpPracticeSetup setup;
      await t.runAsync(
        () async => setup = await createPvpPracticeMatch(
          settings: const PvpMatchSettings(mode: PvpMatchMode.practiceAi),
          myName: '모페학생',
          seed: 3,
        ),
      );
      final nav = t.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => LoungePvpBattleScreen(
              controller: setup.controller,
              ai: setup.ai,
              countdown: false,
              tickInterval: const Duration(seconds: 30),
              aiInterval: const Duration(seconds: 30),
              autoResult: false,
            ),
          ),
        ),
      );
      await settle(t);
      expect(find.byType(LoungePvpBattleScreen), findsOneWidget);
      expect(PvpBattlePresence.inBattle, isTrue);

      late PvpRoomState room;
      late PvpFriendInvite during;
      await t.runAsync(() async {
        room = await w.hostRoom();
        during = await w.invite(room);
      });
      await settle(t);
      expect(find.byKey(_k('pvp-invite-dialog')), findsNothing);
      // 상대 초대 문서는 그대로 대기 중.
      expect(w.stored(during.id)!.status, PvpInviteStatus.pending);

      // 대전 화면을 닫아도(대전 종료) 대전 중에 온 초대는 튀어나오지 않는다.
      nav.pop();
      await settle(t);
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(LoungePvpBattleScreen), findsNothing);
      expect(PvpBattlePresence.inBattle, isFalse);
      expect(find.byKey(_k('pvp-invite-dialog')), findsNothing);

      // 끝난 뒤 새로 온 초대는 정상적으로 뜬다.
      late PvpFriendInvite after;
      await t.runAsync(() async {
        w.now += 1000;
        final room2 = await w.hostRoom();
        after = await w.invite(room2);
      });
      expect(after.createdAtMs, greaterThan(during.createdAtMs));
      await settle(t);
      expect(find.byKey(_k('pvp-invite-dialog')), findsOneWidget);
      await t.tap(find.byKey(_k('pvp-invite-decline')));
      await settle(t);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('대전 종료 후 새로 도착한 초대는 정상적으로 팝업이 뜬다', (t) async {
      final w = _World();
      await pumpApp(t, listenerFor(w));
      PvpBattlePresence.enter();
      await t.runAsync(() async => w.invite(await w.hostRoom()));
      await settle(t);
      expect(find.byKey(_k('pvp-invite-dialog')), findsNothing);
      PvpBattlePresence.leave();
      await settle(t);
      expect(find.byKey(_k('pvp-invite-dialog')), findsNothing);

      await t.runAsync(() async {
        final room2 = await w.hostRoom();
        await w.invite(room2);
      });
      await settle(t);
      expect(find.byKey(_k('pvp-invite-dialog')), findsOneWidget);
      await t.tap(find.byKey(_k('pvp-invite-decline')));
      await settle(t);
      await t.pumpWidget(const SizedBox());
    });
  });

  group('대기방 「친구 초대」', () {
    Future<void> settle(WidgetTester t) async {
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> createRoom(WidgetTester t) async {
      await t.tap(find.byKey(_k('pvp-together-1v1')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(_k('pvp-way-create')));
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(_k('pvp-room-create')));
      await t.tap(find.byKey(_k('pvp-room-create')));
      await t.pump();
      await t.pump();
    }

    testWidgets('방을 만들면 버튼이 보이고, 친구를 고르면 초대가 가고 「초대함」으로 바뀐다', (t) async {
      final w = _World();
      await pumpApp(
        t,
        LoungePvpLobbyScreen(
          service: w.hostRooms,
          inviteService: w.hostInvites,
          friendsLoader: () async => const [
            _friend,
            PvpInviteFriend(uid: 'teacher', name: '선생님', label: '선생님'),
          ],
        ),
      );
      expect(find.byKey(_k('pvp-room-invite-friend')), findsNothing);
      await createRoom(t);
      expect(find.byKey(_k('pvp-room-code')), findsOneWidget);
      // 기존 초대 코드 복사 흐름은 그대로.
      expect(find.byKey(_k('pvp-room-copy')), findsOneWidget);
      await t.ensureVisible(find.byKey(_k('pvp-room-invite-friend')));
      await t.tap(find.byKey(_k('pvp-room-invite-friend')));
      await settle(t);
      expect(find.byKey(_k('pvp-invite-sheet')), findsOneWidget);
      expect(find.byKey(_k('pvp-invite-friend-teacher')), findsOneWidget);
      await t.tap(find.byKey(_k('pvp-invite-friend-friend')));
      await settle(t);
      expect(find.text('은비님에게 초대를 보냈어요!'), findsOneWidget);
      final code = w.store.docs.keys
          .firstWhere(
            (k) =>
                k.startsWith('${FirestorePvpRoomService.collection}/') &&
                k.split('/').length == 2,
          )
          .split('/')
          .last;
      expect(
        w.stored(PvpFriendInvite.docId(code, 'friend'))!.status,
        PvpInviteStatus.pending,
      );

      // 다시 열면 이미 초대한 친구는 「초대함」으로 잠긴다.
      await t.ensureVisible(find.byKey(_k('pvp-room-invite-friend')));
      await t.tap(find.byKey(_k('pvp-room-invite-friend')));
      await settle(t);
      expect(
        (t.widget(find.byKey(_k('pvp-invite-badge-friend'))) as Text).data,
        '초대함',
      );
      expect(
        (t.widget(find.byKey(_k('pvp-invite-friend-friend'))) as ListTile)
            .enabled,
        isFalse,
      );
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('친구가 없으면 안내를 보여 준다', (t) async {
      final w = _World();
      await pumpApp(
        t,
        LoungePvpLobbyScreen(
          service: w.hostRooms,
          inviteService: w.hostInvites,
          friendsLoader: () async => const [],
        ),
      );
      await createRoom(t);
      await t.ensureVisible(find.byKey(_k('pvp-room-invite-friend')));
      await t.tap(find.byKey(_k('pvp-room-invite-friend')));
      await settle(t);
      expect(find.byKey(_k('pvp-invite-empty')), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('친구 초대 서버가 없으면(오프라인) 버튼을 숨긴다', (t) async {
      final w = _World();
      await pumpApp(t, LoungePvpLobbyScreen(service: w.hostRooms));
      await createRoom(t);
      expect(find.byKey(_k('pvp-room-code')), findsOneWidget);
      expect(find.byKey(_k('pvp-room-invite-friend')), findsNothing);
      await t.pumpWidget(const SizedBox());
    });
  });
}
