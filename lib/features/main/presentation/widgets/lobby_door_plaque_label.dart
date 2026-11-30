import 'package:flutter/material.dart';

/// 교실·안내 이름판. 글자는 배경 그림에 새겨 두었고, 여기에는 의미만 남긴다.
class LobbyDoorPlaqueLabel extends StatelessWidget {
  const LobbyDoorPlaqueLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      container: true,
      child: const SizedBox.expand(),
    );
  }
}
