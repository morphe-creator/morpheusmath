import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemTree tree(int grade, String id) => ElemCourses.forGrade(
  grade,
)!.units.expand((x) => x.allTrees).singleWhere((t) => t.id == id);

ElemStage stage(int grade, String treeId, String typeId) =>
    tree(grade, treeId).stages.singleWhere((s) => s.typeId == typeId);

const criteria = [
  ('g3-fracdec', '모양은 달라도 괜찮아요'),
  ('g3-plane', '반직선이 1개, 직선이 0개'),
  ('g3-volwt', '100 mL를 덜면 1950 mL'),
  ('g4-angle', '크기가 같은 90개의 작은 각'),
  ('g4-linegraph', '오른 양은 4°C인 쪽이 더 커요'),
  ('g4-rule', '세 수를 되풀이하는 규칙이면 3'),
  ('g5-area', '둘레는 (5 + 3) × 2 = 16 cm'),
  ('g6-circle', '정확한 원주는 10π cm'),
  ('g6-prism', '다른 모양으로 펼 수도 있어'),
  ('g6-volume', '세 쌍에서 한 면씩 고른 넓이의 합'),
];

String norm(String s) => s.replaceAll('\r\n', '\n').trimRight();

void main() {
  test(
    'B013/014: constraints and exact seeds preserve the original answer',
    () {
      final s = stage(4, '초4-규칙-01', 'E4-PAT-01-C');
      final a = s.gen(Random(20300368), 0);
      final b = s.gen(Random(20300369), 1);
      expect(a.prompt, endsWith('20, 70, 120, □, 220'));
      expect(a.prompt, contains('매번 같은 수를 더해'));
      expect(a.answer, '170');
      expect(b.prompt, endsWith('9, 18, 36, 72, □'));
      expect(b.prompt, contains('매번 같은 수를 곱해'));
      expect(b.answer, '144');
    },
  );

  test(
    '512 seeds: arithmetic and geometric variants give one independently computed answer',
    () {
      final s = stage(4, '초4-규칙-01', 'E4-PAT-01-C');
      for (var seed = 0; seed < 512; seed++) {
        for (final p in [s.gen(Random(seed), 0), s.gen(Random(seed), 1)]) {
          final parts = p.prompt.split('\n').last.split(', ');
          final known = parts.indexed.where((x) => x.$2 != '□').toList();
          final a = int.parse(known[0].$2), b = int.parse(known[1].$2);
          final blank = parts.indexOf('□');
          final candidates = p.prompt.contains('같은 수를 더해')
              ? [
                  for (var k = 1; k <= 1000; k++)
                    if (known.every(
                      (x) => a + (x.$1 - known[0].$1) * k == int.parse(x.$2),
                    ))
                      a + (blank - known[0].$1) * k,
                ]
              : [
                  for (final k in [2, 3])
                    if (b == a * k &&
                        known.every(
                          (x) =>
                              a * pow(k, x.$1 - known[0].$1) == int.parse(x.$2),
                        ))
                      (a * pow(k, blank - known[0].$1)).toInt(),
                ];
          expect(candidates, [int.parse(p.answer)], reason: p.prompt);
          expect(p.isCorrect(p.answer), isTrue);
        }
      }
    },
  );

  test('B011/012: angle solutions show meaningful intermediate steps', () {
    final s = stage(4, '초4-각도-01', 'E4-ANG-01-C');
    final a = s.gen(Random(20300156), 0), b = s.gen(Random(20300157), 1);
    expect(a.answer, '115');
    expect(a.explanation, '50° + 60° + 5° = 115°');
    expect(b.answer, '140');
    expect(b.explanation, '155° − 10° − 5° = 140°');
  });

  test(
    'B016 and B017/018/020/023/024: unchanged keys and explanatory units',
    () {
      final p = stage(5, '초5-약배-01', 'E5-FAC-01-C').gen(Random(20310157), 1);
      expect(p.answer, '219');
      expect(p.explanation, contains('219 ÷ 3 = 73'));
      expect(p.explanation, contains('합인 12도'));
      for (final (g, t, type, seed, form, key, unit) in [
        (5, '초5-넓이-01', 'E5-AREA-01-C', 20310371, 3, '16', 'cm'),
        (5, '초5-넓이-01', 'E5-AREA-01-C', 20310372, 4, '100000', 'cm²'),
        (5, '초5-직육-01', 'E5-SOL-01-C', 20310636, 3, '15', 'cm'),
        (6, '초6-원-01', 'E6-CIR-01-C', 20320635, 2, '35', 'cm'),
        (6, '초6-원-01', 'E6-CIR-01-C', 20320638, 2, '12', 'cm'),
      ]) {
        final p = stage(g, t, type).gen(Random(seed), form);
        expect(p.answer, key, reason: p.prompt);
        expect(p.explanation, endsWith('$key $unit'), reason: p.prompt);
      }
    },
  );

  test(
    'source manuscripts contain all ten verified corrections before production sync',
    () {
      for (final (id, text) in criteria) {
        expect(
          File('docs/elementary_concepts/$id.md').readAsStringSync(),
          contains(text),
          reason: id,
        );
      }
    },
  );

  test('compiled elementary manuscripts match docs and assets after sync', () {
    for (final (id, text) in criteria) {
      final active = elemConceptSources[id]!;
      expect(active, contains(text), reason: id);
      expect(
        norm(active),
        norm(File('docs/elementary_concepts/$id.md').readAsStringSync()),
        reason: id,
      );
      expect(
        norm(active),
        norm(File('assets/elementary_concepts/$id.md').readAsStringSync()),
        reason: id,
      );
    }
  });
}
