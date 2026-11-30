import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/domain/special_equation_answer.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_control_bar.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 필기 입력 3단 레이아웃: 필기판(상단) + 하단 컨트롤 바(인식·지우기·엔터·정답확인).
class HandwritingAnswerSurface extends StatefulWidget {
  const HandwritingAnswerSurface({
    super.key,
    required this.problemKey,
    required this.enabled,
    required this.onRecognized,
    this.sideSymbols = const [],
    this.onSideSymbol,
    this.showEnterButton = false,
    this.onEnterPressed,
    this.trailingActions,
    this.recognitionMode = InkRecognitionMode.math,
    this.strokeColor = Colors.white,
    this.onCleared,
    this.controlsOnTop = false,
    this.topLabel,
    this.topLabelColor,
    this.controlColor,
    this.showSpecialSolutionKeys = false,
    this.specialAnswerValue = '',
    this.onSpecialSolution,
  });

  final int problemKey;
  final bool enabled;
  final ValueChanged<String> onRecognized;
  final List<String> sideSymbols;
  final ValueChanged<String>? onSideSymbol;
  final bool showEnterButton;
  final VoidCallback? onEnterPressed;
  final Widget? trailingActions;
  final InkRecognitionMode recognitionMode;
  final Color strokeColor;
  final VoidCallback? onCleared;
  final bool controlsOnTop;
  final String? topLabel;
  final Color? topLabelColor;
  final Color? controlColor;
  final bool showSpecialSolutionKeys;
  final String specialAnswerValue;
  final ValueChanged<String>? onSpecialSolution;

  @override
  State<HandwritingAnswerSurface> createState() =>
      _HandwritingAnswerSurfaceState();
}

class _HandwritingAnswerSurfaceState extends State<HandwritingAnswerSurface> {
  final GlobalKey<AnswerInkPadState> _inkKey = GlobalKey<AnswerInkPadState>();

  void _notifyInkChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _recognize() async {
    await _inkKey.currentState?.recognizeNow();
    _notifyInkChanged();
  }

  void _clear() {
    _inkKey.currentState?.clear();
    widget.onCleared?.call();
    _notifyInkChanged();
  }

  @override
  Widget build(BuildContext context) {
    final ink = _inkKey.currentState;
    final barHeight = AnswerInkControlBar.barHeight(
      context,
      hasTrailing: widget.trailingActions != null,
    );

    final inkPad = AnswerInkPad(
      key: _inkKey,
      enabled: widget.enabled,
      expand: true,
      hideHeaderBar: true,
      sideSymbols: widget.sideSymbols,
      onSideSymbol: widget.onSideSymbol,
      onRecognized: widget.onRecognized,
      onInkChanged: _notifyInkChanged,
      recognitionMode: widget.recognitionMode,
      strokeColor: widget.strokeColor,
    );

    Widget controlTop() => SizedBox(
      height: 40.0,
      child: _CompactInkControlRow(
        label: widget.topLabel,
        labelColor: widget.topLabelColor,
        controlColor: widget.controlColor,
        recognizing: ink?.recognizing ?? false,
        hasInk: ink?.hasInk ?? false,
        enabled: widget.enabled,
        onRecognize: _recognize,
        onClear: _clear,
      ),
    );

    Widget controlBottom() => AnswerInkControlBar(
      recognizing: ink?.recognizing ?? false,
      hasInk: ink?.hasInk ?? false,
      enabled: widget.enabled,
      onRecognize: _recognize,
      onClear: _clear,
      showEnterButton: widget.showEnterButton,
      onEnterPressed: widget.onEnterPressed,
      trailing: widget.trailingActions,
    );

    Widget specialRow() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: _SpecialSolutionButtonRow(
        enabled: widget.enabled,
        value: widget.specialAnswerValue,
        onSelected: (token) {
          final next = widget.specialAnswerValue == token ? '' : token;
          widget.onSpecialSolution?.call(next);
        },
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // 특수해 버튼이 있는 단원만 캔버스를 Expanded로 줄여
        // 인식·지우기·정답확인 줄이 넘치지 않게 한다.
        if (widget.showSpecialSolutionKeys) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.controlsOnTop) controlTop(),
              Expanded(child: inkPad),
              specialRow(),
              if (!widget.controlsOnTop) controlBottom(),
            ],
          );
        }

        final topControlHeight = widget.controlsOnTop ? 40.0 : barHeight;
        final padHeight = (constraints.maxHeight - topControlHeight).clamp(
          48.0,
          4000.0,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.controlsOnTop)
              SizedBox(
                height: topControlHeight,
                child: _CompactInkControlRow(
                  label: widget.topLabel,
                  labelColor: widget.topLabelColor,
                  controlColor: widget.controlColor,
                  recognizing: ink?.recognizing ?? false,
                  hasInk: ink?.hasInk ?? false,
                  enabled: widget.enabled,
                  onRecognize: _recognize,
                  onClear: _clear,
                ),
              ),
            SizedBox(height: padHeight, child: inkPad),
            if (!widget.controlsOnTop)
              AnswerInkControlBar(
                recognizing: ink?.recognizing ?? false,
                hasInk: ink?.hasInk ?? false,
                enabled: widget.enabled,
                onRecognize: _recognize,
                onClear: _clear,
                showEnterButton: widget.showEnterButton,
                onEnterPressed: widget.onEnterPressed,
                trailing: widget.trailingActions,
              ),
          ],
        );
      },
    );
  }
}

