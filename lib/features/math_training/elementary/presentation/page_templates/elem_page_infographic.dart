/// infographic (인포그래픽): 그림 중심 페이지.
///
/// 왼쪽에 그림 카드, 오른쪽에 호롱 해설. 그림을 누르면 별도 창이 열려 크게 보인다
/// (두 손가락으로 확대·이동, 닫기 버튼). 그림 카드·크게 보기 창은 [ElemFigureCard] 와
/// [showElemFigureZoom] 으로 다른 템플릿에서도 그대로 쓴다.
///
/// 원고:
///   ## Step 2 약속 한눈에 보기
///   형식: 인포그래픽
///   호롱: 약속을 그림으로 볼까?
///   그림: mix02_flow
///   호롱: 첫째는 ( ) 안, 둘째는 × ÷ ...
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_dialogue.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

Widget buildElemPageInfographic(ElemPageContext c, {int figureFlex = 12, int chatFlex = 9, String labelPrefix = ''}) {
  final figure = c.figure;
  if (figure == null) return buildElemPageDialogue(c);
  return Row(
    key: const ValueKey('elem-page-infographic'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: figureFlex,
        child: ElemTextScalePane.left(
          child: ElemInkLayer(child: ElemFigureCard(figure: figure, label: '$labelPrefix${c.step.title}')),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(flex: chatFlex, child: ElemTextScalePane.right(child: c.chat())),
    ],
  );
}

/// 종이 카드 안의 흰 그림판. 누르면 [showElemFigureZoom] 이 열린다.
class ElemFigureCard extends StatelessWidget {
  const ElemFigureCard({super.key, required this.figure, required this.label, this.cardKey});

  final ElemFigure figure;
  final String label;

  /// 종이 카드에 붙일 키(기존 화면 키를 이어 받을 때).
  final Key? cardKey;

  /// 카드가 이보다 낮으면(가로 폰 · 큰 글자) 머리 줄을 한 줄로 줄이고 여백을 좁혀 그림 칸을 넓힌다(2026-12-05).
  static const compactBelow = 300.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final compact = c.hasBoundedHeight && c.maxHeight < compactBelow;
      return EyPaperCard(
        key: cardKey,
        padding: compact ? const EdgeInsets.fromLTRB(10, 7, 10, 8) : const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Flexible(child: compact ? _OneLineLabel(label) : ElemPaneLabel(label)),
                const Spacer(),
                const Icon(Icons.zoom_out_map_rounded, size: 18, color: EyChrome.inkSoft),
                if (!compact) ...[
                  const SizedBox(width: 4),
                  const Text(
                    '눌러서 크게',
                    style: TextStyle(color: EyChrome.inkSoft, fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ],
              ],
            ),
            SizedBox(height: compact ? 5 : 10),
            Expanded(
              child: Material(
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
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: EyChrome.line),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(compact ? 4 : 10),
                      child: ElemFigureView(figure, key: const ValueKey('elem-board-figure')),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// 낮은 카드용 이름표: 한 줄, 넘치면 말줄임(큰 글자에서 두 줄로 그림 칸을 먹지 않게).
class _OneLineLabel extends StatelessWidget {
  const _OneLineLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
        decoration: BoxDecoration(color: EyChrome.seal, borderRadius: BorderRadius.circular(6)),
        child: elemMathText(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900),
        ),
      );
}

/// 그림을 별도 전체 화면 창으로 크게 보여 준다. 두 손가락으로 확대·이동, 닫기 버튼.
Future<void> showElemFigureZoom(BuildContext context, ElemFigure figure, {String title = ''}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: '닫기',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (ctx, a1, a2) => _ElemFigureZoomPage(figure: figure, title: title),
    transitionBuilder: (ctx, anim, a2, child) {
      final curve = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curve,
        child: ScaleTransition(scale: Tween<double>(begin: 0.94, end: 1).animate(curve), child: child),
      );
    },
  );
}

class _ElemFigureZoomPage extends StatelessWidget {
  const _ElemFigureZoomPage({required this.figure, required this.title});

  final ElemFigure figure;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EyChrome.theme(Theme.of(context)),
      child: Material(
        key: const ValueKey('elem-figure-zoom-page'),
        color: EyChrome.paper,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      Expanded(
                        child: elemMathText(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: EyChrome.ink, fontSize: ElemText.title, fontWeight: FontWeight.w900),
                        ),
                      ),
                      const Text(
                        '두 손가락으로 확대',
                        style: TextStyle(color: EyChrome.inkSoft, fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        key: const ValueKey('elem-figure-zoom-close'),
                        tooltip: '닫기',
                        onPressed: () {
                          ElemPageSfx.play(ElemSfxEvent.infographicClose);
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.close_rounded, color: EyChrome.ink),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ColoredBox(
                      color: Colors.white,
                      child: InteractiveViewer(
                        key: const ValueKey('elem-figure-zoom-viewer'),
                        minScale: 1,
                        maxScale: 5,
                        boundaryMargin: const EdgeInsets.all(80),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: ElemFigureView(figure),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}