import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_button_style.dart';

/// 로비 장소 이동 대상. [shop]은 층이 아니라 매점이다.
enum LobbyPlaceId { shop, floor1, floor2, floor3, floor4, floor5 }

extension LobbyPlaceIdX on LobbyPlaceId {
  String get labelKo => switch (this) {
    LobbyPlaceId.shop => '매점',
    LobbyPlaceId.floor1 => '1층',
    LobbyPlaceId.floor2 => '2층',
    LobbyPlaceId.floor3 => '3층',
    LobbyPlaceId.floor4 => '4층',
    LobbyPlaceId.floor5 => '5층',
  };

  /// 매점은 push, 층은 go 로 바꾸는 쪽이 자연스럽다.
  bool get isFloor => this != LobbyPlaceId.shop;

  String get route => switch (this) {
    LobbyPlaceId.shop => AppRoutes.shop,
    LobbyPlaceId.floor1 => AppRoutes.main,
    LobbyPlaceId.floor2 => AppRoutes.lobbyFloor2,
    LobbyPlaceId.floor3 => AppRoutes.lobbyFloor3,
    LobbyPlaceId.floor4 => AppRoutes.lobbyFloor4,
    LobbyPlaceId.floor5 => AppRoutes.lobbyFloor5,
  };
}

/// [current] 층을 뺀 매점·층 목록. 매점을 현재로 넘기면 층만 남긴다.
List<LobbyPlaceId> lobbyTravelDestinations(LobbyPlaceId current) {
  const all = <LobbyPlaceId>[
    LobbyPlaceId.shop,
    LobbyPlaceId.floor1,
    LobbyPlaceId.floor2,
    LobbyPlaceId.floor3,
    LobbyPlaceId.floor4,
    LobbyPlaceId.floor5,
  ];
  return [
    for (final place in all)
      if (place != current) place,
  ];
}

/// 매점은 위에 쌓고, 층 이동은 로비를 교체한다.
void navigateLobbyPlace(BuildContext context, LobbyPlaceId place) {
  if (place == LobbyPlaceId.shop) {
    context.push(place.route);
  } else {
    context.go(place.route);
  }
}

const double kLobbyFloorTravelTapSize = 48;
const double kLobbyFloorTravelWidth = 220;
const double _placeWidth = 52;
const double _goWidth = 64;

/// 화살표로 목적지를 고르고 '이동'을 누른다.
class LobbyFloorTravel extends StatefulWidget {
  const LobbyFloorTravel({
    super.key,
    required this.current,
    required this.onTravel,
  });

  final LobbyPlaceId current;
  final ValueChanged<LobbyPlaceId> onTravel;

  @override
  State<LobbyFloorTravel> createState() => _LobbyFloorTravelState();
}

class _LobbyFloorTravelState extends State<LobbyFloorTravel> {
  int _index = 0;

  List<LobbyPlaceId> get _destinations =>
      lobbyTravelDestinations(widget.current);

  @override
  void didUpdateWidget(covariant LobbyFloorTravel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.current != widget.current) {
      _index = 0;
    } else if (_index >= _destinations.length) {
      _index = 0;
    }
  }

  void _step(int delta) {
    final n = _destinations.length;
    if (n == 0) return;
    HapticFeedback.selectionClick();
    setState(() => _index = (_index + delta + n) % n);
  }

  @override
  Widget build(BuildContext context) {
    final destinations = _destinations;
    if (destinations.isEmpty) return const SizedBox.shrink();
    if (_index >= destinations.length) {
      _index = 0;
    }
    final selected = destinations[_index];
    return LobbyChromeBox(
      padding: const EdgeInsets.fromLTRB(2, 2, 4, 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HubTapObject(
            haptic: HubHapticKind.selection,
            borderRadius: LobbyChromeStyle.radius,
            onTap: () => _step(-1),
            child: const SizedBox(
              key: ValueKey('lobby-travel-prev'),
              width: kLobbyFloorTravelTapSize,
              height: kLobbyFloorTravelTapSize,
              child: Icon(
                Icons.chevron_left_rounded,
                color: LobbyChromeStyle.icon,
              ),
            ),
          ),
          SizedBox(
            width: _placeWidth,
            height: kLobbyFloorTravelTapSize,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  selected.labelKo,
                  key: const ValueKey('lobby-travel-label'),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: LobbyChromeStyle.labelStyle.copyWith(
                    fontSize: 16,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
          HubTapObject(
            haptic: HubHapticKind.selection,
            borderRadius: LobbyChromeStyle.radius,
            onTap: () => _step(1),
            child: const SizedBox(
              key: ValueKey('lobby-travel-next'),
              width: kLobbyFloorTravelTapSize,
              height: kLobbyFloorTravelTapSize,
              child: Icon(
                Icons.chevron_right_rounded,
                color: LobbyChromeStyle.icon,
              ),
            ),
          ),
          const SizedBox(width: 2),
          LobbyChromeButton(
            key: const ValueKey('lobby-travel-go'),
            width: _goWidth,
            height: kLobbyFloorTravelTapSize,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '이동',
                  style: LobbyChromeStyle.labelStyle.copyWith(fontSize: 16),
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            selected: true,
            onTap: () => widget.onTravel(selected),
          ),
        ],
      ),
    );
  }
}
