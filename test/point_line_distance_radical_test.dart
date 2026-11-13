import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';

void main() {
  bool underHasSquareFactor(int under) {
    for (var i = 2; i * i <= under; i++) {
      if (under % (i * i) == 0) return true;
    }
    return false;
  }

  test('H-GEO-38 정답 보기의 근호는 제곱인수가 빠진 형태', () {
    final gen = HighGeometryProblemGenerator();
    final problems = gen.generate('H-GEO-38', 80);
    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    // √8, √12, 2√8 등 미정리 형태가 정답에 있으면 안 됨
    final underRe = RegExp(r'√(\d+)');

    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      if (opts.isEmpty) continue;
      final ans = int.parse(p.answer);
      final correct = opts[ans - 1].group(2)!.trim();
      for (final m in underRe.allMatches(correct)) {
        final under = int.parse(m.group(1)!);
        expect(
          underHasSquareFactor(under),
          isFalse,
          reason: '정답 근호 미정리: $correct\n${p.question}',
        );
      }
    }
  });
}
