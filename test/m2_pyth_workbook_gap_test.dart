import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

void main() {
  test('M2-PYTH-L3-NESTED-RIGHT-01 uses two right triangles in order', () {
    final ladder = ElemAdvancedRegistry.forUnit('m2-pyth')!;
    final step = ladder.steps.singleWhere((s) => s.level == ElemAdvancedLevel.deep);
    expect(ladder.treeId, '중2-피타고라스-01');
    expect(step.guideSource, contains('직각이 겹치는 두 삼각형'));
    final fields = RegExp(r'AB = (\d+) m, BC = (\d+) m, CD = (\d+) m');
    final prompts = <String>{};
    var retained = 0;
    for (var seed = 0; seed < 500; seed++) {
      final p = step.gen(Random(seed), 2).problem;
      final m = fields.firstMatch(p.prompt);
      if (m == null) {
        expect(p.prompt, contains('수선'));
        retained++;
        continue;
      }
      prompts.add(p.prompt);
      final ab = int.parse(m[1]!);
      final bc = int.parse(m[2]!);
      final cd = int.parse(m[3]!);
      final possibleAC = [
        for (var x = 1; x < bc; x++)
          if (ab * ab + x * x == bc * bc) x,
      ];
      expect(possibleAC, hasLength(1));
      final ad = possibleAC.single + cd;
      final expectedSquare = ab * ab + ad * ad;
      final possibleBD = [
        for (var x = max(ab, ad) + 1; x < ab + ad; x++)
          if (x * x == expectedSquare) x,
      ];
      expect(possibleBD, hasLength(1));
      expect(p.answer, possibleBD.single.toString(), reason: p.prompt);
      expect(p.choices, isNull);
      expect(p.figure, isA<ElemGeoFigure>());
      expect((p.figure as ElemGeoFigure).sideLabels, isEmpty);
      expect(p.explanation, contains('AD = AC + CD'));
    }
    expect(retained, inInclusiveRange(250, 399));
    expect(prompts, hasLength(20));
  });
}
