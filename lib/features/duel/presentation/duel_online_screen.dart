import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/duel/data/duel_online_bands.dart';
import 'package:morpheusmath/features/duel/data/duel_repository.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/duel/domain/duel_rating.dart';
import 'package:morpheusmath/features/duel/presentation/duel_member_profile.dart';
import 'package:morpheusmath/features/duel/presentation/duel_page.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

class DuelOnlineScreen extends StatelessWidget {
  const DuelOnlineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DuelPage(
      title: '온라인 매칭',
      onBack: () => context.go(AppRoutes.duel),
      leading: IconButton(
        tooltip: '대결실로',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.go(AppRoutes.duel),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '채널에 들어가 대기 중인 방을 고릅니다.',
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: 14),
          for (final band in DuelOnlineBand.values) ...[
            _ChannelCard(band: band),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// 채널 방 목록. 화면은 방 목록(2줄 × 가로 스크롤)에 집중하고,
/// 범위·설정은 방 만들기 화면에서 고른다.
class DuelOnlineChannelScreen extends ConsumerStatefulWidget {
  const DuelOnlineChannelScreen({super.key, required this.band});

  final DuelOnlineBand band;

  @override
  ConsumerState<DuelOnlineChannelScreen> createState() =>
      _DuelOnlineChannelScreenState();
}

class _DuelOnlineChannelScreenState
    extends ConsumerState<DuelOnlineChannelScreen> {
  late final Stream<List<DuelRoom>> _rooms;
  List<DuelRoom> _latest = const [];
  bool _quickBusy = false;
  DuelStats? _myStats;

  DuelOnlineBand get band => widget.band;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(duelRepositoryProvider);
    _rooms = repo.watchOnlineRooms(band);
    repo.loadMyStats().then((s) {
      if (mounted) setState(() => _myStats = s);
    });
  }

  Future<void> _quickJoin() async {
    if (_quickBusy) return;
    final repo = ref.read(duelRepositoryProvider);
    final uid = repo.myUid;
    if (uid == null) return;
    setState(() => _quickBusy = true);
    final stats = _myStats ?? await repo.loadMyStats();
    final room = DuelRepository.pickQuickJoin(
      _latest,
      uid: uid,
      myRating: stats.rating,
    );
    if (!mounted) return;
    if (room == null) {
      setState(() => _quickBusy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('지금 들어갈 수 있는 방이 없습니다. 방을 만들어 보세요.')),
      );
      return;
    }
    final profile = ref.read(profileRepositoryProvider);
    final message = await repo.joinOnlineRoom(
      roomId: room.id,
      characterId: profile.effectiveCharacterId,
      backgroundId: profile.effectiveBackgroundId,
      frameId: profile.effectiveFrameId,
    );
    if (!mounted) return;
    setState(() => _quickBusy = false);
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }
    context.go(AppRoutes.duelLobbyOf(room.id));
  }

  @override
  Widget build(BuildContext context) {
    final available = ref.watch(duelRepositoryProvider).isAvailable;
    final stats = _myStats;
    return DuelPage(
      title: '${band.labelKo} 대기 방',
      onBack: () => context.go(AppRoutes.duelOnline),
      leading: IconButton(
        tooltip: '채널 목록',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.go(AppRoutes.duelOnline),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Text(
                  '대기 중인 방',
                  style: TextStyle(
                    color: DuelTheme.gold,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(width: 10),
                if (stats != null)
                  DuelGradeBadge(
                    label: '내 급수 ${stats.gradeLabel} · ${stats.rating}점',
                    fontSize: 12,
                  ),
                const Spacer(),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DuelTheme.gold,
                    side: const BorderSide(color: DuelTheme.gold),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onPressed: available && !_quickBusy ? _quickJoin : null,
                  icon: _quickBusy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.flash_on_rounded),
                  label: const Text(
                    '빠른 입장',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: DuelTheme.crimson,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onPressed: available
                      ? () => context.go(AppRoutes.duelOnlineCreateOf(band.name))
                      : null,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    '방 만들기',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              '빠른 입장은 내 급수와 가장 가까운 방에 바로 들어갑니다.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: available
                  ? _roomGrid()
                  : const Center(
                      child: Text(
                        'Google 로그인 후 대기 방을 보고 만들 수 있습니다.',
                        style: TextStyle(color: Colors.white54),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roomGrid() {
    return StreamBuilder<List<DuelRoom>>(
      stream: _rooms,
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(
            child: Text(
              '대기 방 목록을 불러오지 못했습니다. 서버 규칙이 아직 반영되지 않았을 수 있습니다.',
              style: TextStyle(color: Colors.white54, height: 1.4),
            ),
          );
        }
        if (!snap.hasData) {
          return const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: DuelTheme.gold,
              ),
            ),
          );
        }
        final rooms = snap.data!;
        _latest = rooms;
        if (rooms.isEmpty) {
          return const Center(
            child: Text(
              '대기 중인 방이 없습니다. 방을 만들어 보세요.',
              style: TextStyle(color: Colors.white54),
            ),
          );
        }
        return LayoutBuilder(
          builder: (context, c) {
            final tileW = (c.maxWidth / 3.2).clamp(220.0, 340.0);
            return GridView.builder(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: tileW,
              ),
              itemCount: rooms.length,
              itemBuilder: (context, i) => _OnlineRoomTile(
                key: ValueKey(rooms[i].id),
                room: rooms[i],
              ),
            );
          },
        );
      },
    );
  }
}
class _ChannelCard extends StatelessWidget {
  const _ChannelCard({required this.band});

