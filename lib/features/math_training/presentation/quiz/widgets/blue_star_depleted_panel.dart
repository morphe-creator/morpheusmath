import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/rainbow_star_icon.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';

/// 하늘(파란) 별 잔액 0일 때 — 가운데 팝업 + 오른쪽 포스트잇 꼬리표.
class BlueStarDepletedPanel extends ConsumerWidget {
  const BlueStarDepletedPanel({
    super.key,
    this.homeRoute = AppRoutes.classroomMath,
    this.leaveRoute = AppRoutes.mathTraining,
    this.onWatchAd,
    this.title,
    this.message,
    this.kind = StarKind.blue,
  });

  /// 「수업실로」 목적지.
  final String homeRoute;

  /// 교환 후 「아니요」일 때 학습소 맵.
  final String leaveRoute;

  /// 주어지면 「광고보기」 쪽지를 더 보여 준다(광고를 보고 하늘 별을 채워 진입).
  /// null이면 지금까지처럼 교환·매점·수업실만 나온다.
  final VoidCallback? onWatchAd;

  /// 카드 제목·설명을 바꿀 때만 준다. null이면 기본 문구.
  final String? title;
  final String? message;

  /// 기본은 하늘별. 노랑 별이 필요한 화면은 [StarKind.yellow].
  final StarKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gamificationRepositoryProvider);
    final size = MediaQuery.sizeOf(context);
    final tagW = scaled(context, 118);
    final cardMaxW = (size.width - tagW - 36).clamp(240.0, 420.0);
    final cardMaxH = (size.height * 0.52).clamp(220.0, 340.0);

    return SafeArea(
      child: Stack(
        children: [
          const ColoredBox(color: Color(0x99000000), child: SizedBox.expand()),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: cardMaxW,
                      maxHeight: cardMaxH,
                    ),
                    child: _DepletedPopupCard(
                      balance: g.starsOf(kind),
                      kind: kind,
                      title: title,
                      message: message,
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(-4, 0),
                    child: _PostItTagRail(
                      tagWidth: tagW,
                      onExchange: () => _exchange(context, ref),
                      onWatchAd: onWatchAd,
                      onShop: () => context.push(AppRoutes.shop),
                      onHome: () => context.go(homeRoute),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exchange(BuildContext context, WidgetRef ref) async {
    final enter = await WalletStarGate.exchangeThenAskEnter(
      context: context,
      ref: ref,
      target: kind,
    );
    ref.invalidate(gamificationRepositoryProvider);
    if (!context.mounted) return;
    if (enter) {
      // 별이 생기면 학습 화면이 다시 그린다. 진입이면 이 화면에 머문다.
      if (!context.mounted) return;
      return;
    }
    final repo = ref.read(gamificationRepositoryProvider);
    if (repo.starsOf(kind) >= 1) {
      context.go(leaveRoute);
    }
  }
}

class _DepletedPopupCard extends StatelessWidget {
  const _DepletedPopupCard({
    required this.balance,
    required this.kind,
    this.title,
    this.message,
  });

  final int balance;
  final StarKind kind;
  final String? title;
  final String? message;

  Color get _accent => kind == StarKind.yellow
      ? const Color(0xFFFBBF24)
      : const Color(0xFF38BDF8);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF142033),
      elevation: 16,
      shadowColor: Colors.black54,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: _accent.withValues(alpha: 0.55), width: 1.6),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          scaledSpacing(context, 20),
          scaledSpacing(context, 22),
          scaledSpacing(context, 18),
          scaledSpacing(context, 22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_rounded, size: 34, color: _accent),
                Text(
                  '×$balance',
                  style: TextStyle(
                    color: _accent,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ],
            ),
            SizedBox(height: scaledSpacing(context, 12)),
            Text(
              title ??
                  (kind == StarKind.yellow
                      ? '노랑 별이 모두 소진되었어요'
                      : '하늘 별이 모두 소진되었어요'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: scaledFont(context, 18),
                fontWeight: FontWeight.bold,
                height: 1.25,
              ),
            ),
            SizedBox(height: scaledSpacing(context, 10)),
            Text(
              message ??
                  (kind == StarKind.yellow
                      ? '개념 정리와 연습문제는 노랑 별이 필요합니다.\n'
                            '만능별로 교환하거나 상점에서 충전하세요.'
                      : '연산은 하늘 별이 필요합니다.\n'
                            '만능별로 교환하거나 상점에서 충전하세요.'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: scaledFont(context, 13.5),
                height: 1.4,
              ),
            ),
            SizedBox(height: scaledSpacing(context, 8)),
            Text(
              kind == StarKind.yellow
                  ? '만능 1개 → 노랑 ${StarEconomy.redToYellowRate}개'
                  : '만능 1개 → 하늘 ${StarEconomy.redToBlueRate}개',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _accent.withValues(alpha: 0.9),
                fontSize: scaledFont(context, 12),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostItTagRail extends StatelessWidget {
  const _PostItTagRail({
    required this.tagWidth,
    required this.onExchange,
    required this.onShop,
    required this.onHome,
    this.onWatchAd,
  });

  final double tagWidth;
  final VoidCallback? onWatchAd;
  final VoidCallback onExchange;
  final VoidCallback onShop;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tagWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PostItTag(
            label: '만능별교환',
            paper: const Color(0xFFF3E8FF),
            ink: const Color(0xFF6B21A8),
            tilt: -2.4,
            onTap: onExchange,
            leading: RainbowStarIcon(size: scaled(context, 16)),
          ),
          if (onWatchAd != null) ...[
            SizedBox(height: scaledSpacing(context, 10)),
            _PostItTag(
              label: '광고보기',
              paper: const Color(0xFFD1FAE5),
              ink: const Color(0xFF065F46),
              tilt: 1.2,
              onTap: onWatchAd!,
              icon: Icons.ondemand_video,
            ),
          ],
          SizedBox(height: scaledSpacing(context, 10)),
          _PostItTag(
            label: '매점으로',
            paper: const Color(0xFFFEF3C7),
            ink: const Color(0xFF92400E),
            tilt: 1.8,
            onTap: onShop,
            icon: Icons.storefront_outlined,
          ),
          SizedBox(height: scaledSpacing(context, 10)),
          _PostItTag(
            label: '수업실로',
            paper: const Color(0xFFBAE6FD),
            ink: const Color(0xFF075985),
            tilt: -1.2,
            onTap: onHome,
            icon: Icons.home_outlined,
          ),
        ],
      ),
    );
  }
}

