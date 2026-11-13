import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/intro/data/player_stats_provider.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/learner_grade_prompt.dart';

Future<void> showPlayerInfoPopup(
  BuildContext context, {
  required AsyncValue<PlayerStats> stats,
  VoidCallback? onCustomize,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) {
      final size = MediaQuery.sizeOf(ctx);
      final width = math.min(
        size.width - 24,
        size.shortestSide >= 600 ? 820.0 : 640.0,
      );
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: width,
            maxHeight: size.height * 0.9,
          ),
          child: SizedBox(
            key: const ValueKey('player-info-card'),
            width: width,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF3D2A16),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD4A574), width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x88000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 10, 14),
                child: stats.when(
                  data: (value) => _PlayerInfoBody(
                    stats: value,
                    onCustomize: onCustomize,
                    onClose: () => Navigator.of(ctx).pop(),
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  error: (error, stackTrace) => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      '기록을 불러올 수 없어요',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFF6EED4)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _PlayerInfoBody extends StatelessWidget {
  const _PlayerInfoBody({
    required this.stats,
    required this.onClose,
    this.onCustomize,
  });

  final PlayerStats stats;
  final VoidCallback onClose;
  final VoidCallback? onCustomize;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide = constraints.maxWidth >= 520;
        final recent = _RecentLearningView(records: stats.recent);
        final achievement = _CumulativeAchievement(stats: stats);
        final body = sideBySide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: recent),
                  const SizedBox(width: 18),
                  Expanded(child: achievement),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [recent, const SizedBox(height: 12), achievement],
              );
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InfoHeader(onClose: onClose, onCustomize: onCustomize),
              const SizedBox(height: 10),
              body,
            ],
          ),
        );
      },
    );
  }
}

class _InfoHeader extends StatelessWidget {
  const _InfoHeader({required this.onClose, this.onCustomize});

  final VoidCallback onClose;
  final VoidCallback? onCustomize;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const _LiveProfileMark(),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '내 학습 기록',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.chalkTitle(
              context,
            ).copyWith(fontSize: scaled(context, 18)),
          ),
        ),
        IconButton(
          tooltip: '학년 설정',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LearnerGradeSettingsScreen(),
              ),
            );
          },
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.school_outlined, color: Color(0xFFFFD76A)),
        ),
        if (onCustomize != null) ...[
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: onCustomize,
            icon: const Icon(Icons.face_retouching_natural, size: 16),
            label: const Text('캐릭터·액자 바꾸기'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFFFD76A),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
        IconButton(
          tooltip: '닫기',
          onPressed: onClose,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.close, color: Color(0xFFF6EED4)),
        ),
      ],
    );
  }
}