class _CompactInkControlRow extends StatelessWidget {
  const _CompactInkControlRow({
    required this.label,
    required this.labelColor,
    required this.controlColor,
    required this.recognizing,
    required this.hasInk,
    required this.enabled,
    required this.onRecognize,
    required this.onClear,
  });

  final String? label;
  final Color? labelColor;
  final Color? controlColor;
  final bool recognizing;
  final bool hasInk;
  final bool enabled;
  final VoidCallback onRecognize;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = controlColor ?? Colors.white70;
    final buttonStyle = OutlinedButton.styleFrom(
      foregroundColor: ink,
      side: BorderSide(color: ink.withValues(alpha: 0.45)),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      minimumSize: const Size(0, 34),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
    );

    return Row(
      children: [
        if (label != null)
          Expanded(
            child: Text(
              label!,
              style: TextStyle(
                color: labelColor ?? ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          )
        else
          const Spacer(),
        OutlinedButton.icon(
          onPressed: enabled && hasInk && !recognizing ? onRecognize : null,
          icon: recognizing
              ? SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ink,
                  ),
                )
              : const Icon(Icons.text_fields, size: 16),
          label: Text(
            recognizing ? l10n.answerInkRecognizing : l10n.answerRecognize,
          ),
          style: buttonStyle,
        ),
        const SizedBox(width: 6),
        OutlinedButton.icon(
          onPressed: enabled && hasInk ? onClear : null,
          icon: const Icon(Icons.delete_outline, size: 16),
          label: Text(l10n.answerInkClear),
          style: buttonStyle,
        ),
      ],
    );
  }
}

class _SpecialSolutionButtonRow extends StatelessWidget {
  const _SpecialSolutionButtonRow({
    required this.enabled,
    required this.value,
    required this.onSelected,
  });

  final bool enabled;
  final String value;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget button(String token, String label) {
      final selected = parseSpecialEquationAnswer(value) ==
          parseSpecialEquationAnswer(token);
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Material(
            color: !enabled
                ? Colors.white10
                : selected
                ? Colors.amber.withValues(alpha: 0.3)
                : Colors.white12,
            borderRadius: BorderRadius.circular(6),
            child: InkWell(
              onTap: enabled ? () => onSelected(token) : null,
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 28,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        button(kNoSolutionToken, kNoSolutionLabel),
        button(kInfiniteSolutionsToken, kInfiniteSolutionsLabel),
      ],
    );
  }
}
