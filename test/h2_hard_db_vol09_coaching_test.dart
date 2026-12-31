import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_limit_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_limit_hard_addon.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/hard_db_choice_sets.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_choice_order.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_coaching.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

void main() {
  final coaches = <int, ElemCoachingScript>{1: h2LimitCoach01, 2: h2LimitCoach02, 3: h2LimitCoach03, 4: h2LimitCoach04, 5: h2LimitCoach05, 6: h2LimitCoach06, 7: h2LimitCoach07, 8: h2LimitCoach08, 9: h2LimitCoach09, 10: h2LimitCoach10, 11: h2LimitCoach11, 12: h2LimitCoach12, 13: h2LimitCoach13, 14: h2LimitCoach14, 15: h2LimitCoach15};
  final guides = <int, List<ElemScreen>>{1: h2LimitGuide01, 2: h2LimitGuide02, 3: h2LimitGuide03, 4: h2LimitGuide04, 5: h2LimitGuide05, 6: h2LimitGuide06, 7: h2LimitGuide07, 8: h2LimitGuide08, 9: h2LimitGuide09, 10: h2LimitGuide10, 11: h2LimitGuide11, 12: h2LimitGuide12, 13: h2LimitGuide13, 14: h2LimitGuide14, 15: h2LimitGuide15};
  // [레벨, 슬롯, 유형 번호]
  const placement = <List<int>>[[4, 3, 1], [4, 4, 4], [4, 5, 5], [4, 6, 6], [4, 7, 8], [4, 8, 10], [5, 0, 2], [5, 1, 3], [5, 2, 7], [5, 3, 9], [5, 4, 11], [5, 5, 12], [5, 6, 13], [5, 7, 14], [5, 8, 15]];

  ElemAdvancedItem generate(Random r, List<int> e) =>
      e[0] == 4 ? h2LimitLv4(r, e[1]) : h2LimitLv5(r, e[1]);

  test('Vol 09 registration preserves original levels and attaches all 15 types', () {
    final ladder = ElemAdvancedRegistry.forUnit('h2-limit');
    expect(ladder, isNotNull);
    expect(identical(ladder, h2LimitLadder), isTrue);
    expect(ladder!.treeId, '고2-극한-01');
    expect(ladder.steps.length, 4);
    expect(ladder.steps.map((s) => s.level).toList(), [
      ElemAdvancedLevel.applied,
      ElemAdvancedLevel.deep,
      ElemAdvancedLevel.top,
      ElemAdvancedLevel.challenge,
    ]);
    expect(ladder.steps.map((s) => s.typeTitles.length).toList(), [3, 3, 9, 9]);
    expect(ladder.steps[2].typeTitles.take(3).toList(), [
      'ㄱ·ㄴ·ㄷ 연속함수의 표',
      '두 극한 조건과 삼차함수',
      '풀이 1 vs 풀이 2 미정계수의 결정',
    ]);

    final plans = [
      for (final step in ladder.steps)
        ElemAdvancedStudyCatalog.plans(ladder.unitId, step),
    ];
    for (var i = 0; i < 4; i++) {
      expect(plans[i], isNotNull, reason: 'level ${i + 2}');
      expect(plans[i]!.length, ladder.steps[i].typeTitles.length);
    }
    for (var level = 0; level < 3; level++) {
      for (var slot = 0; slot < 3; slot++) {
        expect(plans[level]![slot].slots, [slot]);
        expect(plans[level]![slot].coaching, isNull);
      }
    }
    for (final e in placement) {
      final n = e[2];
      final plan = plans[e[0] - 2]![e[1]];
      final id = "h2_lim_hd_${n.toString().padLeft(2, '0')}";
      expect(plan.slots, [e[1]]);
      expect(plan.coaching, same(coaches[n]));
      expect(plan.coaching!.typeId, id);
      expect(plan.guide, same(guides[n]));
      expect(plan.guide, isNotEmpty);
      expect(ladder.steps[e[0] - 2].typeTitles[e[1]], coaches[n]!.problemTitle);
    }
  });

  final expected = <int, Map<String, String>>{
    1: {
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − 2x³)/(x² + 2)} = 4\n(나) lim_{x→1} {f(x)/(x − 1)} = −28\n(다) lim_{x→3} {f(x)/(x − 3)} = 36\nf(2)의 값은?': '−16',
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 2)} = 3\n(나) lim_{x→1} {f(x)/(x − 1)} = −7\n(다) lim_{x→2} {f(x)/(x − 2)} = 8\nf(0)의 값은?': '12',
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − 2x³)/(x² + 2)} = −2\n(나) lim_{x→−1} {f(x)/(x + 1)} = 6\n(다) lim_{x→2} {f(x)/(x − 2)} = 12\nf(1)의 값은?': '−4',
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 2)} = 2\n(나) lim_{x→2} {f(x)/(x − 2)} = −20\n(다) lim_{x→4} {f(x)/(x − 4)} = 24\nf(0)의 값은?': '64',
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − 3x³)/(x² + 2)} = 1\n(나) lim_{x→−2} {f(x)/(x + 2)} = 24\n(다) lim_{x→1} {f(x)/(x − 1)} = 3\nf(0)의 값은?': '4',
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − 2x³)/(x² + 2)} = 3\n(나) lim_{x→1} {f(x)/(x − (1))} = −45\n(다) lim_{x→4} {f(x)/(x − (4))} = 63\nf(2)의 값은?': '−34',
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 2)} = −3\n(나) lim_{x→0} {f(x)/(x − (0))} = 2\n(다) lim_{x→2} {f(x)/(x − (2))} = 2\nf(1)의 값은?': '0',
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − 3x³)/(x² + 2)} = 2\n(나) lim_{x→−1} {f(x)/(x − (−1))} = 2\n(다) lim_{x→1} {f(x)/(x − (1))} = 10\nf(0)의 값은?': '−2',
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − 2x³)/(x² + 2)} = −4\n(나) lim_{x→1} {f(x)/(x − (1))} = −4\n(다) lim_{x→2} {f(x)/(x − (2))} = 6\nf(3)의 값은?': '16',
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 2)} = 5\n(나) lim_{x→−2} {f(x)/(x − (−2))} = −12\n(다) lim_{x→2} {f(x)/(x − (2))} = 28\nf(0)의 값은?': '−20',
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − 4x³)/(x² + 2)} = −1\n(나) lim_{x→0} {f(x)/(x − (0))} = −33\n(다) lim_{x→3} {f(x)/(x − (3))} = 69\nf(1)의 값은?': '−30',
      '삼차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − 2x³)/(x² + 2)} = 1\n(나) lim_{x→2} {f(x)/(x − (2))} = −57\n(다) lim_{x→5} {f(x)/(x − (5))} = 75\nf(3)의 값은?': '−42',
    },
    2: {
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 1\n(나) f(0) = −8\nlim_{x→2} {f(x)/(x² + x − 6)}의 값은?': '{4/5}',
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 2\n(나) f(0) = −8\nlim_{x→1} {f(x)/(x² + x − 2)}의 값은?': '{8/3}',
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 3\n(나) f(0) = −24\nlim_{x→2} {f(x)/(x² − 4)}의 값은?': '3',
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 1\n(나) f(0) = −4\nlim_{x→1} {f(x)/(x² + 2x − 3)}의 값은?': '1',
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 2\n(나) f(0) = −24\nlim_{x→3} {f(x)/(x² − 9)}의 값은?': '{4/3}',
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 1\n(나) f(0) = −4\nlim_{x→1} {f(x)/(x² + x − 2)}의 값은?': '{4/3}',
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 2\n(나) f(0) = −16\nlim_{x→2} {f(x)/(x² − x − 2)}의 값은?': '{8/3}',
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 3\n(나) f(0) = −36\nlim_{x→3} {f(x)/(x² − 2x − 3)}의 값은?': '3',
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 1\n(나) f(0) = −12\nlim_{x→3} {f(x)/(x² + x − 12)}의 값은?': '{4/7}',
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 2\n(나) f(0) = −32\nlim_{x→4} {f(x)/(x² − 2x − 8)}의 값은?': '{4/3}',
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 4\n(나) f(0) = −16\nlim_{x→1} {f(x)/(x² + 2x − 3)}의 값은?': '4',
      '다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} (√{4x² + f(x)} − 2x) = 3\n(나) f(0) = −24\nlim_{x→2} {f(x)/(x² + 2x − 8)}의 값은?': '2',
    },
    3: {
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 2\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 4\nf(3)가 될 수 있는 모든 값의 합은?': '56',
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 1\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 3\nf(3)가 될 수 있는 모든 값의 합은?': '48',
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 3\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 2\nf(3)가 될 수 있는 모든 값의 합은?': '64',
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 0\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 5\nf(3)가 될 수 있는 모든 값의 합은?': '40',
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 2\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 6\nf(3)가 될 수 있는 모든 값의 합은?': '56',
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 1\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 5\nf(2)가 될 수 있는 모든 값의 합은?': '10',
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 2\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 2\nf(4)가 될 수 있는 모든 값의 합은?': '144',
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 4\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 3\nf(2)가 될 수 있는 모든 값의 합은?': '16',
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 0\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 3\nf(4)가 될 수 있는 모든 값의 합은?': '108',
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 3\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 4\nf(2)가 될 수 있는 모든 값의 합은?': '14',
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 1\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 7\nf(3)가 될 수 있는 모든 값의 합은?': '48',
      '삼차 다항함수 f(x)의 최고차항의 계수는 1이고 다음이 성립한다.\n(가) lim_{x→∞} {(f(x) − x³)/(x² + 1)} = 2\n(나) lim_{x→1} {|f(x)|/|x − 1|} = 8\nf(2)가 될 수 있는 모든 값의 합은?': '12',
    },
    4: {
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 2\n(나) lim_{x→2−} {(x − [x])f(x)/(x − 2)} = 3\nf(3)의 값은?': '5',
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 1\n(나) lim_{x→3−} {(x − [x])f(x)/(x − 3)} = 4\nf(1)의 값은?': '−4',
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 3\n(나) lim_{x→2−} {(x − [x])f(x)/(x − 2)} = 5\nf(0)의 값은?': '2',
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 2\n(나) lim_{x→3−} {(x − [x])f(x)/(x − 3)} = 1\nf(4)의 값은?': '3',
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 1\n(나) lim_{x→2−} {(x − [x])f(x)/(x − 2)} = 5\nf(4)의 값은?': '14',
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 2\n(나) lim_{x→4−} {(x − [x])f(x)/(x − 4)} = 2\nf(1)의 값은?': '12',
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 3\n(나) lim_{x→2−} {(x − [x])f(x)/(x − 2)} = 4\nf(0)의 값은?': '4',
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 1\n(나) lim_{x→4−} {(x − [x])f(x)/(x − 4)} = 5\nf(2)의 값은?': '−6',
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 2\n(나) lim_{x→5−} {(x − [x])f(x)/(x − 5)} = 3\nf(1)의 값은?': '20',
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 4\n(나) lim_{x→3−} {(x − [x])f(x)/(x − 3)} = 2\nf(5)의 값은?': '20',
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 1\n(나) lim_{x→5−} {(x − [x])f(x)/(x − 5)} = 2\nf(3)의 값은?': '0',
      '실수 x에 대하여 [x]는 x보다 크지 않은 최대 정수이다. 이차 다항함수 f(x)에 대하여 다음이 성립한다.\n(가) lim_{x→∞} {f(x)/(x[x])} = 3\n(나) lim_{x→4−} {(x − [x])f(x)/(x − 4)} = 1\nf(2)의 값은?': '10',
    },
    5: {
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 4\n(나) lim_{x→0−} f(x) = 2\n(다) lim_{x→∞} {(f(x) − x²)/x} = 2\nf(−2)의 값은?': '2',
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 5\n(나) lim_{x→0−} f(x) = 1\n(다) lim_{x→∞} {(f(x) − x²)/x} = 3\nf(−1)의 값은?': '−1',
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 6\n(나) lim_{x→0−} f(x) = 2\n(다) lim_{x→∞} {(f(x) − x²)/x} = 1\nf(−3)의 값은?': '8',
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 3\n(나) lim_{x→0−} f(x) = 5\n(다) lim_{x→∞} {(f(x) − x²)/x} = 4\nf(2)의 값은?': '15',
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 7\n(나) lim_{x→0−} f(x) = 3\n(다) lim_{x→∞} {(f(x) − x²)/x} = 2\nf(−2)의 값은?': '3',
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 6\n(나) lim_{x→0−} f(x) = 2\n(다) lim_{x→∞} {(f(x) − x²)/x} = 3\nf(−1)의 값은?': '0',
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 8\n(나) lim_{x→0−} f(x) = 2\n(다) lim_{x→∞} {(f(x) − x²)/x} = 1\nf(3)의 값은?': '20',
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 5\n(나) lim_{x→0−} f(x) = 3\n(다) lim_{x→∞} {(f(x) − x²)/x} = 4\nf(−2)의 값은?': '−1',
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 9\n(나) lim_{x→0−} f(x) = 1\n(다) lim_{x→∞} {(f(x) − x²)/x} = 2\nf(−3)의 값은?': '4',
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 4\n(나) lim_{x→0−} f(x) = 0\n(다) lim_{x→∞} {(f(x) − x²)/x} = 5\nf(2)의 값은?': '18',
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 7\n(나) lim_{x→0−} f(x) = 1\n(다) lim_{x→∞} {(f(x) − x²)/x} = 3\nf(4)의 값은?': '35',
      'x ≠ 0인 실수 x에 대하여 함수 f(x) = x² + ax + b + c·(|x|/x)가 다음을 만족시킨다.\n(가) lim_{x→0+} f(x) = 6\n(나) lim_{x→0−} f(x) = 4\n(다) lim_{x→∞} {(f(x) − x²)/x} = 2\nf(−4)의 값은?': '12',
    },
    6: {
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 3x| ≤ (x − 1)²을 만족시킨다.\nlim_{x→1} {(f(x) − 3)/(x² − 1)}의 값은?': '{3/2}',
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 4x| ≤ (x − 2)²을 만족시킨다.\nlim_{x→2} {(f(x) − 8)/(x² − 4)}의 값은?': '1',
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 6x| ≤ (x − 1)²을 만족시킨다.\nlim_{x→1} {(f(x) − 6)/(x² − 1)}의 값은?': '3',
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 5x| ≤ (x − 1)²을 만족시킨다.\nlim_{x→1} {(f(x) − 5)/(x² − 1)}의 값은?': '{5/2}',
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 8x| ≤ (x − 2)²을 만족시킨다.\nlim_{x→2} {(f(x) − 16)/(x² − 4)}의 값은?': '2',
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 2x| ≤ (x − 1)²을 만족시킨다.\nlim_{x→1} {(f(x) − 2)/(x² − 1)}의 값은?': '1',
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 7x| ≤ (x − 1)²을 만족시킨다.\nlim_{x→1} {(f(x) − 7)/(x² − 1)}의 값은?': '{7/2}',
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 9x| ≤ (x − 1)²을 만족시킨다.\nlim_{x→1} {(f(x) − 9)/(x² − 1)}의 값은?': '{9/2}',
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 6x| ≤ (x − 2)²을 만족시킨다.\nlim_{x→2} {(f(x) − 12)/(x² − 4)}의 값은?': '{3/2}',
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 10x| ≤ (x − 2)²을 만족시킨다.\nlim_{x→2} {(f(x) − 20)/(x² − 4)}의 값은?': '{5/2}',
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 12x| ≤ (x − 3)²을 만족시킨다.\nlim_{x→3} {(f(x) − 36)/(x² − 9)}의 값은?': '2',
      '함수 f(x)가 모든 실수 x에 대하여 |f(x) − 4x| ≤ (x − 1)²을 만족시킨다.\nlim_{x→1} {(f(x) − 4)/(x² − 1)}의 값은?': '2',
    },
    7: {
      '좌표평면에서 원 x² + y² = 4 위의 두 점 A(−2, 0), B(2, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/8}',
      '좌표평면에서 원 x² + y² = 1 위의 두 점 A(−1, 0), B(1, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/4}',
      '좌표평면에서 원 x² + y² = 9 위의 두 점 A(−3, 0), B(3, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/12}',
      '좌표평면에서 원 x² + y² = 16 위의 두 점 A(−4, 0), B(4, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/16}',
      '좌표평면에서 원 x² + y² = 25 위의 두 점 A(−5, 0), B(5, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/20}',
      '좌표평면에서 원 x² + y² = 36 위의 두 점 A(−6, 0), B(6, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/24}',
      '좌표평면에서 원 x² + y² = 49 위의 두 점 A(−7, 0), B(7, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/28}',
      '좌표평면에서 원 x² + y² = 64 위의 두 점 A(−8, 0), B(8, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/32}',
      '좌표평면에서 원 x² + y² = 81 위의 두 점 A(−9, 0), B(9, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/36}',
      '좌표평면에서 원 x² + y² = 100 위의 두 점 A(−10, 0), B(10, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/40}',
      '좌표평면에서 원 x² + y² = 121 위의 두 점 A(−11, 0), B(11, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/44}',
      '좌표평면에서 원 x² + y² = 144 위의 두 점 A(−12, 0), B(12, 0)이 있다. 원 위의 점 P가 점 B에 한없이 가까워질 때, (|AP| − |AB|)/|PB|²의 극한값은?': '−{1/48}',
    },
    8: {
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 1)에 대하여 (|AP|² − 1)/|OP|²의 극한값은?': '−1',
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 2)에 대하여 (|AP|² − 4)/|OP|²의 극한값은?': '−3',
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 3)에 대하여 (|AP|² − 9)/|OP|²의 극한값은?': '−5',
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 4)에 대하여 (|AP|² − 16)/|OP|²의 극한값은?': '−7',
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 5)에 대하여 (|AP|² − 25)/|OP|²의 극한값은?': '−9',
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 6)에 대하여 (|AP|² − 36)/|OP|²의 극한값은?': '−11',
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 7)에 대하여 (|AP|² − 49)/|OP|²의 극한값은?': '−13',
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 8)에 대하여 (|AP|² − 64)/|OP|²의 극한값은?': '−15',
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 9)에 대하여 (|AP|² − 81)/|OP|²의 극한값은?': '−17',
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 10)에 대하여 (|AP|² − 100)/|OP|²의 극한값은?': '−19',
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 11)에 대하여 (|AP|² − 121)/|OP|²의 극한값은?': '−21',
      '좌표평면에서 포물선 y = x² 위의 점 P가 원점 O에 한없이 가까워진다. 점 A(0, 12)에 대하여 (|AP|² − 144)/|OP|²의 극한값은?': '−23',
    },
    9: {
      '함수 f(x)는 다음과 같다. 1 (x < 0), 4 (0 ≤ x < 3), 2 (x ≥ 3)이다. 최고차항의 계수가 1인 2차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(4)의 값은?': '4',
      '함수 f(x)는 다음과 같다. 2 (x < 1), 5 (1 ≤ x < 4), 1 (x ≥ 4)이다. 최고차항의 계수가 1인 2차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(2)의 값은?': '−2',
      '함수 f(x)는 다음과 같다. 0 (x < −1), 3 (−1 ≤ x < 2), 6 (x ≥ 2)이다. 최고차항의 계수가 1인 2차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(3)의 값은?': '4',
      '함수 f(x)는 다음과 같다. 1 (x < 0), 3 (0 ≤ x < 2), 0 (2 ≤ x < 5), 4 (x ≥ 5)이다. 최고차항의 계수가 1인 3차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(1)의 값은?': '4',
      '함수 f(x)는 다음과 같다. 4 (x < −2), 1 (−2 ≤ x < 1), 5 (x ≥ 1)이다. 최고차항의 계수가 1인 2차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(4)의 값은?': '18',
      '함수 f(x) = 1 (x < 0), 3 (0 ≤ x < 4), 5 (x ≥ 4)이다. 최고차항의 계수가 1인 2차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(2)의 값은?': '−4',
      '함수 f(x) = 2 (x < 1), 6 (1 ≤ x < 3), 1 (x ≥ 3)이다. 최고차항의 계수가 1인 2차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(5)의 값은?': '8',
      '함수 f(x) = 1 (x < −1), 4 (−1 ≤ x < 3), 2 (x ≥ 3)이다. 최고차항의 계수가 1인 2차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(2)의 값은?': '−3',
      '함수 f(x) = 3 (x < 0), 1 (0 ≤ x < 2), 4 (x ≥ 2)이다. 최고차항의 계수가 1인 2차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(5)의 값은?': '15',
      '함수 f(x) = 1 (x < −2), 5 (−2 ≤ x < 2), 3 (x ≥ 2)이다. 최고차항의 계수가 1인 2차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(4)의 값은?': '12',
      '함수 f(x) = 2 (x < 1), 4 (1 ≤ x < 5), 0 (x ≥ 5)이다. 최고차항의 계수가 1인 2차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(3)의 값은?': '−4',
      '함수 f(x) = 2 (x < −3), 0 (−3 ≤ x < 1), 4 (x ≥ 1)이다. 최고차항의 계수가 1인 2차 이하의 다항함수 g(x)에 대하여 g(x)f(x)가 모든 실수에서 연속이 되도록 하는 g(x) 가운데 차수가 가장 작은 것을 생각한다. 그때 g(3)의 값은?': '12',
    },
    10: {
      '함수 f(x) = |x − 2|/(x − 2) (x ≠ 2), f(2) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 4이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '2',
      '함수 f(x) = |x − 2|/(x − 2) (x ≠ 2), f(2) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 6이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '3',
      '함수 f(x) = |x − 3|/(x − 3) (x ≠ 3), f(3) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 6이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '4',
      '함수 f(x) = |x − 1|/(x − 1) (x ≠ 1), f(1) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 5이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '0',
      '함수 f(x) = |x − 4|/(x − 4) (x ≠ 4), f(4) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 8이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '6',
      '함수 f(x) = |x − 2|/(x − 2) (x ≠ 2), f(2) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 8이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '4',
      '함수 f(x) = |x − 3|/(x − 3) (x ≠ 3), f(3) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 9이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '6',
      '함수 f(x) = |x − 4|/(x − 4) (x ≠ 4), f(4) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 4이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '3',
      '함수 f(x) = |x − 5|/(x − 5) (x ≠ 5), f(5) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 10이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '8',
      '함수 f(x) = |x − 1|/(x − 1) (x ≠ 1), f(1) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 3이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '0',
      '함수 f(x) = |x − 6|/(x − 6) (x ≠ 6), f(6) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 12이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '10',
      '함수 f(x) = |x − 5|/(x − 5) (x ≠ 5), f(5) = 0이다. 일차함수 g(x) = ax + b에 대하여 g(0) = 5이고, g(x)f(x)가 모든 실수에서 연속일 때 a + b의 값은?': '4',
    },
    11: {
      '함수 g(x)는 x < 1일 때 1, x ≥ 1일 때 0이다. f(x) = x² − 4x + 1일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '4',
      '함수 g(x)는 x < 0일 때 1, x ≥ 0일 때 0이다. f(x) = x² − 6x + 5일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '6',
      '함수 g(x)는 x < 0일 때 1, x ≥ 0일 때 0이다. f(x) = x² + 2x − 3일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '−2',
      '함수 g(x)는 x < 0일 때 1, x ≥ 0일 때 0이다. f(x) = x² − x − 2일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '1',
      '함수 g(x)는 x < 0일 때 1, x ≥ 0일 때 0이다. f(x) = x² − 5x + 4일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '5',
      '함수 g(x)는 x < 0일 때 1, x ≥ 0일 때 0이다. f(x) = x² − 3x + 2일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '3',
      '함수 g(x)는 x < 0일 때 1, x ≥ 0일 때 0이다. f(x) = x² − 7x + 6일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '7',
      '함수 g(x)는 x < 0일 때 1, x ≥ 0일 때 0이다. f(x) = x² − 2x − 3일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '2',
      '함수 g(x)는 x < 0일 때 1, x ≥ 0일 때 0이다. f(x) = x² + 3x + 2일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '−3',
      '함수 g(x)는 x < 0일 때 1, x ≥ 0일 때 0이다. f(x) = x² − 8x + 7일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '8',
      '함수 g(x)는 x < 0일 때 1, x ≥ 0일 때 0이다. f(x) = x² − 6x + 8일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '6',
      '함수 g(x)는 x < 0일 때 1, x ≥ 0일 때 0이다. f(x) = x² + x − 6일 때, 합성함수 h(x) = g(f(x))가 불연속인 x의 값의 합은?': '−1',
    },
    12: {
      '함수 f(x)는 x < 1일 때 x + 1, x ≥ 1일 때 2x + a이고, x = 1에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(1) = 12일 때, a + b의 값은?': '4',
      '함수 f(x)는 x < 1일 때 x + 2, x ≥ 1일 때 2x + a이고, x = 1에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(1) = 10일 때, a + b의 값은?': '−4',
      '함수 f(x)는 x < 2일 때 x + 1, x ≥ 2일 때 1x + a이고, x = 2에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(2) = 8일 때, a + b의 값은?': '−6',
      '함수 f(x)는 x < 1일 때 x, x ≥ 1일 때 3x + a이고, x = 1에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(1) = 20일 때, a + b의 값은?': '15',
      '함수 f(x)는 x < 1일 때 x + 3, x ≥ 1일 때 2x + a이고, x = 1에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(1) = 18일 때, a + b의 값은?': '−4',
      '함수 f(x)는 x < 2일 때 x + 2, x ≥ 2일 때 1x + a이고, x = 2에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(2) = 15일 때, a + b의 값은?': '−7',
      '함수 f(x)는 x < 2일 때 x, x ≥ 2일 때 3x + a이고, x = 2에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(2) = 9일 때, a + b의 값은?': '−3',
      '함수 f(x)는 x < 1일 때 x + 4, x ≥ 1일 때 2x + a이고, x = 1에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(1) = 16일 때, a + b의 값은?': '−16',
      '함수 f(x)는 x < 3일 때 x + 1, x ≥ 3일 때 1x + a이고, x = 3에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(3) = 6일 때, a + b의 값은?': '−17',
      '함수 f(x)는 x < 1일 때 x + 2, x ≥ 1일 때 3x + a이고, x = 1에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(1) = 14일 때, a + b의 값은?': '−1',
      '함수 f(x)는 x < 2일 때 x + 3, x ≥ 2일 때 2x + a이고, x = 2에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(2) = 11일 때, a + b의 값은?': '−23',
      '함수 f(x)는 x < 1일 때 x, x ≥ 1일 때 4x + a이고, x = 1에서 불연속이다. g(x) = x² + b이고, 합성함수 h(x) = g(f(x))가 모든 실수에서 연속이며 h(1) = 7일 때, a + b의 값은?': '1',
    },
    13: {
      '함수 y = x³ − 3x² − 9x의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '−22',
      '함수 y = 2x³ − 3x² − 12x의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '−13',
      '함수 y = x³ − 6x² + 9x의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '4',
      '함수 y = x³ + 3x² − 9x의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '22',
      '함수 y = x³ − 3x²의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '−4',
      '함수 y = x³ + 9x² + 24x의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '−36',
      '함수 y = x³ + 6x²의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '32',
      '함수 y = x³ + 3x² − 24x의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '52',
      '함수 y = x³ − 3x² − 24x의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '−52',
      '함수 y = x³ − 9x² + 24x의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '36',
      '함수 y = x³ − 6x²의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '−32',
      '함수 y = 2x³ + 15x² + 24x의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)가 불연속인 t의 값의 합은?': '5',
    },
    14: {
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −3 ≤ a ≤ 4인 a의 합은?': '10',
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −5 ≤ a ≤ 3인 a의 합은?': '6',
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −2 ≤ a ≤ 6인 a의 합은?': '21',
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −4 ≤ a ≤ 5인 a의 합은?': '15',
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −6 ≤ a ≤ 2인 a의 합은?': '3',
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −1 ≤ a ≤ 5인 a의 합은?': '15',
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −7 ≤ a ≤ 4인 a의 합은?': '10',
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −2 ≤ a ≤ 7인 a의 합은?': '28',
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −8 ≤ a ≤ 3인 a의 합은?': '6',
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −4 ≤ a ≤ 6인 a의 합은?': '21',
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −5 ≤ a ≤ 5인 a의 합은?': '15',
      '함수 y = |x² − a|의 그래프와 직선 y = t의 교점의 개수를 h(t)라 하자. h(t)의 불연속점이 2개가 되도록 하는 정수 a 가운데 −3 ≤ a ≤ 8인 a의 합은?': '36',
    },
    15: {
      '방정식 x³ − 3x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '3',
      '방정식 2x³ − 6x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '7',
      '방정식 3x³ − 9x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '11',
      '방정식 4x³ − 12x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '15',
      '방정식 5x³ − 15x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '19',
      '방정식 6x³ − 18x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '23',
      '방정식 7x³ − 21x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '27',
      '방정식 8x³ − 24x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '31',
      '방정식 9x³ − 27x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '35',
      '방정식 10x³ − 30x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '39',
      '방정식 11x³ − 33x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '43',
      '방정식 12x³ − 36x + k = 0이 닫힌 구간 [−2, 2]에서 서로 다른 세 실근을 갖도록 하는 정수 k의 개수는?': '47',
    },
  };

  test('Vol 09: 15 types, 12 verified variants each, valid fixed choice sets', () {
    final rng = Random(20261230);
    final allPrompts = <String>{};
    final volumeRanks = List<int>.filled(5, 0);
    for (final e in placement) {
      final n = e[2];
      final seen = <String>{};
      final ranks = List<int>.filled(5, 0);
      for (var k = 0; k < 250; k++) {
        final p = generate(rng, e).problem;
        if (!seen.add(p.prompt)) continue;
        expect(expected[n]!.containsKey(p.prompt), isTrue, reason: p.prompt);
        expect(p.answer, expected[n]![p.prompt], reason: p.prompt);
        expect(p.explanation.trim(), isNotEmpty);
        expect(p.figure, isNull, reason: p.prompt);
        final sets = hardDbChoiceSets[p.prompt];
        expect(sets, isNotNull, reason: p.prompt);
        expect(sets!.length, inInclusiveRange(2, 3), reason: p.prompt);
        for (var j = 0; j < sets.length; j++) {
          final set = sets[j];
          final reason = '09-$n set ${j + 1}: ${p.prompt}';
          final ch = set.choices;
          expect(ch.length, 5, reason: reason);
          expect(ch.toSet().length, 5, reason: reason);
          expect(ch.where((c) => c == p.answer).length, 1, reason: reason);
          final values = ch.map(elemChoiceValue).toList();
          for (var c = 0; c < ch.length; c++) {
            expect(values[c], isNotNull, reason: reason);
            if (c > 0) {
              expect(values[c]! > values[c - 1]!, isTrue, reason: reason);
            }
          }
          expect(set.feedback.keys.toSet(), ch.where((c) => c != p.answer).toSet(),
              reason: reason);
          expect(set.feedback.length, 4, reason: reason);
          for (final feedback in set.feedback.values) {
            expect(feedback.trim(), isNotEmpty, reason: reason);
          }
          final shown = elemOrderChoices(p, choiceSeed: j);
          expect(shown.choices, ch, reason: reason);
          expect(shown.choiceFeedback, set.feedback, reason: reason);
          final rank = ch.indexOf(p.answer);
          ranks[rank]++;
          volumeRanks[rank]++;
        }
      }
      expect(seen.length, 12, reason: '09-$n');
      expect(seen, expected[n]!.keys.toSet());
      expect(allPrompts.intersection(seen), isEmpty);
      allPrompts.addAll(seen);
      for (final count in ranks) {
        expect(count, greaterThan(0), reason: ranks.toString());
      }
    }
    expect(allPrompts.length, 180);
    final total = volumeRanks.reduce((a, b) => a + b);
    for (final count in volumeRanks) {
      expect((count / total - 0.2).abs(), lessThanOrEqualTo(0.04),
          reason: volumeRanks.toString());
    }
  });

  test('Vol 09 coaching has interactive choices and varied correct positions', () {
    final ids = <String>{};
    final overall = <int>{};
    for (final entry in coaches.entries) {
      final s = entry.value;
      expect(ids.add(s.typeId), isTrue);
      expect(s.steps.length, greaterThanOrEqualTo(2), reason: s.typeId);
      expect(s.representativeProblem, expected[entry.key]!.keys.first);
      final positions = <int>{};
      for (final st in s.steps) {
        expect(st.options.length, greaterThanOrEqualTo(2), reason: s.typeId);
        expect(st.correctIndex, inInclusiveRange(0, st.options.length - 1));
        expect(st.horongPrompt.trim(), isNotEmpty);
        expect(st.keyTakeaway.trim(), isNotEmpty);
        positions.add(st.correctIndex);
        overall.add(st.correctIndex);
        for (final op in st.options) {
          expect(op.text.trim(), isNotEmpty);
          expect(op.feedback.trim(), isNotEmpty);
        }
      }
      expect(positions.length, greaterThan(1), reason: s.typeId);
    }
    expect(overall.length, greaterThan(1));
  });

  test('existing limit Lv 2 to Lv 4 slots remain separate from Vol 09', () {
    final rng = Random(7);
    final original = <String>{};
    for (var k = 0; k < 10; k++) {
      for (var slot = 0; slot < 3; slot++) {
        original.add(h2LimitLv2(rng, slot).problem.prompt);
        original.add(h2LimitLv3(rng, slot).problem.prompt);
        original.add(h2LimitLv4(rng, slot).problem.prompt);
      }
    }
    for (final e in placement) {
      for (var k = 0; k < 30; k++) {
        expect(original.contains(generate(rng, e).problem.prompt), isFalse);
      }
    }
  });
}