class _LiveProfileMark extends ConsumerWidget {
  const _LiveProfileMark();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(profileRepositoryProvider);
    return SizedBox(
      width: 48,
      child: ProfileComposer.fromIds(
        key: ValueKey(
          '${repo.effectiveCharacterId}|${repo.effectiveBackgroundId}|${repo.effectiveFrameId}',
        ),
        characterId: repo.effectiveCharacterId,
        backgroundId: repo.effectiveBackgroundId,
        frameId: repo.effectiveFrameId,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

class _RecentLearningView extends StatelessWidget {
  const _RecentLearningView({required this.records});

  final List<RecentPlayRecord> records;

  @override
  Widget build(BuildContext context) {
    final titleStyle = AppTypography.statValue(
      context,
    ).copyWith(fontSize: scaled(context, 14), color: Colors.amberAccent);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('최근 학습', style: titleStyle),
        const SizedBox(height: 6),
        if (records.isEmpty)
          Text(
            '아직 학습 기록이 없어요. 첫 문제를 시작해 보세요!',
            style: AppTypography.chalkLabel(context).copyWith(
              fontSize: scaled(context, 13),
              color: Colors.white.withValues(alpha: 0.78),
            ),
          )
        else
          for (final record in records)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      record.subject,
                      style: TextStyle(
                        fontSize: scaled(context, 11),
                        color: Colors.white70,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      record.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.chalkLabel(
                        context,
                      ).copyWith(fontSize: scaled(context, 13)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${record.score}점',
                    style: TextStyle(
                      fontSize: scaled(context, 12),
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _recentTimeLabel(record.playedAt),
                    style: TextStyle(
                      fontSize: scaled(context, 11),
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

String _recentTimeLabel(DateTime value) {
  final now = DateTime.now();
  final local = value.toLocal();
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(local.year, local.month, local.day)).inDays;
  if (days <= 0) return '오늘';
  if (days == 1) return '어제';
  if (days < 7) return '$days일 전';
  return '${local.month}/${local.day}';
}

class _CumulativeAchievement extends StatefulWidget {
  const _CumulativeAchievement({required this.stats});

  final PlayerStats stats;

  @override
  State<_CumulativeAchievement> createState() =>
      _CumulativeAchievementState();
}

class _CumulativeAchievementState extends State<_CumulativeAchievement> {
  int _selectedSubjectIndex = 0;

  List<_SubjectAchievement> get _subjects => [
    _SubjectAchievement(label: '수학', stats: widget.stats.math),
    _SubjectAchievement(label: '영단어', stats: widget.stats.word),
  ];

  void _moveSubject(int direction) {
    final next = (_selectedSubjectIndex + direction) % _subjects.length;
    setState(() {
      _selectedSubjectIndex = next < 0 ? _subjects.length - 1 : next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final subject = _subjects[_selectedSubjectIndex];
    final recent = widget.stats.recent
        .where((record) => record.subject == subject.label)
        .toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '과목별 성취',
          style: AppTypography.statValue(
            context,
          ).copyWith(fontSize: scaled(context, 14), color: Colors.amberAccent),
        ),
        const SizedBox(height: 6),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0x3320100A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x66D4A574)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 5, 8, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      key: const ValueKey('previous-subject'),
                      onPressed: () => _moveSubject(-1),
                      tooltip: '이전 과목',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_left,
                          color: Color(0xFFF6EED4)),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            key: const ValueKey('selected-subject-label'),
                            subject.label,
                            textAlign: TextAlign.center,
                            style: AppTypography.statValue(context).copyWith(
                              fontSize: scaled(context, 16),
                              color: const Color(0xFFFFD76A),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '단원별 S·A 성취',
                            style: TextStyle(
                              fontSize: scaled(context, 10),
                              color: Colors.white.withValues(alpha: 0.62),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('next-subject'),
                      onPressed: () => _moveSubject(1),
                      tooltip: '다음 과목',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_right,
                          color: Color(0xFFF6EED4)),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                _SubjectSummary(stats: subject.stats),
                const SizedBox(height: 7),
                _PlayerAreaStatsView(stats: subject.stats),
                const SizedBox(height: 5),
                Text(
                  recent.isEmpty
                      ? '최근 학습 기록이 아직 없어요.'
                      : '최근 ${recent.first.title} · ${recent.first.score}점',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: scaled(context, 11),
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SubjectAchievement {
  const _SubjectAchievement({required this.label, required this.stats});

  final String label;
  final PlayerAreaStats stats;
}

class _SubjectSummary extends StatelessWidget {
  const _SubjectSummary({required this.stats});

  final PlayerAreaStats stats;

  @override
  Widget build(BuildContext context) {
    var s = 0;
    var a = 0;
    for (final band in GradeBand.values) {
      final counts = stats.countsFor(band);
      s += counts.s;
      a += counts.a;
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _AchievementChip(label: 'S등급 $s개', color: const Color(0xFFFFD76A)),
        const SizedBox(width: 8),
        _AchievementChip(label: 'A등급 $a개', color: const Color(0xFFA8E6CF)),
      ],
    );
  }
}

class _AchievementChip extends StatelessWidget {
  const _AchievementChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: scaled(context, 12),
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _PlayerAreaStatsView extends StatelessWidget {
  const _PlayerAreaStatsView({required this.stats});

  final PlayerAreaStats stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final band in GradeBand.values)
          _GradeBandStatsRow(
            label: _gradeBandLabel(band),
            counts: stats.countsFor(band),
          ),
      ],
    );
  }
}

class _GradeBandStatsRow extends StatelessWidget {
  const _GradeBandStatsRow({required this.label, required this.counts});

  final String label;
  final GradeAchievementCounts counts;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.statLabel(context).copyWith(
      fontSize: scaled(context, 12),
      color: Colors.white.withValues(alpha: 0.82),
    );
    final valueStyle = AppTypography.statValue(
      context,
    ).copyWith(fontSize: scaled(context, 12));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(label, style: style, maxLines: 1, softWrap: false),
          ),
          const Spacer(),
          Text('S ${counts.s}', style: valueStyle),
          const SizedBox(width: 8),
          Text('A ${counts.a}', style: valueStyle),
        ],
      ),
    );
  }
}

String _gradeBandLabel(GradeBand band) => switch (band) {
  GradeBand.elementary => '초등',
  GradeBand.middle => '중등',
  GradeBand.high => '고등',
};
