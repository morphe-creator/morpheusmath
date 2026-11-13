import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/data/middle_question_repository.dart';

class _JsonAssetBundle extends AssetBundle {
  _JsonAssetBundle(this.values);

  final Map<String, String> values;

  @override
  Future<ByteData> load(String key) async {
    final bytes = Uint8List.fromList(utf8.encode(values[key]!));
    return ByteData.view(bytes.buffer);
  }
}

Map<String, dynamic> _load(String id) => jsonDecode(
      File('assets/questions/middle/$id.json').readAsStringSync(),
    ) as Map<String, dynamic>;

List<String> _options(String question) => question
    .split('\n')
    .skip(1)
    .where((line) => RegExp(r'^\d+\.\s').hasMatch(line))
    .map((line) => line.replaceFirst(RegExp(r'^\d+\.\s*'), ''))
    .toList();

void main() {
  test('M-QUAD-21~24 JSON은 현재 단원 의미와 다양한 정답 위치를 가진다', () {
    final q21 = _load('M-QUAD-21');
    final q22 = _load('M-QUAD-22');
    final q23 = _load('M-QUAD-23');
    final q24 = _load('M-QUAD-24');
    expect(q21['title'], contains('최고점'));
    expect(q22['title'], contains('높이'));
    expect(q23['title'], contains('x절편'));
    expect(q24['title'], contains('최대·최소'));

    for (final entry in [q21, q22, q23, q24]) {
      final items = (entry['problems'] as List).cast<Map<String, dynamic>>();
      expect(items.length, greaterThanOrEqualTo(20));
      expect(items.map((item) => item['question']).toSet(), hasLength(items.length));
      final positions = <int>{};
      for (final item in items) {
        final options = _options(item['question'] as String);
        final answer = int.parse(item['answer'] as String);
        expect(options.length, 4);
        expect(options.toSet().length, 4);
        expect(answer, inInclusiveRange(1, options.length));
        positions.add(answer);
        expect((item['explanation'] as String).trim(), isNotEmpty);
      }
      expect(positions, containsAll(<int>[1, 2, 3, 4]));
    }

    final q21Text = (q21['problems'] as List)
        .map((item) => (item as Map<String, dynamic>)['question'] as String)
        .join('\n');
    expect(q21Text, contains('최고점'));
    expect(q21Text, isNot(contains('x절편')));

    final q22Text = (q22['problems'] as List)
        .map((item) => (item as Map<String, dynamic>)['question'] as String)
        .join('\n');
    expect(q22Text, contains('높이가'));
    expect(q22Text, isNot(contains('곱이 최대')));

    final q23Text = (q23['problems'] as List)
        .map((item) => (item as Map<String, dynamic>)['question'] as String)
        .join('\n');
    expect(q23Text, contains('x절편'));
  });

  test('실제 중등 문제 저장소도 M-QUAD JSON을 20문항으로 읽는다', () async {
    final repository = MiddleQuestionRepository(
      bundle: _JsonAssetBundle({
        'assets/questions/middle/M-QUAD-21.json':
            File('assets/questions/middle/M-QUAD-21.json').readAsStringSync(),
        'assets/questions/middle/M-QUAD-22.json':
            File('assets/questions/middle/M-QUAD-22.json').readAsStringSync(),
        'assets/questions/middle/M-QUAD-23.json':
            File('assets/questions/middle/M-QUAD-23.json').readAsStringSync(),
        'assets/questions/middle/M-QUAD-24.json':
            File('assets/questions/middle/M-QUAD-24.json').readAsStringSync(),
      }),
    );
    final q21 = await repository.loadProblems('M-QUAD-21');
    final q22 = await repository.loadProblems('M-QUAD-22');
    final q23 = await repository.loadProblems('M-QUAD-23');
    final q24 = await repository.loadProblems('M-QUAD-24');
    expect(q21, hasLength(20));
    expect(q22, hasLength(20));
    expect(q23, hasLength(20));
    expect(q24, hasLength(20));
    expect(q21.every((problem) => problem.question.contains('최고')), isTrue);
    expect(q22.every((problem) => problem.question.contains('높이가')), isTrue);
    expect(q23.every((problem) => problem.question.contains('x절편')), isTrue);
    expect(q24.every((problem) => problem.explanation.isNotEmpty), isTrue);
  });
}
