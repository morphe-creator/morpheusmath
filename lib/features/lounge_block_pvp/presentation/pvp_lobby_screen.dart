/// 대전 로비(16:9). 시작 설정창을 페이지로 나눈다.
/// - 「같이하기」: ① 1:1 대전 / 친구 8인 토너먼트 → ② 1:1이면 방 만들기 / 초대 코드로 입장 / 친구 목록에서 초대.
/// - 「1:1 대전 · 방 만들기」: 친선전/일반전 · 콤보전/스킬전 · 3분/5분 · 3색/4색 · 내 스펙 → 방 만들기.
/// - 「초대 코드로 입장」: 코드 입력(+ 방의 경기 방식 고르기, 방식이 다르면 서버가 막기 때문).
/// - 「호롱이와 대결」(혼자하기에서 들어옴): Lv.1~10 격자 · 콤보전/스킬전 · 3분/5분 · 3색/4색 · 단계 정보 · 도전.
/// - 대기방: 기존 구성 유지(초대 코드·복사, 친구 초대, 준비 완료, 나가기).
/// 왼쪽 위 ← 는 한 단계씩 돌아간다. 대전 규칙·매칭·입장 비용은 바꾸지 않았다.
/// 대기방에서는 초대 코드 말고도 「친구 초대」로 친구 목록에서 바로 부를 수 있다(받는 쪽: [PvpInvitePromptListener]).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/app_safe_viewport.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_widgets.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_entry.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_friend_invite.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_horong_progress.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_ai_levels.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_battle_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_cute_motion.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_launch.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_tournament_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_widgets.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

/// 블록게임 허브에서 대전 로비 열기.
Future<void> openLoungePvpLobby(BuildContext context) =>
    Navigator.of(context).push(
      pvpCuteRoute<void>(
        settings: const ViewportRouteSettings(backgroundColor: PvpPalette.bg),
        builder: (_) => const LoungePvpLobbyScreen(),
      ),
    );

/// 대전 로비 안의 페이지.
enum _LobbyStep { together, ways, create, join, horong }

const _kTogether = PvpPalette.me;

class LoungePvpLobbyScreen extends ConsumerStatefulWidget {
  const LoungePvpLobbyScreen({
    super.key,
    this.service,
    this.initialSettings = const PvpMatchSettings(),
    this.initialRoom,
    this.inviteService,
    this.friendsLoader,
  });

  /// 테스트·미리보기에서 서버를 바꿔 끼울 때(친구 초대 수락 때는 그 방 서버).
  final PvpRoomService? service;
  final PvpMatchSettings initialSettings;

  /// 친구 초대를 수락해 이미 들어간 방(있으면 대기방으로 바로 연다).
  final PvpRoomState? initialRoom;

  /// 테스트에서 바꿔 끼울 친구 초대 서버(없으면 [pvpFriendInviteServiceProvider]).
  final PvpFriendInviteService? inviteService;

  /// 테스트에서 바꿔 끼울 친구 목록(없으면 [pvpInviteFriendsLoaderProvider]).
  final Future<List<PvpInviteFriend>> Function()? friendsLoader;

  @override
  ConsumerState<LoungePvpLobbyScreen> createState() =>
      _LoungePvpLobbyScreenState();
}

class _LoungePvpLobbyScreenState extends ConsumerState<LoungePvpLobbyScreen> {
  late PvpMatchSettings _settings =
      widget.initialRoom?.settings ?? widget.initialSettings;
  PvpRoomState? _room;
  StreamSubscription<PvpRoomState>? _sub;

  /// 이 방에서 보낸 친구 초대(uid → 상태). 방이 바뀌면 비운다.
  final Map<String, PvpInviteStatus> _invited = {};
  StreamSubscription<List<PvpFriendInvite>>? _sentSub;
  final _code = TextEditingController();
  bool _busy = false;
  bool _inBattle = false;
  String? _error;

  /// 「호롱이와 대결」에서 고른 단계(null이면 지금 도전할 단계).
  int? _horongLevel;

  /// 지금 보이는 페이지.
  late _LobbyStep _step =
      (widget.initialRoom?.settings ?? widget.initialSettings).mode ==
          PvpMatchMode.practiceAi
      ? _LobbyStep.horong
      : _LobbyStep.together;

  /// 「친구 목록에서 초대」로 방을 만들었으면, 방이 생긴 뒤 친구 목록을 바로 연다.
  bool _inviteAfterCreate = false;

  /// 단계 전환 방향(1: 앞으로 → 오른쪽에서, -1: 뒤로 → 왼쪽에서).
  double _stepDir = 1;
  int _lastDepth = 0;

  int get _depth {
    if (_room != null) return 3;
    return switch (_step) {
      _LobbyStep.together || _LobbyStep.horong => 0,
      _LobbyStep.ways => 1,
      _LobbyStep.create || _LobbyStep.join => 2,
    };
  }

  /// 화면 높이에 맞춘 글자·여백 배율(큰 16:9 화면에서 빈 공간 없이 채운다).
  double _u = 1;
  bool _compactSettings = false;

  PvpRoomService get _service =>
      widget.service ??
      ref.read(pvpOnlineRoomServiceProvider) ??
      ref.read(pvpLocalRoomServiceProvider);

  bool get _online =>
      widget.service != null || ref.read(pvpOnlineRoomServiceProvider) != null;

  String get _myName => loungeBlockPlayerFrom(
    ref.read(sharedPreferencesProvider),
    ref.read(profileRepositoryProvider),
    signedInUid: ref.read(loungeBlockSignedInUidProvider),
  ).name;

  PvpPlayerStats _statsFor(PvpMatchMode mode) => PvpPlayerStats.resolve(
    mode,
    ref.read(loungeBlockUpgradeControllerProvider),
  );

  /// 친구 초대 서버. 방 서버와 같은 계정일 때만 쓴다(오프라인 시뮬레이션에서는 없음).
  PvpFriendInviteService? get _inviteService {
    final s = widget.inviteService ?? ref.read(pvpFriendInviteServiceProvider);
    if (s == null || !_online || s.myUid != _service.myUid) return null;
    return s;
  }

  @override
  void initState() {
    super.initState();
    final room = widget.initialRoom;
    if (room != null) {
      _room = room;
      _subscribe(room);
    }
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    unawaited(_sentSub?.cancel());
    _code.dispose();
    super.dispose();
  }

