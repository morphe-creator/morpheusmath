import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 분수 개념 익히기용 시각적 색칠 위젯 (별도 제출 흐름 전용)
/// - 5개(또는 N개) 빈 칸을 하나씩 터치하며 정확히 numerator만큼 채움.
/// - 각 칸 개별 탭으로 토글 (채우기/지우기) → "의미 있는" 상호작용.
/// - bar(기본), pizza, rectangle 스타일 지원.
/// - onShadedChanged로 현재 채워진 개수 실시간 전달.
/// - 정답 확인은 반드시 외부 AnswerConfirmButton(파란색)으로만.
class FractionShadingWidget extends StatefulWidget {
  const FractionShadingWidget({
    super.key,
    required this.numerator,
    required this.denominator,
    this.style = FractionVisualStyle.bar,
    this.onShadedChanged,
    this.enabled = true,
    this.showTargetLabel = true,
  });

  final int numerator;
  final int denominator;
  final FractionVisualStyle style;
  final ValueChanged<int>? onShadedChanged;
  final bool enabled;
  final bool showTargetLabel;

  @override
  State<FractionShadingWidget> createState() => _FractionShadingWidgetState();
}

class _FractionShadingWidgetState extends State<FractionShadingWidget> {
  // shaded indices (0-based). Toggle 방식으로 정확히 N개 선택하게 학습.
  final Set<int> _shaded = {};

  @override
  void initState() {
    super.initState();
    _shaded.clear();
  }

