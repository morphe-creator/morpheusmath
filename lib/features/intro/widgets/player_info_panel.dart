import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/intro/data/player_stats_provider.dart';
import 'package:morpheusmath/features/intro/widgets/player_info_analysis_panel.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/learner_grade_prompt.dart';
import 'package:morpheusmath/features/profile/data/user_profile_role_repository.dart';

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
        size.shortestSide >= 600 ? 860.0 : 700.0,
      );
      // 3탭 분석(레이더·진단·최근 학습)이 넉넉히 보이도록 높이를 고정한다.
      final height = math.min(
        size.height - 32,
        math.max(size.height * 0.9, 300.0),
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
            height: height,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoHeader(onClose: onClose, onCustomize: onCustomize),
        const SizedBox(height: 8),
        Expanded(child: PlayerInfoAnalysisPanel(stats: stats)),
      ],
    );
  }
}

class _InfoHeader extends ConsumerWidget {
  const _InfoHeader({required this.onClose, this.onCustomize});

  final VoidCallback onClose;
  final VoidCallback? onCustomize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roleRepo = ref.watch(userProfileRoleRepositoryProvider);
    final badgeLabel = roleRepo.displayBadgeKo();
    final isGuardian = roleRepo.loadSavedRole() == UserProfileRole.guardian;
    return LayoutBuilder(
      builder: (context, constraints) {
        final row = _buildRow(context, ref, badgeLabel, isGuardian);
        // 좁은 세로 화면에서는 헤더 전체를 비율대로 줄여 오버플로를 막는다.
        if (constraints.maxWidth < 560) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SizedBox(width: 560, child: row),
          );
        }
        return row;
      },
    );
  }

  Widget _buildRow(
    BuildContext context,
    WidgetRef ref,
    String badgeLabel,
    bool isGuardian,
  ) {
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
          tooltip: '역할·학년 설정 ()',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LearnerGradeSettingsScreen(),
              ),
            );
          },
          visualDensity: VisualDensity.compact,
          icon: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.school_outlined, color: Color(0xFFFFD76A), size: 18), const SizedBox(width: 4), Text(badgeLabel == '프로필' ? '역할·학년' : badgeLabel, style: const TextStyle(color: Color(0xFFFFD76A), fontSize: 12, fontWeight: FontWeight.w700))]),
        ),
        if (isGuardian) ...[const SizedBox(width: 4), OutlinedButton.icon(onPressed: () { onClose(); context.push(AppRoutes.guardianReport); }, icon: const Icon(Icons.lock_outline_rounded, size: 15), label: const Text('보호자 리포트'), style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFFFD76A), side: BorderSide(color: Colors.white.withValues(alpha: 0.3)), visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), tapTargetSize: MaterialTapTargetSize.shrinkWrap))], if (onCustomize != null) ...[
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
