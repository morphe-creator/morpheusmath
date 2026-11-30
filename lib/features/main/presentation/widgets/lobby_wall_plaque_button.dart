import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';

/// 1층 로비 배경(lobby_hallway_v3, 1536×1024) 위 물건의 그림(0..1) 좌표.
///
/// 문 좌표는 [MainHubScreen]의 문 목록을 쓴다. 여기 상수는 호롱·미션함·구슬
/// 접시·성적표 게시판·시계·우편함·매점·계단·이정표다.
/// 화면 비율이 바뀌어도 [mapLobbyCoverRect]로 같은 물건 위에 붙는다.
class LobbyFloor1WallHits {
  LobbyFloor1WallHits._();

  /// 왼쪽 횃대 위 하얀 부엉이 호롱(몸통). 미션함·게시판과 겹치지 않게 아래·오른쪽을 줄였다.
  static const horong = Rect.fromLTRB(0.075, 0.275, 0.195, 0.512);

  /// 벤치 위 4칸 미션함.
  static const missionBox = Rect.fromLTRB(0.165, 0.515, 0.270, 0.630);

  /// 가지 끝 구슬 접시. 호롱 아래, 이정표 위.
  static const orbPlate = Rect.fromLTRB(0.030, 0.525, 0.125, 0.610);

  /// 왼쪽 게시판(성적표).
  static const reportBoard = Rect.fromLTRB(0.198, 0.298, 0.258, 0.490);

  /// 오른쪽 벽시계(설정).
  static const clock = Rect.fromLTRB(0.855, 0.225, 0.908, 0.315);

  /// 예전 설정 패 자리 별칭. 지금은 시계와 같다.
  static const settings = clock;

  /// 오른쪽 나무 우편함(메시지).
  static const mailbox = Rect.fromLTRB(0.855, 0.385, 0.908, 0.480);

  /// 사탕 항아리 매점 창·장.
  static const kiosk = Rect.fromLTRB(0.805, 0.500, 0.885, 0.685);

  /// 오른쪽 올라가는 계단(2층).
  static const stairs = Rect.fromLTRB(0.888, 0.490, 0.962, 0.800);

  /// 계단 난간 빈 나무 표지. 앱이 '2층'을 올린다.
  static const stairsPlaque = Rect.fromLTRB(0.888, 0.498, 0.942, 0.575);

  /// 왼쪽 이정표 위쪽 화살(기숙사).
  static const signDorm = Rect.fromLTRB(0.002, 0.618, 0.098, 0.672);

  /// 왼쪽 이정표 아래쪽 화살(어린이 학습소).
  static const signAnnex = Rect.fromLTRB(0.002, 0.672, 0.098, 0.732);
}

/// 갈색 패 버튼. 1층 물건 핫스팟은 그림 위를 직접 누르므로 지금은
/// 개발자 칩 등 보조 UI에만 쓴다.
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
