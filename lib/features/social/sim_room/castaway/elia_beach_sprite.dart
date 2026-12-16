import 'dart:ui' as ui;
import 'package:flutter/services.dart';

/// Nine transparent frames recovered from the approved FourView side clip.
/// Local to the developer beach preview; not part of mission or save data.
class EliaBeachSprite {
  EliaBeachSprite._(this._images);
  static const path = 'assets/images/social_sim/castaway/elia/';
  final List<ui.Image> _images;
  static const _roots = [
    (.6349, 1.086, .9000, 1.0837),
    (.6465, 1.0512, .8116, 1.0907),
    (.6209, 1.0837, .8837, 1.0791),
    (.6140, 1.100, .8279, 1.0605),
    (.6442, 1.0465, .8163, 1.0814),
    (.6256, 1.086, .8907, 1.0814),
    (.6558, 1.0512, .8233, 1.0884),
    (.6256, 1.086, .8907, 1.0837),
    (.4907, 1.100, .6116, 1.1326),
  ];

  static Future<EliaBeachSprite> load(AssetBundle bundle) async {
    final images = <ui.Image>[];
    try {
      for (var i = 0; i < _roots.length; i++) {
        final data = await bundle.load(path + 'profile_$i.webp');
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        try {
          images.add((await codec.getNextFrame()).image);
        } finally {
          codec.dispose();
        }
      }
      return EliaBeachSprite._(List.unmodifiable(images));
    } catch (_) {
      for (final image in images) {
        image.dispose();
      }
      rethrow;
    }
  }

  static int frameAt(double travel, bool moving, {double stopping = 1}) {
    final run = (travel / .255).floor() % 8;
    if (moving) return run;
    // A support pose bridges release and idle, without moving the actor root.
    if (stopping < .068) return run < 4 ? 1 : 4;
    return 8;
  }

  void paint(
    ui.Canvas canvas,
    ui.Offset ground,
    double scale,
    int index, {
    required bool left,
  }) {
    final image = _images[index];
    final (x, y, w, h) = _roots[index];
    final rootY = y.clamp(h - .034, h + .018);
    final source = ui.Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    final dest = ui.Rect.fromLTWH(
      -x * scale,
      -rootY * scale,
      w * scale,
      h * scale,
    );
    // Project the same cutout onto the sand. Light direction is global and
    // therefore never mirrors with the character. Ground pivot stays fixed.
    canvas.save();
    canvas.translate(ground.dx, ground.dy);
    canvas.skew(1.65, .0);
    canvas.scale(left ? -1 : 1, -.29);
    canvas.drawImageRect(
      image,
      source,
      dest,
      ui.Paint()
        ..filterQuality = ui.FilterQuality.medium
        ..colorFilter = const ui.ColorFilter.mode(
          ui.Color(0x69624f48),
          ui.BlendMode.srcIn,
        )
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 1.1),
    );
    canvas.restore();

    canvas.save();
    canvas.translate(ground.dx, ground.dy);
    if (left) canvas.scale(-1, 1);
    canvas.drawImageRect(
      image,
      source,
      dest,
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
    canvas.restore();
  }

  void dispose() {
    for (final image in _images) {
      image.dispose();
    }
  }
}
