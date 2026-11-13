import "dart:io";
import "package:flutter_test/flutter_test.dart";
import "package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart";
import "package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart";
import "package:morpheusmath/features/english_grammar/services/grammar_worksheet_exporter.dart";

void main() {
  test("export unit 04 word", () {
    const unit = 4;
    final theory = GrammarWorksheetExporter.theoryOfUnit(unit)!;
    final practice = GrammarWorksheetExporter.practiceOfUnit(unit)!;
    final pages = theoryPagesFor(theory.id);
    final bytes = GrammarWorksheetExporter.buildDocxBytes(
      cover: theory,
      theoryPages: pages,
      practiceItems: practiceBankFor(practice.id),
    );
    final outDir = Directory(
      "${Directory.current.path}${Platform.pathSeparator}docs"
      "${Platform.pathSeparator}english_grammar"
      "${Platform.pathSeparator}개념정리_수정본",
    );
    final name = GrammarWorksheetExporter.unitFileName(
      cover: theory,
      includeConcept: true,
      includePractice: true,
    );
    final file = File("${outDir.path}${Platform.pathSeparator}$name");
    file.writeAsBytesSync(bytes);
    // ignore: avoid_print
    print("TITLE=${theory.titleKo}");
    // ignore: avoid_print
    print("WROTE ${file.path} (${file.lengthSync()} bytes)");
    expect(file.lengthSync(), greaterThan(1000));
  });
}
