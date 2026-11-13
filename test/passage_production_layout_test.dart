import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

void main() {
  test('landscape learning screens are left/right at the min width', () {
    const screen = Size(800, 360);

    expect(
      shouldStackLearningLayout(screenSize: screen, availableWidth: 479.9),
      isTrue,
    );
    expect(
      shouldStackLearningLayout(screenSize: screen, availableWidth: 480),
      isFalse,
    );
  });

  test('typical landscape phone inner widths never stack', () {
    // 360x800 dp phone in landscape minus padding/frame: about 685.
    expect(
      shouldStackLearningLayout(
        screenSize: const Size(800, 360),
        availableWidth: 685,
      ),
      isFalse,
    );
    // The old 720/760 breakpoints used to stack here.
    expect(
      shouldStackLearningLayout(
        screenSize: const Size(780, 360),
        availableWidth: 640,
      ),
      isFalse,
    );
  });

  test('tablet landscape stays left/right', () {
    expect(
      shouldStackLearningLayout(
        screenSize: const Size(1200, 800),
        availableWidth: 650,
      ),
      isFalse,
    );
  });

  test('portrait windows keep the wider fallback limit', () {
    const screen = Size(400, 800);

    expect(
      shouldStackLearningLayout(screenSize: screen, availableWidth: 400),
      isTrue,
    );
    expect(
      shouldStackLearningLayout(screenSize: screen, availableWidth: 720),
      isFalse,
    );
  });
}