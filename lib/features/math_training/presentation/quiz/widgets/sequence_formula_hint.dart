import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 연습장 상단에 표시하는 수열 풀이 기본 공식
class SequenceFormulaHint extends StatelessWidget {
  const SequenceFormulaHint({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scale = layoutScale(context);
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: scaledSpacing(context, 6)),
      padding: EdgeInsets.symmetric(
        horizontal: scaledSpacing(context, 10),
        vertical: scaledSpacing(context, 8),
      ),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.amber.shade100,
          fontSize: 12 * scale,
          height: 1.45,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
