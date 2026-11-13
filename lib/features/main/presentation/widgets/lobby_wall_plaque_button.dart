import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';

/// 1층 로비 오른쪽 벽 버튼의 그림(0..1) 좌표.
///
/// [settings]와 [studyHub]는 같은 크기이고, [studyHub]는 [settings] 왼쪽에
/// [gap]만큼 떨어져 있어 화면 비율이 바뀌어도 두 버튼이 겹치지 않는다.
class LobbyFloor1WallHits {
  LobbyFloor1WallHits._();

  static const double gap = 0.020;
  static const settings = Rect.fromLTRB(0.900, 0.155, 0.982, 0.275);

  static Rect get studyHub => Rect.fromLTRB(
    settings.left - gap - settings.width,
    settings.top,
    settings.left - gap,
    settings.bottom,
  );
}

/// 1층 로비 설정·매점·메시지와 같은 갈색 패 버튼.
class LobbyWallPlaqueButton extends StatelessWidget {
  const LobbyWallPlaqueButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.tapKey,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled;
  final Key? tapKey;

  @override
  Widget build(BuildContext context) {
    return HubTapObject(
      key: tapKey,
      enabled: enabled,
      haptic: HubHapticKind.selection,
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xCC3A2A18),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFD4A574), width: 1.6),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: FittedBox(
                  child: Icon(icon, color: const Color(0xFFFFE082)),
                ),
              ),
              FittedBox(
                child: Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Color(0xFFF6EED4),
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                    height: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
