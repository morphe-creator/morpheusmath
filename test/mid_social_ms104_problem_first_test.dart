// 중사1-04: 앱을 새로 켜고 지도에서 문제 칸(두 번 풀이)을 바로 열어도 그림이 비지 않는다(그림 등록은 단원 흐름이 처음 읽힐 때).
// 이 파일은 다른 시험과 따로 돌아가야 의미가 있다(그림 등록 상태가 파일마다 새로 시작).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_math_screens.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_math_style.dart';

void main() {
  testWidgets('문제 칸을 먼저 열어도 ext 그림이 등록되어 있다', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    final unit = MidSocialCourses.soc1.units.firstWhere((u) => u.id == 'ms1-04');
    final style = midSocMathStyleFor('ms1-04')!;
    for (final n in style.nodes.where((n) => n.kind == MidSocMathKind.problem)) {
      await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: MidSocMathProblemScreen(unit: unit, node: n)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.image_not_supported_outlined), findsNothing, reason: n.label);
      await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: MidSocMathProblemScreen(unit: unit, node: n, initialPhase: 1)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.image_not_supported_outlined), findsNothing, reason: '${n.label} 직접 풀기');
    }
    tester.view.resetPhysicalSize();
  });
}
