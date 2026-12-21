import 'dart:async';
import 'dart:math' as math;

import 'package:morpheusmath/core/services/network_check.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/star_reward_claim.dart';
import 'package:morpheusmath/core/widgets/star_reward_popup.dart';
import 'package:morpheusmath/core/widgets/star_count_badge.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';

/// 로비·교실의 숨은 별 줍기.
///
/// Drops appear across the school every two hours; an account keeps up to five.
/// Each room shows at most one uncollected slot and claims just that slot.
/// 자리는 그 방의 숨는 곳 여러 개 중 slot으로 하나를 고른다. 같은 시간은 같은 자리.
/// 아직 찾지 못한 개수는 1층 로비 오른쪽 위에만 보여 준다.
///
/// 별은 화면 [Overlay]에 그린다. 별이 아닌 곳의 터치는 그대로 문·버튼으로 간다.
/// 위젯 자체는 크기가 없으니 화면 Stack 어디에 두어도 된다.
class LobbyStarClaim extends ConsumerStatefulWidget {
  const LobbyStarClaim({
    super.key,
    this.includeDailyLogin = false,
    this.roomId = LobbyStarRooms.mainLobby,
    this.remainingCountRight = 12,
    this.showRemainingCountBadge = true,
    this.onRemainingCountChanged,
  });

  final bool includeDailyLogin;

  /// 서버가 활성 별을 특정 방에 배치할 때 사용하는 안정적인 방 ID.
  final String roomId;

  /// 숨은 별 남은 개수 배지의 오른쪽 여백. 지갑 별 카운터와 겹치지 않게 둔다.
  final double remainingCountRight;

  /// false이면 부모가 지갑 별 표시와 같은 행에 남은 별 배지를 직접 배치한다.
  final bool showRemainingCountBadge;

  final ValueChanged<int>? onRemainingCountChanged;

  /// 아직 찾지 못한 개수를 이 화면 오른쪽 위에 그릴지.
  /// 1층 로비만 그린다. 교실에서는 별을 찾는 쪽만 남긴다.
  static bool showsRemainingCount(String roomId) =>
      roomId == LobbyStarRooms.mainLobby;

  @override
  ConsumerState<LobbyStarClaim> createState() => _LobbyStarClaimState();
}

/// slot 번호(서버 시간 번호)로 정해지는 별 자리(0..1 비율). 같은 slot은 늘 같은 자리.
///
/// [pockets] 안에서 하나를 고른 뒤, 그 안쪽에 점을 찍는다. 가장자리에 붙지 않게
/// 주머니 너비·높이의 가운데 쪽으로만 둔다.
@visibleForTesting
Offset lobbyStarFraction(int slot, List<Rect> pockets) {
  final rnd = math.Random(slot * 7919 + 17);
  final zone = pockets[rnd.nextInt(pockets.length)];
  final x = zone.left + zone.width * (0.18 + rnd.nextDouble() * 0.64);
  final y = zone.top + zone.height * (0.18 + rnd.nextDouble() * 0.64);
  return Offset(x, y);
}

/// 서버 함수와 같은 한도. 바꾸면 functions/src/index.ts LOBBY_MAX_STARS도 바꾼다.
class LobbyStarLimits {
  static const maxStars = 5;
  static const maxStarsPerRoom = 1;
}

/// 숨은 별을 배치할 수 있는 화면 ID.
/// 서버의 [LOBBY_ROOMS]와 값이 같아야 한다.
class LobbyStarRooms {
  LobbyStarRooms._();

  static const mainLobby = 'main-lobby';
  static const floor2Lobby = 'floor2-lobby';
  static const floor3Lobby = 'floor3-lobby';
  static const floor4Lobby = 'floor4-lobby';
  static const floor5Lobby = 'floor5-lobby';
  static const dorm = 'dorm';
  static const teachersOffice = 'teachers-office';
  static const classroomMath = 'classroom-math';
  static const classroomEnglish = 'classroom-english';
  static const classroomScience = 'classroom-science';
  static const classroomKorean = 'classroom-korean';
  static const classroomHistory = 'classroom-history';
  static const classroomSocial = 'classroom-social';

