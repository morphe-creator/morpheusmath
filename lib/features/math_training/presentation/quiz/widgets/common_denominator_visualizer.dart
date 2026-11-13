import 'package:flutter/material.dart';

/// 절차적 시각 위젯: 통분 과정 시각화 (분수 덧셈/뺄셈)
/// - 컴팩트 디자인 (표준 폰 슬라이딩 최소화)
/// - 개념 설명 중심, 입력 방해 최소
class CommonDenominatorVisualizer extends StatefulWidget {
  const CommonDenominatorVisualizer({
    super.key,
    required this.num1,
    required this.den1,
    required this.num2,
    required this.den2,
    this.onComplete,
    this.enabled = true,
    this.compact = true,
  });

  final int num1, den1;
  final int num2, den2;
  final VoidCallback? onComplete;
  final bool enabled;
  final bool compact;

  @override
  State<CommonDenominatorVisualizer> createState() => _CommonDenominatorVisualizerState();
}

class _CommonDenominatorVisualizerState extends State<CommonDenominatorVisualizer> {
  int _step = 0;

  int get lcm => _lcm(widget.den1, widget.den2);

  int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);
  int _lcm(int a, int b) => (a * b) ~/ _gcd(a, b);

  void _next() {
    if (!widget.enabled) return;
    setState(() => _step++);
    if (_step >= 2) widget.onComplete?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isDone = _step >= 2;

    return Container(
      padding: EdgeInsets.all(widget.compact ? 8 : 10),
      decoration: BoxDecoration(
        color: Colors.purple.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.purple.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('통분 과정', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          if (_step == 0)
            Text('분모의 최소공배수를 찾습니다.\n${widget.den1}과 ${widget.den2}의 최소공배수 = $lcm',
                style: const TextStyle(fontSize: 13)),
          if (_step >= 1)
            Text('${widget.num1}/${widget.den1} = ${widget.num1 * (lcm ~/ widget.den1)}/$lcm',
                style: const TextStyle(fontSize: 13)),
          if (_step >= 2)
            Text('${widget.num2}/${widget.den2} = ${widget.num2 * (lcm ~/ widget.den2)}/$lcm',
                style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 6),
          if (!isDone && widget.enabled)
            TextButton(
              onPressed: _next,
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), minimumSize: const Size(0, 26)),
              child: const Text('다음', style: TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }
}
