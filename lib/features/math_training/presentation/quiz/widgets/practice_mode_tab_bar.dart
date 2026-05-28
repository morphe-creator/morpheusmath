import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 필기 · 키패드 · 연습장 탭 — 아이콘과 라벨을 가로로 배치해 높이를 줄입니다.
Tab practiceModeTab(
  BuildContext context, {
  required IconData icon,
  required String label,
}) {
  final iconSize = scaled(context, 14);
  final labelStyle = TextStyle(
    fontSize: scaledFont(context, 10),
    fontWeight: FontWeight.w600,
  );

  return Tab(
    height: scaled(context, 30),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize),
        SizedBox(width: scaledSpacing(context, 4)),
        Text(label, style: labelStyle),
      ],
    ),
  );
}

Widget practiceModeTabBar({
  required BuildContext context,
  required TabController controller,
  required List<Tab> tabs,
  bool isScrollable = false,
}) {
  return Material(
    color: Colors.black.withValues(alpha: 0.25),
    borderRadius: BorderRadius.circular(8),
    child: TabBar(
      controller: controller,
      isScrollable: isScrollable,
      indicatorColor: Colors.amber,
      labelColor: Colors.amber,
      unselectedLabelColor: Colors.white60,
      labelPadding: EdgeInsets.symmetric(horizontal: scaledSpacing(context, 6)),
      dividerHeight: 0,
      tabs: tabs,
    ),
  );
}
