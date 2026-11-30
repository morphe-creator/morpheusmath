import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_button_style.dart';

/// 화면 비율과 배경의 cover 잘림에 영향을 받지 않는 왼쪽 아래 별관 버튼 자리.
Rect lobbyAnnexButtonRect({
  required Size viewport,
  EdgeInsets safePadding = EdgeInsets.zero,
}) {
  final side = math.min(viewport.width, viewport.height);
  final width = (side * 0.18).clamp(72.0, 132.0).toDouble();
  final height = (side * 0.115).clamp(48.0, 84.0).toDouble();
  return Rect.fromLTWH(
    safePadding.left + 8,
    viewport.height - safePadding.bottom - 8 - height,
    width,
    height,
  );
}

/// 로비에서 별관 어린이 학습소로 들어가는 항상 보이는 메인 버튼.
class LobbyAnnexButton extends StatelessWidget {
  const LobbyAnnexButton({
    super.key,
    required this.viewport,
    required this.safePadding,
    required this.onTap,
  });

  final Size viewport;
  final EdgeInsets safePadding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rect = lobbyAnnexButtonRect(
      viewport: viewport,
      safePadding: safePadding,
    );
    return Positioned.fromRect(
      rect: rect,
      child: Semantics(
        button: true,
        label: '별관 어린이 학습소',
        child: LobbyChromeButton(
          key: const ValueKey('lobby-annex-button'),
          icon: Icons.cottage_rounded,
          label: '별관 학습소',
          expandColumn: true,
          haptic: HubHapticKind.medium,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          onTap: onTap,
        ),
      ),
    );
  }
}