class _PostItTag extends StatelessWidget {
  const _PostItTag({
    required this.label,
    required this.paper,
    required this.ink,
    required this.tilt,
    required this.onTap,
    this.icon,
    this.leading,
  });

  final String label;
  final Color paper;
  final Color ink;
  final double tilt;
  final VoidCallback onTap;
  final IconData? icon;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tilt * math.pi / 180,
      alignment: Alignment.centerLeft,
      child: CustomPaint(
        painter: _PostItPainter(paper: paper),
        child: ClipPath(
          clipper: _PostItClipper(),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
                child: Row(
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: 4),
                    ] else if (icon != null) ...[
                      Icon(icon, size: scaled(context, 15), color: ink),
                      const SizedBox(width: 4),
                    ],
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w800,
                          fontSize: scaledFont(context, 11.5),
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PostItClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => _postItPath(size, Offset.zero);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

Path _postItPath(Size size, Offset origin) {
  const tail = 11.0;
  const r = 10.0;
  final w = size.width;
  final h = size.height;
  final path = Path();
  path.moveTo(origin.dx + tail, origin.dy);
  path.lineTo(origin.dx + w - r, origin.dy);
  path.quadraticBezierTo(
    origin.dx + w,
    origin.dy,
    origin.dx + w,
    origin.dy + r,
  );
  path.lineTo(origin.dx + w, origin.dy + h - r);
  path.quadraticBezierTo(
    origin.dx + w,
    origin.dy + h,
    origin.dx + w - r,
    origin.dy + h,
  );
  path.lineTo(origin.dx + tail, origin.dy + h);
  path.lineTo(origin.dx, origin.dy + h * 0.5);
  path.close();
  return path;
}

class _PostItPainter extends CustomPainter {
  _PostItPainter({required this.paper});

  final Color paper;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _postItPath(size, Offset.zero);
    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.45), 6, false);
    canvas.drawPath(
      path,
      Paint()
        ..color = paper
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    // 접힌 모서리
    final ear = Path()
      ..moveTo(size.width - 16, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, 16)
      ..close();
    canvas.drawPath(ear, Paint()..color = Colors.black.withValues(alpha: 0.08));
  }

  @override
  bool shouldRepaint(covariant _PostItPainter oldDelegate) =>
      oldDelegate.paper != paper;
}
