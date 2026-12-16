/// 개념정리 문제의 풀이 도움 화면 부품.
///
/// - [ElemAidPane]: 왼쪽 판. 세로 여유가 있으면 판 아래에 참고 자료 칸([ElemReferenceCard])을 붙이고,
///   모자라면 [문제 | 힌트] 탭으로 바꿔 힌트 그림을 보여 준다. 힌트 위에는 손으로 필기할 수 있다
///   (펜 · 지우개 · 되돌리기 · 지우기, 기존 [ElemInkController] · [ElemInkSurface] 재사용).
/// - [ElemWorkedPane]: 오른쪽 호롱 대화 칸. 호롱이 문제를 한 걸음씩 풀어 주는 예제.
///
/// 폰과 태블릿(짧은 변 600dp 이상)은 [ElemAidLayoutSpec] 으로 기준을 따로 둔다.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_solve_aid.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_tap_feedback.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// 참고 자료 한 장: 제목 이름표 + (그림 | 공식 줄). 칸이 넓으면 가로로, 좁으면 세로로 놓는다.
class ElemReferenceCard extends StatelessWidget {
  const ElemReferenceCard({
    super.key,
    required this.title,
    required this.lines,
    this.figure,
    this.fontSize = 18,
  });

  final String title;
  final List<String> lines;
  final ElemFigure? figure;
  final double fontSize;

  Widget _lines(double width) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < lines.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: i == lines.length - 1 ? 0 : 6),
                child: Container(
                  key: ValueKey('elem-ref-line-$i'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: EyChrome.keyFill,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: EyChrome.keyBorder),
                  ),
                  child: elemMathText(
                    lines[i],
                    style: TextStyle(
                      color: EyChrome.keyTitle,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 낮은 칸(폰 가로)용: 그림이 칸 높이를 거의 다 쓰고(비율은 그대로), 제목 · 식 · 그림 설명은 오른쪽에 작게 모은다.
  Widget _compact(BoxConstraints c, ElemFigure fig) {
    final figW = math.min(c.maxHeight * 1.05, c.maxWidth * 0.52);
    final cap = fig.caption.trim();
    return Row(
      key: const ValueKey('elem-ref-compact'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: figW, child: ElemFigureView(fig, showCaption: false)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: ElemPaneLabel(title),
              ),
              const SizedBox(height: 6),
              if (lines.isNotEmpty)
                Flexible(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: _lines(c.maxWidth - figW - 10),
                  ),
                ),
              if (cap.isNotEmpty) ...[
                const SizedBox(height: 6),
                elemMathText(
                  cap,
                  key: const ValueKey('elem-ref-caption'),
                  style: const TextStyle(color: EyChrome.inkSoft, fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final fig = figure;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EyChrome.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        child: LayoutBuilder(
          builder: (context, c) {
            // 낮고 넓은 칸(폰 가로)은 그림을 키우려고 좌우로 놓는다. 좌우 배치는 공간을 아끼려는 것이라 그 밖에는 쌓는다.
            if (fig != null && c.maxHeight < 240 && c.maxWidth >= 300) {
              return _compact(c, fig);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElemPaneLabel(title),
                ),
                const SizedBox(height: 6),
                Expanded(child: _regular(c, fig)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _regular(BoxConstraints outer, ElemFigure? fig) {
    return LayoutBuilder(
      builder: (context, c) {
        if (fig != null && lines.isNotEmpty) {
          // 좌우 배치는 공간을 아끼려는 것이라, 한쪽이 너무 좁아지면(합쳐서 480dp 미만) 위아래로 쌓는다.
          final wide = c.maxWidth >= 480 && c.maxWidth >= c.maxHeight * 1.25;
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 5, child: ElemFigureView(fig)),
                const SizedBox(width: 10),
                Expanded(
                  flex: 6,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _lines((c.maxWidth * 6 / 11) - 10),
                  ),
                ),
              ],
            );
          }
          // 쌓을 때는 그림이 남는 높이를 거의 다 쓰고(비율 유지), 식과 그림 설명은 그 아래 자기 높이만큼만 쓴다.
          final cap = fig.caption.trim();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ElemFigureView(fig, showCaption: false)),
              if (cap.isNotEmpty) ...[
                const SizedBox(height: 4),
                elemMathText(
                  cap,
                  key: const ValueKey('elem-ref-caption'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: EyChrome.inkSoft, fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ],
              const SizedBox(height: 6),
              // Flexible/Align 으로 감싸면 남는 높이를 그림과 반씩 나눠 그림이 줄어든다 — 식은 자기 높이만 쓰게 직접 둔다.
              _lines(c.maxWidth),
            ],
          );
        }
        if (fig != null) return ElemFigureView(fig);
        return Align(alignment: Alignment.topLeft, child: _lines(c.maxWidth));
      },
    );
  }
}

/// 힌트 위 필기 층. 획 좌표를 **칸 크기에 대한 비율(0~1)** 로 저장해서, 칸 크기가 바뀌어도(폰 가로 · 세로,
/// 탭 전환, 글자 크기) 그린 자리가 그림 위에서 같은 비율 자리에 남는다. 지우개 굵기 · 펜 굵기는 화면 픽셀 그대로.
class ElemHintInkSurface extends StatelessWidget {
  const ElemHintInkSurface({
    super.key,
    required this.controller,
    this.surfaceKey,
  });

  final ElemInkController controller;
  final Key? surfaceKey;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = math.max(1.0, c.maxWidth), h = math.max(1.0, c.maxHeight);
        Offset norm(Offset o) =>
            Offset((o.dx / w).clamp(0.0, 1.0), (o.dy / h).clamp(0.0, 1.0));
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final scaled = [
              for (final st in controller.strokes)
                ElemInkStroke(
                  points: [
                    for (final p in st.points) Offset(p.dx * w, p.dy * h),
                  ],
                  eraser: st.eraser,
                  pen: st.pen,
                ),
            ];
            return GestureDetector(
              key: surfaceKey,
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) => controller.beginStroke(norm(d.localPosition)),
              onPanUpdate: (d) => controller.appendPoint(norm(d.localPosition)),
              onPanEnd: (_) => controller.endStroke(),
              onPanCancel: controller.endStroke,
              child: CustomPaint(
                painter: ElemInkPainter(strokes: scaled, paper: false),
                child: const SizedBox.expand(),
              ),
            );
          },
        );
      },
    );
  }
}