  final DuelOnlineBand band;

  @override
  Widget build(BuildContext context) {
    final count = DuelOnlineBands.stageIds(band).length;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go(AppRoutes.duelOnlineBandOf(band.name)),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: DuelTheme.arenaBox(),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      band.labelKo,
                      style: const TextStyle(
                        color: DuelTheme.gold,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_range(band)} · $count개 단원',
                      style: const TextStyle(color: DuelTheme.ink, height: 1.35),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: DuelTheme.gold),
            ],
          ),
        ),
      ),
    );
  }
}

String duelBandRangeLabel(DuelOnlineBand band) => _range(band);

String _range(DuelOnlineBand band) => switch (band) {
  DuelOnlineBand.foundation => '한 자리·두 자리 덧셈과 뺄셈, 2단부터 9단',
  DuelOnlineBand.standard => '세 자리와 소수 계산, 나눗셈, 여러 자리 곱셈',
  DuelOnlineBand.advanced => '분수의 약분·통분, 소수의 곱셈·나눗셈',
};
class _OnlineRoomTile extends ConsumerStatefulWidget {
  const _OnlineRoomTile({super.key, required this.room});

  final DuelRoom room;

  @override
  ConsumerState<_OnlineRoomTile> createState() => _OnlineRoomTileState();
}

class _OnlineRoomTileState extends ConsumerState<_OnlineRoomTile> {
  bool _busy = false;

  bool _alreadyInside(String? uid) {
    if (uid == null) return false;
    return widget.room.members[uid]?.isInRoom ?? false;
  }

  Future<void> _enter() async {
    if (_busy) return;
    final repo = ref.read(duelRepositoryProvider);
    final uid = repo.myUid;
    if (_alreadyInside(uid)) {
      context.go(AppRoutes.duelLobbyOf(widget.room.id));
      return;
    }
    setState(() => _busy = true);
    final profile = ref.read(profileRepositoryProvider);
    final message = await repo.joinOnlineRoom(
      roomId: widget.room.id,
      characterId: profile.effectiveCharacterId,
      backgroundId: profile.effectiveBackgroundId,
      frameId: profile.effectiveFrameId,
    );
    if (!mounted) return;
    if (message != null) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }
    context.go(AppRoutes.duelLobbyOf(widget.room.id));
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final mine = _alreadyInside(ref.watch(duelRepositoryProvider).myUid);
    final hostMember = room.members[room.hostUid];
    final host = hostMember?.displayName ?? '방장';
    final title = room.listTitle ?? room.band?.labelKo ?? '온라인 방';
    final live = room.inRoom;
    final avg = live.isEmpty
        ? DuelRating.initial
        : (live.map((m) => m.rating).reduce((a, b) => a + b) / live.length)
              .round();
    return Ink(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: DuelTheme.arenaBox(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: DuelTheme.gold,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    DuelGradeBadge(
                      label: hostMember?.gradeLabel ??
                          DuelRating.gradeLabel(DuelRating.initial),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '$host · ${live.length}/${room.maxPlayers}명',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: DuelTheme.ink,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '평균 ${DuelRating.gradeLabel(avg)} · 마감 ${DuelSettleLimit.label(room.settleSeconds)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                if (mine) ...[
                  const SizedBox(height: 4),
                  const Text(
                    '내 방',
                    style: TextStyle(
                      color: DuelTheme.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: DuelTheme.crimson,
              foregroundColor: Colors.white,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: _busy ? null : _enter,
            child: _busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    mine ? '들어가기' : '입장',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
          ),
        ],
      ),
    );
  }
}
