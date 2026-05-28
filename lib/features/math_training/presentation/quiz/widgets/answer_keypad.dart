import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/domain/intercept_answer.dart';
import 'package:morpheusmath/features/math_training/domain/linear_equation_answer.dart';
import 'package:morpheusmath/features/math_training/domain/remainder_answer.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart';
import 'package:morpheusmath/features/math_training/domain/xy_pair_answer.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class AnswerKeypad extends StatelessWidget {
  const AnswerKeypad({
    super.key,
    required this.value,
    required this.onChanged,
    this.extraSymbols = const [],
    this.enabled = true,
    this.showRemainderHint = false,
    this.showValueDisplay = true,
    this.maxHeight,
    this.sequentialRemainder = false,
    this.remainderInput,
    this.onRemainderChanged,
    this.sequentialA1d = false,
    this.sequenceA1dInput,
    this.onSequenceA1dChanged,
    this.onSequenceA1dConfirm,
    this.sequentialSumEven = false,
    this.sequenceSumEvenInput,
    this.onSequenceSumEvenChanged,
    this.expectedSumEven,
    this.sequentialIntercept = false,
    this.interceptInput,
    this.onInterceptChanged,
    this.interceptSingleAskX,
    this.showInterceptHint = false,
    this.sequentialLinearEquation = false,
    this.linearEquationInput,
    this.onLinearEquationChanged,
    this.sequentialXYPair = false,
    this.xyPairInput,
    this.onXYPairChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final List<String> extraSymbols;
  final bool enabled;
  final bool showRemainderHint;
  final bool showValueDisplay;
  final double? maxHeight;

  /// 몫 → R → 나머지 순차 입력
  final bool sequentialRemainder;
  final RemainderAnswerInput? remainderInput;
  final ValueChanged<RemainderAnswerInput>? onRemainderChanged;

  /// a₁ → d 순차 입력 (등차수열 3·6)
  final bool sequentialA1d;
  final SequenceA1dAnswerInput? sequenceA1dInput;
  final ValueChanged<SequenceA1dAnswerInput>? onSequenceA1dChanged;
  final VoidCallback? onSequenceA1dConfirm;

  /// 처음+마지막 → 개수 → 합 순차 입력 (등차수열 7)
  final bool sequentialSumEven;
  final SequenceSumEvenAnswerInput? sequenceSumEvenInput;
  final ValueChanged<SequenceSumEvenAnswerInput>? onSequenceSumEvenChanged;
  final SumEvenExpected? expectedSumEven;

  /// x절편 → , → y절편 순차 입력
  final bool sequentialIntercept;
  final InterceptAnswerInput? interceptInput;
  final ValueChanged<InterceptAnswerInput>? onInterceptChanged;
  final bool? interceptSingleAskX;
  final bool showInterceptHint;

  final bool sequentialLinearEquation;
  final LinearEquationAnswerInput? linearEquationInput;
  final ValueChanged<LinearEquationAnswerInput>? onLinearEquationChanged;

  /// x → y 순차 입력 (연립방정식 등)
  final bool sequentialXYPair;
  final XYPairAnswerInput? xyPairInput;
  final ValueChanged<XYPairAnswerInput>? onXYPairChanged;

  static const _layoutPaddingGuard = 13.0;

  void _append(String token) {
    if (!enabled) return;

    if (sequentialLinearEquation &&
        linearEquationInput != null &&
        onLinearEquationChanged != null) {
      final next = linearEquationInput!.copy();
      if (token == ',') {
        next.advanceToB();
      } else if (token == 'C') {
        next.clear();
      } else if (token == '-') {
        next.appendToken('-');
      } else if (RegExp(r'^[\d/]$').hasMatch(token)) {
        next.appendToken(token);
      } else {
        return;
      }
      onLinearEquationChanged!(next);
      return;
    }

    if (sequentialXYPair &&
        xyPairInput != null &&
        onXYPairChanged != null) {
      final next = xyPairInput!.copy();
      if (token == ',') {
        next.advanceToY();
      } else if (token == 'C') {
        next.clear();
      } else if (token == '-') {
        next.appendToken('-');
      } else if (RegExp(r'^[\d/]$').hasMatch(token)) {
        next.appendToken(token);
      } else {
        return;
      }
      onXYPairChanged!(next);
      return;
    }

    if (sequentialIntercept &&
        interceptInput != null &&
        onInterceptChanged != null) {
      final next = interceptInput!.copy();
      if (interceptSingleAskX != null) {
        if (token == 'C') {
          next.clear();
        } else if (token == '-') {
          if (interceptSingleAskX!) {
            next.x = InterceptAnswerInput.flipSign(next.x);
          } else {
            next.y = InterceptAnswerInput.flipSign(next.y);
          }
        } else if (RegExp(r'^\d$').hasMatch(token)) {
          if (interceptSingleAskX!) {
            next.x += token;
          } else {
            next.y += token;
          }
        } else {
          return;
        }
      } else if (token == ',') {
        next.advanceToY();
      } else if (token == 'C') {
        next.clear();
      } else if (token == '-') {
        next.toggleSign();
      } else if (RegExp(r'^\d$').hasMatch(token)) {
        next.appendDigit(token);
      } else {
        return;
      }
      onInterceptChanged!(next);
      return;
    }

    if (sequentialRemainder && remainderInput != null && onRemainderChanged != null) {
      final next = remainderInput!.copy();
      if (token == 'R') {
        next.advanceToRemainder();
      } else if (token == 'C') {
        next.clear();
      } else if (RegExp(r'^\d$').hasMatch(token)) {
        next.appendDigit(token);
      } else {
        return;
      }
      onRemainderChanged!(next);
      return;
    }

    if (sequentialA1d &&
        sequenceA1dInput != null &&
        onSequenceA1dChanged != null) {
      final next = sequenceA1dInput!.copy();
      if (token == 'C') {
        next.clear();
      } else if (token == '-') {
        next.toggleSign();
      } else if (RegExp(r'^\d$').hasMatch(token)) {
        next.appendDigit(token);
      } else {
        return;
      }
      onSequenceA1dChanged!(next);
      return;
    }

    if (sequentialSumEven &&
        sequenceSumEvenInput != null &&
        onSequenceSumEvenChanged != null) {
      final next = sequenceSumEvenInput!.copy();
      if (token == 'C') {
        next.clear();
      } else if (RegExp(r'^\d$').hasMatch(token)) {
        next.appendDigit(token);
      } else {
        return;
      }
      onSequenceSumEvenChanged!(next);
      return;
    }

    if (token == 'C') {
      onChanged('');
    } else {
      onChanged(value + token);
    }
  }

  void _backspace() {
    if (!enabled) return;

    if (sequentialLinearEquation &&
        linearEquationInput != null &&
        onLinearEquationChanged != null) {
      final next = linearEquationInput!.copy();
      next.backspace();
      onLinearEquationChanged!(next);
      return;
    }

    if (sequentialXYPair &&
        xyPairInput != null &&
        onXYPairChanged != null) {
      final next = xyPairInput!.copy();
      next.backspace();
      onXYPairChanged!(next);
      return;
    }

    if (sequentialIntercept &&
        interceptInput != null &&
        onInterceptChanged != null) {
      final next = interceptInput!.copy();
      if (interceptSingleAskX != null) {
        if (interceptSingleAskX!) {
          if (next.x.isNotEmpty) {
            next.x = next.x.substring(0, next.x.length - 1);
          }
        } else if (next.y.isNotEmpty) {
          next.y = next.y.substring(0, next.y.length - 1);
        }
      } else {
        next.backspace();
      }
      onInterceptChanged!(next);
      return;
    }

    if (sequentialRemainder && remainderInput != null && onRemainderChanged != null) {
      final next = remainderInput!.copy();
      next.backspace();
      onRemainderChanged!(next);
      return;
    }

    if (sequentialA1d &&
        sequenceA1dInput != null &&
        onSequenceA1dChanged != null) {
      final next = sequenceA1dInput!.copy();
      next.backspace();
      onSequenceA1dChanged!(next);
      return;
    }

    if (sequentialSumEven &&
        sequenceSumEvenInput != null &&
        onSequenceSumEvenChanged != null) {
      final next = sequenceSumEvenInput!.copy();
      next.backspace();
      onSequenceSumEvenChanged!(next);
      return;
    }

    if (value.isEmpty) return;
    onChanged(value.substring(0, value.length - 1));
  }

  String get _displayValue {
    if (sequentialLinearEquation && linearEquationInput != null) {
      final mv = linearEquationInput!.m.isEmpty ? '?' : linearEquationInput!.m;
      final bv = linearEquationInput!.b.isEmpty ? '?' : linearEquationInput!.b;
      return 'm=$mv ··· b=$bv';
    }
    if (sequentialXYPair && xyPairInput != null) {
      final xv = xyPairInput!.x.isEmpty ? '?' : xyPairInput!.x;
      final yv = xyPairInput!.y.isEmpty ? '?' : xyPairInput!.y;
      return 'x=$xv ··· y=$yv';
    }
    if (sequentialIntercept && interceptInput != null) {
      if (interceptSingleAskX != null) {
        if (interceptSingleAskX!) {
          final xv = interceptInput!.x.isEmpty ? '?' : interceptInput!.x;
          return 'x=$xv';
        }
        final yv = interceptInput!.y.isEmpty ? '?' : interceptInput!.y;
        return 'y=$yv';
      }
      final xv = interceptInput!.x.isEmpty ? '?' : interceptInput!.x;
      final yv = interceptInput!.y.isEmpty ? '?' : interceptInput!.y;
      if (interceptInput!.x.isEmpty && interceptInput!.y.isEmpty) {
        return 'x ··· y';
      }
      if (interceptInput!.y.isEmpty) return 'x=$xv ··· ?';
      return 'x=$xv ··· y=$yv';
    }
    if (sequentialRemainder && remainderInput != null) {
      final q = remainderInput!.quotient;
      final r = remainderInput!.remainder;
      if (q.isEmpty && r.isEmpty) return '?';
      if (r.isEmpty) return '$q ··· ?';
      return '$q ··· $r';
    }
    if (sequentialA1d && sequenceA1dInput != null) {
      final a = sequenceA1dInput!.a1.isEmpty ? '?' : sequenceA1dInput!.a1;
      final d = sequenceA1dInput!.d.isEmpty ? '?' : sequenceA1dInput!.d;
      return 'a₁=$a  d=$d';
    }
    if (sequentialSumEven && sequenceSumEvenInput != null) {
      final e = sequenceSumEvenInput!.ends.isEmpty ? '?' : sequenceSumEvenInput!.ends;
      final p = sequenceSumEvenInput!.pairs.isEmpty ? '?' : sequenceSumEvenInput!.pairs;
      final s = sequenceSumEvenInput!.sum.isEmpty ? '?' : sequenceSumEvenInput!.sum;
      return '$e × $p = $s';
    }
    return value.isEmpty ? '?' : value;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = layoutScale(context);
        final budget = maxHeight ?? constraints.maxHeight;
        final compact = budget.isFinite && budget < 240 * scale;
        final rowGap = (compact ? 2.0 : 3.0) * scale;
        const rowCount = 4.0;
        var keyHeight = (compact ? 26.0 : 30.0) * 1.15 * scale;
        var keyFont = (compact ? 13.0 : 15.0) * scale;
        var displayFont = (compact ? 18.0 : 20.0) * scale;

        if (budget.isFinite) {
          var overhead = compact ? 4.0 : 6.0;
          overhead += _layoutPaddingGuard;
          if (showValueDisplay) overhead += compact ? 40.0 : 44.0;
          if (showRemainderHint) overhead += compact ? 12.0 : 14.0;
          if (showInterceptHint) overhead += compact ? 12.0 : 14.0;
          if (sequentialLinearEquation) overhead += compact ? 12.0 : 14.0;
          if (sequentialXYPair) overhead += compact ? 12.0 : 14.0;
          if (sequentialA1d) overhead += compact ? 36.0 : 40.0;
          if (sequentialSumEven) overhead += compact ? 12.0 : 14.0;
          final available = budget - overhead;
          final gridNeeded = rowCount * keyHeight + (rowCount - 1) * rowGap;
          if (available > 0 && gridNeeded > available) {
            keyHeight = ((available - (rowCount - 1) * rowGap) / rowCount)
                .clamp(22.0, keyHeight);
            if (keyHeight < 28) {
              keyFont = 12.0;
              displayFont = 17.0;
            }
          }
        }

        final sideSymbols = sequentialLinearEquation
            ? const [',']
            : sequentialXYPair
                ? const [',']
                : sequentialIntercept
                ? (interceptSingleAskX != null ? const <String>[] : const [','])
                : sequentialRemainder
                    ? const ['R']
                    : extraSymbols;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showValueDisplay)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: compact ? 4 : 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _displayValue,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: displayFont,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.end,
                      ),
                    ),
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        onPressed: enabled ? _backspace : null,
                        icon: Icon(
                          Icons.backspace_outlined,
                          color: Colors.white70,
                          size: compact ? 16 : 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (showRemainderHint) ...[
              const SizedBox(height: 2),
              Text(
                sequentialRemainder
                    ? AppLocalizations.of(context)!.divisionRemainderSequentialHint
                    : AppLocalizations.of(context)!.divisionRemainderHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.amber.withValues(alpha: 0.85),
                  fontSize: compact ? 9 : 10,
                ),
              ),
            ],
            if (showInterceptHint) ...[
              const SizedBox(height: 2),
              Text(
                interceptSingleAskX != null
                    ? AppLocalizations.of(context)!.singleInterceptHint
                    : AppLocalizations.of(context)!.interceptSequentialHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.amber.withValues(alpha: 0.85),
                  fontSize: compact ? 9 : 10,
                ),
              ),
            ],
            if (sequentialLinearEquation) ...[
              const SizedBox(height: 2),
              Text(
                AppLocalizations.of(context)!.linearEquationSequentialHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.amber.withValues(alpha: 0.85),
                  fontSize: compact ? 9 : 10,
                ),
              ),
            ],
            if (sequentialXYPair) ...[
              const SizedBox(height: 2),
              Text(
                AppLocalizations.of(context)!.xyPairSequentialHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.amber.withValues(alpha: 0.85),
                  fontSize: compact ? 9 : 10,
                ),
              ),
            ],
            if (sequentialSumEven) ...[
              const SizedBox(height: 2),
              Text(
                AppLocalizations.of(context)!.sequenceSumEvenHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.amber.withValues(alpha: 0.85),
                  fontSize: compact ? 9 : 10,
                ),
              ),
            ],
            if (sequentialA1d) ...[
              SizedBox(height: compact ? 4 : 6),
              StarBurstButton(
                scale: ButtonScale.small,
                onPressed: enabled &&
                        sequenceA1dInput != null &&
                        sequenceA1dInput!.activeValue.isNotEmpty
                    ? onSequenceA1dConfirm
                    : null,
                padding: EdgeInsets.symmetric(vertical: compact ? 6 : 8),
                child: Text(
                  AppLocalizations.of(context)!.sequenceA1dConfirm,
                  style: TextStyle(fontSize: compact ? 12 : 13),
                ),
              ),
            ],
            SizedBox(height: compact ? 2 : 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildGrid(
                    context: context,
                    keyHeight: keyHeight,
                    keyFont: keyFont,
                    compact: compact,
                    rowGap: rowGap,
                  ),
                ),
                if (sideSymbols.isNotEmpty) ...[
                  SizedBox(width: compact ? 4 : 6),
                  _buildExtraColumn(
                    symbols: sideSymbols,
                    keyHeight: keyHeight,
                    keyFont: keyFont,
                    compact: compact,
                    rowGap: rowGap,
                  ),
                ],
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildGrid({
    required BuildContext context,
    required double keyHeight,
    required double keyFont,
    required bool compact,
    required double rowGap,
  }) {
    const keys = [
      ['1', '2', '3', '/'],
      ['4', '5', '6', '√'],
      ['7', '8', '9', '^'],
      ['-', '0', '.', 'C'],
    ];
    final clearLabel = AppLocalizations.of(context)!.answerInkClear;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: keys.map((row) {
        return Padding(
          padding: EdgeInsets.only(bottom: rowGap),
          child: Row(
            children: row.map((key) {
              final displayLabel = key == 'C' ? clearLabel : key;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 1 : 2),
                  child: _KeyButton(
                    label: displayLabel,
                    height: keyHeight,
                    fontSize: key == 'C' ? keyFont * 0.72 : keyFont,
                    onTap: () => _append(key),
                    enabled: enabled,
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildExtraColumn({
    required List<String> symbols,
    required double keyHeight,
    required double keyFont,
    required bool compact,
    required double rowGap,
  }) {
    return SizedBox(
      width: compact ? 36 : 40,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: symbols.map((symbol) {
          return Padding(
            padding: EdgeInsets.only(bottom: rowGap),
            child: _KeyButton(
              label: symbol,
              height: keyHeight,
              fontSize: keyFont,
              onTap: () => _append(symbol),
              enabled: enabled,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.label,
    required this.height,
    required this.fontSize,
    required this.onTap,
    required this.enabled,
  });

  final String label;
  final double height;
  final double fontSize;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? Colors.white12 : Colors.white10,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: height,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: fontSize,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
