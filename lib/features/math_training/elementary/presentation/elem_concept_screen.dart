/// 초등 개념정리·유형 예제·떠올리기 화면.
///
/// 왼쪽 종이 카드에 메신저 말풍선과 색 상자, 오른쪽에 넓은 그림 패널.
/// 원고에 핵심이 있으면 왼쪽은 핵심을 고정하고, 오른쪽은 설명·오개념과 그림1·그림2를 보여 준다.
/// 호롱(선생님)은 왼쪽, 학생 프로필은 오른쪽. 고양이 귀·은설/흑설 말풍선은 없다.
/// 아래 버튼은 한 줄: [그림 보기] [이전] 쪽 번호 [다음 / 개념 시작 / 이 유형으로 연습].
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_book.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_readable_choice.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';

class ElemConceptScreen extends StatefulWidget {
  const ElemConceptScreen({
    super.key,
    required this.title,
    required this.screens,
    this.finishLabel = '이 유형으로 연습',
    this.onFinish,
    this.wrapChoices = false,
    this.accumulateDialogue = false,
    this.recap,
    this.useTreeRecap = true,
  });

  final String title;

  /// 본편 Step 뒤에 여는 마지막 정리(공용 `concept_recap`). null 이면 [useTreeRecap] 일 때
  /// 원고의 같은 트리 `## 마지막 정리` 를 찾는다(없으면 예전과 똑같이 바로 끝난다).
  final ConceptRecap? recap;
  final bool useTreeRecap;
  final List<ElemScreen> screens;
  final String finishLabel;
  final bool wrapChoices;

  /// Keep the shared messenger transcript above the current dialogue beat.
  final bool accumulateDialogue;

  /// 마지막 쪽의 버튼. 없으면 `true` 를 돌려주며 화면을 닫는다.
  final VoidCallback? onFinish;

  @override
  State<ElemConceptScreen> createState() => _ElemConceptScreenState();
}

class _ElemConceptScreenState extends State<ElemConceptScreen> {
  var _page = 0;
  final Map<int, int> _picked = {};
  var _inRecap = false;

  ElemScreen get _screen =>
      widget.screens[_page.clamp(0, widget.screens.length - 1)];