/// 힌트 탭: 참고 그림 위에 투명 필기 층을 겹친다(항상 그릴 수 있고 도구 줄이 위에 있다).
///
/// [showToolbar] 가 거짓이면 도구 줄을 안 그린다(탭 줄 오른쪽에 따로 둘 때 — 폰에서 세로 공간을 아낀다).
class ElemHintPanel extends StatelessWidget {
  const ElemHintPanel({
    super.key,
    required this.aid,
    required this.ink,
    this.fontSize = 18,
    this.showToolbar = true,
  });

  final ElemSolveAid aid;
  final ElemInkController ink;
  final double fontSize;
  final bool showToolbar;

  @override
  Widget build(BuildContext context) {
    final ref = aid.reference;
    return Column(
      key: const ValueKey('elem-aid-hint'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showToolbar)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: ElemInkToolbar(controller: ink),
          ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ElemReferenceCard(
                  title: '힌트',
                  lines: ref?.lines ?? const [],
                  figure: aid.tabFigure,
                  fontSize: fontSize,
                ),
                ElemHintInkSurface(
                  controller: ink,
                  surfaceKey: const ValueKey('elem-hint-ink'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 왼쪽 판 + 참고 칸 / 힌트 탭. [board] 는 이미 필기 층을 입힌 왼쪽 판이다.
///
/// [contentKey] 가 칠판 글 묶음(자연 높이를 가진 Column)에 붙어 있으면 그 높이로 남는 공간을 재고,
/// 없으면(그림 판 등) 남는 공간이 없다고 보고 탭으로 간다.
class ElemAidPane extends StatefulWidget {
  const ElemAidPane({
    super.key,
    required this.aid,
    required this.board,
    required this.hintInk,
    required this.resetKey,
    this.contentKey,
    this.contentChrome = 72,
  });

  final ElemSolveAid aid;
  final Widget board;
  final ElemInkController hintInk;

  /// 장면이 바뀌면 탭을 「문제」로 되돌린다.
  final String resetKey;
  final GlobalKey? contentKey;

  /// 칠판 글 묶음 바깥의 높이: 필기 켜기 줄(약 38) + 카드 안쪽 여백 · 테두리(약 28) + 여유.
  final double contentChrome;

  @override
  State<ElemAidPane> createState() => _ElemAidPaneState();
}

class _ElemAidPaneState extends State<ElemAidPane> {
  final _boardKey = GlobalKey();
  var _inline = false;
  var _tab = 0; // 0 문제 · 1 힌트
  double _panelH = 0;
  var _measureQueued = false;

  @override
  void didUpdateWidget(covariant ElemAidPane old) {
    super.didUpdateWidget(old);
    if (old.resetKey != widget.resetKey) _tab = 0;
  }

  void _queueMeasure(double total, ElemAidLayoutSpec spec) {
    if (_measureQueued) return;
    _measureQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureQueued = false;
      if (!mounted) return;
      final box = widget.contentKey?.currentContext?.findRenderObject();
      final natural = box is RenderBox && box.hasSize
          ? box.size.height + widget.contentChrome
          : total;
      final spare = total - natural;
      final wantInline =
          widget.aid.reference != null &&
          spec.fitsInline(spare, wasInline: _inline);
      final h = spec.panelHeight(spare - spec.gap);
      if (wantInline != _inline || (wantInline && (h - _panelH).abs() > 1)) {
        setState(() {
          _inline = wantInline;
          _panelH = h;
        });
      }
    });
  }

  ButtonStyle _tabStyle({required bool on}) => elemOutlined().copyWith(
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    ),
    minimumSize: const WidgetStatePropertyAll(Size(64, 34)),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: VisualDensity.compact,
    backgroundColor: WidgetStatePropertyAll(
      on ? EyChrome.seal : EyChrome.paperDeep,
    ),
    foregroundColor: WidgetStatePropertyAll(
      on ? EyChrome.scheme.onPrimary : EyChrome.ink,
    ),
    side: WidgetStatePropertyAll(
      BorderSide(color: on ? EyChrome.seal : EyChrome.line),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final aid = widget.aid;
    if (!aid.hasPanel) return widget.board;
    final spec = ElemAidLayoutSpec.forShortSide(
      MediaQuery.sizeOf(context).shortestSide,
    );
    final board = KeyedSubtree(key: _boardKey, child: widget.board);
    return LayoutBuilder(
      builder: (context, c) {
        if (c.hasBoundedHeight) _queueMeasure(c.maxHeight, spec);
        final ref = aid.reference;
        if (_inline && ref != null) {
          return Column(
            key: const ValueKey('elem-aid-inline'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: board),
              SizedBox(height: spec.gap),
              ElemAppear(
                key: const ValueKey('elem-aid-reference-appear'),
                duration: const Duration(milliseconds: 180),
                offset: const Offset(0, 0.04),
                child: SizedBox(
                  key: const ValueKey('elem-aid-reference'),
                  height: _panelH,
                  child: ElemReferenceCard(
                    title: ref.title,
                    lines: ref.lines,
                    figure: ref.figure,
                    fontSize: spec.tablet ? 18 : 15,
                  ),
                ),
              ),
            ],
          );
        }
        return Column(
          key: const ValueKey('elem-aid-tabs'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: spec.tabBar,
              child: Row(
                children: [
                  ElemTapScale(
                    child: TextButton(
                      key: const ValueKey('elem-aid-tab-problem'),
                      style: _tabStyle(on: _tab == 0),
                      onPressed: () => setState(() => _tab = 0),
                      child: const Text('문제'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ElemTapScale(
                    child: TextButton(
                      key: const ValueKey('elem-aid-tab-hint'),
                      style: _tabStyle(on: _tab == 1),
                      onPressed: () => setState(() => _tab = 1),
                      child: const Text('힌트'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (_tab == 1)
                    // 힌트 탭: 도구 줄을 탭 줄 오른쪽에 한 줄로 둔다(좁으면 줄여서 맞춘다).
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ElemInkToolbar(controller: widget.hintInk),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: Text(
                        '막히면 「힌트」를 눌러 봐요',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: EyChrome.inkSoft,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _tab,
                sizing: StackFit.expand,
                children: [
                  board,
                  ElemHintPanel(
                    aid: aid,
                    ink: widget.hintInk,
                    fontSize: spec.tablet ? 18 : 15,
                    showToolbar: false,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 호롱이 풀어 주는 예제(오른쪽 대화 칸). 「다음 풀이」를 누를 때마다 호롱 말풍선 하나와 칠판 줄이 늘어난다.
class ElemWorkedPane extends StatefulWidget {
  const ElemWorkedPane({
    super.key,
    required this.example,
    required this.question,
    required this.answer,
    required this.shown,
    required this.onNext,
    this.maxWidth = 460,
  });

  final ElemWorkedExample example;
  final String question;
  final String answer;

  /// 지금까지 보인 풀이 걸음 수.
  final int shown;
  final VoidCallback onNext;
  final double maxWidth;

  @override
  State<ElemWorkedPane> createState() => _ElemWorkedPaneState();
}

class _ElemWorkedPaneState extends State<ElemWorkedPane> {
  final _tail = GlobalKey();

  final _timers = <Timer>[];

  /// 폰처럼 칸이 낮으면 「다음 풀이」 단추가 화면 밖에 있을 수 있어, 처음 나타날 때와 걸음이 늘 때마다 맨 아래로 끌어온다.
  /// 위쪽 호롱 말풍선이 「입력 중…」 뒤에 늦게 자라므로 한 번에 끝내지 않고 조금씩 늦춰 몇 번 맞춘다.
  void _scrollToTail() {
    void go() {
      final ctx = _tail.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 160),
          alignment: 1.0,
        );
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => go());
    for (final ms in const [350, 900, 1700]) {
      _timers.add(Timer(Duration(milliseconds: ms), go));
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollToTail();
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ElemWorkedPane old) {
    super.didUpdateWidget(old);
    if (old.shown != widget.shown) _scrollToTail();
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.example.steps;
    final n = steps.length;
    final shown = widget.shown.clamp(0, n);
    final done = shown >= n;
    return Column(
      key: const ValueKey('elem-worked-pane'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: ElemPaneLabel('예제 · 호롱이가 먼저 풀어요'),
        ),
        const SizedBox(height: 6),
        elemMathText(
          widget.question,
          key: const ValueKey('elem-worked-question'),
          style: const TextStyle(
            color: EyChrome.ink,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < shown; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            // 새 말풍선만 짧게 나타난다(이미 보인 것은 다시 움직이지 않는다).
            child: ElemAppear(
              key: ValueKey('elem-worked-appear-$i'),
              duration: const Duration(milliseconds: 180),
              child: ElemBubble(
                key: ValueKey('elem-worked-say-$i'),
                student: false,
                text: steps[i].say,
                maxWidth: widget.maxWidth,
              ),
            ),
          ),
        if (done) ...[
          ElemAppear(
            key: const ValueKey('elem-worked-answer-appear'),
            duration: const Duration(milliseconds: 180),
            child: Container(
              key: const ValueKey('elem-worked-answer'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: EyChrome.choiceCorrect,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: EyChrome.coreBorder.withValues(alpha: 0.5),
                ),
              ),
              child: elemMathText(
                '답: ${widget.answer}',
                style: const TextStyle(
                  color: EyChrome.correctInk,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '이제 다음 문제는 직접 풀어 봐요.',
            key: ValueKey('elem-worked-handoff'),
            style: TextStyle(
              color: EyChrome.inkSoft,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ] else
          Align(
            alignment: Alignment.centerLeft,
            child: ElemTapScale(
              child: FilledButton(
                key: const ValueKey('elem-worked-next'),
                style: elemFilled().copyWith(
                  minimumSize: const WidgetStatePropertyAll(Size(140, 40)),
                ),
                onPressed: widget.onNext,
                child: Text(shown == 0 ? '풀이 시작 (0/$n)' : '다음 풀이 ($shown/$n)'),
              ),
            ),
          ),
        SizedBox(key: _tail, height: 1),
      ],
    );
  }
}