  static const all = <String>[
    mainLobby,
    floor2Lobby,
    floor3Lobby,
    floor4Lobby,
    floor5Lobby,
    dorm,
    teachersOffice,
    classroomMath,
    classroomEnglish,
    classroomScience,
    classroomKorean,
    classroomHistory,
    classroomSocial,
  ];
}

/// 화면 비율로 잡은 숨는 곳. 문, 칠판 메뉴, 층 이동 버튼, 오른쪽 위 개수와 겹치지 않게 둔다.
///
/// 좌표는 그림이 아니라 화면 기준이다. 가로로 긴 폰과 4:3에 가까운 화면을 같이 피하려고
/// 문·칠판이 차지하는 쪽은 비워 두었다.
class LobbyStarPockets {
  LobbyStarPockets._();

  static const mainLobby = <Rect>[
    // 왼쪽 벽. 액자 아래, 하단 칩 위.
    Rect.fromLTRB(0.03, 0.48, 0.12, 0.74),
    Rect.fromLTRB(0.30, 0.81, 0.48, 0.92),
    Rect.fromLTRB(0.50, 0.81, 0.66, 0.92),
    Rect.fromLTRB(0.68, 0.81, 0.82, 0.92),
  ];

  static const floorLobby = <Rect>[
    Rect.fromLTRB(0.03, 0.34, 0.12, 0.70),
    Rect.fromLTRB(0.22, 0.84, 0.46, 0.93),
    Rect.fromLTRB(0.48, 0.84, 0.72, 0.93),
  ];

  static const dorm = <Rect>[
    Rect.fromLTRB(0.04, 0.28, 0.24, 0.62),
    Rect.fromLTRB(0.78, 0.28, 0.94, 0.62),
    Rect.fromLTRB(0.28, 0.82, 0.52, 0.92),
    Rect.fromLTRB(0.54, 0.82, 0.78, 0.92),
  ];

  static const teachersOffice = <Rect>[
    Rect.fromLTRB(0.20, 0.16, 0.46, 0.40),
    Rect.fromLTRB(0.52, 0.16, 0.86, 0.40),
    Rect.fromLTRB(0.03, 0.46, 0.14, 0.72),
    Rect.fromLTRB(0.86, 0.46, 0.95, 0.70),
  ];

  static const classroomMath = <Rect>[
    Rect.fromLTRB(0.03, 0.22, 0.22, 0.56),
    Rect.fromLTRB(0.40, 0.56, 0.70, 0.66),
    Rect.fromLTRB(0.08, 0.68, 0.34, 0.88),
    Rect.fromLTRB(0.40, 0.68, 0.66, 0.88),
    Rect.fromLTRB(0.68, 0.66, 0.90, 0.82),
  ];

  static const classroomEnglish = <Rect>[
    Rect.fromLTRB(0.04, 0.22, 0.28, 0.56),
    Rect.fromLTRB(0.88, 0.24, 0.96, 0.52),
    Rect.fromLTRB(0.08, 0.66, 0.36, 0.88),
    Rect.fromLTRB(0.42, 0.66, 0.70, 0.88),
    Rect.fromLTRB(0.72, 0.66, 0.90, 0.82),
  ];

  static const classroomScience = <Rect>[
    Rect.fromLTRB(0.03, 0.22, 0.22, 0.52),
    Rect.fromLTRB(0.36, 0.56, 0.64, 0.66),
    Rect.fromLTRB(0.08, 0.68, 0.36, 0.88),
    Rect.fromLTRB(0.40, 0.68, 0.66, 0.88),
    Rect.fromLTRB(0.68, 0.66, 0.90, 0.82),
  ];

  static const classroomKorean = <Rect>[
    Rect.fromLTRB(0.03, 0.24, 0.16, 0.52),
    Rect.fromLTRB(0.76, 0.22, 0.93, 0.56),
    Rect.fromLTRB(0.08, 0.68, 0.34, 0.88),
    Rect.fromLTRB(0.38, 0.68, 0.62, 0.88),
    Rect.fromLTRB(0.66, 0.66, 0.90, 0.84),
  ];

