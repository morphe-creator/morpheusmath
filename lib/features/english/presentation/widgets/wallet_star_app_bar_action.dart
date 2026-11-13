import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/star_count_badge.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';

/// AppBar 3색 별 잔액 (탭 → 상점).
///
/// [focus] 가 있으면 해당 색 + 만능별을 강조 표시.
class WalletStarAppBarAction extends ConsumerWidget {
  const WalletStarAppBarAction({
    super.key,
    this.focus,
  });

  /// null = 3색 전부. blue = 만능+하늘. yellow = 만능+노랑.
  final StarKind? focus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gamificationRepositoryProvider);
    final showBlue = focus == null || focus == StarKind.blue;
    final showYellow = focus == null || focus == StarKind.yellow;
    // 만능별은 항상 (교환용)
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white24),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: MultiStarBalanceBadge(
              red: g.redStars,
              blue: g.blueStars,
              yellow: g.yellowStars,
              compact: true,
              showRed: true,
              showBlue: showBlue,
              showYellow: showYellow,
              onTap: () => context.push(AppRoutes.shop),
            ),
          ),
        ),
      ),
    );
  }
}
