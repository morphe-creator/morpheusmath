import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 그래프 연구소 전용 색. 과학 실험소의 LabChrome은 바꾸지 않는다.
class GraphLabChrome {
  static const plot = Color(0xFF0C1428);
  static const card = Color(0xE6101830);
  static const ink = Color(0xFFE7F4FF);
  static const inkDim = Color(0xFFB7D0E2);
  static const curve = Color(0xFF80DEEA);
  static const ghost = Color(0xFFFFD54F);
  static const inverse = Color(0xFFCE93D8);
  static const mirror = Color(0xFFF48FB1);

  /// 삼차·사차함수에서 겹쳐 그리는 도함수 곡선과 극대·극소 점의 색.
  static const derivative = Color(0xFFFF8A65);
  static const extremum = Color(0xFFFF5252);
  static const accent = Color(0xFF127A96);

  static BoxDecoration panel() => BoxDecoration(
    color: const Color(0xCC10182E),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: curve.withValues(alpha: 0.32)),
  );

  static BoxDecoration plotFrame() => BoxDecoration(
    color: plot,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: curve.withValues(alpha: 0.38)),
  );

  static TextStyle hintStyle(BuildContext context) => TextStyle(
    color: inkDim,
    fontSize: scaledFont(context, 12.5),
    fontWeight: FontWeight.w600,
    height: 1.35,
  );
}

class GraphLabAccentButton extends StatelessWidget {
  const GraphLabAccentButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: GraphLabChrome.accent,
        disabledBackgroundColor: GraphLabChrome.accent.withValues(alpha: 0.35),
        foregroundColor: GraphLabChrome.ink,
        elevation: 0,
        minimumSize: const Size.fromHeight(46),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: TextStyle(
          fontSize: scaledFont(context, 15),
          fontWeight: FontWeight.w900,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

class GraphLabOutlinedButton extends StatelessWidget {
  const GraphLabOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: GraphLabChrome.ink,
        disabledForegroundColor: GraphLabChrome.ink.withValues(alpha: 0.4),
        minimumSize: const Size.fromHeight(44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        textStyle: TextStyle(
          fontSize: scaledFont(context, 15),
          fontWeight: FontWeight.w800,
        ),
        side: BorderSide(
          color: onPressed == null
              ? GraphLabChrome.curve.withValues(alpha: 0.22)
              : GraphLabChrome.curve.withValues(alpha: 0.8),
          width: 1.4,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
