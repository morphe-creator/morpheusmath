import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

class ChalkboardFrame extends StatelessWidget {
  const ChalkboardFrame({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final inset = padding ?? EdgeInsets.all(scaledSpacing(context, 10));
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2F4F3E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF6B4C2A), width: 6),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(padding: inset, child: child),
    );
  }
}
