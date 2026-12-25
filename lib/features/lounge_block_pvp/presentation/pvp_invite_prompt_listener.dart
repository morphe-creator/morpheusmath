/// 4층 블록게임 친구 초대 받기: 앱 어디에 있든 친구의 대전 초대를 실시간으로 받아 수락/거절 팝업을 연다.
///
/// 학습 대결 [DuelInvitePromptListener]와 같은 흐름(받은 순서대로 하나씩 · 한 번 띄운 초대는 다시 안 띄움).
/// 앱 루트(`MaterialApp.router`의 builder)에 [navigatorKey]와 함께 끼워 둔다.
/// 수락하면 초대 코드 입력 없이 그 방에 들어가 대전 로비 대기방으로 바로 간다.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_widgets.dart';
import 'package:morpheusmath/core/layout/app_safe_viewport.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_widgets.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_entry.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_friend_invite.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_room_firestore.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_cute_motion.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_lobby_screen.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

class PvpInvitePromptListener extends ConsumerStatefulWidget {
  const PvpInvitePromptListener({
    super.key,
    required this.child,
    this.navigatorKey,
    this.service,
    this.roomService,
  });

  final Widget child;

  /// 앱 루트처럼 Navigator 위에 끼울 때 팝업·화면 이동에 쓸 열쇠. 없으면 이 위젯의 context.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// 테스트에서 바꿔 끼울 초대 서버(없으면 [pvpFriendInviteServiceProvider]).
  final PvpFriendInviteService? service;

  /// 테스트에서 바꿔 끼울 방 서버(없으면 Firestore 방 서버).
  final PvpRoomService? roomService;

  @override
  ConsumerState<PvpInvitePromptListener> createState() =>
      _PvpInvitePromptListenerState();
}

