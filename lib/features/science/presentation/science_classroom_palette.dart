import 'package:flutter/material.dart';

import '../mid_sci_v2/common.dart' show kBg, kInk;

/// The science unit-list chrome follows the middle-school classroom.
/// Keep this scoped to the lists so lessons and assessments retain their themes.
abstract final class ScienceClassroomPalette {
  static const background = kBg;
  static const foreground = kInk;
  static const divider = Color(0xFFEBDDD6);

  static AppBar appBar(Widget title) => AppBar(
    title: title,
    backgroundColor: background,
    foregroundColor: foreground,
    iconTheme: const IconThemeData(color: foreground),
    actionsIconTheme: const IconThemeData(color: foreground),
    titleTextStyle: const TextStyle(
      color: foreground, fontSize: 19, fontWeight: FontWeight.w900,
    ),
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    shape: const Border(bottom: BorderSide(color: divider, width: 1.5)),
  );
}