  void _finish() {
    if (widget.onFinish != null) {
      widget.onFinish!();
    } else {
      Navigator.of(context).maybePop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.screens.map((sc) => sc.lessonPlan).whereType<ElemLessonPlan>().firstOrNull;
    if (plan != null && plan.steps.isNotEmpty) {
      final recap = widget.recap ?? (widget.useTreeRecap ? ElemConceptBook.recapFor(plan.treeId) : null);
      if (recap != null && _inRecap) {
        return ConceptRecapView(
          title: widget.title,
          recap: recap,
          finishLabel: widget.finishLabel,
          onFinish: _finish,
          onBack: () => setState(() => _inRecap = false),
        );
      }
      return ElemStepConceptView(
        title: widget.title,
        plan: plan,
        finishLabel: recap == null ? widget.finishLabel : kConceptRecapHeading,
        wrapChoices: widget.wrapChoices,
        accumulateDialogue: widget.accumulateDialogue,
        onFinish: recap == null ? _finish : () => setState(() => _inRecap = true),
      );
    }
    final n = widget.screens.length;
    if (n == 0) {
      return ElemPageScaffold(
        title: widget.title,
        right: '',
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              '이 유형은 별도 개념 안내 없이 바로 문제풀이로 이어져요.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        bottom: Row(
          children: [
            OutlinedButton(
              key: const ValueKey('elem-concept-empty-close'),
              style: elemOutlined(),
              onPressed: () => Navigator.of(context).maybePop(false),
              child: const Text('닫기'),
            ),
            const Spacer(),
            FilledButton(
              key: const ValueKey('elem-concept-finish'),
              style: elemFilled(),
              onPressed: _finish,
              child: Text(widget.finishLabel),
            ),
          ],
        ),
      );
    }
    final last = _page >= n - 1;
    final s = _screen;
    final figures = s.allFigures;
    final nextLabel = last
        ? widget.finishLabel
        : (_page == 0 && s.title == '단원 소개' ? '개념 시작' : '다음');
    return ElemPageScaffold(
      title: (s.title.isEmpty || s.title == widget.title) ? widget.title : '${widget.title} · ${s.title}',
      right: '${_page + 1} / $n쪽',
      showRightScale: s.keyPoints.isNotEmpty || figures.isNotEmpty,
      body: s.keyPoints.isNotEmpty ? _pinnedBody(s, figures) : _legacyBody(s, figures),
      bottom: Row(
        children: [
          if (figures.isNotEmpty) ...[
            OutlinedButton.icon(
              key: const ValueKey('elem-concept-figure'),
              style: elemOutlined(),
              onPressed: () => showElemFigure(context, figures.first),
              icon: const Icon(Icons.image_outlined),
              label: const Text('그림 보기'),
            ),
            const SizedBox(width: 10),
          ],
          OutlinedButton(
            key: const ValueKey('elem-concept-prev'),
            style: elemOutlined(),
            onPressed: _page == 0 ? null : () => setState(() => _page -= 1),
            child: const Text('이전'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < n; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _PageDot(
                        label: '${i + 1}',
                        current: i == _page,
                        onTap: () => setState(() => _page = i),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            key: ValueKey(last ? 'elem-concept-finish' : 'elem-concept-next'),
            style: elemFilled().copyWith(
              padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
              minimumSize: const WidgetStatePropertyAll(Size(96, 46)),
            ),
            onPressed: last ? _finish : () => setState(() => _page += 1),
            child: Text(nextLabel),
          ),
        ],
      ),
    );
  }

  Widget _legacyBody(ElemScreen s, List<ElemFigure> figures) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 46, child: ElemTextScalePane.left(child: _dialogueCard(s))),
        if (figures.isNotEmpty) ...[
          const SizedBox(width: 10),
          Expanded(
            flex: 54,
            child: ElemTextScalePane.right(
              child: ElemFigurePanel(
                key: ValueKey('elem-concept-figure-$_page'),
                figure: figures.first,
                initiallyOpen: s.figureOpen,
                emptyText: '',
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _pinnedBody(ElemScreen s, List<ElemFigure> figures) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 38, child: ElemTextScalePane.left(child: _keyPointsCard(s.keyPoints))),
        const SizedBox(width: 10),
        Expanded(
          flex: 62,
          child: ElemTextScalePane.right(
            child: Column(
              children: [
                Expanded(flex: figures.isEmpty ? 1 : 11, child: _dialogueCard(s)),
                if (figures.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Expanded(flex: 13, child: _figuresCard(figures)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _keyPointsCard(List<String> points) {
    return EyPaperCard(
      key: const ValueKey('elem-keypoints-panel'),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ElemPaneLabel('핵심'),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: points.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  ', style: TextStyle(color: EyChrome.seal, fontSize: 20, fontWeight: FontWeight.w900, height: 1.4)),
                    Expanded(
                      child: elemMathText(
                        points[index],
                        style: const TextStyle(color: EyChrome.ink, fontSize: 20, fontWeight: FontWeight.w800, height: 1.4),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialogueCard(ElemScreen s) {
    return EyPaperCard(
      key: ValueKey('elem-concept-page-$_page'),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: LayoutBuilder(
        builder: (context, c) => ListView(
          padding: EdgeInsets.zero,
          children: [
            for (final l in s.lines) ...[
              elemLineWidget(l, bubbleMax: c.maxWidth * 0.9),
              const SizedBox(height: 10),
            ],
            if (s.check != null) _check(s.check!, c.maxWidth),
          ],
        ),
      ),
    );
  }

  Widget _figuresCard(List<ElemFigure> figures) {
    if (figures.length == 1) {
      return ElemFigurePanel(
        key: ValueKey('elem-concept-figure-$_page'),
        figure: figures.first,
        initiallyOpen: true,
        emptyText: '',
      );
    }
    return EyPaperCard(
      key: ValueKey('elem-concept-figure-$_page'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        children: [
          const Align(alignment: Alignment.centerLeft, child: ElemPaneLabel('그림')),
          const SizedBox(height: 6),
          Expanded(
            child: Row(
              children: [
                for (var i = 0; i < figures.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      children: [
                        Text('그림${i + 1}', style: const TextStyle(color: EyChrome.inkSoft, fontSize: 14, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Expanded(
                          child: ColoredBox(
                            color: Colors.white,
                            child: Padding(padding: const EdgeInsets.all(6), child: ElemFigureView(figures[i])),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _check(ElemCheck check, double width) {
    final picked = _picked[_page];
    final done = picked != null;
    final ok = picked == check.answerIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.wrapChoices)
          for (var i = 0; i < check.choices.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ElemReadableChoice(
                text: check.choices[i],
                style: const TextStyle(color: EyChrome.ink, fontSize: 16, height: 1.25, fontWeight: FontWeight.w800),
                horizontalSpace: 24,
                buildOption: (label) => OutlinedButton(
                  key: ValueKey('elem-check-$i'),
                  style: elemOutlined().copyWith(
                    alignment: Alignment.centerLeft,
                    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 9)),
                    backgroundColor: WidgetStatePropertyAll(
                      !done ? EyChrome.paperCard : i == check.answerIndex ? EyChrome.choiceCorrect : i == picked ? EyChrome.choiceWrong : EyChrome.paperCard,
                    ),
                  ),
                  onPressed: () => setState(() => _picked[_page] = i),
                  child: label,
                ),
              ),
            )
        else
        Row(
          children: [
            for (var i = 0; i < check.choices.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  key: ValueKey('elem-check-$i'),
                  style: elemOutlined().copyWith(
                    backgroundColor: WidgetStatePropertyAll(
                      !done
                          ? EyChrome.paperCard
                          : i == check.answerIndex
                          ? EyChrome.choiceCorrect
                          : (i == picked ? EyChrome.choiceWrong : EyChrome.paperCard),
                    ),
                    foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
                  ),
                  onPressed: () => setState(() => _picked[_page] = i),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: elemMathText(check.choices[i]),
                  ),
                ),
              ),
            ],
          ],
        ),
        if (done) ...[
          const SizedBox(height: 8),
          Text(
            ok ? '맞았어요!' : '다시 볼까요?',
            style: TextStyle(
              color: ok ? EyChrome.correctInk : EyChrome.wrongInk,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          ElemBubble(
            key: const ValueKey('elem-check-reveal'),
            student: false,
            text: check.reveal,
            maxWidth: width * 0.9,
          ),
        ],
      ],
    );
  }
}

class _PageDot extends StatelessWidget {
  const _PageDot({
    required this.label,
    required this.current,
    required this.onTap,
  });

  final String label;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: current ? EyChrome.seal : EyChrome.paperDeep,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: current ? EyChrome.scheme.onPrimary : EyChrome.ink,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
