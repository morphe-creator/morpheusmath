// 2026-12-14 (fix2): 실제 단원 그림(고등 사회 · 고등 과학 · 중등 과학)을 그려 검은 네모(■)가 없는지 확인한다.
// 검은 네모 = flutter test 기본 글꼴(Ahem)이 글자를 꽉 찬 네모로 그린 것. 글자 획으로는 12×12 px 가 꽉 찬 어두운 덩어리가 생기지 않는다.
// 환경변수 FIGURE_PROBE_OUT 이 있으면 그린 그림 PNG 를 그 폴더에 저장한다 (눈으로 확인용).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

/// 12×12 px 창이 모두 거의 검정인 곳의 수 (겹치지 않게 세어 덩어리 수로 쓴다)
int _solidDarkBlocks(int w, int h, List<int> px) {
  const k = 12;
  final dark = List<bool>.filled(w * h, false);
  for (var i = 0; i < w * h; i++) {
    final r = px[i * 4], g = px[i * 4 + 1], b = px[i * 4 + 2], a = px[i * 4 + 3];
    dark[i] = a > 200 && r < 70 && g < 70 && b < 80;
  }
  // 적분 이미지
  final sum = List<int>.filled((w + 1) * (h + 1), 0);
  for (var y = 0; y < h; y++) {
    var row = 0;
    for (var x = 0; x < w; x++) {
      row += dark[y * w + x] ? 1 : 0;
      sum[(y + 1) * (w + 1) + x + 1] = sum[y * (w + 1) + x + 1] + row;
    }
  }
  var blocks = 0;
  for (var y = 0; y + k <= h; y += k) {
    for (var x = 0; x + k <= w; x += k) {
      final s = sum[(y + k) * (w + 1) + x + k] - sum[y * (w + 1) + x + k] - sum[(y + k) * (w + 1) + x] + sum[y * (w + 1) + x];
      if (s >= k * k * .97) blocks++;
    }
  }
  return blocks;
}

void main() {
  testWidgets('실제 단원 그림에 검은 네모(■)가 없다', (tester) async {
    await tester.runAsync(loadAppFonts);
    final out = Platform.environment['FIGURE_PROBE_OUT'];
    final raster = OffscreenFigureRasterizer();
    final ids = ['mid_sci_v2_u09', '물리1-01', '중사1-01', '생윤1-01'];
    var figures = 0;
    final bad = <String>[];
    for (final id in ids) {
      final u = registry.unitById(id)!;
      final figs = <MaterialFigure>[
        for (final b in u.explanation)
          ...switch (b) {
            ConceptScene(:final figure) => [if (figure is MaterialFigure && !figure.key.startsWith(kAssetFigurePrefix)) figure],
            ConceptFigure(:final figure) => [if (figure is MaterialFigure && !figure.key.startsWith(kAssetFigurePrefix)) figure],
            ConceptQuestion(:final figure) => [if (figure is MaterialFigure && !figure.key.startsWith(kAssetFigurePrefix)) figure],
            ConceptFigureStrip(:final cuts) => [for (final c in cuts) if (c.figure is MaterialFigure) c.figure as MaterialFigure],
            _ => const <MaterialFigure>[],
          },
        for (final s in u.sources.whereType<FixedProblemSource>())
          for (final p in s.problems)
            for (final m in p.materials)
              if (m is MaterialFigure) m,
      ];
      for (final (i, f) in figs.indexed) {
        final img = (await tester.runAsync(() => raster.rasterize(f)))!;
        final px = await tester.runAsync(() async {
          final c = await ui.instantiateImageCodec(img.png);
          final fr = await c.getNextFrame();
          final d = (await fr.image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
          return (fr.image.width, fr.image.height, d.buffer.asUint8List());
        });
        final (w, h, bytes) = px!;
        final n = _solidDarkBlocks(w, h, bytes);
        figures++;
        if (out != null) {
          final dir = Directory(out)..createSync(recursive: true);
          File('${dir.path}/${id}_$i.png').writeAsBytesSync(img.png);
        }
        if (n > 0) bad.add('$id#$i(${f.key}): 검은 덩어리 $n개');
      }
    }
    // ignore: avoid_print
    print('FIGURE_PROBE figures=$figures bad=$bad');
    expect(figures, greaterThan(3));
    expect(bad, isEmpty);
  });
}
