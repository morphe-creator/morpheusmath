import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/duel/presentation/duel_invite_prompt_listener.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';

/// 대결실 공통 배경. [onBack]이 있으면 시스템 뒤로도 그 경로로 보낸다.
class DuelPage extends StatelessWidget {
  const DuelPage({
    super.key,
    required this.title,
    required this.body,
    this.leading,
    this.onBack,
    this.listenInvites = true,
  });

  final String title;
  final Widget body;
  final Widget? leading;
  final VoidCallback? onBack;
  final bool listenInvites;

  @override
  Widget build(BuildContext context) {
    final page = StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(title),
          backgroundColor: DuelTheme.bg.withValues(alpha: 0.72),
          leading: leading,
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(
              child: Image(
                image: AssetImage(
                  'assets/image/intro/duel_room_fantasy_v1.webp',
                ),
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
            const Positioned.fill(child: ColoredBox(color: Color(0x9912080C))),
            if (listenInvites) const DuelInvitePromptListener(),
            SafeArea(
              child: Container(
                color: DuelTheme.bg.withValues(alpha: 0.28),
                child: body,
              ),
            ),
          ],
        ),
      ),
    );
    if (onBack == null) return page;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack!();
      },
      child: page,
    );
  }
}
