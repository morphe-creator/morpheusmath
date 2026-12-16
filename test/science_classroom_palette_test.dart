import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_classroom.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/common.dart'
    show kBg, kInk;
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';

void main() {
  const rooms = <Widget>[
    ScienceTxtClassroom(grade: 1, fixedGrade: true),
    ScienceTxtClassroom(grade: 2, fixedGrade: true),
    Physics22Classroom.cellMetabolism(),
  ];

  for (final (i, room) in rooms.indexed) {
    testWidgets('science map $i keeps middle-school colors in dark apps', (
      tester,
    ) async {
      await tester.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: room));
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      final bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(scaffold.backgroundColor, kBg);
      expect(bar.backgroundColor, kBg);
      expect(bar.foregroundColor, kInk);
      expect(bar.titleTextStyle?.color, kInk);
      expect(bar.iconTheme?.color, kInk);
      expect(bar.surfaceTintColor, Colors.transparent);
      expect(bar.scrolledUnderElevation, 0);
      expect(
        (kBg.computeLuminance() + .05) / (kInk.computeLuminance() + .05),
        greaterThan(4.5),
      );
    });
  }
}
