import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/services/grammar_worksheet_exporter.dart';

/// 앱과 같은 buildDocxBytes로 교실용 Word를 docs 폴더에 쓴다.
/// 실행: flutter test test/tools/export_grammar_word_docs_test.dart
void main() {
  test('문법학습소 개념정리_수정본 Word 생성', () async {
    final out = Directory(
      '${Directory.current.path}${Platform.pathSeparator}docs'
      '${Platform.pathSeparator}english_grammar'
      '${Platform.pathSeparator}개념정리_수정본',
    );
    if (!out.existsSync()) {
      out.createSync(recursive: true);
    }

    var count = 0;
    for (final theory in GrammarWorksheetExporter.allTheoryCovers()) {
      final practice = GrammarWorksheetExporter.practiceOfFamily(theory.familyId);
      final cover = theory;
      final bytes = GrammarWorksheetExporter.buildDocxBytes(
        cover: cover,
        theoryPages: theoryPagesFor(theory.id),
        practiceItems:
            practice == null ? const [] : practiceBankFor(practice.id),
      );
      final name = GrammarWorksheetExporter.unitFileName(
        cover: cover,
        includeConcept: true,
        includePractice: true,
      );
      File('${out.path}${Platform.pathSeparator}$name').writeAsBytesSync(bytes);
      count += 1;
    }

    for (final cycle in const [1, 2, 3]) {
      await GrammarWorksheetExporter.exportCycle(
        cycle: cycle,
        outputDirectory: out,
        saveToDevice: false,
        asZip: true,
      );
    }

    final zip = await GrammarWorksheetExporter.exportAllUnitsZip(
      outputDirectory: out,
    );
    expect(count, greaterThan(20));
    expect(zip.existsSync(), isTrue);
    expect(zip.lengthSync(), greaterThan(1000));
  }, timeout: const Timeout(Duration(minutes: 6)));
}