  Future<void> _guard(Future<void> Function() f) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
    } on StateError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = '연결에 실패했어요. 다시 시도해 주세요.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _watch(PvpRoomState room) {
    setState(() => _room = room);
    _subscribe(room);
  }

  void _subscribe(PvpRoomState room) {
    unawaited(_sub?.cancel());
    _resetInvites();
    _sub = _service.watchRoom(room.code).listen((r) {
      if (!mounted) return;
      setState(() => _room = r);
      if (r.status == PvpRoomStatus.playing &&
          r.full &&
          r.ruleCompatible &&
          !_inBattle) {
        unawaited(_enterBattle(r));
      }
    });
  }

  Future<void> _create() => _guard(() async {
    final settings = _settings.mode == PvpMatchMode.practiceAi
        ? _settings.copyWith(mode: PvpMatchMode.friendly)
        : _settings;
    final room = await _service.createRoom(
      settings: settings,
      displayName: _myName,
      statsLabel: _statsFor(settings.mode).label,
    );
    _watch(room);
    if (_inviteAfterCreate) {
      _inviteAfterCreate = false;
      if (mounted && _canInvite(room)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _room != null) unawaited(_openInviteSheet());
        });
      }
    }
  });

  Future<void> _join() => _guard(() async {
    final code = normalizePvpCode(_code.text);
    if (code.isEmpty) throw StateError('초대 코드를 넣어 주세요.');
    final mode = _settings.mode == PvpMatchMode.practiceAi
        ? PvpMatchMode.friendly
        : _settings.mode;
    Future<PvpRoomState> join(PvpBattleRule rule) => _service.joinByCode(
      code,
      displayName: _myName,
      statsLabel: _statsFor(mode).label,
      expectedRule: rule,
    );
    PvpRoomState room;
    try {
      room = await join(_settings.rule);
    } on StateError catch (e) {
      // 고른 경기 방식과 방의 방식이 다르면 다른 방식으로 한 번 더 들어가 본다(방장이 정한 설정을 따른다).
      if (!e.message.contains('경기 방식을 변경')) rethrow;
      room = await join(_otherRule);
    }
    _watch(room);
  });

  Future<bool> _charge(PvpMatchMode mode) async {
    final c = await chargePvpEntry(
      mode: mode,
      adminFree: ref.read(horongOrbAdminBypassProvider),
      orbs: ref.read(horongOrbControllerProvider.notifier),
    );
    if (c == PvpEntryCharge.insufficient) {
      if (mounted) await showLoungeOrbShortDialog(context);
      return false;
    }
    return true;
  }

  Future<void> _toggleReady() => _guard(() async {
    final room = _room;
    if (room == null) return;
    final me = room.player(_service.myUid);
    final next = !(me?.ready ?? false);
    if (next && !room.ruleCompatible)
      throw StateError('스킬전은 두 선수 모두 앱 업데이트가 필요해요.');
    if (next && !await _charge(room.settings.mode)) return;
    await _service.setReady(room.code, next);
  });

  Future<void> _leave() => _guard(() async {
    final room = _room;
    if (room == null) return;
    await _sub?.cancel();
    _sub = null;
    await _service.leave(room.code);
    _resetInvites();
    if (mounted) {
      setState(() {
        _room = null;
        if (_step != _LobbyStep.horong) _step = _LobbyStep.ways;
      });
    }
  });

  Future<void> _enterBattle(PvpRoomState room) async {
    _inBattle = true;
    final controller = createPvpRoomMatch(
      service: _service,
      room: room,
      myStats: _statsFor(room.settings.mode),
      mySkills: ref.read(loungeSkillControllerProvider).equippedSkills,
    );
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const ViewportRouteSettings(backgroundColor: PvpPalette.bg),
        builder: (_) => LoungePvpBattleScreen(controller: controller),
      ),
    );
    if (!mounted) return;
    await _sub?.cancel();
    _resetInvites();
    setState(() {
      _sub = null;
      _room = null;
      _inBattle = false;
      if (_step != _LobbyStep.horong) _step = _LobbyStep.ways;
    });
  }

  // ---------- 친구 초대 ----------

  void _resetInvites() {
    unawaited(_sentSub?.cancel());
    _sentSub = null;
    _invited.clear();
  }

  /// 내가 보낸 초대의 수락·거절을 따라간다(이 방 것만).
  void _watchSent(PvpFriendInviteService invites, String code) {
    if (_sentSub != null) return;
    _sentSub = invites.watchSent().listen((list) {
      if (!mounted) return;
      for (final i in list) {
        if (i.roomCode != code || !_invited.containsKey(i.toUid)) continue;
        final before = _invited[i.toUid];
        setState(() => _invited[i.toUid] = i.status);
        if (before != i.status && i.status == PvpInviteStatus.declined) {
          _snack('${i.toName.isEmpty ? '친구' : i.toName}님이 초대를 거절했어요.');
        }
      }
    }, onError: (Object _) {});
  }

  void _snack(String message) => ScaffoldMessenger.maybeOf(
    context,
  )?.showSnackBar(SnackBar(content: Text(message)));

  bool _canInvite(PvpRoomState room) =>
      _inviteService != null &&
      room.host.uid == _service.myUid &&
      !room.full &&
      room.status == PvpRoomStatus.waiting;

  Future<void> _openInviteSheet() async {
    final room = _room;
    final invites = _inviteService;
    if (room == null || invites == null || _busy) return;
    final Future<List<PvpInviteFriend>> Function() loader =
        widget.friendsLoader ?? ref.read(pvpInviteFriendsLoaderProvider);
    List<PvpInviteFriend> friends;
    try {
      friends = await loader();
    } catch (_) {
      if (mounted) _snack('친구 목록을 불러오지 못했어요. 다시 시도해 주세요.');
      return;
    }
    if (!mounted) return;
    final picked = await showModalBottomSheet<PvpInviteFriend>(
      context: context,
      backgroundColor: PvpPalette.panel,
      isScrollControlled: true,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 320),
        reverseDuration: Duration(milliseconds: 200),
      ),
      builder: (ctx) => PvpPopIn(
        slideFrom: const Offset(0, 0.08),
        beginScale: 0.96,
        child: SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.8,
            ),
            child: Column(
              key: const ValueKey('pvp-invite-sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Text(
                    '친구 초대 · 누르면 바로 초대를 보내요',
                    style: TextStyle(
                      color: PvpPalette.accent,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (friends.isEmpty)
                  const Padding(
                    key: ValueKey('pvp-invite-empty'),
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 18),
                    child: Text(
                      '아직 등록된 친구가 없어요.\n친구 메뉴에서 친구를 먼저 추가하거나, 위의 초대 코드를 알려 주세요.',
                      style: TextStyle(
                        color: PvpPalette.ink,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [for (final f in friends) _inviteTile(ctx, f)],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    await _guard(() async {
      await invites.sendInvite(
        roomCode: room.code,
        fromName: _myName,
        friend: picked,
      );
      if (!mounted) return;
      setState(() => _invited[picked.uid] = PvpInviteStatus.pending);
      _watchSent(invites, room.code);
      _snack('${picked.name}님에게 초대를 보냈어요!');
    });
  }

  Widget _inviteTile(BuildContext ctx, PvpInviteFriend f) {
    final status = _invited[f.uid];
    final waiting = status == PvpInviteStatus.pending;
    final badge = switch (status) {
      PvpInviteStatus.pending => '초대함',
      PvpInviteStatus.accepted => '수락함',
      PvpInviteStatus.declined => '거절함 · 다시 초대',
      PvpInviteStatus.cancelled => '다시 초대',
      null => '초대',
    };
    return ListTile(
      key: ValueKey('pvp-invite-friend-${f.uid}'),
      enabled: !waiting,
      leading: CircleAvatar(
        backgroundColor: PvpPalette.panelSoft,
        child: Text(
          f.name.isEmpty ? '?' : f.name.characters.first,
          style: const TextStyle(
            color: PvpPalette.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      title: Text(
        f.name,
        style: const TextStyle(
          color: PvpPalette.ink,
          fontWeight: FontWeight.w800,
        ),
      ),
      subtitle: Text(f.label, style: const TextStyle(color: PvpPalette.soft)),
      trailing: Text(
        badge,
        key: ValueKey('pvp-invite-badge-${f.uid}'),
        style: TextStyle(
          color: waiting ? PvpPalette.soft : PvpPalette.accent,
          fontWeight: FontWeight.w900,
        ),
      ),
      onTap: waiting ? null : () => Navigator.pop(ctx, f),
    );
  }

  bool _horongUnlocked(PvpHorongProgress p, int level) =>
      ref.read(horongOrbAdminBypassProvider) || p.isUnlocked(level);

  /// 지금 고른 단계. 잠긴 단계를 골라 두었으면 도전할 단계로 되돌린다.
  int _selectedHorong(PvpHorongProgress p) {
    final s = _horongLevel;
    if (s != null && _horongUnlocked(p, s)) return s;
    return p.nextChallengeLevel;
  }

  /// 「호롱이와 대결」 한 판(무료 · 양쪽 표준 스펙).
  Future<void> _practice({PvpBattleRule? rule}) => _guard(() async {
    if (rule != null)
      setState(() => _settings = _settings.copyWith(rule: rule));
    if (!await _charge(PvpMatchMode.practiceAi)) return;
    if (!mounted) return;
    final level = pvpHorongLevel(
      _selectedHorong(ref.read(pvpHorongProgressProvider)),
    );
    await startPvpHorongBattle(
      context,
      settings: _settings,
      myName: _myName,
      level: level,
    );
    // 이겨서 다음 단계가 열렸으면 그 단계를 바로 고른 상태로 돌아온다.
    if (mounted) setState(() => _horongLevel = null);
  });

  void _tournament() {
    final mode = _settings.mode == PvpMatchMode.practiceAi
        ? PvpMatchMode.friendly
        : _settings.mode;
    unawaited(
      Navigator.of(context).push(
        pvpCuteRoute<void>(
          settings: const ViewportRouteSettings(backgroundColor: PvpPalette.bg),
          builder: (_) => LoungePvpTournamentScreen(
            settings: _settings.copyWith(mode: mode),
            myName: _myName,
          ),
        ),
      ),
    );
  }

  bool get _atRoot =>
      _room == null &&
      (_step == _LobbyStep.together || _step == _LobbyStep.horong);

  /// 왼쪽 위 ← : 한 단계씩 돌아간다.
  void _back() {
    if (_room != null || _atRoot) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {
      _error = null;
      _step = switch (_step) {
        _LobbyStep.create || _LobbyStep.join => _LobbyStep.ways,
        _ => _LobbyStep.together,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(loungeBlockUpgradeControllerProvider);
    return PopScope(
      canPop: _room != null || _atRoot,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: PvpPalette.bg,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final barH = (box.maxHeight * 0.1).clamp(40.0, 56.0);
              final pad = box.maxHeight < 420 ? 6.0 : 10.0;
              _u = ((box.maxHeight - barH) / 470).clamp(0.85, 1.4);
              _compactSettings = box.maxHeight < 420;
              return Padding(
                padding: EdgeInsets.all(pad),
                child: Column(
                  children: [
                    SizedBox(height: barH, child: _topBar(barH)),
                    SizedBox(height: pad),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final depth = _depth;
                          if (depth != _lastDepth) {
                            _stepDir = depth > _lastDepth ? 1 : -1;
                            _lastDepth = depth;
                          }
                          return PvpStepSwitcher(
                            stepKey: _room != null ? 'room' : _step.name,
                            direction: _stepDir,
                            child: _page(pad),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _page(double pad) {
    if (_room != null) {
      // 대기방: 기존 구성(왼쪽 방 설정 고정 · 오른쪽 대기방)을 그대로 둔다.
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: PvpPopIn(
              slideFrom: const Offset(-0.04, 0),
              child: PvpPanel(
                key: const ValueKey('pvp-lobby-settings'),
                child: _settingsPanel(),
              ),
            ),
          ),
          SizedBox(width: pad),
          Expanded(
            flex: 6,
            child: PvpPopIn(
              delay: const Duration(milliseconds: 80),
              slideFrom: const Offset(0.05, 0),
              child: PvpPanel(
                key: const ValueKey('pvp-lobby-room'),
                child: _roomPanel(),
              ),
            ),
          ),
        ],
      );
    }
    return switch (_step) {
      _LobbyStep.together => _togetherPage(pad),
      _LobbyStep.ways => _waysPage(pad),
      _LobbyStep.create => _createPage(pad),
      _LobbyStep.join => _joinPage(pad),
      _LobbyStep.horong => _horongPage(pad),
    };
  }

  Widget _topBar(double h) => Row(
    children: [
      PvpPressBounce(
        pressedScale: 0.86,
        child: IconButton(
          key: const ValueKey('pvp-lobby-back'),
          onPressed: _back,
          icon: const Icon(Icons.arrow_back_rounded, color: PvpPalette.ink),
        ),
      ),
      Icon(
        Icons.sports_esports_rounded,
        color: PvpPalette.accent,
        size: h * 0.55,
      ),
      const SizedBox(width: 8),
      Flexible(
        child: PvpFitText(
          _title,
          style: TextStyle(
            color: PvpPalette.ink,
            fontWeight: FontWeight.w900,
            fontSize: h * 0.46,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: PvpFitText(
          _crumb,
          style: TextStyle(
            color: PvpPalette.soft,
            fontWeight: FontWeight.w700,
            fontSize: h * 0.28,
          ),
        ),
      ),
      const Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: LoungeOrbChip(dense: true),
        ),
      ),
      const SizedBox(width: 4),
      const PvpSoundToggles(),
    ],
  );

  String get _title {
    if (_room != null) return '1:1 대전 · 대기방';
    return switch (_step) {
      _LobbyStep.together => '같이하기',
      _LobbyStep.ways => '1:1 대전',
      _LobbyStep.create => '1:1 대전 · 방 만들기',
      _LobbyStep.join => '1:1 대전 · 초대 코드로 입장',
      _LobbyStep.horong => '호롱이와 대결',
    };
  }

  String get _crumb {
    if (_room != null) return '방 설정으로 고정';
    return switch (_step) {
      _LobbyStep.together => '블록게임 › 같이하기',
      _LobbyStep.ways => '블록게임 › 같이하기 › 1:1',
      _LobbyStep.create || _LobbyStep.join => '블록게임 › 같이하기 › 1:1',
      _LobbyStep.horong => '블록게임 › 혼자하기 › 호롱이와 대결',
    };
  }

  // ---------- 같이하기 ----------

  Widget _choiceCard({
    required Key key,
    required IconData icon,
    required Color color,
    required String title,
    required List<String> lines,
    required String action,
    required VoidCallback? onTap,
  }) {
    return PvpPressBounce(
      enabled: onTap != null,
      pressedScale: 0.95,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: key,
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: EdgeInsets.all(12 * _u),
            decoration: BoxDecoration(
              color: PvpPalette.panel,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: color.withValues(alpha: 0.7),
                width: 1.6,
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, color: color, size: 34 * _u),
                          SizedBox(height: 6 * _u),
                          Text(
                            title,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w900,
                              fontSize: 22 * _u,
                            ),
                          ),
                          SizedBox(height: 6 * _u),
                          for (final l in lines)
                            Text(
                              l,
                              style: TextStyle(
                                color: PvpPalette.soft,
                                fontSize: 13 * _u,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                Text(
                  action,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 13 * _u,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepLabel(String t) => Padding(
    padding: EdgeInsets.only(bottom: 6 * _u),
    child: PvpFitText(
      t,
      style: TextStyle(
        color: PvpPalette.accent,
        fontWeight: FontWeight.w900,
        fontSize: 15 * _u,
      ),
    ),
  );

  Widget _errorText() => _error == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            _error!,
            key: const ValueKey('pvp-lobby-error'),
            style: const TextStyle(
              color: PvpPalette.warn,
              fontWeight: FontWeight.w700,
            ),
          ),
        );

  Widget _togetherPage(double pad) => Column(
    key: const ValueKey('pvp-step-together'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _stepLabel('무엇을 할까요?'),
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: PvpPopIn(
                delay: const Duration(milliseconds: 40),
                child: _choiceCard(
                  key: const ValueKey('pvp-together-1v1'),
                  icon: Icons.sports_kabaddi_rounded,
                  color: PvpPalette.accent,
                  title: '1:1 대전',
                  lines: const ['친구 한 명과 겨뤄요'],
                  action: '선택하기 ›',
                  onTap: () => setState(() => _step = _LobbyStep.ways),
                ),
              ),
            ),
            SizedBox(width: pad),
            Expanded(
              child: PvpPopIn(
                delay: const Duration(milliseconds: 110),
                child: _choiceCard(
                  key: const ValueKey('pvp-tournament-open'),
                  icon: Icons.account_tree_rounded,
                  color: _kTogether,
                  title: '친구 8인 토너먼트',
                  lines: const ['3라운드 · 1~8위 순위 결정'],
                  action: '대기실로 이동 ›',
                  onTap: _busy ? null : _tournament,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _waysPage(double pad) {
    final canInvite = _inviteService != null;
    return Column(
      key: const ValueKey('pvp-step-ways'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _stepLabel('1:1 대전 — 어떻게 만날까요?'),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: PvpPopIn(
                  delay: const Duration(milliseconds: 30),
                  child: _choiceCard(
                    key: const ValueKey('pvp-way-create'),
                    icon: Icons.add_home_rounded,
                    color: PvpPalette.accent,
                    title: '방 만들기',
                    lines: const ['초대 코드를 만들어', '친구를 불러요'],
                    action: '경기 설정 ›',
                    onTap: () => setState(() {
                      _inviteAfterCreate = false;
                      _step = _LobbyStep.create;
                    }),
                  ),
                ),
              ),
              SizedBox(width: pad),
              Expanded(
                child: PvpPopIn(
                  delay: const Duration(milliseconds: 90),
                  child: _choiceCard(
                    key: const ValueKey('pvp-way-join'),
                    icon: Icons.login_rounded,
                    color: PvpPalette.ink,
                    title: '초대 코드로 입장',
                    lines: const ['친구가 알려 준', '코드를 넣어요'],
                    action: '코드 입력 ›',
                    onTap: () => setState(() {
                      _error = null;
                      _step = _LobbyStep.join;
                    }),
                  ),
                ),
              ),
              SizedBox(width: pad),
              Expanded(
                child: PvpPopIn(
                  delay: const Duration(milliseconds: 150),
                  child: _choiceCard(
                    key: const ValueKey('pvp-way-invite'),
                    icon: Icons.person_add_alt_1_rounded,
                    color: _kTogether,
                    title: '친구 목록에서 초대',
                    lines: canInvite
                        ? const ['방을 만들고 친구를', '바로 불러요']
                        : const ['온라인 연결이 필요해요', '초대 코드를 써 주세요'],
                    action: canInvite ? '경기 설정 ›' : '사용 불가',
                    onTap: canInvite
                        ? () => setState(() {
                            _inviteAfterCreate = true;
                            _step = _LobbyStep.create;
                          })
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
        _errorText(),
      ],
    );
  }

  // ---------- 1:1 경기 설정(방 만들기) ----------

  Widget _createPage(double pad) {
    final s = _settings.mode == PvpMatchMode.practiceAi
        ? _settings.copyWith(mode: PvpMatchMode.friendly)
        : _settings;
    final stats = _statsFor(s.mode);
    final adminFree = ref.watch(horongOrbAdminBypassProvider);
    void set(PvpMatchSettings Function(PvpMatchSettings cur) f) => setState(() {
      final cur = _settings.mode == PvpMatchMode.practiceAi
          ? _settings.copyWith(mode: PvpMatchMode.friendly)
          : _settings;
      _settings = f(cur);
    });
    return Row(
      key: const ValueKey('pvp-step-create'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 6,
          child: PvpPopIn(
            slideFrom: const Offset(-0.04, 0),
            child: PvpPanel(
              key: const ValueKey('pvp-lobby-settings'),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PvpPopIn(
                      delay: const Duration(milliseconds: 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _label('경기 종류'),
                          Row(
                            children: [
                              for (final m in const [
                                PvpMatchMode.friendly,
                                PvpMatchMode.ranked,
                              ]) ...[
                                if (m != PvpMatchMode.friendly)
                                  const SizedBox(width: 6),
                                Expanded(
                                  child: _option(
                                    key: ValueKey('pvp-mode-${m.id}'),
                                    title: m.label,
                                    sub: m == PvpMatchMode.friendly
                                        ? '동일 스펙 · ${pvpEntryLabel(m, adminFree: adminFree)}'
                                        : '내 강화 반영 · ${pvpEntryLabel(m, adminFree: adminFree)}',
                                    selected: s.mode == m,
                                    onTap: () =>
                                        set((c) => c.copyWith(mode: m)),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    PvpPopIn(
                      delay: const Duration(milliseconds: 90),
                      child: _ruleOptions(s, false, set),
                    ),
                    PvpPopIn(
                      delay: const Duration(milliseconds: 140),
                      child: _compactSettings
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _timeOptions(s, false, set)),
                                const SizedBox(width: 6),
                                Expanded(child: _colorOptions(s, false, set)),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _timeOptions(s, false, set),
                                _colorOptions(s, false, set),
                              ],
                            ),
                    ),
                    const SizedBox(height: 8),
                    PvpPopIn(
                      delay: const Duration(milliseconds: 190),
                      child: _statsBox(stats),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: pad),
        Expanded(
          flex: 4,
          child: PvpPopIn(
            delay: const Duration(milliseconds: 90),
            slideFrom: const Offset(0.05, 0),
            child: PvpPanel(
              key: const ValueKey('pvp-lobby-room'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _sectionTitle('방 설정 요약'),
                          _summaryRow(
                            '경기 종류',
                            '${s.mode.label} · ${pvpEntryLabel(s.mode, adminFree: adminFree)}',
                          ),
                          _summaryRow('경기 방식', s.rule.label),
                          _summaryRow('제한시간', s.timeLimit.label),
                          _summaryRow('색상 수', s.colors.label),
                          _errorText(),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8 * _u),
                  _bigButton(
                    const ValueKey('pvp-room-create'),
                    _inviteAfterCreate
                        ? Icons.person_add_alt_1_rounded
                        : Icons.add_home_rounded,
                    _inviteAfterCreate ? '방 만들고 친구 초대 ›' : '방 만들기 ›',
                    _create,
                  ),
                  SizedBox(height: 6 * _u),
                  Text(
                    _inviteAfterCreate
                        ? '방을 만들면 친구 목록이 바로 열려요.'
                        : '만들면 대기방으로 이동해요.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: PvpPalette.soft,
                      fontSize: 11.5 * _u,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String k, String v) => Padding(
    padding: EdgeInsets.symmetric(vertical: 5 * _u),
    child: Row(
      children: [
        Expanded(
          child: Text(
            k,
            style: TextStyle(color: PvpPalette.soft, fontSize: 13 * _u),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.8, end: 1).animate(anim),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(v),
            child: PvpFitText(
              v,
              style: TextStyle(
                color: PvpPalette.ink,
                fontWeight: FontWeight.w900,
                fontSize: 14 * _u,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _statsBox(PvpPlayerStats stats) => Container(
    key: const ValueKey('pvp-lobby-stats'),
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: PvpPalette.panelSoft,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PvpFitText(
          '내 대전 스펙 · ${stats.label}',
          style: TextStyle(
            color: PvpPalette.accent,
            fontWeight: FontWeight.w900,
            fontSize: 13 * _u,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            PvpBadge(
              '공격 ×${stats.attackRate.toStringAsFixed(2)}',
              color: PvpPalette.attack,
              fontSize: 11 * _u,
            ),
            PvpBadge(
              '등불 ${(stats.lanternChance * 100).round()}%',
              color: const Color(0xFFFFE9A8),
              fontSize: 11 * _u,
            ),
            PvpBadge(
              '손패 바꾸기 ${stats.shuffles}회',
              color: PvpPalette.me,
              fontSize: 11 * _u,
            ),
            PvpBadge(
              '한 번 투하 최대 ${stats.dropCap}개',
              color: PvpPalette.rival,
              fontSize: 11 * _u,
            ),
          ],
        ),
      ],
    ),
  );

  Widget _ruleOptions(
    PvpMatchSettings s,
    bool locked,
    void Function(PvpMatchSettings Function(PvpMatchSettings)) set,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _label('경기 방식'),
      Row(
        children: [
          for (final rule in PvpBattleRule.values) ...[
            if (rule != PvpBattleRule.values.first) const SizedBox(width: 6),
            Expanded(
              child: _option(
                key: ValueKey('pvp-rule-${rule.id}'),
                title: rule.label,
                sub: rule == PvpBattleRule.combo ? '기존 배치·콤보' : '충전·스킬 발동',
                selected: s.rule == rule,
                onTap: locked
                    ? null
                    : () => set((cur) => cur.copyWith(rule: rule)),
              ),
            ),
          ],
        ],
      ),
    ],
  );

  // ---------- 초대 코드로 입장 ----------

  Widget _joinPage(double pad) {
    final s = _settings;
    void set(PvpMatchSettings Function(PvpMatchSettings cur) f) =>
        setState(() => _settings = f(_settings));
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: PvpPopIn(
          beginScale: 0.92,
          child: PvpPanel(
            key: const ValueKey('pvp-step-join'),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _sectionTitle('초대 코드로 입장', _online ? '서버 연결' : '오프라인 시뮬레이션'),
                  Text(
                    '친구가 알려 준 초대 코드를 넣어 주세요. 경기 종류·시간·색상은 방장이 정한 설정을 따라요.',
                    style: TextStyle(
                      color: PvpPalette.soft,
                      fontSize: 12.5 * _u,
                      height: 1.35,
                    ),
                  ),
                  SizedBox(height: 10 * _u),
                  TextField(
                    key: const ValueKey('pvp-code-field'),
                    controller: _code,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [LengthLimitingTextInputFormatter(8)],
                    onSubmitted: (_) {
                      if (!_busy) unawaited(_join());
                    },
                    style: TextStyle(
                      color: PvpPalette.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 22 * _u,
                      letterSpacing: 4,
                    ),
                    decoration: InputDecoration(
                      hintText: '초대 코드',
                      hintStyle: const TextStyle(
                        color: PvpPalette.soft,
                        letterSpacing: 0,
                      ),
                      filled: true,
                      fillColor: PvpPalette.panelSoft,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  _ruleOptions(s, false, set),
                  Text(
                    '방의 경기 방식과 달라도 자동으로 맞춰 들어가요.',
                    style: TextStyle(
                      color: PvpPalette.soft,
                      fontSize: 11.5 * _u,
                    ),
                  ),
                  _errorText(),
                  SizedBox(height: 12 * _u),
                  Align(
                    alignment: Alignment.centerRight,
                    child: PvpPressBounce(
                      enabled: !_busy,
                      child: FilledButton.icon(
                        key: const ValueKey('pvp-code-join'),
                        onPressed: _busy ? null : _join,
                        icon: const Icon(Icons.login_rounded),
                        label: const Text(
                          '입장 ›',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: PvpPalette.accent,
                          foregroundColor: PvpPalette.bg,
                          padding: EdgeInsets.symmetric(
                            vertical: 12 * _u,
                            horizontal: 28,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- 호롱이와 대결 ----------

  Widget _horongPage(double pad) {
    final s = _settings;
    void set(PvpMatchSettings Function(PvpMatchSettings cur) f) =>
        setState(() => _settings = f(_settings));
    final progress = ref.watch(pvpHorongProgressProvider);
    final sel = _selectedHorong(progress);
    final claimed = progress.isRewardClaimed(sel);
    final best = progress.bestScoreOf(sel);
    final panel = _horongPanel();
    // _horongPanel: [머리줄, 간격, 격자, 정보, 간격, 도전, 간격, 다른 방식 도전, 안내]
    return Row(
      key: const ValueKey('pvp-step-horong'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 6,
          child: PvpPopIn(
            slideFrom: const Offset(-0.04, 0),
            child: PvpPanel(
              key: const ValueKey('pvp-lobby-settings'),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    panel[0],
                    panel[1],
                    panel[2],
                    SizedBox(height: 4 * _u),
                    _ruleOptions(s, false, set),
                    if (_compactSettings)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _timeOptions(s, false, set)),
                          const SizedBox(width: 6),
                          Expanded(child: _colorOptions(s, false, set)),
                        ],
                      )
                    else ...[
                      _timeOptions(s, false, set),
                      _colorOptions(s, false, set),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: pad),
        Expanded(
          flex: 4,
          child: PvpPopIn(
            delay: const Duration(milliseconds: 90),
            slideFrom: const Offset(0.05, 0),
            child: PvpPanel(
              key: const ValueKey('pvp-lobby-room'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 64 * _u,
                              height: 64 * _u,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: PvpPalette.accent,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.smart_toy_rounded,
                                color: PvpPalette.accent,
                                size: 36 * _u,
                              ),
                            ),
                          ),
                          SizedBox(height: 8 * _u),
                          panel[3],
                          SizedBox(height: 8 * _u),
                          _summaryRow(
                            '지금 설정',
                            '${s.rule.label} · ${s.timeLimit.label} · ${s.colors.label}',
                          ),
                          _summaryRow('입장', '무료 · 양쪽 표준 스펙'),
                          if (best > 0)
                            _summaryRow('이 단계 최고', '${formatPvpScore(best)}점'),
                          if (claimed) const SizedBox.shrink(),
                          _errorText(),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8 * _u),
                  panel[5],
                  panel[8],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- 경기 설정 ----------

  Widget _settingsPanel() {
    final locked = _room != null;
    final s = _room?.settings ?? _settings;
    final stats = _statsFor(s.mode);
    final adminFree = ref.watch(horongOrbAdminBypassProvider);
    void set(PvpMatchSettings Function(PvpMatchSettings cur) f) {
      if (!locked) setState(() => _settings = f(_settings));
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle('경기 설정', locked ? '방 설정으로 고정' : null),
          _label('경기 종류'),
          Row(
            children: [
              for (final m in PvpMatchMode.values) ...[
                if (m != PvpMatchMode.values.first) const SizedBox(width: 6),
                Expanded(
                  child: _option(
                    key: ValueKey('pvp-mode-${m.id}'),
                    title: m.label,
                    sub: switch (m) {
                      PvpMatchMode.ranked =>
                        '내 강화 반영 · ${pvpEntryLabel(m, adminFree: adminFree)}',
                      PvpMatchMode.friendly =>
                        '동일 스펙 · ${pvpEntryLabel(m, adminFree: adminFree)}',
                      PvpMatchMode.practiceAi => 'Lv.1~10 도전 · 무료',
                    },
                    selected: s.mode == m,
                    onTap: locked
                        ? null
                        : () => set((c) => c.copyWith(mode: m)),
                  ),
                ),
              ],
            ],
          ),
          _label('경기 방식'),
          Row(
            children: [
              for (final rule in PvpBattleRule.values) ...[
                if (rule != PvpBattleRule.values.first)
                  const SizedBox(width: 6),
                Expanded(
                  child: _option(
                    key: ValueKey('pvp-rule-${rule.id}'),
                    title: rule.label,
                    sub: rule == PvpBattleRule.combo ? '기존 배치·콤보' : '충전·스킬 발동',
                    selected: s.rule == rule,
                    onTap: locked
                        ? null
                        : () => set((cur) => cur.copyWith(rule: rule)),
                  ),
                ),
              ],
            ],
          ),
          if (_compactSettings)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _timeOptions(s, locked, set)),
                const SizedBox(width: 6),
                Expanded(child: _colorOptions(s, locked, set)),
              ],
            )
          else ...[
            _timeOptions(s, locked, set),
            _colorOptions(s, locked, set),
          ],
          const SizedBox(height: 8),
          Container(
            key: const ValueKey('pvp-lobby-stats'),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: PvpPalette.panelSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PvpFitText(
                  '내 대전 스펙 · ${stats.label}',
                  style: TextStyle(
                    color: PvpPalette.accent,
                    fontWeight: FontWeight.w900,
                    fontSize: 13 * _u,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    PvpBadge(
                      '공격 ×${stats.attackRate.toStringAsFixed(2)}',
                      color: PvpPalette.attack,
                      fontSize: 11 * _u,
                    ),
                    PvpBadge(
                      '등불 ${(stats.lanternChance * 100).round()}%',
                      color: const Color(0xFFFFE9A8),
                      fontSize: 11 * _u,
                    ),
                    PvpBadge(
                      '손패 바꾸기 ${stats.shuffles}회',
                      color: PvpPalette.me,
                      fontSize: 11 * _u,
                    ),
                    PvpBadge(
                      '한 번 투하 최대 ${stats.dropCap}개',
                      color: PvpPalette.rival,
                      fontSize: 11 * _u,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final line in const [
            '콤보가 끊기는 순간 쌓인 공격이 함정 타일로 상대에게 날아가요.',
            '받은 함정은 예고 바에 쌓이고, 내 콤보로 먼저 상쇄해요.',
            '놓을 곳이 없으면 K.O., 시간이 끝나면 점수가 높은 쪽 승리!',
          ])
            Padding(
              padding: EdgeInsets.only(bottom: 2),
              child: Text(
                '· $line',
                style: TextStyle(
                  color: PvpPalette.soft,
                  fontSize: 12 * _u,
                  height: 1.3,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t, [String? note]) => Padding(
    padding: EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Expanded(
          child: PvpFitText(
            t,
            style: TextStyle(
              color: PvpPalette.ink,
              fontWeight: FontWeight.w900,
              fontSize: 18 * _u,
            ),
          ),
        ),
        if (note != null)
          PvpBadge(note, color: PvpPalette.soft, fontSize: 11 * _u),
      ],
    ),
  );

  Widget _timeOptions(
    PvpMatchSettings s,
    bool locked,
    void Function(PvpMatchSettings Function(PvpMatchSettings)) set,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _label('제한시간'),
      Row(
        children: [
          for (final t in PvpTimeLimit.values) ...[
            if (t != PvpTimeLimit.values.first) const SizedBox(width: 6),
            Expanded(
              child: _option(
                key: ValueKey('pvp-time-${t.seconds}'),
                title: t.label,
                sub: pvpClock(t.duration),
                selected: s.timeLimit == t,
                onTap: locked
                    ? null
                    : () => set((c) => c.copyWith(timeLimit: t)),
              ),
            ),
          ],
        ],
      ),
    ],
  );
  Widget _colorOptions(
    PvpMatchSettings s,
    bool locked,
    void Function(PvpMatchSettings Function(PvpMatchSettings)) set,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _label('색상 수'),
      Row(
        children: [
          for (final c in PvpColorCount.values) ...[
            if (c != PvpColorCount.values.first) const SizedBox(width: 6),
            Expanded(
              child: _option(
                key: ValueKey('pvp-colors-${c.count}'),
                title: c.label,
                sub: c == PvpColorCount.three ? '콤보 잇기 쉬움' : '고수용 · 큰 콤보',
                selected: s.colors == c,
                onTap: locked
                    ? null
                    : () => set((cur) => cur.copyWith(colors: c)),
              ),
            ),
          ],
        ],
      ),
    ],
  );

  Widget _label(String t) => Padding(
    padding: EdgeInsets.only(top: 6 * _u, bottom: 4 * _u),
    child: Text(
      t,
      style: TextStyle(
        color: PvpPalette.soft,
        fontWeight: FontWeight.w800,
        fontSize: 12 * _u,
      ),
    ),
  );

  Widget _option({
    required Key key,
    required String title,
    required String sub,
    required bool selected,
    VoidCallback? onTap,
  }) {
    return PvpPressBounce(
      enabled: onTap != null,
      pressedScale: 0.92,
      child: AnimatedScale(
        scale: selected ? 1.0 : 0.97,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: Semantics(
          button: true,
          selected: selected,
          label: '$title, $sub',
          child: InkWell(
            key: key,
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(vertical: 6 * _u, horizontal: 6),
              decoration: BoxDecoration(
                color: selected
                    ? PvpPalette.accent.withValues(alpha: 0.22)
                    : PvpPalette.panelSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? PvpPalette.accent : PvpPalette.line,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  PvpFitText(
                    title,
                    alignment: Alignment.center,
                    style: TextStyle(
                      color: selected ? PvpPalette.accent : PvpPalette.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 15 * _u,
                    ),
                  ),
                  PvpFitText(
                    sub,
                    alignment: Alignment.center,
                    style: TextStyle(
                      color: PvpPalette.soft,
                      fontSize: 10.5 * _u,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- 방 ----------

  Widget _roomPanel() {
    final room = _room;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle('1:1 대전', _online ? '서버 연결' : '오프라인 시뮬레이션'),
          if (room == null) ..._noRoom() else ..._inRoom(room),
          if (_error != null)
            Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                _error!,
                key: const ValueKey('pvp-lobby-error'),
                style: TextStyle(
                  color: PvpPalette.warn,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          const SizedBox(height: 8),
          _flowCard(),
          SizedBox(height: 8 * _u),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            key: const ValueKey('pvp-tournament-open'),
            onPressed: _busy ? null : _tournament,
            icon: const Icon(Icons.account_tree_rounded),
            label: PvpFitText(
              '친구 8인 순위결정 토너먼트 (3라운드 · 1~8위)',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13 * _u),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: PvpPalette.ink,
              side: const BorderSide(color: PvpPalette.accent),
              padding: EdgeInsets.symmetric(vertical: 10 * _u, horizontal: 10),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _noRoom() {
    if (_settings.mode == PvpMatchMode.practiceAi) return _horongPanel();
    return [
      _bigButton(
        const ValueKey('pvp-room-create'),
        Icons.add_home_rounded,
        '방 만들기 · ${_settings.mode.label} ${_settings.rule.label} ${_settings.timeLimit.label} ${_settings.colors.label}',
        _create,
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey('pvp-code-field'),
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [LengthLimitingTextInputFormatter(8)],
              style: TextStyle(
                color: PvpPalette.ink,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: '초대 코드',
                hintStyle: TextStyle(color: PvpPalette.soft, letterSpacing: 0),
                filled: true,
                fillColor: PvpPalette.panelSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          PvpPressBounce(
            enabled: !_busy,
            child: FilledButton(
              key: const ValueKey('pvp-code-join'),
              onPressed: _busy ? null : _join,
              style: FilledButton.styleFrom(
                backgroundColor: PvpPalette.me,
                foregroundColor: PvpPalette.bg,
              ),
              child: Text('입장', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      TextButton.icon(
        key: const ValueKey('pvp-practice-quick'),
        onPressed: _busy ? null : _practice,
        icon: const Icon(Icons.smart_toy_rounded, size: 18),
        label: PvpFitText(
          '호롱이와 대결 · ${_settings.rule.label} · Lv.${_selectedHorong(ref.watch(pvpHorongProgressProvider))} (무료)',
          style: TextStyle(fontSize: 12 * _u, fontWeight: FontWeight.w700),
        ),
        style: TextButton.styleFrom(
          foregroundColor: PvpPalette.soft,
          alignment: Alignment.centerLeft,
        ),
      ),
      TextButton.icon(
        key: const ValueKey('pvp-practice-quick-alternate'),
        onPressed: _busy ? null : () => _practice(rule: _otherRule),
        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
        label: PvpFitText(
          '호롱이와 ${_otherRule.label} 바로 시작 (무료)',
          style: TextStyle(fontSize: 12 * _u, fontWeight: FontWeight.w800),
        ),
      ),
    ];
  }

  PvpBattleRule get _otherRule => _settings.rule == PvpBattleRule.combo
      ? PvpBattleRule.skills
      : PvpBattleRule.combo;

  List<Widget> _inRoom(PvpRoomState room) {
    final me = room.player(_service.myUid);
    final ready = me?.ready ?? false;
    return [
      Row(
        children: [
          Text(
            '초대 코드',
            style: TextStyle(
              color: PvpPalette.soft,
              fontWeight: FontWeight.w800,
              fontSize: 12 * _u,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: PvpFitText(
              room.code,
              key: const ValueKey('pvp-room-code'),
              style: TextStyle(
                color: PvpPalette.accent,
                fontWeight: FontWeight.w900,
                fontSize: 30 * _u,
                letterSpacing: 4,
              ),
            ),
          ),
          IconButton(
            key: const ValueKey('pvp-room-copy'),
            tooltip: '코드 복사',
            onPressed: () => Clipboard.setData(ClipboardData(text: room.code)),
            icon: const Icon(Icons.copy_rounded, color: PvpPalette.soft),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Row(
        children: [
          Expanded(
            child: _slot(
              room.host,
              host: true,
              mine: room.host.uid == _service.myUid,
            ),
          ),
          const SizedBox(width: 6),
          PvpFitText(
            'VS',
            style: TextStyle(
              color: PvpPalette.soft,
              fontWeight: FontWeight.w900,
              fontSize: 18 * _u,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _slot(
              room.guest,
              host: false,
              mine: room.guest?.uid == _service.myUid,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      if (_canInvite(room)) ...[
        PvpPressBounce(
          enabled: !_busy,
          child: OutlinedButton.icon(
            key: const ValueKey('pvp-room-invite-friend'),
            onPressed: _busy ? null : () => unawaited(_openInviteSheet()),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: PvpFitText(
              _invited.isEmpty ? '친구 초대' : '친구 초대 · ${_invited.length}명 초대함',
              alignment: Alignment.center,
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14 * _u),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: PvpPalette.accent,
              side: const BorderSide(color: PvpPalette.accent),
              padding: EdgeInsets.symmetric(vertical: 10 * _u, horizontal: 10),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
      PvpFitText(
        !room.full
            ? (_canInvite(room)
                  ? '코드를 알려 주거나 「친구 초대」로 불러 주세요 · 기다리는 중…'
                  : '친구에게 코드를 알려 주세요 · 상대를 기다리는 중…')
            : (!room.ruleCompatible
                  ? '스킬전은 두 선수 모두 앱 업데이트 필요'
                  : room.bothReady
                  ? '곧 시작! 3초 카운트다운'
                  : '둘 다 「준비 완료」를 누르면 3초 뒤 시작해요'),
        key: const ValueKey('pvp-room-status'),
        style: TextStyle(
          color: PvpPalette.ink,
          fontWeight: FontWeight.w700,
          fontSize: 13 * _u,
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: _bigButton(
              const ValueKey('pvp-ready'),
              ready ? Icons.close_rounded : Icons.check_circle_rounded,
              ready
                  ? '준비 취소'
                  : '준비 완료 · ${pvpEntryLabel(room.settings.mode, adminFree: ref.watch(horongOrbAdminBypassProvider))}',
              room.full && (ready || room.ruleCompatible) ? _toggleReady : null,
            ),
          ),
          const SizedBox(width: 6),
          PvpPressBounce(
            enabled: !_busy,
            pressedScale: 0.9,
            child: OutlinedButton(
              key: const ValueKey('pvp-room-leave'),
              onPressed: _busy ? null : _leave,
              style: OutlinedButton.styleFrom(
                foregroundColor: PvpPalette.soft,
                side: const BorderSide(color: PvpPalette.line),
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text('나가기'),
            ),
          ),
        ],
      ),
    ];
  }

  // ---------- 호롱이와 대결 ----------

  List<Widget> _horongPanel() {
    final progress = ref.watch(pvpHorongProgressProvider);
    ref.watch(horongOrbAdminBypassProvider);
    final sel = _selectedHorong(progress);
    final def = pvpHorongLevel(sel);
    final claimed = progress.isRewardClaimed(sel);
    final best = progress.bestScoreOf(sel);
    Widget row(int from) => Padding(
      padding: EdgeInsets.only(bottom: 6 * _u),
      child: Row(
        children: [
          for (var l = from; l < from + 5; l++) ...[
            if (l != from) const SizedBox(width: 6),
            Expanded(child: _horongCell(l, progress, selected: l == sel)),
          ],
        ],
      ),
    );
    return [
      Row(
        children: [
          Expanded(
            child: PvpFitText(
              '호롱이와 대결 · 이기면 다음 단계가 열려요',
              style: TextStyle(
                color: PvpPalette.soft,
                fontSize: 12 * _u,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          PvpBadge(
            progress.highestClearedLevel == 0
                ? '최고 Lv.-'
                : '최고 Lv.${progress.highestClearedLevel}',
            key: const ValueKey('pvp-horong-best'),
            fontSize: 12 * _u,
          ),
          const SizedBox(width: 6),
          TextButton.icon(
            key: const ValueKey('pvp-horong-records-open'),
            onPressed: () => showPvpHorongRecordsDialog(context),
            icon: Icon(Icons.leaderboard_rounded, size: 16 * _u),
            label: Text(
              '기록보기',
              style: TextStyle(fontSize: 12 * _u, fontWeight: FontWeight.w800),
            ),
            style: TextButton.styleFrom(
              foregroundColor: PvpPalette.ink,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      SizedBox(height: 6 * _u),
      Container(
        key: const ValueKey('pvp-horong-grid'),
        child: Column(children: [row(1), row(6)]),
      ),
      Container(
        key: const ValueKey('pvp-horong-info'),
        padding: EdgeInsets.all(8 * _u),
        decoration: BoxDecoration(
          color: PvpPalette.panelSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PvpFitText(
              '${def.title} · ${(def.intervalMs / 1000).toStringAsFixed(def.intervalMs % 1000 == 0 ? 0 : 1)}초에 한 수',
              key: const ValueKey('pvp-horong-title'),
              style: TextStyle(
                color: PvpPalette.accent,
                fontWeight: FontWeight.w900,
                fontSize: 15 * _u,
              ),
            ),
            SizedBox(height: 2 * _u),
            Text(
              def.intro,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: PvpPalette.ink,
                fontSize: 12 * _u,
                height: 1.3,
              ),
            ),
            SizedBox(height: 4 * _u),
            PvpFitText(
              '최초 클리어 보상 · ${def.rewardLabel} · ${claimed ? '수령 완료' : '미수령'}'
              '${best > 0 ? ' · 최고 ${formatPvpScore(best)}점' : ''}',
              key: const ValueKey('pvp-horong-reward'),
              style: TextStyle(
                color: claimed ? PvpPalette.soft : const Color(0xFFFFE9A8),
                fontWeight: FontWeight.w800,
                fontSize: 12 * _u,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      _bigButton(
        const ValueKey('pvp-practice-start'),
        Icons.smart_toy_rounded,
        '호롱 Lv.$sel ${_settings.rule.label} 도전 (무료)',
        _horongUnlocked(progress, sel) ? _practice : null,
      ),
      const SizedBox(height: 4),
      _bigButton(
        const ValueKey('pvp-practice-start-alternate'),
        Icons.auto_awesome_rounded,
        '호롱 Lv.$sel ${_otherRule.label} 도전 (무료)',
        _horongUnlocked(progress, sel)
            ? () => _practice(rule: _otherRule)
            : null,
      ),
      PvpFitText(
        '스킬전은 블록을 깨서 1단계 이상 충전한 뒤 발동해요.',
        style: TextStyle(color: PvpPalette.soft, fontSize: 12 * _u),
      ),
    ];
  }

  Widget _horongCell(
    int level,
    PvpHorongProgress progress, {
    required bool selected,
  }) {
    final unlocked = _horongUnlocked(progress, level);
    final cleared = progress.isCleared(level);
    final color = selected
        ? PvpPalette.accent
        : (unlocked ? PvpPalette.ink : PvpPalette.soft);
    return PvpPressBounce(
      enabled: unlocked,
      pressedScale: 0.9,
      child: AnimatedScale(
        scale: selected ? 1.0 : 0.96,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: Semantics(
          button: true,
          selected: selected,
          enabled: unlocked,
          label:
              'Lv.$level ${pvpHorongLevel(level).name}${unlocked ? '' : ', 잠김'}${cleared ? ', 클리어' : ''}',
          child: InkWell(
            key: ValueKey('pvp-horong-lv-$level'),
            onTap: unlocked ? () => setState(() => _horongLevel = level) : null,
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(vertical: 6 * _u, horizontal: 2),
              decoration: BoxDecoration(
                color: selected
                    ? PvpPalette.accent.withValues(alpha: 0.2)
                    : PvpPalette.panelSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? PvpPalette.accent : PvpPalette.line,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    !unlocked
                        ? Icons.lock_rounded
                        : (cleared
                              ? Icons.check_circle_rounded
                              : Icons.smart_toy_rounded),
                    size: 16 * _u,
                    color: !unlocked
                        ? PvpPalette.soft
                        : (cleared ? PvpPalette.me : color),
                  ),
                  PvpFitText(
                    'Lv.$level',
                    alignment: Alignment.center,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w900,
                      fontSize: 13 * _u,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 대전 진행 흐름(서버 동기화 포함) 한눈에.
  Widget _flowCard() {
    const steps = [
      ('방 만들기', '초대 코드 6자리'),
      ('준비 완료', '둘 다 누르면'),
      ('3·2·1', '동시에 시작'),
      ('콤보 끊김', '함정 → 서버 → 상대'),
    ];
    return Container(
      key: const ValueKey('pvp-lobby-flow'),
      padding: EdgeInsets.all(8 * _u),
      decoration: BoxDecoration(
        color: PvpPalette.panelSoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PvpFitText(
            '대전 흐름 · 서버 실시간 동기화',
            style: TextStyle(
              color: PvpPalette.accent,
              fontWeight: FontWeight.w900,
              fontSize: 13 * _u,
            ),
          ),
          SizedBox(height: 6 * _u),
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: PvpPalette.soft,
                    size: 16 * _u,
                  ),
                Expanded(
                  child: Column(
                    children: [
                      PvpFitText(
                        steps[i].$1,
                        alignment: Alignment.center,
                        style: TextStyle(
                          color: PvpPalette.ink,
                          fontWeight: FontWeight.w900,
                          fontSize: 13 * _u,
                        ),
                      ),
                      PvpFitText(
                        steps[i].$2,
                        alignment: Alignment.center,
                        style: TextStyle(
                          color: PvpPalette.soft,
                          fontSize: 10.5 * _u,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 6 * _u),
          PvpFitText(
            '함정 목록·보드 스냅숏은 방 문서(blockPvpRooms)로 오가요',
            style: TextStyle(color: PvpPalette.soft, fontSize: 11 * _u),
          ),
        ],
      ),
    );
  }

  Widget _slot(PvpRoomPlayer? p, {required bool host, required bool mine}) {
    final color = mine ? PvpPalette.me : PvpPalette.rival;
    return Container(
      key: ValueKey(host ? 'pvp-slot-host' : 'pvp-slot-guest'),
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: PvpPalette.panelSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: p?.ready == true ? PvpPalette.me : PvpPalette.line,
          width: p?.ready == true ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PvpFitText(
            host ? '방장' : '도전자',
            style: TextStyle(
              color: PvpPalette.soft,
              fontSize: 11 * _u,
              fontWeight: FontWeight.w700,
            ),
          ),
          PvpFitText(
            p == null ? '기다리는 중…' : '${p.name}${mine ? ' (나)' : ''}',
            style: TextStyle(
              color: p == null ? PvpPalette.soft : color,
              fontSize: 16 * _u,
              fontWeight: FontWeight.w900,
            ),
          ),
          PvpFitText(
            p == null ? '-' : (p.ready ? '✔ 준비 완료' : '준비 중'),
            style: TextStyle(
              color: p?.ready == true ? PvpPalette.me : PvpPalette.soft,
              fontSize: 12 * _u,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bigButton(
    Key key,
    IconData icon,
    String label,
    Future<void> Function()? onTap,
  ) => PvpPressBounce(
    enabled: !(_busy || onTap == null),
    pressedScale: 0.95,
    child: FilledButton.icon(
      key: key,
      onPressed: _busy || onTap == null ? null : () => unawaited(onTap()),
      icon: Icon(icon),
      label: PvpFitText(
        label,
        alignment: Alignment.center,
        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15 * _u),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: PvpPalette.accent,
        foregroundColor: PvpPalette.bg,
        disabledBackgroundColor: const Color(0xFF6E5F48),
        padding: EdgeInsets.symmetric(vertical: 14 * _u, horizontal: 10),
      ),
    ),
  );
}


/// 「호롱이와 대결」 기록보기: 「내 기록」과 「서버 기록」을 한 창에서 전환해 본다.
Future<void> showPvpHorongRecordsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const Dialog(
      key: ValueKey('pvp-horong-records-dialog'),
      backgroundColor: PvpPalette.panel,
      insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: _PvpHorongRecordsBody(),
    ),
  );
}

class _PvpHorongRecordsBody extends ConsumerStatefulWidget {
  const _PvpHorongRecordsBody();

  @override
  ConsumerState<_PvpHorongRecordsBody> createState() =>
      _PvpHorongRecordsBodyState();
}

class _PvpHorongRecordsBodyState extends ConsumerState<_PvpHorongRecordsBody> {
  bool _server = false;

  Widget _tab(Key key, String label, bool server) {
    final on = _server == server;
    return Expanded(
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => _server = server),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: on ? PvpPalette.accent.withValues(alpha: 0.22) : null,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: on ? PvpPalette.accent : PvpPalette.line,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: on ? PvpPalette.ink : PvpPalette.soft,
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(pvpHorongProgressProvider);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520, maxHeight: 520),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    '호롱이와 대결 기록',
                    style: TextStyle(
                      color: PvpPalette.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('pvp-horong-records-close'),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: PvpPalette.soft),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                children: [
                  _tab(
                    const ValueKey('pvp-horong-records-tab-mine'),
                    '내 기록',
                    false,
                  ),
                  const SizedBox(width: 6),
                  _tab(
                    const ValueKey('pvp-horong-records-tab-server'),
                    '서버 기록',
                    true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(right: 8),
                child: _server ? _serverBody() : _mineBody(progress),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mineBody(PvpHorongProgress progress) {
    return Column(
      key: const ValueKey('pvp-horong-records-mine'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          progress.highestClearedLevel == 0
              ? '아직 클리어한 단계가 없어요'
              : '최고 클리어 Lv.${progress.highestClearedLevel}',
          style: const TextStyle(
            color: PvpPalette.accent,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 6),
        for (var lv = 1; lv <= pvpHorongMaxLevel; lv++)
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: PvpPalette.panelSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(
                    'Lv.$lv',
                    style: const TextStyle(
                      color: PvpPalette.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    progress.isCleared(lv)
                        ? '클리어'
                        : progress.isUnlocked(lv)
                        ? '도전 가능'
                        : '잠김',
                    style: TextStyle(
                      color: progress.isCleared(lv)
                          ? PvpPalette.me
                          : PvpPalette.soft,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  progress.bestScoreOf(lv) > 0
                      ? '최고 ${formatPvpScore(progress.bestScoreOf(lv))}점'
                      : '-',
                  key: ValueKey('pvp-horong-records-best-$lv'),
                  style: const TextStyle(
                    color: PvpPalette.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _serverBody() {
    // 호롱이와 대결 점수는 지금 기기(SharedPreferences)에만 저장된다.
    // 서버 랭킹 컬렉션과 보안 규칙이 아직 없어 서버 기록은 불러올 수 없다.
    return Container(
      key: const ValueKey('pvp-horong-records-server'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PvpPalette.panelSoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        '호롱이와 대결 기록은 아직 이 기기에만 저장돼요.\n서버 기록은 준비 중이에요.',
        style: TextStyle(color: PvpPalette.ink, fontSize: 14, height: 1.4),
      ),
    );
  }
}
