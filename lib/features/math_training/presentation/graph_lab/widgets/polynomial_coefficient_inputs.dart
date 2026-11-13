import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/polynomial_graph_lab.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_chrome.dart';

/// 삼차·사차함수 연구소의 계수 직접 입력 칸.
///
/// - 정수·소수·분수(예: `-1/2`)를 받는다.
/// - 숫자가 아니거나 분모가 0이거나 범위를 벗어나면 안내 문구를 보여 주고 그래프는 직전 값을 지킨다.
/// - 첫 번째 칸(최고차항)은 0을 막는다.
/// - 위쪽 0.5 단위 버튼으로 값이 바뀌면 [values]가 바뀌고, 칸의 글자도 그 값으로 맞춘다.
class PolynomialCoefficientInputs extends StatefulWidget {
  const PolynomialCoefficientInputs({
    super.key,
    required this.labels,
    required this.values,
    required this.onChanged,
    required this.leadingZeroMessage,
  });

  /// 계수 이름. 높은 차수부터 (예: a, b, c, d).
  final List<String> labels;

  /// 지금 그래프가 쓰는 계수. [labels]와 같은 길이.
  final List<double> values;

  /// 올바른 값이 입력될 때마다 (칸 번호, 값).
  final void Function(int index, double value) onChanged;

  /// 최고차항 계수를 0으로 넣었을 때 보여 줄 안내.
  final String leadingZeroMessage;

  /// 칸에 보여 줄 글자. 키보드로 다시 칠 수 있게 ASCII 마이너스를 쓴다.
  static String formatValue(double v) =>
      graphLabExactNum(v).replaceAll('−', '-');

  @override
  State<PolynomialCoefficientInputs> createState() =>
      _PolynomialCoefficientInputsState();
}

class _PolynomialCoefficientInputsState
    extends State<PolynomialCoefficientInputs> {
  late List<TextEditingController> _controllers;
  late List<String?> _errors;

  @override
  void initState() {
    super.initState();
    _controllers = [
      for (final v in widget.values)
        TextEditingController(text: PolynomialCoefficientInputs.formatValue(v)),
    ];
    _errors = List<String?>.filled(widget.values.length, null);
  }

  @override
  void didUpdateWidget(covariant PolynomialCoefficientInputs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.values.length != widget.values.length) {
      for (final c in _controllers) {
        c.dispose();
      }
      _controllers = [
        for (final v in widget.values)
          TextEditingController(
            text: PolynomialCoefficientInputs.formatValue(v),
          ),
      ];
      _errors = List<String?>.filled(widget.values.length, null);
      return;
    }
    for (var i = 0; i < widget.values.length; i++) {
      if (oldWidget.values[i] == widget.values[i]) continue;
      final shown = parseGraphLabCoefficient(_controllers[i].text);
      if (shown.ok && (shown.value! - widget.values[i]).abs() < 1e-9) continue;
      _controllers[i].text = PolynomialCoefficientInputs.formatValue(
        widget.values[i],
      );
      _errors[i] = null;
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _onText(int index, String text) {
    final parsed = parseGraphLabCoefficient(
      text,
      mustBeNonZero: index == 0,
      zeroMessage: widget.leadingZeroMessage,
    );
    setState(() => _errors[index] = parsed.error);
    if (parsed.ok) widget.onChanged(index, parsed.value!);
  }

  Widget _field(int index) {
    final label = widget.labels[index];
    final error = _errors[index];
    final base = GraphLabChrome.ink;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );
    const errorColor = Color(0xFFFF8A80);
    return TextField(
      key: ValueKey('graph-lab-coef-input-$label'),
      controller: _controllers[index],
      onChanged: (t) => _onText(index, t),
      onSubmitted: (t) => _onText(index, t),
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      style: TextStyle(
        color: base,
        fontWeight: FontWeight.w800,
        fontSize: scaledFont(context, 14),
      ),
      decoration: InputDecoration(
        isDense: true,
        prefixText: '$label = ',
        prefixStyle: TextStyle(
          color: GraphLabChrome.curve,
          fontWeight: FontWeight.w900,
          fontSize: scaledFont(context, 13),
        ),
        errorText: error,
        errorMaxLines: 3,
        errorStyle: TextStyle(
          color: errorColor,
          fontWeight: FontWeight.w700,
          fontSize: scaledFont(context, 11.5),
          height: 1.25,
        ),
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.28),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        enabledBorder: border(GraphLabChrome.curve.withValues(alpha: 0.45)),
        focusedBorder: border(GraphLabChrome.curve, 1.6),
        errorBorder: border(errorColor.withValues(alpha: 0.85)),
        focusedErrorBorder: border(errorColor, 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < widget.labels.length; i += 2) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 8));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _field(i)),
            const SizedBox(width: 8),
            Expanded(
              child: i + 1 < widget.labels.length
                  ? _field(i + 1)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }
    return Column(
      key: const Key('graph-lab-coef-inputs'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '계수를 직접 입력해 보세요',
          style: TextStyle(
            color: GraphLabChrome.ink,
            fontSize: scaledFont(context, 12.5),
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '정수·소수·분수(예: -1/2)를 쓸 수 있어요. 위의 ＋ − 버튼과 값이 함께 움직여요.',
          style: GraphLabChrome.hintStyle(context),
        ),
        const SizedBox(height: 8),
        ...rows,
      ],
    );
  }
}
