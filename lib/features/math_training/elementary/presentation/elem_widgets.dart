/// 초등 개념·연습 화면 공통 위젯.
///
/// 디자인은 과학학습소 「역학과 에너지」 화면을 그대로 따른다:
/// 색·버튼·테마는 [EyChrome], 종이 카드는 [EyPaperCard] 를 재사용한다.
/// 저학년용으로 글씨를 키우고 그림 영역을 넓혔다. 고양이 귀·은설/흑설 말풍선은 없다.
/// 개념 대화는 메신저 말풍선이다. 호롱(선생님)은 왼쪽, 학생 프로필은 오른쪽.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink_pages.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/popup_figure_button.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_sound_settings.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';

/// 저학년 글자 크기. 칠판 짧은 식은 수학 학습소 개념 화면과 같고(30), 긴 본문만 줄인다.
abstract final class ElemText {
  static const double bubble = 21;
  static const double box = 20;
  static const double prompt = 24;
  static const double button = 18;
  static const double title = 19;

  /// 수학 학습소 개념 칠판의 짧은 식.
  static const double boardExpr = 30;

  /// 긴 칠판 본문(과학 「오늘의 핵심」 요약 등). 규칙 칸 16과 호롱 대사 21 사이.
  static const double boardBody = 17;

  /// 이보다 짧고 구간 구분(┃)이 없으면 짧은 식으로 본다.
  static const int boardExprMaxChars = 40;

  /// 짧은 식은 [boardExpr], 긴 문장·구간 요약은 [boardBody].
  static double boardSize(String text) {
    final compact = text.replaceAll(RegExp(r'\s+'), '');
    if (compact.length <= boardExprMaxChars && !text.contains('┃')) return boardExpr;
    return boardBody;
  }
}

/// 저학년용으로 글씨를 키운 버튼 모양(색 쌍은 EyChrome 그대로).
ButtonStyle elemFilled() => EyChrome.filled().copyWith(
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontWeight: FontWeight.w900, fontSize: ElemText.button, fontFamily: 'Roboto', fontFamilyFallback: AppTypography.fontFallback),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(72, 46)),
    );

ButtonStyle elemOutlined() => EyChrome.outlined().copyWith(
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontWeight: FontWeight.w900, fontSize: ElemText.button, fontFamily: 'Roboto', fontFamilyFallback: AppTypography.fontFallback),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(64, 46)),
    );

