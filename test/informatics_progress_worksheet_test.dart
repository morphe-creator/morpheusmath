import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/informatics/data/informatics_catalog.dart';
import 'package:morpheusmath/features/informatics/data/informatics_progress.dart';
import 'package:morpheusmath/features/informatics/data/informatics_worksheet.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_concept_txt.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'completion and best score survive reopening and stay scoped to owner',
    () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.progressOwnerUid: 'learner-a',
      });
      final prefs = await SharedPreferences.getInstance();
      var progress = InformaticsProgress(prefs);
      const unit = 'INF-20';
      const stage = InformaticsPracticeStage.practicalTwo;
      await progress.finishConcept(unit);
      await progress.submit(unit, stage, (correct: 4, total: 5));
      await progress.submit(unit, stage, (correct: 2, total: 5));
      progress = InformaticsProgress(prefs);
      expect(progress.conceptDone(unit), isTrue);
      expect(progress.best(unit, stage), (correct: 4, total: 5));
      expect(
        progress.best(unit, InformaticsPracticeStage.practicalOne),
        isNull,
      );
      expect(
        InformaticsProgress.earnsOrb(stage, (correct: 4, total: 5)),
        isFalse,
      );
      expect(
        InformaticsProgress.earnsOrb(stage, (correct: 5, total: 5)),
        isTrue,
      );
      expect(
        InformaticsProgress.earnsOrb(InformaticsPracticeStage.ox, (
          correct: 10,
          total: 10,
        )),
        isFalse,
      );
      var earns = 0;
      Future<bool> reward(String key) async {
        expect(key, 'informatics:practice2:perfect:INF-20');
        earns++;
        return true;
      }

      expect(await progress.claimOrb(unit, reward), isTrue);
      expect(await InformaticsProgress(prefs).claimOrb(unit, reward), isFalse);
      expect(earns, 1);
      await prefs.setString(StorageKeys.progressOwnerUid, 'learner-b');
      progress = InformaticsProgress(prefs);
      expect(progress.conceptDone(unit), isFalse);
      expect(progress.best(unit, stage), isNull);
    },
  );

  test(
    'real unit bank generates print files and keeps X correction in the key',
    () async {
      const base = 'docs/informatics_pilot/units/INF-20';
      final concept = parseInformaticsConcept(
        File('$base.txt').readAsStringSync(),
      );
      final bank = parseInformaticsPractice(
        File('$base.practice.txt').readAsStringSync(),
      );
      final unit = informaticsWorksheet(
        InformaticsCatalogEntry(
          id: 'INF-20',
          title: concept.lesson.title,
          concept: concept,
          practice: bank,
        ),
      );
      expect(
        WorksheetCapacity.of(unit).maxFor(WorksheetProblemKind.conceptCheck),
        10,
      );
      expect(
        WorksheetCapacity.of(unit).maxFor(WorksheetProblemKind.practice),
        14,
      );
      expect(unit.summary, isNotEmpty);
      const counts = {
        WorksheetProblemKind.conceptCheck: 3,
        WorksheetProblemKind.practice: 3,
      };
      WorksheetRequest req(WorksheetFormat f, {bool key = true}) =>
          WorksheetRequest(
            unit: unit,
            format: f,
            composition: WorksheetComposition.problemsOnly,
            counts: counts,
            includeAnswers: key,
          );
      final doc = await WorksheetExporter.render(req(WorksheetFormat.docx));
      String xml(List<int> bytes) => utf8.decode(
        ZipDecoder()
            .decodeBytes(bytes)
            .files
            .singleWhere((f) => f.name == 'word/document.xml')
            .content,
      );
      expect(xml(doc), contains('X라면 틀린 구절에 밑줄'));
      expect(xml(doc), contains('range의 끝값은 포함하지 않는다'));
      expect(
        xml(
          await WorksheetExporter.render(req(WorksheetFormat.docx, key: false)),
        ),
        isNot(contains('range의 끝값은 포함하지 않는다')),
      );
      ByteData font(String kind) => ByteData.sublistView(
        File('assets/fonts/worksheet/GothicA1-$kind.ttf').readAsBytesSync(),
      );
      final pdf = await WorksheetExporter.render(
        req(WorksheetFormat.pdf),
        fonts: WorksheetFonts(regular: font('Regular'), bold: font('Bold')),
      );
      expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
    },
  );
}
