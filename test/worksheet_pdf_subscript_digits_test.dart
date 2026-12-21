import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/src/pdf/pdf_text.dart';
import 'package:pdf/pdf.dart';

void main() {
  test(
    'worksheet math retains numeric subscripts in regular and bold text',
    () {
      final doc = PdfDocument();
      PdfTtfFont load(String weight) => PdfTtfFont(
        doc,
        ByteData.sublistView(
          File('assets/fonts/worksheet/GothicA1-$weight.ttf').readAsBytesSync(),
        ),
      );
      final fonts = PdfFontPair(load('Regular'), load('Bold'));
      for (final bold in [false, true]) {
        final face = fonts.of(bold);
        for (var n = 0; n < 10; n++) {
          final code = 0x2080 + n;
          final glyph = String.fromCharCode(code);
          final expected = face.isRuneSupported(code) ? glyph : '_$n';
          expect(
            fonts.safe('P$glyph T$glyph', bold: bold),
            'P$expected T$expected',
          );
        }
        expect(fonts.safe('P / T', bold: bold), 'P / T');
      }
    },
  );
}
