import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:morpheusmath/features/science/chemistry22/chemistry22_classroom.dart';
import 'package:morpheusmath/features/social/domain/new_social_assessment.dart';
import 'package:morpheusmath/features/social/domain/social_reviewed_exam_bank.dart';
import 'package:morpheusmath/features/social/presentation/reviewed_social_worksheet.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/features/worksheet_export/live_practice_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_export_launcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> renderBoth(WorksheetUnitSpec spec, WorksheetProblem item) async {
    final fonts = await WorksheetExportHub.fonts();
    final banner = await WorksheetExportHub.closingBanner();
    expect(banner, isNotNull);
    for (final format in WorksheetFormat.values) {
      final bytes = await WorksheetExporter.render(
        WorksheetRequest(
          unit: spec, format: format, docType: WorksheetDocType.explanation,
          counts: const {WorksheetProblemKind.practice: 1},
        ),
        fonts: format == WorksheetFormat.pdf ? fonts : null,
        problems: [item], closingBanner: banner,
      );
      expect(bytes.length, greaterThan(1024));
      final magic = ascii.decode(bytes.take(4).toList());
      expect(magic, format == WorksheetFormat.pdf ? '%PDF' : 'PK\u0003\u0004');
    }
  }

  test('current chemistry table and answer render in worksheet PDF and Word', () async {
    const id = 'CHEM22-03';
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final actual = await loadChemistry22Unit(rootBundle, id, manifest.listAssets().toSet());
    final spec = await worksheetUnitFromPracticeBank(
      bundle: rootBundle, id: id, title: chemistry22Themes[2],
      course: const WorksheetCourse(id: 'live-chem', label: '화학',
        gradeLabel: '고등', themeColor: 0xFF245BA0),
      bank: actual.bank,
      summary: const [ConceptParagraph('반응한 양은 반응식 계수의 비를 따라요.')],
      explanation: const [ConceptParagraph('실제 반응량과 초기 투입량을 구분해요.')],
    );
    final item = spec.sources.whereType<FixedProblemSource>().single.problems
        .singleWhere((q) => q.dedupeKey == '$id:D05');
    expect(item.answerIndex, 1);
    expect(item.materials, isNotEmpty);
    await renderBoth(spec, item);
  });

  test('reviewed social concept and keyed source render in worksheet PDF and Word', () async {
    const id = 'INT1-02';
    final items = await SocialReviewedExamBank.load(id, NewSocialAssessmentKind.csatStyle);
    final problems = [for (final item in items) reviewedSocialExamProblem(item, WorksheetDifficulty.hard)];
    final subject = reviewedSocialPass(courseId: 'live-test', title: '통합사회1',
       titles: const {id: '인간·사회·환경'});
    final spec = reviewedSocialWorksheet(subject: subject, plan: socialConceptPlan(id)!,
        accent: Colors.blue, problems: problems);
    expect(spec.explanation, isNotEmpty);
    final item = problems.firstWhere((q) => q.materials.isNotEmpty && q.answerIndex != null);
    await renderBoth(spec, item);
  });
}

