import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/advanced/function/unit_23_1.dart';
import 'package:morpheusmath/features/math_training/advanced/function/unit_24_1.dart';
import 'package:morpheusmath/features/math_training/advanced/function/unit_24_2.dart';
import 'package:morpheusmath/features/math_training/advanced/function/unit_25_1.dart';
import 'package:morpheusmath/features/math_training/advanced/function/unit_25_2.dart';
import 'package:morpheusmath/features/math_training/advanced/function/unit_27_1.dart';
import 'package:morpheusmath/features/math_training/advanced/function/unit_28_1.dart';
import 'package:morpheusmath/features/math_training/advanced/function/unit_29_1.dart';
import 'package:morpheusmath/features/math_training/advanced/function/unit_53.dart';

/// H-FN 심화 칸 전체 목록. 심화학습소로 옮길 때 이 파일과 폴더만 옮긴다.
abstract final class AdvancedFunctionUnits {
  static final List<AdvUnit> all = [buildUnit231(), buildUnit241(), buildUnit242(), buildUnit251(), buildUnit252(), buildUnit271(), buildUnit281(), buildUnit291(), buildUnit53()];

  static AdvUnit? byLevel(String levelId) {
    for (final u in all) {
      if (u.levelId == levelId) return u;
    }
    return null;
  }

  static bool has(String levelId) => byLevel(levelId) != null;

  static List<String> get levelIds => [for (final u in all) u.levelId];
}