class _PvpInvitePromptListenerState
    extends ConsumerState<PvpInvitePromptListener> {
  StreamSubscription<List<PvpFriendInvite>>? _sub;
  PvpFriendInviteService? _bound;
  final _shown = <String>{};
  final _queue = <PvpFriendInvite>[];
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    PvpBattlePresence.changes.addListener(_onBattlePresence);
    if (widget.service != null) {
      _bind(widget.service);
    } else {
      ref.listenManual<PvpFriendInviteService?>(
        pvpFriendInviteServiceProvider,
        (_, next) => _bind(next),
        fireImmediately: true,
      );
    }
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    PvpBattlePresence.changes.removeListener(_onBattlePresence);
    super.dispose();
  }

  /// 대전이 끝나면, 대전 전에 와서 기다리던 초대가 있으면 그때 띄운다(대전 중에 온 초대는 이미 본 것으로 처리됨).
  void _onBattlePresence() {
    if (!PvpBattlePresence.inBattle && mounted) unawaited(_drainQueue());
  }

  void _bind(PvpFriendInviteService? service) {
    if (identical(service, _bound)) return;
    unawaited(_sub?.cancel());
    _sub = null;
    _bound = service;
    _queue.clear();
    if (service == null) return;
    _sub = service.watchIncoming().listen(_onInvites, onError: (Object _) {});
  }

  /// 같은 초대 문서를 같은 방 코드로 다시 받으면(재초대) 새로 띄운다.
  String _key(PvpFriendInvite i) => '${i.id}@${i.createdAtMs}';

  void _onInvites(List<PvpFriendInvite> invites) {
    final now = _bound?.nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final inBattle = PvpBattlePresence.inBattle;
    for (final invite in invites) {
      if (invite.isActionable(now) && _shown.add(_key(invite))) {
        // 대전 중에 온 초대는 팝업 없이 「본 초대」로만 기록한다(상대 초대 문서는 건드리지 않는다).
        if (!inBattle) _queue.add(invite);
      }
    }
    unawaited(_drainQueue());
  }

  BuildContext? get _hostContext {
    final key = widget.navigatorKey;
    if (key != null) return key.currentContext;
    return mounted ? context : null;
  }

  Future<void> _drainQueue() async {
    if (_dialogOpen || _queue.isEmpty || !mounted) return;
    if (PvpBattlePresence.inBattle) {
      // 대전 전에 줄 서 있던 초대도 대전 중에는 띄우지 않고, 끝나면 다시 본다.
      return;
    }
    final service = _bound;
    final ctx = _hostContext;
    if (service == null) return;
    if (ctx == null) {
      // 앱 시작 직후처럼 Navigator가 아직 없으면 잠시 뒤 다시 띄운다.
      Future<void>.delayed(const Duration(seconds: 1), () {
        if (mounted) unawaited(_drainQueue());
      });
      return;
    }
    final invite = _queue.removeAt(0);
    if (!invite.isActionable(service.nowMs)) {
      unawaited(_drainQueue());
      return;
    }
    _dialogOpen = true;
    final adminFree = ref.read(horongOrbAdminBypassProvider);
    final decision = await showDialog<bool>(
      context: ctx,
      barrierDismissible: false,
      builder: (dialogContext) =>
          _PvpInviteDialog(invite: invite, adminFree: adminFree),
    );
    if (mounted && decision != null) {
      await _respond(service, invite, accept: decision);
    }
    _dialogOpen = false;
    if (mounted) unawaited(_drainQueue());
  }

  void _toast(String message) {
    final ctx = _hostContext;
    if (ctx == null) return;
    ScaffoldMessenger.maybeOf(
      ctx,
    )?.showSnackBar(SnackBar(content: Text(message)));
  }

  PvpRoomService _rooms(PvpFriendInviteService service) =>
      widget.roomService ??
      FirestorePvpRoomService.cloud(FirebaseFirestore.instance, service.myUid);

  Future<void> _respond(
    PvpFriendInviteService service,
    PvpFriendInvite invite, {
    required bool accept,
  }) async {
    try {
      if (!accept) {
        await service.decline(invite);
        return;
      }
      // 일반전 초대: 입장료(구슬)는 기존처럼 「준비 완료」 때 낸다. 여기서는 모자라면 미리 알려 주고 들어가지 않는다.
      final adminFree = ref.read(horongOrbAdminBypassProvider);
      final cost = pvpEntryCost(invite.mode);
      if (!adminFree &&
          cost > 0 &&
          ref.read(horongOrbControllerProvider).balance < cost) {
        final ctx = _hostContext;
        if (ctx != null && ctx.mounted) await showLoungeOrbShortDialog(ctx);
        return;
      }
      final rooms = _rooms(service);
      final name = loungeBlockPlayerFrom(
        ref.read(sharedPreferencesProvider),
        ref.read(profileRepositoryProvider),
        signedInUid: service.myUid,
      ).name;
      final stats = PvpPlayerStats.resolve(
        invite.mode,
        ref.read(loungeBlockUpgradeControllerProvider),
      );
      final room = await service.accept(
        invite,
        rooms: rooms,
        displayName: name,
        statsLabel: stats.label,
      );
      if (!mounted) return;
      final nav =
          widget.navigatorKey?.currentState ?? Navigator.maybeOf(context);
      if (nav == null) return;
      unawaited(
        nav.push(
          pvpCuteRoute<void>(
            settings: const ViewportRouteSettings(
              backgroundColor: PvpPalette.bg,
            ),
            builder: (_) => LoungePvpLobbyScreen(
              service: rooms,
              initialSettings: room.settings,
              initialRoom: room,
            ),
          ),
        ),
      );
    } on StateError catch (e) {
      _toast(e.message);
    } catch (_) {
      _toast('초대 처리에 실패했어요. 다시 시도해 주세요.');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// 초대 팝업: 보낸 친구 · 경기 종류 · 입장료 안내 + 수락/거절.
class _PvpInviteDialog extends StatelessWidget {
  const _PvpInviteDialog({required this.invite, required this.adminFree});

  final PvpFriendInvite invite;
  final bool adminFree;

  @override
  Widget build(BuildContext context) {
    final s = invite.settings;
    return AlertDialog(
      key: const ValueKey('pvp-invite-dialog'),
      title: const Text('블록게임 대전 초대'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${invite.fromName}님이 블록게임 ${s.mode.label}에 초대했어요!',
            key: const ValueKey('pvp-invite-dialog-message'),
            style: const TextStyle(fontWeight: FontWeight.w700, height: 1.45),
          ),
          const SizedBox(height: 8),
          Text(
            ' ${s.mode.label} · ${s.rule.label} · ${s.timeLimit.label} · ${s.colors.label} · 입장 ${pvpEntryLabel(s.mode, adminFree: adminFree)}',
            key: const ValueKey('pvp-invite-dialog-settings'),
            style: const TextStyle(height: 1.4),
          ),
          if (s.mode == PvpMatchMode.ranked && !adminFree)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                '구슬은 대기방에서 「준비 완료」를 누를 때 내요.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('pvp-invite-decline'),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('거절'),
        ),
        FilledButton(
          key: const ValueKey('pvp-invite-accept'),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('수락'),
        ),
      ],
    );
  }
}
