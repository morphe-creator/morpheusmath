import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_approved_remaining_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h2_approved_explog_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h2_approved_trig_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h2_approved_seq_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h2_approved_limit_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h2_approved_diff_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h2_approved_integ_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_approved_seqlim_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_approved_diff2_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_approved_integ2_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_approved_prob_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_approved_stat_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_approved_conic_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_approved_vec_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_approved_space_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_approved_comb_source.g.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_two_pass_guides.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_approved_type_review.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_astra_batch_review.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/h1_astra_review_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass_txt.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'elementary_upper_kit.dart';

Future<void> _astraTap(WidgetTester tester, String key) async {
  final f=find.byKey(ValueKey(key));
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason:key);
}

Future<void> _finishMappedReview(WidgetTester tester, String stageId, String code,
    {bool prerequisite=true}) async {
  final review=h1AstraReviewFor(stageId,code);
  if(review==null) {
    // Unchanged legacy screen assertions and flow.
    expect(tester.widget<ElemConceptScreen>(find.byType(ElemConceptScreen)).screens, hasLength(6));
    for(var i=0;i<5;i++) await _astraTap(tester,'elem-concept-next');
    await _astraTap(tester,'elem-concept-finish');
    return;
  }
  final screen=tester.widget<H1AstraReviewScreen>(find.byType(H1AstraReviewScreen));
  expect(screen.review.code,code);
  expect(screen.review.steps,hasLength(6));
  if(prerequisite) {
    final routes=(review.prerequisite['routes'] as List).cast<AstraJson>();
    final begin=routes.indexWhere((r)=>h1AstraPrereqAction(r)==H1AstraPrereqAction.begin);
    await _astraTap(tester,'astra-prereq-$begin');
  }
  for(final s in review.steps) {
    final choices=(s['choices'] as List).cast<String>();
    if(choices.isEmpty) {
      final table=(s['tableAfter'] as List?)??const [];
      for(var i=0;i<(table.isEmpty?1:table.length);i++) {
        await _astraTap(tester,'astra-read');
      }
    }else {
      await _astraTap(tester,'astra-option-${choices.indexOf(s['answer'] as String)}');
    }
    await _astraTap(tester,'astra-next');
  }
  await _astraTap(tester,'astra-variant-reveal');
  await _astraTap(tester,'astra-finish');
}
void main() {
  test('448 approved reviews, 2688 pages, 203 existing stage mappings; held excluded', () {
    expect(h1ApprovedReviews.keys.toSet(), {
      'B1','B3','B2','C1','C2','B5','C3','C4','D1','F1','F2','F3','F4',
      'D2','D3','D4','D5','E2','E3','G1','G2','G3','H2','H3','H4','H7','H8','H9','I1','I2','I3','I4','I5','J2','J3','J4','K1','K3','K4','L1','L2','L3','L4','L5','L6','L7','L8','M1','M2','M3','M4','M5','N1','N2A','N2B','N3','N4','N5','L9','O1','O2','O3','O4','O5','P1','P2','P3','P4','P5','Q1','Q2','Q3','Q4','Q5','R1','R2','R3','R4','R5','S1','S2','S3','S4','S5','T1','T2','T3','T4','T5','U1','U2','U3','U4','U5','V1','V2','V3','V4','V5','W1','W2','W3','W4','W5','X1','X2','X3','X4','X5','Z1','Z2','Z3','Z4','Z5','AA1','AA2','AA3','AA4','AA5','AB1','AB2','AB3','AB4','AB5','AC1','AC2','AC4','AD1','AD2','AD3','AD4','AE1','AE2','AE3','AE4','AF2','AF3','AF5','AG1','AG2','AG3','AG4','AG5','AH1','AH3','AI1','AI2','AI3','AI4','AJ1','AJ2','AJ3','AK1','AK2','AK3','AK4','AL1','AL2','AL3','AL4','AM1','AM2','AM3','AM4','AM5','AN1','AN2','AN3','AN4','AN5','AO1','AO2','AO3','AO4','AO5','AP1','AP2','AP3','AP4','AP5','AQ1','AQ2','AQ3','AQ4','AQ5','AR1','AR2','AR3','AR4','AR5','AS1','AS2','AS3','AS4','AS5','AT1','AT2','AT3','AT4','AT5','AU1','AU2','AU3','AU4','AU5','AV1','AV2','AV3','AV4','AV5','AX1','AX2','AX3','AX4','AX5','AY1','AY2','AY3','AY4','AY5','AZ1','AZ2','AZ3','AZ4','AZ5','BA1','BA2','BA3','BA4','BA5','BB1','BB2','BB3','BB4','BB5','BC1','BC2','BC3','BC4','BC5','BD1','BD2','BD3','BD4','BD5','BE1','BE2','BE3','BE4','BE5','BF1','BF2','BF3','BF4','BF5','BG1','BG2','BG3','BG4','BG5','BH1','BH2','BH3','BH4','BH5','BI1','BI2','BI3','BI4','BI5','BJ1','BJ2','BJ3','BJ4','BJ5','BK1','BK2','BK3','BK4','BK5','BL1','BL2','BL3','BL4','BL5','BM1','BM2','BM3','BM4','BM5','BN1','BN2','BN3','BN4','BN5','BO1','BO2','BO3','BO4','BO5','BP1','BP2','BP3','BP4','BP5','BQ1','BQ2','BQ3','BQ4','BQ5','BR1','BR2','BR3','BR4','BR5','BS1','BS2','BS3','BS4','BS5','BT1','BT2','BT3','BT4','BT5','BU1','BU2','BU3','BU4','BU5','BV3','BZ1','BZ2','BZ3','BZ4','BZ5','CA1','CA2','CA3','CA4','CA5','CB1','CB2','CB3','CB4','CB5','CC1','CC2','CC3','CC4','CC5','CD1','CD2','CD3','CD4','CD5','CE1','CE2','CE3','CE4','CE5','CF1','CF2','CF3','CF4','CF5','CG1','CG2','CG3','CG4','CG5','CH1','CH2','CH3','CH4','CH5','CI1','CI2','CI3','CI4','CI5','CJ2','CJ5','CL1','CL2','CL3','CL4','CL5','CM1','CM2','CM3','CM4','CM5','CN1','CN2','CN3','CN4','CP1','CP2','CP3','CP4','CP5','CQ1','CQ2','CQ3','CQ4','CQ5','CR1','CR2','CR3','CR4','CR5','CS1','CS2','CS3','CT2','CT1','CU2','CU1','CT3','CT4','CV1','CV2','CV3','CV4',
      'J3_2','DA5','J2_2','E2_2','BV3_2','DD2','DD4','Q5_2','CY1','CY2','M5_2','DC1','DC2','DC3','DC4','DC5','N2B_2','N4_2','T4_2','U4_2','W5_2','W5_3','AA3_2',
    });
    expect(h1ApprovedStageReviews, hasLength(203));
    final stages = [...ElemCourses.forGrade(10)!.units, ...ElemCourses.forGrade(11)!.units, ...ElemCourses.forGrade(12)!.units]
        .expand((u) => u.allTrees).expand((t) => t.stages).map((s) => s.id).toSet();
    expect(stages.containsAll(h1ApprovedStageReviews.keys), isTrue);
    var checked = 0;
    for (final r in h1ApprovedReviews.values) {
      expect(r.screens, hasLength(6), reason: r.code);
      expect(r.screens.first.allFigures, isNotEmpty, reason: r.code);
      final prompts = r.screens.where((s) => s.check != null).toList();
      expect(prompts, isNotEmpty, reason: r.code);
      checked += prompts.length;
      for (final page in prompts) {
        final q = page.check!;
        expect(q.choices.length, greaterThanOrEqualTo(2));
        expect(q.choices.toSet().length, q.choices.length);
        expect(q.choices[q.answerIndex], q.reveal);
      }
    }
    expect(checked, 451);
    expect(h1ReviewsForStage('고3-공간-05/compute2').map((r)=>r.code), ['CL5','CM1','CM2','CM3','CM4','CM5']);
    expect(h1ReviewsForStage('고1-원-01/compute').map((r)=>r.code), ['CN1','CN2','CN3','CN4']);
    for (final code in ['CM1','CM2','CM3','CM4','CM5','CN1','CN2','CN3','CN4']) {
      final r = h1ApprovedReviews[code]!;
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }

    expect(h1ReviewsForStage('고3-공간-05/compute').map((r)=>r.code), ['CL1','CL2','CL3','CL4','CL5']);
    for (final r in h1ReviewsForStage('고3-공간-05/compute')) {
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고1-원-01/compute2').map((r)=>r.code), ['CJ2','CP1','CP2','CP3']);
    expect(h1ReviewsForStage('고1-원-02/compute').map((r)=>r.code), ['H4','CP4','CP5','CQ1']);
    expect(h1ReviewsForStage('고1-원-02/compute2').map((r)=>r.code), ['CQ2','CQ3','CQ4','CQ5']);
    expect(h1ReviewsForStage('고1-원-03/compute').map((r)=>r.code), ['CR1','CR2','CR3','CR4']);
    expect(h1ReviewsForStage('고1-원-03/compute2').map((r)=>r.code), ['CR5','CS1','CS2','CS3']);
    expect(h1ReviewsForStage('고1-원-04/compute').map((r)=>r.code), ['CT2','CT1','CV1','CV2']);
    expect(h1ReviewsForStage('고1-원-04/compute2').map((r)=>r.code), ['CU2','CU1','CV3','CV4']);
    expect(h1ReviewsForStage('고1-원-05/compute2').map((r)=>r.code), ['CT3','CT4']);
    for (final code in ['CP1','CP2','CP3','CP4','CP5','CQ1','CQ2','CQ3','CQ4','CQ5','CR1','CR2','CR3','CR4','CR5','CS1','CS2','CS3','CT2','CT1','CU2','CU1','CT3','CT4','CV1','CV2','CV3','CV4']) {
      final r = h1ApprovedReviews[code]!;
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고1-원-05/compute').single.code, 'CJ5');
    for (final code in ['CJ2','CJ5']) {
      final r = h1ApprovedReviews[code]!;
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고3-경우-05/compute2').map((r)=>r.code), ['CI1','CI2','CI3','CI4','CI5']);
    for (final r in h1ReviewsForStage('고3-경우-05/compute2')) {
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고3-경우-04/compute2').map((r)=>r.code), ['CG1','CG2','CG3','CG4','CG5']);
    for (final r in h1ReviewsForStage('고3-경우-04/compute2')) {
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고3-경우-05/compute').map((r)=>r.code), ['CH1','CH2','CH3','CH4','CH5']);
    for (final r in h1ReviewsForStage('고3-경우-05/compute')) {
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고3-경우-03/compute2').map((r)=>r.code), ['CE1','CE2','CE3','CE4','CE5']);
    for (final r in h1ReviewsForStage('고3-경우-03/compute2')) {
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고3-경우-04/compute').map((r)=>r.code), ['CF1','CF2','CF3','CF4','CF5']);
    for (final r in h1ReviewsForStage('고3-경우-04/compute')) {
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고3-경우-03/compute').map((r)=>r.code), ['CD1','CD2','CD3','CD4','CD5']);
    for (final r in h1ReviewsForStage('고3-경우-03/compute')) {
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고3-경우-02/compute').map((r)=>r.code), ['CB1','CB2','CB3','CB4','CB5']);
    expect(h1ReviewsForStage('고3-경우-02/compute2').map((r)=>r.code), ['CC1','CC2','CC3','CC4','CC5']);
    for (final id in ['고3-경우-02/compute','고3-경우-02/compute2']) {
      for (final r in h1ReviewsForStage(id)) {
        final f = r.screens.first.allFigures.single as ElemGeoFigure;
        expect(f.sideLabels, isEmpty);
        expect(f.ticks, isEmpty);
        expect(r.screens.first.check!.answerIndex, 0);
        expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
      }
    }
    expect(h3ApprovedCombSource, File('docs/elementary_concepts/h3-approved-comb.types.txt').readAsStringSync());
    expect(h1ReviewsForStage('고3-경우-01/compute').map((r)=>r.code), ['BZ1','BZ2','BZ3','BZ4','BZ5']);
    for (final r in h1ReviewsForStage('고3-경우-01/compute')) {
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ApprovedReviews['BZ5']!.screens[3].allFigures, hasLength(2));
    expect(h1ReviewsForStage('고3-경우-01/compute2').map((r)=>r.code), ['CA1','CA2','CA3','CA4','CA5']);
    for (final r in h1ReviewsForStage('고3-경우-01/compute2')) {
      final f = r.screens.first.allFigures.single as ElemGeoFigure;
      expect(f.sideLabels, isEmpty);
      expect(f.ticks, isEmpty);
      expect(r.screens.first.check!.answerIndex, 0);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고1-절댓값-02/compute').single.code, 'BV3');
    final bv = h1ApprovedReviews['BV3']!;
    expect(bv.difficulty, '응용 상단');
    expect(bv.screens.first.allFigures, hasLength(2));
    for (final f in bv.screens.first.allFigures.cast<ElemPlaneFigure>()) {
      expect(f.grid, isFalse);
      expect(f.dots, isEmpty);
      expect(f.labels, isEmpty);
    }
    expect(h1ApprovedReviews['J4']!.difficulty, '응용 상단');
    expect(h1ReviewsForStage('고1-방정식-02/compute3'), isEmpty);
    expect(h1ReviewsForStage('고1-경우-03/compute4'), isEmpty);
    expect(h1ReviewsForStage('고1-경우-02/compute').map((r) => r.code), ['F2','F4']);
    expect(h1SkipLegacyGuidance('고1-경우-02/compute2'), isFalse);
    expect(h1SkipLegacyGuidance('고1-경우-02/compute3'), isFalse);
    for (final unit in ['h1-equation','h1-counting']) {
      final doc = File('docs/elementary_concepts/$unit.guide.txt').readAsStringSync();
      expect(elemTwoPassGuideSources[unit], doc);
      expect(parseElemTwoPassTxt(doc).issues, isEmpty);
      final approved = doc.split('\n').where((l) => l.startsWith('# @approved-review '));
      for (final line in approved) {
        final raw = jsonDecode(line.substring('# @approved-review '.length)) as Map<String,dynamic>;
        expect(h1ApprovedReviews[raw['code']]!.screens.length, (raw['steps'] as List<dynamic>).length);
      }
    }
    expect(h1ReviewsForStage('고1-방정식-06/compute3').map((r) => r.code), ['D2','D5']);
    expect(h1ReviewsForStage('고1-명제-05/compute').map((r) => r.code), ['D4']);
    for (final code in ['C5','F4_2','C6','C8','E1','E4','E6','E7','H1','H5','H6','J1','J6','K2','K5']) {
      expect(h1ApprovedReviews.containsKey(code), isFalse);
    }
    final h8 = h1ApprovedReviews['H8']!;
    final h8Start = h8.screens[0].allFigures.single as ElemPlaneFigure;
    expect(h8Start.grid, isFalse);
    expect(h8Start.dots.where((d) => d.name == 'P').single.x, isNot(2));
    expect(h8Start.dots.any((d) => d.name.contains('′')), isFalse);
    final j2Start = h1ApprovedReviews['J2']!.screens.first.allFigures.single as ElemPlaneFigure;
    expect(j2Start.curves.single.asymptotes, isFalse);
    expect(j2Start.labels, isEmpty);
    final i1Start = h1ApprovedReviews['I1']!.screens.first.allFigures.single as ElemVennFigure;
    expect(i1Start.regions, isEmpty);
    expect(i1Start.shaded, isEmpty);
    final d1 = h1ApprovedReviews['D1']!;
    final start = d1.screens.first.allFigures.single as ElemNumberLineFigure;
    expect(start.marks, [-1,2]);
    expect(start.min, greaterThan(-3));
    expect(start.max, lessThan(4));
    expect(d1.screens.first.allFigures.whereType<ElemIneqLineFigure>(), isEmpty);
    final answerLine = d1.screens[2].allFigures.whereType<ElemIneqLineFigure>().single;
    expect((answerLine.from, answerLine.to), (-3,4));
  });

  testWidgets('all 2688 reviewed pages render in the existing concept template', (tester) async {
    await setLandscape(tester);
    for (final r in h1ApprovedReviews.values) {
      await tester.pumpWidget(elemTestApp(ElemConceptScreen(
        key: ValueKey(r.code), title: r.title, screens: r.screens,
        useTreeRecap: false, wrapChoices: true,
      )));
      await tester.pumpAndSettle();
      for (var i=0; i<6; i++) {
        expect(tester.takeException(), isNull, reason: '${r.code} step ${i+1}');
        if (i<5) {
          await tester.tap(find.byKey(const ValueKey('elem-concept-next')));
          await tester.pumpAndSettle();
        }
      }
    }
  });
  testWidgets('actual stage entry: B1 review is unscored and preserves stage; direct practice', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    const stageId = '고1-방정식-01/compute';
    await tester.pumpWidget(elemTestApp(ElemCourseScreen(
      grade: 10, store: store, enableSound: false,
      initialUnitId: 'h1-equation', initialTreeId: '고1-방정식-01',
    )));
    await tester.pumpAndSettle();
    final stage = find.byKey(const ValueKey('elem-stage-$stageId'));
    await tester.ensureVisible(stage);
    await tester.tap(stage);
    await tester.pumpAndSettle();
    final type = find.byKey(const ValueKey('elem-basic-review-$stageId-B1'));
    expect(type, findsOneWidget);
    expect(find.byKey(const ValueKey('elem-basic-practice-$stageId')), findsOneWidget);
    await tester.tap(type);
    await tester.pumpAndSettle();
    final revised=tester.widget<H1AstraReviewScreen>(find.byType(H1AstraReviewScreen));
    expect(revised.review.code,'B1');
    expect(revised.review.steps,hasLength(6));
    await _astraTap(tester,'astra-prereq-0');
    await _astraTap(tester,'astra-option-0');
    expect(store.bestGrade(stageId), isNull);
    expect(find.byKey(const ValueKey('astra-feedback')), findsOneWidget);
    expect(find.byKey(const ValueKey('astra-board-0-0')), findsNothing);
    // Mark existing stage passed only in this test to bypass its unchanged paid gate.
    await store.saveRun(stageId, passed: true, correct: 10, averageSeconds: 1, grade: ElemGrade.a);
    await _finishMappedReview(tester,stageId,'B1',prerequisite:false);
    final practice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(practice.tree.stages[practice.stageIndex].id, stageId);
    expect(practice.skipTypeGuidance, isTrue);
    expect(tester.takeException(), isNull);
  });
  testWidgets('actual counting stage offers F2 and F4 separately and direct practice', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    const stageId = '고1-경우-02/compute';
    await store.saveRun(stageId, passed: true, correct: 10, averageSeconds: 1, grade: ElemGrade.a);
    await tester.pumpWidget(elemTestApp(ElemCourseScreen(
      grade: 10, store: store, enableSound: false,
      initialUnitId: 'h1-counting', initialTreeId: '고1-경우-02',
    )));
    await tester.pumpAndSettle();
    final row = find.byKey(const ValueKey('elem-stage-$stageId'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-basic-review-$stageId-F2')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-basic-review-$stageId-F4')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-basic-practice-$stageId')));
    await tester.pumpAndSettle();
    final practice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(practice.tree.stages[practice.stageIndex].id, stageId);
    expect(practice.skipTypeGuidance, isTrue);
    expect(find.byType(ElemConceptScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('actual integral stage offers Z2 and Z3 separately and direct practice', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    const stageId = '고3-적분법-02/compute';
    await store.saveRun(stageId, passed: true, correct: 10, averageSeconds: 1, grade: ElemGrade.a);
    await tester.pumpWidget(elemTestApp(ElemCourseScreen(
      grade: 12, store: store, enableSound: false,
      initialUnitId: 'h3-integ2', initialTreeId: '고3-적분법-02',
    )));
    await tester.pumpAndSettle();
    final row = find.byKey(const ValueKey('elem-stage-$stageId'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-basic-review-$stageId-Z2')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-basic-review-$stageId-Z3')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-basic-practice-$stageId')));
    await tester.pumpAndSettle();
    final practice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(practice.tree.stages[practice.stageIndex].id, stageId);
    expect(practice.skipTypeGuidance, isTrue);
    expect(find.byType(ElemConceptScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('actual integral stage offers AA2 and AA3 separately and direct practice', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    const stageId = '고3-적분법-02/compute2';
    await store.saveRun(stageId, passed: true, correct: 10, averageSeconds: 1, grade: ElemGrade.a);
    await tester.pumpWidget(elemTestApp(ElemCourseScreen(
      grade: 12, store: store, enableSound: false,
      initialUnitId: 'h3-integ2', initialTreeId: '고3-적분법-02',
    )));
    await tester.pumpAndSettle();
    final row = find.byKey(const ValueKey('elem-stage-$stageId'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-basic-review-$stageId-AA2')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-basic-review-$stageId-AA3')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-basic-review-$stageId-AA3_2')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-basic-practice-$stageId')));
    await tester.pumpAndSettle();
    final practice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(practice.tree.stages[practice.stageIndex].id, stageId);
    expect(practice.skipTypeGuidance, isTrue);
    expect(find.byType(ElemConceptScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });


  test('probability approved exact source and existing shared stages', () {
    final src = File('docs/elementary_concepts/h3-approved-prob.types.txt').readAsStringSync();
    expect(h3ApprovedProbSource, src);
    final stat = File('docs/elementary_concepts/h3-approved-stat.types.txt').readAsStringSync();
    expect(h3ApprovedStatSource, stat);
    expect(stat.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(50));
    final conic = File('docs/elementary_concepts/h3-approved-conic.types.txt').readAsStringSync();
    expect(h3ApprovedConicSource, conic);
    expect(conic.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(40));
    final vec = File('docs/elementary_concepts/h3-approved-vec.types.txt').readAsStringSync();
    expect(h3ApprovedVecSource, vec);
    final space = File('docs/elementary_concepts/h3-approved-space.types.txt').readAsStringSync();
    expect(h3ApprovedSpaceSource, space);
    expect(space.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(50));
    expect(vec.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(40));
    expect(h1ReviewsForStage('고3-통계-01/compute').map((r)=>r.code), ['AM1','AM2','AM3','AM4','AM5']);
    expect(h1ReviewsForStage('고3-통계-01/compute2').map((r)=>r.code), ['AN1','AN2','AN3','AN4','AN5']);
    expect(h1ReviewsForStage('고3-통계-02/compute').map((r)=>r.code), ['AO1','AO2','AO3','AO4','AO5']);
    expect(h1ReviewsForStage('고3-통계-02/compute2').map((r)=>r.code), ['AP1','AP2','AP3','AP4','AP5']);
    expect(h1ReviewsForStage('고3-통계-03/compute').map((r)=>r.code), ['AQ1','AQ2','AQ3','AQ4','AQ5']);
    expect(h1ReviewsForStage('고3-통계-03/compute2').map((r)=>r.code), ['AR1','AR2','AR3','AR4','AR5']);
    expect(h1ReviewsForStage('고3-통계-04/compute').map((r)=>r.code), ['AS1','AS2','AS3','AS4','AS5']);
    expect(h1ReviewsForStage('고3-통계-04/compute2').map((r)=>r.code), ['AT1','AT2','AT3','AT4','AT5']);
    expect(h1ReviewsForStage('고3-통계-05/compute').map((r)=>r.code), ['AU1','AU2','AU3','AU4','AU5']);
    expect(h1ReviewsForStage('고3-통계-05/compute2').map((r)=>r.code), ['AV1','AV2','AV3','AV4','AV5']);
    expect(h1ReviewsForStage('고3-이차곡선-01/compute').map((r)=>r.code), ['AX1','AX2','AX3','AX4','AX5']);
    expect(h1ReviewsForStage('고3-이차곡선-01/compute2').map((r)=>r.code), ['AY1','AY2','AY3','AY4','AY5']);
    expect(h1ReviewsForStage('고3-이차곡선-02/compute').map((r)=>r.code), ['AZ1','AZ2','AZ3','AZ4','AZ5']);
    expect(h1ReviewsForStage('고3-이차곡선-02/compute2').map((r)=>r.code), ['BA1','BA2','BA3','BA4','BA5']);
    expect(h1ReviewsForStage('고3-이차곡선-03/compute').map((r)=>r.code), ['BB1','BB2','BB3','BB4','BB5']);
    expect(h1ReviewsForStage('고3-이차곡선-03/compute2').map((r)=>r.code), ['BC1','BC2','BC3','BC4','BC5']);
    expect(h1ReviewsForStage('고3-이차곡선-04/compute').map((r)=>r.code), ['BD1','BD2','BD3','BD4','BD5']);
    expect(h1ReviewsForStage('고3-이차곡선-04/compute2').map((r)=>r.code), ['BE1','BE2','BE3','BE4','BE5']);
    expect(h1ReviewsForStage('고3-벡터-01/compute').map((r)=>r.code), ['BF1','BF2','BF3','BF4','BF5']);
    expect(h1ReviewsForStage('고3-벡터-01/compute2').map((r)=>r.code), ['BG1','BG2','BG3','BG4','BG5']);
    expect(h1ReviewsForStage('고3-벡터-02/compute').map((r)=>r.code), ['BH1','BH2','BH3','BH4','BH5']);
    expect(h1ReviewsForStage('고3-벡터-02/compute2').map((r)=>r.code), ['BI1','BI2','BI3','BI4','BI5']);
    expect(h1ReviewsForStage('고3-벡터-03/compute').map((r)=>r.code), ['BJ1','BJ2','BJ3','BJ4','BJ5']);
    expect(h1ReviewsForStage('고3-벡터-03/compute2').map((r)=>r.code), ['BK1','BK2','BK3','BK4','BK5']);
    expect(h1ReviewsForStage('고3-벡터-04/compute').map((r)=>r.code), ['BL1','BL2','BL3','BL4','BL5']);
    expect(h1ReviewsForStage('고3-벡터-04/compute2').map((r)=>r.code), ['BM1','BM2','BM3','BM4','BM5']);
    expect(h1ReviewsForStage('고3-공간-01/compute').map((r)=>r.code), ['BN1','BN2','BN3','BN4','BN5']);
    expect(h1ReviewsForStage('고3-공간-01/compute2').map((r)=>r.code), ['BO1','BO2','BO3','BO4','BO5']);
    expect(h1ReviewsForStage('고3-공간-02/compute').map((r)=>r.code), ['BP1','BP2','BP3','BP4','BP5']);
    expect(h1ReviewsForStage('고3-공간-02/compute2').map((r)=>r.code), ['BQ1','BQ2','BQ3','BQ4','BQ5']);
    expect(h1ReviewsForStage('고3-공간-03/compute').map((r)=>r.code), ['BR1','BR2','BR3','BR4','BR5']);
    expect(h1ReviewsForStage('고3-공간-03/compute2').map((r)=>r.code), ['BS1','BS2','BS3','BS4','BS5']);
    expect(h1ReviewsForStage('고3-공간-04/compute').map((r)=>r.code), ['BT1','BT2','BT3','BT4','BT5']);
    expect(h1ReviewsForStage('고3-공간-04/compute2').map((r)=>r.code), ['BU1','BU2','BU3','BU4','BU5']);
    expect(src.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(36));
    expect(h1ReviewsForStage('고3-확률-01/compute').map((r)=>r.code), ['AC1','AC2','AC4']);
    expect(h1ReviewsForStage('고3-확률-01/compute2').map((r)=>r.code), ['AD1','AD2','AD3','AD4']);
    expect(h1ReviewsForStage('고3-확률-02/compute').map((r)=>r.code), ['AE1','AE2','AE3','AE4']);
    expect(h1ReviewsForStage('고3-확률-02/compute2').map((r)=>r.code), ['AF2','AF3','AF5']);
    expect(h1ReviewsForStage('고3-확률-03/compute').map((r)=>r.code), ['AG1','AG2','AG3','AG4','AG5']);
    expect(h1ReviewsForStage('고3-확률-03/compute2').map((r)=>r.code), ['AH1','AH3']);
    expect(h1ReviewsForStage('고3-확률-04/compute').map((r)=>r.code), ['AI1','AI2','AI3','AI4']);
    expect(h1ReviewsForStage('고3-확률-04/compute2').map((r)=>r.code), ['AJ1','AJ2','AJ3']);
    expect(h1ReviewsForStage('고3-확률-05/compute').map((r)=>r.code), ['AK1','AK2','AK3','AK4']);
    expect(h1ReviewsForStage('고3-확률-05/compute2').map((r)=>r.code), ['AL1','AL2','AL3','AL4']);
    for(final code in ['AC1','AC2','AC4','AD1','AD2','AD3','AD4','AE1','AE2','AE3','AE4','AF2','AF3','AF5','AG1','AG2','AG3','AG4','AG5','AH1','AH3','AI1','AI2','AI3','AI4','AJ1','AJ2','AJ3','AK1','AK2','AK3','AK4','AL1','AL2','AL3','AL4','AM1','AM2','AM3','AM4','AM5','AN1','AN2','AN3','AN4','AN5','AO1','AO2','AO3','AO4','AO5','AP1','AP2','AP3','AP4','AP5','AQ1','AQ2','AQ3','AQ4','AQ5','AR1','AR2','AR3','AR4','AR5','AS1','AS2','AS3','AS4','AS5','AT1','AT2','AT3','AT4','AT5','AU1','AU2','AU3','AU4','AU5','AV1','AV2','AV3','AV4','AV5','AX1','AX2','AX3','AX4','AX5','AY1','AY2','AY3','AY4','AY5','AZ1','AZ2','AZ3','AZ4','AZ5','BA1','BA2','BA3','BA4','BA5','BB1','BB2','BB3','BB4','BB5','BC1','BC2','BC3','BC4','BC5','BD1','BD2','BD3','BD4','BD5','BE1','BE2','BE3','BE4','BE5','BF1','BF2','BF3','BF4','BF5','BG1','BG2','BG3','BG4','BG5','BH1','BH2','BH3','BH4','BH5','BI1','BI2','BI3','BI4','BI5','BJ1','BJ2','BJ3','BJ4','BJ5','BK1','BK2','BK3','BK4','BK5','BL1','BL2','BL3','BL4','BL5','BM1','BM2','BM3','BM4','BM5','BN1','BN2','BN3','BN4','BN5','BO1','BO2','BO3','BO4','BO5','BP1','BP2','BP3','BP4','BP5','BQ1','BQ2','BQ3','BQ4','BQ5','BR1','BR2','BR3','BR4','BR5','BS1','BS2','BS3','BS4','BS5','BT1','BT2','BT3','BT4','BT5','BU1','BU2','BU3','BU4','BU5']) {
      final r = h1ApprovedReviews[code]!;
      if (code.startsWith('BN') || code.startsWith('BO') || code.startsWith('BP') || code.startsWith('BQ') || code.startsWith('BR') || code.startsWith('BS') || code.startsWith('BT') || code.startsWith('BU')) {
        final geo = r.screens.first.allFigures.whereType<ElemGeoFigure>().single;
        expect(r.screens.first.allFigures, hasLength(1));
        expect(geo.ticks, isEmpty);
        expect(geo.angles, isEmpty);
        expect(geo.rightAngles, isEmpty);
        expect(geo.sideLabels.every((l) => !RegExp(r'[0-9]').hasMatch(l.$3)), isTrue);
        expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
        if (code == 'BN1') {
          expect(geo.sideLabels, [('A','B','기준 AB')]);
          expect(geo.segments, contains(('A','B')));
        }
        if (code == 'BN2') { expect(geo.dots, hasLength(4)); }
        if (code == 'BN4') {
          expect(geo.segments, contains(('A','C')));
          expect(geo.dashed, contains(('A','G')));
        }
        continue;
      }
      final f = r.screens.first.allFigures.whereType<ElemPlaneFigure>().single;
      if(code == 'AQ4') {
        expect(r.screens.first.allFigures, hasLength(2));
        final table = r.screens.first.allFigures.whereType<ElemTableFigure>().single;
        expect(table.header, containsAll(['z','0.5','1.0','2.0']));
        expect(table.rows.single, containsAll(['P(0 ≤ Z ≤ z)','0.1915','0.3413','0.4772']));
        expect(table.rows.single, isNot(contains('0.8185')));
        expect(table.rows.single, isNot(contains('0.3085')));
      } else if (['AR1','AR2','AR3','AS3','AS4','AS5'].contains(code)) {
        expect(r.screens.first.allFigures, hasLength(2));
        final table = r.screens.first.allFigures.whereType<ElemTableFigure>().single;
        expect(table.header, containsAll(['z','1.0','2.0']));
        expect(table.rows.single, containsAll(['P(0 ≤ Z ≤ z)','0.3413','0.4772']));
        expect(table.rows.single, isNot(contains('0.1587')));
        expect(table.rows.single, isNot(contains('0.0228')));
      } else if (['AT1','AT2','AT3','AT4','AT5','AU3','AV5'].contains(code)) {
        expect(r.screens.first.allFigures, hasLength(2));
        final table = r.screens.first.allFigures.whereType<ElemTableFigure>().single;
        expect(table.header, containsAll(['z','1.0','2.0']));
        expect(table.rows.single, containsAll(['P(0 ≤ Z ≤ z)','0.3413','0.4772']));
        if(code == 'AV5') { expect(table.rows.single, contains('0.4332')); }
        expect(table.rows.single, isNot(contains('0.1587')));
        expect(table.rows.single, isNot(contains('0.0228')));
        expect(table.rows.single, isNot(contains('0.8664')));
      } else if(code == 'AU2') {
        expect(r.screens.first.allFigures, hasLength(2));
        final table = r.screens.first.allFigures.whereType<ElemTableFigure>().single;
        expect(table.header, ['X','0','2','4']);
        expect(table.rows.single, ['P(X=x)','{1/4}','{1/2}','{1/4}']);
      } else { expect(r.screens.first.allFigures, hasLength(1)); }
      expect(f.grid, isFalse); expect(f.isGuide, isFalse);
      expect(f.dots, isEmpty); expect(f.notes, isEmpty);
      if (code.startsWith('BF') || code.startsWith('BG') || code.startsWith('BH') || code.startsWith('BI') || code.startsWith('BJ') || code.startsWith('BK') || code.startsWith('BL') || code.startsWith('BM')) {
        expect(f.labels.every((l) => !RegExp(r'[0-9]').hasMatch(l.$1)), isTrue);
      } else { expect(f.labels, isEmpty); }
      if (code == 'BE4') {
        final a = f.curves[f.curves.length - 2], b = f.curves.last;
        final ax = a.x2 - a.p, ay = a.y2 - a.q;
        final bx = b.x2 - b.p, by = b.y2 - b.q;
        final dot = ax * bx + ay * by;
        expect(dot * dot, greaterThan(0.15 * (ax * ax + ay * ay) * (bx * bx + by * by)));
        expect(f.rights, isEmpty);
      }
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
  });
  testWidgets('probability shared stages retain direct practice', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    for(final (tree,stage,codes) in [
      ('고3-확률-01','compute',['AC1','AC2','AC4']),
      ('고3-확률-01','compute2',['AD1','AD2','AD3','AD4']),
      ('고3-확률-02','compute',['AE1','AE2','AE3','AE4']),
      ('고3-확률-02','compute2',['AF2','AF3','AF5']),
      ('고3-확률-03','compute',['AG1','AG2','AG3','AG4','AG5']),
      ('고3-확률-03','compute2',['AH1','AH3']),
      ('고3-확률-04','compute',['AI1','AI2','AI3','AI4']),
      ('고3-확률-04','compute2',['AJ1','AJ2','AJ3']),
      ('고3-확률-05','compute',['AK1','AK2','AK3','AK4']),
      ('고3-확률-05','compute2',['AL1','AL2','AL3','AL4']),
      ('고3-통계-01','compute',['AM1','AM2','AM3','AM4','AM5']),
      ('고3-통계-01','compute2',['AN1','AN2','AN3','AN4','AN5']),
      ('고3-통계-02','compute',['AO1','AO2','AO3','AO4','AO5']),
      ('고3-통계-02','compute2',['AP1','AP2','AP3','AP4','AP5']),
      ('고3-통계-03','compute',['AQ1','AQ2','AQ3','AQ4','AQ5']),
      ('고3-통계-03','compute2',['AR1','AR2','AR3','AR4','AR5']),
      ('고3-통계-04','compute',['AS1','AS2','AS3','AS4','AS5']),
      ('고3-통계-04','compute2',['AT1','AT2','AT3','AT4','AT5']),
      ('고3-통계-05','compute',['AU1','AU2','AU3','AU4','AU5']),
      ('고3-통계-05','compute2',['AV1','AV2','AV3','AV4','AV5']),
      ('고3-이차곡선-01','compute',['AX1','AX2','AX3','AX4','AX5']),
      ('고3-이차곡선-01','compute2',['AY1','AY2','AY3','AY4','AY5']),
      ('고3-이차곡선-02','compute',['AZ1','AZ2','AZ3','AZ4','AZ5']),
      ('고3-이차곡선-02','compute2',['BA1','BA2','BA3','BA4','BA5']),
      ('고3-이차곡선-03','compute',['BB1','BB2','BB3','BB4','BB5']),
      ('고3-이차곡선-03','compute2',['BC1','BC2','BC3','BC4','BC5']),
      ('고3-이차곡선-04','compute',['BD1','BD2','BD3','BD4','BD5']),
      ('고3-이차곡선-04','compute2',['BE1','BE2','BE3','BE4','BE5']),
      ('고3-벡터-01','compute',['BF1','BF2','BF3','BF4','BF5']),
      ('고3-벡터-01','compute2',['BG1','BG2','BG3','BG4','BG5']),
      ('고3-벡터-02','compute',['BH1','BH2','BH3','BH4','BH5']),
      ('고3-벡터-02','compute2',['BI1','BI2','BI3','BI4','BI5']),
      ('고3-벡터-03','compute',['BJ1','BJ2','BJ3','BJ4','BJ5']),
      ('고3-벡터-03','compute2',['BK1','BK2','BK3','BK4','BK5']),
      ('고3-벡터-04','compute',['BL1','BL2','BL3','BL4','BL5']),
      ('고3-벡터-04','compute2',['BM1','BM2','BM3','BM4','BM5']),
      ('고3-공간-01','compute',['BN1','BN2','BN3','BN4','BN5']),
      ('고3-공간-01','compute2',['BO1','BO2','BO3','BO4','BO5']),
      ('고3-공간-02','compute',['BP1','BP2','BP3','BP4','BP5']),
      ('고3-공간-02','compute2',['BQ1','BQ2','BQ3','BQ4','BQ5']),
      ('고3-공간-03','compute',['BR1','BR2','BR3','BR4','BR5']),
      ('고3-공간-03','compute2',['BS1','BS2','BS3','BS4','BS5']),
      ('고3-공간-04','compute',['BT1','BT2','BT3','BT4','BT5']),
      ('고3-공간-04','compute2',['BU1','BU2','BU3','BU4','BU5']),
      ('고3-공간-05','compute',['CL1','CL2','CL3','CL4','CL5']),
      ('고3-공간-05','compute2',['CL5','CM1','CM2','CM3','CM4','CM5']),
    ]) {
      final id = '$tree/$stage';
      await store.saveRun(id, passed: true, correct: 10, averageSeconds: 1, grade: ElemGrade.a);
      await tester.pumpWidget(elemTestApp(ElemCourseScreen(
        key: ValueKey(id), grade:12, store:store, enableSound:false,
        initialUnitId:tree.startsWith('고3-통계')?'h3-stat':tree.startsWith('고3-이차곡선')?'h3-conic':tree.startsWith('고3-벡터')?'h3-vec':tree.startsWith('고3-공간')?'h3-space':'h3-prob', initialTreeId:tree,
      )));
      await tester.pumpAndSettle();
      final row = find.byKey(ValueKey('elem-stage-$id'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      for(final code in codes) {
        expect(find.byKey(ValueKey('elem-basic-review-$id-$code')), findsOneWidget);
      }
      final button = find.byKey(ValueKey('elem-basic-practice-$id'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      final practice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
      expect(practice.tree.stages[practice.stageIndex].id, id);
      expect(practice.skipTypeGuidance, isTrue);
      expect(tester.takeException(), isNull);
    }
  });
  test('remaining approved manuscript data match the compiled text', () {
    final src = File('docs/elementary_concepts/h1-approved-remaining.types.txt').readAsStringSync();
    expect(h1ApprovedRemainingSource, src);
    final lines = src.split('\n').where((l) => l.startsWith('# @approved-review ')).toList();
    expect(lines, hasLength(70));
    for (final line in lines) {
      final r = jsonDecode(line.substring('# @approved-review '.length)) as Map<String,dynamic>;
      final review = h1ApprovedReviews[r['code']]!;
      expect(review.title, r['title']);
      expect(review.difficulty, r['difficulty']);
      expect(review.screens, hasLength(6));
    }
  });

  test('approved H1 corrections and H2 exact source, no answer-revealing figures', () {
    final h1 = File('docs/elementary_concepts/h1-approved-remaining.types.txt').readAsStringSync();
    for (final removed in ['경우(`a = 4`)','교체 예제 — `h1-line.md`','초안 보기 교정','근호 윗줄 연결 조판','유리함수(상수함수로 퇴화하지 않음)']) {
      expect(h1, isNot(contains(removed)));
    }
    expect(h1, contains('경계의 경우도 포함될까?'));
    expect(h1, contains('c ≠ 0'));
    final h2 = File('docs/elementary_concepts/h2-approved-explog.types.txt').readAsStringSync();
    expect(h2ApprovedExplogSource, h2);
    expect(h2.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(3));
    for (final (tree, code) in [('고2-지수로-01','K1'),('고2-지수로-05','K3'),('고2-지수로-02','K4')]) {
      expect(h1ReviewsForStage('$tree/compute').single.code, code);
      expect(h1ReviewsForStage('$tree/compute2'), isEmpty);
      final review = h1ApprovedReviews[code]!;
      expect(review.screens.first.check!.choices, hasLength(2));
      expect(review.screens[1].allFigures, isNotEmpty);
    }
    final curve = h1ApprovedReviews['K3']!.screens.first.allFigures.single as ElemPlaneFigure;
    expect(curve.grid, isFalse);
    expect(curve.dots, isEmpty);
    expect(curve.labels, isEmpty);
    expect(curve.curves.every((c) => !c.asymptotes), isTrue);
    expect(h1ReviewsForStage('고2-지수로-07/compute'), isEmpty);
    expect(h1ReviewsForStage('고2-지수로-09/compute'), isEmpty);
    expect(h1ReviewsForStage('고2-지수로-10/compute'), isEmpty);
  });

  test('approved trig source and figures protect unknown values until step 2', () {
    final src = File('docs/elementary_concepts/h2-approved-trig.types.txt').readAsStringSync();
    expect(h2ApprovedTrigSource, src);
    expect(src.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(11));
    for (final (tree, code) in [('고2-삼각-01','L1'),('고2-삼각-02','L2'),('고2-삼각-07','L3'),('고2-삼각-10','L4'),('고2-삼각-04','L5'),('고2-삼각-08','L6'),('고2-삼각-09','L7')]) {
      expect(h1ReviewsForStage('$tree/compute').single.code, code);
      expect(h1ReviewsForStage('$tree/compute2'), isEmpty);
      final review = h1ApprovedReviews[code]!;
      expect(review.screens.first.check!.choices, hasLength(2));
      final first = review.screens.first.allFigures.single as ElemPlaneFigure;
      expect(first.grid, isFalse, reason: code);
      expect(first.isGuide, isFalse, reason: 'standard painter required for label-free diagram: $code');
      expect(first.piTicks, isFalse, reason: code);
      expect(first.dots, isEmpty, reason: code);
      expect(first.labels, isEmpty, reason: code);
      expect(first.notes, isEmpty, reason: code);
      expect(first.segs.every((s) => s.label.isEmpty), isTrue, reason: code);
      expect(first.curves.every((c) => !c.asymptotes), isTrue, reason: code);
      expect(review.screens[1].allFigures.single, isA<ElemTableFigure>());
      for (final s in review.screens.skip(2)) {
        expect(s.allFigures, isEmpty, reason: code);
      }
    }
    final unit = h1ApprovedReviews['L5']!.screens.first.allFigures.single as ElemPlaneFigure;
    expect(unit.circles, [(0.0,0.0,1.0)]);
    expect(unit.segs, isEmpty);
    final l8 = h1ApprovedReviews['L8']!;
    expect(h1ReviewsForStage('고2-삼각-05/compute').single.code, 'L8');
    expect(h1ReviewsForStage('고2-삼각-05/compute2'), isEmpty);
    expect(l8.screens.first.check!.choices, hasLength(2));
    final tri = l8.screens.first.allFigures.single as ElemGeoFigure;
    expect(tri.sideLabels, isEmpty);
    expect(tri.angles, isEmpty);
    expect(tri.rightAngles, isEmpty);
    expect(tri.ticks, isEmpty);
    expect(tri.dots, isEmpty);
    expect(tri.polygon, ['A','B','C']);
    expect(l8.screens[1].allFigures.single, isA<ElemTableFigure>());
    for(final page in l8.screens.skip(2)) {
      expect(page.allFigures, isEmpty);
    }
  });

  test('approved sequence source and no numerical answer before step 2', () {
    final src = File('docs/elementary_concepts/h2-approved-seq.types.txt').readAsStringSync();
    expect(h2ApprovedSeqSource, src);
    expect(src.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(8));
    for (var i = 1; i <= 5; i++) {
      final code = 'M$i';
      final tree = '고2-수열-0$i';
      expect(h1ReviewsForStage('$tree/compute').map((r)=>r.code), i == 5 ? ['M5','M5_2'] : [code]);
      expect(h1ReviewsForStage('$tree/compute2').map((r)=>r.code), i == 1 ? ['CY1'] : i == 2 ? ['CY2'] : []);
      final review = h1ApprovedReviews[code]!;
      expect(review.screens.first.check!.choices, hasLength(2));
      final first = review.screens.first.allFigures.single;
      if (first is ElemPlaneFigure) {
        expect(first.grid, isFalse);
        expect(first.isGuide, isFalse);
        expect(first.piTicks, isFalse);
        expect(first.dots, isEmpty);
        expect(first.labels, isEmpty);
        expect(first.notes, isEmpty);
      }
      expect(review.screens[1].allFigures.single, isA<ElemTableFigure>());
      for (final page in review.screens.skip(2)) {
        expect(page.allFigures, isEmpty);
      }
    }
  });
  test('approved limit source, distinct stages and neutral first diagrams', () {
    final src = File('docs/elementary_concepts/h2-approved-limit.types.txt').readAsStringSync();
    expect(h2ApprovedLimitSource, src);
    expect(src.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(12));
    for (final (stage, code) in [('01/compute','N1'),('02/compute','N2A'),('02/compute2','N2B'),
      ('03/compute','N3'),('04/compute','N4'),('05/compute','N5')]) {
      expect(h1ReviewsForStage('고2-극한-$stage').map((r)=>r.code), code == 'N2B' ? ['N2B','N2B_2'] : code == 'N4' ? ['N4','N4_2'] : [code]);
      final review = h1ApprovedReviews[code]!;
      expect(review.screens.first.check!.choices, hasLength(2));
      final first = review.screens.first.allFigures.single;
      if (first is ElemPlaneFigure) {
        expect(first.grid, isFalse);
        expect(first.isGuide, isFalse);
        expect(first.piTicks, isFalse);
        expect(first.dots, isEmpty);
        expect(first.labels, isEmpty);
        expect(first.notes, isEmpty);
        expect(first.curves.every((c) => !c.asymptotes), isTrue);
      }
      expect(review.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고2-극한-01/compute2').single.code, 'S1');
  });

  testWidgets('actual approved limit pages render limit, cases, radical and nested fractions', (tester) async {
    await setLandscape(tester);
    Future<void> showPage(String code, int page) async {
      final review = h1ApprovedReviews[code]!;
      await tester.pumpWidget(elemTestApp(ElemConceptScreen(
        key: ValueKey('$code-$page'), title: review.title, screens: [review.screens[page]],
        useTreeRecap: false, wrapChoices: true,
      )));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await showPage('N1',0);
    expect(find.byType(ElemPiecewiseView), findsWidgets);
    expect(find.byType(ElemLimit), findsWidgets);
    await showPage('N4',0);
    expect(find.byType(ElemPiecewiseView), findsWidgets);
    await showPage('N2B',1);
    expect(find.byType(ElemRadical), findsWidgets);
    expect(find.byType(ElemStackedFraction), findsWidgets);
    await showPage('N2A',3);
    expect(find.byType(ElemLimit), findsWidgets);
    expect(find.descendant(of: find.byType(ElemStackedFraction), matching: find.byType(ElemStackedFraction)), findsWidgets);
  });
  test('approved L9 and differential source, neutral first diagrams', () {
    final src = File('docs/elementary_concepts/h2-approved-diff.types.txt').readAsStringSync();
    expect(h2ApprovedDiffSource, src);
    expect(src.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(10));
    for (final (tree, code) in [('고2-삼각-06','L9'),('고2-미분-01','O1'),('고2-미분-02','O2'),
      ('고2-미분-03','O3'),('고2-미분-04','O4'),('고2-미분-05','O5')]) {
      expect(h1ReviewsForStage('$tree/compute').single.code, code);
      expect(h1ReviewsForStage('$tree/compute2').map((r)=>r.code), code == 'L9' ? ['Q5','Q5_2'] : [const {'O1':'S2','O2':'S3','O3':'Q4','O4':'S4','O5':'S5'}[code]]);
      final review = h1ApprovedReviews[code]!;
      expect(review.screens.first.check!.choices, hasLength(2));
      final first = review.screens.first.allFigures.single as ElemPlaneFigure;
      expect(first.grid, isFalse);
      expect(first.isGuide, isFalse);
      expect(first.piTicks, isFalse);
      expect(first.dots, isEmpty);
      expect(first.labels, isEmpty);
      expect(first.notes, isEmpty);
      expect(first.curves.every((c) => !c.asymptotes), isTrue);
      expect(review.screens[1].allFigures.single, isA<ElemTableFigure>());
      for(final page in review.screens.skip(2)) {
        expect(page.allFigures, isEmpty);
      }
    }
    expect(h1ReviewsForStage('고2-삼각-03/compute'), isEmpty);
  });
  test('approved integral source and neutral first diagrams', () {
    final src = File('docs/elementary_concepts/h2-approved-integ.types.txt').readAsStringSync();
    expect(h2ApprovedIntegSource, src);
    expect(src.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(12));
    expect(RegExp(r'\]_\{').hasMatch(src), isFalse);
    for(var i=1;i<=5;i++) {
      final code = 'P$i';
      final tree = '고2-적분-0$i';
      expect(h1ReviewsForStage('$tree/compute').single.code, code);
      expect(h1ReviewsForStage('$tree/compute2').map((r)=>r.code), i == 4 ? ['T4','T4_2'] : ['T$i']);
      final review = h1ApprovedReviews[code]!;
      expect(review.screens.first.check!.choices, hasLength(2));
      final first = review.screens.first.allFigures.single as ElemPlaneFigure;
      expect(first.grid, isFalse);
      expect(first.isGuide, isFalse);
      expect(first.piTicks, isFalse);
      expect(first.dots, isEmpty);
      expect(first.labels, isEmpty);
      expect(first.notes, isEmpty);
      expect(review.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
  });

  testWidgets('approved integral limits and fractions render in actual concept pages', (tester) async {
    await setLandscape(tester);
    Future<void> showPage(String code,int page) async {
      final review = h1ApprovedReviews[code]!;
      await tester.pumpWidget(elemTestApp(ElemConceptScreen(
        key: ValueKey('$code-$page'), title: review.title, screens: [review.screens[page]],
        useTreeRecap: false, wrapChoices: true,
      )));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await showPage('P2',0);
    expect(find.byType(ElemIntegral), findsWidgets);
    await showPage('P3',2);
    expect(find.byType(ElemIntegral), findsWidgets);
    expect(find.byType(ElemLimit), findsWidgets);
    expect(find.byType(ElemStackedFraction), findsWidgets);
    await showPage('P4',1);
    expect(find.byType(ElemIntegral), findsWidgets);
    expect(find.byType(ElemStackedFraction), findsWidgets);
    await showPage('P5',2);
    expect(find.byType(ElemIntegral), findsWidgets);
  });
  test('approved Q and R manuscripts, exact stages and neutral diagrams', () {
    final src = File('docs/elementary_concepts/h3-approved-seqlim.types.txt').readAsStringSync();
    expect(h3ApprovedSeqlimSource, src);
    expect(src.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(10));
    for (final (stage,code) in [
      ('고2-극한-03/compute2','Q1'),('고2-극한-04/compute2','Q2'),('고2-극한-05/compute2','Q3'),
      ('고2-미분-03/compute2','Q4'),('고2-삼각-06/compute2','Q5'),('고2-적분-06/compute','R1'),
      ('고3-수열극한-01/compute','R2'),('고3-수열극한-02/compute','R3'),
      ('고3-수열극한-03/compute','R4'),('고3-수열극한-04/compute','R5'),
    ]) {
      expect(h1ReviewsForStage(stage).map((r)=>r.code), code == 'Q5' ? ['Q5','Q5_2'] : [code]);
      final r = h1ApprovedReviews[code]!;
      expect(r.screens.first.check!.choices, hasLength(2));
      final f = r.screens.first.allFigures.single as ElemPlaneFigure;
      expect(f.grid, isFalse); expect(f.isGuide, isFalse);
      expect(f.piTicks, isFalse); expect(f.dots, isEmpty);
      expect(f.labels, isEmpty); expect(f.notes, isEmpty);
      expect(f.curves.every((c) => !c.asymptotes), isTrue);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
      if (code == 'R1') expect(h1ReviewsForStage(stage.replaceFirst('/compute','/compute2')), isEmpty);
    }
  });
  testWidgets('Q and R formula tokens render in actual approved pages', (tester) async {
    await setLandscape(tester);
    Future<void> showPage(String code, int page) async {
      final review = h1ApprovedReviews[code]!;
      await tester.pumpWidget(elemTestApp(ElemConceptScreen(
        key: ValueKey('$code-$page'), title: review.title, screens: [review.screens[page]],
        useTreeRecap: false, wrapChoices: true,
      )));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await showPage('Q2',0);
    expect(find.byType(ElemPiecewiseView), findsWidgets);
    await showPage('Q2',3);
    expect(find.byType(ElemRadical), findsWidgets);
    expect(find.byType(ElemStackedFraction), findsWidgets);
    await showPage('R1',5);
    expect(find.byType(ElemIntegral), findsWidgets);
    await showPage('R2',0);
    expect(find.byType(ElemLimit), findsWidgets);
    await showPage('R4',0);
    expect(find.byKey(const ValueKey('elem-sum-n=1-∞')), findsWidgets);
    await showPage('R5',0);
    expect(find.byKey(const ValueKey('elem-sum-n=1-∞')), findsWidgets);
  });
  test('approved S manuscripts, exact stages and neutral diagrams', () {
    for (final (stage,code) in [
      ('고2-극한-01/compute2','S1'),('고2-미분-01/compute2','S2'),('고2-미분-02/compute2','S3'),
      ('고2-미분-04/compute2','S4'),('고2-미분-05/compute2','S5'),
    ]) {
      expect(h1ReviewsForStage(stage).single.code, code);
      final r = h1ApprovedReviews[code]!;
      expect(r.screens.first.check!.choices, hasLength(2));
      final f = r.screens.first.allFigures.single as ElemPlaneFigure;
      expect(f.grid, isFalse); expect(f.isGuide, isFalse);
      expect(f.piTicks, isFalse); expect(f.dots, isEmpty);
      expect(f.labels, isEmpty); expect(f.notes, isEmpty);
      expect(f.curves.every((c) => !c.asymptotes), isTrue);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
  });
  test('approved T and U manuscripts, exact stages and neutral diagrams', () {
    for (final (stage,code) in [
      ('고2-적분-01/compute2','T1'),('고2-적분-02/compute2','T2'),('고2-적분-03/compute2','T3'),('고2-적분-04/compute2','T4'),('고2-적분-05/compute2','T5'),
      ('고3-수열극한-01/compute2','U1'),('고3-수열극한-02/compute2','U2'),('고3-수열극한-03/compute2','U3'),('고3-수열극한-04/compute2','U4'),('고3-수열극한-응용/twostep','U5'),
    ]) {
      expect(h1ReviewsForStage(stage).map((r)=>r.code), code == 'T4' ? ['T4','T4_2'] : code == 'U4' ? ['U4','U4_2'] : [code]);
      final r = h1ApprovedReviews[code]!;
      expect(r.screens.first.check!.choices, hasLength(2));
      final f = r.screens.first.allFigures.single as ElemPlaneFigure;
      expect(f.grid, isFalse); expect(f.isGuide, isFalse);
      expect(f.piTicks, isFalse); expect(f.dots, isEmpty);
      expect(f.labels, isEmpty); expect(f.notes, isEmpty);
      expect(f.curves.every((c) => !c.asymptotes), isTrue);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    for(final stage in ['blank','reverse','mix','speed']) {
      expect(h1ReviewsForStage('고3-수열극한-응용/$stage'), isEmpty);
    }
  });
  test('approved V manuscripts, exact stages and neutral diagrams', () {
    final src = File('docs/elementary_concepts/h3-approved-diff2.types.txt').readAsStringSync();
    expect(h3ApprovedDiff2Source, src);
    expect(src.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(17));
    for(var i=1;i<=5;i++) {
      final stage = '고3-미분법-0$i/compute';
      final code = 'V$i';
      expect(h1ReviewsForStage(stage).single.code, code);
      expect(h1ReviewsForStage('고3-미분법-0$i/compute2').map((r)=>r.code), i == 5 ? ['W5','W5_2','W5_3'] : ['W$i']);
      final r = h1ApprovedReviews[code]!;
      expect(r.screens.first.check!.choices, hasLength(2));
      final f = r.screens.first.allFigures.single as ElemPlaneFigure;
      expect(f.grid, isFalse); expect(f.isGuide, isFalse);
      expect(f.piTicks, isFalse); expect(f.dots, isEmpty);
      expect(f.labels, isEmpty); expect(f.notes, isEmpty);
      expect(f.curves.every((c) => !c.asymptotes), isTrue);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    final stages = ['blank','reverse','mix','twostep','speed'];
    for(var i=0;i<stages.length;i++) {
      expect(h1ReviewsForStage('고3-미분법-응용/${stages[i]}').single.code, 'X${i+1}');
    }
  });
  testWidgets('V1 approved fractional superscripts render without literal caret', (tester) async {
    await setLandscape(tester);
    final review = h1ApprovedReviews['V1']!;
    for(final page in [0,1]) {
      await tester.pumpWidget(elemTestApp(ElemConceptScreen(
        key: ValueKey('V1-$page'), title: review.title, screens: [review.screens[page]],
        useTreeRecap: false, wrapChoices: true,
      )));
      await tester.pumpAndSettle();
      final superWidgets = tester.widgetList<ElemSuperscript>(find.byType(ElemSuperscript)).toList();
      expect(superWidgets.any((w) => w.exponent == '5/x'), isTrue);
      if(page==1) expect(superWidgets.any((w) => w.exponent == '1/t'), isTrue);
      expect(find.descendant(of:find.byType(ElemSuperscript),matching:find.byType(ElemStackedFraction)), findsWidgets);
      expect(find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText().contains('^{')), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });
  test('approved W manuscripts and neutral diagrams', () {
    for(var i=1;i<=5;i++) {
      final r = h1ApprovedReviews['W$i']!;
      expect(h1ReviewsForStage('고3-미분법-0$i/compute2').map((r)=>r.code), i == 5 ? ['W5','W5_2','W5_3'] : ['W$i']);
      expect(r.screens.first.check!.choices, hasLength(2));
      final f = r.screens.first.allFigures.single as ElemPlaneFigure;
      expect(f.grid, isFalse); expect(f.isGuide, isFalse);
      expect(f.piTicks, isFalse); expect(f.dots, isEmpty);
      expect(f.labels, isEmpty); expect(f.notes, isEmpty);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
  });
  testWidgets('W approved exponents and radicals render', (tester) async {
    await setLandscape(tester);
    for(final code in ['W1','W3','W4']) {
      final r = h1ApprovedReviews[code]!;
      await tester.pumpWidget(elemTestApp(ElemConceptScreen(
        key: ValueKey(code),title:r.title,screens:[r.screens[code=='W4'?1:0]],
        useTreeRecap:false,wrapChoices:true,
      )));
      await tester.pumpAndSettle();
      if(code!='W4') expect(find.byType(ElemSuperscript), findsWidgets);
      expect(find.byWidgetPredicate((w) => w is RichText && (w.text.toPlainText().contains('^{') || w.text.toPlainText().contains('√{'))), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });
  test('approved X and Z source and neutral diagrams', () {
    final src = File('docs/elementary_concepts/h3-approved-integ2.types.txt').readAsStringSync();
    expect(h3ApprovedInteg2Source, src);
    expect(src.split('\n').where((l) => l.startsWith('# @approved-review ')), hasLength(16));
    expect(h1ReviewsForStage('고3-적분법-02/compute').map((r)=>r.code), ['Z2','Z3']);
    for(final code in ['X1','X2','X3','X4','X5','Z1','Z2','Z3','Z4','Z5','AA1','AA2','AA3','AA3_2','AA4','AA5','AB1','AB2','AB3','AB4','AB5']) {
      final r = h1ApprovedReviews[code]!;
      expect(r.screens.first.check!.choices, hasLength(2));
      final f = r.screens.first.allFigures.single as ElemPlaneFigure;
      expect(f.grid, isFalse); expect(f.isGuide, isFalse);
      expect(f.piTicks, isFalse); expect(f.dots, isEmpty); expect(f.labels, isEmpty); expect(f.notes, isEmpty);
      expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
    }
    expect(h1ReviewsForStage('고3-적분법-01/compute2').single.code, 'AA1');
    expect(h1ReviewsForStage('고3-적분법-02/compute2').map((r)=>r.code), ['AA2','AA3','AA3_2']);
    expect(h1ReviewsForStage('고3-적분법-03/compute2').single.code, 'AA4');
    expect(h1ReviewsForStage('고3-적분법-04/compute2').single.code, 'AA5');
    final stages = ['blank','reverse','mix','twostep','speed'];
    for(var i=0;i<stages.length;i++) {
      expect(h1ReviewsForStage('고3-적분법-응용/${stages[i]}').single.code, 'AB${i+1}');
    }
  });
  testWidgets('Z approved integrals radicals and fractions render', (tester) async {
    await setLandscape(tester);
    for(final code in ['Z1','Z2','Z3','Z4','Z5','AA1','AA2','AA3','AA3_2','AA4','AA5','AB1','AB2','AB3','AB4','AB5']) {
      final r = h1ApprovedReviews[code]!;
      await tester.pumpWidget(elemTestApp(ElemConceptScreen(
        key: ValueKey(code),title:r.title,screens:[r.screens[1]],useTreeRecap:false,wrapChoices:true,
      )));
      await tester.pumpAndSettle();
      expect(find.byWidgetPredicate((w) => w is RichText && (w.text.toPlainText().contains('^{') || w.text.toPlainText().contains('√{') || w.text.toPlainText().contains('∫_{'))), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets('new mapped stages reach same old practice keys, D2/D5 share one stage', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    final cases = [
      ('h1-equation','고1-방정식-06','compute3',['D2','D5']),
      ('h1-matrix','고1-행렬-02','compute5',['G2']),
      ('h1-line','고1-직선-01','compute2',['H8']),
      ('h1-prop','고1-명제-05','compute',['D4']),
      ('h1-fn','고1-함수-10','compute2',['J2']),
      ('h1-absfn','고1-절댓값-02','compute',['BV3']),
      ('h1-circle','고1-원-01','compute',['CN1']),
      ('h1-circle','고1-원-01','compute',['CN2']),
      ('h1-circle','고1-원-01','compute',['CN3']),
      ('h1-circle','고1-원-01','compute',['CN4']),
      ('h1-circle','고1-원-01','compute2',['CJ2']),
      ('h1-circle','고1-원-01','compute2',['CP1']),
      ('h1-circle','고1-원-01','compute2',['CP2']),
      ('h1-circle','고1-원-01','compute2',['CP3']),
      ('h1-circle','고1-원-02','compute',['CP4']),
      ('h1-circle','고1-원-02','compute',['CP5']),
      ('h1-circle','고1-원-02','compute',['CQ1']),
      ('h1-circle','고1-원-02','compute2',['CQ2']),
      ('h1-circle','고1-원-02','compute2',['CQ3']),
      ('h1-circle','고1-원-02','compute2',['CQ4']),
      ('h1-circle','고1-원-02','compute2',['CQ5']),
      ('h1-circle','고1-원-03','compute',['CR1']),
      ('h1-circle','고1-원-03','compute',['CR2']),
      ('h1-circle','고1-원-03','compute',['CR3']),
      ('h1-circle','고1-원-03','compute',['CR4']),
      ('h1-circle','고1-원-03','compute2',['CR5']),
      ('h1-circle','고1-원-03','compute2',['CS1']),
      ('h1-circle','고1-원-03','compute2',['CS2']),
      ('h1-circle','고1-원-03','compute2',['CS3']),
      ('h1-circle','고1-원-04','compute',['CT2']),
      ('h1-circle','고1-원-04','compute',['CT1']),
      ('h1-circle','고1-원-04','compute2',['CU2']),
      ('h1-circle','고1-원-04','compute2',['CU1']),
      ('h1-circle','고1-원-05','compute2',['CT3']),
      ('h1-circle','고1-원-05','compute2',['CT4']),
      ('h1-circle','고1-원-04','compute',['CV1']),
      ('h1-circle','고1-원-04','compute',['CV2']),
      ('h1-circle','고1-원-04','compute2',['CV3']),
      ('h1-circle','고1-원-04','compute2',['CV4']),
      ('h1-circle','고1-원-05','compute',['CJ5']),
      ('h3-comb','고3-경우-01','compute',['BZ1']),
      ('h3-comb','고3-경우-01','compute',['BZ2']),
      ('h3-comb','고3-경우-01','compute',['BZ3']),
      ('h3-comb','고3-경우-01','compute',['BZ4']),
      ('h3-comb','고3-경우-01','compute',['BZ5']),
      ('h3-comb','고3-경우-01','compute2',['CA1']),
      ('h3-comb','고3-경우-01','compute2',['CA2']),
      ('h3-comb','고3-경우-01','compute2',['CA3']),
      ('h3-comb','고3-경우-01','compute2',['CA4']),
      ('h3-comb','고3-경우-01','compute2',['CA5']),
      ('h3-comb','고3-경우-02','compute',['CB1']),
      ('h3-comb','고3-경우-02','compute',['CB2']),
      ('h3-comb','고3-경우-02','compute',['CB3']),
      ('h3-comb','고3-경우-02','compute',['CB4']),
      ('h3-comb','고3-경우-02','compute',['CB5']),
      ('h3-comb','고3-경우-02','compute2',['CC1']),
      ('h3-comb','고3-경우-02','compute2',['CC2']),
      ('h3-comb','고3-경우-02','compute2',['CC3']),
      ('h3-comb','고3-경우-02','compute2',['CC4']),
      ('h3-comb','고3-경우-02','compute2',['CC5']),
      ('h3-comb','고3-경우-03','compute',['CD1']),
      ('h3-comb','고3-경우-03','compute',['CD2']),
      ('h3-comb','고3-경우-03','compute',['CD3']),
      ('h3-comb','고3-경우-03','compute',['CD4']),
      ('h3-comb','고3-경우-03','compute',['CD5']),
      ('h3-comb','고3-경우-03','compute2',['CE1']),
      ('h3-comb','고3-경우-03','compute2',['CE2']),
      ('h3-comb','고3-경우-03','compute2',['CE3']),
      ('h3-comb','고3-경우-03','compute2',['CE4']),
      ('h3-comb','고3-경우-03','compute2',['CE5']),
      ('h3-comb','고3-경우-04','compute',['CF1']),
      ('h3-comb','고3-경우-04','compute',['CF2']),
      ('h3-comb','고3-경우-04','compute',['CF3']),
      ('h3-comb','고3-경우-04','compute',['CF4']),
      ('h3-comb','고3-경우-04','compute',['CF5']),
      ('h3-comb','고3-경우-04','compute2',['CG1']),
      ('h3-comb','고3-경우-04','compute2',['CG2']),
      ('h3-comb','고3-경우-04','compute2',['CG3']),
      ('h3-comb','고3-경우-04','compute2',['CG4']),
      ('h3-comb','고3-경우-04','compute2',['CG5']),
      ('h3-comb','고3-경우-05','compute',['CH1']),
      ('h3-comb','고3-경우-05','compute',['CH2']),
      ('h3-comb','고3-경우-05','compute',['CH3']),
      ('h3-comb','고3-경우-05','compute',['CH4']),
      ('h3-comb','고3-경우-05','compute',['CH5']),
      ('h3-comb','고3-경우-05','compute2',['CI1']),
      ('h3-comb','고3-경우-05','compute2',['CI2']),
      ('h3-comb','고3-경우-05','compute2',['CI3']),
      ('h3-comb','고3-경우-05','compute2',['CI4']),
      ('h3-comb','고3-경우-05','compute2',['CI5']),
      ('h2-explog','고2-지수로-01','compute',['K1']),
      ('h2-explog','고2-지수로-05','compute',['K3']),
      ('h2-explog','고2-지수로-02','compute',['K4']),
      ('h2-trig','고2-삼각-01','compute',['L1']),
      ('h2-trig','고2-삼각-02','compute',['L2']),
      ('h2-trig','고2-삼각-07','compute',['L3']),
      ('h2-trig','고2-삼각-10','compute',['L4']),
      ('h2-trig','고2-삼각-04','compute',['L5']),
      ('h2-trig','고2-삼각-08','compute',['L6']),
      ('h2-trig','고2-삼각-09','compute',['L7']),
      ('h2-trig','고2-삼각-05','compute',['L8']),
      ('h2-seq','고2-수열-01','compute',['M1']),
      ('h2-seq','고2-수열-02','compute',['M2']),
      ('h2-seq','고2-수열-03','compute',['M3']),
      ('h2-seq','고2-수열-04','compute',['M4']),
      ('h2-seq','고2-수열-05','compute',['M5']),
      ('h2-limit','고2-극한-01','compute',['N1']),
      ('h2-limit','고2-극한-02','compute',['N2A']),
      ('h2-limit','고2-극한-02','compute2',['N2B']),
      ('h2-limit','고2-극한-03','compute',['N3']),
      ('h2-limit','고2-극한-04','compute',['N4']),
      ('h2-limit','고2-극한-05','compute',['N5']),
      ('h2-trig','고2-삼각-06','compute',['L9']),
      ('h2-diff','고2-미분-01','compute',['O1']),
      ('h2-diff','고2-미분-02','compute',['O2']),
      ('h2-diff','고2-미분-03','compute',['O3']),
      ('h2-diff','고2-미분-04','compute',['O4']),
      ('h2-diff','고2-미분-05','compute',['O5']),
      ('h2-integ','고2-적분-01','compute',['P1']),
      ('h2-integ','고2-적분-02','compute',['P2']),
      ('h2-integ','고2-적분-03','compute',['P3']),
      ('h2-integ','고2-적분-04','compute',['P4']),
      ('h2-integ','고2-적분-05','compute',['P5']),
      ('h2-limit','고2-극한-03','compute2',['Q1']),
      ('h2-limit','고2-극한-04','compute2',['Q2']),
      ('h2-limit','고2-극한-05','compute2',['Q3']),
      ('h2-diff','고2-미분-03','compute2',['Q4']),
      ('h2-trig','고2-삼각-06','compute2',['Q5']),
      ('h2-integ','고2-적분-06','compute',['R1']),
      ('h3-seqlim','고3-수열극한-01','compute',['R2']),
      ('h3-seqlim','고3-수열극한-02','compute',['R3']),
      ('h3-seqlim','고3-수열극한-03','compute',['R4']),
      ('h3-seqlim','고3-수열극한-04','compute',['R5']),
      ('h2-limit','고2-극한-01','compute2',['S1']),
      ('h2-diff','고2-미분-01','compute2',['S2']),
      ('h2-diff','고2-미분-02','compute2',['S3']),
      ('h2-diff','고2-미분-04','compute2',['S4']),
      ('h2-diff','고2-미분-05','compute2',['S5']),
      ('h2-integ','고2-적분-01','compute2',['T1']),
      ('h2-integ','고2-적분-02','compute2',['T2']),
      ('h2-integ','고2-적분-03','compute2',['T3']),
      ('h2-integ','고2-적분-04','compute2',['T4','T4_2']),
      ('h2-integ','고2-적분-05','compute2',['T5']),
      ('h3-seqlim','고3-수열극한-01','compute2',['U1']),
      ('h3-seqlim','고3-수열극한-02','compute2',['U2']),
      ('h3-seqlim','고3-수열극한-03','compute2',['U3']),
      ('h3-seqlim','고3-수열극한-04','compute2',['U4','U4_2']),
      ('h3-seqlim','고3-수열극한-응용','twostep',['U5']),
      ('h3-diff2','고3-미분법-01','compute',['V1']),
      ('h3-diff2','고3-미분법-02','compute',['V2']),
      ('h3-diff2','고3-미분법-03','compute',['V3']),
      ('h3-diff2','고3-미분법-04','compute',['V4']),
      ('h3-diff2','고3-미분법-05','compute',['V5']),
      ('h3-diff2','고3-미분법-01','compute2',['W1']),
      ('h3-diff2','고3-미분법-02','compute2',['W2']),
      ('h3-diff2','고3-미분법-03','compute2',['W3']),
      ('h3-diff2','고3-미분법-04','compute2',['W4']),
      ('h3-diff2','고3-미분법-05','compute2',['W5','W5_2','W5_3']),
      ('h3-diff2','고3-미분법-응용','blank',['X1']),
      ('h3-diff2','고3-미분법-응용','reverse',['X2']),
      ('h3-diff2','고3-미분법-응용','mix',['X3']),
      ('h3-diff2','고3-미분법-응용','twostep',['X4']),
      ('h3-diff2','고3-미분법-응용','speed',['X5']),
      ('h3-integ2','고3-적분법-01','compute',['Z1']),
      ('h3-integ2','고3-적분법-02','compute',['Z2']),
      ('h3-integ2','고3-적분법-02','compute',['Z3']),
      ('h3-integ2','고3-적분법-03','compute',['Z4']),
      ('h3-integ2','고3-적분법-04','compute',['Z5']),
      ('h3-integ2','고3-적분법-01','compute2',['AA1']),
      ('h3-integ2','고3-적분법-02','compute2',['AA2']),
      ('h3-integ2','고3-적분법-02','compute2',['AA3']),
      ('h3-integ2','고3-적분법-03','compute2',['AA4']),
      ('h3-integ2','고3-적분법-04','compute2',['AA5']),
      ('h3-integ2','고3-적분법-응용','blank',['AB1']),
      ('h3-integ2','고3-적분법-응용','reverse',['AB2']),
      ('h3-integ2','고3-적분법-응용','mix',['AB3']),
      ('h3-integ2','고3-적분법-응용','twostep',['AB4']),
      ('h3-integ2','고3-적분법-응용','speed',['AB5']),
      ('h3-prob','고3-확률-01','compute',['AC1']),
      ('h3-prob','고3-확률-01','compute',['AC2']),
      ('h3-prob','고3-확률-01','compute',['AC4']),
      ('h3-prob','고3-확률-01','compute2',['AD1']),
      ('h3-prob','고3-확률-01','compute2',['AD2']),
      ('h3-prob','고3-확률-01','compute2',['AD3']),
      ('h3-prob','고3-확률-01','compute2',['AD4']),
      ('h3-prob','고3-확률-02','compute',['AE1']),
      ('h3-prob','고3-확률-02','compute',['AE2']),
      ('h3-prob','고3-확률-02','compute',['AE3']),
      ('h3-prob','고3-확률-02','compute',['AE4']),
      ('h3-prob','고3-확률-02','compute2',['AF2']),
      ('h3-prob','고3-확률-02','compute2',['AF3']),
      ('h3-prob','고3-확률-02','compute2',['AF5']),
      ('h3-prob','고3-확률-03','compute',['AG1']),
      ('h3-prob','고3-확률-03','compute',['AG2']),
      ('h3-prob','고3-확률-03','compute',['AG3']),
      ('h3-prob','고3-확률-03','compute',['AG4']),
      ('h3-prob','고3-확률-03','compute',['AG5']),
      ('h3-prob','고3-확률-03','compute2',['AH1']),
      ('h3-prob','고3-확률-03','compute2',['AH3']),
      ('h3-prob','고3-확률-04','compute',['AI1']),
      ('h3-prob','고3-확률-04','compute',['AI2']),
      ('h3-prob','고3-확률-04','compute',['AI3']),
      ('h3-prob','고3-확률-04','compute',['AI4']),
      ('h3-prob','고3-확률-04','compute2',['AJ1']),
      ('h3-prob','고3-확률-04','compute2',['AJ2']),
      ('h3-prob','고3-확률-04','compute2',['AJ3']),
      ('h3-prob','고3-확률-05','compute',['AK1']),
      ('h3-prob','고3-확률-05','compute',['AK2']),
      ('h3-prob','고3-확률-05','compute',['AK3']),
      ('h3-prob','고3-확률-05','compute',['AK4']),
      ('h3-prob','고3-확률-05','compute2',['AL1']),
      ('h3-prob','고3-확률-05','compute2',['AL2']),
      ('h3-prob','고3-확률-05','compute2',['AL3']),
      ('h3-prob','고3-확률-05','compute2',['AL4']),
      ('h3-stat','고3-통계-01','compute',['AM1']),
      ('h3-stat','고3-통계-01','compute',['AM2']),
      ('h3-stat','고3-통계-01','compute',['AM3']),
      ('h3-stat','고3-통계-01','compute',['AM4']),
      ('h3-stat','고3-통계-01','compute',['AM5']),
      ('h3-stat','고3-통계-01','compute2',['AN1']),
      ('h3-stat','고3-통계-01','compute2',['AN2']),
      ('h3-stat','고3-통계-01','compute2',['AN3']),
      ('h3-stat','고3-통계-01','compute2',['AN4']),
      ('h3-stat','고3-통계-01','compute2',['AN5']),
      ('h3-stat','고3-통계-02','compute',['AO1']),
      ('h3-stat','고3-통계-02','compute',['AO2']),
      ('h3-stat','고3-통계-02','compute',['AO3']),
      ('h3-stat','고3-통계-02','compute',['AO4']),
      ('h3-stat','고3-통계-02','compute',['AO5']),
      ('h3-stat','고3-통계-02','compute2',['AP1']),
      ('h3-stat','고3-통계-02','compute2',['AP2']),
      ('h3-stat','고3-통계-02','compute2',['AP3']),
      ('h3-stat','고3-통계-02','compute2',['AP4']),
      ('h3-stat','고3-통계-02','compute2',['AP5']),
      ('h3-stat','고3-통계-03','compute',['AQ1']),
      ('h3-stat','고3-통계-03','compute',['AQ2']),
      ('h3-stat','고3-통계-03','compute',['AQ3']),
      ('h3-stat','고3-통계-03','compute',['AQ4']),
      ('h3-stat','고3-통계-03','compute',['AQ5']),
      ('h3-stat','고3-통계-03','compute2',['AR1']),
      ('h3-stat','고3-통계-03','compute2',['AR2']),
      ('h3-stat','고3-통계-03','compute2',['AR3']),
      ('h3-stat','고3-통계-03','compute2',['AR4']),
      ('h3-stat','고3-통계-03','compute2',['AR5']),
      ('h3-stat','고3-통계-04','compute',['AS1']),
      ('h3-stat','고3-통계-04','compute',['AS2']),
      ('h3-stat','고3-통계-04','compute',['AS3']),
      ('h3-stat','고3-통계-04','compute',['AS4']),
      ('h3-stat','고3-통계-04','compute',['AS5']),
      ('h3-stat','고3-통계-04','compute2',['AT1']),
      ('h3-stat','고3-통계-04','compute2',['AT2']),
      ('h3-stat','고3-통계-04','compute2',['AT3']),
      ('h3-stat','고3-통계-04','compute2',['AT4']),
      ('h3-stat','고3-통계-04','compute2',['AT5']),
      ('h3-stat','고3-통계-05','compute',['AU1']),
      ('h3-stat','고3-통계-05','compute',['AU2']),
      ('h3-stat','고3-통계-05','compute',['AU3']),
      ('h3-stat','고3-통계-05','compute',['AU4']),
      ('h3-stat','고3-통계-05','compute',['AU5']),
      ('h3-stat','고3-통계-05','compute2',['AV1']),
      ('h3-stat','고3-통계-05','compute2',['AV2']),
      ('h3-stat','고3-통계-05','compute2',['AV3']),
      ('h3-stat','고3-통계-05','compute2',['AV4']),
      ('h3-stat','고3-통계-05','compute2',['AV5']),
      ('h3-conic','고3-이차곡선-01','compute',['AX1']),
      ('h3-conic','고3-이차곡선-01','compute',['AX2']),
      ('h3-conic','고3-이차곡선-01','compute',['AX3']),
      ('h3-conic','고3-이차곡선-01','compute',['AX4']),
      ('h3-conic','고3-이차곡선-01','compute',['AX5']),
      ('h3-conic','고3-이차곡선-01','compute2',['AY1']),
      ('h3-conic','고3-이차곡선-01','compute2',['AY2']),
      ('h3-conic','고3-이차곡선-01','compute2',['AY3']),
      ('h3-conic','고3-이차곡선-01','compute2',['AY4']),
      ('h3-conic','고3-이차곡선-01','compute2',['AY5']),
      ('h3-conic','고3-이차곡선-02','compute',['AZ1']),
      ('h3-conic','고3-이차곡선-02','compute',['AZ2']),
      ('h3-conic','고3-이차곡선-02','compute',['AZ3']),
      ('h3-conic','고3-이차곡선-02','compute',['AZ4']),
      ('h3-conic','고3-이차곡선-02','compute',['AZ5']),
      ('h3-conic','고3-이차곡선-02','compute2',['BA1']),
      ('h3-conic','고3-이차곡선-02','compute2',['BA2']),
      ('h3-conic','고3-이차곡선-02','compute2',['BA3']),
      ('h3-conic','고3-이차곡선-02','compute2',['BA4']),
      ('h3-conic','고3-이차곡선-02','compute2',['BA5']),
      ('h3-conic','고3-이차곡선-03','compute',['BB1']),
      ('h3-conic','고3-이차곡선-03','compute',['BB2']),
      ('h3-conic','고3-이차곡선-03','compute',['BB3']),
      ('h3-conic','고3-이차곡선-03','compute',['BB4']),
      ('h3-conic','고3-이차곡선-03','compute',['BB5']),
      ('h3-conic','고3-이차곡선-03','compute2',['BC1']),
      ('h3-conic','고3-이차곡선-03','compute2',['BC2']),
      ('h3-conic','고3-이차곡선-03','compute2',['BC3']),
      ('h3-conic','고3-이차곡선-03','compute2',['BC4']),
      ('h3-conic','고3-이차곡선-03','compute2',['BC5']),
      ('h3-conic','고3-이차곡선-04','compute',['BD1']),
      ('h3-conic','고3-이차곡선-04','compute',['BD2']),
      ('h3-conic','고3-이차곡선-04','compute',['BD3']),
      ('h3-conic','고3-이차곡선-04','compute',['BD4']),
      ('h3-conic','고3-이차곡선-04','compute',['BD5']),
      ('h3-conic','고3-이차곡선-04','compute2',['BE1']),
      ('h3-conic','고3-이차곡선-04','compute2',['BE2']),
      ('h3-conic','고3-이차곡선-04','compute2',['BE3']),
      ('h3-conic','고3-이차곡선-04','compute2',['BE4']),
      ('h3-conic','고3-이차곡선-04','compute2',['BE5']),
      ('h3-vec','고3-벡터-01','compute',['BF1']),
      ('h3-vec','고3-벡터-01','compute',['BF2']),
      ('h3-vec','고3-벡터-01','compute',['BF3']),
      ('h3-vec','고3-벡터-01','compute',['BF4']),
      ('h3-vec','고3-벡터-01','compute',['BF5']),
      ('h3-vec','고3-벡터-01','compute2',['BG1']),
      ('h3-vec','고3-벡터-01','compute2',['BG2']),
      ('h3-vec','고3-벡터-01','compute2',['BG3']),
      ('h3-vec','고3-벡터-01','compute2',['BG4']),
      ('h3-vec','고3-벡터-01','compute2',['BG5']),
      ('h3-vec','고3-벡터-02','compute',['BH1']),
      ('h3-vec','고3-벡터-02','compute',['BH2']),
      ('h3-vec','고3-벡터-02','compute',['BH3']),
      ('h3-vec','고3-벡터-02','compute',['BH4']),
      ('h3-vec','고3-벡터-02','compute',['BH5']),
      ('h3-vec','고3-벡터-02','compute2',['BI1']),
      ('h3-vec','고3-벡터-02','compute2',['BI2']),
      ('h3-vec','고3-벡터-02','compute2',['BI3']),
      ('h3-vec','고3-벡터-02','compute2',['BI4']),
      ('h3-vec','고3-벡터-02','compute2',['BI5']),
      ('h3-vec','고3-벡터-03','compute',['BJ1']),
      ('h3-vec','고3-벡터-03','compute',['BJ2']),
      ('h3-vec','고3-벡터-03','compute',['BJ3']),
      ('h3-vec','고3-벡터-03','compute',['BJ4']),
      ('h3-vec','고3-벡터-03','compute',['BJ5']),
      ('h3-vec','고3-벡터-03','compute2',['BK1']),
      ('h3-vec','고3-벡터-03','compute2',['BK2']),
      ('h3-vec','고3-벡터-03','compute2',['BK3']),
      ('h3-vec','고3-벡터-03','compute2',['BK4']),
      ('h3-vec','고3-벡터-03','compute2',['BK5']),
      ('h3-vec','고3-벡터-04','compute',['BL1']),
      ('h3-vec','고3-벡터-04','compute',['BL2']),
      ('h3-vec','고3-벡터-04','compute',['BL3']),
      ('h3-vec','고3-벡터-04','compute',['BL4']),
      ('h3-vec','고3-벡터-04','compute',['BL5']),
      ('h3-vec','고3-벡터-04','compute2',['BM1']),
      ('h3-vec','고3-벡터-04','compute2',['BM2']),
      ('h3-vec','고3-벡터-04','compute2',['BM3']),
      ('h3-vec','고3-벡터-04','compute2',['BM4']),
      ('h3-vec','고3-벡터-04','compute2',['BM5']),
      ('h3-space','고3-공간-01','compute',['BN1']),
      ('h3-space','고3-공간-01','compute',['BN2']),
      ('h3-space','고3-공간-01','compute',['BN3']),
      ('h3-space','고3-공간-01','compute',['BN4']),
      ('h3-space','고3-공간-01','compute',['BN5']),
      ('h3-space','고3-공간-01','compute2',['BO1']),
      ('h3-space','고3-공간-01','compute2',['BO2']),
      ('h3-space','고3-공간-01','compute2',['BO3']),
      ('h3-space','고3-공간-01','compute2',['BO4']),
      ('h3-space','고3-공간-01','compute2',['BO5']),
      ('h3-space','고3-공간-02','compute',['BP1']),
      ('h3-space','고3-공간-02','compute',['BP2']),
      ('h3-space','고3-공간-02','compute',['BP3']),
      ('h3-space','고3-공간-02','compute',['BP4']),
      ('h3-space','고3-공간-02','compute',['BP5']),
      ('h3-space','고3-공간-02','compute2',['BQ1']),
      ('h3-space','고3-공간-02','compute2',['BQ2']),
      ('h3-space','고3-공간-02','compute2',['BQ3']),
      ('h3-space','고3-공간-02','compute2',['BQ4']),
      ('h3-space','고3-공간-02','compute2',['BQ5']),
      ('h3-space','고3-공간-03','compute',['BR1']),
      ('h3-space','고3-공간-03','compute',['BR2']),
      ('h3-space','고3-공간-03','compute',['BR3']),
      ('h3-space','고3-공간-03','compute',['BR4']),
      ('h3-space','고3-공간-03','compute',['BR5']),
      ('h3-space','고3-공간-03','compute2',['BS1']),
      ('h3-space','고3-공간-03','compute2',['BS2']),
      ('h3-space','고3-공간-03','compute2',['BS3']),
      ('h3-space','고3-공간-03','compute2',['BS4']),
      ('h3-space','고3-공간-03','compute2',['BS5']),
      ('h3-space','고3-공간-04','compute',['BT1']),
      ('h3-space','고3-공간-04','compute',['BT2']),
      ('h3-space','고3-공간-04','compute',['BT3']),
      ('h3-space','고3-공간-04','compute',['BT4']),
      ('h3-space','고3-공간-04','compute',['BT5']),
      ('h3-space','고3-공간-04','compute2',['BU1']),
      ('h3-space','고3-공간-04','compute2',['BU2']),
      ('h3-space','고3-공간-04','compute2',['BU3']),
      ('h3-space','고3-공간-04','compute2',['BU4']),
      ('h3-space','고3-공간-04','compute2',['BU5']),
      ('h3-space','고3-공간-05','compute',['CL1']),
      ('h3-space','고3-공간-05','compute',['CL2']),
      ('h3-space','고3-공간-05','compute',['CL3']),
      ('h3-space','고3-공간-05','compute',['CL4']),
      ('h3-space','고3-공간-05','compute',['CL5']),
      ('h3-space','고3-공간-05','compute2',['CL5']),
      ('h3-space','고3-공간-05','compute2',['CM1']),
      ('h3-space','고3-공간-05','compute2',['CM2']),
      ('h3-space','고3-공간-05','compute2',['CM3']),
      ('h3-space','고3-공간-05','compute2',['CM4']),
      ('h3-space','고3-공간-05','compute2',['CM5']),
    ];
    for (final (unit,tree,stage,types) in cases) {
      final id = '$tree/$stage';
      await store.saveRun(id, passed: true, correct: 10, averageSeconds: 1, grade: ElemGrade.a);
      await tester.pumpWidget(elemTestApp(ElemCourseScreen(
        key: ValueKey(id), grade: unit.startsWith('h3-') ? 12 : unit.startsWith('h2-') ? 11 : 10, store: store, enableSound: false,
        initialUnitId: unit, initialTreeId: tree,
      )));
      await tester.pumpAndSettle();
      final row = find.byKey(ValueKey('elem-stage-$id'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      for (final type in types) {
        expect(find.byKey(ValueKey('elem-basic-review-$id-$type')), findsOneWidget, reason:id);
      }
      if (id == '고3-경우-03/compute') {
        for (final z in ['CD1','CD2','CD3','CD4','CD5']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-경우-03/compute2') {
        for (final z in ['CE1','CE2','CE3','CE4','CE5']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-경우-04/compute') {
        for (final z in ['CF1','CF2','CF3','CF4','CF5']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-경우-04/compute2') {
        for (final z in ['CG1','CG2','CG3','CG4','CG5']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-경우-05/compute2') {
        for (final z in ['CI1','CI2','CI3','CI4','CI5']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고1-원-01/compute2' || id == '고1-원-02/compute' || id == '고1-원-02/compute2' || id == '고1-원-03/compute' || id == '고1-원-03/compute2' || id == '고1-원-04/compute' || id == '고1-원-04/compute2' || id == '고1-원-05/compute2') {
        for (final z in id == '고1-원-01/compute2' ? ['CJ2','CP1','CP2','CP3'] : id == '고1-원-02/compute' ? ['H4','CP4','CP5','CQ1'] : id == '고1-원-02/compute2' ? ['CQ2','CQ3','CQ4','CQ5'] : id == '고1-원-03/compute' ? ['CR1','CR2','CR3','CR4'] : id == '고1-원-03/compute2' ? ['CR5','CS1','CS2','CS3'] : id == '고1-원-04/compute' ? ['CT2','CT1','CV1','CV2'] : id == '고1-원-04/compute2' ? ['CU2','CU1','CV3','CV4'] : ['CT3','CT4']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-공간-05/compute2' || id == '고1-원-01/compute') {
        for (final z in id.startsWith('고3') ? ['CL5','CM1','CM2','CM3','CM4','CM5'] : ['CN1','CN2','CN3','CN4']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-공간-05/compute') {
        for (final z in ['CL1','CL2','CL3','CL4','CL5']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-경우-05/compute') {
        for (final z in ['CH1','CH2','CH3','CH4','CH5']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-경우-02/compute' || id == '고3-경우-02/compute2') {
        for (final z in id.endsWith('/compute') ? ['CB1','CB2','CB3','CB4','CB5'] : ['CC1','CC2','CC3','CC4','CC5']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-경우-01/compute2') {
        for (final z in ['CA1','CA2','CA3','CA4','CA5']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-경우-01/compute') {
        for (final z in ['BZ1','BZ2','BZ3','BZ4','BZ5']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-적분법-02/compute') {
        for (final z in ['Z2','Z3']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (id == '고3-적분법-02/compute2') {
        for (final z in ['AA2','AA3','AA3_2']) {
          expect(find.byKey(ValueKey('elem-basic-review-$id-$z')), findsOneWidget);
        }
        expect(find.byKey(ValueKey('elem-basic-practice-$id')), findsOneWidget);
      }
      if (unit.startsWith('h2-') || unit.startsWith('h3-') || id == '고1-원-01/compute') {
        final routeType = (id == '고2-적분-04/compute2' || id == '고3-수열극한-04/compute2' || id == '고3-미분법-05/compute2') ? types.first : types.single;
        final reviewButton = find.byKey(ValueKey('elem-basic-review-$id-$routeType'));
        await tester.ensureVisible(reviewButton);
        await tester.pumpAndSettle();
        await tester.tap(reviewButton);
        await tester.pumpAndSettle();
        await _finishMappedReview(tester,id,routeType);
      } else {
        await tester.tap(find.byKey(ValueKey('elem-basic-practice-$id')));
      }
      await tester.pumpAndSettle();
      final practice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
      expect(practice.tree.stages[practice.stageIndex].id, id);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('CP/CQ/CR/CS/CT/CU/CV twenty-eight reviews finish into the original practice stages', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    for (final (tree,stage,code) in [
      ('고1-원-01','compute2','CP1'),
      ('고1-원-01','compute2','CP2'),
      ('고1-원-01','compute2','CP3'),
      ('고1-원-02','compute','CP4'),
      ('고1-원-02','compute','CP5'),
      ('고1-원-02','compute','CQ1'),
      ('고1-원-02','compute2','CQ2'),
      ('고1-원-02','compute2','CQ3'),
      ('고1-원-02','compute2','CQ4'),
      ('고1-원-02','compute2','CQ5'),
      ('고1-원-03','compute','CR1'),
      ('고1-원-03','compute','CR2'),
      ('고1-원-03','compute','CR3'),
      ('고1-원-03','compute','CR4'),
      ('고1-원-03','compute2','CR5'),
      ('고1-원-03','compute2','CS1'),
      ('고1-원-03','compute2','CS2'),
      ('고1-원-03','compute2','CS3'),
      ('고1-원-04','compute','CT2'),
      ('고1-원-04','compute','CT1'),
      ('고1-원-04','compute2','CU2'),
      ('고1-원-04','compute2','CU1'),
      ('고1-원-05','compute2','CT3'),
      ('고1-원-05','compute2','CT4'),
      ('고1-원-04','compute','CV1'),
      ('고1-원-04','compute','CV2'),
      ('고1-원-04','compute2','CV3'),
      ('고1-원-04','compute2','CV4'),
    ]) {
      final id = '$tree/$stage';
      await store.saveRun(id, passed: true, correct: 10, averageSeconds: 1, grade: ElemGrade.a);
      await tester.pumpWidget(elemTestApp(ElemCourseScreen(
        key: ValueKey(id), grade: 10, store: store, enableSound: false,
        initialUnitId: 'h1-circle', initialTreeId: tree,
      )));
      await tester.pumpAndSettle();
      final row = find.byKey(ValueKey('elem-stage-$id'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      final button = find.byKey(ValueKey('elem-basic-review-$id-$code'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      await _finishMappedReview(tester,id,code);
      await tester.pumpAndSettle();
      final practice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
      expect(practice.tree.stages[practice.stageIndex].id, id);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  test('23 December 28 approved reviews preserve stage mapping and template', () {
    expect(h1ReviewsForStage('고1-함수-15/compute').map((r)=>r.code), ['J3','J3_2']);
    expect(h1ReviewsForStage('고1-함수-02/compute2').map((r)=>r.code), ['DA5']);
    expect(h1ReviewsForStage('고1-함수-10/compute').map((r)=>r.code), ['J2','J2_2']);
    expect(h1ReviewsForStage('고1-방정식-04/compute3').map((r)=>r.code), ['E2','E2_2']);
    expect(h1ReviewsForStage('고1-절댓값-02/compute2').map((r)=>r.code), ['BV3_2']);
    expect(h1ReviewsForStage('고1-함수-03/compute2').map((r)=>r.code), ['DD2']);
    expect(h1ReviewsForStage('고1-함수-15/compute2').map((r)=>r.code), ['DD4']);
    expect(h1ReviewsForStage('고2-삼각-06/compute2').map((r)=>r.code), ['Q5','Q5_2']);
    expect(h1ReviewsForStage('고2-수열-01/compute2').map((r)=>r.code), ['CY1']);
    expect(h1ReviewsForStage('고2-수열-02/compute2').map((r)=>r.code), ['CY2']);
    expect(h1ReviewsForStage('고2-수열-05/compute').map((r)=>r.code), ['M5','M5_2']);
    expect(h1ReviewsForStage('고1-다항식-02/compute2').map((r)=>r.code), ['DC1']);
    expect(h1ReviewsForStage('고1-다항식-04/compute').map((r)=>r.code), ['DC2']);
    expect(h1ReviewsForStage('고1-다항식-04/compute4').map((r)=>r.code), ['DC3']);
    expect(h1ReviewsForStage('고1-다항식-04/compute3').map((r)=>r.code), ['DC4']);
    expect(h1ReviewsForStage('고1-다항식-04/compute8').map((r)=>r.code), ['DC5']);
    expect(h1ReviewsForStage('고2-극한-02/compute2').map((r)=>r.code), ['N2B','N2B_2']);
    expect(h1ReviewsForStage('고2-극한-04/compute').map((r)=>r.code), ['N4','N4_2']);
    expect(h1ReviewsForStage('고2-적분-04/compute2').map((r)=>r.code), ['T4','T4_2']);
    expect(h1ReviewsForStage('고3-수열극한-04/compute2').map((r)=>r.code), ['U4','U4_2']);
    expect(h1ReviewsForStage('고3-미분법-05/compute2').map((r)=>r.code), ['W5','W5_2','W5_3']);
    final rereview = File('docs/elementary_concepts/h1-approved-remaining.types.txt').readAsLinesSync().where((line)=>line.startsWith('# @approved-review ')).map((line)=>jsonDecode(line.substring('# @approved-review '.length)) as Map<String,dynamic>).toList();
    expect(rereview.singleWhere((r)=>r['code']=='J3_2')['steps'][2]['text'], "무리함수는 근호 안의 부호로 정의역이 정해지고, 근호 안 식의 증가와 감소로 값의 방향이 정해져. 주어진 닫힌 구간에서 함수가 계속 증가하거나 계속 감소하면 양 끝값이 값의 범위의 양 끝이 되고, 끝점이 구간에 들어가면 그 함숫값도 범위에 들어가.");
    expect(rereview.singleWhere((r)=>r['code']=='DC3')['steps'][2]['text'], "x − c로 나눈 나머지는 P(c)이고, 나누어떨어지면 그 값이 0이야. 서로 다른 두 지점에서 조건을 세우면 a, b에 대한 식이 두 개 생겨. 이 문제처럼 두 식이 서로 다른 정보를 주면(한 식이 다른 식의 배수가 아니면) a, b가 하나로 정해져. 같은 지점의 조건만 두 번 나오면 식이 하나뿐이라 정할 수 없어.");
    for (final code in ['J3_2','DA5','J2_2','E2_2','BV3_2','DD2','DD4','Q5_2','CY1','CY2','M5_2','DC1','DC2','DC3','DC4','DC5','N2B_2','N4_2','T4_2','U4_2','W5_2','W5_3','AA3_2']) {
      final r = h1ApprovedReviews[code]!;
      expect(r.screens, hasLength(6));
      expect(r.screens.first.check!.answerIndex, 0);
      final figure = r.screens.first.allFigures.single;
      if (figure is ElemPlaneFigure) {
        expect(figure.grid, isFalse);
        expect(figure.dots, isEmpty);
        expect(figure.labels, isEmpty);
      }
      if (code == 'U4_2') {
        final square = figure as ElemGeoFigure;
        expect(square.points.every((p) => p.$1 == p.$1.toLowerCase()), isTrue);
        expect(square.sideLabels, isEmpty);
        expect(square.ticks, isEmpty);
        expect(square.dots, isEmpty);
        expect(square.segments, hasLength(12));
        final calc = r.screens[1].allFigures.single as ElemTableFigure;
        expect(calc.header, ['도형','길이비','넓이비','첫 넓이','넓이 합']);
        expect(calc.rows, [['정사각형','{√{2}/2}','{1/2}','4','8']]);
      }
      if (code == 'N2B_2' || code == 'N4_2') {
        expect(r.screens[1].allFigures, isEmpty);
      } else {
        expect(r.screens[1].allFigures.single, isA<ElemTableFigure>());
      }
    }
  });

  testWidgets('23 December 28 approved reviews finish into the original practice stages', (tester) async {
    await setLandscape(tester);
    SharedPreferences.setMockInitialValues({});
    final store = await ElemProgressStore.open();
    for (final (grade,unit,tree,stage,code) in [
      (10,'h1-fn','고1-함수-15','compute','J3_2'),
      (10,'h1-fn','고1-함수-02','compute2','DA5'),
      (10,'h1-fn','고1-함수-10','compute','J2_2'),
      (10,'h1-equation','고1-방정식-04','compute3','E2_2'),
      (10,'h1-absfn','고1-절댓값-02','compute2','BV3_2'),
      (10,'h1-fn','고1-함수-03','compute2','DD2'),
      (10,'h1-fn','고1-함수-15','compute2','DD4'),
      (11,'h2-trig','고2-삼각-06','compute2','Q5_2'),
      (11,'h2-seq','고2-수열-01','compute2','CY1'),
      (11,'h2-seq','고2-수열-02','compute2','CY2'),
      (11,'h2-seq','고2-수열-05','compute','M5_2'),
      (10,'h1-polynomial','고1-다항식-02','compute2','DC1'),
      (10,'h1-polynomial','고1-다항식-04','compute','DC2'),
      (10,'h1-polynomial','고1-다항식-04','compute4','DC3'),
      (10,'h1-polynomial','고1-다항식-04','compute3','DC4'),
      (10,'h1-polynomial','고1-다항식-04','compute8','DC5'),
      (11,'h2-limit','고2-극한-02','compute2','N2B_2'),
      (11,'h2-limit','고2-극한-04','compute','N4_2'),
      (11,'h2-integ','고2-적분-04','compute2','T4_2'),
      (12,'h3-seqlim','고3-수열극한-04','compute2','U4_2'),
      (12,'h3-diff2','고3-미분법-05','compute2','W5_2'),
      (12,'h3-diff2','고3-미분법-05','compute2','W5_3'),
      (12,'h3-integ2','고3-적분법-02','compute2','AA3_2'),
    ]) {
      final id = '$tree/$stage';
      await store.saveRun(id, passed: true, correct: 10, averageSeconds: 1, grade: ElemGrade.a);
      await tester.pumpWidget(elemTestApp(ElemCourseScreen(
        key: ValueKey(id), grade: grade, store: store, enableSound: false,
        initialUnitId: unit, initialTreeId: tree,
      )));
      await tester.pumpAndSettle();
      final row = find.byKey(ValueKey('elem-stage-$id'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      final button = find.byKey(ValueKey('elem-basic-review-$id-$code'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      await _finishMappedReview(tester,id,code);
      await tester.pumpAndSettle();
      final practice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
      expect(practice.tree.stages[practice.stageIndex].id, id);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });
}
