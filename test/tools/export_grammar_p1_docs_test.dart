import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/services/grammar_worksheet_exporter.dart';

const _families = {
  'E-GR-B-QTY',
  'E-GR-D-49C',
  'E-GR-D-50',
  'E-GR-D-51',
  'E-GR-D-52X',
  'E-GR-D-58',
  'E-GR-D-59',
};

void main() {
  test('P1 대상 원고를 현재 앱 데이터로 내보낸다', () {
    final out = Directory('docs/english_grammar/_p1_export')..createSync(recursive: true);
    var count = 0;
    for (final theory in GrammarWorksheetExporter.allTheoryCovers()) {
      if (!_families.contains(theory.familyId)) continue;
      final practice = GrammarWorksheetExporter.practiceOfFamily(theory.familyId);
      final bytes = GrammarWorksheetExporter.buildDocxBytes(
        cover: theory,
        theoryPages: theoryPagesFor(theory.id),
        practiceItems: practice == null ? const [] : practiceBankFor(practice.id),
      );
      File('${out.path}/${theory.familyId}.docx').writeAsBytesSync(bytes);
      count++;
    }
    expect(count, _families.length);
  });
}
