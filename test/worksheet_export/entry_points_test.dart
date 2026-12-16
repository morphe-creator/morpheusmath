// 단원 지도 「학습지」 버튼: 앱이 onWorksheet 를 넣을 때만 보이고, 누르면 콜백이 불린다 (2026-12-04)
// + 버튼이 여는 단원이 학습지 레지스트리에 실제로 있다(어댑터 id · 단원 id 연결 확인).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_frame.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_unit_flow.dart';
import 'package:morpheusmath/features/science/high_sci_v2/mech_units/catalog.dart' as mech;
import 'package:morpheusmath/features/science/high_sci_v2/units/catalog.dart' as sci;
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart' show sciUnitId;
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart' as msci;
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_frame.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_unit_flow.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/catalog.dart' as hg;
import 'package:morpheusmath/features/social/high_v2/history_units/catalog.dart' as wh;
import 'package:morpheusmath/features/social/high_v2/units/catalog.dart' as soc;
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_export_launcher.dart';

Widget _app(Widget home, Widget Function(Widget) frame) => MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (c, child) => frame(child!),
      home: home,
    );

void main() {
  group('단원 지도 버튼', () {
    for (final (name, withCb) in [('있음', true), ('없음', false)]) {
      testWidgets('고등 사회 v2 · 콜백 $name', (tester) async {
        tester.view.physicalSize = const Size(1280, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var hit = 0;
        await tester.pumpWidget(_app(
          HighSocV2UnitFlowScreen(unit: soc.allUnits.first, onWorksheet: withCb ? () => hit++ : null),
          (c) => HighSocV2Frame(textScale: 1, child: c),
        ));
        await tester.pumpAndSettle();
        final f = find.byKey(const ValueKey('hsv2Worksheet'));
        expect(f, withCb ? findsOneWidget : findsNothing);
        if (withCb) {
          await tester.tap(f);
          expect(hit, 1);
        }
      });

      testWidgets('고등 선택과학 v2 · 콜백 $name', (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var hit = 0;
        await tester.pumpWidget(_app(
          HighSciV2UnitFlowScreen(unit: sci.allUnits.first, onWorksheet: withCb ? () => hit++ : null),
          (c) => HighSciV2Frame(child: c),
        ));
        await tester.pumpAndSettle();
        final f = find.byKey(const ValueKey('hsciWorksheet'));
        expect(f, withCb ? findsOneWidget : findsNothing);
        if (withCb) {
          await tester.tap(f);
          expect(hit, 1);
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  test('버튼이 넘기는 (어댑터, 단원) 이 레지스트리에 모두 있다', () {
    for (final u in [...soc.allUnits, ...hg.allUnits, ...wh.allUnits]) {
      expect(WorksheetExportHub.unitOf(WorksheetAdapterIds.highSocialFor(u.area.name), u.badge), isNotNull, reason: u.badge);
    }
    for (final u in [...sci.allUnits, ...mech.allUnits]) {
      expect(WorksheetExportHub.unitOf(WorksheetAdapterIds.highSciFor(u.area.name), u.badge), isNotNull, reason: u.badge);
    }
    for (var i = 0; i < msci.allUnits.length; i++) {
      expect(WorksheetExportHub.unitOf(WorksheetAdapterIds.midSciV2, sciUnitId(i)), isNotNull, reason: sciUnitId(i));
    }
    for (final c in ElemSocialCourses.all) {
      for (final u in c.units) {
        expect(WorksheetExportHub.unitOf(WorksheetAdapterIds.elemSocial, u.id), isNotNull, reason: u.id);
      }
    }
    for (final c in MidSocialCourses.all) {
      for (final u in c.units) {
        expect(WorksheetExportHub.unitOf(WorksheetAdapterIds.midSocialV2, u.code), isNotNull, reason: u.code);
      }
    }
  });

  test('학생은 PDF 만, 선생님은 PDF + Word', () {
    expect(worksheetFormatsFor(teacher: false).map((f) => f.ext), ['pdf']);
    expect(worksheetFormatsFor(teacher: true).map((f) => f.ext).toSet(), {'pdf', 'docx'});
  });
}
