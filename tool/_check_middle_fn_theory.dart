import 'package:morpheusmath/features/math_training/data/middle_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';

void main() {
  final all = [
    ...middleCoordinatePlaneLevelIds,
    ...middleLinearFunctionLevelIds,
    ...middleQuadraticFunctionLevelIds,
  ];
  var ok = 0;
  var dual = 0;
  var bad = 0;
  for (final id in all) {
    if (!MiddleFunctionTheoryPages.hasTheory(id)) {
      print('MISSING hasTheory: $id');
      bad++;
      continue;
    }
    final pages = MiddleFunctionTheoryPages.pagesFor(id);
    if (pages.isEmpty) {
      print('EMPTY pages: $id');
      bad++;
      continue;
    }
    var dualCount = 0;
    for (final p in pages) {
      if (DualPaneText.tryParse(p) != null) dualCount++;
    }
    if (dualCount != pages.length) {
      print('NOT FULLY DUAL $id: $dualCount/${pages.length}');
      bad++;
    } else {
      dual += pages.length;
      ok++;
      print('OK $id  pages=${pages.length}  ${MiddleFunctionTheoryPages.headerTitle(id)}');
    }
  }
  print('--- levels ok=$ok bad=$bad dualPages=$dual');
}
