/// 안내 그래프 판: 개념 화면 왼쪽에 그래프와 칠판 식 · 규칙 · 계산 줄을 한 판에 함께 보인다.
///
/// 호롱이 말(장면)이 바뀔 때마다 [figure] 가 다음 모습으로 바뀌어 말과 그림이 맞는다.
/// 폰(가로로 넓은 칸)은 그림 | 글, 태블릿(세로로 긴 칸)은 위 그림 / 아래 글로 나눈다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_plane_guide.dart' show elemGuideView;
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_infographic.dart' show showElemFigureZoom;
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

class ElemGuideBoard extends StatelessWidget {
  const ElemGuideBoard({
    super.key,
    required this.figure,
    required this.label,
    this.expr = '',
    this.rule = '',
    this.done = const [],
    this.current = '',
  });

  final ElemFigure figure;
  final String label;
  final String expr;
  final String rule;
  final List<String> done;
  final String current;

  /// 그림 칸의 가로 : 세로(대략). 그림이 납작하면(수직선 등) 그림 칸을 낮추고 글 칸을 넓힌다.
  double get _aspect {
    final f = figure;
    if (f is! ElemPlaneFigure) return 1;
    final (x0, x1, y0, y1) = elemGuideView(f);
    return ((x1 - x0) * 50 + 50) / ((y1 - y0) * 50 + 50);
  }

  bool get _isNumberLine => figure is ElemPlaneFigure && (figure as ElemPlaneFigure).numberLine;

  bool get _hasText => expr.isNotEmpty || rule.isNotEmpty || done.isNotEmpty || current.isNotEmpty;

  Widget _figure(BuildContext context, {bool caption = true}) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const ValueKey('elem-figure-tap'),
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            ElemPageSfx.play(ElemSfxEvent.infographicOpen);
            showElemFigureZoom(context, figure, title: label);
          },
          child: Ink(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: EyChrome.line)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
              child: ElemFigureView(figure, key: const ValueKey('elem-board-figure'), showCaption: caption),
            ),
          ),
        ),
      );

  Widget _text({required bool compact, bool caption = false}) {
    final big = compact ? 16.0 : 26.0;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (caption && figure.caption.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: elemMathText(
                figure.caption,
                textAlign: TextAlign.center,
                style: TextStyle(color: EyChrome.inkSoft, fontSize: compact ? 12 : 15, fontWeight: FontWeight.w800, height: 1.3),
              ),
            ),
          if (expr.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: elemMathText(
                expr,
                key: const ValueKey('elem-board-expr'),
                textAlign: TextAlign.center,
                style: TextStyle(color: EyChrome.ink, fontSize: big, fontWeight: FontWeight.w900, height: 1.25),
              ),
            ),
          if (rule.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: EyChrome.keyFill,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: EyChrome.keyBorder),
              ),
              child: elemMathText(
                rule,
                textAlign: TextAlign.center,
                style: TextStyle(color: EyChrome.keyTitle, fontSize: compact ? 12 : 16, fontWeight: FontWeight.w800, height: 1.3),
              ),
            ),
          for (var i = 0; i < done.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: elemMathText(
                done[i],
                key: ValueKey('elem-board-done-$i'),
                style: TextStyle(color: EyChrome.inkSoft, fontSize: compact ? 13 : 20, fontWeight: FontWeight.w800, height: 1.3),
              ),
            ),
          if (current.isNotEmpty)
            Container(
              key: const ValueKey('elem-board-work'),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: EyChrome.choiceCorrect.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: EyChrome.coreBorder.withValues(alpha: 0.35)),
              ),
              child: elemMathText(
                current,
                textAlign: TextAlign.center,
                style: TextStyle(color: EyChrome.ink, fontSize: compact ? 15 : 22, fontWeight: FontWeight.w900, height: 1.25),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 폰처럼 낮은 칸에서는 제목 딱지를 빼서 그림 칸을 넓힌다(Step 칩이 제목을 대신 알려 준다).
    return LayoutBuilder(builder: (context, outer) => _card(context, compact: outer.maxHeight < 330));
  }

  Widget _card(BuildContext context, {required bool compact}) {
    return EyPaperCard(
      key: const ValueKey('elem-chalkboard'),
      padding: compact ? const EdgeInsets.fromLTRB(8, 6, 8, 6) : const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!compact) ...[
            Align(alignment: Alignment.centerLeft, child: ElemPaneLabel(label)),
            const SizedBox(height: 8),
          ],
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth > c.maxHeight * 1.25 && !_isNumberLine;
                if (wide) {
                  final fw = (c.maxHeight * _aspect).clamp(150.0, c.maxWidth * 0.62);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(width: fw, child: _figure(context, caption: false)),
                      const SizedBox(width: 8),
                      Expanded(child: Center(child: _text(compact: true, caption: true))),
                    ],
                  );
                }
                if (!_hasText && !wide && !_isNumberLine) return _figure(context);
                if (_isNumberLine) {
                  // 수직선은 납작해서 그림 칸을 낮추고, 남는 칸은 가운데로 모아 빈칸이 위아래로 벌어지지 않게 한다.
                  final fh = (c.maxWidth / (c.maxHeight < 260 ? 4.0 : 2.6)).clamp(100.0, 260.0);
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: fh, child: _figure(context)),
                      const SizedBox(height: 8),
                      Flexible(child: _text(compact: c.maxWidth < 520)),
                    ],
                  );
                }
                final fh = ((c.maxWidth - 8) / _aspect + 34).clamp(140.0, c.maxHeight * 0.72);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: fh, child: _figure(context)),
                    const SizedBox(height: 8),
                    Expanded(child: _text(compact: c.maxWidth < 520)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
