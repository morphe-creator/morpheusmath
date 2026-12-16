/// 초등 학습소 연습장: 종이 톤 필기 칸(펜·지우개·되돌리기·다시하기·전체 지우기).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

class ElemScratchPad extends StatefulWidget {
  const ElemScratchPad({
    super.key,
    this.enabled = true,
    this.showTools = true,
    this.controller,
    this.paper = true,
    this.surfaceKey = const ValueKey('elem-scratch-pad'),
  });

  final bool enabled;
  final bool showTools;
  final ElemInkController? controller;
  final bool paper;
  final Key surfaceKey;

  @override
  State<ElemScratchPad> createState() => ElemScratchPadState();
}

class ElemScratchPadState extends State<ElemScratchPad> {
  ElemInkController? _owned;

  ElemInkController get controller => widget.controller ?? (_owned ??= ElemInkController());

  int get strokeCount => controller.strokeCount;

  void clear() => controller.clear();

  void undo() => controller.undo();

  void redo() => controller.redo();

  @override
  void didUpdateWidget(covariant ElemScratchPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller && widget.controller != null) {
      _owned?.dispose();
      _owned = null;
    }
  }

  @override
  void dispose() {
    _owned?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showTools)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: ElemInkToolbar(controller: ink, enabled: widget.enabled),
          ),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.paper ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: widget.paper ? Border.all(color: EyChrome.line) : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ElemInkSurface(
                controller: ink,
                enabled: widget.enabled,
                paper: widget.paper,
                surfaceKey: widget.surfaceKey,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