  @override
  void didUpdateWidget(covariant FractionShadingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.numerator != widget.numerator ||
        oldWidget.denominator != widget.denominator) {
      _shaded.clear();
      widget.onShadedChanged?.call(0);
    }
  }

  void _toggle(int index) {
    if (!widget.enabled) return;
    setState(() {
      if (_shaded.contains(index)) {
        _shaded.remove(index);
      } else {
        // numerator를 초과하지 않게 하려면 주석 해제 (학습 목적상 제한 두는 게 더 좋을 수 있음)
        // if (_shaded.length < widget.numerator) {
        _shaded.add(index);
        // }
      }
    });
    widget.onShadedChanged?.call(_shaded.length);
  }

  void _reset() {
    if (!widget.enabled) return;
    setState(() {
      _shaded.clear();
    });
    widget.onShadedChanged?.call(0);
  }

  @override
  Widget build(BuildContext context) {
    final current = _shaded.length;
    final isExact = current == widget.numerator;
    final targetLabel = '${widget.numerator}/${widget.denominator}';
    final screenW = MediaQuery.sizeOf(context).width;
    final cellSize = (screenW * 0.048).clamp(28.0, 52.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 큰 분수 표시
        Text(
          targetLabel,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1565C0),
          ),
        ),
        const SizedBox(height: 10),

        // 스타일별 시각 영역
        _buildVisualArea(cellSize),

        const SizedBox(height: 10),

        // 상태 표시 (항상)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isExact ? Colors.green.shade100 : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isExact ? Colors.green : Colors.orange,
                  width: 1.5,
                ),
              ),
              child: Text(
                '현재 $current 칸  /  목표 ${widget.numerator} 칸',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isExact ? Colors.green.shade800 : Colors.black87,
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (widget.enabled)
              TextButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('초기화', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.black54,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                ),
              ),
          ],
        ),

        if (widget.showTargetLabel && current > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              isExact
                  ? '완벽! 정확히 ${widget.numerator}칸을 채웠어요.'
                  : '목표에 맞게 ${widget.numerator}칸을 선택해 보세요.',
              style: TextStyle(
                fontSize: 13,
                color: isExact ? Colors.green.shade700 : Colors.black54,
              ),
            ),
          ),
        if (!widget.enabled)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text('문제 확인 중...', style: TextStyle(fontSize: 12, color: Colors.black38)),
          ),
      ],
    );
  }

  Widget _buildVisualArea(double cellSize) {
    switch (widget.style) {
      case FractionVisualStyle.pizza:
        return _buildPizzaVisual(cellSize * 1.8);
      case FractionVisualStyle.rectangle:
        return _buildRectangleVisual(cellSize);
      case FractionVisualStyle.bar:
        return _buildBarVisual(cellSize);
    }
  }

  Widget _buildBarVisual(double cellSize) {
    final d = widget.denominator;
    final spacing = (cellSize * 0.12).clamp(2.0, 6.0);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: spacing,
      runSpacing: spacing,
      children: List.generate(d, (i) {
        final shaded = _shaded.contains(i);
        return GestureDetector(
          onTap: () => _toggle(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: cellSize,
            height: cellSize * 0.72,
            decoration: BoxDecoration(
              color: shaded ? const Color(0xFFFFB74D) : Colors.white,
              border: Border.all(
                color: shaded ? const Color(0xFFE65100) : Colors.black45,
                width: shaded ? 2.5 : 2,
              ),
              borderRadius: BorderRadius.circular(5),
              boxShadow: shaded
                  ? [BoxShadow(color: Colors.orange.withValues(alpha: 0.3), blurRadius: 3, offset: const Offset(0, 1))]
                  : null,
            ),
            child: Center(
              child: Text(
                '${i + 1}',
                style: TextStyle(
                  fontSize: cellSize * 0.38,
                  fontWeight: FontWeight.bold,
                  color: shaded ? Colors.black87 : Colors.black38,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildRectangleVisual(double cellSize) {
    // 세로로 쌓인 직사각형 바 (분수 막대 모델)
    final d = widget.denominator;
    final h = cellSize * 0.65;
    return Container(
      width: cellSize * 2.6,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black54, width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(d, (i) {
          final shaded = _shaded.contains(i);
          return GestureDetector(
            onTap: () => _toggle(i),
            child: Container(
              height: h,
              decoration: BoxDecoration(
                color: shaded ? const Color(0xFFFFB74D) : Colors.white,
                border: Border(
                  bottom: i < d - 1
                      ? const BorderSide(color: Colors.black38, width: 1)
                      : BorderSide.none,
                ),
              ),
              child: Center(
                child: Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    color: shaded ? Colors.black87 : Colors.black38,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPizzaVisual(double diameter) {
    // 간단한 원 + 섹터 (CustomPaint + tap angle 계산으로 토글)
    return GestureDetector(
      onTapDown: (details) {
        if (!widget.enabled) return;
        final box = context.findRenderObject() as RenderBox?;
        if (box == null) return;
        final local = box.globalToLocal(details.globalPosition);
        // 대략 중앙 기준 angle 계산 (widget 자체가 center에 있으므로 보정 필요)
        // 여기서는 단순화: 전체를 다시 그리는 대신, 별도 painter에 hit 테스트 위임
        _handlePizzaTap(local, diameter);
      },
      child: CustomPaint(
        size: Size(diameter, diameter),
        painter: _PizzaPainter(
          denominator: widget.denominator,
          shaded: _shaded,
        ),
      ),
    );
  }

  void _handlePizzaTap(Offset local, double diameter) {
    // widget의 위치를 정확히 알기 어려우므로 대략 중앙 가정 + 반경 계산
    final center = Offset(diameter / 2, diameter / 2);
    final dx = local.dx - center.dx;
    final dy = local.dy - center.dy;
    final dist = dx * dx + dy * dy;
    final radius = diameter / 2;
    if (dist > radius * radius * 1.1) return; // 바깥 클릭 무시

    final angle = (dy == 0 && dx == 0) ? 0.0 : (math.atan2(dy, dx) + math.pi * 2) % (math.pi * 2);
    final slice = 2 * math.pi / widget.denominator;
    final idx = (angle / slice).floor().clamp(0, widget.denominator - 1);

    _toggle(idx);
  }
}

class _PizzaPainter extends CustomPainter {
  _PizzaPainter({required this.denominator, required this.shaded});

  final int denominator;
  final Set<int> shaded;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 * 0.92;
    final slice = 2 * 3.14159265 / denominator;

    for (int i = 0; i < denominator; i++) {
      final start = i * slice - math.pi / 2;
      final isShaded = shaded.contains(i);

      final paint = Paint()
        ..color = isShaded ? const Color(0xFFFFB74D) : Colors.white
        ..style = PaintingStyle.fill;

      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(
          Rect.fromCircle(center: center, radius: radius),
          start,
          slice,
          false,
        )
        ..close();

      canvas.drawPath(path, paint);

      // 테두리
      final borderPaint = Paint()
        ..color = Colors.black54
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawPath(path, borderPaint);

      // 번호 (가운데 근처)
      final mid = start + slice / 2;
      final tx = center.dx + radius * 0.58 * math.cos(mid);
      final ty = center.dy + radius * 0.58 * math.sin(mid);
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isShaded ? Colors.black87 : Colors.black45,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(tx - textPainter.width / 2, ty - textPainter.height / 2));
    }

    // 외곽 원
    final outer = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(center, radius, outer);
  }

  @override
  bool shouldRepaint(covariant _PizzaPainter oldDelegate) =>
      oldDelegate.shaded != shaded || oldDelegate.denominator != denominator;
}
