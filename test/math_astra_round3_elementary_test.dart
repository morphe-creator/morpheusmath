import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemTree tree(int grade, String id) => ElemCourses.forGrade(grade)!
    .units.expand((x) => x.allTrees).singleWhere((t) => t.id == id);

ElemStage stage(int grade, String id, String type) =>
    tree(grade, id).stages.singleWhere((s) => s.typeId == type);

String norm(String s) => s.replaceAll('\r\n', '\n').trimRight();

void main() {
  test('C006: hundreds carry and exact-ten rule preserve the key', () {
    final s = stage(2, '초2-덧뺄-01', 'E2-AS01-C');
    final p = s.gen(Random(20280444), 2);
    expect(p.prompt, '51 + 83 = □');
    expect(p.answer, '134');
    expect(p.explanation, contains('십의 자리 합이 13'));
    expect(p.explanation, contains('10 이상'));
    final t = tree(2, '초2-덧뺄-01');
    expect(t.summary, contains('10 이상'));
    expect(t.screens.expand((x) => x.lines).map((line) => line.text).join('\n'),
        contains('60 + 40 = 100'));
  });

  test('C022/C023: independent seeds may match; real buildSet is distinct', () {
    final s = stage(4, '초4-삼각형-01', 'E4-TRI-01-C');
    final first = s.gen(Random(20300746), 2);
    final other = s.gen(Random(20300750), 6);
    expect(first.prompt, other.prompt);
    expect(first.answer, '3');
    expect(other.answer, '3');
    expect(s.gen(Random(20300754), 10).explanation, endsWith('18 cm'));
    for (var seed = 0; seed < 64; seed++) {
      for (final count in [10, 20, 30]) {
        final items = s.buildSet(Random(seed), count: count);
        expect(items.length, count, reason: 'seed=$seed count=$count');
        expect(items.map((p) => p.prompt).toSet().length, count,
            reason: 'seed=$seed count=$count');
      }
    }
  });

  test('C027 wraps mixed number; C028-030 explain scale and keep keys', () {
    final mixed = stage(5, '초5-분곱-01', 'E5-FM-01-C')
        .gen(Random(20310746), 2);
    expect(mixed.prompt, '(4와 3/6) × 5 = ?');
    expect(mixed.answer, '22와 1/2');
    final decimal = stage(5, '초5-소곱-01', 'E5-DM-01-C');
    for (final (i, prompt, key, scale) in [
      (0, '5.4 × 13 = ?', '70.2', 10),
      (1, '7.16 × 10 = ?', '71.6', 100),
      (2, '10 × 0.7 = ?', '7', 100),
    ]) {
      final p = decimal.gen(Random(20310866 + i), i);
      expect(p.prompt, prompt);
      expect(p.answer, key);
      expect(p.explanation, contains('에 $scale을 곱하면'));
      expect(p.explanation, contains('$scale으로 나누면 $key'));
    }
  });

  test('official sync carries all three revised primary manuals', () {
    for (final (id, phrase) in [
      ('g5-fracmul', '분모 5는 전체를 똑같이 나눈 조각의 수'),
      ('g5-decmul', '끝에 0이 있으면 생략해도 돼'),
      ('g6-proportion', '비율이 그대로인 경우도 있어'),
    ]) {
      final author = File('docs/elementary_concepts/$id.md').readAsStringSync();
      expect(author, contains(phrase));
      expect(norm(elemConceptSources[id]!), norm(author));
      expect(norm(File('assets/elementary_concepts/$id.md').readAsStringSync()),
          norm(author));
    }
  });
}
