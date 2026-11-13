import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// 수학 놀이 문제의 크기를 놀이 영역의 짧은 변으로 정한다.
///
/// 휴대폰 가로 화면의 짧은 변 [phoneShortest]를 배율 1로 둔다.
/// 짧은 변이 [tabletShortest] 이상이면 태블릿으로 보고
/// `짧은 변 / phoneShortest`만큼 숫자, 그림, 선택 칸을 키운다.
/// 배율은 [maxScale]에서 멈춰 칸이 화면 밖으로 나가지 않는다.
class EarlyMathPlayFrame {
  const EarlyMathPlayFrame({
    required this.scale,
    required this.tablet,
    required this.width,
    required this.height,
    this.fontScale = 1,
  });

  final double scale;
  final bool tablet;
  final double width;
  final double height;
  final double fontScale;

  /// 휴대폰 가로 화면에서 보던 짧은 변.
  static const phoneShortest = 390.0;

  /// 이 값 이상이면 문제 칸을 키우는 태블릿으로 본다.
  static const tabletShortest = 520.0;

  /// 아주 큰 화면에서도 칸이 과하게 커지지 않는 상한.
  static const maxScale = 2.4;

  factory EarlyMathPlayFrame.of(
    BoxConstraints constraints, {
    double fontScale = 1,
  }) {
    final width = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : phoneShortest;
    final height = constraints.maxHeight.isFinite
        ? constraints.maxHeight
        : phoneShortest;
    final shortest = math.min(width, height);
    final tablet = shortest >= tabletShortest;
    final raw = shortest / phoneShortest;
    final scale = tablet ? raw.clamp(1.0, maxScale) : 1.0;
    return EarlyMathPlayFrame(
      scale: scale,
      tablet: tablet,
      width: width,
      height: height,
      fontScale: fontScale,
    );
  }

  /// 휴대폰에서 쓰던 고정 픽셀을 이 화면 배율로 바꾼다.
  double px(double phoneSize) => phoneSize * scale;

  /// 안내 글은 그림보다 덜 키워 줄이 안정적으로 남게 한다.
  double text(double phoneSize) =>
      phoneSize * (1 + (scale - 1) * 0.45) * fontScale;

  /// [paneWidth] 안에 들어가도록 키운 칸의 한 변.
  double fit(double phoneSize, double paneWidth, {double fraction = 1}) {
    final grown = px(phoneSize);
    if (!paneWidth.isFinite || paneWidth <= 0) return grown;
    final room = paneWidth * fraction;
    if (room <= 0) return grown;
    return math.min(grown, room);
  }

  /// 문제와 보기를 나란히 둘 가로 여유.
  bool get sideBySide => tablet && width >= 840 && height >= tabletShortest;

  double get gutter {
    if (tablet) return 32;
    if (width >= 720) return 52;
    return 18;
  }
}

/// 놀이 화면이 계산한 [EarlyMathPlayFrame]을 문제 칸까지 전달한다.
class EarlyMathPlayFrameScope extends InheritedWidget {
  const EarlyMathPlayFrameScope({
    super.key,
    required this.frame,
    required super.child,
  });

  final EarlyMathPlayFrame frame;

  static EarlyMathPlayFrame of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<EarlyMathPlayFrameScope>();
    if (scope == null) {
      throw FlutterError('EarlyMathPlayFrameScope가 놀이 화면을 감싸야 합니다.');
    }
    return scope.frame;
  }

  @override
  bool updateShouldNotify(EarlyMathPlayFrameScope oldWidget) {
    return oldWidget.frame.scale != frame.scale ||
        oldWidget.frame.tablet != frame.tablet ||
        oldWidget.frame.width != frame.width ||
        oldWidget.frame.height != frame.height ||
        oldWidget.frame.fontScale != frame.fontScale;
  }
}

/// 고른 보기를 한 번 더 누르면 그 답이 확정된다는 안내.
class EarlyMathSecondTapHint extends StatelessWidget {
  const EarlyMathSecondTapHint({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 10),
      child: Text(
        '정답이면 한 번 더 눌러 줘요.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xFF4A3212), fontWeight: FontWeight.w800),
      ),
    );
  }
}
