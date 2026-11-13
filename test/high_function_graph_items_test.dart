import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';

void main() {
  List<String> choices(String question) => RegExp(r'^\d+\. (.+)$', multiLine: true)
      .allMatches(question)
      .map((match) => match.group(1)!.trim())
      .toList();

  String chosen(dynamic problem) {
    final rows = choices(problem.question);
    return rows[int.parse(problem.answer) - 1];
  }

  test('함수가 아닌 그래프 10문항은 그림을 보고 고르는 5지선다다', () {
    const expected = {
      'circle': '원의 왼쪽 끝과 오른쪽 끝 사이의 x',
      'vline': 'x=2 한 곳뿐',
      'sideParabola': 'x>0인 모든 x',
      'ellipse': '타원의 왼쪽 끝과 오른쪽 끝 사이의 x',
      'absY': 'x>0인 모든 x',
      'crossLines': 'x≠0인 모든 x',
      'vsegment': '선분이 놓인 x 한 곳뿐',
      'twoPoints': 'x=0 한 곳뿐',
      'sideS': 'S자가 접힌 가운데 구간의 x',
      'twoParabolas': '모든 실수 x',
    };
    final problems = FunctionDefinitionBank.round(
      count: 10,
      typeId: 'graph',
      random: Random(20261030),
    );
    expect(problems, hasLength(10));
    expect(problems.map((p) => p.geometryExtras!.labels.first).toSet(),
        expected.keys.toSet());
    expect(problems.map((p) => int.parse(p.answer)).toList(), containsAll([1, 2, 3, 4, 5]));
    for (final p in problems) {
      expect(p.question, isNot(contains('그림:')));
      final rows = choices(p.question);
      expect(rows, hasLength(5));
      expect(rows.toSet(), hasLength(5));
      expect(chosen(p), expected[p.geometryExtras!.labels.first]);
    }
  });

  test('함수인 그래프 10문항은 함수의 성질을 읽는 5지선다다', () {
    const expected = {
      'line': '정의역과 치역이 모두 실수 전체이다',
      'upParabola': '정의역은 실수 전체이고 치역은 꼭짓점 아래쪽에 한계가 있다',
      'absX': '치역은 y≥0이다',
      'hline': '치역이 한 값뿐인 상수함수이다',
      'pointsOk': '정의역의 원소가 세 개이고 함숫값이 모두 다르다',
      'sqrtRay': '정의역은 x≥0, 치역은 y≥0이다',
      'cubic': 'x가 커질수록 y도 계속 커진다',
      'step': '정의역에 점이 없는 x 구간이 있고 함숫값은 세 가지이다',
      'onePoint': '정의역의 원소가 하나뿐인 함수이다',
      'rayLine': '정의역은 x>0이고 원점은 포함되지 않는다',
    };
    final problems = FunctionDefinitionBank.round(
      count: 10,
      typeId: 'yesGraph',
      random: Random(20261030),
    );
    expect(problems, hasLength(10));
    expect(problems.map((p) => p.geometryExtras!.labels.first).toSet(),
        expected.keys.toSet());
    for (final p in problems) {
      expect(p.question, isNot(contains('그림:')));
      final rows = choices(p.question);
      expect(rows, hasLength(5));
      expect(rows.toSet(), hasLength(5));
      expect(chosen(p), expected[p.geometryExtras!.labels.first]);
    }
  });
}
