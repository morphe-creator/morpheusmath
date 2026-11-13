import 'dart:async';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/duel/data/duel_repository.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/duel/presentation/duel_lobby_layout.dart';
import 'package:morpheusmath/features/duel/presentation/duel_member_profile.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';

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
        setState(
          () => _banner = e.toString().replaceFirst('StateError: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _ready(DuelRoom room) async {
    final gam = ref.read(gamificationRepositoryProvider);
    // 온라인·친구 대결 모두 1판에 1개. 1등은 판이 끝나면 돌려받는다.
    final cost = StarEconomy.duelOnlineReadyYellowStarCost;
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
        setState(() => _banner = '개설자에게 초대 동의를 요청했습니다.');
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
      child: StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          toolbarHeight: 48,
          leading: IconButton(
            tooltip: '대기실 닫기',
            icon: const Icon(Icons.close),
            onPressed: _close,
          ),
          title: const Text('대기실'),
          backgroundColor: DuelTheme.bg,
        ),
        body: StreamBuilder<DuelRoom?>(
          stream: repo.watchRoom(widget.roomId),
          builder: (context, snap) {
            final room = snap.data;
            if (room == null) {
              return const Center(child: CircularProgressIndicator());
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
            return Container(
              color: DuelTheme.bg.withValues(alpha: 0.78),
              child: SafeArea(
                top: false,
                child: LayoutBuilder(
                  builder: (context, c) =>
                      _layout(context, room, repo, myUid, c),
                ),
              ),
            );
          },
        ),
      ),
      ),
    );
  }

  Widget _layout(
    BuildContext context,
    DuelRoom room,
    DuelRepository repo,
    String? myUid,
    BoxConstraints c,
  ) {
    final me = room.members[myUid];
    final isHost = room.hostUid == myUid;
    final slots = List<DuelMember?>.filled(room.maxPlayers, null);
    var i = 0;
    for (final m in room.members.values.where((m) => m.occupiesSlot)) {
      if (i >= slots.length) break;
      slots[i++] = m;
    }
    final pad = quizSpacing(context, 12);
    final wide = c.maxWidth >= 640 || c.maxWidth > c.maxHeight * 1.3;
    // 태블릿에서는 캐릭터 카드를 화면에 맞춰 더 크게 보여 준다.
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final maxSlotW = tablet ? 168.0 : 104.0;

    Widget slotBoard(double width, {double? height}) {
      final spacing = tablet ? 14.0 : 10.0;
      final n = slots.length;
      final bestCols = duelLobbySlotColumns(n);
      final raw = (width - spacing * (bestCols - 1)) / bestCols;
      var slotW = (raw.isFinite ? raw : 104.0).clamp(28.0, maxSlotW);
      if (tablet && height != null && height.isFinite) {
        // 줄 수만큼 세로에 들어가도록 줄인다(카드 1.45 + 이름·급수·내보내기 줄).
        final rows = (n / bestCols).ceil();
        final extra = 4 + 34 + (isHost ? 26 : 0);
        final fitW =
            ((height - spacing * (rows - 1)) / rows - extra) / 1.45;
        if (fitW.isFinite && fitW > 28) slotW = slotW.clamp(28.0, fitW);
      }
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: spacing,
        runSpacing: spacing,
        children: [
          for (var s = 0; s < slots.length; s++)
            _KartSlot(
              width: slotW,
              member: slots[s],
              isHostSlot: slots[s]?.uid == room.hostUid,
              canKick:
                  isHost && slots[s] != null && slots[s]!.uid != room.hostUid,
              reserveKickSpace: isHost,
              onKick: () => repo.kick(roomId: room.id, uid: slots[s]!.uid),
              onTap: slots[s] == null
                  ? null
                  : () => showDuelMemberProfile(
                      context,
                      slots[s]!,
                      isMe: slots[s]!.uid == myUid,
                    ),
            ),
        ],
      ).withMaxCols(bestCols, slotW, spacing);
    }

    Widget slotPanel({required bool fill}) {
      final header = Text(
        '대기실  ·  ${room.subject.labelKo}  ·  ${room.inRoom.length}/${room.maxPlayers}',
        style: TextStyle(
          color: DuelTheme.ink,
          fontWeight: FontWeight.w800,
          fontSize: scaledFont(context, 14),
        ),
      );
      final content = fill
          ? Column(
              children: [
                header,
                SizedBox(height: pad * 0.7),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, bc) => SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Center(
                        child: slotBoard(bc.maxWidth, height: bc.maxHeight),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                header,
                SizedBox(height: pad * 0.7),
                LayoutBuilder(
                  builder: (context, bc) => slotBoard(bc.maxWidth),
                ),
              ],
            );
      final box = Container(
        width: double.infinity,
        padding: EdgeInsets.all(pad),
        decoration: DuelTheme.arenaBox(
          border: DuelTheme.gold.withValues(alpha: 0.28),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/image/intro/duel_room_v1.webp',
                  fit: BoxFit.cover,
                  opacity: const AlwaysStoppedAnimation(0.18),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: DuelTheme.panel.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            content,
          ],
        ),
      );
      return box;
    }

    final info = _infoColumn(context, room, myUid);
    final buttons = _buttons(context, room, me, isHost);

    if (wide) {
      return Padding(
        padding: EdgeInsets.all(pad),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 3, child: slotPanel(fill: true)),
            SizedBox(width: pad),
            Expanded(
              flex: 2,
              child: Container(
                padding: EdgeInsets.all(pad),
                decoration: DuelTheme.arenaBox(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: SingleChildScrollView(child: info)),
                    SizedBox(height: pad * 0.7),
                    buttons,
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          info,
          SizedBox(height: pad),
          slotPanel(fill: false),
          SizedBox(height: pad),
          buttons,
        ],
      ),
    );
  }

  Widget _infoColumn(BuildContext context, DuelRoom room, String? myUid) {
    final declined = room.members.values
        .where((m) => m.status == DuelMemberStatus.declined)
        .toList();
    final absent = room.members.values
        .where((m) => m.status == DuelMemberStatus.absent && m.uid != myUid)
        .toList();
    final iAmAbsent = myUid != null &&
        room.members[myUid]?.status == DuelMemberStatus.absent;
    final warn = TextStyle(
      color: Colors.orangeAccent,
      fontSize: scaledFont(context, 12.5),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          room.listTitle ??
              '${room.subject.labelKo}  ·  ${room.questions.length}문항  ·  ${room.timeLimitMinutes}분',
          style: TextStyle(
            color: DuelTheme.gold,
            fontWeight: FontWeight.w800,
            fontSize: scaledFont(context, 15),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '1등이 끝낸 뒤 ${DuelSettleLimit.label(room.settleSeconds)} 안에 못 끝내면 기권(꼴찌) 처리',
          style: TextStyle(
            color: Colors.white70,
            fontSize: scaledFont(context, 12),
          ),
        ),
        if (room.listTitle == null) ...[
          const SizedBox(height: 6),
          Text(
            room.stageTitles.join(' · '),
            style: TextStyle(
              color: Colors.white70,
              fontSize: scaledFont(context, 12.5),
              height: 1.4,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        if (_banner != null) ...[
          const SizedBox(height: 8),
          Text(_banner!, style: warn),
        ],
        for (final m in declined)
          Text('상대방이 거절했습니다. (${m.displayName})', style: warn),
        if (iAmAbsent)
          Text('응답 시간이 지나 자리에서 빠졌습니다.', style: warn),
        for (final m in absent)
          Text('상대방이 부재중입니다. (${m.displayName})', style: warn),
        if (room.matchKind == DuelMatchKind.online &&
            room.status == DuelRoomStatus.waiting)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              '방장만 남은 방은 5분 뒤에 닫히고, 두 명 이상이면 15분 뒤에 닫힙니다.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: scaledFont(context, 12),
                height: 1.35,
              ),
            ),
          ),
        if (room.inRoom.length < 2)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              '두 명 이상 입장해야 시작할 수 있습니다.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: scaledFont(context, 12),
              ),
            ),
          )
        else if (room.startMode == DuelStartMode.host &&
            room.status == DuelRoomStatus.waiting)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              room.allInRoomReady
                  ? '전원이 준비되었습니다. 방장이 시작합니다.'
                  : '전원이 준비되면 방장이 시작합니다.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: scaledFont(context, 12),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buttons(
    BuildContext context,
    DuelRoom room,
    DuelMember? me,
    bool isHost,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        if (room.matchKind != DuelMatchKind.online)
          OutlinedButton(
            onPressed: () => _pickInvite(room, asGuest: !isHost),
            child: Text(isHost ? '친구·교사 초대' : '내 친구 초대 요청'),
          ),
        if (isHost &&
            room.matchKind == DuelMatchKind.online &&
            room.startMode == DuelStartMode.host)
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: DuelTheme.gold),
            onPressed:
                _busy ||
                    room.status != DuelRoomStatus.waiting ||
                    !room.allInRoomReady
                ? null
                : () => _hostStart(),
            child: const Text(
              '대결 시작',
              style: TextStyle(
                color: DuelTheme.bg,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: DuelTheme.crimson),
          onPressed:
              _busy ||
                  me == null ||
                  me.status == DuelMemberStatus.ready ||
                  me.status == DuelMemberStatus.playing ||
                  room.inRoom.length < 2
              ? null
              : () => _ready(room),
          child: Text(me?.status == DuelMemberStatus.ready ? '준비 완료' : '준비완료'),
        ),
      ],
    );
  }
}

