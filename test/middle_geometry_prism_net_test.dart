import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

void main() {
  List<String> optionsOf(String question) => [
    for (final line in question.split('\n'))
      if (RegExp(r'^\d+\. ').hasMatch(line))
        line.replaceFirst(RegExp(r'^\d+\. '), ''),
  ];

  test('정육면체 전개도 설명은 정답이 여러 꼴이고 보기 길이가 비슷하다', () {
    const corrects = {
      '정사각형 여섯 장으로 접었을 때 겹치거나 구멍이 없어야 한다',
      '합동인 정사각형 여섯 장으로 닫힌 상자가 되어야 한다',
      '십자 모양만 정육면체 전개도가 되는 것은 아니다',
      '한 자리에 면이 두 장 겹치거나 구멍이 남으면 안 된다',
    };
    final problems = MiddleGeometryProblemGenerator(
      random: Random(57),
    ).generate('M-GEO-57', 80);
    final asked = problems
        .where((p) => p.question.startsWith('정육면체 전개도에 대한 설명으로 옳은 것은?'))
        .toList();
    expect(asked.length, greaterThanOrEqualTo(4));
    final seen = <String>{};
    for (final problem in asked) {
      final options = optionsOf(problem.question);
      expect(options, hasLength(5));
      expect(options.toSet(), hasLength(5));
      final picked = options[int.parse(problem.answer) - 1];
      expect(corrects, contains(picked));
      seen.add(picked);
      final lengths = options.map((o) => o.length).toList();
      final spread = lengths.reduce(max) - lengths.reduce(min);
      expect(spread, lessThanOrEqualTo(4), reason: options.join(' / '));
    }
    expect(seen.length, greaterThanOrEqualTo(3));
  });

  test('삼각기둥 전개도 문항은 삼각기둥 전개 그림을 쓴다', () {
    final problems = MiddleGeometryProblemGenerator(
      random: Random(57),
    ).generate('M-GEO-57', 40);
    final nets = problems
        .where((p) => p.question.contains('삼각기둥 전개도'))
        .toList();
    expect(nets, isNotEmpty);
    for (final problem in nets) {
      expect(problem.geometryExtras?.kind, GeometryDiagramKind.middleSolid);
      expect(problem.geometryExtras!.labels, ['triNet']);
      expect(problem.geometryExtras!.labels, isNot(contains('prism')));
    }
  });

  testWidgets('삼각기둥 전개도가 예외 없이 그려진다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 420,
            height: 280,
            child: GeometryDiagramPanel(
              extras: GeometryDiagramExtras(
                kind: GeometryDiagramKind.middleSolid,
                labels: ['triNet'],
              ),
              expand: true,
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
