import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// 초등=초록, 중등=노랑, 고등=핑크
extension GradeBandTheme on GradeBand {
  Color get zoneColor => switch (this) {
    GradeBand.elementary => const Color(0xFFC8E6C9),
    GradeBand.middle => const Color(0xFFFFF9C4),
    GradeBand.high => const Color(0xFFF8BBD0),
  };

  Color get accentColor => switch (this) {
    GradeBand.elementary => const Color(0xFF388E3C),
    GradeBand.middle => const Color(0xFFF9A825),
    GradeBand.high => const Color(0xFFE91E63),
  };

  Color get dialogBackground => zoneColor.withValues(alpha: 0.97);

  Color get dialogBorder => accentColor.withValues(alpha: 0.55);

  Color get chipSelectedColor => accentColor.withValues(alpha: 0.28);

  Color get chipBorderColor => accentColor.withValues(alpha: 0.45);
}
