import 'package:flutter/material.dart';

/// 절차적 시각 위젯: 받아올림/받아내림 시각화 (덧셈/뺄셈)
/// - 표준 핸드폰에서 과도한 슬라이딩 발생 최소화
/// - 개념 설명 + 간단한 인터랙션만 제공
/// - 정답 입력 자체는 방해하지 않음 (선택적 표시)
class CarryingVisualizer extends StatefulWidget {
  const CarryingVisualizer({
    super.key,
    required this.a,
    required this.b,
    this.isAddition = true,
    this.onStepComplete,
    this.enabled = true,
    this.compact = true,
    this.showFullSteps = true,           // 암산력 강화용: 단계별 보기 여부
    this.fadeOutVisual = false,          // 후반 레벨용: 시각 지원을 점차 줄임
  });

  final int a;
  final int b;
  final bool isAddition;
  final VoidCallback? onStepComplete;
  final bool enabled;
  final bool compact;
  final bool showFullSteps;
  final bool fadeOutVisual;

  @override
  State<CarryingVisualizer> createState() => _CarryingVisualizerState();
}

class _CarryingVisualizerState extends State<CarryingVisualizer> {
  int _currentStep = 0;
  final List<String> _steps = [];

  @override
  void initState() {
    super.initState();
    _generateSteps();
  }

  void _generateSteps() {
    _steps.clear();
    final result = widget.isAddition ? widget.a + widget.b : widget.a - widget.b;

    _steps.add('계산: ${widget.a} ${widget.isAddition ? '+' : '-'} ${widget.b}');
    _steps.add('결과: $result');

    // 실제 받아올림/내림 설명은 간단히
    if (widget.isAddition) {
      _steps.add('일의 자리부터 계산하며 받아올림 확인');
    } else {
      _steps.add('일의 자리부터 계산하며 받아내림 확인');
    }
  }

  void _nextStep() {
    if (!widget.enabled || _currentStep >= _steps.length - 1) return;
    setState(() {
      _currentStep++;
    });
    if (_currentStep == _steps.length - 1) {
      widget.onStepComplete?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDone = _currentStep >= _steps.length - 1;

    // fadeOutVisual이 true면 후반 단계에서 시각을 점점 흐리게 처리
    final visualOpacity = widget.fadeOutVisual
        ? (1.0 - (_currentStep / (_steps.length + 1))).clamp(0.3, 1.0)
        : 1.0;

    return Opacity(
      opacity: visualOpacity,
      child: Container(
        padding: EdgeInsets.all(widget.compact ? 8 : 12),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.amber.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.isAddition ? '받아올림 과정' : '받아내림 과정',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 6),
            if (widget.showFullSteps || _currentStep == 0)
              Text(
                _steps[_currentStep],
                style: TextStyle(
                  fontSize: widget.compact ? 14 : 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            const SizedBox(height: 8),
            if (!isDone && widget.enabled)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _nextStep,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: const Size(0, 28),
                  ),
                  child: const Text('다음 단계', style: TextStyle(fontSize: 12)),
                ),
              ),
            if (isDone)
              const Text(
                '이제 시각 없이 계산해 보세요!',
                style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.w600),
              ),
          ],
        ),
      ),
    );
  }
}
