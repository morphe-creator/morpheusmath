import 'package:flutter/material.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_rating.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';

/// 급수 표시 배지.
class DuelGradeBadge extends StatelessWidget {
  const DuelGradeBadge({super.key, required this.label, this.fontSize = 11});

  final String label;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DuelTheme.gold.withValues(alpha: 0.8)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          label,
          style: TextStyle(
            color: DuelTheme.gold,
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

String duelElapsedLabel(int ms) {
  final s = (ms / 1000).round();
  final m = s ~/ 60;
  final r = s % 60;
  if (m == 0) return '$r초';
  return r == 0 ? '$m분' : '$m분 $r초';
}

/// 대기실에서 참가자 카드를 누르면 급수·최고 기록·최근 10판 평균을 보여 준다.
Future<void> showDuelMemberProfile(
  BuildContext context,
  DuelMember member, {
  bool isMe = false,
}) {
  final stats = member.stats ?? const DuelStats();
  const label = TextStyle(color: Colors.white54, fontSize: 12.5);
  const value = TextStyle(
    color: DuelTheme.ink,
    fontSize: 15,
    fontWeight: FontWeight.w800,
    height: 1.35,
  );
  Widget row(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: label),
        const SizedBox(height: 3),
        Text(body, style: value),
      ],
    ),
  );
  final best = stats.best;
  final avgAcc = stats.recentAvgAccuracy;
  final avgRank = stats.recentAvgRank;
  final avgCorrect = stats.recentAvgCorrect;
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: DuelTheme.panel,
      title: Row(
        children: [
          Expanded(
            child: Text(
              isMe ? '${member.displayName} (나)' : member.displayName,
              style: const TextStyle(
                color: DuelTheme.gold,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          DuelGradeBadge(label: stats.gradeLabel, fontSize: 14),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            row(
              '급수',
              '${stats.gradeLabel} · ${stats.rating}점'
                  '${stats.peakRating > stats.rating ? '  (최고 ${stats.peakGradeLabel} · ${stats.peakRating}점)' : ''}',
            ),
            row(
              '최고 기록',
              best == null
                  ? '아직 온라인 대결 기록이 없습니다.'
                  : '${best.correct}/${best.total}문제 정답 · '
                        '${best.players}명 중 ${best.rank}등 · '
                        '${duelElapsedLabel(best.elapsedMs)}',
            ),
            row(
              '최근 ${stats.recent.length}판 평균 (최대 10판)',
              stats.recent.isEmpty
                  ? '아직 기록이 없습니다.'
                  : '정답 ${avgCorrect!.toStringAsFixed(1)}개 · '
                        '정답률 ${(avgAcc! * 100).round()}% · '
                        '평균 ${avgRank!.toStringAsFixed(1)}등',
            ),
            Text(
              '온라인 대결 ${stats.played}판',
              style: label,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('닫기'),
        ),
      ],
    ),
  );
}