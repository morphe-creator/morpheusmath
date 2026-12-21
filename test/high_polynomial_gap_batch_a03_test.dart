import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a03.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

String stem(MathProblem p) => p.question.split('\n1.').first;
List<int> choices(MathProblem p) => p.question
    .split('\n')
    .where((line) => RegExp(r'^[1-4]\. ').hasMatch(line))
    .map((line) => int.parse(line.substring(3)))
    .toList();
int selected(MathProblem p) => choices(p)[int.parse(p.answer) - 1];
int cube(int x) => x * x * x;

void main() {
  test('조건과 보기의 정답을 독립적으로 세 수를 직접 대입해 검증한다', () {
    const triples = [(1, 2, 3), (-1, 2, 4), (-2, 1, 4)];
    const conditions = [(6, 11, 6), (5, 2, -8), (3, 21, -8)];
    expect(mathGapA03Items.map((i) => i.id).toSet(), hasLength(3));
    for (var i = 0; i < triples.length; i++) {
      final (a, b, c) = triples[i];
      final (sum, mid, prod) = conditions[i];
      expect(a + b + c, sum);
      expect(i == 2 ? a * a + b * b + c * c : a * b + b * c + c * a, mid);
      expect(a * b * c, prod);
      final p = mathGapA03Items[i].problem;
      expect(choices(p).toSet(), hasLength(4));
      expect(selected(p), cube(a) + cube(b) + cube(c));
    }
  });

  test('Lv9 개념 설명과 동기·비동기 문제 생성 경로가 연결된다', () async {
    final generator = MathProblemGenerator();
    const id = 'H-POLY-24';
    final sync = generator.generate(id, 13);
    final asyncSet = await generator.generateAsync(id, 13);
    expect(sync.map(stem).toSet(), hasLength(13));
    expect(asyncSet.map(stem), sync.map(stem));
    for (var i = 0; i < mathGapA03Items.length; i++) {
      final added = mathGapA03Items[i].problem;
      for (final set in [sync, asyncSet]) {
        expect(stem(set[2 + i * 5]), stem(added));
        expect(selected(set[2 + i * 5]), selected(added));
      }
    }
    final text = MathTheoryPagesCatalog.pagesFor(id).join('\n');
    expect(text, contains('Lv7에서는'));
    expect(text, contains('64.'));
  });
}
