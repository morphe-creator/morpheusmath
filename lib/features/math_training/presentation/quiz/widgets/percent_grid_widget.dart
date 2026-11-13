import 'package:flutter/material.dart';

/// 백분율 개념 익히기용 100칸(10×10) 그리드 색칠 위젯
/// - 하나씩 터치할 때마다 한 칸씩 채워짐 (FractionShadingWidget과 동일한 상호작용)
/// - 별도 제출 흐름 (파란 AnswerConfirmButton)만 사용
/// - E-PCT-01 등에서 "몇 %인지 색칠로 나타내 보세요" 형태로 활용
class PercentGridWidget extends StatefulWidget {
  const PercentGridWidget({
    super.key,
    required this.targetPercent, // 0~100 정수
    this.onShadedChanged,
    this.enabled = true,
    this.showTargetLabel = true,
  });

  final int targetPercent;
  final ValueChanged<int>? onShadedChanged;
  final bool enabled;
  final bool showTargetLabel;

  @override
  State<PercentGridWidget> createState() => _PercentGridWidgetState();
}

class _PercentGridWidgetState extends State<PercentGridWidget> {
  final Set<int> _shaded = {}; // 0~99

  @override
  void initState() {
    super.initState();
    _shaded.clear();
  }

  @override
  void didUpdateWidget(covariant PercentGridWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetPercent != widget.targetPercent) {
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
        _shaded.add(index);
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
    final isExact = current == widget.targetPercent;
    final screenW = MediaQuery.sizeOf(context).width;
    final cellSize = (screenW * 0.032).clamp(14.0, 22.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 큰 퍼센트 표시
        Text(
          '${widget.targetPercent}%',
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1565C0),
          ),
        ),
        const SizedBox(height: 8),

        // 10×10 그리드
        Container(
          width: cellSize * 10 + 18,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black54, width: 2),
            borderRadius: BorderRadius.circular(6),
            color: Colors.white,
          ),
          child: Wrap(
            spacing: 1.5,
            runSpacing: 1.5,
            children: List.generate(100, (i) {
              final shaded = _shaded.contains(i);
              return GestureDetector(
                onTap: () => _toggle(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 80),
                  width: cellSize,
                  height: cellSize,
                  decoration: BoxDecoration(
                    color: shaded ? const Color(0xFF4FC3F7) : Colors.white,
                    border: Border.all(
                      color: shaded ? const Color(0xFF0288D1) : Colors.black26,
                      width: shaded ? 1.5 : 1,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        const SizedBox(height: 8),

        // 상태 표시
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
                '현재 $current 칸  /  목표 ${widget.targetPercent} 칸',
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
                  ? '완벽! 정확히 ${widget.targetPercent}%를 색칠했어요.'
                  : '목표 ${widget.targetPercent}%에 맞게 칸을 채워 보세요.',
              style: TextStyle(
                fontSize: 13,
                color: isExact ? Colors.green.shade700 : Colors.black54,
              ),
            ),
          ),
      ],
    );
  }
}
