import 'package:flutter/painting.dart';

/// UV windows into [school_gate_sprite.webp] (1774×887).
///
/// The PNG has transparent padding. Slicing the full bitmap at 6.5% treated
/// that padding as the posts, so each swinging leaf still held both doors.
abstract final class IntroGateUv {
  static const sprite = Size(1774, 887);

  static const content = Rect.fromLTRB(110 / 1774, 94 / 887, 1666 / 1774, 786 / 887);
  static const leftPost = Rect.fromLTRB(110 / 1774, 94 / 887, 240 / 1774, 786 / 887);
  static const leftLeaf = Rect.fromLTRB(240 / 1774, 94 / 887, 887 / 1774, 786 / 887);
  static const rightLeaf = Rect.fromLTRB(887 / 1774, 94 / 887, 1536 / 1774, 786 / 887);
  static const rightPost = Rect.fromLTRB(1536 / 1774, 94 / 887, 1666 / 1774, 786 / 887);

  static const leftPostFlex = 130;
  static const leftLeafFlex = 647;
  static const rightLeafFlex = 649;
  static const rightPostFlex = 130;
}

/// Alignment that, with [Align.widthFactor]/[heightFactor] equal to the UV
/// span, shows `[u0,u1] × [v0,v1]` of a child sized to the full sprite.
Alignment spriteSliceAlignment(Rect uv) {
  final wf = (uv.right - uv.left).clamp(0.001, 1.0);
  final hf = (uv.bottom - uv.top).clamp(0.001, 1.0);
  return Alignment(
    wf >= 0.999 ? 0.0 : (uv.left + uv.right - 1) / (1 - wf),
    hf >= 0.999 ? 0.0 : (uv.top + uv.bottom - 1) / (1 - hf),
  );
}
