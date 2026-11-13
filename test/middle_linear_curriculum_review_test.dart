import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_linear_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_graph_layout.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

/// 중등 일차함수·반비례 커리큘럼 점검용 리포트 테스트
void main() {
  final gen = FunctionProblemGenerator();

  /// 표시 Lv → id
  final linearLevels = {
    for (var i = 0; i < middleLinearFunctionLevelIds.length; i++)
      i + 1: middleLinearFunctionLevelIds[i],
  };

  test('일차함수 표시 레벨 매핑', () {
    // 표시 Lv 숫자 대신 ID 순서로 확인한다(M-FN-47이 Lv2로 끼워짐).
    final order = middleLinearFunctionLevelIds;
    expect(linearLevels[1], 'M-FN-03'); // 정비례·반비례
    expect(order.indexOf('M-FN-47'), order.indexOf('M-FN-03') + 1);
    expect(order.indexOf('M-FN-04'), order.indexOf('M-FN-47') + 1); // 기울기 순위
    expect(order.indexOf('M-FN-32'), order.indexOf('M-FN-31') + 1); // 반비례 그래프
  });

  group('그래프 배치 정책 전수', () {
    test('레벨별 그래프 위치 샘플', () {
      final report = <String>[];
      for (final e in linearLevels.entries) {
        final lv = e.key;
        final id = e.value;
        final ps = gen.generate(id, 5);
        if (ps.isEmpty) {
          report.add('Lv$lv $id: EMPTY_POOL');
          continue;
        }
        final p = ps.first;
        final left = functionGraphPrefersLeft(p);
        final right = functionGraphShowsOnRightTab(p);
        final mc = multipleChoiceOptionCount(p) != null ||
            p.functionExtras?.kind == FunctionQuizKind.slopeRank;
        final kind = p.functionExtras?.kind.name ?? 'none';
        final place = left
            ? '문제아래'
            : right
                ? '오른탭'
                : '그래프없음';
        report.add(
          'Lv${lv.toString().padLeft(2)} $id | ${mc ? 'MC' : '주관'} | $kind | $place',
        );
      }
      // 리포트 출력 (테스트 실패 시에도 보이도록)
      // ignore: avoid_print
      print('\n=== 일차함수 그래프 배치 ===\n${report.join('\n')}\n');

      // 핵심 단언
      final lv2 = gen.generate('M-FN-04', 3).first;
      expect(functionGraphShowsOnRightTab(lv2), isTrue); // MC 오른쪽
      expect(functionGraphPrefersLeft(lv2), isFalse);

      final lv4 = gen.generate('M-FN-06', 3).first;
      expect(functionGraphPrefersLeft(lv4), isTrue); // 주관 아래

      final lv5 = gen.generate('M-FN-07', 3).first;
      expect(functionGraphPrefersLeft(lv5), isFalse);
      expect(functionGraphShowsOnRightTab(lv5), isFalse); // 식만

      final lv7 = gen.generate('M-FN-09', 3).first;
      expect(functionGraphShowsOnRightTab(lv7), isTrue); // MC 오른쪽

      final lv11 = gen.generate('M-FN-32', 3).first;
      // 반비례 MC는 보통 그래프 extras 없음
      expect(functionGraphPrefersLeft(lv11), isFalse);
    });
  });

  group('문제 다양성 샘플', () {
    for (final id in [
      'M-FN-04',
      'M-FN-05',
      'M-FN-06',
      'M-FN-07',
      'M-FN-08',
      'M-FN-09',
      'M-FN-10',
      'M-FN-11',
      'M-FN-31',
      'M-FN-32',
    ]) {
      test('$id 생성·고유성', () {
        final ps = gen.generate(id, 20);
        expect(ps, isNotEmpty, reason: id);
        expect(ps.length, 20);
        final unique = ps.map((p) => p.question).toSet().length;
        // 최소 기준 (문항 문구 기준 고유 수)
        final minUnique = switch (id) {
          'M-FN-04' => 4, // 기준 유형 수 제한
          'M-FN-05' => 5,
          'M-FN-08' => 2, // x/y절편 두 유형 (+ 그래프 파라미터 다름)
          'M-FN-31' => 8,
          'M-FN-32' => 15,
          _ => 12,
        };
        expect(unique, greaterThanOrEqualTo(minUnique),
            reason: '$id unique=$unique');
      });
    }
  });

  test('기울기 순위 개념 DualPane', () {
    final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-04');
    expect(pages.where((p) => !p.startsWith('__DIAGRAM:')).length, greaterThanOrEqualTo(6));
    expect(
      MiddleFunctionLinearTheoryPages.headerTitle('M-FN-04').contains('방향'),
      isTrue,
    );
    expect(pages.join().contains('가파르'), isTrue);
  });

  test('기울기 순위는 식 없이 번호만 보고, DualPane으로 방향을 비교한다', () {
    final ps = gen.generate('M-FN-04', 16);
    expect(ps.length, 16);
    final blob = ps.map((p) => p.question).join('\n');
    expect(blob.contains('가장 큰') || blob.contains('번째로 큰'), isTrue);
    expect(blob.contains('가파른') || blob.contains('절댓값'), isTrue);
    expect(blob.contains('x축') || blob.contains('완만'), isTrue);
    for (final p in ps) {
      expect(p.functionExtras?.kind, FunctionQuizKind.slopeRank);
      expect(p.functionExtras!.graphLines, hasLength(5));
      expect(p.functionExtras!.graphLines.every((l) => l.slopeDenominator != 0), isTrue);
      expect(DualPaneText.tryParse(p.explanation), isNotNull);
      expect(p.explanation.contains('중심과 직선'), isFalse);
      for (final line in p.functionExtras!.graphLines) {
        final label = graphLineChoiceOnlyLabel(line);
        expect(label.contains('y='), isFalse, reason: label);
        expect(graphChoiceMark(line.index), isNotNull);
      }
    }
  });
}
