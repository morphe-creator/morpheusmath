import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/templates/concept_txt/concept_comic.dart';

/// One reusable 2×2 art sheet; steps decide how many panels have been revealed.
void registerConceptComicFigure() {
  if (ElemExternalFigures.has(kConceptComicFigure)) return;
  ElemExternalFigures.register(kConceptComicFigure, (context, figure) {
    final args = figure.args;
    final focus = args.length == 3 && args.last == 'focus';
    final count = args.length == 2 || focus ? int.tryParse(args[1]) : null;
    if (count == null || count < 1 || count > 4) {
      return const Center(child: Icon(Icons.image_not_supported_outlined));
    }
    return focus
        ? ConceptComicFocus(asset: args.first, panel: count)
        : ConceptComicAtlas(asset: args.first, visibleCount: count);
  });
}

class ConceptComicAtlas extends StatelessWidget {
  const ConceptComicAtlas({
    super.key,
    required this.asset,
    required this.visibleCount,
  });

  final String asset;
  final int visibleCount;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Center(
      child: LayoutBuilder(
        builder: (context, limits) {
          final edge = math.min(limits.maxWidth, limits.maxHeight);
          if (!edge.isFinite || edge <= 0) return const SizedBox.shrink();
          final gutter = math.min(4.0, edge / 100);
          final side = (edge - gutter) / 2;
          return Semantics(
            label: '네 컷 중 $visibleCount컷 공개',
            child: SizedBox.square(
              dimension: edge,
              child: Stack(
                children: [
                  for (var i = 0; i < 4; i++)
                    Positioned(
                      left: i.isOdd ? side + gutter : 0,
                      top: i >= 2 ? side + gutter : 0,
                      width: side,
                      height: side,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: i >= visibleCount
                            ? ColoredBox(
                                key: ValueKey('comic-covered-$i'),
                                color: const Color(0xFFEFE8DB),
                              )
                            : TweenAnimationBuilder<double>(
                                key: ValueKey('comic-panel-$i-$visibleCount'),
                                tween: Tween(
                                  begin: i + 1 == visibleCount && !reduced
                                      ? 0.0
                                      : 1.0,
                                  end: 1.0,
                                ),
                                duration: reduced
                                    ? Duration.zero
                                    : const Duration(milliseconds: 230),
                                curve: Curves.easeOutCubic,
                                builder: (context, opacity, child) => Opacity(
                                  opacity: opacity,
                                  child: Transform.translate(
                                    offset: Offset(0, (1 - opacity) * 5),
                                    child: child,
                                  ),
                                ),
                                child: ClipRect(
                                  child: OverflowBox(
                                    alignment: Alignment(
                                      i.isOdd ? 1 : -1,
                                      i >= 2 ? 1 : -1,
                                    ),
                                    minWidth: side * 2,
                                    maxWidth: side * 2,
                                    minHeight: side * 2,
                                    maxHeight: side * 2,
                                    child: Image.asset(
                                      asset,
                                      fit: BoxFit.fill,
                                      gaplessPlayback: true,
                                      excludeFromSemantics: true,
                                      errorBuilder: (_, _, _) => const Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Show one quadranted cell from the same image used throughout the scene.
class ConceptComicFocus extends StatelessWidget {
  const ConceptComicFocus({
    super.key,
    required this.asset,
    required this.panel,
  });

  final String asset;
  final int panel;

  @override
  Widget build(BuildContext context) => Center(
    child: LayoutBuilder(
      builder: (context, limits) {
        final side = math.min(limits.maxWidth, limits.maxHeight);
        if (!side.isFinite || side <= 0) return const SizedBox.shrink();
        final cell = panel - 1;
        return Semantics(
          label: '네 컷 중 $panel번째 장면',
          child: SizedBox.square(
            dimension: side,
            child: ClipRRect(
              key: ValueKey('comic-focus-$panel'),
              borderRadius: BorderRadius.circular(8),
              child: OverflowBox(
                alignment: Alignment(cell.isOdd ? 1 : -1, cell >= 2 ? 1 : -1),
                minWidth: side * 2,
                maxWidth: side * 2,
                minHeight: side * 2,
                maxHeight: side * 2,
                child: Image.asset(
                  asset,
                  fit: BoxFit.fill,
                  excludeFromSemantics: true,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) =>
                      const Center(child: Icon(Icons.broken_image_outlined)),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
