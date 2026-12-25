import 'package:flutter/material.dart';

/// An imperative route may declare the same solid surface its Scaffold uses.
class ViewportRouteSettings extends RouteSettings {
  const ViewportRouteSettings({required this.backgroundColor, super.name});
  final Color backgroundColor;
}

/// GoRouter's URI does not change when Navigator.push is used. Remember the
/// actual top page, ignoring transient dialogs. Defer the notification until
/// the end of the frame because Navigator can update its history while building.
class ViewportNavigationObserver extends NavigatorObserver {
  final ValueNotifier<RouteSettings?> topPageSettings = ValueNotifier(null);
  RouteSettings? _pending;
  bool _scheduled = false;
  bool _disposed = false;

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    super.didChangeTop(topRoute, previousTopRoute);
    if (topRoute is! PageRoute<dynamic>) return;
    _pending = topRoute.settings;
    if (_scheduled || _disposed) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!_disposed) topPageSettings.value = _pending;
    });
  }

  void dispose() {
    _disposed = true;
    topPageSettings.dispose();
  }
}

/// Only declarative pages may use the GoRouter lobby's backdrop.
/// Kept for callers that still distinguish declarative and imperative pages.
bool canUseRouterBackdrop(RouteSettings? settings) =>
    settings == null || settings is Page<dynamic>;

/// 가로 화면 전체를 학습 화면이 직접 채운다.
///
/// 예전 구현은 내용을 카메라·시스템 바 안쪽(안전 영역)에만 배치하고, 남은
/// 가장자리 띠에는 내용을 한 번 더 그려 가장자리 픽셀을 늘려 채웠다. 그런데
/// 내용 안에 RepaintBoundary(Navigator·Overlay 등)가 있으면 두 번째 그리기가
/// 그 레이어를 가장자리 띠로 옮겨 버려서, 카메라 자리 띠에만 화면이 눌려
/// 보이고 나머지는 바탕 남색으로 덮였다.
///
/// 그래서 내용을 줄이지 않고 화면 전체에 배치하고, 안쪽 SafeArea가 카메라
/// 자리를 다시 비우지 않도록 padding·viewPadding을 0으로 넘긴다.
/// 카메라가 가장자리 일부를 가리는 것은 허용한다(여백을 남기지 않는 원칙).
class AppSafeViewport extends StatelessWidget {
  const AppSafeViewport({
    super.key,
    required this.child,
    this.backdrop,
    this.backgroundColor = const Color(0xFF0F1A33),
  });

  final Widget child;

  /// 이전 가장자리 채우기용 로비 그림. 이제는 화면이 직접 전체를 채우므로 쓰지 않는다.
  final ImageProvider? backdrop;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ColoredBox(
      color: backgroundColor,
      child: MediaQuery(
        data: media.copyWith(
          padding: EdgeInsets.zero,
          viewPadding: EdgeInsets.zero,
        ),
        child: child,
      ),
    );
  }
}
