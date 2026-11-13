import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/function_graph_layout.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

/// 중등 이차함수 Lv1~17 그래프 배치 전수 + 핵심 단언
void main() {
  final gen = FunctionProblemGenerator();

  test('이차함수 레벨별 그래프 배치 리포트·정책', () {
    final report = <String>[];
    for (var i = 0; i < middleQuadraticFunctionLevelIds.length; i++) {
      final id = middleQuadraticFunctionLevelIds[i];
      final lv = i + 1;
      final ps = gen.generate(id, 10);
      expect(ps, isNotEmpty, reason: id);
      final places = <String>{};
      final kinds = <String>{};
      var withPara = 0;
      var mc = 0;
      for (final p in ps) {
        final left = functionGraphPrefersLeft(p);
        final right = functionGraphShowsOnRightTab(p);
        // 동시에 양쪽 금지
        expect(left && right, isFalse, reason: '$id dual place');
        final place = left
            ? '문제아래'
            : right
                ? '오른탭'
                : '그래프없음';
        places.add(place);
        kinds.add(p.functionExtras?.kind.name ?? 'null');
        if (p.functionExtras?.parabolas.isNotEmpty == true) {
          withPara++;
          // 포물선 데이터가 있으면 반드시 한쪽에 표시
          expect(left || right, isTrue,
              reason: '$id has parabolas but no place\n${p.question}');
          // 현재 이차 생성기는 전부 MC → 오른탭
          if (multipleChoiceOptionCount(p) != null) {
            expect(right, isTrue, reason: '$id MC+parabola → right');
            expect(left, isFalse);
          }
        }
        if (multipleChoiceOptionCount(p) != null) mc++;
      }
      report.add(
        'Lv${lv.toString().padLeft(2)} $id | places=${places.join(",")} '
        '| kinds=${kinds.join(",")} | para=$withPara/10 | mc=$mc/10',
      );
    }
    // ignore: avoid_print
    print('\n=== 이차함수 그래프 배치 ===\n${report.join('\n')}\n');

    // 핵심 레벨
    final lv2 = gen.generate('M-FN-13', 5);
    for (final p in lv2) {
      expect(functionGraphShowsOnRightTab(p), isTrue, reason: 'Lv2 a비교');
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(p.functionExtras!.parabolas.length, greaterThanOrEqualTo(2));
    }

    final lv9 = gen.generate('M-FN-15', 5);
    for (final p in lv9) {
      expect(functionGraphShowsOnRightTab(p), isTrue, reason: 'y=ax²+bx 그래프선택');
      expect(functionGraphPrefersLeft(p), isFalse);
    }

    final lv1 = gen.generate('M-FN-12', 5);
    for (final p in lv1) {
      expect(functionGraphPrefersLeft(p), isFalse);
      expect(functionGraphShowsOnRightTab(p), isFalse, reason: 'Lv1 식만');
    }

    final lv3 = gen.generate('M-FN-14', 5);
    for (final p in lv3) {
      // 주어진 점만 오른 탭 (곡선 비노출)
      expect(functionGraphShowsOnRightTab(p), isTrue, reason: 'Lv3 점→a 점 표시');
      expect(p.functionExtras?.graphPoint1, isNotNull);
      expect(p.functionExtras?.parabolas ?? [], isEmpty);
    }

    // 최댓값·최솟값 모두 포물선 + 오른탭
    final lv7 = gen.generate('M-FN-18', 12);
    final withGraph = lv7.where(
      (p) => p.functionExtras?.parabolas.isNotEmpty == true,
    );
    expect(withGraph.length, greaterThan(4));
    for (final p in withGraph) {
      expect(functionGraphShowsOnRightTab(p), isTrue, reason: p.question);
    }
  });
}
