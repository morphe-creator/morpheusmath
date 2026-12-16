/// 대전 로비(16:9). 왼쪽: 경기 설정(일반전/친선전/호롱이와 대결 · 3분/5분 · 3색/4색 · 내 스펙),
/// 오른쪽: 1:1 방 만들기 / 초대 코드 입장 / 준비 완료 → 3초 카운트다운,
/// 「호롱이와 대결」 Lv.1~10 고르기(순차 해금 · 최초 클리어 보상), 친구 8인 토너먼트.
/// 대기방에서는 초대 코드 말고도 「친구 초대」로 친구 목록에서 바로 부를 수 있다(받는 쪽: [PvpInvitePromptListener]).
library;

import 'dart:async';

import 'package:flutter/material.dart';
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
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_launch.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_tournament_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_widgets.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

/// 블록게임 허브에서 대전 로비 열기.
Future<void> openLoungePvpLobby(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LoungePvpLobbyScreen()));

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
  ConsumerState<LoungePvpLobbyScreen> createState() => _LoungePvpLobbyScreenState();
}

class _LoungePvpLobbyScreenState extends ConsumerState<LoungePvpLobbyScreen> {
  late PvpMatchSettings _settings = widget.initialRoom?.settings ?? widget.initialSettings;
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

  /// 화면 높이에 맞춘 글자·여백 배율(큰 16:9 화면에서 빈 공간 없이 채운다).
  double _u = 1;

  PvpRoomService get _service =>
      widget.service ?? ref.read(pvpOnlineRoomServiceProvider) ?? ref.read(pvpLocalRoomServiceProvider);

  bool get _online => widget.service != null || ref.read(pvpOnlineRoomServiceProvider) != null;

  String get _myName => loungeBlockPlayerFrom(
    ref.read(sharedPreferencesProvider),
    ref.read(profileRepositoryProvider),
    signedInUid: ref.read(loungeBlockSignedInUidProvider),
  ).name;

