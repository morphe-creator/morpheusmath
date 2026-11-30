import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/features/math_training/domain/intercept_answer.dart';
import 'package:morpheusmath/features/math_training/domain/linear_equation_answer.dart';
import 'package:morpheusmath/features/math_training/domain/special_equation_answer.dart';
import 'package:morpheusmath/features/math_training/domain/remainder_answer.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart';
import 'package:morpheusmath/features/math_training/domain/synthetic_division_answer.dart';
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
    this.sequentialSynthetic = false,
    this.syntheticInput,
    this.onSyntheticChanged,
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
    this.showVariableKeys = false,
    this.variableKeysAtTop = false,
    this.visibleKeys,
    this.showSpecialSolutionKeys = false,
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

  /// 조립제법 과정 숫자 순차 입력
  final bool sequentialSynthetic;
  final SyntheticDivisionAnswerInput? syntheticInput;
  final ValueChanged<SyntheticDivisionAnswerInput>? onSyntheticChanged;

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
  final bool showVariableKeys;

  /// 중등 수와 연산 등에서 문자 입력 버튼(a b x y)을 키패드 상단에 배치하기 위한 플래그.
  /// 사용자 요청: 중등의 경우 abxy 버튼 위치를 키패드 상단으로.
  /// 기존 false(하단) 유지 시 다른 학년/화면 영향 없음.
  final bool variableKeysAtTop;
  final Set<String>? visibleKeys;
  final bool showSpecialSolutionKeys;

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

    if (sequentialXYPair && xyPairInput != null && onXYPairChanged != null) {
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
        } else if (RegExp(r'^[\d/]$').hasMatch(token)) {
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
      } else if (RegExp(r'^[\d/]$').hasMatch(token)) {
        next.appendDigit(token);
      } else {
        return;
      }
      onInterceptChanged!(next);
      return;
    }

    if (sequentialRemainder &&
        remainderInput != null &&
        onRemainderChanged != null) {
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

    if (sequentialSynthetic &&
        syntheticInput != null &&
        onSyntheticChanged != null) {
      final next = syntheticInput!.copy();
      if (token == 'C') {
        next.clear();
      } else if (token == '-') {
        next.toggleSign();
      } else if (RegExp(r'^\d$').hasMatch(token)) {
        next.appendDigit(token);
      } else if (token == '↵') {
        // 엔터: 활성 칸이 완성되면 다음 칸
        final v = next.activeValue;
        if (v.isNotEmpty && v != '-' && int.tryParse(v) != null) {
          if (next.activeIndex < next.slotCount - 1) {
            next.activeIndex = next.activeIndex + 1;
          }
        }
      } else {
        return;
      }
      onSyntheticChanged!(next);
      return;
    }

    if (sequentialSumEven &&
        sequenceSumEvenInput != null &&
        onSequenceSumEvenChanged != null) {
      final next = sequenceSumEvenInput!.copy();
      if (token == 'C') {
        next.clear();
      } else if (token == '-') {
        next.toggleSign();
      } else if (RegExp(r'^\d$').hasMatch(token)) {
        next.appendDigit(token);
      } else {
        // 엔터(↵) 등 불필요 — 칸 선택으로 이동
        return;
      }
      onSequenceSumEvenChanged!(next);
      return;
    }

    if (token == kNoSolutionToken || token == kInfiniteSolutionsToken) {
      onChanged(value == token ? '' : token);
      return;
    }
    if (token == 'C') {
      onChanged('');
      return;
    }
    final fresh = isSpecialEquationAnswer(value) ? '' : value;
    if (token == '↵') {
      onChanged(_startRadicandInput(fresh));
    } else if (token == '√') {
      onChanged(_appendRootSymbol(fresh));
    } else if (fresh.isEmpty) {
      onChanged(token);
    } else {
      onChanged(fresh + token);
    }
  }

  String _startRadicandInput(String current) {
    final trimmed = current.trim();
    if (trimmed.isEmpty || trimmed.endsWith('√') || trimmed.contains('√')) {
      return current;
    }
    return '$current√';
  }

  String _appendRootSymbol(String current) {
    if (current.endsWith('√')) return current;
    return '$current√';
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

    if (sequentialXYPair && xyPairInput != null && onXYPairChanged != null) {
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

    if (sequentialRemainder &&
        remainderInput != null &&
        onRemainderChanged != null) {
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

    if (sequentialSynthetic &&
        syntheticInput != null &&
        onSyntheticChanged != null) {
      final next = syntheticInput!.copy();
      next.backspace();
      onSyntheticChanged!(next);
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
    if (isSpecialEquationAnswer(value)) {
      onChanged('');
      return;
    }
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
      final second = sequenceA1dInput!.isRatioMode ? 'r' : 'd';
      return 'a₁=$a  $second=$d';
    }
    if (sequentialSumEven && sequenceSumEvenInput != null) {
      final e = sequenceSumEvenInput!.ends.isEmpty
          ? '?'
          : sequenceSumEvenInput!.ends;
      final p = sequenceSumEvenInput!.pairs.isEmpty
          ? '?'
          : sequenceSumEvenInput!.pairs;
      final s = sequenceSumEvenInput!.sum.isEmpty
          ? '?'
          : sequenceSumEvenInput!.sum;
      return '$e × $p = $s';
    }
    if (isSpecialEquationAnswer(value)) {
      return formatSpecialEquationAnswer(value);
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
        final effectiveShowVariableKeys = showVariableKeys && !sequentialA1d;
        final showFractionSlashHint = visibleKeys?.contains('/') == true;
        final rowCount = effectiveShowVariableKeys ? 5.0 : 4.0;
        var keyHeight = (compact ? 26.0 : 30.0) * 1.15 * scale;
        var keyFont = (compact ? 13.0 : 15.0) * scale;
        var displayFont = (compact ? 18.0 : 20.0) * scale;

        if (budget.isFinite) {
          var overhead = compact ? 4.0 : 6.0;
          overhead += _layoutPaddingGuard;
          if (showValueDisplay) overhead += compact ? 40.0 : 44.0;
          if (showRemainderHint) overhead += compact ? 12.0 : 14.0;
          if (showFractionSlashHint) overhead += compact ? 12.0 : 14.0;
          if (showInterceptHint) overhead += compact ? 12.0 : 14.0;
          if (sequentialLinearEquation) overhead += compact ? 12.0 : 14.0;
          if (sequentialXYPair) overhead += compact ? 12.0 : 14.0;
          if (sequentialSumEven) overhead += compact ? 12.0 : 14.0;
          if (showSpecialSolutionKeys) overhead += compact ? 34.0 : 38.0;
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
            ? (interceptSingleAskX != null ? const ['/'] : const [',', '/'])
            : sequentialRemainder
            ? const ['R']
            : extraSymbols;

        final column = Column(
          mainAxisSize: showSpecialSolutionKeys && budget.isFinite
              ? MainAxisSize.max
              : MainAxisSize.min,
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
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: MathExpressionDisplay(
                          expression: _displayValue,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: displayFont,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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
                    ? AppLocalizations.of(
                        context,
                      )!.divisionRemainderSequentialHint
                    : AppLocalizations.of(context)!.divisionRemainderHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.amber.withValues(alpha: 0.85),
                  fontSize: compact ? 9 : 10,
                ),
              ),
            ],
            if (showFractionSlashHint) ...[
              const SizedBox(height: 2),
              Text(
                '분수는 / 로 입력해요. 예) 3/4',
                maxLines: 1,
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
            if (showSpecialSolutionKeys) ...[
              SizedBox(height: compact ? 2 : 4),
              _buildSpecialSolutionRow(
                context: context,
                keyHeight: compact ? 26.0 : 30.0,
                keyFont: compact ? 11.0 : 13.0,
                compact: compact,
              ),
            ],
            SizedBox(height: compact ? 2 : 4),
            _buildKeyGridRow(
              context: context,
              keyHeight: keyHeight,
              keyFont: keyFont,
              compact: compact,
              rowGap: rowGap,
              effectiveShowVariableKeys: effectiveShowVariableKeys,
              sideSymbols: sideSymbols,
              expand: showSpecialSolutionKeys && budget.isFinite,
            ),
          ],
        );
        if (showSpecialSolutionKeys && budget.isFinite) {
          return SizedBox(height: budget, child: column);
        }
        return column;
      },
    );
  }

  Widget _buildKeyGridRow({
    required BuildContext context,
    required double keyHeight,
    required double keyFont,
    required bool compact,
    required double rowGap,
    required bool effectiveShowVariableKeys,
    required List<String> sideSymbols,
    required bool expand,
  }) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildGrid(
            context: context,
            keyHeight: keyHeight,
            keyFont: keyFont,
            compact: compact,
            rowGap: rowGap,
            showVariableKeys: effectiveShowVariableKeys,
          ),
        ),
        // a₁·d 는 정사각 칸 탭으로 선택 — 엔터/입력 확정 버튼 없음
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
    );
    if (expand) {
      return Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: row,
              ),
            );
          },
        ),
      );
    }
    return row;
  }

  Widget _buildSpecialSolutionRow({
    required BuildContext context,
    required double keyHeight,
    required double keyFont,
    required bool compact,
  }) {
    Widget button(String token, String label) {
      final selected = parseSpecialEquationAnswer(value) ==
          parseSpecialEquationAnswer(token);
      return Expanded(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 1 : 2),
          child: _KeyButton(
            label: label,
            height: keyHeight,
            fontSize: keyFont,
            onTap: () => _append(token),
            enabled: enabled,
            selected: selected,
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

  Widget _buildGrid({

    required BuildContext context,
    required double keyHeight,
    required double keyFont,
    required bool compact,
    required double rowGap,
    bool showVariableKeys = false,
  }) {
    // 기본 숫자/기호 행 (4줄)
    // 하단: 0 → 쉼표 → 지우기 순서 (약수 나열 등). 부호·소수점은 필요 시에만.
    final allowed = visibleKeys;
    final bottomRow = <String>[
      '-',
      '0',
      if (allowed == null || allowed.contains(',')) ',',
      if (allowed == null || allowed.contains('.')) '.',
      'C',
    ];
    final digitRows = <List<String>>[
      ['1', '2', '3', '/'],
      ['4', '5', '6', '√'],
      ['7', '8', '9', 'pow'],
      bottomRow,
    ]
        .map(
          (row) => row
              .where(
                (key) =>
                    allowed == null ||
                    key == 'C' ||
                    allowed.contains(key == 'pow' ? '^' : key),
              )
              .toList(),
        )
        .where((row) => row.isNotEmpty)
        .toList();
    // 고등 수와 연산 (H-CPX 복소수) 지원을 위해 'i' 추가.
    // 중등은 a b x y (단항식), 고등 복소수에서 i 필요. extra 'i' harmless for middle.
    // 사용자 요청(중등): abxy 상단, 고등도 i 포함.
    final varRow = showVariableKeys
        ? <String>['a', 'b', 'x', 'y', 'i']
              .where((key) => allowed == null || allowed.contains(key))
              .toList()
        : null;

    // 사용자 요청(중등 수와 연산): abxy 문자 버튼을 키패드 상단에 배치.
    // variableKeysAtTop=true 인 경우 (중등) varRow를 맨 위로.
    // 기존 콘텐츠(다른 학년/기본 하단 배치)는 variableKeysAtTop=false 로 영향 없음.
    final List<List<String>> keys;
    if (varRow != null && varRow.isNotEmpty && variableKeysAtTop) {
      keys = [varRow, ...digitRows];
    } else {
      keys = [...digitRows];
      if (varRow != null && varRow.isNotEmpty) keys.add(varRow);
    }

    final clearLabel = AppLocalizations.of(context)!.answerInkClear;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: keys.map((row) {
        return Padding(
          padding: EdgeInsets.only(bottom: rowGap),
          child: Row(
            children: row.map((key) {
              final displayLabel = switch (key) {
                'C' => clearLabel,
                'pow' => '□ⁿ',
                _ => key,
              };
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 1 : 2),
                  child: _KeyButton(
                    label: displayLabel,
                    height: keyHeight,
                    fontSize: key == 'C' ? keyFont * 0.72 : keyFont,
                    onTap: () => _append(key == 'pow' ? '^' : key),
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
            child: symbol == 'R'
                ? _KeyButton(
                    icon: Icons.keyboard_return,
                    height: keyHeight,
                    fontSize: keyFont,
                    onTap: () => _append(symbol),
                    enabled: enabled,
                  )
                : _KeyButton(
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
    this.label,
    this.icon,
    required this.height,
    required this.fontSize,
    required this.onTap,
    required this.enabled,
    this.selected = false,
  }) : assert(label != null || icon != null);

  final String? label;
  final IconData? icon;
  final double height;
  final double fontSize;
  final VoidCallback onTap;
  final bool enabled;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: !enabled
          ? Colors.white10
          : selected
          ? Colors.amber.withValues(alpha: 0.3)
          : Colors.white12,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: height,
          child: Center(
            child: icon != null
                ? Icon(
                    icon,
                    size: (fontSize * 1.35).clamp(18.0, 28.0),
                    color: enabled ? Colors.amber : Colors.white38,
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label!,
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
