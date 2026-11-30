import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_button_style.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/rainbow_star_icon.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';

/// 로비 오른쪽 위 별 잔액. 0개여도 항상 보이고, 누르면 매점으로 간다.
class LobbyWalletStarBadge extends ConsumerWidget {
  const LobbyWalletStarBadge({super.key, this.onTap});

  /// 테스트에서 라우트 없이 탭을 확인하려고 넣을 수 있다.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gamificationRepositoryProvider);
    final iconSize = scaled(context, 16);
    final fontSize = scaledFont(context, 12);

    Widget item({required Widget icon, required int count}) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 1),
          Text(
            '×$count',
            style: LobbyChromeStyle.labelStyle.copyWith(fontSize: fontSize),
          ),
        ],
      );
    }

    return Semantics(
      button: true,
      label:
          '만능 별 ${g.redStars}개, 하늘 별 ${g.blueStars}개, 노랑 별 ${g.yellowStars}개, 매점 열기',
      child: HubTapObject(
        haptic: HubHapticKind.selection,
        borderRadius: LobbyChromeStyle.radius,
        onTap: onTap ?? () => context.push(AppRoutes.shop),
        child: LobbyChromeBox(
          child: Row(
            key: const ValueKey('lobby-wallet-stars'),
            mainAxisSize: MainAxisSize.min,
            children: [
              item(
                icon: RainbowStarIcon(size: iconSize),
                count: g.redStars,
              ),
              const SizedBox(width: 6),
              item(
                icon: Icon(
                  Icons.star_rounded,
                  color: StarKind.blue.color,
                  size: iconSize,
                ),
                count: g.blueStars,
              ),
              const SizedBox(width: 6),
              item(
                icon: Icon(
                  Icons.star_rounded,
                  color: StarKind.yellow.color,
                  size: iconSize,
                ),
                count: g.yellowStars,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