  PvpPlayerStats _statsFor(PvpMatchMode mode) =>
      PvpPlayerStats.resolve(mode, ref.read(loungeBlockUpgradeControllerProvider));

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
      if (r.status == PvpRoomStatus.playing && r.full && !_inBattle) {
        unawaited(_enterBattle(r));
      }
    });
  }

  Future<void> _create() => _guard(() async {
    final room = await _service.createRoom(
      settings: _settings,
      displayName: _myName,
      statsLabel: _statsFor(_settings.mode).label,
    );
    _watch(room);
  });

  Future<void> _join() => _guard(() async {
    final code = normalizePvpCode(_code.text);
    if (code.isEmpty) throw StateError('초대 코드를 넣어 주세요.');
    final room = await _service.joinByCode(code, displayName: _myName, statsLabel: _statsFor(_settings.mode).label);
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
    if (mounted) setState(() => _room = null);
  });

  Future<void> _enterBattle(PvpRoomState room) async {
    _inBattle = true;
    final controller = createPvpRoomMatch(service: _service, room: room, myStats: _statsFor(room.settings.mode));
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => LoungePvpBattleScreen(controller: controller)));
    if (!mounted) return;
    await _sub?.cancel();
    _resetInvites();
    setState(() {
      _sub = null;
      _room = null;
      _inBattle = false;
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

  void _snack(String message) =>
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(message)));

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
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
          child: Column(
            key: const ValueKey('pvp-invite-sheet'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: Text(
                  '친구 초대 · 누르면 바로 초대를 보내요',
                  style: TextStyle(color: PvpPalette.accent, fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ),
              if (friends.isEmpty)
                const Padding(
                  key: ValueKey('pvp-invite-empty'),
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 18),
                  child: Text(
                    '아직 등록된 친구가 없어요.\n친구 메뉴에서 친구를 먼저 추가하거나, 위의 초대 코드를 알려 주세요.',
                    style: TextStyle(color: PvpPalette.ink, height: 1.5, fontWeight: FontWeight.w600),
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final f in friends) _inviteTile(ctx, f),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    await _guard(() async {
      await invites.sendInvite(roomCode: room.code, fromName: _myName, friend: picked);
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
          style: const TextStyle(color: PvpPalette.ink, fontWeight: FontWeight.w900),
        ),
      ),
      title: Text(f.name, style: const TextStyle(color: PvpPalette.ink, fontWeight: FontWeight.w800)),
      subtitle: Text(f.label, style: const TextStyle(color: PvpPalette.soft)),
      trailing: Text(
        badge,
        key: ValueKey('pvp-invite-badge-${f.uid}'),
        style: TextStyle(color: waiting ? PvpPalette.soft : PvpPalette.accent, fontWeight: FontWeight.w900),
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
  Future<void> _practice() => _guard(() async {
    if (!await _charge(PvpMatchMode.practiceAi)) return;
    if (!mounted) return;
    final level = pvpHorongLevel(_selectedHorong(ref.read(pvpHorongProgressProvider)));
    await startPvpHorongBattle(context, settings: _settings, myName: _myName, level: level);
    // 이겨서 다음 단계가 열렸으면 그 단계를 바로 고른 상태로 돌아온다.
    if (mounted) setState(() => _horongLevel = null);
  });

  void _tournament() {
    final mode = _settings.mode == PvpMatchMode.practiceAi ? PvpMatchMode.friendly : _settings.mode;
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LoungePvpTournamentScreen(
            settings: _settings.copyWith(mode: mode),
            myName: _myName,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(loungeBlockUpgradeControllerProvider);
    return Scaffold(
      backgroundColor: PvpPalette.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final barH = (box.maxHeight * 0.1).clamp(40.0, 56.0);
            final pad = box.maxHeight < 420 ? 6.0 : 10.0;
            _u = ((box.maxHeight - barH) / 470).clamp(0.85, 1.4);
            return Padding(
              padding: EdgeInsets.all(pad),
              child: Column(
                children: [
                  SizedBox(height: barH, child: _topBar(barH)),
                  SizedBox(height: pad),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 5,
                          child: PvpPanel(key: const ValueKey('pvp-lobby-settings'), child: _settingsPanel()),
                        ),
                        SizedBox(width: pad),
                        Expanded(
                          flex: 6,
                          child: PvpPanel(key: const ValueKey('pvp-lobby-room'), child: _roomPanel()),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _topBar(double h) => Row(
    children: [
      IconButton(
        key: const ValueKey('pvp-lobby-back'),
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back_rounded, color: PvpPalette.ink),
      ),
      Icon(Icons.sports_esports_rounded, color: PvpPalette.accent, size: h * 0.55),
      const SizedBox(width: 8),
      Expanded(
        child: PvpFitText(
          '블록게임 대전모드',
          style: TextStyle(color: PvpPalette.ink, fontWeight: FontWeight.w900, fontSize: h * 0.46),
        ),
      ),
      const Flexible(
        child: FittedBox(fit: BoxFit.scaleDown, child: LoungeOrbChip(dense: true)),
      ),
      const SizedBox(width: 4),
      const PvpSoundToggles(),
    ],
  );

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
                      PvpMatchMode.ranked => '내 강화 반영 · ${pvpEntryLabel(m, adminFree: adminFree)}',
                      PvpMatchMode.friendly => '동일 스펙 · ${pvpEntryLabel(m, adminFree: adminFree)}',
                      PvpMatchMode.practiceAi => 'Lv.1~10 도전 · 무료',
                    },
                    selected: s.mode == m,
                    onTap: locked ? null : () => set((c) => c.copyWith(mode: m)),
                  ),
                ),
              ],
            ],
          ),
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
                    onTap: locked ? null : () => set((c) => c.copyWith(timeLimit: t)),
                  ),
                ),
              ],
            ],
          ),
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
                    onTap: locked ? null : () => set((cur) => cur.copyWith(colors: c)),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Container(
            key: const ValueKey('pvp-lobby-stats'),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(color: PvpPalette.panelSoft, borderRadius: BorderRadius.circular(10)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PvpFitText(
                  '내 대전 스펙 · ${stats.label}',
                  style: TextStyle(color: PvpPalette.accent, fontWeight: FontWeight.w900, fontSize: 13 * _u),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    PvpBadge('공격 ×${stats.attackRate.toStringAsFixed(2)}', color: PvpPalette.attack, fontSize: 11 * _u),
                    PvpBadge(
                      '등불 ${(stats.lanternChance * 100).round()}%',
                      color: const Color(0xFFFFE9A8),
                      fontSize: 11 * _u,
                    ),
                    PvpBadge('손패 바꾸기 ${stats.shuffles}회', color: PvpPalette.me, fontSize: 11 * _u),
                    PvpBadge('한 번 투하 최대 ${stats.dropCap}개', color: PvpPalette.rival, fontSize: 11 * _u),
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
                style: TextStyle(color: PvpPalette.soft, fontSize: 12 * _u, height: 1.3),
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
            style: TextStyle(color: PvpPalette.ink, fontWeight: FontWeight.w900, fontSize: 18 * _u),
          ),
        ),
        if (note != null) PvpBadge(note, color: PvpPalette.soft, fontSize: 11 * _u),
      ],
    ),
  );

  Widget _label(String t) => Padding(
    padding: EdgeInsets.only(top: 6 * _u, bottom: 4 * _u),
    child: Text(
      t,
      style: TextStyle(color: PvpPalette.soft, fontWeight: FontWeight.w800, fontSize: 12 * _u),
    ),
  );

  Widget _option({
    required Key key,
    required String title,
    required String sub,
    required bool selected,
    VoidCallback? onTap,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $sub',
      child: InkWell(
        key: key,
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 6 * _u, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? PvpPalette.accent.withValues(alpha: 0.22) : PvpPalette.panelSoft,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? PvpPalette.accent : PvpPalette.line, width: selected ? 2 : 1),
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
                style: TextStyle(color: PvpPalette.soft, fontSize: 10.5 * _u),
              ),
            ],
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
                style: TextStyle(color: PvpPalette.warn, fontWeight: FontWeight.w700),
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
        '방 만들기 · ${_settings.mode.label} ${_settings.timeLimit.label} ${_settings.colors.label}',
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
              style: TextStyle(color: PvpPalette.ink, fontWeight: FontWeight.w900, letterSpacing: 2),
              decoration: InputDecoration(
                isDense: true,
                hintText: '초대 코드',
                hintStyle: TextStyle(color: PvpPalette.soft, letterSpacing: 0),
                filled: true,
                fillColor: PvpPalette.panelSoft,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(width: 6),
          FilledButton(
            key: const ValueKey('pvp-code-join'),
            onPressed: _busy ? null : _join,
            style: FilledButton.styleFrom(backgroundColor: PvpPalette.me, foregroundColor: PvpPalette.bg),
            child: Text('입장', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
      const SizedBox(height: 6),
      TextButton.icon(
        key: const ValueKey('pvp-practice-quick'),
        onPressed: _busy ? null : _practice,
        icon: const Icon(Icons.smart_toy_rounded, size: 18),
        label: PvpFitText(
          '호롱이와 대결 · Lv.${_selectedHorong(ref.watch(pvpHorongProgressProvider))} 바로 시작 (무료)',
          style: TextStyle(fontSize: 12 * _u, fontWeight: FontWeight.w700),
        ),
        style: TextButton.styleFrom(foregroundColor: PvpPalette.soft, alignment: Alignment.centerLeft),
      ),
    ];
  }

  List<Widget> _inRoom(PvpRoomState room) {
    final me = room.player(_service.myUid);
    final ready = me?.ready ?? false;
    return [
      Row(
        children: [
          Text(
            '초대 코드',
            style: TextStyle(color: PvpPalette.soft, fontWeight: FontWeight.w800, fontSize: 12 * _u),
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
          Expanded(child: _slot(room.host, host: true, mine: room.host.uid == _service.myUid)),
          const SizedBox(width: 6),
          PvpFitText(
            'VS',
            style: TextStyle(color: PvpPalette.soft, fontWeight: FontWeight.w900, fontSize: 18 * _u),
          ),
          const SizedBox(width: 6),
          Expanded(child: _slot(room.guest, host: false, mine: room.guest?.uid == _service.myUid)),
        ],
      ),
      const SizedBox(height: 8),
      if (_canInvite(room)) ...[
        OutlinedButton.icon(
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
        const SizedBox(height: 8),
      ],
      PvpFitText(
        !room.full
            ? (_canInvite(room) ? '코드를 알려 주거나 「친구 초대」로 불러 주세요 · 기다리는 중…' : '친구에게 코드를 알려 주세요 · 상대를 기다리는 중…')
            : (room.bothReady ? '곧 시작! 3초 카운트다운' : '둘 다 「준비 완료」를 누르면 3초 뒤 시작해요'),
        key: const ValueKey('pvp-room-status'),
        style: TextStyle(color: PvpPalette.ink, fontWeight: FontWeight.w700, fontSize: 13 * _u),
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
              room.full ? _toggleReady : null,
            ),
          ),
          const SizedBox(width: 6),
          OutlinedButton(
            key: const ValueKey('pvp-room-leave'),
            onPressed: _busy ? null : _leave,
            style: OutlinedButton.styleFrom(
              foregroundColor: PvpPalette.soft,
              side: const BorderSide(color: PvpPalette.line),
              padding: EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text('나가기'),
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
              style: TextStyle(color: PvpPalette.soft, fontSize: 12 * _u, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 6),
          PvpBadge(
            progress.highestClearedLevel == 0 ? '최고 Lv.-' : '최고 Lv.${progress.highestClearedLevel}',
            key: const ValueKey('pvp-horong-best'),
            fontSize: 12 * _u,
          ),
        ],
      ),
      SizedBox(height: 6 * _u),
      Container(key: const ValueKey('pvp-horong-grid'), child: Column(children: [row(1), row(6)])),
      Container(
        key: const ValueKey('pvp-horong-info'),
        padding: EdgeInsets.all(8 * _u),
        decoration: BoxDecoration(color: PvpPalette.panelSoft, borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PvpFitText(
              '${def.title} · ${(def.intervalMs / 1000).toStringAsFixed(def.intervalMs % 1000 == 0 ? 0 : 1)}초에 한 수',
              key: const ValueKey('pvp-horong-title'),
              style: TextStyle(color: PvpPalette.accent, fontWeight: FontWeight.w900, fontSize: 15 * _u),
            ),
            SizedBox(height: 2 * _u),
            Text(
              def.intro,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: PvpPalette.ink, fontSize: 12 * _u, height: 1.3),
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
        '호롱 Lv.$sel 도전 시작 (무료)',
        _horongUnlocked(progress, sel) ? _practice : null,
      ),
    ];
  }

  Widget _horongCell(int level, PvpHorongProgress progress, {required bool selected}) {
    final unlocked = _horongUnlocked(progress, level);
    final cleared = progress.isCleared(level);
    final color = selected ? PvpPalette.accent : (unlocked ? PvpPalette.ink : PvpPalette.soft);
    return Semantics(
      button: true,
      selected: selected,
      enabled: unlocked,
      label: 'Lv.$level ${pvpHorongLevel(level).name}${unlocked ? '' : ', 잠김'}${cleared ? ', 클리어' : ''}',
      child: InkWell(
        key: ValueKey('pvp-horong-lv-$level'),
        onTap: unlocked ? () => setState(() => _horongLevel = level) : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 6 * _u, horizontal: 2),
          decoration: BoxDecoration(
            color: selected ? PvpPalette.accent.withValues(alpha: 0.2) : PvpPalette.panelSoft,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? PvpPalette.accent : PvpPalette.line, width: selected ? 2 : 1),
          ),
          child: Column(
            children: [
              Icon(
                !unlocked
                    ? Icons.lock_rounded
                    : (cleared ? Icons.check_circle_rounded : Icons.smart_toy_rounded),
                size: 16 * _u,
                color: !unlocked ? PvpPalette.soft : (cleared ? PvpPalette.me : color),
              ),
              PvpFitText(
                'Lv.$level',
                alignment: Alignment.center,
                style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13 * _u),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 대전 진행 흐름(서버 동기화 포함) 한눈에.
  Widget _flowCard() {
    const steps = [('방 만들기', '초대 코드 6자리'), ('준비 완료', '둘 다 누르면'), ('3·2·1', '동시에 시작'), ('콤보 끊김', '함정 → 서버 → 상대')];
    return Container(
      key: const ValueKey('pvp-lobby-flow'),
      padding: EdgeInsets.all(8 * _u),
      decoration: BoxDecoration(color: PvpPalette.panelSoft, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PvpFitText(
            '대전 흐름 · 서버 실시간 동기화',
            style: TextStyle(color: PvpPalette.accent, fontWeight: FontWeight.w900, fontSize: 13 * _u),
          ),
          SizedBox(height: 6 * _u),
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) Icon(Icons.chevron_right_rounded, color: PvpPalette.soft, size: 16 * _u),
                Expanded(
                  child: Column(
                    children: [
                      PvpFitText(
                        steps[i].$1,
                        alignment: Alignment.center,
                        style: TextStyle(color: PvpPalette.ink, fontWeight: FontWeight.w900, fontSize: 13 * _u),
                      ),
                      PvpFitText(
                        steps[i].$2,
                        alignment: Alignment.center,
                        style: TextStyle(color: PvpPalette.soft, fontSize: 10.5 * _u),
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
        border: Border.all(color: p?.ready == true ? PvpPalette.me : PvpPalette.line, width: p?.ready == true ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PvpFitText(
            host ? '방장' : '도전자',
            style: TextStyle(color: PvpPalette.soft, fontSize: 11 * _u, fontWeight: FontWeight.w700),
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

  Widget _bigButton(Key key, IconData icon, String label, Future<void> Function()? onTap) => FilledButton.icon(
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
  );
}