/// 종이 바탕 화면 틀: 머리줄 + 본문 + (선택) 아래 버튼 한 줄.
class ElemPageScaffold extends StatelessWidget {
  const ElemPageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.right = '',
    this.trailing,
    this.bottom,
    this.onBack,
    this.actions = const [],
    this.showLeftScale = true,
    this.showRightScale = true,
  });

  final String title;
  final String right;
  final Widget? trailing;
  final Widget body;
  final Widget? bottom;
  final VoidCallback? onBack;

  /// 뒤로가기 버튼 바로 옆에 놓는 작은 버튼들(예: 읽어주기 켬/끔).
  final List<Widget> actions;

  /// 상단 줄 왼쪽(뒤로가기 옆) 글자 크기 단추.
  final bool showLeftScale;

  /// 상단 줄 오른쪽 글자 크기 단추. 오른쪽이 연습장뿐이면 끈다.
  final bool showRightScale;

  @override
  Widget build(BuildContext context) {
    return ElemTextScaleHost(
      child: Theme(
        data: EyChrome.theme(Theme.of(context)),
        child: Scaffold(
          backgroundColor: EyChrome.paper,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 42,
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: '뒤로',
                          onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back, color: EyChrome.ink),
                        ),
                        if (showLeftScale) const ElemTextScaleButtons(side: ElemTextScaleSide.left),
                        ...actions,
                        const ElemSoundSettingsButton(),
                        const SizedBox(width: 4),
                        Expanded(
                          // 제목의 지수 · 분수 · 근호(`y = ax^{2}`)는 수식으로 그린다.
                          child: elemMathText(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: EyChrome.ink,
                              fontSize: ElemText.title,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        if (showRightScale) const ElemTextScaleButtons(side: ElemTextScaleSide.right),
                        if (right.isNotEmpty)
                          ElemBaseTextScale.chipAtEndOf(context)
                              // 사회 화면: 칩을 상단 바 오른쪽 끝에 붙인다(제목이 남는 칸을 다 차지).
                              ? ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 190),
                                  child: Text(
                                    right,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(color: EyChrome.inkSoft, fontSize: 15, fontWeight: FontWeight.w800),
                                  ),
                                )
                              : Flexible(
                                  child: Text(
                                    right,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(
                                      color: EyChrome.inkSoft,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                        ?trailing,
                        SizedBox(width: MediaQuery.sizeOf(context).width <= 320 ? 4 : 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(child: body),
                  if (bottom != null) ...[
                    const SizedBox(height: 8),
                    bottom!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 지금 읽어 주는 대사. 말풍선이 이 값과 같으면 살짝 강조한다.
class ElemSpeechHighlightScope extends InheritedWidget {
  const ElemSpeechHighlightScope({
    super.key,
    required this.text,
    required this.student,
    required super.child,
  });

  final String? text;
  final bool student;

  static ElemSpeechHighlightScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ElemSpeechHighlightScope>();

  bool matches(String line, bool isStudent) =>
      text != null && text!.isNotEmpty && text == line && student == isStudent;

  @override
  bool updateShouldNotify(ElemSpeechHighlightScope old) =>
      text != old.text || student != old.student;
}

/// 메신저 말풍선. 호롱(선생님)은 왼쪽, 학생 프로필은 오른쪽. 색은 EyChrome 을 쓴다.
class ElemBubble extends StatefulWidget {
  const ElemBubble({super.key, required this.student, required this.text, this.maxWidth = 520});

  final bool student;
  final String text;
  final double maxWidth;

  @override
  State<ElemBubble> createState() => _ElemBubbleState();
}

class _ElemBubbleState extends State<ElemBubble> {
  String _name = '학생';

  @override
  void initState() {
    super.initState();
    if (widget.student) {
      elemStudentLabel().then((v) {
        if (mounted && v.isNotEmpty) setState(() => _name = v);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(16);
    const tight = Radius.circular(4);
    const avatarSize = 44.0;
    const gapW = 8.0;
    final student = widget.student;
    final highlighted = ElemSpeechHighlightScope.maybeOf(context)?.matches(widget.text, student) ?? false;
    final bubbleMax = (widget.maxWidth - avatarSize - gapW).clamp(96.0, widget.maxWidth);
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: bubbleMax),
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      decoration: BoxDecoration(
        color: student ? EyChrome.studentBubble : EyChrome.teacherBubble,
        borderRadius: BorderRadius.only(
          topLeft: r,
          topRight: r,
          bottomLeft: student ? r : tight,
          bottomRight: student ? tight : r,
        ),
        border: highlighted ? Border.all(color: EyChrome.seal, width: 2) : null,
        boxShadow: highlighted
            ? [BoxShadow(color: EyChrome.seal.withValues(alpha: 0.28), blurRadius: 8, spreadRadius: 1)]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            student ? _name : '호롱',
            style: TextStyle(
              color: student ? EyChrome.studentName : EyChrome.teacherName,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          elemEmphasisText(
            widget.text,
            style: TextStyle(
              color: student ? EyChrome.studentInk : EyChrome.teacherInk,
              fontSize: ElemText.bubble,
              height: 1.35,
              fontWeight: FontWeight.w700,
            ),
            // 「**핵심어**」: 더 굵게 · 진한 색 · 옅은 형광 바탕.
            emphasisStyle: TextStyle(
              color: student ? EyChrome.studentName : EyChrome.coreTitle,
              fontWeight: FontWeight.w900,
              backgroundColor: (student ? EyChrome.studentName : EyChrome.keyBorder).withValues(alpha: 0.18),
            ),
          ),
        ],
      ),
    );
    const gap = SizedBox(width: 8);
    return Align(
      alignment: student ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!student) ...[const ElemHollongAvatar(size: 44), gap],
          Flexible(child: bubble),
          if (student) ...[gap, const ElemStudentAvatar(size: 44)],
        ],
      ),
    );
  }
}

/// 색 상자: 빨강 「핵심 문답」 · 초록 「왜 그럴까?」 · 노랑 「기억할 것」.
class ElemPointBox extends StatelessWidget {
  const ElemPointBox({super.key, required this.kind, required this.text});

  final ElemLineKind kind;
  final String text;

  @override
  Widget build(BuildContext context) {
    final (title, icon, border, fill, titleColor) = switch (kind) {
      ElemLineKind.core => ('핵심 문답', Icons.star_rounded, EyChrome.coreBorder, EyChrome.coreFill, EyChrome.coreTitle),
      ElemLineKind.why => ('왜 그럴까?', Icons.help_outline_rounded, EyChrome.whyBorder, EyChrome.whyFill, EyChrome.whyTitle),
      _ => ('기억할 것', Icons.push_pin_rounded, EyChrome.keyBorder, EyChrome.keyFill, EyChrome.keyTitle),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: titleColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(color: titleColor, fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 4),
          elemMathText(
            text,
            style: const TextStyle(
              color: EyChrome.ink,
              fontSize: ElemText.box,
              height: 1.35,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// 한 줄을 종류에 맞게 그린다.
Widget elemLineWidget(ElemLine line, {double bubbleMax = 520}) => switch (line.kind) {
      ElemLineKind.student => ElemBubble(student: true, text: line.text, maxWidth: bubbleMax),
      ElemLineKind.teacher => ElemBubble(student: false, text: line.text, maxWidth: bubbleMax),
      ElemLineKind.intro => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: elemMathText(
            line.text,
            style: const TextStyle(
              color: EyChrome.ink,
              fontSize: ElemText.prompt,
              height: 1.4,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      _ => ElemPointBox(kind: line.kind, text: line.text),
    };

/// 작은 이름표(EY 화면의 PaneLabel 과 같은 모양).
class ElemPaneLabel extends StatelessWidget {
  const ElemPaneLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: EyChrome.seal, borderRadius: BorderRadius.circular(6)),
      child: elemMathText(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900),
      ),
    );
  }
}

/// 그림을 크게 여는 팝업(확장한 [PopupFigureButton] 사용).
void showElemFigure(BuildContext context, ElemFigure figure) {
  PopupFigureButton.show(
    context,
    figureBuilder: (_) => ElemFigureView(figure),
    caption: '',
  );
}

/// 옆 그림 패널. 그림은 본문 글 사이에 넣지 않고 여기에만 띄운다.
class ElemFigurePanel extends StatefulWidget {
  const ElemFigurePanel({
    super.key,
    required this.figure,
    this.initiallyOpen = true,
    this.emptyText = '그림 없이 문장만 읽고 풀어요.',
    this.label = '그림',
    this.hideComputedLabels = false,
  });

  final ElemFigure? figure;
  final bool initiallyOpen;
  final String emptyText;
  final String label;
  final bool hideComputedLabels;

  @override
  State<ElemFigurePanel> createState() => _ElemFigurePanelState();
}

class _ElemFigurePanelState extends State<ElemFigurePanel> {
  late bool _pad = widget.figure == null || !widget.initiallyOpen;
  final _padInk = ElemInkPages();
  final _figInk = ElemInkController();

  @override
  void dispose() {
    _padInk.dispose();
    _figInk.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ElemFigurePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.figure != widget.figure) {
      _pad = widget.figure == null;
      _padInk.reset();
      _figInk.reset();
    }
  }

  void _showFigure() {
    if (widget.figure == null) return;
    setState(() => _pad = false);
  }

  void _showPad() => setState(() => _pad = true);

  ButtonStyle _tabStyle({required bool on}) => elemOutlined().copyWith(
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10, vertical: 4)),
        minimumSize: const WidgetStatePropertyAll(Size(52, 32)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        backgroundColor: WidgetStatePropertyAll(on ? EyChrome.seal : EyChrome.paperDeep),
        foregroundColor: WidgetStatePropertyAll(on ? EyChrome.scheme.onPrimary : EyChrome.ink),
        side: WidgetStatePropertyAll(BorderSide(color: on ? EyChrome.seal : EyChrome.line)),
      );

  @override
  Widget build(BuildContext context) {
    final fig = widget.figure;
    final showPad = _pad || fig == null;
    return EyPaperCard(
      key: const ValueKey('elem-figure-panel'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (fig != null) ...[
                TextButton(
                  key: const ValueKey('elem-side-tab-figure'),
                  style: _tabStyle(on: !showPad),
                  onPressed: _showFigure,
                  child: Text(widget.label),
                ),
                const SizedBox(width: 6),
                TextButton(
                  key: const ValueKey('elem-side-tab-pad'),
                  style: _tabStyle(on: showPad),
                  onPressed: _showPad,
                  child: const Text('연습장'),
                ),
              ] else
                Tooltip(message: widget.emptyText, child: const ElemPaneLabel('연습장')),
              const Spacer(),
              if (showPad) ElemInkPageControls(pages: _padInk),
              if (fig != null && !showPad)
                PopupFigureButton(
                  key: const ValueKey('elem-figure-zoom'),
                  label: '크게 보기',
                  style: elemOutlined(),
                  figureBuilder: (_) => ElemFigureView(fig, hideComputedLabels: widget.hideComputedLabels),
                ),
            ],
          ),
          const SizedBox(height: 6),
          // 쪽 넘김은 제목 줄에, 그림 위 필기 도구만 바깥 줄에 둔다.
          if (!(fig == null || showPad)) ...[
            ElemInkToolbar(controller: _figInk),
            const SizedBox(height: 6),
          ],
          Expanded(
            child: fig == null || showPad
                ? ElemPagedScratchPad(pages: _padInk, showPageControls: false, surfaceKey: const ValueKey('elem-scratch-pad'))
                : DecoratedBox(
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
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: ElemFigureView(fig, hideComputedLabels: widget.hideComputedLabels),
                          ),
                          ElemInkSurface(
                            controller: _figInk,
                            paper: false,
                            surfaceKey: const ValueKey('elem-figure-ink'),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// 한 회 문항 수 고르기: [문제 수] [10문제] [20문제] [30문제] 를 가로 한 줄로.
/// 고른 버튼은 채운 버튼(테마 onPrimary 글자), 나머지는 테두리 버튼.
class ElemCountPicker extends StatelessWidget {
  const ElemCountPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = '문제 수',
    this.compact = false,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final String label;
  final bool compact;

  static const List<int> options = [10, 20, 30];

  @override
  Widget build(BuildContext context) {
    ButtonStyle countStyle(ButtonStyle base) => base.copyWith(
      minimumSize: const WidgetStatePropertyAll(Size(64, 40)),
      padding: compact ? const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 10),
      ) : null,
    );
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      key: const ValueKey('elem-count-picker'),
      children: [
        Text(
          label,
          style: const TextStyle(color: EyChrome.ink, fontSize: 16, fontWeight: FontWeight.w900),
        ),
        for (final n in options) ...[
          n == value
              ? FilledButton(
                  key: ValueKey('elem-count-$n'),
                  style: countStyle(elemFilled()),
                  onPressed: () => onChanged(n),
                  child: Text('$n문제'),
                )
              : OutlinedButton(
                  key: ValueKey('elem-count-$n'),
                  style: countStyle(elemOutlined()),
                  onPressed: () => onChanged(n),
                  child: Text('$n문제'),
                ),
        ],
      ],
    );
  }
}