  static const classroomHistory = <Rect>[
    Rect.fromLTRB(0.03, 0.22, 0.20, 0.54),
    Rect.fromLTRB(0.74, 0.22, 0.93, 0.56),
    Rect.fromLTRB(0.10, 0.66, 0.38, 0.88),
    Rect.fromLTRB(0.44, 0.66, 0.72, 0.88),
    Rect.fromLTRB(0.74, 0.64, 0.90, 0.82),
  ];

  static List<Rect> forRoom(String roomId) {
    return switch (roomId) {
      LobbyStarRooms.mainLobby => mainLobby,
      LobbyStarRooms.floor2Lobby ||
      LobbyStarRooms.floor3Lobby ||
      LobbyStarRooms.floor4Lobby ||
      LobbyStarRooms.floor5Lobby => floorLobby,
      LobbyStarRooms.dorm => dorm,
      LobbyStarRooms.teachersOffice => teachersOffice,
      LobbyStarRooms.classroomMath => classroomMath,
      LobbyStarRooms.classroomEnglish => classroomEnglish,
      LobbyStarRooms.classroomScience => classroomScience,
      LobbyStarRooms.classroomKorean => classroomKorean,
      LobbyStarRooms.classroomHistory => classroomHistory,
      LobbyStarRooms.classroomSocial => classroomHistory,
      _ => mainLobby,
    };
  }
}

class _LobbyStarClaimState extends ConsumerState<LobbyStarClaim> {
  static final Set<String> _inFlight = {};

