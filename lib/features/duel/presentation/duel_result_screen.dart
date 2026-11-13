import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/duel/data/duel_repository.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';

class DuelResultScreen extends ConsumerWidget {
  const DuelResultScreen({super.key, required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myUid = ref.watch(cloudSyncServiceProvider).currentUid;
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          toolbarHeight: 48,
          title: const Text('대전 결과'),
          backgroundColor: DuelTheme.bg,
          leading: IconButton(
            tooltip: '대결실로',
            icon: const Icon(Icons.close),
            onPressed: () => context.go(AppRoutes.duel),
          ),
        ),
        body: StreamBuilder<DuelRoom?>(
          stream: ref.watch(duelRepositoryProvider).watchRoom(roomId),
          builder: (context, snap) {
            final room = snap.data;
            if (room == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final live = [...room.inRoom]
              ..sort((a, b) {
                final s = b.correctCount.compareTo(a.correctCount);
                if (s != 0) return s;
                return a.elapsedMs.compareTo(b.elapsedMs);
              });
            final mine = room.members[myUid];
            final winners = room.winnerUids;
            final isDraw = room.resultKind == DuelRecordKind.draw;
            final iWon = winners.contains(myUid);

            final headline = _Headline(
              isDraw: isDraw,
              iWon: iWon,
              total: room.questions.length,
              showRecordNote: mine != null,
            );
            final list = ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: live.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, color: Colors.white12),
              itemBuilder: (context, i) => _MemberRow(
                member: live[i],
                rank: i + 1,
                total: room.questions.length,
                winner: winners.contains(live[i].uid),
                isDraw: isDraw,
                isMe: live[i].uid == myUid,
              ),
            );
            final button = FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: DuelTheme.crimson,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
              ),
              onPressed: () => context.go(AppRoutes.duel),
              child: const Text('대결실로'),
            );
            final pad = quizSpacing(context, 14);

            return Container(
              color: DuelTheme.bg.withValues(alpha: 0.8),
              child: SafeArea(
                top: false,
                child: LayoutBuilder(
                  builder: (context, c) {
                    final wide =
                        c.maxWidth >= 640 || c.maxWidth > c.maxHeight * 1.3;
                    if (wide) {
                      return Padding(
                        padding: EdgeInsets.all(pad),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 2,
                              child: Container(
                                padding: EdgeInsets.all(pad),
                                decoration: DuelTheme.arenaBox(),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: SingleChildScrollView(
                                        child: headline,
                                      ),
                                    ),
                                    SizedBox(height: pad * 0.7),
                                    button,
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: pad),
                            Expanded(
                              flex: 3,
                              child: Container(
                                padding: EdgeInsets.all(pad * 0.6),
                                decoration: DuelTheme.arenaBox(),
                                child: list,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return Padding(
                      padding: EdgeInsets.all(pad),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          headline,
                          SizedBox(height: pad),
                          Expanded(child: list),
                          SizedBox(height: pad * 0.7),
                          Center(child: button),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({
    required this.isDraw,
    required this.iWon,
    required this.total,
    required this.showRecordNote,
  });

  final bool isDraw;
  final bool iWon;
  final int total;
  final bool showRecordNote;

  @override
  Widget build(BuildContext context) {
    final headline = isDraw ? '무승부' : (iWon ? '승리' : '패배');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          headline,
          style: TextStyle(
            color: isDraw
                ? DuelTheme.gold
                : (iWon ? const Color(0xFF66BB6A) : DuelTheme.crimson),
            fontSize: scaledFont(context, 36),
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isDraw
              ? '점수와 속도가 같았습니다.'
              : (iWon ? '점수가 같으면 더 빠른 쪽이 이깁니다.' : '다음엔 더 빠르고 정확하게.'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white70,
            fontSize: scaledFont(context, 13),
          ),
        ),
        if (showRecordNote) ...[
          const SizedBox(height: 10),
          Text(
            '이번 기록은 승·패·무만 남습니다.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: scaledFont(context, 11.5),
            ),
          ),
        ],
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.rank,
    required this.total,
    required this.winner,
    required this.isDraw,
    required this.isMe,
  });

  final DuelMember member;
  final int rank;
  final int total;
  final bool winner;
  final bool isDraw;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final m = member;
    return ListTile(
      dense: true,
      tileColor: isMe ? DuelTheme.gold.withValues(alpha: 0.08) : null,
      leading: SizedBox(
        width: 40,
        height: 56,
        child: m.characterId != null
            ? ProfileComposer.fromIds(
                characterId: m.characterId!,
                backgroundId: m.backgroundId ?? 'campus_sky',
                frameId: m.frameId ?? 'draft_23',
              )
            : CircleAvatar(
                backgroundColor: winner ? DuelTheme.gold : DuelTheme.panel,
                child: Text(duelInitial(m.displayName)),
              ),
      ),
      title: Text(
        '$rank. ${m.displayName}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: DuelTheme.ink,
          fontWeight: FontWeight.w800,
          fontSize: scaledFont(context, 14),
        ),
      ),
      subtitle: Text(
        '맞힌 수 ${m.correctCount}${total > 0 ? '/$total' : ''}  ·  ${(m.elapsedMs / 1000).toStringAsFixed(1)}초',
        style: TextStyle(
          color: Colors.white54,
          fontSize: scaledFont(context, 12),
        ),
      ),
      trailing: Text(
        winner ? (isDraw ? '무' : '승') : '패',
        style: TextStyle(
          color: DuelTheme.gold,
          fontWeight: FontWeight.w900,
          fontSize: scaledFont(context, 16),
        ),
      ),
    );
  }
}
