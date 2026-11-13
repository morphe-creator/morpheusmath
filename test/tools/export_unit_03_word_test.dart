import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_article_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_article_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/services/grammar_worksheet_exporter.dart';

void main() {
  test('unit 03 관사1 theory pages, miniChecks, practice, Word export', () {
    final pages = theoryPagesFor('E-GR-B-ART-T');
    expect(pages, same(bartTheory));
    expect(pages.length, 3);
    expect(pages[0].title, '1. 정해진 것, 정해지지 않은 것');
    expect(pages[1].title, '2. a pen과 the pen');
    expect(pages[2].title, '3. a와 an - 글자가 아니라 소리');

    final miniTotal = pages.fold<int>(0, (n, p) => n + p.miniChecks.length);
    expect(miniTotal, 9);
    expect(pages[0].miniChecks.length, 2);
    expect(pages[1].miniChecks.length, 3);
    expect(pages[2].miniChecks.length, 4);
    expect(pages[0].miniChecks.every((q) => !q.isOxQuiz), isTrue);
    expect(pages[1].miniChecks.every((q) => !q.isOxQuiz), isTrue);
    expect(pages[2].miniChecks.every((q) => q.isOxQuiz), isTrue);

    final practice = practiceBankFor('E-GR-B-ART-P');
    expect(practice, same(bartPracticeBank));
    expect(practice.length, 40);
    expect(practice.where((i) => i.id.startsWith('bart-i')).length, 20);
    expect(practice.where((i) => i.id.startsWith('bart-c')).length, 20);

    expect(glossaryFor('E-GR-B-ART-T'), isEmpty);

    final cover = GrammarWorksheetExporter.theoryOfUnit(3)!;
    expect(cover.titleKo, '03 관사1');
    expect(cover.subtitleKo, '정해진 것 · 정해지지 않은 것');

    final bytes = GrammarWorksheetExporter.buildDocxBytes(
      cover: cover,
      theoryPages: pages,
      practiceItems: practice,
    );
    final out = Directory(
      '${Directory.current.path}${Platform.pathSeparator}docs'
      '${Platform.pathSeparator}english_grammar'
      '${Platform.pathSeparator}개념정리_수정본',
    );
    if (!out.existsSync()) {
      out.createSync(recursive: true);
    }
    final file = File(
      '${out.path}${Platform.pathSeparator}문법학습소_03_관사1_개념+연습.docx',
    );
    final tmp = File('${file.path}.tmpwrite');
    tmp.writeAsBytesSync(bytes);
    expect(tmp.lengthSync(), greaterThan(1000));
    try {
      tmp.renameSync(file.path);
    } on FileSystemException {
      try {
        file.writeAsBytesSync(bytes);
        tmp.deleteSync();
      } on FileSystemException {
        // Target is locked (often Word). Keep the tmp sibling so the bytes are on disk.
      }
    }
    final written = file.existsSync() && file.lengthSync() > 1000
        ? file
        : tmp;
    expect(written.lengthSync(), greaterThan(1000));
  });
}
