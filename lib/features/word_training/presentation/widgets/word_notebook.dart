import 'package:flutter/material.dart';
import 'package:morpheusmath/templates/response/paper_tokens.dart';

/// Shared paper colors with a subtle ruled page for the vocabulary lesson.
class WordNotebook extends StatelessWidget {
  const WordNotebook({super.key, required this.child});

  final Widget child;
  static const goldInk = Color(0xFF755007);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: PaperTheme.of(context, accent: PaperTokens.socialAccent),
      child: CustomPaint(painter: const _NotebookRules(), child: child),
    );
  }

  static bool active(BuildContext context) =>
      context.findAncestorWidgetOfExactType<WordNotebook>() != null;
}

class _NotebookRules extends CustomPainter {
  const _NotebookRules();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = PaperTokens.bg);
    final line = Paint()..color = PaperTokens.divider;
    for (var y = 28.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(covariant _NotebookRules oldDelegate) => false;
}
