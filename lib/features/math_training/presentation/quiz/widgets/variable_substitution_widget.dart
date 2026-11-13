import 'package:flutter/material.dart';

/// Phase 1 핵심 위젯: 문장 → 식 + 변수 대입 시각화 (고도화 버전)
/// - 식을 문자로 먼저 제시
/// - 초반 문제에서는 화살표 + 단계별로 대입 과정을 명확히 시각화
/// - 대입 완료 후 계산 단계까지 지원
class VariableSubstitutionWidget extends StatefulWidget {
  const VariableSubstitutionWidget({
    super.key,
    required this.expressionTemplate,
    required this.variableValues,
    required this.variableLabels,
    this.onSubstitutionComplete,
    this.enabled = true,
    this.isGuidedMode = true,
    this.showCalculationStep = true,
  });

  final String expressionTemplate;
  final Map<String, String> variableValues;   // 변수 심볼 → 숫자값 (예: 'n': '3')
  final Map<String, String> variableLabels;   // 변수 심볼 → 한국어 설명
  final ValueChanged<String>? onSubstitutionComplete;
  final bool enabled;
  final bool isGuidedMode;
  final bool showCalculationStep;

  @override
  State<VariableSubstitutionWidget> createState() => _VariableSubstitutionWidgetState();
}

class _VariableSubstitutionWidgetState extends State<VariableSubstitutionWidget> {
  final Map<String, String> _currentSubstitutions = {};
  String _currentExpression = '';

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    setState(() {
      _currentSubstitutions.clear();
      _currentExpression = widget.expressionTemplate;
    });
  }

  void _substitute(String variable) {
    if (!widget.enabled || _currentSubstitutions.containsKey(variable)) return;

    final value = widget.variableValues[variable] ?? '?';

    setState(() {
      _currentSubstitutions[variable] = value;

      // 치환된 식 갱신
      String newExpr = widget.expressionTemplate;
      _currentSubstitutions.forEach((key, val) {
        newExpr = newExpr.replaceAll(key, val);
      });
      _currentExpression = newExpr;

      // 모든 대입 완료 시
      if (_currentSubstitutions.length == widget.variableValues.length) {
        widget.onSubstitutionComplete?.call(_currentExpression);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final allSubstituted = _currentSubstitutions.length == widget.variableValues.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. 원본 식 (문자 버전)
        _buildSection(
          title: '① 식 (문자로 나타내기)',
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.blue.shade300, width: 1.5),
            ),
            child: Text(
              widget.expressionTemplate,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1565C0),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // 2. 대입할 값들 (화살표 인터랙션)
        _buildSection(
          title: widget.isGuidedMode 
              ? '② 아래 값을 하나씩 탭해서 대입해 보세요' 
              : '② 대입할 값',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.variableValues.keys.map((varSymbol) {
              final done = _currentSubstitutions.containsKey(varSymbol);
              final label = widget.variableLabels[varSymbol] ?? varSymbol;
              final val = widget.variableValues[varSymbol] ?? '';

              return GestureDetector(
                onTap: widget.enabled && !done ? () => _substitute(varSymbol) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: done ? Colors.green.shade100 : Colors.white,
                    border: Border.all(
                      color: done ? Colors.green.shade600 : Colors.orange.shade400,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: done ? null : [
                      BoxShadow(color: Colors.orange.withValues(alpha: 0.15), blurRadius: 4, offset: const Offset(0, 2))
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$label = ', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      Text(val, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      if (!done && widget.isGuidedMode)
                        const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Icon(Icons.arrow_forward, color: Colors.orange, size: 20),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 18),

        // 3. 대입 결과 식 (실시간 업데이트)
        _buildSection(
          title: '③ 대입 결과',
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: allSubstituted ? Colors.green.shade50 : Colors.grey.shade100,
              border: Border.all(
                color: allSubstituted ? Colors.green.shade600 : Colors.grey.shade400,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  allSubstituted ? '모든 대입 완료!' : '대입 진행 중...',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: allSubstituted ? Colors.green.shade800 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _currentExpression,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: allSubstituted ? Colors.green.shade900 : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),

        if (allSubstituted && widget.showCalculationStep) ...[
          const SizedBox(height: 16),
          _buildSection(
            title: '④ 이제 이 식의 값을 계산하세요',
            child: const Text(
              '위 식을 계산한 값을 구한 후, "정답 확인" 버튼을 눌러주세요.',
              style: TextStyle(fontSize: 14.5, height: 1.4),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.black87)),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}
