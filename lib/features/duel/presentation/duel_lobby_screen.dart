import 'dart:async';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/duel/data/duel_repository.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/duel/presentation/duel_lobby_layout.dart';
import 'package:morpheusmath/features/duel/presentation/duel_member_profile.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/duel/presentation/widgets/duel_waiting_stage.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';

class DuelLobbyScreen extends ConsumerStatefulWidget {
  const DuelLobbyScreen({super.key, required this.roomId});

  final String roomId;

  @override
  ConsumerState<DuelLobbyScreen> createState() => _DuelLobbyScreenState();
}

class _DuelLobbyScreenState extends ConsumerState<DuelLobbyScreen> {
  Timer? _expire;
  bool _busy = false;
  String? _banner;
  bool _leftLobby = false;
  bool _closing = false;
  bool _maintaining = false;
  DuelRoom? _openRoom;

  @override
  void initState() {
    super.initState();
    _expire = Timer.periodic(const Duration(seconds: 5), (_) => _tick());
  }

  Future<void> _tick() async {
    if (_maintaining || _leftLobby) return;
    final room = _openRoom;
    if (room == null) return;
    _maintaining = true;
    try {
      final repo = ref.read(duelRepositoryProvider);
      await repo.expireStaleInvites(room);
      if (room.matchKind == DuelMatchKind.online) {
        await repo.maintainOnlineLobby(room);
      }
      if (room.status == DuelRoomStatus.playing && room.forceEndDue()) {
        await repo.maybeForceSettle(room.id);
      }
    } catch (_) {
      // 다음 주기에 다시 본다.
    } finally {
      _maintaining = false;
    }
  }

