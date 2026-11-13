import 'dart:io';
import 'package:image/image.dart' as img;

void main(List<String> args) {
  final im = img.decodeImage(File(args[0]).readAsBytesSync())!;
  print('size ${im.width}x${im.height} channels=${im.numChannels}');
  final corners = [
    [0, 0],
    [im.width - 1, 0],
    [0, im.height - 1],
    [im.width ~/ 2, im.height ~/ 2],
  ];
  for (final c in corners) {
    final p = im.getPixel(c[0], c[1]);
    print('  (${c[0]},${c[1]}) rgba=${p.r.toInt()},${p.g.toInt()},${p.b.toInt()},${p.a.toInt()}');
  }
  var transparent = 0;
  var opaque = 0;
  for (final p in im) {
    if (p.a.toInt() < 8) {
      transparent++;
    } else {
      opaque++;
    }
  }
  print('transparent=$transparent opaque=$opaque');
}
