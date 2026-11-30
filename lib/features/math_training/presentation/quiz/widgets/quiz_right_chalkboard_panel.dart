import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/radian_unit_circle_demo.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/domain/intercept_answer.dart';
import 'package:morpheusmath/features/math_training/domain/linear_equation_answer.dart';
import 'package:morpheusmath/features/math_training/domain/remainder_answer.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart';
import 'package:morpheusmath/features/math_training/domain/synthetic_division_answer.dart';
import 'package:morpheusmath/features/math_training/domain/xy_pair_answer.dart';
import 'package:morpheusmath/features/math_training/domain/special_equation_answer.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_input_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/handwriting_answer_surface.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_keypad.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blackboard_explanation.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/practice_mode_tab_bar.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/scratch_pad.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 오른쪽 칠판: (참고 그래프·도형) · 필기 · 키패드 · 연습장 탭
///
/// [hideAnswerInputTabs]가 true(객관식·OX 등)이면 필기·키패드를 숨기고
/// 참고 그래프/도형(있으면) + 연습장만 표시한다.
class QuizRightChalkboardPanel extends StatefulWidget {
  final int problemIndex;

  /// 필기 패드 초기화용 (a₁→d 칸 전환 등). 값이 바뀌면 잉크를 비운다.
  final int inkSessionKey;
  final GlobalKey<ScratchPadState> scratchPadKey;
  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final List<String> extraSymbols;
  final List<String> inkSideSymbols;
  final Widget? graphChild;
  final int initialTabIndex;
  final bool showRemainderHint;
  final bool sequentialRemainder;
  final RemainderAnswerInput? remainderInput;
  final ValueChanged<RemainderAnswerInput>? onRemainderChanged;
  final bool sequentialA1d;
  final SequenceA1dAnswerInput? sequenceA1dInput;
  final ValueChanged<SequenceA1dAnswerInput>? onSequenceA1dChanged;
  final VoidCallback? onSequenceA1dConfirm;
  final bool sequentialSynthetic;
  final SyntheticDivisionAnswerInput? syntheticInput;
  final ValueChanged<SyntheticDivisionAnswerInput>? onSyntheticChanged;
  final bool sequentialSumEven;
  final SequenceSumEvenAnswerInput? sequenceSumEvenInput;
  final ValueChanged<SequenceSumEvenAnswerInput>? onSequenceSumEvenChanged;
  final SumEvenExpected? expectedSumEven;
  final bool sequentialIntercept;
  final InterceptAnswerInput? interceptInput;
  final ValueChanged<InterceptAnswerInput>? onInterceptChanged;
  final bool? interceptSingleAskX;
  final bool showInterceptHint;
  final bool sequentialLinearEquation;
  final LinearEquationAnswerInput? linearEquationInput;
  final ValueChanged<LinearEquationAnswerInput>? onLinearEquationChanged;
  final bool sequentialXYPair;
  final XYPairAnswerInput? xyPairInput;
  final ValueChanged<XYPairAnswerInput>? onXYPairChanged;
  final bool showVariableKeys;
  final Set<String>? visibleKeypadKeys;

  /// 중등에서 문자 키(abxy)를 키패드 상단에 두기 위한 플래그 전달.
  /// quiz_screen에서 gradeBand == middle 일 때 true로 설정.
  /// 기존 호출부 변경 최소화 (기본 false).
  final bool variableKeysAtTop;
  final Widget? bottomActions;

  /// 필기 컨트롤 바용 (패딩 없음·컴팩트 정답확인). null이면 [bottomActions] 사용.
  final Widget? inkBottomActions;

  /// 무리수 구분 등 OX 문제용 칠판 설명 페이지 (슬라이딩).
  /// 비어있지 않으면 오른쪽 칠판 영역에 BlackboardExplanation 표시 (입력 대신 또는 위에).
  final List<String> blackboardPages;

  /// 특수 레벨 (예: H-GEO-01 호도법)에서 개념 interactive (단위원 r=1 데모)를 칠판 영역에 추가로 제시하기 위함.
  /// blackboardPages (정리 텍스트 슬라이딩)와 함께 표시.
  final String? levelId;

  /// 탭 변경 시 (사용자가 필기/키패드/그래프/연습장 선택) 부모에게 알림.
  /// quiz_screen에서 사용자의 마지막 입력 설정(필기 vs 키패드)을 기억해 다음 문제에 유지하기 위함.
  final ValueChanged<int>? onTabChanged;

  /// 객관식·OX 등: 필기·키패드 탭을 숨기고 연습장(·참고 그래프/도형)만 표시.
  final bool hideAnswerInputTabs;

  /// 그래프 탭이 도형(geometry)인지 — true면 탭 라벨을 도형 쪽으로 표시.
  final bool graphIsDiagram;

