import 'package:flutter/material.dart';

/// 학습 지도(맵/트리)를 가로·세로 두 방향으로 이동할 수 있게 감싸는 뷰포트.
///
/// [child]는 고정 크기(SizedBox 등)여야 한다. 화면이 충분히 크면 스크롤이
/// 생기지 않아 기존과 똑같이 보이고, 작은/짧은 화면에서는 세로로도 끌어서
/// 잘린 아래쪽 노드를 볼 수 있다. 서로 다른 축의 스크롤이라 노드 탭과
/// 충돌하지 않으며 확대/축소는 하지 않는다.
class PannableMapViewport extends StatelessWidget {
  const PannableMapViewport({
    required this.child,
    this.horizontalController,
    this.verticalController,
    this.horizontalPhysics = const BouncingScrollPhysics(),
    this.horizontalKey,
    super.key,
  });

  final Widget child;
  final ScrollController? horizontalController;
  final ScrollController? verticalController;
  final ScrollPhysics horizontalPhysics;
  final Key? horizontalKey;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: verticalController,
      physics: const ClampingScrollPhysics(),
      child: SingleChildScrollView(
        key: horizontalKey,
        controller: horizontalController,
        scrollDirection: Axis.horizontal,
        physics: horizontalPhysics,
        child: child,
      ),
    );
  }
}