extension on Wrap {
  /// 계산한 열 수를 넘지 않도록 폭을 묶는다.
  Widget withMaxCols(int cols, double slotW, double spacing) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: cols * slotW + (cols - 1) * spacing + 1,
    ),
    child: this,
  );
}

class _KartSlot extends StatelessWidget {
  const _KartSlot({
    required this.width,
    required this.member,
    required this.isHostSlot,
    required this.canKick,
    required this.onKick,
    this.reserveKickSpace = false,
    this.onTap,
  });

  final double width;
  final VoidCallback? onTap;
  final bool reserveKickSpace;
  final DuelMember? member;
  final bool isHostSlot;
  final bool canKick;
  final VoidCallback onKick;

  @override
  Widget build(BuildContext context) {
    final empty = member == null;
    final nameSize = (width * 0.1).clamp(11.0, 15.0);
    return SizedBox(
      width: width,
      child: Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
          width: width,
          height: width * 1.45,
          decoration: BoxDecoration(
            color: empty ? DuelTheme.slotEmpty : DuelTheme.panel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: empty
                  ? Colors.white24
                  : (member!.status == DuelMemberStatus.ready
                        ? const Color(0xFF66BB6A)
                        : DuelTheme.gold),
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: empty
              ? const Icon(Icons.person_add_alt, color: Colors.white24)
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    member!.characterId != null
                        ? ProfileComposer.fromIds(
                            characterId: member!.characterId!,
                            backgroundId: member!.backgroundId ?? 'campus_sky',
                            frameId: member!.frameId ?? 'draft_23',
                          )
                        : member!.photoUrl != null
                        ? Image.network(member!.photoUrl!, fit: BoxFit.cover)
                        : ColoredBox(
                            color: DuelTheme.crimson,
                            child: Center(
                              child: Text(
                                duelInitial(member!.displayName),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: width * 0.28,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: double.infinity,
                        color: Colors.black54,
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          isHostSlot ? '개설' : _statusKo(member!.status),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: DuelTheme.gold,
                            fontSize: (width * 0.09).clamp(10.0, 14.0),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      left: 4,
                      child: DuelGradeBadge(
                        label: member!.gradeLabel,
                        fontSize: (width * 0.085).clamp(9.0, 13.0),
                      ),
                    ),
                  ],
                ),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: width,
          child: Text(
            member?.displayName ?? '빈 자리',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: empty ? Colors.white38 : DuelTheme.ink,
              fontSize: nameSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(
          width: width,
          height: 16,
          child: empty
              ? null
              : Text(
                  '${member!.gradeLabel} · ${member!.rating}점',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 10.5,
                  ),
                ),
        ),
        if (canKick)
          SizedBox(
            width: width,
            height: 26,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onKick,
              child: const FittedBox(
                child: Text('내보내기', style: TextStyle(fontSize: 11)),
              ),
            ),
          )
        else if (reserveKickSpace)
          const SizedBox(height: 26),
      ],
      ),
    );
  }

  static String _statusKo(DuelMemberStatus s) => switch (s) {
    DuelMemberStatus.invited => '초대',
    DuelMemberStatus.joined => '입장',
    DuelMemberStatus.ready => '준비',
    DuelMemberStatus.playing => '풀이',
    DuelMemberStatus.submitted => '완료',
    _ => '',
  };
}
