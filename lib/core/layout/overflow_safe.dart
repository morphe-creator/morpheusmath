import 'package:flutter/material.dart';

// =============================================================================
// Flutter 레이아웃 안전 가이드 (RenderBox was not laid out 방지)
// =============================================================================
//
// ## 자주 나는 원인
// 1. Dialog / 팝업 안에서 Column + Expanded 인데 **높이 상한이 없음**
//    → maxHeight만 있는 ConstrainedBox + Expanded 는 깨질 수 있음.
//    → **고정 height(SizedBox)** 또는 **mainAxisSize: min + Flexible** 사용.
// 2. **IntrinsicHeight / IntrinsicWidth** 안에 LayoutBuilder 사용
//    → StarBurstButton 등 LayoutBuilder 위젯과 함께 쓰면
//      "LayoutBuilder does not support returning intrinsic dimensions"
//      → 연쇄적으로 RenderPhysicalShape / RenderBox was not laid out.
//    → Intrinsic* 금지. 동일 높이는 고정 min height 또는 단순 Row로.
// 3. 버튼이 **화면 전체 너비로 늘어남**
//    → loose 제약(minWidth=0, maxWidth=화면)에서 width: maxWidth 를 주면 가로 풀폭.
//    → StarBurstButton 은 tight width 이거나 expandWidth:true 일 때만 채움.
// 4. ListView 를 스크롤 없는 Column 에 shrinkWrap 없이 넣음
//    → 높이가 unbounded. shrinkWrap 또는 Expanded/Flexible + 유계 부모.
// 5. Row 에 고정 폭 위젯 + 긴 텍스트를 Expanded 없이 배치
//    → 가로 오버플로. 텍스트는 Expanded/Flexible + ellipsis, 칩은 Wrap.
//
// ## Dialog 권장 패턴
// ```dart
// Dialog(
//   child: ConstrainedBox(
//     constraints: BoxConstraints(maxWidth: 480, maxHeight: h * 0.88),
//     child: Column(
//       mainAxisSize: MainAxisSize.min, // 내용이 짧으면 작게
//       children: [
//         header,                         // 고정
//         Flexible(child: scrollBody),  // 넘치면 스크롤 (Expanded 대신 Flexible)
//         footer,                         // 고정
//       ],
//     ),
//   ),
// );
// ```
// 스크롤 리스트가 핵심이면 높이 고정이 더 안전:
// ```dart
// SizedBox(
//   width: w.clamp(280, 480),
//   height: (h * 0.75).clamp(280, 640),
//   child: Column(
//     children: [
//       header,
//       Expanded(child: list),
//       footer,
//     ],
//   ),
// );
// ```
//
// ## 버튼 너비
// - 내용 크기: StarBurstButton() 기본 (expandWidth: false)
// - 부모 칸 채움: Expanded(child: StarBurstButton(expandWidth: true))
// - 최대 폭 제한: ConstrainedBox(maxWidth: 280, child: StarBurstButton(...))
//
// ## 금지 조합
// - IntrinsicHeight(child: Row(children: [StarBurstButton / LayoutBuilder]))
// - Dialog > Column(Expanded) 만 있고 부모에 maxHeight/고정 height 없음
// - width: double.infinity 를 loose Column 자식에 무분별하게 사용
//
// =============================================================================

/// 세로 공간이 부족하면 스크롤, 충분하면 자식 크기에 맞춤.
class AdaptiveScrollColumn extends StatelessWidget {
  const AdaptiveScrollColumn({
    super.key,
    required this.children,
    this.padding,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.spacing = 0,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final CrossAxisAlignment crossAxisAlignment;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final body = _spacedColumn();
        if (!constraints.hasBoundedHeight) {
          return Padding(padding: padding ?? EdgeInsets.zero, child: body);
        }
        return SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: body,
          ),
        );
      },
    );
  }

  Widget _spacedColumn() {
    if (spacing <= 0 || children.length <= 1) {
      return Column(
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: MainAxisSize.min,
        children: children,
      );
    }
    final spaced = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) spaced.add(SizedBox(height: spacing));
      spaced.add(children[i]);
    }
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: spaced,
    );
  }
}

/// 가로·세로 모두 넘칠 때 스크롤.
class AdaptiveScrollBody extends StatelessWidget {
  const AdaptiveScrollBody({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth,
              minHeight: constraints.hasBoundedHeight
                  ? constraints.maxHeight
                  : 0,
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// Row가 좁을 때 가로 스크롤.
class AdaptiveScrollRow extends StatelessWidget {
  const AdaptiveScrollRow({
    super.key,
    required this.children,
    this.spacing = 0,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  final List<Widget> children;
  final double spacing;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final row = _buildRow();
        if (!constraints.hasBoundedWidth) return row;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: row,
          ),
        );
      },
    );
  }

  Widget _buildRow() {
    if (spacing <= 0) {
      return Row(
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: MainAxisSize.min,
        children: children,
      );
    }
    final spaced = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) spaced.add(SizedBox(width: spacing));
      spaced.add(children[i]);
    }
    return Row(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: spaced,
    );
  }
}

/// Dialog 본문용: 짧은 내용은 축소, 긴 내용은 Flexible 스크롤.
///
/// [header] / [footer] 는 고정, [body] 는 넘칠 때만 스크롤.
class SafeDialogColumn extends StatelessWidget {
  const SafeDialogColumn({
    super.key,
    this.header,
    required this.body,
    this.footer,
    this.spacing = 12,
  });

  final Widget? header;
  final Widget body;
  final Widget? footer;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) ...[
          header!,
          SizedBox(height: spacing),
        ],
        Flexible(child: body),
        if (footer != null) ...[
          SizedBox(height: spacing),
          footer!,
        ],
      ],
    );
  }
}

/// 리스트형 Dialog: 화면 비율 기준 고정 크기 + Column/Expanded 안전 래퍼.
class SafeListDialogShell extends StatelessWidget {
  const SafeListDialogShell({
    super.key,
    required this.child,
    this.maxWidth = 480,
    this.heightFraction = 0.75,
    this.minHeight = 280,
    this.maxHeight = 640,
    this.insetPadding =
        const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
    this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 16),
    this.decoration,
  });

  final Widget child;
  final double maxWidth;
  final double heightFraction;
  final double minHeight;
  final double maxHeight;
  final EdgeInsets insetPadding;
  final EdgeInsets padding;
  final BoxDecoration? decoration;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = (size.width - insetPadding.horizontal).clamp(280.0, maxWidth);
    final h = (size.height * heightFraction).clamp(minHeight, maxHeight);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: insetPadding,
      child: SizedBox(
        width: w,
        height: h,
        child: Container(
          padding: padding,
          decoration: decoration ??
              BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF10172A),
                    Color(0xFF1E1B4B),
                    Color(0xFF312E81),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFF7DD3FC).withValues(alpha: 0.65),
                ),
              ),
          child: child,
        ),
      ),
    );
  }
}
