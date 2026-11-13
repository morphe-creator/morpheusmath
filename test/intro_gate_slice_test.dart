import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/intro/presentation/intro_gate_geometry.dart';

void main() {
  test('left half of the sprite aligns to Alignment.centerLeft', () {
    final a = spriteSliceAlignment(const Rect.fromLTRB(0, 0, 0.5, 1));
    expect(a.x, closeTo(-1, 1e-9));
    expect(a.y, closeTo(0, 1e-9));
  });

  test('right half of the sprite aligns to Alignment.centerRight', () {
    final a = spriteSliceAlignment(const Rect.fromLTRB(0.5, 0, 1, 1));
    expect(a.x, closeTo(1, 1e-9));
    expect(a.y, closeTo(0, 1e-9));
  });

  test('gate slices tile the content window without overlap', () {
    expect(IntroGateUv.leftPost.left, IntroGateUv.content.left);
    expect(IntroGateUv.leftPost.right, IntroGateUv.leftLeaf.left);
    expect(IntroGateUv.leftLeaf.right, IntroGateUv.rightLeaf.left);
    expect(IntroGateUv.rightLeaf.right, IntroGateUv.rightPost.left);
    expect(IntroGateUv.rightPost.right, IntroGateUv.content.right);
    expect(IntroGateUv.leftLeaf.right, closeTo(0.5, 0.002));
  });

  test('each leaf is narrower than half the sprite so a rotate cannot show 3 doors', () {
    expect(IntroGateUv.leftLeaf.width, lessThan(0.4));
    expect(IntroGateUv.rightLeaf.width, lessThan(0.4));
    expect(IntroGateUv.leftPost.width, lessThan(IntroGateUv.leftLeaf.width));
  });
}