  Future<void> _explainClose(String route, String? notice) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: DuelTheme.panel,
        title: Text(
          notice == null ? '방이 닫혔습니다' : '대기 시간이 끝났습니다',
          style: const TextStyle(color: DuelTheme.ink),
        ),
        content: Text(
          notice ?? '방이 닫혀 대기실에서 나갑니다.',
          style: const TextStyle(color: Colors.white70, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('확인'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    context.go(route);
  }

  String? _expireNotice(DuelRoom room) {
    if (room.matchKind != DuelMatchKind.online) return null;
    final created = room.createdAt;
    if (created == null) return null;
    final age = DateTime.now().difference(created);
    if (age >= DuelOnlineTiming.waitingTtl) {
      return '15분 동안 대결이 시작되지 않아 방이 닫혔습니다. 채널에서 다시 만들거나 들어갈 수 있습니다.';
    }
    if (room.inRoom.length < 2 && age >= DuelOnlineTiming.hostOnlyTtl) {
      return '5분 동안 다른 참가자가 없어 방이 닫혔습니다. 채널에서 다시 만들거나 들어갈 수 있습니다.';
    }
    return null;
  }

  String _leaveRoute(DuelRoom? room) {
    if (room?.matchKind == DuelMatchKind.online) {
      final band = room?.band;
      if (band != null) return AppRoutes.duelOnlineBandOf(band.name);
      return AppRoutes.duelOnline;
    }
    return AppRoutes.duel;
  }

  Future<void> _close() async {
    if (_closing || _leftLobby) return;
    _closing = true;
    _leftLobby = true;
    final room = _openRoom;
    if (room != null &&
        room.matchKind == DuelMatchKind.online &&
        room.status == DuelRoomStatus.waiting) {
      final message = await ref
          .read(duelRepositoryProvider)
          .leaveOnlineRoom(room.id);
      if (!mounted) return;
      if (message != null) {
        _closing = false;
        _leftLobby = false;
        setState(() => _banner = message);
        return;
      }
    }
    if (!mounted) return;
    context.go(_leaveRoute(room));
  }

  @override
  void dispose() {
    _expire?.cancel();
    super.dispose();
  }

  Future<void> _hostStart() async {
    setState(() => _busy = true);
    try {
      await ref.read(duelRepositoryProvider).hostStart(widget.roomId);
    } catch (e) {
      if (mounted) {
        setState(() => _banner = e.toString().replaceFirst('StateError: ', ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _ready(DuelRoom room) async {
    // 온라인·친구 대결 모두 1판에 1개. 1등은 판이 끝나면 돌려받는다.
    final cost = StarEconomy.duelOnlineReadyYellowStarCost;
    if (!await WalletStarGate.ensureEnough(
      context: context,
      ref: ref,
      kind: StarKind.yellow,
      needed: cost,
    )) {
      if (mounted) {
        setState(() => _banner = '노랑 별이 부족합니다. 준비하려면 $cost개가 필요합니다.');
      }
      return;
    }
    if (!mounted) return;
    final gam = ref.read(gamificationRepositoryProvider);
    final spentStars = await gam.spendStars(
      StarKind.yellow,
      cost,
      labelKo: '학습 대결 준비',
      contentId: widget.roomId,
    );
    if (!spentStars) {
      if (mounted) {
        setState(() => _banner = '노랑 별이 부족합니다. 준비하려면 $cost개가 필요합니다.');
      }
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(duelRepositoryProvider).markReady(widget.roomId);
    } catch (e) {
      await gam.addStars(
        StarKind.yellow,
        cost,
        category: StarLedgerCategory.refund,
        labelKo: '학습 대결 준비 실패 환급',
        contentId: widget.roomId,
      );
      if (mounted) setState(() => _banner = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickInvite(DuelRoom room, {required bool asGuest}) async {
    final friends = await ref.read(friendRepositoryProvider).listFriends();
    if (!mounted) return;
    if (friends.isEmpty) {
      setState(() => _banner = '친구·교사를 먼저 등록하세요.');
      return;
    }
    final picked = await showModalBottomSheet<FriendLink>(
      context: context,
      backgroundColor: DuelTheme.panel,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.8,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final f in friends)
                ListTile(
                  leading: CircleAvatar(
                    backgroundImage: f.photoUrl != null
                        ? NetworkImage(f.photoUrl!)
                        : null,
                    child: f.photoUrl == null
                        ? Text(duelInitial(f.displayName))
                        : null,
                  ),
                  title: Text(
                    f.displayName,
                    style: const TextStyle(color: DuelTheme.ink),
                  ),
                  subtitle: Text(
                    f.relationLabelFor(
                      ref.read(cloudSyncServiceProvider).currentUid ?? '',
                    ),
                    style: const TextStyle(color: Colors.white54),
                  ),
                  onTap: () => Navigator.pop(ctx, f),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null) return;
    try {
      final repo = ref.read(duelRepositoryProvider);
      if (asGuest) {
        await repo.askHostToInvite(roomId: widget.roomId, target: picked);
        setState(() => _banner = '방장에게 초대 동의를 요청했습니다.');
      } else {
        await repo.inviteDirect(roomId: widget.roomId, target: picked);
      }
    } catch (e) {
      setState(
        () => _banner = e
            .toString()
            .replaceFirst('Bad state: ', '')
            .replaceFirst('StateError: ', ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(duelRepositoryProvider);
    final myUid = ref.watch(cloudSyncServiceProvider).currentUid;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: DuelTheme.bg,
        body: StreamBuilder<DuelRoom?>(
          stream: repo.watchRoom(widget.roomId),
          builder: (context, snap) {
            final room = snap.data;
            if (room == null) {
              return const Stack(
                fit: StackFit.expand,
                children: [
                  DuelStageBackground(),
                  Center(child: CircularProgressIndicator()),
                ],
              );
            }
            _openRoom = room;
            if (!_leftLobby && room.status == DuelRoomStatus.cancelled) {
              _leftLobby = true;
              final route = _leaveRoute(room);
              final notice = _expireNotice(room);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                unawaited(_explainClose(route, notice));
              });
            }
            if (!_leftLobby &&
                (room.status == DuelRoomStatus.playing ||
                    room.status == DuelRoomStatus.settling)) {
              _leftLobby = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) context.go(AppRoutes.duelPlayOf(room.id));
              });
            }
            if (!_leftLobby && room.status == DuelRoomStatus.finished) {
              _leftLobby = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) context.go(AppRoutes.duelResultOf(room.id));
              });
            }
            return _stage(context, room, repo, myUid);
          },
        ),
      ),
    );
  }

  /// 새 대기실 무대. 상태·로직은 그대로 두고 보여 주는 방식만 바꾼다.
  Widget _stage(
    BuildContext context,
    DuelRoom room,
    DuelRepository repo,
    String? myUid,
  ) {
    final me = myUid == null ? null : room.members[myUid];
    final isHost = room.hostUid == myUid;
    final capacity = duelLobbyCapacity(room.maxPlayers);
    final slots = duelLobbySlots(
      members: room.members.values,
      hostUid: room.hostUid,
      capacity: capacity,
    );
    final online = room.matchKind == DuelMatchKind.online;
    final clock = duelLobbyCloseClock(room);
    final questionTotal = room.questions.isNotEmpty
        ? room.questions.length
        : room.questionCount;
    final cost = StarEconomy.duelOnlineReadyYellowStarCost;

    final warnings = <String>[
      ?_banner,
      for (final m in room.members.values.where(
        (m) => m.status == DuelMemberStatus.declined,
      ))
        '상대방이 거절했습니다. (${m.displayName})',
      if (me?.status == DuelMemberStatus.absent) '응답 시간이 지나 자리에서 빠졌습니다.',
      for (final m in room.members.values.where(
        (m) => m.status == DuelMemberStatus.absent && m.uid != myUid,
      ))
        '상대방이 부재중입니다. (${m.displayName})',
    ];

    final readyDone =
        me != null &&
        (me.status == DuelMemberStatus.ready ||
            me.status == DuelMemberStatus.playing);
    final canReady =
        !_busy &&
        me != null &&
        me.status != DuelMemberStatus.ready &&
        me.status != DuelMemberStatus.playing &&
        room.inRoom.length >= 2;
    final showStart = isHost && online && room.startMode == DuelStartMode.host;
    final canStart =
        !_busy && room.status == DuelRoomStatus.waiting && room.allInRoomReady;

    return DuelWaitingStage(
      title:
          room.listTitle ??
          '${room.subject == HomeworkSubject.social ? '사회' : room.subject.labelKo} · 친구 대결',
      slots: slots,
      hostUid: room.hostUid,
      myUid: myUid,
      rules: [
        DuelStageRule('$questionTotal', '문항'),
        DuelStageRule('${room.timeLimitMinutes}분', '제한 시간'),
        DuelStageRule('${room.inRoom.length}/$capacity', '인원'),
        DuelStageRule('$cost개', '노랑 별'),
      ],
      ruleNotes: [
        '1등이 끝낸 뒤 ${DuelSettleLimit.label(room.settleSeconds)} 안에',
        '못 끝내면 기권(꼴찌) 처리',
        if (online && room.status == DuelRoomStatus.waiting)
          '혼자면 5분, 두 명 이상이면 15분 뒤 닫혀요',
      ],
      detailNote: room.listTitle == null && room.stageTitles.isNotEmpty
          ? room.stageTitles.join(' · ')
          : null,
      warnings: warnings,
      hint: duelLobbyStartHint(room: room, myUid: myUid),
      readyLabel: readyDone ? '준비 완료' : '준비',
      readyDone: readyDone,
      onReady: canReady ? () => _ready(room) : null,
      showStart: showStart,
      onStart: canStart ? _hostStart : null,
      onClose: _close,
      onInvite: online ? null : () => _pickInvite(room, asGuest: !isHost),
      emptyLabel: online ? '빈 자리' : (isHost ? '초대' : '초대 요청'),
      onKick: isHost ? (m) => repo.kick(roomId: room.id, uid: m.uid) : null,
      onMemberTap: (m) =>
          showDuelMemberProfile(context, m, isMe: m.uid == myUid),
      closesAt: clock?.closesAt,
      closeWindow: clock?.window,
      answerMode: room.answerMode,
    );
  }
}