  List<int> _slots = const [];
  final Set<int> _collecting = {};
  OverlayEntry? _entry;
  Timer? _cycleTimer;
  bool _routeCurrent = true;
  bool _loading = false;
  int _hiddenStarCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    if (current != _routeCurrent) {
      _routeCurrent = current;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _entry?.markNeedsBuild(),
      );
      if (current) _refreshStatus();
    }
  }

  @override
  void dispose() {
    _cycleTimer?.cancel();
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  bool get _online =>
      FirebaseBootstrap.isReady && FirebaseAuth.instance.currentUser != null;

  Future<void> _start() async {
    if (!mounted || !_online) return;
    if (!await NetworkCheck.isOnline()) {
      // 별 사용은 기기에서 계속된다. 받는 보상만 연결 후로 미룬다(하루 한 번 안내).
      if (mounted && widget.includeDailyLogin) await _noticeOfflineDailyOnce();
      return;
    }
    try {
      final ready = await ref
          .read(cloudSyncServiceProvider)
          .flushPendingStarSpends();
      if (!ready || !mounted) return;
      if (widget.includeDailyLogin) {
        await _dailyLogin();
      }
      if (!mounted) return;
      await _refreshStatus();
    } catch (e, st) {
      debugPrint('LobbyStarClaim: $e\n$st');
    }
  }

  void _scheduleNextCycle() {
    _cycleTimer?.cancel();
    // 서버의 Date.now() epoch 기준 2시간 경계와 맞춘다. 로컬 시간의 짝수
    // 시각을 사용하면 한국처럼 UTC 오프셋이 있는 지역에서 서버와 한 시간
    // 어긋날 수 있다.
    const cycleMs = 2 * 60 * 60 * 1000;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final nextMs = ((nowMs ~/ cycleMs) + 1) * cycleMs + 5 * 1000;
    _cycleTimer = Timer(Duration(milliseconds: nextMs - nowMs), _refreshStatus);
  }

  Future<void> _refreshStatus() async {
    if (!mounted || !_online || _loading) return;
    _loading = true;
    try {
      final grant = await StarRewardClaim().claim(
        'lobby-status',
        roomId: widget.roomId,
      );
      await _applyBalances(grant);
      if (!mounted) return;
      _setStarState(grant);
      _syncEntry();
    } catch (e, st) {
      debugPrint('LobbyStarClaim status: $e\n$st');
    } finally {
      _loading = false;
      if (mounted) _scheduleNextCycle();
    }
  }

  Future<void> _applyBalances(StarRewardGrant grant) async {
    final repo = ref.read(gamificationRepositoryProvider);
    // 보내지 않은 사용·지급이 있으면 서버 값으로 덮지 않는다. 먼저 보내면
    // 동기화가 서버 잔액(이번 보상 포함)으로 맞춘다.
    final applied = await repo.applyServerBalances(
      red: grant.redKnown ? grant.redStars : null,
      blue: grant.blueKnown ? grant.blueStars : null,
      yellow: grant.yellowKnown ? grant.yellowStars : null,
    );
    if (!applied) {
      await ref.read(cloudSyncServiceProvider).flushPendingStarSpends();
    }
    if (grant.granted && !grant.knownFor(grant.kind) && grant.amount > 0) {
      // 서버 잔액이 아직 없을 때만 기기 장부에 더한다(서버가 지급을 기록한 뒤).
      await repo.addStars(
        grant.kind,
        grant.amount,
        category: StarLedgerCategory.gift,
        labelKo: '별 보상',
      );
    }
    ref.invalidate(gamificationRepositoryProvider);
    // 서버와 이미 통신한 김에 대기 중인 진도 요약도 함께 올린다(변경이 있을 때만, 쓰기 1회).
    await ref
        .read(cloudSyncServiceProvider)
        .flushSummaryIfDirty(reason: 'star-claim');
  }

  void _setStarState(StarRewardGrant grant) {
    // 새 서버는 방마다 최대 하나를 반환한다. 구버전 서버가 잠시 여러 slot을
    // 반환해도 클라이언트에서 여러 별이 한 화면에 겹치지 않게 한 번 더 제한한다.
    _slots = grant.slots.take(LobbyStarLimits.maxStarsPerRoom).toList();
    _hiddenStarCount = grant.hiddenStarCount
        .clamp(0, LobbyStarLimits.maxStars)
        .toInt();
    _notifyRemainingCount();
  }

  void _notifyRemainingCount() {
    widget.onRemainingCountChanged?.call(_remainingHiddenStars);
  }

  Future<void> _noticeOfflineDailyOnce() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    if (prefs.getString(_offlineNoticeKey) == today || !mounted) return;
    await prefs.setString(_offlineNoticeKey, today);
    if (!mounted) return;
    await NetworkCheck.showOfflineDialog(
      context,
      message:
          '오늘의 로그인 별은 인터넷에 연결하면 받을 수 있어요.\n'
          '공부는 지금 그대로 계속할 수 있어요!',
    );
  }

  static const _offlineNoticeKey = 'lobby_offline_notice_day_v1';

  Future<void> _dailyLogin() async {
    const claim = 'daily-login';
    if (!_inFlight.add(claim)) return;
    try {
      final grant = await StarRewardClaim().claim(claim);
      await _applyBalances(grant);
      if (!mounted || !grant.granted || grant.amount <= 0) return;
      await StarRewardPopup.show(
        context,
        kind: grant.kind,
        amount: grant.amount,
        subtitle: '오늘의 로그인 보상입니다',
      );
    } catch (e, st) {
      debugPrint('LobbyStarClaim $claim: $e\n$st');
    } finally {
      _inFlight.remove(claim);
    }
  }

  bool get _showRemainingCount =>
      widget.showRemainingCountBadge &&
      LobbyStarClaim.showsRemainingCount(widget.roomId) &&
      _remainingHiddenStars > 0;

  void _syncEntry() {
    if (!mounted) return;
    final visible = {..._slots, ..._collecting};
    if (visible.isEmpty && !_showRemainingCount) {
      _entry?.remove();
      _entry = null;
      return;
    }
    if (_entry == null) {
      final overlay = Overlay.maybeOf(context);
      if (overlay == null) return;
      _entry = OverlayEntry(builder: _buildLayer);
      overlay.insert(_entry!);
    } else {
      _entry!.markNeedsBuild();
    }
  }

  int get _remainingHiddenStars {
    return (_hiddenStarCount - _slots.where(_collecting.contains).length)
        .clamp(0, _hiddenStarCount)
        .toInt();
  }

  Widget _buildLayer(BuildContext overlayContext) {
    if (!_routeCurrent) return const SizedBox.shrink();
    final visible = {..._slots, ..._collecting}.toList()..sort();
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final starSize = (size.shortestSide * 0.085).clamp(36.0, 72.0);
        final target = Offset(size.width - starSize, starSize * 0.8);
        final pockets = LobbyStarPockets.forRoom(widget.roomId);
        return Stack(
          children: [
            if (_showRemainingCount)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 8,
                right: widget.remainingCountRight,
                child: IgnorePointer(
                  child: Semantics(
                    label: '숨겨진 하늘 별 $_remainingHiddenStars개',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xCC10233B),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0x6638BDF8),
                          width: 1,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x55000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: _hiddenStarBadge(),
                      ),
                    ),
                  ),
                ),
              ),
            for (final slot in visible)
              Builder(
                builder: (_) {
                  final f = lobbyStarFraction(slot, pockets);
                  final center = Offset(f.dx * size.width, f.dy * size.height);
                  return Positioned(
                    left: center.dx - starSize,
                    top: center.dy - starSize,
                    width: starSize * 2,
                    height: starSize * 2,
                    child: _DroppedStar(
                      key: ValueKey('lobby-star-$slot'),
                      slot: slot,
                      starSize: starSize,
                      flyDelta: target - center,
                      onCollect: () => _pick(slot),
                      onCollected: (kind) => _afterCollected(slot, kind),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _hiddenStarBadge() => StarCountBadge(
    count: _remainingHiddenStars,
    compact: true,
    kind: StarKind.blue,
  );

  /// 서버에 slot 하나를 줍겠다고 요청한다. 실패하면 null (별은 제자리로 돌아간다).
  Future<StarKind?> _pick(int slot) async {
    if (!_online || !_collecting.add(slot)) return null;
    _notifyRemainingCount();
    try {
      final grant = await StarRewardClaim().claim(
        'lobby-pick',
        slot: slot,
        roomId: widget.roomId,
      );
      await _applyBalances(grant);
      if (grant.granted && grant.amount > 0) {
        _setStarState(grant);
        return grant.kind;
      }
      // 이미 주웠거나 서버에 없는 별: 조용히 지우고 서버 목록으로 맞춘다.
      _collecting.remove(slot);
      _setStarState(grant);
      _syncEntry();
      return null;
    } catch (e, st) {
      debugPrint('LobbyStarClaim pick $slot: $e\n$st');
      _collecting.remove(slot);
      _notifyRemainingCount();
      _syncEntry();
      if (mounted) {
        if (!await NetworkCheck.isOnline()) {
          if (mounted) await NetworkCheck.showOfflineDialog(context);
        } else if (mounted) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            const SnackBar(
              content: Text('별을 줍지 못했어요. 연결을 확인하고 다시 눌러 주세요.'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
      return null;
    }
  }

  Future<void> _afterCollected(int slot, StarKind kind) async {
    _collecting.remove(slot);
    _slots = _slots.where((s) => s != slot).toList();
    _notifyRemainingCount();
    _syncEntry();
    // 서버가 수집을 확인한 뒤에만 재생해, 실패한 터치가 보상처럼 들리지 않게 한다.
    unawaited(ref.read(quizSoundServiceProvider).playStarTap());
    if (!mounted) return;
    if (kind == StarKind.yellow) {
      await StarRewardPopup.show(
        context,
        kind: kind,
        amount: 1,
        subtitle: '숨은 노랑 별을 주웠습니다',
      );
    } else {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('하늘 별 +1'),
          duration: Duration(milliseconds: 1200),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// 1층 로비에서 지갑 별 표시 바로 아래에 오른쪽 맞춤으로 놓는 숨은 하늘 별 개수.
class LobbyRemainingStarBadge extends StatelessWidget {
  const LobbyRemainingStarBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: const ValueKey('lobby-remaining-star-badge'),
      label: '숨겨진 하늘 별 $count개',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xCC10233B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x6638BDF8), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: StarCountBadge(
            count: count,
            compact: true,
            kind: StarKind.blue,
          ),
        ),
      ),
    );
  }
}

class _DroppedStar extends StatefulWidget {
  const _DroppedStar({
    super.key,
    required this.slot,
    required this.starSize,
    required this.flyDelta,
    required this.onCollect,
    required this.onCollected,
  });

  final int slot;
  final double starSize;
  final Offset flyDelta;
  final Future<StarKind?> Function() onCollect;
  final void Function(StarKind kind) onCollected;

  @override
  State<_DroppedStar> createState() => _DroppedStarState();
}

class _DroppedStarState extends State<_DroppedStar>
    with TickerProviderStateMixin {
  late final AnimationController _idle;
  late final AnimationController _drop;
  late final AnimationController _collect;
  bool _busy = false;
  StarKind? _kind;

  @override
  void initState() {
    super.initState();
    _idle = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1400 + (widget.slot % 5) * 130),
    )..repeat(reverse: true);
    _drop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _collect = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
  }

  @override
  void dispose() {
    _idle.dispose();
    _drop.dispose();
    _collect.dispose();
    super.dispose();
  }

  Future<void> _tap() async {
    if (_busy) return;
    _busy = true;
    // 먼저 톡 튀어 오르고(0~0.3) 서버 답을 기다린다.
    final pop = _collect.animateTo(0.3, curve: Curves.easeOutBack);
    final kind = await widget.onCollect();
    await pop;
    if (!mounted) return;
    if (kind == null) {
      await _collect.animateBack(
        0,
        duration: const Duration(milliseconds: 300),
      );
      _busy = false;
      return;
    }
    setState(() => _kind = kind);
    await _collect.animateTo(1, curve: Curves.easeInCubic);
    if (!mounted) return;
    widget.onCollected(kind);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.starSize;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_idle, _drop, _collect]),
        builder: (context, _) {
          final drop = Curves.bounceOut.transform(_drop.value);
          final c = _collect.value;
          final pop = c <= 0.3 ? c / 0.3 : 1.0;
          final fly = c <= 0.3 ? 0.0 : Curves.easeIn.transform((c - 0.3) / 0.7);
          final twinkle = _busy ? 1.0 : 0.92 + 0.16 * _idle.value;
          final scale = twinkle * (1 + 0.5 * pop) * (1 - 0.7 * fly);
          final dy = -s * 1.2 * (1 - drop);
          final offset = Offset(0, dy) + widget.flyDelta * fly;
          final color = _kind == StarKind.yellow
              ? const Color(0xFFFFD54F)
              : const Color(0xFF8FD3FF);
          return Transform.translate(
            offset: offset,
            child: Opacity(
              opacity:
                  (1 - fly * 0.8).clamp(0.0, 1.0) * _drop.value.clamp(0.0, 1.0),
              child: CustomPaint(
                painter: _StarPainter(
                  color: color,
                  glow: 0.35 + 0.4 * _idle.value,
                  burst: c <= 0
                      ? 0
                      : (c <= 0.6 ? c / 0.6 : 1 - (c - 0.6) / 0.4),
                  scale: scale,
                  spin: c * math.pi,
                ),
                child: SizedBox(width: s * 2, height: s * 2),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter({
    required this.color,
    required this.glow,
    required this.burst,
    required this.scale,
    required this.spin,
  });

  final Color color;
  final double glow;
  final double burst;
  final double scale;
  final double spin;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide * 0.22 * scale;
    canvas.drawCircle(
      center,
      r * 1.6,
      Paint()
        ..color = color.withValues(alpha: glow * 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    if (burst > 0) {
      final ray = Paint()
        ..color = Colors.white.withValues(alpha: burst.clamp(0.0, 1.0))
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 10; i++) {
        final a = i * math.pi / 5 + spin * 0.3;
        final dir = Offset(math.cos(a), math.sin(a));
        final inner = r * (1.1 + burst * 0.6);
        final outer = r * (1.4 + burst * 1.6);
        canvas.drawLine(center + dir * inner, center + dir * outer, ray);
      }
    }
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5 + spin;
      final rr = i.isEven ? r : r * 0.45;
      final p = center + Offset(math.cos(a), math.sin(a)) * rr;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.color != color ||
      old.glow != glow ||
      old.burst != burst ||
      old.scale != scale ||
      old.spin != spin;
}
