import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Shared exam template: same items, no key, one end banner', () async {
    final unit = registry.unitById('통사1-08')!;
    final counts = WorksheetCapacity.of(unit).split(12);
    final items = ProblemPicker.pick(unit, counts, seed: 41);
    expect(items, hasLength(12));

    WorksheetRequest request(WorksheetFormat format) => WorksheetRequest(
      unit: unit,
      composition: WorksheetComposition.problemsOnly,
      counts: counts,
      includeAnswers: false,
      format: format,
      seed: 41,
    );

    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawRect(
      const ui.Rect.fromLTWH(0, 0, 500, 200),
      ui.Paint()..color = const ui.Color(0xffdce8ff),
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(500, 200);
    final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    image.dispose();
    picture.dispose();
    final png = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final banner = MaterialImage(png, 500, 200);

    final fonts = pdfFonts();
    final docx = await WorksheetExporter.render(
      request(WorksheetFormat.docx),
      problems: items,
      closingBanner: banner,
    );
    final zip = ZipDecoder().decodeBytes(docx);
    final doc = utf8.decode(
      zip.findFile('word/document.xml')!.content as List<int>,
    );
    expect('모페스쿨 앱 다운로드 안내 QR'.allMatches(doc), hasLength(1));
    expect(doc, contains('w:num="2"'));
    expect(doc, isNot(contains('빠른 정답표')));
    expect(doc, isNot(contains('이 자료 다시 보기:')));
    expect(
      doc.indexOf('모페스쿨 앱 다운로드 안내 QR'),
      greaterThan(doc.lastIndexOf('</w:tbl>')),
    );
    expect(
      zip.files.any(
        (f) =>
            f.name.startsWith('word/media/') &&
            base64Encode(f.content as List<int>) == base64Encode(png),
      ),
      isTrue,
    );

    final pdf = await WorksheetExporter.render(
      request(WorksheetFormat.pdf),
      fonts: fonts,
      problems: items,
      closingBanner: banner,
    );
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
    final pdfText = latin1.decode(pdf);
    final raster = RegExp(r'(\d+) 0 obj\s*<</Type/XObject/Subtype/Image/Width 500/Height 200[^>]*?/ColorSpace/DeviceRGB').firstMatch(pdfText);
    expect(raster, isNotNull);
    final pages = RegExp(r'<</Type/Page/Resources[^\r\n]*').allMatches(pdfText).toList();
    expect(pages.last[0], contains(' ${raster![1]} 0 R'));
    for (final page in pages.take(pages.length - 1)) {
      expect(page[0], isNot(contains(' ${raster[1]} 0 R')));
    }

    if (Platform.environment['WORKSHEET_DESIGN_PREVIEW'] == '1') {
      final dir = outDir('design_dec11');
      final original = Platform.environment['WORKSHEET_BANNER_FILE'];
      MaterialImage? previewBanner;
      if (original != null) {
        final bytes = await File(original).readAsBytes();
        final image = await ui.instantiateImageCodec(bytes);
        final frame = await image.getNextFrame();
        previewBanner = MaterialImage(
          bytes,
          frame.image.width,
          frame.image.height,
        );
        frame.image.dispose();
        image.dispose();
      }
      for (final format in WorksheetFormat.values) {
        final preview = await WorksheetExporter.render(
          request(format),
          fonts: fonts,
          problems: items,
          closingBanner: previewBanner,
        );
        final file = await File(
          '${dir.path}/모페스쿨_통합사회_시험지_양식_시안.${format.name}',
        ).writeAsBytes(preview);
        print('DESIGN_PREVIEW ${file.path}');
      }
    }
  });
}
