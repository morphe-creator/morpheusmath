import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_manuscripts.dart';
import 'package:morpheusmath/features/english_grammar/services/grammar_worksheet_exporter.dart';

void main() {
  test('반영 원고는 모든 이론 단원을 덮는다', () {
    final theory = GrammarWorksheetExporter.allTheoryCovers();
    expect(grammarManuscriptFamilies.length, theory.length);

    for (final cover in theory) {
      expect(
        grammarHasAppliedManuscript(cover.id),
        isTrue,
        reason: cover.id,
      );
      expect(
        grammarManuscriptAssetPath(cover.id),
        '$grammarManuscriptAssetDir/${cover.familyId}.docx',
      );
    }
  });

  test('반영 원고 에셋이 docx zip이고 워드 받기가 그 바이트를 저장한다', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final assetPath = grammarManuscriptAssetPath('E-GR-B-00-T');
    expect(assetPath, isNotNull);
    final data = await rootBundle.load(assetPath!);
    expect(data.lengthInBytes, greaterThan(1000));
    final head = data.buffer.asUint8List(data.offsetInBytes, 2);
    expect(head[0], 0x50);
    expect(head[1], 0x4B);

    final dir = Directory.systemTemp.createTempSync('eg-ms-');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final file = await GrammarWorksheetExporter.exportUnit(
      levelId: 'E-GR-B-00-T',
      outputDirectory: dir,
      saveToDevice: false,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(data.lengthInBytes));
    expect(file.path.endsWith('.docx'), isTrue);
    expect(file.uri.pathSegments.last.contains('문법이란'), isTrue);
    final stamped = ZipDecoder().decodeBytes(file.readAsBytesSync());
    final footer = stamped.files.where(
      (f) => f.name.contains('footer') && f.name.endsWith('.xml'),
    );
    expect(footer, isNotEmpty);
    final footerXml = utf8.decode(footer.first.content as List<int>);
    expect(footerXml.contains('모페스쿨'), isTrue);
    final doc = utf8.decode(
      stamped.files.firstWhere((f) => f.name == 'word/document.xml').content
          as List<int>,
    );
    expect(doc.contains('w:t'), isTrue);
    expect(doc.contains('모페스쿨'), isTrue);
  });
}
