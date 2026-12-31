/// 문제 틀: 객관식 / 그림 객관식 / 주관식 / 그림 주관식.
///
/// 가로 화면에서 왼쪽은 문항(객관식 보기는 문제 글 아래, 필요하면 그림), 오른쪽은 연습장.
/// 그림은 왼쪽 카드(문제·보기와 함께) 또는 오른쪽 칸에 둘 수 있고, 학생도 자리를 바꿀 수 있다.
/// 그림 필기와 연습장 필기는 따로 유지되며, 문항이 바뀌면 둘 다 지워지고 저장하지 않는다.
/// 효과음은 [ElemPageSfx] 호출 자리를 남겨 두었다(지금은 무음).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_fraction_policy.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_graph_recall.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink_pages.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_scroll_hint.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_scratch_pad.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_infographic.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

/// 개념 원고에서 `형식: 객관식` 등을 골랐을 때. 왼쪽은 그림(있으면)·대화·입력, 오른쪽은 연습장.
Widget buildElemPageProblem(ElemPageContext c, {required bool withFigure}) {
  final fig = withFigure ? c.figure : null;
  return Row(
    key: ValueKey('elem-page-${c.step.type}'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: 52,
        child: ElemTextScalePane.left(
          child: Column(
            children: [
              if (fig != null) ...[
                Expanded(flex: 5, child: ElemInkLayer(child: ElemFigureCard(figure: fig, label: c.step.title))),
                const SizedBox(height: 8),
              ],
              Expanded(flex: fig == null ? 10 : 5, child: c.chat()),
            ],
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(flex: 48, child: elemProblemScratchPad(keySuffix: '${c.stepIndex}-${c.beatIndex}')),
    ],
  );
}

Widget buildElemPageChoice(ElemPageContext c) => buildElemPageProblem(c, withFigure: false);
Widget buildElemPageChoiceFigure(ElemPageContext c) => buildElemPageProblem(c, withFigure: true);
Widget buildElemPageInput(ElemPageContext c) => buildElemPageProblem(c, withFigure: false);
Widget buildElemPageInputFigure(ElemPageContext c) => buildElemPageProblem(c, withFigure: true);


/// 연습 화면용 문제 틀 본문: 왼쪽 문항(+그림), 오른쪽 연습장.
///
/// 객관식 보기(①~⑤)는 왼쪽 카드에서 문제 글 바로 아래에 둔다(아래 줄 보기 단추 없음).
/// 그림이 있으면 기본 자리는 [ElemProblem.figurePlacement](없으면 왼쪽).
/// 학생은 「도형 ⇄」로 왼쪽 카드(문제·보기와 함께)와 오른쪽 칸을 바꿀 수 있다.
/// 오른쪽에서는 [도형 | 연습장] 단추로 바꿔 보며, 연습장 칸 크기는 그대로라
/// 자리를 바꿔도 필기가 찌그러지거나 사라지지 않는다.
class ElemProblemPracticeBody extends StatefulWidget {
  const ElemProblemPracticeBody({
    super.key,
    required this.problem,
    required this.padKey,
    this.answerBox,
    this.choiceBox,
    this.feedback,
    this.kindLabel = '문제',
  });

  final ElemProblem problem;
  final String padKey;
  final Widget? answerBox;
  final Widget? choiceBox;
  final Widget? feedback;
  final String kindLabel;

  String get typeKey => ElemPageTypes.ofProblem(isChoice: problem.isChoice, hasFigure: problem.figure != null);

  @override
  State<ElemProblemPracticeBody> createState() => _ElemProblemPracticeBodyState();
}

class _ElemProblemPracticeBodyState extends State<ElemProblemPracticeBody> {
  final _figInk = ElemInkController();
  final _padInk = ElemInkPages();
  late ElemFigurePlacement _placement;
  var _rightFigure = false;
  var _drawing = false;

  bool get _hasFigure => widget.problem.figure != null;
  bool get _figureOnRight => _hasFigure && _placement == ElemFigurePlacement.right;

  @override
  void initState() {
    super.initState();
    _placement = widget.problem.figurePlacement;
    _rightFigure = _placement == ElemFigurePlacement.right;
  }

  @override
  void dispose() {
    _figInk.dispose();
    _padInk.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ElemProblemPracticeBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.padKey != widget.padKey || oldWidget.problem != widget.problem) {
      _placement = widget.problem.figurePlacement;
      _rightFigure = _placement == ElemFigurePlacement.right;
      _drawing = false;
      _figInk.reset();
      _padInk.reset();
    }
  }

  void _togglePlacement() {
    if (!_hasFigure) return;
    setState(() {
      _placement = _placement == ElemFigurePlacement.left ? ElemFigurePlacement.right : ElemFigurePlacement.left;
      _rightFigure = _placement == ElemFigurePlacement.right;
    });
  }

  ButtonStyle _tabStyle({required bool on}) => elemOutlined().copyWith(
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 4)),
        minimumSize: const WidgetStatePropertyAll(Size(56, 34)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        backgroundColor: WidgetStatePropertyAll(on ? EyChrome.seal : EyChrome.paperDeep),
        foregroundColor: WidgetStatePropertyAll(on ? EyChrome.scheme.onPrimary : EyChrome.ink),
        side: WidgetStatePropertyAll(BorderSide(color: on ? EyChrome.seal : EyChrome.line)),
      );

  Widget _placeToggle() {
    final right = _placement == ElemFigurePlacement.right;
    return TextButton(
      key: const ValueKey('elem-figure-place-toggle'),
      style: _tabStyle(on: right),
      onPressed: _togglePlacement,
      child: Text(right ? '도형 왼쪽' : '도형 오른쪽'),
    );
  }

  Widget _inlineFigure(ElemFigure fig) {
    return Column(
      key: const ValueKey('elem-problem-inline-figure'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TextButton(
              key: const ValueKey('elem-problem-ink-toggle'),
              style: elemInkToolStyle(active: _drawing),
              onPressed: () => setState(() => _drawing = !_drawing),
              child: Text(_drawing ? '필기 끄기' : '필기'),
            ),
            if (_drawing) ...[
              const SizedBox(width: 8),
              Expanded(child: ElemInkToolbar(controller: _figInk)),
            ] else
              const Spacer(),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 200,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EyChrome.line),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(padding: const EdgeInsets.all(8), child: ElemFigureView(fig)),
                  ElemInkSurface(
                    controller: _figInk,
                    enabled: _drawing,
                    paper: false,
                    surfaceKey: const ValueKey('elem-problem-figure-ink'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _questionColumn({required bool showInlineFigure}) {
    final fig = widget.problem.figure;
    return Column(
      key: const ValueKey('elem-problem-view-question'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (_hasFigure) ...[_placeToggle(), const SizedBox(width: 10)],
            Flexible(child: Align(alignment: Alignment.centerLeft, child: ElemPaneLabel(widget.kindLabel))),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ElemScrollHint(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  elemMathText(
                    ElemFractionPolicy.notedPrompt(widget.problem),
                    key: const ValueKey('elem-prompt'),
                    style: const TextStyle(
                      color: EyChrome.ink,
                      fontSize: ElemText.prompt + 2,
                      height: 1.4,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (showInlineFigure && fig != null) ...[
                    const SizedBox(height: 12),
                    _inlineFigure(fig),
                  ],
                  if (widget.choiceBox != null) ...[
                    const SizedBox(height: 12),
                    widget.choiceBox!,
                  ],
                  if (widget.feedback != null) ...[
                    const SizedBox(height: 12),
                    widget.feedback!,
                    if (widget.problem.solutionFigure != null) ...[
                      const SizedBox(height: 10),
                      ElemSolutionFigureCard(figure: widget.problem.solutionFigure!),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
        if (widget.answerBox != null) ...[
          const SizedBox(height: 10),
          widget.answerBox!,
        ],
      ],
    );
  }

  Widget _rightFigureBody(ElemFigure fig) {
    return Column(
      key: const ValueKey('elem-problem-view-figure'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TextButton(
              key: const ValueKey('elem-problem-ink-toggle'),
              style: elemInkToolStyle(active: _drawing),
              onPressed: () => setState(() => _drawing = !_drawing),
              child: Text(_drawing ? '필기 끄기' : '필기'),
            ),
            if (_drawing) ...[
              const SizedBox(width: 8),
              Expanded(child: ElemInkToolbar(controller: _figInk)),
            ] else
              const Spacer(),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EyChrome.line),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(padding: const EdgeInsets.all(8), child: ElemFigureView(fig)),
                  ElemInkSurface(
                    controller: _figInk,
                    enabled: _drawing,
                    paper: false,
                    surfaceKey: const ValueKey('elem-problem-figure-ink'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 오른쪽 칸의 제목 줄 높이를 그림 유무와 관계없이 같게 두어 연습장 크기가 바뀌지 않게 한다.
  Widget _rightHeader() {
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          if (_figureOnRight) ...[
            TextButton(
              key: const ValueKey('elem-right-tab-figure'),
              style: _tabStyle(on: _rightFigure),
              onPressed: () => setState(() => _rightFigure = true),
              child: Text(elemFigureTabLabel(widget.problem.figure)),
            ),
            const SizedBox(width: 6),
            TextButton(
              key: const ValueKey('elem-right-tab-pad'),
              style: _tabStyle(on: !_rightFigure),
              onPressed: () => setState(() => _rightFigure = false),
              child: const Text('연습장'),
            ),
          ] else
            const Align(alignment: Alignment.centerLeft, child: ElemPaneLabel('연습장')),
          const Spacer(),
          if (!_figureOnRight || !_rightFigure)
            ElemInkPageControls(pages: _padInk),
        ],
      ),
    );
  }

  Widget _rightPanel() {
    final fig = widget.problem.figure;
    return EyPaperCard(
      key: ValueKey('elem-problem-pad-${widget.padKey}'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _rightHeader(),
          const SizedBox(height: 6),
          Expanded(
            child: (!_figureOnRight || fig == null)
                ? ElemPagedScratchPad(
                    key: ValueKey('elem-scratch-${widget.padKey}'),
                    pages: _padInk,
                    showPageControls: false,
                  )
                : IndexedStack(
                    index: _rightFigure ? 1 : 0,
                    sizing: StackFit.expand,
                    children: [
                      ElemPagedScratchPad(
                        key: ValueKey('elem-scratch-${widget.padKey}'),
                        pages: _padInk,
                        showPageControls: false,
                      ),
                      _rightFigureBody(fig),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      key: ValueKey('elem-problem-body-${widget.typeKey}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 52,
          child: ElemTextScalePane.left(
            child: EyPaperCard(
              key: const ValueKey('elem-problem-question'),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: _questionColumn(showInlineFigure: _hasFigure && _placement == ElemFigurePlacement.left),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(flex: 48, child: _rightPanel()),
      ],
    );
  }
}

/// 채점 뒤 풀이 아래에 붙는 해설 그림(「풀이 그림」).
class ElemSolutionFigureCard extends StatelessWidget {
  const ElemSolutionFigureCard({super.key, required this.figure});

  final ElemFigure figure;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('elem-solution-figure'),
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EyChrome.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ElemPaneLabel('풀이 그림'),
          const SizedBox(height: 4),
          SizedBox(height: 200, child: ElemFigureView(figure, showCaption: false)),
        ],
      ),
    );
  }
}

/// 문항마다 키가 바뀌어 필기가 남지 않는다. 저장하지 않는다.
/// [controller] 를 넘기면 자리를 바꿔도 같은 획을 유지한다.
///
/// 연습장은 쪽을 더하고 넘길 수 있다. [pages] 를 넘기면 자리를 바꿔도 같은 쪽 · 획을 유지한다
/// (예전 호출처의 [controller] 는 한 쪽짜리 연습장으로 그대로 동작한다).
Widget elemProblemScratchPad({required String keySuffix, ElemInkController? controller, ElemInkPages? pages}) {
  return EyPaperCard(
    key: ValueKey('elem-problem-pad-$keySuffix'),
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (controller != null && pages == null) ...[
          const ElemPaneLabel('연습장'),
          const SizedBox(height: 6),
          Expanded(child: ElemScratchPad(key: ValueKey('elem-scratch-$keySuffix'), controller: controller)),
        ] else
          Expanded(child: ElemPagedScratchPad(
            key: ValueKey('elem-scratch-$keySuffix'), pages: pages,
            header: const Align(alignment: Alignment.centerLeft, child: ElemPaneLabel('연습장')),
            surfaceKey: const ValueKey('elem-scratch-pad'),
          )),
      ],
    ),
  );
}
