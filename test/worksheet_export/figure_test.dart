// 그래프 · 주기율표 자료 → 앱 자료 카드(MaterialCard) 그대로 PNG → Word media · PDF 이미지
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

void main() {
  testWidgets('그래프 문항: 래스터화 → Word 에 PNG 포함 · 그림 없는 생성도 안전', (tester) async {
    await tester.runAsync(loadAppFonts);
    final u = registry.unitById('물리1-01')!;
    final cap = WorksheetCapacity.of(u);
    // 그림 문항이 제외되지 않고 세어진다 (이전: 그래프 문항 탈락으로 최대 2)
    expect(cap.maxTotal, greaterThanOrEqualTo(10));
    final probs = ProblemPicker.pick(u, cap.split(cap.maxTotal), seed: 1);
    expect(probs.any((p) => p.hasFigure), isTrue);

    final req = WorksheetRequest(unit: u, docType: WorksheetDocType.explanation, counts: cap.split(cap.maxTotal), seed: 1);
    final bytes = await tester.runAsync(() => WorksheetExporter.render(req, problems: probs, rasterizer: OffscreenFigureRasterizer()));
    final z = ZipDecoder().decodeBytes(bytes!);
    final media = z.files.where((f) => f.name.startsWith('word/media/') && f.name.endsWith('.png')).toList();
    expect(media, isNotEmpty);
    for (final m in media) {
      final b = m.content as List<int>;
      expect(b.sublist(1, 4), ascii.encode('PNG'));
    }
    final rels = utf8.decode(z.findFile('word/_rels/document.xml.rels')!.content as List<int>);
    expect(RegExp('relationships/image').allMatches(rels).length, media.length);

    // 래스터라이저 없이: 그림만 빠지고 문서는 만들어진다
    final plain = await WorksheetExporter.render(req, problems: probs);
    expect(ZipDecoder().decodeBytes(plain).files.where((f) => f.name.startsWith('word/media/')), isEmpty);
  });
}
