import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_annex_button.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_button_style.dart';

/// 별관 학습소 버튼 바로 위에 두는 입학 진단평가 버튼 자리.
Rect lobbyEntranceExamButtonRect({
  required Size viewport,
  EdgeInsets safePadding = EdgeInsets.zero,
}) {
  final annex = lobbyAnnexButtonRect(
    viewport: viewport,
    safePadding: safePadding,
  );
  const gap = 8.0;
  return Rect.fromLTWH(
    annex.left,
    annex.top - gap - annex.height,
    annex.width,
    annex.height,
  );
}

/// 로비에서 언제든 입학 진단평가로 들어가는 항상 보이는 버튼.
class LobbyEntranceExamButton extends StatelessWidget {
  const LobbyEntranceExamButton({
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
    final rect = lobbyEntranceExamButtonRect(
      viewport: viewport,
      safePadding: safePadding,
    );
    return Positioned.fromRect(
      rect: rect,
      child: Semantics(
        button: true,
        label: '입학 진단평가',
        child: LobbyChromeButton(
          key: const ValueKey('lobby-entrance-exam-button'),
          icon: Icons.fact_check_outlined,
          label: '진단평가',
          expandColumn: true,
          haptic: HubHapticKind.medium,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          onTap: onTap,
        ),
      ),
    );
  }
}
