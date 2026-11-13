import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('usage: chroma_key <in> <out.png> [--tint=cyan]');
    exit(64);
  }
  final src = img.decodeImage(File(args[0]).readAsBytesSync());
  if (src == null) {
    stderr.writeln('could not decode ${args[0]}');
    exit(1);
  }
  var out = _keyMagenta(src);
  out = _floodFromEdges(out);
  out = _trim(out);
  if (args.contains('--tint=cyan')) {
    out = _tintCyan(out);
  }
  File(args[1]).writeAsBytesSync(img.encodePng(out));
  stdout.writeln('wrote ${args[1]} ${out.width}x${out.height}');
}

bool _isKeyPink(int r, int g, int b) {
  final nearWhite = r > 200 && g > 185 && b > 175;
  if (nearWhite) return false;
  final skin = r > 170 && g > 110 && g < 200 && b < 160 && r > b + 40 && r - g < 90;
  if (skin) return false;
  final magenta = math.min(r, b) - g;
  final pink = (r - g) + (b - g) * 0.55;
  if (magenta > 18) return true;
  if (r > 140 && b > 70 && g < 165 && r > g + 18 && b > g * 0.55) return true;
  if (r > 160 && b > 90 && g < 150 && pink > 55) return true;
  return false;
}

img.Image _keyMagenta(img.Image src) {
  final out = src.convert(numChannels: 4);
  for (final p in out) {
    final r = p.r.toInt();
    final g = p.g.toInt();
    final b = p.b.toInt();
    var alpha = 255.0;
    if (_isKeyPink(r, g, b)) {
      final magenta = math.min(r, b) - g;
      final pink = (r - g) + (b - g) * 0.55;
      final t = ((magenta - 8) / 50).clamp(0.0, 1.0);
      final t2 = ((pink - 30) / 90).clamp(0.0, 1.0);
      alpha = 255 * (1 - math.max(t, t2));
      if (magenta > 28 || (r > 175 && g < 130 && b > 90)) alpha = 0;
    }
    p.a = alpha.round().clamp(0, 255);
    if (p.a > 0 && p.a < 255) {
      final spill = ((math.min(r, b) - g).clamp(0, 90)) / 90;
      p.r = (r - spill * 50).clamp(0, 255);
      p.b = (b - spill * 35).clamp(0, 255);
      p.g = (g + spill * 12).clamp(0, 255);
    }
  }
  return out;
}

img.Image _floodFromEdges(img.Image src) {
  final w = src.width;
  final h = src.height;
  final key = src.getPixel(2, 2);
  final kr = key.r.toInt();
  final kg = key.g.toInt();
  final kb = key.b.toInt();
  bool isBg(int x, int y) {
    final p = src.getPixel(x, y);
    if (p.a.toInt() < 18) return true;
    if (_isKeyPink(p.r.toInt(), p.g.toInt(), p.b.toInt())) return true;
    final dr = p.r.toInt() - kr;
    final dg = p.g.toInt() - kg;
    final db = p.b.toInt() - kb;
    return dr * dr + dg * dg + db * db < 110 * 110;
  }

  final seen = List<bool>.filled(w * h, false);
  final qx = <int>[];
  final qy = <int>[];
  void push(int x, int y) {
    if (x < 0 || y < 0 || x >= w || y >= h) return;
    final i = y * w + x;
    if (seen[i]) return;
    if (!isBg(x, y)) return;
    seen[i] = true;
    qx.add(x);
    qy.add(y);
  }

  for (var x = 0; x < w; x++) {
    push(x, 0);
    push(x, h - 1);
  }
  for (var y = 0; y < h; y++) {
    push(0, y);
    push(w - 1, y);
  }
  var qi = 0;
  while (qi < qx.length) {
    final x = qx[qi];
    final y = qy[qi];
    qi++;
    src.getPixel(x, y).a = 0;
    push(x - 1, y);
    push(x + 1, y);
    push(x, y - 1);
    push(x, y + 1);
  }
  return src;
}

img.Image _trim(img.Image src) {
  var minX = src.width;
  var minY = src.height;
  var maxX = 0;
  var maxY = 0;
  for (var y = 0; y < src.height; y++) {
    for (var x = 0; x < src.width; x++) {
      if (src.getPixel(x, y).a.toInt() > 12) {
        if (x < minX) minX = x;
        if (y < minY) minY = y;
        if (x > maxX) maxX = x;
        if (y > maxY) maxY = y;
      }
    }
  }
  if (maxX < minX) return src;
  const pad = 8;
  minX = math.max(0, minX - pad);
  minY = math.max(0, minY - pad);
  maxX = math.min(src.width - 1, maxX + pad);
  maxY = math.min(src.height - 1, maxY + pad);
  return img.copyCrop(
    src,
    x: minX,
    y: minY,
    width: maxX - minX + 1,
    height: maxY - minY + 1,
  );
}

img.Image _tintCyan(img.Image src) {
  final out = img.Image.from(src);
  for (final p in out) {
    if (p.a.toInt() < 8) continue;
    p.r = (p.r.toInt() * 0.55 + 40).clamp(0, 255);
    p.g = (p.g.toInt() * 0.75 + 70).clamp(0, 255);
    p.b = (p.b.toInt() * 0.45 + 160).clamp(0, 255);
    p.a = (p.a.toInt() * 0.88).round().clamp(0, 255);
  }
  return out;
}