  /// 초등 연산학습소에서는 풀이용 필기판을 먼저 두고,
  /// 그림이 있으면 그림과 필기판을 바로 오갈 수 있게 배치한다.
  final bool elementaryOperationMode;

  const QuizRightChalkboardPanel({
    super.key,
    required this.problemIndex,
    this.inkSessionKey = 0,
    required this.scratchPadKey,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.extraSymbols = const [],
    this.inkSideSymbols = const [],
    this.graphChild,
    this.initialTabIndex = 0,
    this.hideAnswerInputTabs = false,
    this.graphIsDiagram = false,
    this.elementaryOperationMode = false,
    this.showRemainderHint = false,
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
    this.visibleKeypadKeys,
    this.variableKeysAtTop = false,
    this.bottomActions,
    this.inkBottomActions,
    this.blackboardPages = const [],
    this.levelId,
    this.onTabChanged,
  });

  @override
  State<QuizRightChalkboardPanel> createState() =>
      _QuizRightChalkboardPanelState();
}

class _QuizRightChalkboardPanelState extends State<QuizRightChalkboardPanel>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late final bool _hasGraph;

  int get _tabCount {
    if (widget.hideAnswerInputTabs) {
      return _hasGraph ? 2 : 1; // 그래프? + 연습장
    }
    return _hasGraph ? 4 : 3; // (그래프) + 필기 + 키패드 + 연습장
  }

  @override
  void initState() {
    super.initState();
    _hasGraph = widget.graphChild != null;
    final tabCount = _tabCount;
    final initial = widget.initialTabIndex.clamp(0, tabCount - 1);
    _tabs = TabController(length: tabCount, vsync: this, initialIndex: initial);
    _tabs.addListener(_notifyTabChange);
  }

  void _notifyTabChange() {
    widget.onTabChanged?.call(_tabs.index);
  }

  @override
  void dispose() {
    _tabs.removeListener(_notifyTabChange);
    _tabs.dispose();
    super.dispose();
  }

  void _handleInkRecognized(String recognized) {
    if (!widget.enabled) return;
    if (widget.sequentialIntercept &&
        widget.interceptInput != null &&
        widget.onInterceptChanged != null) {
      final next = widget.interceptInput!.copy();
      // 단일 절편(x 또는 y) 문항이면 해당 필드에 필기 숫자·부호 반영
      next.applyInkRecognition(
        recognized,
        singleAskX: widget.interceptSingleAskX,
      );
      widget.onInterceptChanged!(next);
      return;
    }
    if (widget.sequentialRemainder &&
        widget.remainderInput != null &&
        widget.onRemainderChanged != null) {
      final next = widget.remainderInput!.copy();
      next.applyInkRecognition(recognized);
      widget.onRemainderChanged!(next);
      return;
    }
    if (widget.sequentialA1d &&
        widget.sequenceA1dInput != null &&
        widget.onSequenceA1dChanged != null) {
      final next = widget.sequenceA1dInput!.applyInkRecognition(recognized);
      widget.onSequenceA1dChanged!(next);
      return;
    }
    if (widget.sequentialSynthetic &&
        widget.syntheticInput != null &&
        widget.onSyntheticChanged != null) {
      final next = widget.syntheticInput!.applyInkRecognition(recognized);
      widget.onSyntheticChanged!(next);
      return;
    }
    if (widget.sequentialLinearEquation &&
        widget.linearEquationInput != null &&
        widget.onLinearEquationChanged != null) {
      final next = widget.linearEquationInput!.copy();
      next.applyInkRecognition(recognized);
      widget.onLinearEquationChanged!(next);
      return;
    }
    if (widget.sequentialXYPair &&
        widget.xyPairInput != null &&
        widget.onXYPairChanged != null) {
      final next = widget.xyPairInput!.copy();
      next.applyInkRecognition(recognized);
      widget.onXYPairChanged!(next);
      return;
    }
    if (widget.sequentialSumEven &&
        widget.sequenceSumEvenInput != null &&
        widget.onSequenceSumEvenChanged != null) {
      final next = widget.sequenceSumEvenInput!.copy();
      final digits = recognized.replaceAll(RegExp(r'[^\d]'), '');
      if (digits.isNotEmpty) {
        next.replaceActiveValue(digits);
      }
      widget.onSequenceSumEvenChanged!(next);
      return;
    }
    widget.onChanged(mergeInkRecognition(widget.value, recognized));
  }

  void _handleSideSymbol(String symbol) {
    if (widget.sequentialIntercept &&
        symbol == ',' &&
        widget.interceptInput != null &&
        widget.onInterceptChanged != null) {
      final next = widget.interceptInput!.copy();
      next.advanceToY();
      widget.onInterceptChanged!(next);
      return;
    }
    if (widget.sequentialLinearEquation &&
        symbol == ',' &&
        widget.linearEquationInput != null &&
        widget.onLinearEquationChanged != null) {
      final next = widget.linearEquationInput!.copy();
      next.advanceToB();
      widget.onLinearEquationChanged!(next);
      return;
    }
    if (widget.sequentialXYPair &&
        symbol == ',' &&
        widget.xyPairInput != null &&
        widget.onXYPairChanged != null) {
      final next = widget.xyPairInput!.copy();
      next.advanceToY();
      widget.onXYPairChanged!(next);
      return;
    }
    if (widget.sequentialRemainder &&
        symbol == 'R' &&
        widget.remainderInput != null &&
        widget.onRemainderChanged != null) {
      final next = widget.remainderInput!.copy();
      next.advanceToRemainder();
      widget.onRemainderChanged!(next);
      return;
    }
    if (symbol == '↵') {
      widget.onChanged(_startRadicandInput(widget.value));
      return;
    }
    if (symbol == '√') {
      widget.onChanged(_appendRootSymbol(widget.value));
      return;
    }
    widget.onChanged(widget.value + symbol);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final inkOk = digitalInkSupported;
    final hideInput = widget.hideAnswerInputTabs;

    // 객관식 등 hideInput: 참고용 그래프/도형 + 연습장만
    final graphLabel = widget.elementaryOperationMode
        ? '그림'
        : hideInput
        ? (widget.graphIsDiagram
              ? l10n.quizReferenceDiagramTab
              : l10n.quizReferenceGraphTab)
        : (widget.graphIsDiagram ? l10n.quizDiagramTab : l10n.quizGraphTab);
    final graphIcon = widget.graphIsDiagram
        ? Icons.category_outlined
        : Icons.show_chart_outlined;

    final graphTab = practiceModeTab(
      context,
      icon: graphIcon,
      label: graphLabel,
    );
    final inkTab = practiceModeTab(
      context,
      icon: Icons.draw_outlined,
      label: l10n.answerHandwriting,
    );
    final keypadTab = practiceModeTab(
      context,
      icon: Icons.dialpad_outlined,
      label: l10n.answerKeyboardInput,
    );
    final scratchTab = practiceModeTab(
      context,
      icon: Icons.edit_note_outlined,
      label: widget.elementaryOperationMode ? '필기판' : l10n.scratchPad,
    );
    final tabs = widget.elementaryOperationMode
        ? <Tab>[
            if (_hasGraph) graphTab,
            scratchTab,
            if (!hideInput) inkTab,
            if (!hideInput) keypadTab,
          ]
        : <Tab>[
            if (_hasGraph) graphTab,
            if (!hideInput) inkTab,
            if (!hideInput) keypadTab,
            scratchTab,
          ];

    // 필기 탭 인덱스 (숨기면 존재하지 않음 → bottomActions는 항상 표시 가능)
    final inkTabIndex = hideInput
        ? -1
        : widget.elementaryOperationMode
        ? (_hasGraph ? 2 : 1)
        : (_hasGraph ? 1 : 0);
    final inkSideSymbols = widget.sequentialIntercept
        ? const [',']
        : widget.sequentialLinearEquation
        ? const [',']
        : widget.sequentialXYPair
        ? const [',']
        : widget.sequentialRemainder
        ? const <String>[]
        : widget.inkSideSymbols;

    final inkView = inkOk
        ? HandwritingAnswerSurface(
            key: ValueKey(
              'ink-surface-${widget.problemIndex}-${widget.inkSessionKey}',
            ),
            problemKey: widget.problemIndex + widget.inkSessionKey * 1000,
            enabled: widget.enabled,
            sideSymbols: inkSideSymbols,
            onSideSymbol: _handleSideSymbol,
            showEnterButton: widget.sequentialRemainder,
            onEnterPressed: () => _handleSideSymbol('R'),
            onRecognized: _handleInkRecognized,
            trailingActions: widget.inkBottomActions ?? widget.bottomActions,
            showSpecialSolutionKeys: allowsSpecialEquationAnswers(
              widget.levelId,
            ),
            specialAnswerValue: widget.value,
            onSpecialSolution: widget.onChanged,
          )
        : Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                l10n.answerInkUnsupported,
                style: const TextStyle(color: Colors.white54),
                textAlign: TextAlign.center,
              ),
            ),
          );
    final keypadView = LayoutBuilder(
      builder: (context, constraints) => AnswerKeypad(
        value:
            widget.sequentialA1d ||
                widget.sequentialSynthetic ||
                widget.sequentialSumEven ||
                widget.sequentialLinearEquation ||
                widget.sequentialXYPair
            ? ''
            : widget.value,
        onChanged: widget.onChanged,
        // a₁·d/r/re·im 은 문제 영역 정사각 위젯에만 표시 (키패드 상단 중복 바 없음)
        showValueDisplay:
            widget.sequentialIntercept ||
            widget.sequentialRemainder ||
            widget.sequentialLinearEquation ||
            widget.sequentialXYPair,
        extraSymbols: widget.extraSymbols,
        showVariableKeys: widget.showVariableKeys,
        showRemainderHint: widget.showRemainderHint,
        enabled: widget.enabled,
        maxHeight: constraints.maxHeight,
        sequentialRemainder: widget.sequentialRemainder,
        remainderInput: widget.remainderInput,
        onRemainderChanged: widget.onRemainderChanged,
        sequentialA1d: widget.sequentialA1d,
        sequenceA1dInput: widget.sequenceA1dInput,
        onSequenceA1dChanged: widget.onSequenceA1dChanged,
        sequentialSynthetic: widget.sequentialSynthetic,
        syntheticInput: widget.syntheticInput,
        onSyntheticChanged: widget.onSyntheticChanged,
        onSequenceA1dConfirm: widget.onSequenceA1dConfirm,
        sequentialSumEven: widget.sequentialSumEven,
        sequenceSumEvenInput: widget.sequenceSumEvenInput,
        onSequenceSumEvenChanged: widget.onSequenceSumEvenChanged,
        expectedSumEven: widget.expectedSumEven,
        sequentialIntercept: widget.sequentialIntercept,
        interceptInput: widget.interceptInput,
        onInterceptChanged: widget.onInterceptChanged,
        interceptSingleAskX: widget.interceptSingleAskX,
        showInterceptHint: widget.showInterceptHint,
        sequentialLinearEquation: widget.sequentialLinearEquation,
        linearEquationInput: widget.linearEquationInput,
        onLinearEquationChanged: widget.onLinearEquationChanged,
        sequentialXYPair: widget.sequentialXYPair,
        xyPairInput: widget.xyPairInput,
        onXYPairChanged: widget.onXYPairChanged,
        variableKeysAtTop: widget.variableKeysAtTop,
        visibleKeys: widget.visibleKeypadKeys,
        showSpecialSolutionKeys: allowsSpecialEquationAnswers(widget.levelId),
      ),
    );
    final scratchView = ExpandableScratchPad(
      scratchPadKey: widget.scratchPadKey,
      enabled: widget.enabled,
    );
    final views = widget.elementaryOperationMode
        ? <Widget>[
            if (_hasGraph) widget.graphChild!,
            scratchView,
            if (!hideInput) inkView,
            if (!hideInput) keypadView,
          ]
        : <Widget>[
            if (_hasGraph) widget.graphChild!,
            if (!hideInput) inkView,
            if (!hideInput) keypadView,
            scratchView,
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 사용자 요청: 무리수 구분 규칙 등 칠판 설명 (blackboardPages)
        // 정의와 대소비교 앞에 해당 내용 배치. 슬라이딩 + prev/next.
        // 오른쪽 칠판(정답탭) 영역에 표시. 내용 많으면 페이지 분할.
        if (widget.blackboardPages.isNotEmpty) ...[
          BlackboardExplanation(
            pages: widget.blackboardPages,
            title: switch (widget.levelId) {
              'M-ST-02' => '도수분포표',
              'M-ST-11' => '줄기와 잎 그림',
              _ => '칠판 설명',
            },
          ),
          SizedBox(height: quizSpacing(context, 4)),
        ],
        // H-GEO-01 'Lv1 삼각비(호도법)': 문제 풀이 중에도 오른쪽에 인터랙티브 단위원(r=1, +15° 스윕으로 호 길이=θ 실험) 항상 표시.
        // (이론 정리는 이제 별도 _getTheoryPages 슬라이드 + '연산시작'으로 진입. blackboardPages는 JSON에서 제거)
        if (widget.levelId == 'H-GEO-01') ...[
          const RadianUnitCircleDemo(),
          const SizedBox(height: 4),
        ],
        // 객관식·탭 1개면 탭바 생략하고 연습장만
        if (tabs.length > 1)
          practiceModeTabBar(
            context: context,
            controller: _tabs,
            isScrollable: _hasGraph || widget.elementaryOperationMode,
            tabs: tabs,
          ),
        Expanded(
          child: AnimatedBuilder(
            animation: _tabs,
            builder: (context, _) => Stack(
              children: [
                Positioned.fill(
                  child: IndexedStack(
                    index: _tabs.index.clamp(0, views.length - 1),
                    sizing: StackFit.expand,
                    children: views,
                  ),
                ),
                if (widget.bottomActions != null && _tabs.index != inkTabIndex)
                  Positioned(right: 0, bottom: 0, child: widget.bottomActions!),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
