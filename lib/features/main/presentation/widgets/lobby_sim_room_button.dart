import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_floor_travel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_annex_button.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_button_style.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_entrance_exam_button.dart';

/// 오른쪽 아래 [LobbyFloorTravel]이 차지하는 대략적인 너비.
/// 실제 위젯은 고유 크기가 있어, 겹침을 막기 위해 조금 여유 있게 둔다.
const double kLobbyFloorTravelReserveWidth = kLobbyFloorTravelWidth;

/// 별관 학습소 버튼 바로 오른쪽. 가로가 모자라면 진단평가 버튼 위로 쌓는다.
Rect lobbySimRoomButtonRect({
  required Size viewport,
  EdgeInsets safePadding = EdgeInsets.zero,
}) {
  final annex = lobbyAnnexButtonRect(
    viewport: viewport,
    safePadding: safePadding,
  );
  const gap = 8.0;
  final rightLimit =
      viewport.width -
      safePadding.right -
      8 -
      kLobbyFloorTravelReserveWidth -
      gap;
  final preferredLeft = annex.right + gap;
  if (preferredLeft + annex.width <= rightLimit + 0.01) {
    return Rect.fromLTWH(preferredLeft, annex.top, annex.width, annex.height);
  }
  final shrinkWidth = rightLimit - preferredLeft;
  if (shrinkWidth >= 64) {
    return Rect.fromLTWH(preferredLeft, annex.top, shrinkWidth, annex.height);
  }
  final exam = lobbyEntranceExamButtonRect(
    viewport: viewport,
    safePadding: safePadding,
  );
  return Rect.fromLTWH(
    exam.left,
    exam.top - gap - annex.height,
    annex.width,
    annex.height,
  );
}

/// 로비에서 시뮬레이션 룸으로 들어가는 항상 보이는 메인 버튼.
class LobbySimRoomButton extends StatelessWidget {
  const LobbySimRoomButton({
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
    final rect = lobbySimRoomButtonRect(
      viewport: viewport,
      safePadding: safePadding,
    );
    return Positioned.fromRect(
      rect: rect,
      child: Semantics(
        button: true,
        label: '시뮬레이션 룸',
        child: LobbyChromeButton(
          key: const ValueKey('lobby-sim-room-button'),
          icon: Icons.sailing_rounded,
          label: '시뮬레이션 룸',
          expandColumn: true,
          haptic: HubHapticKind.medium,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          onTap: onTap,
        ),
      ),
    );
  }
}
