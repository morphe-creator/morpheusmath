import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Space-themed dialog container matching Morpheus starry UI.
///
/// 구조: 제목(상단 고정) · 본문(스크롤) · 액션(하단 또는 제목 행).
///
/// [Dialog]가 이미 `viewInsets`(키보드)만큼 패딩하므로, 높이 계산에서
/// 키보드를 다시 빼지 않습니다. 본문은 [Flexible]로 남은 칸만 씁니다.
class CosmicDialogShell extends StatelessWidget {
  const CosmicDialogShell({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.accentColor = const Color(0xFF7DD3FC),
    this.maxWidth = 480,
    this.maxHeight,
    this.showCloseButton = false,
    /// true면 취소/저장을 제목 행 오른쪽에 두어 키보드에 가리지 않게 한다.
    this.actionsInHeader = false,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Color accentColor;
  final double maxWidth;
  final double? maxHeight;
  final bool showCloseButton;
  final bool actionsInHeader;

  /// 우주 테마 다이얼로그 액션 버튼 공통 스타일.
  static final ButtonStyle cancelButtonStyle = TextButton.styleFrom(
    foregroundColor: Colors.white60,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    minimumSize: const Size(0, 48),
    tapTargetSize: MaterialTapTargetSize.padded,
  );

  static ButtonStyle primaryButtonStyle(Color accent) => FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: Colors.black87,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        minimumSize: const Size(0, 48),
        tapTargetSize: MaterialTapTargetSize.padded,
      );

  static const TextStyle bodyStyle = TextStyle(
    color: Colors.white70,
    fontSize: 14,
    height: 1.45,
  );

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenCap = media.size.height * 0.86;
    final dialogMaxH =
        math.min(maxHeight ?? screenCap, screenCap);
    final hasActions = actions != null && actions!.isNotEmpty;
    final headerActions = actionsInHeader && hasActions;
    final footerActions = !actionsInHeader && hasActions;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: dialogMaxH,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF10172A),
                Color(0xFF1E1B4B),
                Color(0xFF312E81),
              ],
            ),
            border: Border.all(color: accentColor.withValues(alpha: 0.65)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: accentColor.withValues(alpha: 0.18),
                blurRadius: 36,
              ),
            ],
          ),
          child: LayoutBuilder(builder: (context, constraints) {
            final actionWrap = Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 6,
              children: actions ?? const [],
            );
            final heading = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.auto_awesome, color: accentColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(
                    title,
                    style: TextStyle(color: accentColor, fontSize: 18, fontWeight: FontWeight.bold),
                  )),
                  if (showCloseButton) IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    color: Colors.white60,
                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                    tooltip: MaterialLocalizations.of(context).closeButtonLabel,
                  ),
                ]),
                if (headerActions) ...[const SizedBox(height: 8), actionWrap],
                const SizedBox(height: 10),
              ],
            );
            final footer = footerActions ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [const SizedBox(height: 8), const Divider(height: 1, color: Colors.white12), const SizedBox(height: 8), actionWrap],
            ) : const SizedBox.shrink();
            // A shallow landscape/keyboard viewport or enlarged text may have
            // more heading/action height than the viewport. In that case scroll
            // the entire dialog so every control remains reachable.
            final scale = media.textScaler.scale(14) / 14;
            if (constraints.maxHeight < 330 || constraints.maxWidth < 280 || scale > 1.3) {
              return SingleChildScrollView(child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [heading, child, footer],
              ));
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading,
                Flexible(child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: EdgeInsets.only(bottom: math.min(media.viewInsets.bottom, 12.0)),
                  child: child,
                )),
                footer,
              ],
            );
          }),
        ),
      ),
    );
  }
}

/// 공용 다이얼로그 등장. scale+fade 200ms. [builder]가 [CosmicDialogShell]을 돌려 주면 된다.
Future<T?> showCosmicDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color barrierColor = const Color(0x80000000),
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: barrierColor,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (ctx, animation, secondaryAnimation) => builder(ctx),
    transitionBuilder: (ctx, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// 제목·본문·액션이 있는 확인/안내 팝업. 학습소 accent 색을 받는다.
Future<T?> showCosmicAlert<T>({
  required BuildContext context,
  required String title,
  required String message,
  required List<Widget> Function(BuildContext dialogContext) actions,
  Color accentColor = const Color(0xFF7DD3FC),
  bool barrierDismissible = true,
  double maxWidth = 420,
}) {
  return showCosmicDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (ctx) => CosmicDialogShell(
      title: title,
      accentColor: accentColor,
      maxWidth: maxWidth,
      actions: actions(ctx),
      child: Text(message, style: CosmicDialogShell.bodyStyle),
    ),
  );
}
